#!/bin/bash
set -eux

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y fail2ban auditd unattended-upgrades apt-listchanges

# Habilita atualizações automáticas de segurança
dpkg-reconfigure -f noninteractive unattended-upgrades || true

# Exemplo de jail simples para ssh
cat > /etc/fail2ban/jail.d/defaults-debian.conf <<'EOF'
[sshd]
enabled = true
EOF
systemctl enable --now fail2ban
systemctl enable --now auditd

# (opcional) instale Suricata ou outras ferramentas IDS/IPS conforme necessidade
# apt-get install -y suricata
