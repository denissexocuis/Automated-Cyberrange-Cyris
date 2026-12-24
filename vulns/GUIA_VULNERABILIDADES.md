# Guía de vulnerabilidades

Cómo **agregar** las vulnerabilidades, cómo **acceder** a cada VM y cómo ver su **IP**.

---

A diferencia de hacerlo manual, con CyRIS se declaran la vulnerabilidad en el `cyber_range.yml` y CyRIS la **aplica sola** al instanciar. El flujo es:

1. Escribir el script de setup en `vulns/linux/NN_nombre/` (o `vulns/windows/`).
2. En `cyber_range.yml`, dentro del nodo correspondiente, subir el script con `copy_content`
   y **ejecutarlo** con `execute_program`.
3. `./reset_range.sh 101` → `./init_cyberrange.sh 101 ...` y listo: la vuln queda aplicada.

El acceso manual (consola / SSH / VNC) es solo para **verificar** que quedó, o para el
**pentest** en sí.

---

## 📁 Estructura

```
vulns/
├── GUIA_VULNERABILIDADES.md     # esta guía
├── linux/
│   ├── 00_plantilla/            # copiar esta carpeta para cada vuln
│   │   ├── setup.sh
│   │   └── README.md
│   ├── 01_sqli/
│   ├── 02_.../
│   └── ...                      # hasta cubrir las de Linux
└── windows/
    ├── 01_.../
    └── ...                      # las de Windows
```

Numerar cada vulnerabilidad (`01_`, `02_`, ...) para mantener un orden.

---

## Agregar una vulnerabilidad

### 1. Crea su carpeta (copia la plantilla)
```bash
cp -r vulns/linux/00_plantilla vulns/linux/03_cmd_injection
```
Edita su `setup.sh` (lo que instala/configura la vuln) y su `README.md` (qué es, cómo explotarla).

### 2. Declárarlo en `cyber_range.yml`
Dentro del nodo que corresponda (`linux-target` o `win-target`), en `tasks:`
```yaml
tasks:
  - copy_content:
    - src: /home/USUARIO/Automated-Cyberrange-Cyris/vulns/linux/03_cmd_injection/app.php
      dst: /tmp
    - src: /home/USUARIO/Automated-Cyberrange-Cyris/vulns/linux/03_cmd_injection/setup.sh
      dst: /root
  - execute_program:
    - program: /root/setup.sh
      interpreter: bash
```
Importante verificar la ruta de cada archivo.

### 3. Reinstanciar
```bash
CYRIS_DIR=~/cyberrange/cyris ./reset_range.sh 101
CYRIS_DIR=~/cyberrange/cyris ./init_cyberrange.sh 101 ~/cyberrange/cyris/images/cyber_range.yml
```

### Reglas que evitan errores
- `copy_content` → **`dst:` debe ser una CARPETA que YA exista** (`/tmp`, `/root`), nunca la ruta de
  un archivo. (CyRIS mete el archivo DENTRO de `dst`.)
- `execute_program` → **`program:` debe ser la ruta ABSOLUTA a un `.sh`**, nunca un comando suelto.
- `emulate_attack` (SSH brute, DoS) solo funciona en **CentOS 7**.
- En **Windows**, `install_package` usa **chocolatey** (ya viene en la imagen).

---

## 🔑 Cómo acceder a cada VM

Los clones se llaman `<nodo>_cr<range_id>_base`. Para el range `101`:
`linux-target_cr101_base` y `win-target_cr101_base`.

Usuario/contraseña de las bases: **`root` / `theroot`**.

### Nodo Linux (CentOS 7)
```bash
virsh --connect qemu:///session console linux-target_cr101_base
# login: root / theroot    (salir de la consola: Ctrl + ])
```
> En una Debian con escritorio (GUI) también se puede usar **virt-manager** (doble clic en la VM)
> en vez de la consola serial.

### Nodo Windows 7 — por pantalla gráfica (no tiene consola serial)
Depende de cómo corra Debian:

**Opción A — Debian con escritorio (GUI):** p. ej. instalada nativa con entorno gráfico. Es lo más
fácil, se abre la VM directo (sin túneles) con **virt-manager** (doble clic en la VM) o con
virt-viewer:
```bash
virt-viewer --connect qemu:///session win-target_cr101_base
# (si falta: sudo apt install virt-viewer)
```

**Opción B — Debian headless (sin GUI):** p. ej. en una VM o servidor sin escritorio. Se saca el
puerto VNC y se conecta desde otra máquina con GUI por un túnel SSH:
```bash
virsh --connect qemu:///session vncdisplay win-target_cr101_base   # te da el puerto (ej. :0 = 5900)
ssh -L 5900:127.0.0.1:5900 usuario@IP_DEBIAN                        # desde la máquina con GUI
vncviewer localhost:5900
```

### Por SSH (ambos, una vez que sabes la IP)
```bash
ssh root@<ip-de-la-vm>      # CentOS y Win7 tienen SSH (OpenSSH en el Win7)
```

---

## Cómo ver la IP de cada VM

La red del range es **192.168.122.0/24**. Formas de descubrir IPs (desde el host Debian):

```bash
# 1) Leases DHCP de la red default (las VMs que piden IP por DHCP aparecen aquí)
virsh --connect qemu:///system net-dhcp-leases default

# 2) Escaneo de la subred (muestra todo lo vivo)
sudo nmap -sn 192.168.122.0/24
# o:  sudo arp-scan --interface=virbr0 192.168.122.0/24

# 3) Desde dentro de la VM
#    CentOS (por consola):   ip a
#    Win7 (por VNC):         ipconfig
```

> 💡 El Win7 usa IP **estática por MAC** (initif): su 4º octeto = último octeto de su MAC (en decimal).
> Para el **pentest**, descubrir IPs con `nmap` desde la VM atacante **es parte del ejercicio**.
