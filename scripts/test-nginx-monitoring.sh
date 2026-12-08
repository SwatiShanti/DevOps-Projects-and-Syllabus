#!/bin/bash
set -e

NAGIOS_URL="http://127.0.0.1/nagios/cgi-bin/statusjson.cgi?query=servicelist&details=true"
AUTH="nagiosadmin:Nagios@1234"
CMD_PIPE="/usr/local/nagios/var/rw/nagios.cmd"

print_status() {
    curl -s -u "$AUTH" "$NAGIOS_URL" | python3 -c '
import sys, json
data = json.load(sys.stdin)["data"]["servicelist"]["localhost"]
state_map = {2: "OK", 4: "WARNING", 8: "UNKNOWN", 16: "CRITICAL"}
for name in ["Nginx HTTP Availability", "Nginx Process Status", "Memory Usage", "Current Load", "Root Partition"]:
    if name in data:
        s = data[name]
        st = state_map.get(s["status"], str(s["status"]))
        out = s["plugin_output"]
        print(f"  {name:25} | {st:8} | {out}")
'
}

force_check() {
    local now
    now=$(date +%s)
    echo "[$now] SCHEDULE_FORCED_SVC_CHECK;localhost;Nginx HTTP Availability;$now" | sudo tee -a "$CMD_PIPE" > /dev/null
    echo "[$now] SCHEDULE_FORCED_SVC_CHECK;localhost;Nginx Process Status;$now" | sudo tee -a "$CMD_PIPE" > /dev/null
    echo "[$now] SCHEDULE_FORCED_SVC_CHECK;localhost;Current Load;$now" | sudo tee -a "$CMD_PIPE" > /dev/null
    sleep 8
}

echo "=== TEST CASE 1: NORMAL (Nginx Running) ==="
sudo systemctl start nginx
force_check
echo "systemctl is-active nginx: $(systemctl is-active nginx)"
print_status

echo ""
echo "=== TEST CASE 2: FAILURE (Stopping Nginx) ==="
sudo systemctl stop nginx
force_check
echo "systemctl is-active nginx: $(systemctl is-active nginx || true)"
print_status

echo ""
echo "=== TEST CASE 3: RECOVERY (Restarting Nginx) ==="
sudo systemctl start nginx
force_check
echo "systemctl is-active nginx: $(systemctl is-active nginx)"
print_status

echo ""
echo "=== RECENT NAGIOS LOG ENTRIES ==="
sudo grep -E "Nginx HTTP Availability|Nginx Process Status" /usr/local/nagios/var/nagios.log | tail -n 10
