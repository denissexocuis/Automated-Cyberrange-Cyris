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


# NFS, network file system
# https://hacktricks.wiki/network-services-pentesting/nfs-service-pentesting.html
# https://soltia.net/blog/configurar-nfs-en-linux-guia-segura-paso-a-paso/
# su mala configuración clásica consiste en exportar directorios a cualquier IP con escritura habilitada y sin restringir privilegios de administrador, este es nativo entre sistemas Unix/Linux

yum install -y nfs-utils >/dev/null 2>&1 || true # instalar nfs

# crear la carpeta compartida y darle permisos abiertos
mkdir -p /srv/nfs_compartido
chmod 777 /srv/nfs_compartido

# configurar /etc/exports con mala configuración
echo "/srv/nfs_compartido *(rw,sync,no_root_squash,no_subtree_check)" >> /etc/exports
# no_root_squash hace que el root del cliente conserve privilegios de root en el recurso compartido; si hay escritura, facilita tomar el control del servidor
# exportar a * rangos de IP
# combinar rw con directorios 777 sin mapeo adecuado

# aplicar la exportación y encender el servicio
exportfs -ra 2>/dev/null || true  # aplica lo de /etc/exports
systemctl enable --now rpcbind nfs-server >/dev/null 2>&1 || true  # en CentOS 7 el servicio es nfs-server

# abrir NFS en el firewall
firewall-cmd --permanent --add-service=nfs 2>/dev/null || true
firewall-cmd --permanent --add-service=mountd 2>/dev/null || true
firewall-cmd --permanent --add-service=rpc-bind 2>/dev/null || true
firewall-cmd --reload 2>/dev/null || true

# una buena configuración sería:
#   /srv/nfs_compartido 192.168.1.0/24(ro,root_squash,sync), solo una red, solo lectura, con root_squash
#   nunca usar no_root_squash ni exportar a *  (ese es el fallo)
 

# RDP, remote dektop protocol, seion gráfica remota
# https://calcomsoftware.com/rds-configuration-hardening-guide/
yum install -y epel-release 2>/dev/null || true
yum install -y xrdp 2>/dev/null || true
systemctl enable xrdp 2>/dev/null || true
systemctl start xrdp  2>/dev/null || true # instalando paquetes necesarios y rdp

# abrir el puerto 3389/TCP
firewall-cmd --add-port=3389/tcp --permanent 2>/dev/null || true
firewall-cmd --reload 2>/dev/null || true

# reiniciar el server xrdp para que tengan efectos los cambios
systemctl restart xrdp 2>/dev/null || true


# SSH, secure shell puede tener vulnerabilidad si no se configura correctamente
# https://tuxcare.com/blog/secure-centos-7/

yum install openssh openssh-server openssh-clients openssl-libs >/dev/null 2>&1 || true # instalar el servicio ssh, aunque centos ya lo ttrae

#la conf se encuentra en /etc/ssh/sshd_config, ahi se configura para la vulnerabilidad
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config          # permite entrar directo como root
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config  # permite fuerza bruta de contraseñas
sed -i 's/^#\?PermitEmptyPasswords.*/PermitEmptyPasswords yes/' /etc/ssh/sshd_config # acepta cuentas sin contraseña
systemctl restart sshd 2>/dev/null || true # reiniciar el servicio


# buenas prácticas serían cambiar el puerto 22 a otro, utilizar el protocolo 2


echo "[*] Listo"
