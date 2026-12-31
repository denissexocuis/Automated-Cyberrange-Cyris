#!/bin/bash
# plantilla de setup de una vulnerabilidad
#
# copia la carpeta 00_plantilla a NN_nombre y edita el script
#
# aquí se instala o configura lo que hace vulnerable al nodo

set -e

echo "[*] Configurando vulnerabilidad: <nombre>"

# --- Ejemplo: desplegar una app web vulnerable ---
# cp /tmp/app.php /var/www/html/
# chmod 644 /var/www/html/app.php

# --- Ejemplo: crear un archivo con permisos débiles ---
# echo "flag{ejemplo}" > /home/usuario/flag.txt
# chmod 777 /home/usuario/flag.txt

# --- Ejemplo: arrancar un servicio ---
# systemctl enable --now vsftpd

echo "[*] Listo."

# esto solo es ejemplo base
