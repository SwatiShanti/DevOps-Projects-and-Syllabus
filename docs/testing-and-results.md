# Testing Procedure and Real Results

All tests were executed on the live **AWS EC2 Ubuntu 24.04.5 LTS** instance (`15.252.108.200`) using `scripts/test-nginx-monitoring.sh`, querying Nagios's live JSON CGI (`statusjson.cgi`) and `/usr/local/nagios/var/nagios.log`.

---

## 1. Pre-Flight Configuration Validation

Command:
```bash
sudo /usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
```
Observed Output:
- `Checked 11 services.`
- `Checked 1 hosts.`
- `Total Warnings: 0`
- `Total Errors: 0`

---

## 2. Three-Stage Monitoring Test Results

### Test Case 1: Normal State (Nginx Running → `OK`)
- **Action:** `sudo systemctl start nginx` (`systemctl is-active nginx: active`)
- **Observed Nagios Output:**
  - `Nginx HTTP Availability` → **`OK`** (`HTTP OK: HTTP/1.1 200 OK - 10916 bytes in 0.002 second response time`)
  - `Nginx Process Status` → **`OK`** (`PROCS OK: 3 processes with command name 'nginx'`)
  - `Memory Usage` → **`OK`** (`MEMORY OK - 38% used (350MB/909MB)`)
  - `Root Partition` → **`OK`** (`DISK OK - free space: / 4069 MiB (59.37% inode=89%)`)

### Test Case 2: Failure State (Nginx Stopped → `CRITICAL`)
- **Action:** `sudo systemctl stop nginx` (`systemctl is-active nginx: inactive`)
- **Observed Nagios Output:**
  - `Nginx HTTP Availability` → **`CRITICAL`** (`connect to address 127.0.0.1 and port 8081: Connection refused`)
  - `Nginx Process Status` → **`CRITICAL`** (`PROCS CRITICAL: 0 processes with command name 'nginx'`)
  - `Memory Usage` → **`OK`** (`MEMORY OK - 38% used (350MB/909MB)`)
  - `Current Load` → **`OK`** (`OK - load average: 0.04, 0.26, 0.21`)
  - `Root Partition` → **`OK`** (`DISK OK - free space: / 4069 MiB (59.37% inode=89%)`)

### Test Case 3: Recovery State (Nginx Restarted → `OK`)
- **Action:** `sudo systemctl start nginx` (`systemctl is-active nginx: active`)
- **Observed Nagios Output:**
  - `Nginx HTTP Availability` → **`OK`** (`HTTP OK: HTTP/1.1 200 OK - 10916 bytes in 0.000 second response time`)
  - `Nginx Process Status` → **`OK`** (`PROCS OK: 3 processes with command name 'nginx'`)
  - `Memory Usage` → **`OK`** (`MEMORY OK - 38% used (350MB/909MB)`)
  - `Current Load` → **`OK`** (`OK - load average: 0.03, 0.26, 0.21`)
  - `Root Partition` → **`OK`** (`DISK OK - free space: / 4069 MiB (59.37% inode=89%)`)

---

## 3. Real Nagios Log Entries (`/usr/local/nagios/var/nagios.log`)

```text
[1796022793] SERVICE NOTIFICATION: nagiosadmin;localhost;Nginx Process Status;CRITICAL;notify-service-by-email;PROCS CRITICAL: 0 processes with command name 'nginx'
[1796022793] SERVICE ALERT: localhost;Nginx Process Status;CRITICAL;HARD;1;PROCS CRITICAL: 0 processes with command name 'nginx'
[1796022801] SERVICE ALERT: localhost;Nginx HTTP Availability;OK;HARD;1;HTTP OK: HTTP/1.1 200 OK - 10916 bytes in 0.000 second response time
[1796022801] SERVICE ALERT: localhost;Nginx Process Status;OK;HARD;1;PROCS OK: 3 processes with command name 'nginx'
```
