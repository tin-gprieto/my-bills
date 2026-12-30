# Stage 2. Accounts and categories

**Release:** MVP  
**Before starting:** stage 1 finished and tested

## Goal

Load the places where you keep money and the categories you will use.

## Features

### 2.1 Accounts and wallets

Feature area 3

- Name, use (work, savings or cash), bank or wallet, currency and opening balance.
- The name cannot repeat for the same person.
- An account is deactivated, not deleted, once it has transactions.
- The currency cannot change once it has transactions.

### 2.2 Categories

Feature area 1

- Type (expense, income or transfer) and color.
- The name cannot repeat. A category with transactions cannot be deleted.
- Create the basic categories for each user.

### 2.3 Currencies

Feature area 9

- ARS is always 1. Add USD with its current rate.
- The current rate is used only to show today's total in pesos.

## Database

File: `0002_accounts_categories.sql`

| Change | Items |
|---|---|
| New tables | `currency`, `category`, `account_type`, `account` |
| New procedures and functions | `set_updated_at` |

- `account_type` comes loaded with fixed ids. Id 2 is savings and stage 6 depends on it.
- The type "investment" exists but stays hidden until stage 11.
- `currency` has no owner: both users share the same rates.

## API

Proposed endpoints. All of them need a session.

| Endpoint | What it does |
|---|---|
| `GET, POST /accounts` | List and create |
| `PATCH /accounts/{id}` | Edit or deactivate |
| `GET, POST /categories` | List and create |
| `PATCH, DELETE /categories/{id}` | Edit or delete |
| `GET, POST /currencies` | List and add |
| `PATCH /currencies/{id}` | Update the current rate |
| `GET /account-types` | Types to choose from |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`cuentas.html`](mobile/cuentas.html) ([web](web/cuentas.html)) | Accounts by use and total in pesos |
| [`nueva-cuenta.html`](mobile/nueva-cuenta.html) ([web](web/nueva-cuenta.html)) | Use, currency and opening balance |
| [`categorias.html`](mobile/categorias.html) ([web](web/categorias.html)) | Categories by type |
| [`monedas.html`](mobile/monedas.html) ([web](web/monedas.html)) | Current rates |
| [`mas.html`](mobile/mas.html) ([web](web/mas.html)) | Menu with the sections available at this stage |

## Cases to handle

- Repeated name: `409` with a clear message next to the field.
- Another user's id: `404`, the same as if it did not exist.
- Amounts travel as text, not as decimal numbers, so cents are not lost.

## Done when

- [ ] Your real accounts are loaded and their total in pesos is right.
- [ ] One user cannot see or edit the other's accounts.

## Not in this stage

- Calculated balances and account detail (stage 3), savings per month (stage 6).
