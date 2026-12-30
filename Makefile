# MyBills: comandos del entorno de desarrollo. Ver `make help`.

COMPOSE = cd api && docker compose

# Puerto de la API: el de api/.env, o 8088.
API_PORT = $(or $(shell sed -n 's/^PORT=//p' api/.env 2>/dev/null),8088)

# IP de esta máquina en la red local, para probar desde un teléfono.
# Se puede indicar a mano: make mobile LAN_IP=192.168.0.10
LAN_IP ?= $(shell ip route get 1.1.1.1 2>/dev/null | sed -n 's/.* src \([0-9.]*\).*/\1/p' || ipconfig getifaddr en0)

# Levanta la API en segundo plano y la detiene al salir del comando siguiente.
START_API = (cd api && cargo build) || exit 1; \
	(cd api && exec cargo run --quiet) & \
	trap "kill $$! 2>/dev/null" EXIT INT TERM

.DEFAULT_GOAL := help
.PHONY: help setup env dev mobile api web db db-stop db-shell db-logs db-reset \
	status check check-api check-client build update

help: ## Muestra esta ayuda
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  make %-14s %s\n", $$1, $$2}'

setup: env ## Prepara todo después de clonar (submódulos y dependencias)
	cd client && npm ci
	cd api && cargo fetch
	$(COMPOSE) pull db

env: client/package.json api/Cargo.toml
	@test -f api/.env || cp api/.env.example api/.env
	@test -f client/.env || cp client/.env.example client/.env

# Descarga los submódulos si el repositorio se clonó sin ellos.
client/package.json api/Cargo.toml:
	git submodule update --init

dev: env db ## Levanta base de datos, API y app web
	@$(START_API); \
	cd client && npm run web

mobile: env db ## Levanta base de datos, API y Expo para probar en el teléfono
	@test -n "$(LAN_IP)" || { echo "No se pudo detectar la IP: make mobile LAN_IP=..."; exit 1; }
	@echo "API para el teléfono: http://$(LAN_IP):$(API_PORT)"
	@$(START_API); \
	cd client && EXPO_PUBLIC_API_URL=http://$(LAN_IP):$(API_PORT) npm start -- --clear

api: env db ## Levanta solo la base de datos y la API
	cd api && cargo run

web: env ## Levanta solo la app web
	cd client && npm run web

db: env ## Levanta PostgreSQL de desarrollo
	$(COMPOSE) up -d --wait db

db-stop: ## Detiene PostgreSQL (conserva los datos)
	$(COMPOSE) stop db

db-shell: ## Abre psql contra la base de desarrollo
	$(COMPOSE) exec db psql -U mybills mybills

db-logs: ## Muestra los logs de PostgreSQL
	$(COMPOSE) logs -f db

db-reset: ## Borra TODOS los datos de desarrollo (pide confirmación)
	@printf 'Se borran todos los datos de la base de desarrollo. ¿Seguir? [s/N] '; \
	read answer; [ "$$answer" = s ] || { echo "Cancelado."; exit 1; }
	$(COMPOSE) down -v
	$(MAKE) db

status: ## Consulta /health de la API
	@curl -sS -w '  (HTTP %{http_code})\n' http://localhost:$(API_PORT)/health

check: check-api check-client ## Formato, lint, tipos y tests de ambos proyectos

check-api: api/Cargo.toml
	cd api && cargo fmt --check && cargo clippy --all-targets -- -D warnings && cargo test

check-client: client/package.json
	cd client && npm run typecheck && npm run lint

build: env ## Genera la imagen Docker de la API y la web estática
	cd api && docker build -t my-bills-api .
	cd client && npx expo export --platform web

update: ## Trae la última versión de main en cada submódulo
	git submodule update --init
	git submodule foreach 'git switch main && git pull --ff-only'
