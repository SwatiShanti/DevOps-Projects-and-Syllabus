#!/bin/bash
set -e

sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
  autoconf gcc libc6 make wget unzip apache2 php libapache2-mod-php libgd-dev libssl-dev daemon nginx

sudo sed -i 's/listen 80 default_server;/listen 8081 default_server;/g; s/listen \[::\]:80 default_server;/listen [::]:8081 default_server;/g' /etc/nginx/sites-available/default
sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl enable --now apache2

mkdir -p /tmp/nagios-build && cd /tmp/nagios-build
wget -q https://github.com/NagiosEnterprises/nagioscore/releases/download/nagios-4.5.9/nagios-4.5.9.tar.gz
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

cd /tmp/nagios-build
wget -q https://github.com/nagios-plugins/nagios-plugins/releases/download/release-2.4.12/nagios-plugins-2.4.12.tar.gz
tar xzf nagios-plugins-2.4.12.tar.gz
cd nagios-plugins-2.4.12
sudo ./configure --with-nagios-user=nagios --with-nagios-group=nagios
sudo make -j2
sudo make install

echo "Base installation complete. Now set nagiosadmin password with htpasswd and add nginx-monitoring.cfg."
