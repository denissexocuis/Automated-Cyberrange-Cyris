#!/bin/bash
# Automatiza los 3 pasos tras cada corrida de CyRIS:
#    1) instancia el rango con CyRIS
#    2) arregla permisos de las imágenes clonadas (chown)
#    3) arranca las VMs clonadas
#  Scope: qemu:///session.
#
#  El paso 2 es necesario en session: las imágenes clonadas quedan de
#  'root' (CyRIS las crea con sudo), pero QEMU corre como usuario, así
#  que sin el chown los clones fallan con "Permission denied".
#  (Adaptado del servicio social al proyecto.)
#
#  Uso normal:   ./init_cyberrange.sh [range_id] [archivo.yml]
#  Caso especial (cyris en otra ruta):
#       CYRIS_DIR=~/cyberrange/cyris ./init_cyberrange.sh 101 images/prueba.yml

set -u

RANGE_ID="${1:-101}"
YML="${2:-cyber_range.yml}"

# CyRIS vive dentro del repo (junto a este script), igual que lo clona instalar.sh.
# Para un caso especial (cyris en otra ubicación) exporta CYRIS_DIR antes de correr.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CYRIS_DIR="${CYRIS_DIR:-$SCRIPT_DIR/cyris}"
CYBER_RANGE_DIR="$CYRIS_DIR/cyber_range"

echo "==> CyRIS en: $CYRIS_DIR"
echo "==> 1/3 Instanciando el rango con CyRIS..."
python3 "$CYRIS_DIR/main/cyris.py" "$YML" "$CYRIS_DIR/CONFIG" || true

echo "==> 2/3 Arreglando permisos de las imágenes clonadas..."
sudo chown -R "$USER:$USER" "$CYBER_RANGE_DIR/$RANGE_ID/images/" 2>/dev/null

echo "==> 3/3 Arrancando las VMs clonadas..."
for dom in $(virsh --connect qemu:///session list --all --name | grep "_cr${RANGE_ID}_"); do
  echo "   arrancando $dom"
  virsh --connect qemu:///session start "$dom" 2>/dev/null
done

echo "==> Estado final del rango:"
virsh --connect qemu:///session list --all
