#!/bin/bash
set -eux

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y wget apt-transport-https software-properties-common

# Instalar Grafana
wget -q -O - https://packages.grafana.com/gpg.key | apt-key add -
add-apt-repository "deb https://packages.grafana.com/oss/deb stable main"
apt-get update
apt-get install -y grafana

systemctl enable --now grafana-server

# Instalar Prometheus (básico)
PROM_VER=2.46.0
cd /tmp
wget https://github.com/prometheus/prometheus/releases/download/v${PROM_VER}/prometheus-${PROM_VER}.linux-amd64.tar.gz
tar zxvf prometheus-${PROM_VER}.linux-amd64.tar.gz
mv prometheus-${PROM_VER}.linux-amd64 /opt/prometheus

# Criar service
cat > /etc/systemd/system/prometheus.service <<'EOF'
[Unit]
Description=Prometheus

[Service]
ExecStart=/opt/prometheus/prometheus --config.file=/opt/prometheus/prometheus.yml
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Config básica prometheus.yml para monitorar as VMs internas
cat > /opt/prometheus/prometheus.yml <<'EOF'
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'nodes'
    static_configs:
      - targets: ['192.168.56.10:9100','192.168.56.11:9100','192.168.56.12:9100','192.168.56.13:9100']
EOF

systemctl daemon-reload
systemctl enable --now prometheus
