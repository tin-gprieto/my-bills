# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

MyBills is a personal finance app for two approved users: Expo (iOS, Android, web), an Actix Web API with sqlx, and PostgreSQL (Neon in production, Docker locally). `README.md` covers setup, ports and troubleshooting; it and the code comments are in Spanish, `docs/` is in English, and the UI is in Spanish (es-AR).

## Three repositories

This is the hub repo (shared `docs/`, `Makefile`). `client/` (`my-bills-client`) and `api/` (`my-bills-api`) are git submodules with their own history, and all three are public.

A change inside a submodule takes two commits: first in the submodule (`git switch main` before editing, since a fresh clone leaves it in detached HEAD), then in this repo to record the new submodule commit. Push the submodule first.

## Commands

Run from the root; `make help` lists all of them.

```bash
make setup     # after cloning: submodules, dependencies, .env files
make web       # database + API (8088) + web (8081)
make mobile    # same, but opens the app on Android (emulator or USB device); override with LAN_IP=...
make check     # both projects: fmt, clippy, cargo test, tsc, expo lint
make db-shell  # psql against the dev database (port 5440)
```

Per project: `make check-api` and `make check-client`.

```bash
cd api && cargo test --test health                                      # one test file
cd api && cargo test reports_the_database_error_without_failing         # one test
```

The client has no test runner yet.

## Working in `client/`

Read `client/AGENTS.md` before writing code: check the docs of the installed Expo SDK instead of relying on memory, and install packages with `npx @expo/agent-cli install`, not `npm install <pkg>`.

Routes live in `src/app/` (Expo Router); everything else stays outside it. `EXPO_PUBLIC_*` variables are compiled into the app, so they never hold secrets. The web build is a single-page app (`web.output: "single"`).

## Working in `api/`

`src/lib.rs` holds configuration, pool, CORS and handlers so that `tests/` can build the app; `src/main.rs` only wires them together. The pool is lazy on purpose: the API must start and answer `/health` while the database is down. CORS rejects other origins outright (`block_on_origin_mismatch`).

The `Dockerfile` produces a static binary on `scratch`, so nothing at runtime can depend on files or a shell in the image (TLS uses rustls with bundled roots).

## Development follows the stages in `docs/`

`docs/development_plan.md` defines stages 0–11. Each stage folder (`docs/mvp/`, `docs/version-*/`) has `spec.md` (features, API, edge cases, "Done when", "Not in this stage"), the SQL that stage adds, and `mobile/` and `web/` HTML mockups that the screens must follow. Read the whole folder before implementing a stage, and do not pull features from later ones. A stage is finished only when its "Done when" holds on a phone and on the web.

Current state: stage 0 works locally; deployment and the check on a phone are pending.

Rules that apply across stages:

- Each stage adds its own migration to `api/migrations/`, under the same name as its SQL file in `docs/`. `0000_scaffold.sql` is not a migration. Never edit an applied migration.
- New columns on tables that already have data start as optional.
- Every API query filters by the logged-in user (or their group for shared data), and a test checks that one user cannot read another's data. The composite foreign keys in the schema stop cross-user references but do not filter rows.
- `docs/schema_final.sql` is the target after stage 11 (the plan calls it `mybills_schema_postgres.sql`). Apply either it or the stage files to a database, never both.
- Much of the logic lives in the database (views such as `v_account_balance`, procedures such as `create_recurring_expenses`): balances are calculated, never stored by the app.
