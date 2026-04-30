# Infrastructure (Local Development)

This repository contains the local development setup for the insurance platform.

## Setup

1. Copy environment file:

```
cp .env.example .env
```

2. Start services:

```
docker compose -f docker-compose.local.yml --env-file .env up -d
```

## Stop Services

Stop running services without removing containers:

```
docker compose -f docker-compose.local.yml --env-file .env stop
```

Stop and remove containers and the local Docker network:

```
docker compose -f docker-compose.local.yml --env-file .env down
```

Stop services and delete local Postgres data:

```
docker compose -f docker-compose.local.yml --env-file .env down -v
```

Use `down -v` only when you want to reset the local database.

## Postgres

Postgres runs locally and is used by backend services.

## Notes

* This setup is for **local development only**
* Database schema is managed inside each service
* Do not commit `.env` files
