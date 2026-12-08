# Viva Questions & Answers + Presentation Guide

## Quick Presentation Script (2–3 Minutes)
1. **Introduction:** *"My project is a Server Health Monitoring and Alert System using Nagios Core, Nagios Plugins, and Nginx deployed on an AWS EC2 Ubuntu 24.04 LTS server in the Mumbai region."*
2. **Architecture:** *"Apache2 serves the Nagios web dashboard on port 80, while Nginx runs as our monitored application on port 8081. Nagios executes plugins every minute to check HTTP response, Nginx processes, CPU load, memory usage, and disk space."*
3. **Live Demo (`OK → CRITICAL → OK`):**
   - Show the Nagios dashboard (`http://localhost:8080/nagios/` → **Services**) with all checks green (**OK**).
   - Run `sudo systemctl stop nginx` via SSH and show **Nginx HTTP Availability** and **Nginx Process Status** turn red (**CRITICAL**).
   - Run `sudo systemctl start nginx` and show both services recover back to green (**OK**).

---

## Common Viva Questions & Simple Answers

**Q1. What is Nagios Core and why is it used?**  
Nagios Core is an open-source IT infrastructure monitoring tool. It continuously checks servers, services (like Nginx/HTTP), and system resources (CPU, RAM, disk), and raises alerts when anything goes down or crosses thresholds.

**Q2. How does Nagios know if a service is OK, WARNING, or CRITICAL?**  
Nagios runs small programs called **plugins** (like `check_http` or `check_procs`). Every plugin returns a standard Linux exit code: `0` = OK, `1` = WARNING, `2` = CRITICAL, `3` = UNKNOWN.

**Q3. Why did we run Nginx on port 8081 instead of port 80?**  
Because Apache2 needs port `80` to serve the Nagios Web Dashboard. Two web servers cannot listen on the exact same port (`80`) on the same IP, so we moved Nginx to port `8081`.

**Q4. What is the difference between `check_http` and `check_procs` for Nginx?**  
- `check_http -p 8081` checks if Nginx is actually responding to web requests with `HTTP 200 OK`.
- `check_procs -c 1: -C nginx` checks if the `nginx` process is running in Linux memory. Monitoring both ensures both the process and web response are healthy.

**Q5. What command validates Nagios configuration before restarting?**  
`sudo /usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg` — it performs a pre-flight check to catch syntax or object errors before restarting the service.

**Q6. Why do we use an SSH tunnel (`ssh -L`) to view the dashboard?**  
SSH port forwarding encrypts all dashboard traffic and avoids exposing the Nagios admin panel or Nginx port `8081` directly to the public internet.

**Q7. What is the difference between SOFT and HARD states in Nagios?**  
When a check fails for the first time, it enters a **SOFT** state while Nagios retries (`max_check_attempts`). Once retries are exhausted (or `max_check_attempts` is `1`), it enters a **HARD** state and triggers notifications/alerts.
