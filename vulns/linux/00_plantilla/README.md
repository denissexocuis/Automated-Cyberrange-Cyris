# Vulnerabilidad NN — <nombre>

**Nodo:** linux-target (CentOS 7)  ·  **Responsable:** <nombre>

## Qué es
Descripción de la vulnerabilidad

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