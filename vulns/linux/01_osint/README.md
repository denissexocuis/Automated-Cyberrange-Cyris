# Vulnerabilidad 01 — <OSINT>

**Nodo:** linux-target (CentOS 7)  ·  **Responsable:** <Brayan Usciel Seseña Hidalgo>

## Qué es
El reconocimiento OSINT (Open Source Intelligence, o inteligencia de fuentes abiertas) es la fase inicial de búsqueda, recolección y análisis de información pública y accesible legalmente sobre un objetivo (persona, empresa, dominio o infraestructura) para convertir esos datos en inteligencia útil
- CWE-548: Exposure of Information Through Directory Listing
- T1589.002: Gather Victim Identity Information
- CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:N/A:N
## Cómo se despliega
- Archivos de esta carpeta que se suben con `copy_content`:
  - `setup.sh` → a `/root`
  - `app.php` (ejemplo) → a `/tmp`
- `execute_program` corre `setup.sh`, que la deja lista.

## Bloque para el `cyber_range.yml`
```yaml
- copy_content:
  - src: /ruta/absoluta/vulns/linux/NN_nombre/setup.sh
    dst: /root
  - src: /ruta/absoluta/vulns/linux/NN_nombre/app.php
    dst: /tmp
- execute_program:
  - program: /root/setup.sh
    interpreter: bash
```

## Cómo explotarla
Con la URL principal http:IP navegar entre directorios con ayuda de los comentarios del index, para asi encontrar el directorio docs/ con el archivo con información del equipo de TI.

## Evidencia / flag
Al moverse entre archvios, si se encuantra /var/www/html/intranet/docs/directorio_ti.txt se revela información de usuarios, descubriendo la bandera flag{Datos_para_OSINT}
