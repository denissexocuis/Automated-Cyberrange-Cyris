#!/usr/bin/env bash
#  dependencias KVM/libvirt + CyRIS + parcha HOST-PREPARE.sh + CONFIG.

#  DISCLAIMER: CyRIS está oficialmente soportado en Ubuntu. Debian no es una
#  combinación oficialmente probada, pero comparte apt y QEMU/KVM/libvirt, así
#  que funciona con los ajustes de abajo (probados en servicio social).

set -uo pipefail

CYRIS_USER="${SUDO_USER:-$USER}"
CYRIS_HOME="$(getent passwd "$CYRIS_USER" | cut -d: -f6)"

# CyRIS se clona DENTRO de este repo (junto a instalar.sh), no en el home.
# Asi la carpeta 'cyris' queda en el mismo lugar que el git clone del repo,
# sin importar donde lo clonen (se calcula desde la ubicacion del script).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CYRIS_DIR="$SCRIPT_DIR/cyris"
RANGE_DIR="$CYRIS_DIR/cyber_range"

if [[ $EUID -ne 0 ]]; then
  echo "Corre:  sudo ./instalar.sh" ; exit 1
fi
echo "==> Usuario CyRIS: $CYRIS_USER   (home: $CYRIS_HOME)"

# Dependencias
# en Debian 'qemu-kvm' se resuelve a 'qemu-system-x86';
# e instalamos 'python3-psutil' por APT (si no, HOST-PREPARE.sh falla por PEP 668).
echo "==> Instalando dependencias..."
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y \
  qemu-system-x86 qemu-utils libvirt-daemon-system libvirt-clients \
  bridge-utils virtinst libguestfs-tools \
  python3 python3-pip python3-venv python3-psutil \
  git sshpass tcpreplay wget curl sudo openssh-client net-tools

# Grupos y permisos
# en Debian el grupo es 'libvirt' (NO 'libvirtd' como Ubuntu).
echo "==> Verificando grupo libvirt..."; getent group | grep -i libvirt || true
usermod -aG libvirt,kvm "$CYRIS_USER" || true

# sudo sin contraseña (CyRIS no sabe pedir la contraseña a media instanciación)
echo "$CYRIS_USER ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/90-cyris-$CYRIS_USER
chmod 440 /etc/sudoers.d/90-cyris-$CYRIS_USER

systemctl enable --now libvirtd

# Asegurar la red por defecto de libvirt (192.168.122.0/24).
# Es la red que usa el range y la que coincide con el initif del nodo Windows 7.
# Se maneja en scope SYSTEM (por eso --connect qemu:///system; el script corre como root).
echo "==> Asegurando red libvirt 'default' (192.168.122.0/24)..."
virsh --connect qemu:///system net-autostart default 2>/dev/null || true
virsh --connect qemu:///system net-start default 2>/dev/null || true

# Permitir que las VMs en scope SESSION se conecten a los bridges mediante
# qemu-bridge-helper. Sin esto, arrancar un clon falla con:
#   "failed to parse default acl file" o "access denied by acl file".
# Se usa 'allow all' porque CyRIS crea bridges dinamicos por range (br<id>-<net>),
# no solo virbr0. En un lab aislado esto es seguro.
echo "==> Configurando qemu-bridge-helper (scope session)..."
mkdir -p /etc/qemu
grep -qxF 'allow all' /etc/qemu/bridge.conf 2>/dev/null || echo 'allow all' >> /etc/qemu/bridge.conf
chmod 644 /etc/qemu/bridge.conf
chmod u+s /usr/lib/qemu/qemu-bridge-helper 2>/dev/null || true

# Scope SESSION: virsh/virt-install usan
# qemu:///session por defecto. Las VMs corren como tu usuario, sin root.
# (Usa los scripts correr_rango.sh / reset_range.sh para el flujo de session.)
install -d -m 755 -o "$CYRIS_USER" -g "$CYRIS_USER" "$CYRIS_HOME/.config/libvirt"
echo 'uri_default = "qemu:///session"' > "$CYRIS_HOME/.config/libvirt/libvirt.conf"
chown "$CYRIS_USER:$CYRIS_USER" "$CYRIS_HOME/.config/libvirt/libvirt.conf"

