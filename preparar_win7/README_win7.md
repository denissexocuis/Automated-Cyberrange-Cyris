# Preparación del nodo Windows 7

Esta carpeta **documenta el proceso que se siguió** para construir la **imagen base de
Windows 7** del cyber range, sobre el host **Debian 13**. No es una guía que los compañeros
deban ejecutar: ellos solo **descargan `basevm_win7.tgz` del Drive** y la extraen. Queda como
**registro técnico** del cómo se armó (útil para el reporte y la defensa del proyecto).

## ¿Por qué estos componentes?

CyRIS configura cada VM de forma remota (crea cuentas, pone IPs, instala software, clona). Para
eso necesita un canal y herramientas dentro de la VM. A diferencia de CentOS 7 (que ya trae SSH,
gestor de paquetes y Python de fábrica), un Windows 7 "pelón" no podía ser gestionado
remotamente por CyRIS, así que se le **agregaron** estos componentes:

| Componente | Para qué sirve |
|---|---|
| **OpenSSH** | Canal de conexión: CyRIS entra por SSH a ejecutar tareas. Win7 no trae servidor SSH. |
| **initif** | Red: asigna la IP a cada clon según su MAC al arrancar. |
| **.NET 4.8 + PowerShell 5.1 (WMF)** | Base: OpenSSH, chocolatey y los scripts de CyRIS necesitan PowerShell moderno (Win7 trae el 2.0). |
| **chocolatey** | Instalador de paquetes (equivalente a `apt`), usado por la tarea `install_package`. |
| **usuario `root` / `theroot`** | Credencial fija con la que CyRIS se conecta la primera vez. |

## Imagen base de partida

- **ISO:** Windows 7 Ultimate SP1 x86 (English), original de Microsoft.
- **Verificación de integridad (SHA-1):** `65fce0f445d9bf7e78e43f17e441e08c63722657`
  - Se verificó con `sha1sum` antes de usarla (regla: confiar en el hash, no en la página).
- Se eligió **Ultimate x86** por ser ligera (VM anidada) y porque CyRIS soporta oficialmente `windows.7`.

---

## Paso 1 — Creación de la VM e instalación de Windows 7 (host Debian, CLI)

Se creó la VM con `virt-install`:

```bash
virt-install \
  --connect qemu:///session \
  --name win7-base \
  --ram 2048 --vcpus 2 \
  --disk path=$HOME/cyberrange/cyris/images/win7.qcow2,size=30,format=qcow2,bus=sata \
  --cdrom $HOME/cyberrange/cyris/images/Win7_Ult_SP1_English_x32.iso \
  --os-variant win7 \
  --network user,model=e1000 \
  --graphics vnc,listen=127.0.0.1 \
  --noautoconsole
```

- Se usó `bus=sata` y `model=e1000` porque Win7 no trae drivers virtio, así ve disco y red.
- La pantalla se vio por VNC (puerto obtenido con `virsh --connect qemu:///session vncdisplay win7-base`):
  desde una máquina con GUI se hizo `ssh -L 5900:127.0.0.1:5900 usuario@debian` y luego `vncviewer localhost:5900`.
- En la instalación se eligió **Custom** → disco de 30 GB, usuario **`root`**, y product key **vacío**
  (sin activar; 30 días de gracia, suficiente para el lab).

## Paso 2 — Paso de los instaladores a Windows 7

En el **host Debian** se ejecutó:
```bash
./descargar_tools.sh        # bajó los 4 instaladores a ~/win7-tools
./servir_tools.sh           # levantó http://0.0.0.0:8000/
```
En **Windows 7** (Internet Explorer) se abrió `http://10.0.2.2:8000/` y se descargaron los 4
archivos (al Escritorio).

> Se usó HTTP plano porque IE8 es muy viejo para las páginas HTTPS modernas de Microsoft, y porque
> Win7 aún no tenía SSH. `10.0.2.2` es el host visto desde la red usermode de QEMU (si no, se usa
> la IP del "Default Gateway" de `ipconfig`).

## Paso 3 — Instalación de los componentes (dentro de Windows 7, EN ORDEN)

> El orden importa: WMF necesita .NET, y .NET 4.8 necesita el soporte SHA-2. Se respetó esa secuencia.

**3.0 — Contraseña del usuario.** En `cmd` como administrador:
```cmd
net user root theroot
```

**3.1 — Habilitar SHA-2 (obligatorio antes de .NET).** Un Windows 7 recién instalado NO sabe
validar firmas SHA-2, y los instaladores modernos (.NET 4.8) las usan. Sin esto, .NET 4.8 falla
con *"A certificate chain could not be built to a trusted root authority"*. Se instalaron estos 2
updates (bajados del Microsoft Update Catalog en un navegador moderno — IE8 no puede):
- `Windows6.1-KB4490628-x86.msu`  (Servicing Stack Update) → reinicio
- `Windows6.1-kb4474419-v3-x86.msu`  (soporte SHA-2) → reinicio

