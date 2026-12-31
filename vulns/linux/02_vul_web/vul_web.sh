#!/bin/bash

# fuente: https://motasemhamdan.medium.com/how-can-stored-xss-vulnerability-lead-to-cookie-stealing-f19ed59db63f
# fuente: https://developer.mozilla.org/en-US/docs/Web/Security/Attacks/IDOR
# fuente: https://portswigger.net/web-security/cross-site-scripting/reflected
set -e

echo "[*] Configurando vulnerabilidad: <nombre>"

#!/bin/bash
yum install -y httpd php
systemctl enable httpd
systemctl start httpd
firewall-cmd --add-service=http --permanent
firewall-cmd --reload

mkdir -p /var/www/html/portal

# Pagina principal del portal
cat << 'EOF' > /var/www/html/portal/index.html
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Portal Principal</title>
    <style>
        /* Estilos generales y fondo degradado */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            background: linear-gradient(135deg, #1e293b 0%, #0f172a 100%);
            color: #f8fafc;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            padding: 20px;
        }

        /* Contenedor principal tipo tarjeta */
        .container {
            background-color: #1e293b;
            border: 1px solid #334155;
            border-radius: 16px;
            padding: 40px;
            max-width: 500px;
            width: 100%;
            text-align: center;
            box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.3);
        }

        h1 {
            font-size: 1.8rem;
            margin-bottom: 10px;
            color: #ffffff;
        }

        p {
            color: #94a3b8;
            font-size: 0.95rem;
            margin-bottom: 30px;
            line-height: 1.5;
        }

        /* Contenedor de los botones */
        .button-group {
            display: flex;
            flex-direction: column;
            gap: 15px;
        }

        /* Estilo base de los enlaces convertidos en botones */
        .btn {
            display: block;
            text-decoration: none;
            padding: 15px 20px;
            border-radius: 10px;
            font-weight: 600;
            font-size: 1rem;
            transition: transform 0.2s ease, box-shadow 0.2s ease, background-color 0.2s ease;
        }

        .btn:hover {
            transform: translateY(-2px);
        }

        /* Botón 1 (Azul) */
        .btn-primary {
            background-color: #3b82f6;
            color: #ffffff;
            box-shadow: 0 4px 14px 0 rgba(59, 130, 246, 0.39);
        }

        .btn-primary:hover {
            background-color: #2563eb;
        }

        /* Botón 2 (Verde esmeralda) */
        .btn-secondary {
            background-color: #10b981;
            color: #ffffff;
            box-shadow: 0 4px 14px 0 rgba(16, 185, 129, 0.39);
        }

        .btn-secondary:hover {
            background-color: #059669;
        }

        .footer {
            margin-top: 30px;
            font-size: 0.8rem;
            color: #64748b;
        }
    </style>
</head>
<body>

    <div class="container">
        <h1>Bienvenido al Portal de usuarios</h1>
        <p>Selecciona el módulo al que deseas ingresar para continuar:</p>

        <div class="button-group">
            <!-- script alerta???? -->
            <a href="buscar.php" class="btn btn-primary">
                Buscar Usuario
            </a>

            <!-- flag{no_es_verdad_esto_no_es_una_flag_jijiji} -->
            <a href="perfil.php?" class="btn btn-secondary">
                Ver usuario
            </a>
        </div>

        <div class="footer">
            Portal Cyris
        </div>
    </div>

</body>
</html>
EOF

# Vulnerabilidad 1: XSS Reflejado
cat << 'EOF' > /var/www/html/portal/buscar.php
<!DOCTYPE html>
<html>
<body>
  <h2>Buscador de Empleados</h2>
  <form method="GET">
    <input type="text" name="q" placeholder="Nombre del empleado">
    <button type="submit">Buscar</button>
  </form>
  <?php
  if (isset($_GET['q'])) {
      echo "<p>Resultados para: " . $_GET['q'] . "</p>";
  }
  ?>
</body>
</html>
EOF

# Vulnerabilidad 2: IDOR (Insecure Direct Object Reference)
cat << 'EOF' > /var/www/html/portal/perfil.php
<?php
$usuarios = [
	1 => ["nombre" => "Admin Principal", "rol" => "SuperAdmin", "token_api" => "TOKEN-ROOT-998877 | flag{IDOR_ficha-usuario}"],
	2 => ["nombre" => "Elena Rios", "rol" => "Soporte", "token_api" => "TOKEN--URL-busc-php-112233 | intenta XSS"],
    3 => ["nombre" => "Invitado Demo", "rol" => "Guest", "token_api" => "TOKEN-GST-000111"]
];
$id = isset($_GET['id']) ? (int)$_GET['id'] : 3;
if (isset($usuarios[$id])) {
    echo "<h3>Ficha de Usuario #$id</h3>";
    echo "Nombre: " . $usuarios[$id]['nombre'] . "<br>";
    echo "Rol: " . $usuarios[$id]['rol'] . "<br>";
    echo "API Key: " . $usuarios[$id]['token_api'];
} else {
    echo "Usuario no encontrado.";
}
?>
EOF

systemctl restart httpd

echo "[*] Listo."

