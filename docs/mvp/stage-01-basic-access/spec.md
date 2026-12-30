# Stage 1. Basic access

**Release:** MVP  
**Before starting:** stage 0 finished and tested

## Goal

Only the two approved users can enter, and every later request knows who is asking.

## Features

### 1.1 Log in with email and password

Feature area 10

- The email ignores upper and lower case.
- A wrong email and a wrong password give the same message.
- After 5 failed attempts, wait 15 minutes for that email and address.

### 1.2 Password storage

Feature area 10

- Argon2id with a different salt per user: at least 19 MiB of memory, 2 passes and 1 thread.
- If the email does not exist, do the same work anyway, so the response time reveals nothing.

### 1.3 Session

Feature area 10

- The token is 32 random bytes and the database stores only its SHA-256.
- It lasts 30 days.
- Phone: keep the token in `expo-secure-store`. Web: `HttpOnly`, `Secure`, `SameSite` cookie, never `localStorage`.

### 1.4 Log out

Feature area 10

- Revokes the session in the database, not only on the device.

### 1.5 Create users

Feature area 10

- Private command, for example `cargo run --bin create_user`. There is no public sign-up.
- The same command changes a password until stage 8, and revokes that user's sessions.

## Database

File: `0001_basic_access.sql`

| Change | Items |
|---|---|
| New tables | `app_user`, `user_session` |

- `app_user`: `password_hash` is optional because in stage 8 a user can enter only with Google.
- `user_session`: valid if it is not revoked and has not expired.

## API

Proposed endpoints. All of them need a session, except login.

| Endpoint | What it does |
|---|---|
| `POST /auth/login` | Email and password. Creates the session |
| `POST /auth/logout` | Revokes the current session |
| `GET /me` | Name and email of the logged-in user |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`entrar.html`](mobile/entrar.html) ([web](web/entrar.html)) | Email and password; Google and "forgot password" from stage 8 |
| [`sesion.html`](mobile/sesion.html) ([web](web/sesion.html)) | Who is logged in, and log out |

## Cases to handle

- Expired or revoked session: answer `401` and go back to login.
- Web requests that change data must check their origin, because the cookie is sent automatically.

## Done when

- [ ] Both users can log in and out on a phone and on the web.
- [ ] A request without a valid session gets `401`.
- [ ] A logged-out token stops working at once.
- [ ] The database holds no readable password or token.

## Not in this stage

- Google login, password reset and first steps (stage 8).
