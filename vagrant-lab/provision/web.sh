#!/bin/bash
set -eux

DB_IP="$1"
SEC_IP="$2"
MON_IP="$3"

# Atualiza e instala
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y nginx php-fpm php-mysql git curl

# Configuração básica nginx (substitua por configs/nginx-site.conf se quiser)
cat > /etc/nginx/sites-available/default <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    root /var/www/html;
    index index.php index.html index.htm;
    server_name _;
    location / {
        try_files $uri $uri/ =404;
    }
    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php-fpm.sock;
    }
}
EOF

systemctl restart nginx
systemctl enable nginx

# Deploy de exemplo
mkdir -p /var/www/html
cat > /var/www/html/index.php <<EOF
<?php
echo "Hello from web VM\n";
echo "DB at: $DB_IP\n";
EOF

# Instala node exporter (para monitoring)
cd /tmp
wget https://github.com/prometheus/node_exporter/releases/download/v1.6.1/node_exporter-1.6.1.linux-amd64.tar.gz
tar zxvf node_exporter-1.6.1.linux-amd64.tar.gz
mv node_exporter-1.6.1.linux-amd64/node_exporter /usr/local/bin/
useradd --no-create-home --shell /bin/false nodeusr || true
cat > /etc/systemd/system/node_exporter.service <<'EOF'
[Unit]
Description=Node Exporter

[Service]
User=nodeusr
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=default.target
EOF
systemctl daemon-reload
systemctl enable --now node_exporter
