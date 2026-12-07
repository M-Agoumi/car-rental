# Production image for the car-rental API (Symfony 7 + API Platform, PHP 8.3 + Apache)
FROM php:8.3-apache
RUN apt-get update && apt-get install -y --no-install-recommends git unzip libzip-dev libicu-dev libpq-dev \
    && docker-php-ext-install pdo_pgsql zip intl opcache \
    && a2enmod rewrite headers && rm -rf /var/lib/apt/lists/*
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
COPY deploy/apache.conf /etc/apache2/sites-available/000-default.conf
COPY deploy/php.ini /usr/local/etc/php/conf.d/zz-app.ini
WORKDIR /var/www/app
ENV APP_ENV=prod
COPY composer.json composer.lock symfony.lock ./
RUN composer install --no-dev --no-interaction --no-scripts --no-autoloader --prefer-dist
COPY . .
# fixtures need dev packages; services.yaml still points at the folder, so keep it empty
RUN rm -rf src/DataFixtures && mkdir src/DataFixtures
RUN cp -n .env.example .env && composer dump-autoload --optimize --no-dev --classmap-authoritative \
    && composer run-script --no-dev post-install-cmd || true
RUN mkdir -p var config/jwt && chown -R www-data:www-data var config/jwt
COPY deploy/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]
CMD ["apache2-foreground"]
