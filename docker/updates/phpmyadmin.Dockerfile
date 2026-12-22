FROM phpmyadmin:5.2.3-fpm-alpine AS app
RUN apk upgrade --no-cache
RUN --mount=type=bind,from=composer:2.11.4,source=/usr/bin/composer,target=/usr/local/bin/composer \
    php -r '$c=json_decode(file_get_contents("composer.json"),true); unset($c["repositories"]); file_put_contents("composer.json",json_encode($c));' \
    && composer update twig/twig:3.32.1 symfony/cache:6.4.53 --with-all-dependencies \
        --no-dev --no-interaction --no-plugins --no-scripts --no-cache --prefer-dist \
    && composer check-platform-reqs --no-dev

FROM nginx:1.30.9-alpine AS web
RUN apk upgrade --no-cache
COPY --from=app /var/www/html/js /var/www/html/js
COPY --from=app /var/www/html/themes /var/www/html/themes
COPY --from=app /var/www/html/favicon.ico /var/www/html/robots.txt /var/www/html/
COPY phpmyadmin.conf.template /etc/nginx/templates/default.conf.template
