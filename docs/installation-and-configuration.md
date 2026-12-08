# Installation and Configuration Guide

This guide documents the exact steps and commands used to deploy **Nagios Core 4.5.9**, **Nagios Plugins 2.4.12**, **Apache2**, and **Nginx** on **AWS EC2 (Ubuntu 24.04 LTS, Mumbai `ap-south-1`)**.

---

## 1. Connect to AWS EC2 via SSH

```powershell
ssh -i "C:\Users\swaTI\Downloads\Nagios-Monitoring-Key (1).pem" ubuntu@15.252.108.200
```
- `ssh`: Opens an encrypted terminal session to the remote Ubuntu server.
- `-i "...pem"`: Specifies your private key file for key-based authentication.
- `ubuntu@15.252.108.200`: Connects as the default `ubuntu` user to your EC2 Public IP.

---

## 2. Update Packages & Install Prerequisites, Apache2, and Nginx

```bash
sudo apt-get update
sudo apt-get install -y autoconf gcc libc6 make wget unzip apache2 php libapache2-mod-php libgd-dev libssl-dev daemon nginx
```
- `sudo apt-get update`: Refreshes Ubuntu's list of available software packages.
- `gcc`, `make`, `autoconf`, `libgd-dev`, `libssl-dev`: Compiler and libraries needed to build Nagios Core and Plugins from source.
- `apache2`, `php`, `libapache2-mod-php`: Web server and PHP engine required to host the Nagios Web Dashboard.
- `nginx`: The web server that Nagios will monitor.

---

## 3. Configure Nginx on Port 8081 (Avoid Port 80 Conflict)

Because Apache2 hosts the Nagios dashboard on port `80`, Nginx is configured on port `8081`:

```bash
sudo sed -i 's/listen 80 default_server;/listen 8081 default_server;/g; s/listen \[::\]:80 default_server;/listen [::]:8081 default_server;/g' /etc/nginx/sites-available/default
sudo nginx -t
sudo systemctl restart nginx
sudo systemctl start apache2
sudo systemctl enable nginx apache2
```
- `nginx -t`: Validates Nginx syntax before restarting.
- `systemctl enable nginx apache2`: Ensures both services start automatically on reboot.

---

## 4. Install Nagios Core 4.5.9

```bash
mkdir -p /tmp/nagios-build && cd /tmp/nagios-build
wget https://github.com/NagiosEnterprises/nagioscore/releases/download/nagios-4.5.9/nagios-4.5.9.tar.gz
tar xzf nagios-4.5.9.tar.gz
cd nagios-4.5.9

sudo ./configure --with-httpd-conf=/etc/apache2/sites-enabled
sudo make -j2 all
sudo make install-groups-users
sudo usermod -a -G nagios www-data
sudo make install
sudo make install-daemoninit
sudo make install-commandmode
sudo make install-config
sudo make install-webconf
sudo a2enmod rewrite cgi
sudo htpasswd -bc /usr/local/nagios/etc/htpasswd.users nagiosadmin <YOUR_PASSWORD>
```
- `./configure --with-httpd-conf=/etc/apache2/sites-enabled`: Prepares Nagios to integrate with Apache2.
- `make -j2 all`: Compiles Nagios Core using 2 parallel jobs.
- `usermod -a -G nagios www-data`: Allows Apache2 (`www-data`) to send commands to Nagios's external command pipe.
- `a2enmod rewrite cgi`: Enables Apache modules required by Nagios CGI scripts.
- `htpasswd -bc ... nagiosadmin`: Creates the login username/password for the Nagios Web UI.

---

## 5. Install Nagios Plugins 2.4.12

```bash
cd /tmp/nagios-build
wget https://github.com/nagios-plugins/nagios-plugins/releases/download/release-2.4.12/nagios-plugins-2.4.12.tar.gz
tar xzf nagios-plugins-2.4.12.tar.gz
cd nagios-plugins-2.4.12

sudo ./configure --with-nagios-user=nagios --with-nagios-group=nagios
sudo make -j2
sudo make install
```
This installs standard monitoring binaries (`check_http`, `check_procs`, `check_load`, `check_disk`, `check_ping`, `check_ssh`) into `/usr/local/nagios/libexec/`.

---

## 6. Configure Nginx, Memory, CPU, and Disk Monitoring

1. Copy `scripts/check_memory.sh` to `/usr/local/nagios/libexec/check_memory.sh` and make it executable (`chmod +x`).
2. Copy `configs/nagios/nginx-monitoring.cfg` to `/usr/local/nagios/etc/objects/nginx-monitoring.cfg`.
3. Register it in `/usr/local/nagios/etc/nagios.cfg`:
   ```text
   cfg_file=/usr/local/nagios/etc/objects/nginx-monitoring.cfg
   ```
4. Validate configuration **before** restarting Nagios:
   ```bash
   sudo /usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
   sudo systemctl restart nagios
   ```
   - `nagios -v`: Runs Nagios's pre-flight check and must report `Total Warnings: 0` and `Total Errors: 0`.
