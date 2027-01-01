# Fard Bag Store

Next.js storefront with Persian (`fa`) and English (`en`) support.

Next.js runs on the host. PostgreSQL runs in Docker.

## Prerequisites

- Node.js 20.19+
- Docker and Docker Compose
- `make`

## Local

1. Install dependencies and generate Prisma Client:

```bash
npm install
```

2. Create the local env file:

```bash
cp .env.example .env
```

3. Pull and start Postgres:

```bash
make db-pull
make db-up
```

4. Confirm the container is healthy:

```bash
make db-status
```

5. Apply migrations. This creates the `users` table and later tables:

```bash
make db-migrate
make db-migrate-status
```

6. Start the app:

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000).

Default local `DATABASE_URL`:

```text
postgresql://fard:fard@localhost:5432/fard_bag_store?schema=public
```

## Production

On the server:

1. Install dependencies and generate Prisma Client:

```bash
npm install
```

2. Create the server env file:

```bash
cp .env.production.example .env.production
```

3. Set strong values for `POSTGRES_PROD_PASSWORD` and `POSTGRES_TEST_PASSWORD`. Update `DATABASE_URL` and `DATABASE_URL_TEST` to match. Generate a password with:

```bash
openssl rand -base64 32
```

If a password contains `@`, `:`, `/`, `?`, `#`, `[`, `]`, or `%`, URL-encode it in the connection strings.

4. Pull and start production and test Postgres:

```bash
make db-pull APP_ENV=production
make db-up APP_ENV=production
```

5. Confirm both containers are healthy:

```bash
make db-status APP_ENV=production
```

6. Apply migrations on the test database, then on production:

```bash
make db-migrate-test APP_ENV=production
make db-migrate-status-test APP_ENV=production
make db-migrate APP_ENV=production
make db-migrate-status APP_ENV=production
```

7. Build and start the app:

```bash
npm run build
npm run start
```

The deployed app uses `DATABASE_URL` and must point at the production database.

Server Postgres ports are bound to `127.0.0.1` only.

## Laptop access to the server test database

Do not connect local development to the production database.

On the laptop:

```bash
ssh -L 5433:127.0.0.1:5433 user@your-server
```

Then set the laptop `DATABASE_URL` to the server test database, using the tunnel port:

```text
postgresql://fard_test:<POSTGRES_TEST_PASSWORD>@127.0.0.1:5433/fard_bag_store_test?schema=public
```

Keep the laptop Docker Postgres on `5432` if it is running.

Apply migrations on the server test database before using it from a laptop.

## Users table

The first migration creates `users`:

| Column | Notes |
| --- | --- |
| `id` | Primary key |
| `phone_number` | Required and unique, for example `09123456789` |
| `password` | Required. Store a hash from `hashPassword` in `src/lib/password.ts`, never the plain password |
| `first_name` | Required. Persian or English |
| `last_name` | Required. Persian or English |
| `email` | Optional and unique |
| `role` | Required. `admin` or `user` |
| `created_at` | Set automatically |
| `updated_at` | Set automatically |

A strong password has at least 8 characters, with uppercase, lowercase, a number, and a special character.

## Database commands

Local:

```bash
make db-pull
make db-up
make db-status
make db-logs
make db-psql
make db-down
make db-generate
make db-migrate
make db-migrate-status
```

Production:

```bash
make db-pull APP_ENV=production
make db-up APP_ENV=production
make db-status APP_ENV=production
make db-logs APP_ENV=production
make db-psql APP_ENV=production
make db-psql-test APP_ENV=production
make db-down APP_ENV=production
make db-migrate APP_ENV=production
make db-migrate-status APP_ENV=production
make db-migrate-test APP_ENV=production
make db-migrate-status-test APP_ENV=production
```

`make db-down` keeps data. To delete local data:

```bash
docker compose down -v
```

To delete server data:

```bash
docker compose --env-file .env.production -f docker-compose.prod.yml down -v
```

## App scripts

```bash
npm run dev
npm run build
npm run start
npm run lint
```
