#!/usr/bin/env bash
# descarga los instaladores necesarios para preparar el nodo windows 7 segun la guia de cyris, corrido en Debian.

# luego se manda a la vm con servir_tools.sh

# Uso:
#   ./descargar_tools.sh            # baja a ~/win7-tools
#   ./descargar_tools.sh /ruta      # baja a /ruta

set -euo pipefail

DEST="${1:-$HOME/win7-tools}"
mkdir -p "$DEST"
cd "$DEST"

echo "[*] Descargando instaladores a: $DEST"
echo

# 1) .NET Framework 4.8 (offline) -- requisito base para WMF/choco/scripts
echo "[1/4] .NET Framework 4.8 (~110 MB)..."
wget -c "https://download.microsoft.com/download/f/3/a/f3a6af84-da23-40a5-8d1c-49cc10c8e76f/NDP48-x86-x64-AllOS-ENU.exe"

# 2) Windows Management Framework 5.1 (PowerShell 5.1) para Win7 x86 (~43 MB)
echo "[2/4] WMF 5.1 (PowerShell 5.1)..."
wget -c "https://download.microsoft.com/download/6/F/5/6F5FF66C-6775-42B0-86C4-47D41F2DA187/Win7-KB3191566-x86.zip"

# 3) OpenSSH para Windows (32-bit) -- canal de conexion de CyRIS
echo "[3/4] OpenSSH-Win32..."
wget -c "https://github.com/PowerShell/Win32-OpenSSH/releases/latest/download/OpenSSH-Win32.zip"

# 4) initif -- asigna la IP a cada clon segun su MAC
echo "[4/4] initif v0.1..."
wget -c "https://github.com/motya1121/initif/archive/refs/tags/v0.1.zip"

echo
echo "[*] Listo. Contenido de $DEST:"
ls -lh "$DEST"

echo
echo "[*] Verificacion de integridad de WMF 5.1 (x86):"
echo "    esperado: b2cc0fed2316fdd96f49467e4c92f59413f0f4c4"
echo -n "    obtenido: "; sha1sum Win7-KB3191566-x86.zip | awk '{print $1}'

echo
echo "[*] Siguiente paso: ./servir_tools.sh  y descarga desde Win7 (IE)."
