#!/bin/bash
# Se ejecuta antes de levantar Apache para preparar la base de datos
set -e

cd /var/www/html

# Limpia la caché de configuración para que Laravel lea las variables del contenedor
php artisan config:clear

# Espera activa hasta que MySQL acepte conexiones.
# Es necesaria porque MySQL tarda más en inicializarse que en pasar el healthcheck.
echo "Esperando a MySQL..."
until php -r "
new PDO(
    'mysql:host=' . getenv('DB_HOST') . ';dbname=' . getenv('DB_DATABASE'),
    getenv('DB_USERNAME'),
    getenv('DB_PASSWORD')
);
" 2>/dev/null; do
    sleep 2
done
echo "MySQL listo."

# Si la BD está vacía (primer arranque o reset con -v) ejecuta las migraciones y seeders
ROLES_COUNT=$(php -r "
try {
    \$pdo = new PDO(
        'mysql:host=' . getenv('DB_HOST') . ';dbname=' . getenv('DB_DATABASE'),
        getenv('DB_USERNAME'),
        getenv('DB_PASSWORD')
    );
    echo \$pdo->query('SELECT COUNT(*) FROM roles')->fetchColumn();
} catch (Exception \$e) {
    echo '0';
}
")

if [ "$ROLES_COUNT" = "0" ]; then
    echo "Base de datos vacía, ejecutando migraciones y seeders..."
    php artisan migrate:fresh --seed --force
    echo "Base de datos lista."
fi

# Reemplaza el proceso actual por Apache (patrón estándar en contenedores)
exec "$@"