**3.2 — .NET Framework 4.8.** Doble clic en `NDP48-x86-x64-AllOS-ENU.exe`, aceptar, reiniciar.
(Ya con SHA-2, instaló sin el error del certificado.)

**3.3 — PowerShell 5.1 (WMF).** Se descomprimió `Win7-KB3191566-x86.zip`. En `cmd` como
administrador (PowerShell bloquea scripts por defecto, por eso el bypass):
```cmd
powershell -ExecutionPolicy Bypass -File "C:\...\Win7-KB3191566-x86\Install-WMF5.1.ps1"
```
Reinicio. (Requiere .NET 4.5.2+, ya cubierto por 4.8.)

**3.4 — OpenSSH.** Se descomprimió `OpenSSH-Win32.zip` y se movió su contenido a `C:\OpenSSH`
(quedando `C:\OpenSSH\install-sshd.ps1`). En `cmd` como admin:
```cmd
powershell -ExecutionPolicy Bypass -File C:\OpenSSH\install-sshd.ps1
netsh advfirewall firewall add rule name="SSHD" dir=in action=allow protocol=TCP localport=22
net start sshd
sc config sshd start= auto
```
Se verificó con `sc query sshd` (STATE: RUNNING).

**3.5 — initif.** Se descomprimió `v0.1.zip` y se movió el contenido a `C:\CyberRange\initif`
(quedando `C:\CyberRange\initif\initif_win.ps1`).
- Se confirmó que `initif.conf` dijera: `eth0 192.168.122.0/24 ZZ:ZZ` (ajustando la subred a la del range si aplica).
- En `gpedit.msc` → Computer Configuration → Windows Settings → Scripts → **Startup**
  → pestaña **PowerShell Scripts** → **Add** → `C:\CyberRange\initif\initif_win.ps1`.
- Se anotó la MAC, se reinició y se confirmó que el 4º octeto de la IP = último octeto de la MAC (en decimal).

> ⚠️ Tras initif, Windows pone IP estática de la red del range (192.168.122.x) y pierde internet en
> la red de instalación (usermode 10.0.2.x). Es ESPERADO. Para el siguiente paso (chocolatey, que
> necesita internet) se regresó temporalmente a DHCP:
> `netsh interface ip set address name="Local Area Connection" source=dhcp` + `ipconfig /renew`.
> En el siguiente reinicio initif vuelve a poner la estática (correcto para el range).

**3.6 — chocolatey.** En PowerShell como administrador (con TLS 1.2, que Win7 no activa solo):
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = 3072   # TLS 1.2
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```
Se verificó con `choco`.

## Paso 4 — Conversión en imagen base de CyRIS (host Debian)

Se apagó Windows de forma limpia y luego:
```bash
# compactar el disco (quita espacio vacío) y dejarlo como imagen base
qemu-img convert -O qcow2 -c \
  ~/cyberrange/cyris/images/win7.qcow2 \
  ~/cyberrange/cyris/images/basevm_win7
rm ~/cyberrange/cyris/images/win7.qcow2

# generar el XML (CyRIS necesita disco + .xml con el mismo nombre base)
virsh --connect qemu:///session dumpxml win7-base \
  > ~/cyberrange/cyris/images/basevm_win7.xml
```
Se editó `basevm_win7.xml` para que `<source file='...'>` apuntara a `.../images/basevm_win7`, se
le quitó el `<uuid>` y se cambió la interfaz a `bridge` (virbr0).

> También se **horneó la llave pública del proyecto** dentro de la imagen (en
> `administrators_authorized_keys`), para que CyRIS pueda entrar por SSH. El detalle está en el
> README principal, sección *Llave SSH del proyecto*.

**Empaquetado para el Drive** (igual que `basevm.tgz` del CentOS 7):
```bash
cd ~/cyberrange/cyris/images
tar czvf basevm_win7.tgz basevm_win7 basevm_win7.xml
# subir basevm_win7.tgz al Drive compartido
```

## Paso 5 — Apuntarla en el YAML

```yaml
- id: win-target
  basevm_host: host_1
  basevm_config_file: /home/denixo/cyberrange/cyris/images/basevm_win7.xml
  basevm_type: kvm
  basevm_os_type: windows.7
  tasks:
    ...
```

---

> Los compañeros **NO rehacen** este proceso: solo descargan `basevm_win7.tgz` del Drive y lo
> extraen en `images/`. Todo lo de arriba queda como **registro** de cómo se construyó la imagen
> (por si hubiera que reconstruirla y para documentar el trabajo en el reporte).
