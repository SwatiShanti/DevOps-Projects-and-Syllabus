# Troubleshooting Guide

Real issues encountered during this implementation and how each was resolved:

### 1. `Permission denied (publickey)` During SSH
- **Cause:** Two `.pem` files existed in `Downloads` (`Nagios-Monitoring-Key.pem` and `Nagios-Monitoring-Key (1).pem`), and the EC2 instance was launched with `Nagios-Monitoring-Key (1).pem`.
- **Fix:** Checked `Downloads` for `.pem` timestamps and connected using `Nagios-Monitoring-Key (1).pem`.

### 2. Apache2 Failed to Start (`Address already in use: 0.0.0.0:80`)
- **Cause:** Nginx was installed first and bound to port `80`, blocking Apache2 (which hosts the Nagios dashboard).
- **Fix:** Updated `/etc/nginx/sites-available/default` to listen on port `8081`, validated with `sudo nginx -t`, restarted Nginx, and started Apache2 on port `80`.

### 3. `usermod: group 'nagcmd' does not exist` During Nagios 4.5.9 Install
- **Cause:** Nagios Core 4.5.9 `make install-groups-users` creates the `nagios` group by default unless `--with-command-group=nagcmd` is explicitly passed.
- **Fix:** Added Apache user `www-data` to the `nagios` group (`sudo usermod -a -G nagios www-data`).

### 4. `execvp(/usr/local/nagios/libexec/check_load, ...) failed`
- **Cause:** Nagios Core started before Nagios Plugins were compiled, so the initial scheduled check ran before `check_load` existed.
- **Fix:** Compiled and installed `nagios-plugins-2.4.12` into `/usr/local/nagios/libexec/` and forced/waited for the next check cycle, after which `Current Load` turned `OK`.

### 5. Dashboard Not Reachable Directly or Port `8081` Blocked by Security Group
- **Cause:** EC2 Security Group only allows minimum required ports (SSH `22`).
- **Fix:** Used **SSH Local Port Forwarding** (`scripts/open-nagios-tunnel.ps1`) to securely forward `localhost:8080` → EC2 `127.0.0.1:80` and `localhost:8081` → EC2 `127.0.0.1:8081` over encrypted SSH.

### 6. `Swap Usage` Showed `CRITICAL` on Dashboard
- **Cause:** AWS EC2 Ubuntu `t3.micro` instances ship with `0 MB` swap by default, so `check_swap` reported `CRITICAL`.
- **Fix:** Created a persistent 1 GB swap file (`/swapfile`, `chmod 600`, `mkswap`, `swapon`, and added `/swapfile none swap sw 0 0` to `/etc/fstab`), after which `Swap Usage` recovered to `SWAP OK - 100% free (1023 MB out of 1023 MB)`.