# Llaves SSH
if [[ ! -f "$CYRIS_HOME/.ssh/id_rsa" ]]; then
  echo "==> Generando llaves SSH..."
  sudo -u "$CYRIS_USER" ssh-keygen -t rsa -b 2048 -N "" -f "$CYRIS_HOME/.ssh/id_rsa"
  sudo -u "$CYRIS_USER" bash -c "cat '$CYRIS_HOME/.ssh/id_rsa.pub' >> '$CYRIS_HOME/.ssh/authorized_keys'"
  chmod 600 "$CYRIS_HOME/.ssh/authorized_keys"
fi

# Clonar CyRIS
if [[ ! -d "$CYRIS_DIR" ]]; then
  echo "==> Clonando CyRIS..."
  sudo -u "$CYRIS_USER" git clone https://github.com/cyb3rlab/cyris.git "$CYRIS_DIR"
else
  echo "==> CyRIS ya existe en $CYRIS_DIR."
fi

# Dependencias Python (fix : --break-system-packages por PEP 668)
if [[ -f "$CYRIS_DIR/requirements.txt" ]]; then
  echo "==> Instalando dependencias Python de CyRIS..."
  sudo -u "$CYRIS_USER" pip3 install --user --break-system-packages -r "$CYRIS_DIR/requirements.txt" \
    || sudo -u "$CYRIS_USER" pip3 install --user -r "$CYRIS_DIR/requirements.txt"
fi

# CyRIS importa boto3 (SDK de AWS) al inicio de cyris.py aunque uses solo KVM.
# Si falta, truena con "No module named 'boto3'". Lo instalamos explícito.
echo "==> Instalando boto3 (lo requiere cyris.py aunque no uses AWS)..."
sudo -u "$CYRIS_USER" pip3 install --user --break-system-packages boto3 \
  || sudo -u "$CYRIS_USER" pip3 install --user boto3

# Parchar y correr HOST-PREPARE.sh
# Fixes :
#  - 'pip3 install python3-psutil' usa un nombre de APT (no PyPI) y Debian bloquea
#    pip (PEP 668). Ya lo instalamos por apt arriba
#  - 'libvirt-bin' y 'ubuntu-vm-builder' NO existen en Debian: el script tira E:
#    pero continúa; se ignoran sin problema.
if [[ -f "$CYRIS_DIR/HOST-PREPARE.sh" ]]; then
  echo "==> Parchando HOST-PREPARE.sh para Debian..."
  sed -i 's/.*pip3 install python3-psutil.*/echo "python3-psutil ya instalado via apt (fix Debian)"/' \
    "$CYRIS_DIR/HOST-PREPARE.sh"
  echo "==> Ejecutando HOST-PREPARE.sh..."
  ( cd "$CYRIS_DIR" && sudo -u "$CYRIS_USER" bash HOST-PREPARE.sh ) \
    || echo "   (Terminó con avisos. Normales en Debian: libvirt-bin / ubuntu-vm-builder no existen, se ignoran.)"
fi

# Generar CONFIG
echo "==> Generando CONFIG..."
mkdir -p "$RANGE_DIR"; chown -R "$CYRIS_USER:$CYRIS_USER" "$RANGE_DIR"
cat > "$CYRIS_DIR/CONFIG" <<EOF
[config]
cyris_path = $CYRIS_DIR/
cyber_range_dir = $RANGE_DIR/
gw_mode = off
EOF
chown "$CYRIS_USER:$CYRIS_USER" "$CYRIS_DIR/CONFIG"

cat <<EOF

 CyRIS instalado en: $CYRIS_DIR   (CONFIG listo)

 Cierra sesión y vuelve a entrar (para que apliquen los grupos libvirt/kvm).

 Verifica antes de seguir:
   virsh list --all                       # sin error de permisos
   egrep -c '(vmx|svm)' /proc/cpuinfo     # > 0
   virsh --connect qemu:///system net-list  # 'default' activa (192.168.122.0/24)

 Coloca tus imágenes base en  images/  y lanza el range:
   python3 $CYRIS_DIR/main/cyris.py  cyber_range.yml  $CYRIS_DIR/CONFIG

 Destruir:
   python3 $CYRIS_DIR/main/range_cleanup.py  <range_id>  $CYRIS_DIR/CONFIG
EOF
