#!/bin/bash

# vulnerabilidad 6
# Recursos compartidos inseguros (SMB/NFS/RDP/SSH mal configurados)
# fuentes: https://modolinux.com/smb-conf-configuracion-samba/
set -e

# la configuración típica de auditoría incluye acceso anónimo y permisos de escritura abiertos, protocolo antiguo y exposición de rutas sensibles o enlaces simbólicos

echo "[*] Configurando vulnerabilidad: Movimiendo Lateral"

# SAMBA
yum install -y samba samba-client >/dev/null 2>&1 || true # instalar samba primero

# crear carpeta de backup
# en entornos reales, las carpetas de respaldo suelen olvidarse con permisos abiertos y tienen datos sensibles de otros servidores
mkdir -p /srv/backup


#este archivo es el que dejaron con credenciales de Windows, el otro nodo
cat > /srv/backup/credenciales_windows.txt <<'EOF'
# Respaldo de accesos (NO BORRAR) - empresa.intra
# Equipo Windows
usuario:  soporte
password: 123456
nota:     es admin local, sirve para RDP/SMB
EOF
chmod 644 /srv/backup/credenciales_windows.txt
# el archivo de credenciales_windows.txt permite que el atacante salte del servidor linux al equipo windows mediante RDP o SMB

# meter en la configuración de SMB el acceso anónimo y permisos, para que se pueda acceder ahi sin autenticación
# la mala configuración de samba viene de aquí, 
cat >> /etc/samba/smb.conf <<'EOF'
[backup]
   path = /srv/backup
   browseable = yes
   read only = yes
   guest ok = yes
EOF
# si se usa guest ok = yes, se exponen archivos sin autenticación

# una buena configuración sería:
# security = user, requiere que los usuarios tengan una cuenta en el servidor
# hosts allow = 192.168.1. 127.:, seguirdad a nivel de red
# quitar el guest ok = yes y browseable = yes


# permitir invitados desde global, es decir, si alguien intenta entrar con un usuario que no existe, samba lo tratará como invitado
sed -i '/^\[global\]/a \   map to guest = Bad User' /etc/samba/smb.conf 2>/dev/null || true

systemctl enable --now smb nmb >/dev/null 2>&1 || true # activa daemons de smb y nmb
firewall-cmd --add-service=samba --permanent 2>/dev/null || true  # permite trafico de samba desde el firewall, permite trafico entrante hacia los puertos 139/445 tcp y 137/138 upd de samba
firewall-cmd --reload 2>/dev/null || true # recarga la conf de firewall para aplicar la regla

echo "[*] Listo"
