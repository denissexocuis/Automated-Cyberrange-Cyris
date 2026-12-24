# Automated-Cyberrange-Cyris
Proyecto en equipo para la EE Pentesting, Universidad Veracruzana.

Construcción de un cyberrange híbrido orquestado con el framework **CyRIS** sobre KVM, más un dispositivo hardware "BlueDucky".
Este cyberrange cuenta con 16 vulnerabilidades intencionales.

> ⚠️ **Entorno aislado, datos ficticios, sin malware real ni propagable.** Uso exclusivo del
> laboratorio académico.

---

### ¿Qué es CyRIS y por qué es distinto?

**CyRIS** viene de las siglas Cyber Range Instantiation System creado por Cybersecurity Research Lab, JAIST, Japón.
Este es un orquestador de cyberrange, lo único que se necesita es:
1. una descripción del cyberrange en **YAML**
2. imágenes base de las VMs

Así, se construye un cyberrange completo.

CyRIS clona las VMs, arma la red, crea cuentas, instala software, despliega archivos, emula malware/ataques, genera logs y PCAP y lo destruye con un comando.

#### Comparación con otras herramientas
CyRIS hace:
- Virtualización completa en KVM/QEMU: aísla a nivel de VM, más fuerte que contenedores, que comparten el kernel del host.
- Levanta Linux + Windows: CentOS 7 / Windows 7; Podman/Docker no corren un Windows
- Tasks de seguridad nativas: genera malware dummy no propagable, ataques, logs y PCAP.
- Levantar y destruir: Automatización e IaC completa.

---

## Requisitos

| Recurso | Mínimo / Recomendado |
|---|---|
| **SO** | Debian 13 (Trixie), nativo o en VM. Otros SO → vía Vagrant (Opción 1). |
| **CPU** | Con virtualización (VT-x / AMD-V). Si corres Debian en VM → activar **nested KVM**. |
| **RAM** | 8 GB mínimo (más si corres varios nodos a la vez). |
| **Disco** | **~25-30 GB libres para 2 nodos** |
| **Red** | Internet (para instalar dependencias y preparar imágenes). |

> **Nota:** las imágenes base son **ligeras** (`qcow2` thin/comprimido: Win7 ~3.6 GB,
> CentOS ~unos GB). El disco "virtual" de la VM (p. ej. 30 GB) **no es espacio real usado** — solo
> crece con lo que la VM escribe. El grueso del espacio se usa en la **instanciación**: CyRIS
> **copia** cada base por clon (≈ mismo tamaño que la base), ~15-20 GB para 2 nodos. Si tu disco
> root es chico, manda `cyris/images/` (bases **y** clones vía `cyber_range/`) a un **disco aparte**.


---

## DISCLAIMER

> CyRIS está **oficialmente soportado en Ubuntu** (según su guía). Nuestro equipo lo **adaptó y
> validó en DEBIAN 13 (Trixie)**. La instanciación está probada en ese entorno. En otras distros
> puede requerir ajustes.

---

## Instalación paso a paso

### 1. Clona el repo
```bash
git clone <URL-del-repo> Automated-Cyberrange-Cyris
cd Automated-Cyberrange-Cyris
```

### 2. Dale permisos a los scripts
```bash
chmod +x *.sh
```

### 3. Instala CyRIS + dependencias
```bash
sudo ./instalar.sh
```
Esto instala KVM/libvirt + dependencias, parcha lo de Debian, instala `boto3`, asegura la red
`default` (192.168.122.0/24), y **clona CyRIS DENTRO del repo** (carpeta `./cyris`).

### 4. Cierra sesión y vuelve a entrar
(Para que apliquen los grupos `libvirt` y `kvm`.)

### 5. Verifica
```bash
virsh list --all                          # sin error de permisos
egrep -c '(vmx|svm)' /proc/cpuinfo        # > 0  (virtualización activa)
virsh --connect qemu:///system net-list   # 'default' activa (192.168.122.0/24)
```

### 6. Descarga las imágenes base (del Drive) y extráelas
Las imágenes base pesan GB, así que **NO están en git** — se descargan del **Drive compartido** del
equipo. Colócalas en `cyris/images/` y extráelas:
```bash
cd cyris/images
# baja del Drive:  basevm.tgz (CentOS 7)  y  basevm_win7.tgz (Windows 7)
tar xzf basevm.tgz
tar xzf basevm_win7.tgz
cd ../..
```
Cada `.tgz` trae el **disco** + su **`.xml`**.

## ⚠️ IMPORTANTE AJUSTAR ⚠️ 
> **Ajustes por persona** en los `.xml` extraídos:
> 1. La ruta `<source file='...'>` debe apuntar a **tu** ruta real del disco.
> 2. En `basevm.xml` (CentOS), si el emulador apunta a `/usr/bin/kvm-spice` (ruta de CentOS que
>    no existe en Debian), cámbialo a `/usr/bin/qemu-system-x86_64`:
>    ```bash
>    sed -i 's#<emulator>[^<]*</emulator>#<emulator>/usr/bin/qemu-system-x86_64</emulator>#' cyris/images/basevm.xml
>    ```

