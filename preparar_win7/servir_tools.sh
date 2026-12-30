#!/usr/bin/env bash
# pasar los instaladores a la vm de windows 7 sin necesidad de ssh

# Funciona porque la VM usa red usermode de QEMU (--network user): Win7 ve al
# host Debian en la IP del gateway (normalmente 10.0.2.2).
#
# Uso:
#   ./servir_tools.sh               # sirve ~/win7-tools en el puerto 8000
#   ./servir_tools.sh /ruta 8080    # sirve /ruta en el puerto 8080
#
# En Windows 7 (Internet Explorer), abre:
#   http://10.0.2.2:8000/
set -euo pipefail

DEST="${1:-$HOME/win7-tools}"
PORT="${2:-8000}"

cd "$DEST"
echo "[*] Sirviendo '$DEST' en http://0.0.0.0:${PORT}/"
echo "[*] En Windows 7 (IE) abre:  http://10.0.2.2:${PORT}/"
echo "[*] Ctrl+C para detener."
echo
python3 -m http.server "$PORT"
