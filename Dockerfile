# syntax=docker/dockerfile:1
# Imagen de LABORATORIO de la API Laravel (práctica 4.1, guía del grupo 3).

# ---------- Etapa 1: dependencias de PHP ----------
# La imagen oficial de Composer instala las dependencias. Esta etapa se descarta
# al final: Composer y su caché no llegan a la imagen que se ejecuta.
FROM composer:2 AS vendor
WORKDIR /app

# Primero solo los archivos de dependencias: si el código cambia pero
# composer.json y composer.lock no, Docker reutiliza esta capa desde su caché.
COPY composer.json composer.lock ./

# --no-dev deja fuera las herramientas de desarrollo, como PHPUnit o Pail.
# --no-scripts evita ejecutar artisan aquí, porque el código todavía no se copió.
RUN composer install --no-dev --no-interaction --prefer-dist --no-scripts --no-autoloader

# Con el código ya presente se genera el autoload optimizado.
COPY . .
RUN composer dump-autoload --no-dev --optimize --no-scripts

# ---------- Etapa 2: imagen que se ejecuta ----------
# php:8.3-cli ya trae las extensiones que Laravel necesita para esta API:
# ctype, mbstring, openssl, pdo, pdo_sqlite, tokenizer y xml.
FROM php:8.3-cli
WORKDIR /app

# Código y dependencias de producción, con el usuario sin privilegios de la imagen.
COPY --chown=www-data:www-data . .
COPY --from=vendor --chown=www-data:www-data /app/vendor ./vendor

USER www-data

# Puerto en el que escucha la aplicación DENTRO del contenedor. En el equipo
# anfitrión se publica con docker run -p <puerto del anfitrión>:8000.
EXPOSE 8000

# Las variables de entorno NO están en la imagen: llegan al ejecutar con
# --env-file .env.docker y -e APP_INSTANCIA=..., y Laravel las lee con env().
#
# php artisan serve es solo un servidor de laboratorio. En producción se usa un
# servidor apropiado, por ejemplo Nginx con PHP-FPM o FrankenPHP.
CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]
