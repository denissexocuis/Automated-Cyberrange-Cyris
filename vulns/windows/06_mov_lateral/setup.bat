@echo off

echo [*] Configurando: recurso compartido SMB abierto...

echo Documento interno - empresa.intra > C:\Compartido\notas.txt

REM Comparte la carpeta dando control total a Everyone (inseguro a proposito)
net share Compartido=C:\Compartido /grant:Everyone,FULL

REM Habilita Compartir archivos e impresoras en el firewall
netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes

echo [*] Listo.
