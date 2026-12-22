# Automated-Cyberrange-Cyris
Proyecto en equipo para la EE Pentesting, Universidad Veracruzana.

Construcción de un cyberrange híbrido orquestado con el framework **CyRIS** sobre KVM, más un dispositivo hardware "BlueDucky".
Este cyberrange cuenta con 16 vulnerabilidades intencionales.

> ⚠️ **Entorno aislado, datos ficticios, sin malware real ni propagable.** Uso exclusivo del
> laboratorio académico.

---

### ¿Qué es CyRIS y por qué es distinto?

**CyRIS** viene de las siglas Cyber Range Instantiation System creado por JAIST, Japón.
Este es un orquestador de cyberrange, lo único que se necesita es:
1. una descripción del cyberrange en **YAML**
2. imágenes base de VMs

Así, se construye un cyberrange completo.

CyRIs clona las VMs, arma la red, crea cuentas, instala software, despliega archivos, emula malware/ataques, genera logs y PCAP y lo destruye con un comando.

#### Comparación con otras herramientas
