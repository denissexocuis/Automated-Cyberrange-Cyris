@echo off

REM  Vulnerabilidad W01 Usuario local Administrator con pass debil
REM  Nodo: win-target
REM  CyRIS corre este script DENTRO de la VM (via execute_program).

echo [*] Configurando vuln W01: usuario admin con pass debil...

REM Crea usuario con contrasena debil
net user soporte 123456 /add

REM Lo agrega al grupo de administradores locales
net localgroup Administrators soporte /add

echo [*] Listo: usuario 'soporte' (pass 123456) es Administrator local.
