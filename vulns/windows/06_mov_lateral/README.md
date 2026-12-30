# Vulnerabilidad 6 — Movimiento Lateral via SMB

**Nodo:** win-target (Windows 7)  ·  **Tipo:** Movimiento lateral  ·  **CWE-284** (control de acceso indebido)

## Qué es
Windows tiene un recurso compartido con control total para todos. Las credenciales quedan filtradas en linux que permite entrar por SMB/RDP.

## Bloque para el `cyber_range.yml` (nodo win-target)
```yaml
- copy_content:
  - src: /home/TU_USUARIO/Automated-Cyberrange-Cyris/vulns/windows/06_mov_lateral_smb/setup.bat
    dst: C:\Windows\Temp
- execute_program:
  - program: C:\Windows\Temp\setup.bat
    interpreter: cmd
```

## Cómo explotarla (PoC, desde el atacante)
```bash
# con las creds halladas en el Linux (soporte/123456):
smbclient //<IP_WINDOWS>/Compartido -U soporte%123456
# o montar/listar; o entrar por RDP con el mismo usuario
xfreerdp /u:soporte /p:123456 /v:<IP_WINDOWS>
```

## Mitigación
No compartir con Everyone, no reutilizar credenciales entre equipos, segmentar la red, exigir NLA en RDP.