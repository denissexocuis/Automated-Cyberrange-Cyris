# Vulnerabilidad 02 Binario SUID root (escalada de privilegios)
# Nodo: linux-target (CentOS 7)
# CyRIS corre este script DENTRO de la VM (vía execute_program), como root.
set -e

echo "[*] Configurando vuln 02: binario SUID root..."

# Copia de bash marcada con bit SUID -> cualquiera que lo ejecute corre como root
cp /bin/bash /usr/local/bin/backup
chmod 4755 /usr/local/bin/backup

echo "[*] Listo: /usr/local/bin/backup es SUID root."
echo "    Exploit:  /usr/local/bin/backup -p   ->   shell con euid=0 (root)"
