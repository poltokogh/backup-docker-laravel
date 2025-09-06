FROM php:8.3-fpm

# Install dependencies: system libs + node + npm
RUN apt-get update && apt-get install -y \
    git unzip curl nodejs npm libpng-dev libonig-dev libxml2-dev zip libzip-dev \
    && docker-php-ext-install pdo pdo_mysql mbstring exif pcntl bcmath gd zip

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# Copy project files
COPY . .

# Install PHP dependencies (including faker)
RUN git config --global --add safe.directory /var/www/html \
    && composer config --global process-timeout 2000 \
    && composer install --no-dev --optimize-autoloader \
    && composer require fakerphp/faker --dev

# Install Node.js dependencies and build Vite assets
RUN npm install && npm run build

# Set permissions for Laravel
RUN chown -R www-data:www-data storage bootstrap/cache

# Generate APP_KEY (opsional, bisa aktifkan kalau mau langsung generate)
# RUN php artisan key:generate --force

CMD ["php-fpm"]

