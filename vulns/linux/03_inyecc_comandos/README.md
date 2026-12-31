# Vulnerabilidad 03 — Inyección de Comandos

**Nodo:** linux-target (CentOS 7)  ·  **Responsable:** Brayan Usciel Seseña Hidalgo

## Qué es
La inyección de comandos (comúnmente inyección de comandos del sistema operativo, CWE-78) es una vulnerabilidad de seguridad en la que un atacante logra ejecutar comandos no autorizados en el sistema operativo subyacente a través de una aplicación que pasa datos de entrada sin validar o sanitizar a una shell o proceso del sistema.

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
Pasos que seguiría el atacante para explotarla (enumeración, payload, etc.).

## Evidencia / flag
Dónde queda la flag o qué demuestra el compromiso.
