# MyBills

App de finanzas personales para iOS, Android y web. Este repositorio une los proyectos,
guarda la documentación compartida y tiene las herramientas para levantar el entorno.

| Carpeta | Contenido | Repositorio |
|---|---|---|
| [`client/`](https://github.com/tin-gprieto/my-bills-client) | App Expo (web y móvil) | `my-bills-client` |
| [`api/`](https://github.com/tin-gprieto/my-bills-api) | API Actix Web y PostgreSQL de desarrollo | `my-bills-api` |
| [`docs/`](docs/README.md) | Plan, especificaciones, maquetas y esquema de base de datos | este |

`client/` y `api/` son submódulos de git.

## Requisitos

- Git, Make y curl
- Node 22 o superior, con npm
- Rust estable (`rustup`), 1.85 o superior
- Docker con Compose
- Para `make mobile`: Android SDK con `ANDROID_HOME` definido, JDK 17, y un emulador
  o un teléfono con depuración USB

## Clonar

```bash
git clone --recurse-submodules git@github.com:tin-gprieto/my_bills.git
cd my_bills
make setup
```

También funciona con HTTPS (`https://github.com/tin-gprieto/my_bills.git`).
Si se clonó sin `--recurse-submodules`, `make setup` descarga los submódulos.

`make setup` instala las dependencias y crea `api/.env` y `client/.env` a partir
de los `.env.example`, sin pisar los que ya existan.

## Correr

```bash
make web       # base de datos + API + app web en http://localhost:8081
make mobile    # base de datos + API + app en Android (emulador o teléfono por USB)
```

`make mobile` compila e instala MyBills (`com.mybills.app`) en el dispositivo. La
primera vez tarda varios minutos.

La app muestra el estado de la app, la API y la base de datos. `Ctrl+C` detiene la
app y la API; la base sigue corriendo hasta `make db-stop`.

## Comandos

| Comando | Qué hace |
|---|---|
| `make help` | Lista los comandos |
| `make setup` | Prepara el entorno después de clonar |
| `make web` | Base de datos, API y web |
| `make mobile` | Base de datos, API y la app en Android |
| `make api` | Solo la base de datos y la API |
| `make db` / `make db-stop` | Levanta o detiene PostgreSQL |
| `make db-shell` / `make db-logs` | Consola `psql` y logs |
| `make db-reset` | Borra los datos de desarrollo (pide confirmación) |
| `make status` | Consulta `GET /health` |
| `make check` | Formato, lint, tipos y tests |
| `make build` | Imagen Docker de la API y web estática |
| `make update` | Trae el último `main` de cada submódulo |

## Puertos y variables

| Servicio | Puerto | Se cambia en |
|---|---|---|
| Web y Expo | 8081 | |
| API | 8088 | `PORT` en `api/.env` y `EXPO_PUBLIC_API_URL` en `client/.env` |
| PostgreSQL | 5440 | `POSTGRES_PORT` y `DATABASE_URL` en `api/.env` |

La base de desarrollo no tiene contraseña y solo escucha en `localhost`.

Problemas comunes:

- **El teléfono muestra "Sin conexión":** revisar que esté en la misma red y que el
  firewall permita los puertos 8081 y 8088. Si la IP detectada no es la correcta:
  `make mobile LAN_IP=192.168.0.10`.
- **Puerto ocupado:** cambiarlo como indica la tabla.

## Trabajar con los submódulos

Cada submódulo es un repositorio aparte, y este guarda qué commit de cada uno usa.
Después de clonar quedan sin rama (*detached HEAD*), así que antes de cambiar algo:

```bash
cd api                      # o client
git switch main
# ...cambios...
git commit -am "Mensaje" && git push

cd ..
git add api                 # registrar la nueva versión del submódulo
git commit -m "Actualizar api" && git push
```

Para traer cambios: `git pull && git submodule update --init` deja los submódulos en
las versiones registradas; `make update` avanza cada uno al último `main`.

## Estado

Hecha la [etapa 0](docs/mvp/stage-00-scaffold/spec.md) en local: app, API y base de
datos conectadas. Falta para cerrarla:

- [ ] Desplegar la web y la API (con la base en Neon).
- [ ] Probar la pantalla de estado en un teléfono.

El plan completo está en [`docs/development_plan.md`](docs/development_plan.md).
