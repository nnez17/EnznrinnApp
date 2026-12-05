# Enznrinn

Savings, wishlist, diary and cycle tracker for two people.

Turborepo monorepo: the Go API, the Flutter client and the Drizzle schema are
separate workspaces, orchestrated by one task graph.

```
apps/
  api/        Go + Gin + pgx          (package.json -> go tasks)
  mobile/     Flutter (Riverpod, Dio) (package.json -> flutter tasks)
packages/
  database/   Drizzle schema + migrations (source of truth for DDL)
```

Turborepo is a JS tool, so the Go and Flutter apps carry a thin `package.json`
whose scripts shell out to their native toolchain. `apps/mobile/scripts/flutter.ts`
resolves the Flutter SDK from `FLUTTER_ROOT` (or PATH), since Turbo does not
inherit a GUI terminal's PATH.

## Prerequisites

| Tool | Why |
| --- | --- |
| Go 1.25+ | API |
| Flutter 3.50+ | client |
| Bun 1.4+ | workspace install, Turbo, drizzle-kit |
| Android SDK + NDK | Android builds |

Set `FLUTTER_ROOT`, `ANDROID_HOME` and `JAVA_HOME` in `.env` when they are not on
PATH — Turbo passes them through (`globalEnv` in `turbo.json`).

## Setup

```sh
bun install                      # workspaces + turbo + drizzle-kit
cp .env.example .env             # then fill DATABASE_URL (Neon)
bun run db:migrate               # Drizzle owns the schema
```

## Run

```sh
bun run dev                      # api + mobile in parallel
# or individually
bun run --filter=@enznrinn/api dev
bun run --filter=@enznrinn/mobile dev -- --dart-define=API_URL=http://<host>:8080
```

The API reads the repo-root `.env` from any working directory.

## Tasks

| Command | Does |
| --- | --- |
| `bun run check` | `go vet`, `flutter analyze`, `drizzle-kit check` |
| `bun run test` | Go tests + Flutter tests |
| `bun run build` | Go binary + debug APK |
| `bun run db:generate` | schema change -> new SQL migration |
| `bun run db:migrate` | apply pending migrations |

Filter to one workspace with `bun run <task> --filter=@enznrinn/api`.

## Database workflow

`packages/database/schema/*.ts` is the single source of truth.

1. Edit the schema.
2. `bun run db:generate` — writes `packages/database/migrations/NNNN_*.sql`.
3. Review the SQL (custom data migrations: `bunx drizzle-kit generate --custom`).
4. `bun run db:migrate` — tracked in `drizzle.__drizzle_migrations`.

The Go API never issues DDL and has no migration runner: it reads/writes the
tables Drizzle owns, through `pgx`.

## Architecture

- **API** (`apps/api`): `handlers` (HTTP/DTO) → `services` (business logic) →
  `repositories` (SQL). Derived data is computed server-side.
- **Client** (`apps/mobile`): feature-first, `core/design` design system, no
  business logic — it renders what the API returns.
- **Database** (`packages/database`): Drizzle schema, migrations, seed.

Design and product specs: `DESIGN.md`, `PRD.md`. Client details: `apps/mobile/README.md`.
