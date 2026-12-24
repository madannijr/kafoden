# Image de départ : PHP 8.3 avec le serveur Apache
FROM php:8.3-apache

# Outils système et extensions PHP nécessaires à Symfony et à Doctrine
RUN apt-get update && apt-get install -y git unzip libicu-dev libzip-dev libpq-dev \
    && docker-php-ext-install intl zip pdo_mysql pdo_pgsql opcache \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

# Apache sert le dossier public/ de Symfony
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Apache écoute sur le port 10000 (port attendu par Render)
RUN sed -i 's/Listen 80/Listen 10000/' /etc/apache2/ports.conf \
    && sed -i 's/:80>/:10000>/' /etc/apache2/sites-available/000-default.conf

# Toute URL qui n'est pas un vrai fichier est envoyée à Symfony (index.php)
RUN echo '<Directory /var/www/html/public>\n    AllowOverride None\n    FallbackResource /index.php\n</Directory>' > /etc/apache2/conf-available/symfony.conf \
    && a2enconf symfony

# Composer (le gestionnaire de dépendances PHP)
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html
COPY . .

# Mode production ; APP_SECRET temporaire pour la construction (Render fournira le vrai)
ENV APP_ENV=prod
ENV APP_SECRET=secret-temporaire-construction

# Dépendances PHP sans les outils de dev, puis fichiers JS/CSS (AssetMapper)
RUN composer install --no-dev --optimize-autoloader --no-scripts \
    && php bin/console importmap:install \
    && php bin/console asset-map:compile \
    && mkdir -p var public/uploads \
    && chown -R www-data:www-data var public/uploads

EXPOSE 10000
RUN chmod +x docker-entrypoint.sh
CMD ["./docker-entrypoint.sh"]