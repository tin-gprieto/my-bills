# Stage 8. Complete access

**Release:** Version 1  
**Before starting:** stage 7 finished and tested

## Goal

Let each person recover access without help. This completes version 1.

## Features

### 8.1 Log in with Google

Feature area 10

- Only for users that already exist. An unknown account is rejected and nothing is created.
- The first time, link it only if Google says the email is verified and it matches a user.
- After that, search by Google's permanent id (`sub`), never by email.

### 8.2 Reset the password

Feature area 10

- The link works once and expires in 30 minutes.
- The answer is always the same, whether the email exists or not.
- Changing it closes all the other sessions.

### 8.3 New password

Feature area 10

- At least 12 characters. Allow long phrases and pasting.

### 8.4 First steps

Feature area 10

- Accounts, cards, categories and currencies. Each step can be skipped.

## Database

File: `0008_complete_access.sql`

| Change | Items |
|---|---|
| New tables | `user_identity`, `password_reset_token` |

- `user_identity` stores the Google id. `password_reset_token` stores only the SHA-256 of the token.
- You need Google credentials for iOS, Android and web, and an email service.

## API

Proposed endpoints. They are used without a session.

| Endpoint | What it does |
|---|---|
| `POST /auth/google` | Validates the Google token and creates the session |
| `POST /auth/password/forgot` | Sends the link |
| `POST /auth/password/reset` | Token and new password |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`entrar.html`](mobile/entrar.html) ([web](web/entrar.html)) | Email and password; Google and "forgot password" from stage 8 |
| [`olvide-mi-contrasena.html`](mobile/olvide-mi-contrasena.html) ([web](web/olvide-mi-contrasena.html)) | Ask for the reset link |
| [`contrasena-nueva.html`](mobile/contrasena-nueva.html) ([web](web/contrasena-nueva.html)) | Screen opened by the link |
| [`primeros-pasos.html`](mobile/primeros-pasos.html) ([web](web/primeros-pasos.html)) | Starting guide |

## Cases to handle

- The API must check the signature, issuer, audience and expiry of the Google token.
- Limit how many emails can be requested per hour.
- Asking for a new link cancels the previous ones.
- The link must open the app on the phone and the page on the web.

## Done when

- [ ] An approved user enters with Google on a phone and on the web.
- [ ] An unknown Google account is rejected.
- [ ] A used, expired or replaced link fails.
- [ ] After a reset, the old sessions stop working.
- [ ] The data recorded in the previous stages is unchanged.

## Not in this stage

- Public sign-up, other providers and two-step verification.
