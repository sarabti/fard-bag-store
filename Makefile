# Local:  make db-up
# Server: make db-up APP_ENV=production

APP_ENV ?= local

ifeq ($(APP_ENV),production)
  ENV_FILE := .env.production
  COMPOSE_FILE := docker-compose.prod.yml
else
  ENV_FILE := .env
  COMPOSE_FILE := docker-compose.yml
endif

COMPOSE := docker compose --env-file $(ENV_FILE) -f $(COMPOSE_FILE)

.PHONY: help db-pull db-up db-status db-logs db-psql db-psql-test db-down db-generate db-migrate db-migrate-test db-migrate-status db-migrate-status-test

help:
	@echo "Local:  make <target>"
	@echo "Server: make <target> APP_ENV=production"
	@echo
	@echo "  make db-pull                 Pull the Postgres image"
	@echo "  make db-up                   Start Postgres"
	@echo "  make db-status               Show container status"
	@echo "  make db-logs                 Follow Postgres logs"
	@echo "  make db-psql                 Open psql"
	@echo "  make db-psql-test            Open psql on the server test database"
	@echo "  make db-down                 Stop Postgres and keep data"
	@echo "  make db-generate             Generate Prisma Client"
	@echo "  make db-migrate              Apply pending Prisma migrations"
	@echo "  make db-migrate-test         Apply pending migrations on the server test database"
	@echo "  make db-migrate-status       Show Prisma migration status"
	@echo "  make db-migrate-status-test  Show migration status on the server test database"

db-pull:
	$(COMPOSE) pull

db-up:
	$(COMPOSE) up -d

db-status:
	$(COMPOSE) ps

db-logs:
	$(COMPOSE) logs -f

db-psql:
ifeq ($(APP_ENV),production)
	$(COMPOSE) exec postgres psql -U "$$(grep -E '^POSTGRES_PROD_USER=' $(ENV_FILE) | cut -d '=' -f 2-)" -d "$$(grep -E '^POSTGRES_PROD_DB=' $(ENV_FILE) | cut -d '=' -f 2-)"
else
	$(COMPOSE) exec postgres psql -U "$$(grep -E '^POSTGRES_USER=' $(ENV_FILE) | cut -d '=' -f 2-)" -d "$$(grep -E '^POSTGRES_DB=' $(ENV_FILE) | cut -d '=' -f 2-)"
endif

db-psql-test:
ifneq ($(APP_ENV),production)
	@echo "db-psql-test is only for APP_ENV=production"
	@exit 1
endif
	$(COMPOSE) exec postgres-test psql -U "$$(grep -E '^POSTGRES_TEST_USER=' $(ENV_FILE) | cut -d '=' -f 2-)" -d "$$(grep -E '^POSTGRES_TEST_DB=' $(ENV_FILE) | cut -d '=' -f 2-)"

db-down:
	$(COMPOSE) down

db-generate:
	npx prisma generate

db-migrate:
	APP_ENV=$(APP_ENV) npx prisma migrate deploy

db-migrate-test:
ifneq ($(APP_ENV),production)
	@echo "db-migrate-test is only for APP_ENV=production"
	@exit 1
endif
	APP_ENV=production DATABASE_URL="$$(grep -E '^DATABASE_URL_TEST=' $(ENV_FILE) | cut -d '=' -f 2-)" npx prisma migrate deploy

db-migrate-status:
	APP_ENV=$(APP_ENV) npx prisma migrate status

db-migrate-status-test:
ifneq ($(APP_ENV),production)
	@echo "db-migrate-status-test is only for APP_ENV=production"
	@exit 1
endif
	APP_ENV=production DATABASE_URL="$$(grep -E '^DATABASE_URL_TEST=' $(ENV_FILE) | cut -d '=' -f 2-)" npx prisma migrate status
