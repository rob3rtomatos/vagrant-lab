#!/bin/bash
set -eux

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y mariadb-server

# configura para escutar apenas na interface privada (opcional)
sed -i "s/^bind-address.*/bind-address = 0.0.0.0/" /etc/mysql/mariadb.conf.d/50-server.cnf || true
systemctl restart mariadb

# Cria BD e usuário de exemplo
mysql -e "CREATE DATABASE IF NOT EXISTS appdb;"
mysql -e "CREATE USER IF NOT EXISTS 'appuser'@'192.168.56.%' IDENTIFIED BY 'apppassword';"
mysql -e "GRANT ALL PRIVILEGES ON appdb.* TO 'appuser'@'192.168.56.%'; FLUSH PRIVILEGES;"
