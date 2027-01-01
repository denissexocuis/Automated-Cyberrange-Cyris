#!/bin/bash
# Vulenrabilidad: Denegación de Servicio (Ping Flood)

set -e

echo "[*] Configurando vulnerabilidad: Denegación de Servicio (Ping Flood)"

# bandera de la vulnerabilidad
export FLAG=$(echo 'flag{P!N6_F100D}' | base64)

# configura el rate-limit para que procese las peticiones ICMP de manera inmediata
sudo tee /etc/sysctl.d/99-dos-poc.conf > /dev/null <<'EOF'
# Para Ping Floods
net.ipv4.icmp_ratelimit = 1
net.ipv4.icmp_ratemask = 0

net.ipv4.conf.all.rp_filter = 0
net.ipv4.conf.default.rp_filter = 0

EOF

printf '# La clave es %s\n' $FLAG | sudo tee -a /etc/sysctl.d/99-dos-poc.conf

# actualiza las variables de rate-limit
sudo sysctl -p /etc/sysctl.d/99-dos-poc.conf

# eliminar las reglas de firewall predeterminadas que bloqueen paquetes ICMP
INPUT_ICMP_RULE=$(sudo iptables -L INPUT --line-numbers | grep icmp | awk '{print $1}')
FORWARD_ICMP_RULE=$(sudo iptables -L FORWARD --line-numbers | grep icmp | awk '{print $1}')

sudo iptables -D INPUT $INPUT_ICMP_RULE
sudo iptables -D FORWARD $INPUT_ICMP_RULE

echo "[*] Listo."
