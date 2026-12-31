#!/bin/bash

set -e

echo "[*] Configurando vulnerabilidad: Inyección de Comandos"

yum install -y httpd php
systemctl enable httpd
systemctl start httpd
firewall-cmd --add-service=http --permanent
firewall-cmd --reload

mkdir -p /var/www/html/tools /opt/scripts

cat << 'EOF' > /var/www/html/tools/.flag.txt
flag{Inyeccion_comandos_formulario_web}
EOF

cat << 'EOF' > /var/www/html/tools/index.html
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Herramienta Interna</title>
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
        <h1>Herramienta para Equipo de TI</h1>

        <div class="button-group">
            <!-- Equipo de TI: Quitar el acceso publico a esta pagina -->
            <a href="diagnostico.php" class="btn btn-primary">
                Ping
            </a>

        </div>

        <div class="footer">
            TI
        </div>
    </div>

</body>
</html>
EOF

# Vulnerabilidad 1: OS Command Injection en formulario web
cat << 'EOF' > /var/www/html/tools/diagnostico.php
<!DOCTYPE html>
<html>
<body>
  <h2>Herramienta de Ping Interno</h2>
  <form method="POST">
    <input type="text" name="host" placeholder="127.0.0.1">
    <button type="submit">Hacer Ping</button>
  </form>
  <pre>
  <?php
  if (isset($_POST['host'])) {
      $cmd = "ping -c 2 " . $_POST['host'];
      system($cmd);
  }
  ?>
  </pre>
</body>
</html>
EOF

# Vulnerabilidad 2: Inyección de código en script interno (eval en Bash)
cat << 'EOF' > /opt/scripts/procesar_tarea.sh
#!/bin/bash
# Uso: ./procesar_tarea.sh "nombre_tarea"
TAREA=$1
eval "echo Ejecutando tarea: $TAREA"
EOF
chmod 755 /opt/scripts/procesar_tarea.sh

systemctl restart httpd

echo "[*] Listo."

