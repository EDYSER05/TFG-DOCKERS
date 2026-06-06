FROM php:8.3-apache

# Instala dependencias del sistema y extensiones PHP que necesita Laravel
RUN apt-get update && apt-get install -y \
    git curl zip unzip libpng-dev libonig-dev libxml2-dev \
    && docker-php-ext-install pdo_mysql mbstring bcmath gd \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

# Copia el binario de Composer desde su imagen oficial
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Carpeta de trabajo dentro del contenedor
WORKDIR /var/www/html

# Copia el proyecto Laravel (el contexto de build es la raíz de TFG/)
COPY 2DAW-TFG-BACK/backTFG/ .

# Instala las dependencias PHP del proyecto
RUN composer install --optimize-autoloader --no-interaction

# Laravel necesita permisos de escritura en storage y bootstrap/cache
RUN chown -R www-data:www-data storage bootstrap/cache \
    && chmod -R 775 storage bootstrap/cache

# Configuración de Apache: apunta el DocumentRoot a /public (entrada de Laravel)
COPY contenedores/backend/apache.conf /etc/apache2/sites-available/000-default.conf

# Script que se ejecuta antes de levantar Apache (migraciones y seeders)
COPY contenedores/backend/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/entrypoint.sh"]
CMD ["apache2-foreground"]
