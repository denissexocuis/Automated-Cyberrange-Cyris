# Vulnerabilidad W01 (Windows) — Usuario Administrator con contraseña débil

**Nodo:** win-target (Windows 7 Ultimate, en inglés)  ·  **Tipo:** Weak Credentials + Privilege

> En Windows los scripts son **`.bat` o `.ps1`**, no `.sh`. Este usa `.bat` (no depende de
> ExecutionPolicy, a diferencia de PowerShell).

## Qué es
Existe un usuario local `soporte` con contraseña débil (`123456`) que además pertenece al
grupo **Administrators**. Un atacante que adivine/fuerce esa contraseña obtiene admin local.

## Bloque para el `cyber_range.yml` (dentro del nodo win-target)
```yaml
- copy_content:
  - src: /home/TU_USUARIO/Automated-Cyberrange-Cyris/vulns/windows/01_admin_debil/setup.bat
    dst: C:\Windows\Temp
- execute_program:
  - program: C:\Windows\Temp\setup.bat
    interpreter: cmd
```

## Cómo explotarla (pentest)
1. Enumerar el servicio SMB/RDP y el usuario `soporte`.
2. Fuerza bruta de la contraseña (`123456`).
3. Autenticarse como `soporte` → es Administrator local → control total del equipo.
   ```
   net user soporte      # muestra que pertenece a Administrators
   ```

## Evidencia / flag
Leer un archivo solo accesible para administradores (ej. `C:\Users\Administrator\Desktop\flag.txt`).
