# Stage 0. Scaffold

**Release:** MVP  
**Before starting:** nothing

## Goal

Prove that the app, the API and the database work together, locally and deployed. No product features.

## Features

### 0.1 Expo app

- TypeScript, Expo Router and one codebase for iOS, Android and web.
- The API address comes from an environment variable.

### 0.2 Actix API

- Multi-stage Dockerfile whose final image holds only the program.
- Listens on `0.0.0.0` and reads `PORT`.
- One small `sqlx` connection pool, created at startup.
- Accepts web requests only from the app address (CORS).

### 0.3 System status

- The screen shows the app, the API and the database separately.
- If the database fails, the API still answers and says which part failed.

## Database

File: `0000_scaffold.sql`

| Change | Items |
|---|---|
| New tables | None |

- No tables. The SQL file only holds the query for the connection check, so do not add it to the migrations.

## API

Proposed endpoints. No session is needed yet.

| Endpoint | What it does |
|---|---|
| `GET /health` | `200` with `{api, database}`, or `503` if the database does not answer in 2 seconds |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`estado-del-sistema.html`](mobile/estado-del-sistema.html) ([web](web/estado-del-sistema.html)) | Status of the app, API and database, with its error state |

## Cases to handle

- The API is unreachable: show "Sin conexión" and a retry button.
- The database is asleep: wait up to 2 seconds before reporting an error.

## Done when

- [ ] The status screen shows everything OK on a phone and on the deployed web.
- [ ] Stopping the database shows its error without closing the app.
- [ ] The database password is not in the repository or in the app.

## Not in this stage

- Login, menus and any real data.
