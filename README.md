# Práctica 4.1 · Arquitecturas de ejecución y aislamiento

API Laravel 12 empaquetada en una imagen Docker. Expone `GET /api/health`, que
responde `{"status":"ok"}` junto con la instancia que atendió la petición:
`APP_INSTANCIA` y el nombre del equipo, que dentro de Docker es el id del
contenedor.

## Archivos

| Archivo | Para qué |
| ------- | -------- |
| `routes/api.php` | Ruta `GET /api/health` |
| `config/app.php` | `instancia`, leída de `APP_INSTANCIA` |
| `Dockerfile` | Imagen de laboratorio en dos etapas, comentada |
| `.dockerignore` | Deja `.env`, credenciales, `vendor` y archivos locales fuera del contexto |
| `.env.docker.example` | Variables para `docker run --env-file`, sin valores reales |

## 1. Comprobar la API fuera del contenedor

```bash
composer install
cp .env.example .env
php artisan key:generate
php artisan serve
curl http://127.0.0.1:8000/api/health
```

## 2. Construir la imagen

```bash
docker build -t is803-api:v1 .
docker images is803-api
```

- **Dependencias:** una etapa basada en `composer:2` ejecuta
  `composer install --no-dev`. La imagen final solo recibe la carpeta `vendor`,
  sin Composer ni las dependencias de desarrollo.
- **Puerto:** la aplicación escucha en el 8000 dentro del contenedor
  (`EXPOSE 8000`); el puerto del equipo se elige al ejecutar con `-p`.
- **Variables de entorno:** no están en la imagen. Llegan con
  `--env-file .env.docker` y `-e APP_INSTANCIA=...`.

## 3. Dos contenedores de la misma imagen

```bash
cp .env.docker.example .env.docker
php artisan key:generate --show      # pegar el valor en APP_KEY de .env.docker

docker run -d --name api-a -p 8001:8000 --env-file .env.docker -e APP_INSTANCIA=A is803-api:v1
docker run -d --name api-b -p 8002:8000 --env-file .env.docker -e APP_INSTANCIA=B is803-api:v1

curl http://localhost:8001/api/health   # instancia A
curl http://localhost:8002/api/health   # instancia B

docker stop api-a
curl http://localhost:8001/api/health   # ya no responde
curl http://localhost:8002/api/health   # B sigue respondiendo

docker start api-a                      # A vuelve a responder
docker rm -f api-a api-b                # limpieza
```

Los contenedores se crean sin `--rm` para poder detener uno y volver a
arrancarlo. `php artisan serve` es solo un servidor de laboratorio; en
producción se usa Nginx con PHP-FPM o FrankenPHP.

`.env` y `.env.docker` están en `.gitignore` y en `.dockerignore`: no se suben
al repositorio ni entran a la imagen.
