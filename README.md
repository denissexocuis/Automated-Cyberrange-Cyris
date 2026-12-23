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
2. imágenes base de VMs

Así, se construye un cyberrange completo.

CyRIS clona las VMs, arma la red, crea cuentas, instala software, despliega archivos, emula malware/ataques, genera logs y PCAP y lo destruye con un comando.

#### Comparación con otras herramientas
CyRIS hace:
- Virtualización completa en KVM/QEMU: aísla a nivel de VM, más fuerte que contenedores, que comparten el kernel del host.
- Levanta Linux + Windows: CentOS 7 / Windows 7; Podman/Docker no corren un Windows
- Tasks de seguridad nativas: genera malware dummy no propagable, ataques, logs y PCAP.
- Levantar y destruir: Automatización e IaC completa.

---

## DISCLAIMER

> CyRIS está **oficialmente soportado en Ubuntu** (según su guía). Nuestro equipo lo **adaptó y
> validó en DEBIAN 13 (Trixie)**. La instanciación está probada en ese entorno. En otras distros
> puede requerir ajustes.

Primero clona el repo, después elige una de las dos opciones:

### Opción 1 - Vagrant
Funciona en cualquier SO (Arch, Fedora, etc.).

Primero instala Vagrant + libvirt según tu sistema:

#### Debian / Ubuntu (apt)
​```bash
sudo apt update
sudo apt install -y vagrant qemu-system libvirt-daemon-system libvirt-dev build-essential ruby-dev
sudo usermod -aG libvirt $USER
sudo systemctl enable --now libvirtd
vagrant plugin install vagrant-libvirt
​```

#### Fedora (dnf)
​```bash
sudo dnf install -y @virtualization vagrant vagrant-libvirt
sudo usermod -aG libvirt $USER
sudo systemctl enable --now libvirtd
​```
> En Fedora `vagrant-libvirt` ya viene como paquete, no hace falta el `plugin install`.

#### Arch Linux (pacman)
​```bash
sudo pacman -S --needed vagrant libvirt qemu-full dnsmasq base-devel
sudo usermod -aG libvirt $USER
sudo systemctl enable --now libvirtd
vagrant plugin install vagrant-libvirt
​```

> después de instalar, cierra sesión y vuelve a entrar para que aplique
> el grupo `libvirt`. Y como CyRIS crea VMs dentro de la VM, activa **KVM anidado**:
> ```bash
> cat /sys/module/kvm_intel/parameters/nested   # debe decir Y  (en AMD: kvm_amd)
> # si dice N:
> echo "options kvm_intel nested=1" | sudo tee /etc/modprobe.d/kvm-nested.conf
> # y reinicia
> ```

Cierra sesión y vuelve a entrar (para que aplique el grupo `libvirt`). Luego, desde el repo:
​```bash
vagrant up        # crea la VM Debian 13 + instala CyRIS (corre provision.sh solo)
vagrant ssh       # entras a la VM
cd /home/vagrant/proyecto
​```

### Opción 2 — Debian 13 (nativo o en VM)
Si ya tienes Debian 13:
```bash
sudo ./provision.sh      # instala CyRIS + libvirt + dependencias
# cierra sesión y vuelve a entrar (para que apliquen los grupos)
```

### Ya con CyRIS listo en cualquiera de las dos opciones:
1. Coloca las **imágenes base** en `base-images/` (no vienen en Git, pesan GB — van en un drive del equipo).
2. Ajusta en `cyber_range.yml` el usuario y las rutas `.xml` de tus imágenes.
3. Levanta el range:
```bash
python3 ~/cyris/main/cyris.py  cyber_range.yml  ~/cyris/CONFIG
```
4. Para destruirlo (cambia `101` por tu `range_id`):
```bash
python3 ~/cyris/main/range_cleanup.py  101  ~/cyris/CONFIG
```

---

## Estructura del repo

```
Automated-Cyberrange-Cyris/
├── README.md                 # este archivo
├── provision.sh              # instala CyRIS en Debian 13 (Opción 2)
├── Vagrantfile               # crea Debian 13 + CyRIS (Opción 1)
├── cyber_range.yml           # la descripción del range
├── base-images/              # imágenes base .xml/.qcow2
├── vulns/                    # scripts de vulnerabilidades

```
