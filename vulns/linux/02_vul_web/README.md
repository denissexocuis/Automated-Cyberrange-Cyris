# Vulnerabilidad 02 — <Vulnerabilidades Web (XSS e IDOR)>

**Nodo:** linux-target (CentOS 7)  ·  **Responsable:** <Brayan Usciel Seseña Hidalgo>

## Qué es
- Una vulnerabilidad XSS (Cross-Site Scripting) es un fallo de seguridad web que permite inyectar scripts maliciosos (casi siempre JavaScript) en una página confiable para que se ejecuten en el navegador de quien la visita. Como el código corre dentro del contexto del sitio y del usuario, un atacante puede robar cookies o tokens de sesión, capturar datos, alterar la interfaz o hacer acciones en nombre de la víctima.
- IDOR (Insecure Direct Object Reference, o referencia directa insegura a objetos) es una falla de control de acceso en la que una aplicación expone un identificador interno (como un ID en la URL, un parámetro POST o el nombre de un archivo) y permite leer, modificar o borrar recursos de otra persona sin comprobar si el usuario tiene permiso sobre ese objeto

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