### 7. Ajusta el `cyber_range.yml`
Edita el usuario (`account`) y las rutas `.xml` de tus imágenes para que coincidan con tu máquina.

---

## Levantar el cyberrange
```bash
./init_cyberrange.sh 101 cyris/images/cyber_range.yml
```
Hace 3 pasos: **(1)** instancia con CyRIS → **(2)** arregla permisos de los clones (`chown`, necesario
en scope `session`) → **(3)** arranca las VMs clonadas.

## Destruir / reiniciar
```bash
./reset_range.sh 101
```
Limpia dominios base, clones y bridges huérfanos del range `101`.

> Ambos scripts usan `cyris/` dentro del repo por defecto. Si tu CyRIS está en otra ruta, antepón
> `CYRIS_DIR=/ruta/a/cyris` al comando.

---

## Cómo agregar vulnerabilidades

Las vulnerabilidades se definen como **tasks** dentro de cada nodo (`guest_settings`) en el
`cyber_range.yml`. El patrón: **subes** tus archivos/scripts con `copy_content` y los
**ejecutas** con `execute_program`.

- Pon tus scripts de vulnerabilidad en `vulns/`.
- En el YAML, `copy_content` los sube y `execute_program` los corre.
- Tras editar el YAML:  `./reset_range.sh 101` → `./init_cyberrange.sh 101 ...` para reintentar limpio.


### Tipos de task más usados
```yaml
tasks:
  # Crear una cuenta débil
  - add_account:
    - account: admin
      passwd: 123456

  # Instalar un servicio (usa el gestor del SO: apt / yum / choco en Windows)
  - install_package:
    - package_manager: apt
      name: vsftpd

  # Subir archivos (web app vulnerable, configs, scripts de setup)
  - copy_content:
    - src: /ruta/local/app_vulnerable.php
      dst: /tmp
    - src: /ruta/local/setup_vuln.sh
      dst: /root

  # Ejecutar un script de setup
  - execute_program:
    - program: /root/setup_vuln.sh
      interpreter: bash

  # Emular un ataque (SSH brute, DoS)  -- SOLO CentOS 7
  - emulate_attack:
    - attack_type: ssh_attack
      target_account: root
      attempt_number: 100
```

### Reglas que evitan errores
- **`copy_content` → `dst:` debe ser una CARPETA que YA exista** (`/tmp`, `/root`), nunca una ruta de
  archivo completa. (CyRIS hace `mkdir dst` y mete el archivo DENTRO → si pones un archivo, falla con
  "Is a directory".)
- **`execute_program` → `program:` debe ser la ruta ABSOLUTA a un script `.sh`**, nunca un comando
  inline.
- `emulate_attack` solo funciona en **CentOS 7**.
- Para **Windows**, `install_package` usa **chocolatey** (ya viene en la imagen base).

---

## Imágenes base — ¿cómo se hicieron?

Build-once, clone-many: la config vive dentro del `.qcow2`, así que solo se preparan **una vez** y
todos las descargan del Drive.

- **CentOS 7** → es la `basevm` de muestra que trae CyRIS (ya preparada).
- **Windows 7** → se preparó siguiendo el **Anexo A.3** de CyRIS. Todo el proceso está documentado en
  `preparar_win7/README_win7.md` (instalar .NET, PowerShell, OpenSSH, initif, chocolatey, etc.) con
  sus scripts de ayuda.

---

## Estructura del repo

```
Automated-Cyberrange-Cyris/
├── README.md                 # este archivo
├── instalar.sh               # instala CyRIS + deps en Debian 13 (clona cyris/ aquí)
├── init_cyberrange.sh        # levanta el range (instancia + chown + arranca)
├── reset_range.sh            # destruye/limpia
├── Vagrantfile               # crea Debian 13 + CyRIS (Opción 1, otros SO)
├── cyber_range.yml           # la descripción del range (16 vulnerabilidades)
├── vulns/                    # scripts de vulnerabilidades (por persona)
├── preparar_win7/            # cómo se preparó la imagen base de Windows 7
│   ├── README_win7.md
│   ├── descargar_tools.sh
│   └── servir_tools.sh
└── cyris/                    # CyRIS (lo clona instalar.sh) — en .gitignore
    └── images/               # imágenes base .qcow2 + .xml (del Drive) — en .gitignore
```

> `.gitignore` debe incluir `cyris/` (es un clon aparte + GB de imágenes, no va a git).

---

## Opción 1 — Vagrant (para otros SO: Arch, Fedora, etc.)

Instala Vagrant + libvirt según tu sistema (https://developer.hashicorp.com/vagrant/install).
Luego, desde el repo:
```bash
vagrant up        # crea la VM Debian 13 e instala CyRIS solo
vagrant ssh       # entras a la VM
cd /vagrant       # el repo está montado aquí
```
Dentro de la VM sigues desde el **paso 6** (imágenes base).

---
