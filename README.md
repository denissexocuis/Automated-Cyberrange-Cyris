# Automated-Cyberrange-Cyris

Cyberrange **híbrido** (CentOS 7 + Windows 7) orquestado con **CyRIS** sobre KVM, con **16
vulnerabilidades** + hardware **BlueDucky**. EE Pentesting, Universidad Veracruzana.

> ⚠️ Entorno aislado, datos ficticios, sin malware real ni propagable. Uso académico.

## 📖 Documentación
- **Ficha de instalación (explicación completa, paso a paso):** [`ficha_instalacion.html`](ficha_instalacion.html)
- **Cómo agregar vulnerabilidades, acceder a las VMs y ver sus IPs:** [`vulns/GUIA_VULNERABILIDADES.md`](vulns/GUIA_VULNERABILIDADES.md)
- **Cómo se preparó la imagen de Windows 7:** [`preparar_win7/README_win7.md`](preparar_win7/README_win7.md)
- **Imágenes base (del Drive del equipo):** [carpeta de Drive](https://drive.google.com/drive/folders/1T-sK7-4-k_UC5KkgiPZdaElVaC1mPUYG?usp=sharing)

---

## ¿Qué es CyRIS?

Un orquestador de cyberranges: con un **YAML** + **imágenes base**, clona las VMs, arma la red,
crea cuentas, instala software y aplica las vulnerabilidades — y lo destruye con un comando.
A diferencia de Podman/Docker, **aísla a nivel de VM** (no comparte kernel) y **sí corre Windows**.

---

## Requisitos

| Recurso | Mínimo |
|---|---|
| **SO** | Debian 13 (nativo o en VM). Otros SO → Vagrant (ver abajo). |
| **CPU** | Virtualización VT-x / AMD-V. Si Debian va en VM → **nested KVM**. |
| **RAM** | 8 GB |
| **Disco** | ~25-30 GB libres |

> CyRIS está soportado oficialmente en **Ubuntu**; nuestro equipo lo adaptó y validó en **Debian 13**.

---

## Instalación paso a paso

```bash
# 1. Clona y entra al repo
git clone https://github.com/denissexocuis/Automated-Cyberrange-Cyris
cd Automated-Cyberrange-Cyris

# 2. Permisos a los scripts
chmod +x *.sh

# 3. Instala CyRIS + dependencias (clona cyris/ aquí dentro, configura red, etc.)
sudo ./instalar.sh

# 4. Cierra sesión y vuelve a entrar  (para que apliquen los grupos libvirt/kvm)

# 5. Descarga las imágenes base del Drive y extráelas
cd cyris/images
#    baja del Drive (link en Documentación):  basevm.tgz (CentOS 7)  y  basevm_win7.tgz (Windows 7)
tar xzf basevm.tgz
tar xzf basevm_win7.tgz
cd ../..
#    (la llave SSH del proyecto se configura aparte — ver sección "Llave SSH del proyecto")
```

**6. Ajusta `cyber_range.yml`:** solo 2 cosas — tu `account` y las rutas `basevm_config_file`:

```yaml
- host_settings:
  - id: host_1
    account: TU_USUARIO                                              # tu usuario de Debian

- guest_settings:
  - id: linux-target
    basevm_config_file: /home/TU_USUARIO/.../cyris/images/basevm.xml       # tu ruta
  - id: win-target
    basevm_config_file: /home/TU_USUARIO/.../cyris/images/basevm_win7.xml  # tu ruta
```

> Los `.xml` del Drive ya vienen listos para Debian. Solo se debe ajustar la ruta.

---

## 🔑 Llave SSH del proyecto

CyRIS entra por SSH a las VMs para configurarlas. La llave **pública** ya está horneada dentro de
las imágenes; cada integrante necesita la llave **privada** (`cyberrange_key`) en su máquina. Se
configura **una sola vez**:

```bash
mkdir -p ~/.ssh
mv cyberrange_key ~/.ssh/cyberrange_key    # la privada te la pasa el equipo (canal privado)
chmod 600 ~/.ssh/cyberrange_key
nano ~/.ssh/config                          # agrega el bloque de abajo
```

Bloque para `~/.ssh/config` (hace que SSH use esta llave solo para las IPs del lab, sin tocar tu `id_rsa` personal):

```
Host 192.168.122.* 101.1.1.*
    IdentityFile ~/.ssh/cyberrange_key
    IdentitiesOnly yes
```

> 🔒 **Seguridad:** la **llave privada** NO va en este repo (es público) ni en un Drive de link
> público. Se comparte **directo entre el equipo** (USB, mensaje privado, o Drive compartido solo
> con sus correos). En el repo solo va lo ligero (scripts, docs, YAML).

---

## Levantar / destruir el range

```bash
./init_cyberrange.sh 101 cyris/images/cyber_range.yml   # levanta (instancia + permisos + arranca)
./reset_range.sh 101                                     # destruye y limpia
```

> Déjalo correr con paciencia (la copia de Win7 tarda varios minutos; no presiones Ctrl+C).
> Al final, los 2 nodos deben salir **ejecutando** en `virsh --connect qemu:///session list --all`.
> (CyRIS puede decir "FAILURE" por permisos en scope session, pero el script recupera los clones.)

> Si tu CyRIS está en otra ruta, antepón `CYRIS_DIR=/ruta/a/cyris` al comando.
> Ejemplo: `CYRIS_DIR=~/cyberrange/cyris ./init_cyberrange.sh 101 cyris/images/cyber_range.yml`

---

## Agregar vulnerabilidades

Cada vuln es un script que CyRIS aplica solo (vía el YAML). **Guía completa en
[`vulns/GUIA_VULNERABILIDADES.md`](vulns/GUIA_VULNERABILIDADES.md)** — explica cómo agregarlas,
cómo acceder a cada VM y cómo ver sus IPs.

Flujo corto:
1. Copia `vulns/linux/00_plantilla/` → `vulns/linux/NN_nombre/` y edita su `setup.sh`.
2. En `cyber_range.yml`, sube el script con `copy_content` y córrelo con `execute_program`.
3. `./reset_range.sh 101` → `./init_cyberrange.sh 101 ...`

**Ejemplo listo:** [`vulns/linux/01_sudo_debil/`](vulns/linux/01_sudo_debil/) — escalada de privilegios
por sudo mal configurado (con su `setup.sh` y explicación de cómo explotarla).

---

## Estructura del repo

```
Automated-Cyberrange-Cyris/
├── README.md
├── ficha_instalacion.html # guía visual completa (paso a paso + errores)
├── instalar.sh            # instala CyRIS + dependencias
├── init_cyberrange.sh     # levanta el range
├── reset_range.sh         # destruye / limpia
├── cyber_range.yml        # descripción (aquí van las 16 vulnerabilidades)
├── Vagrantfile            # opción para otros SO
├── vulns/
│   ├── GUIA_VULNERABILIDADES.md
│   ├── linux/00_plantilla/    # copiar para cada vuln
│   ├── linux/01_sudo_debil/   # ejemplo listo
│   └── windows/
├── preparar_win7/         # cómo se preparó la imagen base de Windows 7
└── cyris/                 # CyRIS (lo clona instalar.sh) — en .gitignore
    └── images/            # bases .qcow2 + .xml (del Drive) — en .gitignore
```

> `.gitignore` incluye `cyris/` (clon aparte + GB de imágenes, no va a git).

---

## Opción Vagrant (otros SO: Arch, Fedora…)

```bash
vagrant up        # crea una VM Debian 13 e instala CyRIS solo
vagrant ssh
cd /vagrant       # el repo está montado aquí
```
Dentro de la VM, seguir desde el **paso 5**.
