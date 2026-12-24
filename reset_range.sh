#!/bin/bash
# Limpia por completo un rango antes de reintentar:
#  dominios base, clones y bridges huérfanos. Scope: qemu:///session.
#  (Adaptado del servicio social al cyber range del proyecto.)
#
#  Uso normal:   ./reset_range.sh [range_id]
#  Caso especial (cyris en otra ruta):
#       CYRIS_DIR=~/cyberrange/cyris ./reset_range.sh 101

set -u

RANGE_ID="${1:-101}"

# Misma lógica de ruta que init_cyberrange.sh: por defecto cyris dentro del repo,
# override con CYRIS_DIR para casos especiales.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CYRIS_DIR="${CYRIS_DIR:-$SCRIPT_DIR/cyris}"
CYBER_RANGE_DIR="$CYRIS_DIR/cyber_range"

# >>> AJUSTA esto a los guest_id de tu cyber_range.yml <<<
VMS="linux-target win-target"

echo "==> Limpiando rango $RANGE_ID ..."

for vm in $VMS; do
  # imagen base
  virsh --connect qemu:///session destroy  "${vm}_cr${RANGE_ID}_base" 2>/dev/null
  virsh --connect qemu:///session undefine "${vm}_cr${RANGE_ID}_base" 2>/dev/null
  # todos los clones de ese guest
  for dom in $(virsh --connect qemu:///session list --all --name | grep "^${vm}_cr${RANGE_ID}_"); do
    virsh --connect qemu:///session destroy  "$dom" 2>/dev/null
    virsh --connect qemu:///session undefine "$dom" 2>/dev/null
  done
done

# Bridges huérfanos del rango (br<RANGE_ID>-...)
for br in $(ip -o link show type bridge | awk -F': ' '{print $2}' | grep "^br${RANGE_ID}-"); do
  echo "   borrando bridge $br"
  sudo ip link delete "$br" 2>/dev/null
done

# Carpeta del rango (protegido para no borrar de más)
sudo rm -rf "${CYBER_RANGE_DIR:?}/${RANGE_ID}"

echo "==> Rango $RANGE_ID limpio. Dominios restantes en libvirt:"
virsh --connect qemu:///session list --all
echo "==> Puentes restantes:"
ip -o link show type bridge
