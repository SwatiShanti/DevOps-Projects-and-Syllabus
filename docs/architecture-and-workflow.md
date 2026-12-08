# Architecture and Workflow Documentation

## 1. Project Introduction & Working Methodology

**Server Health Monitoring and Alert System Using Nagios** continuously checks the availability and resource health of a Linux server and its web service.

- **Nagios Core** acts as the central monitoring engine and scheduler.
- **Nagios Plugins** (`check_http`, `check_procs`, `check_load`, `check_disk`, and custom `check_memory.sh`) execute real checks and return standard Nagios exit codes:
  - `0` → **OK** (Green)
  - `1` → **WARNING** (Yellow)
  - `2` → **CRITICAL** (Red)
  - `3` → **UNKNOWN** (Orange)
- **Apache2** serves the Nagios Web Dashboard on port `80` (accessed securely from Windows over an SSH tunnel on `localhost:8080`).
- **Nginx** runs on port `8081` as the monitored web application so it never conflicts with Apache2 on port `80`.

---

## 2. System Architecture Diagram

```mermaid
flowchart TB
    User["User / Teacher Browser (Windows 11)"]
    SSH["Encrypted SSH Tunnel\nlocalhost:8080 -> EC2:80\nlocalhost:8081 -> EC2:8081"]

    subgraph AWS["AWS Cloud - Mumbai (ap-south-1)"]
        subgraph EC2["EC2 t3.micro - Ubuntu 24.04 LTS"]
            Apache["Apache2 Web Server (Port 80)\nNagios CGI & Web UI"]
            Nagios["Nagios Core 4.5.9\nScheduler & Alert Engine"]
            Plugins["Nagios Plugins\ncheck_http | check_procs\ncheck_load | check_disk | check_memory.sh"]
            Nginx["Nginx Web Server (Port 8081)\nMonitored Service"]
            OS["Linux Kernel & System Resources\nCPU, RAM, Root Disk"]
        end
    end

    User -->|"HTTPS/HTTP via SSH"| SSH
    SSH -->|"Port 22"| Apache
    Apache --> Nagios
    Nagios -->|"Runs checks every 1 min"| Plugins
    Plugins -->|"HTTP & Process check"| Nginx
    Plugins -->|"Load, RAM & Disk check"| OS
```

---

## 3. Alert & Recovery Workflow Diagram

```mermaid
flowchart TD
    Start["Nagios Scheduler Triggers Check"] --> Check["Run check_http (port 8081) & check_procs (nginx)"]
    Check --> Eval{"Exit Code?"}
    Eval -->|"0 (HTTP 200 & 3 procs)"| OK["Status: OK (Green)\nSystem Healthy"]
    Eval -->|"2 (Connection Refused / 0 procs)"| Crit["Status: CRITICAL (Red)\nAlert Logged in nagios.log"]
    Crit --> Fix["Admin Restarts Nginx\nsudo systemctl start nginx"]
    Fix --> Recheck["Next Scheduled / Forced Check"]
    Recheck --> Recover["Exit Code 0 -> Status Recovers to OK (Green)"]
```
