# Server Health Monitoring and Alert System Using Nagios

A B.Tech CSE DevOps project implementing real-time server and web service health monitoring using **Nagios Core 4.5.9**, **Nagios Plugins 2.4.12**, and **Nginx** on **Ubuntu Server 24.04 LTS** hosted on **AWS EC2 (Mumbai `ap-south-1`)**.

---

## Project Objectives

1. Deploy a cloud-based Linux monitoring server on **AWS EC2** (`t3.micro`, Ubuntu 24.04 LTS).
2. Install and configure **Nagios Core** and **Nagios Plugins** for real-time infrastructure and service monitoring.
3. Host and monitor an **Nginx** web server alongside system health metrics (**CPU Load**, **Memory Usage**, and **Disk Space**).
4. Demonstrate real-time **fault detection and recovery**:
   - **Normal:** Nginx running → Nagios reports `OK`
   - **Failure:** Nginx stopped → Nagios detects failure and reports `CRITICAL`
   - **Recovery:** Nginx restarted → Nagios recovers to `OK`
5. Access the Nagios web dashboard securely using an **SSH encrypted tunnel**.

---

## Repository Structure

```text
Devops CA Project/
├── README.md
├── .gitignore
├── configs/
│   ├── nagios/
│   │   ├── nagios.cfg               # Main Nagios Core configuration
│   │   ├── localhost.cfg            # Host & default system checks (CPU, Disk, Ping, SSH)
│   │   └── nginx-monitoring.cfg     # Custom Nginx HTTP, Nginx Process & Memory checks
│   └── nginx/
│       └── default.conf             # Nginx server block configured on port 8081
├── docs/
│   ├── architecture-and-workflow.md # Architecture & workflow diagrams + methodology
│   ├── installation-and-configuration.md # Step-by-step setup with command explanations
│   ├── testing-and-results.md       # Actual test cases (OK -> CRITICAL -> OK) & logs
│   ├── troubleshooting.md           # Real issues encountered and their fixes
│   └── viva-questions-and-answers.md # Viva Q&A and presentation talking points
├── scripts/
│   ├── check_memory.sh              # Custom Nagios plugin for RAM utilization
│   ├── test-nginx-monitoring.sh     # Automated 3-stage real alert test script
│   ├── install-nagios-ec2.sh        # Reference installation script for Ubuntu 24.04
│   └── open-nagios-tunnel.ps1       # Windows helper to open secure SSH tunnel
└── screenshots/                     # Genuine screenshots of EC2, dashboard & alerts
```

---

## Quick Start (Viewing the Live Dashboard Securely)

1. Run the SSH tunnel script on Windows (or run `ssh -i <key.pem> -N -L 18080:127.0.0.1:80 -L 18081:127.0.0.1:8081 ubuntu@15.252.108.200`):
   ```powershell
   .\scripts\open-nagios-tunnel.ps1
   ```
2. Open the **Nagios Web Dashboard** in your browser:
   - URL: `http://localhost:18080/nagios/`
   - Username: `nagiosadmin` (password configured during setup)
3. Open the **Monitored Nginx Server**:
   - URL: `http://localhost:18081/`

---

## Documentation Index

- [Architecture & Workflow](docs/architecture-and-workflow.md)
- [Installation & Configuration Guide](docs/installation-and-configuration.md)
- [Testing Procedure & Real Results](docs/testing-and-results.md)
- [Troubleshooting Guide](docs/troubleshooting.md)
- [Viva Questions & Presentation Guide](docs/viva-questions-and-answers.md)

> **AWS Cost Reminder:** Always **Stop** (or **Terminate** after your viva) the EC2 instance in the AWS Console when not demonstrating the project to avoid unnecessary hourly charges.
