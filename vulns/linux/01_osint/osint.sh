#!/bin/bash
set -e

echo "[*] Configurando vulnerabilidad: OSINT"

sed -i 's/^#baseurl=/baseurl=/g' /etc/yum.repos.d/CentOS-*
sed -i 's/mirror\.centos\.org/vault.centos.org/g' /etc/yum.repos.d/CentOS-*
yum clean all

yum --disablerepo=epel install -y httpd 
systemctl enable httpd
systemctl start httpd
firewall-cmd --add-service=http --permanent
firewall-cmd --reload


#Habilitar el listado de directorios
mkdir -p /var/www/html/intranet/docs

cat << 'EOF' > /etc/httpd/conf.d/intranet.conf
<Directory "/var/www/html/intranet">
    Options +Indexes +FollowSymLinks
    AllowOverride None
    Require all granted
</Directory>
EOF

cat << 'EOF' > /var/www/html/index.html
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Equipo de TI: eliminar la ruta /intranet --> 
    <title>Bienvenido a Cyris</title>
    <style>
        body {
            margin: 0;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            background: linear-gradient(135deg, #0f172a, #1e293b);
            font-family: system-ui, -apple-system, sans-serif;
        }
        .tarjeta {
            background-color: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.1);
            padding: 3rem 4rem;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.4);
            text-align: center;
        }
        h1 {
            color: #38bdf8;
            font-size: 2.5rem;
            margin: 0;
            letter-spacing: 1px;
        }
        p {
            color: #94a3b8;
            margin-top: 0.75rem;
            font-size: 1rem;
        }
    </style>
</head>
<body>
    <div class="tarjeta">
        <h1>Bienvenido a Cyris</h1>
        <p>LICIC | FEI</p>
        <p>Martha Denisse Lara Xocuis</p>
        <p>Alan Martinez Schleske</p>
        <p>Brayan Usciel Seseña Hidalgo</p>
    </div>
</body>
</html>
EOF

# Archivo con usuarios, correos y subdominios ficticios
cat << 'EOF' > /var/www/html/intranet/docs/directorio_ti.txt
* Para el equipo de TI - Ocultar ese documento al público

DIRECTORIO INTERNO - CORPORATIVO NOVAMED
-----------------------------------------
Admin Sistemas: Carlos Mendoza | cmendoza@novamed.local | ext 104
Soporte Redes:  Elena Ríos     | erios@novamed.local    | ext 108
DevOps Legacy:  Marco Ruiz     | mruiz@novamed.local    | ext 112

Subdominios internos en desarrollo proximo:
- portal-dev.novamed.local
- backup-srv.novamed.local
- git-interno.novamed.local

* Quitar los otros sitios del sistema
http://IP/portal
http://IP/tools

flag{Datos_para_OSINT}
EOF

systemctl restart httpd

echo "[*] Listo."

