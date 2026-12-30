# Stage 11. Investments

**Release:** Version 3  
**Before starting:** stage 10 finished and tested

## Goal

Follow your investments without counting them as spending. This completes version 3.

## Features

### 11.1 Open an investment

Feature area 7

- Certificate of deposit, bond, stock or crypto.
- It is a transfer to an investment account, not an expense.
- Maturity and rates (TNA and TEA) only for fixed income.

### 11.2 Record movements

Feature area 7

- Add capital, withdraw, collect interest or close.
- Capital returns as a transfer. Only the interest is income.

### 11.3 Portfolio

Feature area 7

- Active and closed positions, capital, interest collected and next maturity.

### 11.4 Investments in the totals

Feature area 8

- Accounts and month-end include them.
- Interest is separate from work income and does not affect the shared split.

## Database

File: `0011_investments.sql`

| Change | Items |
|---|---|
| New tables | `investment_type`, `investment`, `investment_transaction` |
| Updated views and procedures | `v_monthly_income` |

- Order: first the transaction, then the investment that points to it.
- Closing a position with interest creates two transactions: the interest and the return of capital.
- The database is now equal to `schema_final.sql`.

## API

Proposed endpoints. All of them need a session.

| Endpoint | What it does |
|---|---|
| `GET /investments?status=active` | Portfolio |
| `POST /investments` | Open |
| `GET /investments/{id}` | Detail and movements |
| `POST /investments/{id}/movements` | Add, withdraw, interest or close |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`inicio.html`](mobile/inicio.html) ([web](web/inicio.html)) | Home summary with what exists at this stage |
| [`inversiones.html`](mobile/inversiones.html) ([web](web/inversiones.html)) | Active and closed positions |
| [`detalle-de-inversion.html`](mobile/detalle-de-inversion.html) ([web](web/detalle-de-inversion.html)) | Detail of one position |
| [`nueva-inversion.html`](mobile/nueva-inversion.html) ([web](web/nueva-inversion.html)) | Open a position |
| [`movimiento-de-inversion.html`](mobile/movimiento-de-inversion.html) ([web](web/movimiento-de-inversion.html)) | Add, withdraw, interest or close |
| [`movimientos.html`](mobile/movimientos.html) ([web](web/movimientos.html)) | Month list with type filters |
| [`cuentas.html`](mobile/cuentas.html) ([web](web/cuentas.html)) | Accounts by use and total in pesos |
| [`cierre-de-mes.html`](mobile/cierre-de-mes.html) ([web](web/cierre-de-mes.html)) | Net worth at the end of the month |
| [`mas.html`](mobile/mas.html) ([web](web/mas.html)) | Menu with the sections available at this stage |

## Cases to handle

- A closed position accepts no more movements.
- You cannot withdraw more than the available capital.
- Everything in a closing is saved together or not at all.
- Record the interest in the investment account and then transfer it, or directly in the destination account. Choose one way and always use it.

## Done when

- [ ] Opening and closing a certificate of deposit leaves only the interest as income.
- [ ] Account totals and month-end include the investment once.
- [ ] The database matches `schema_final.sql`.
- [ ] The data recorded in the previous stages is unchanged.

## Not in this stage

- Market value of stocks, bonds and crypto. The app shows what you put in plus interest.
