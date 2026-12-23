#!/bin/bash
# Limpia por completo un rango antes de reintentar:
#  dominios base, clones y bridges huérfanos. Scope: qemu:///session.
#  (Adaptado del servicio social al cyber range del proyecto.)

set -u

RANGE_ID="${1:-101}"
CYBER_RANGE_DIR="$HOME/cyris/cyber_range"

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
