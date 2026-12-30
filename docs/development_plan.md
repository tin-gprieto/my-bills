# MyBills: incremental development plan

Stack: Expo (iOS, Android, web), Actix API with sqlx, PostgreSQL on Neon.
Final database: `mybills_schema_postgres.sql` (24 tables, 11 views, 3 procedures). Each stage adds only the part it needs.

| Release | Stages | Feature areas |
|---|---|---|
| **MVP** | 0 to 3 | Basics of 1, 3, 9 and 10 |
| **Version 1** | 4 to 8 | 1, 2, 3, 4, 8, 9 and 10 complete, except what depends on 5, 6 and 7 |
| **Version 2** | 9 | 6 (shared expenses) |
| **Version 3** | 10 and 11 | 5 (taxes) and 7 (investments) |

Feature areas: 1 income, expenses and transactions; 2 recurring bills; 3 accounts and savings; 4 credit cards; 5 taxes; 6 shared expenses; 7 investments; 8 analysis and month-end; 9 currencies and indicators; 10 users and security.

## Rules for every stage

1. One stage at a time. The next one starts only when "Done when" is true on a phone and on the web.
2. Each stage has its own database migration. Never edit a migration that was already applied: add a new one.
3. Try each migration on a Neon branch before running it on the real data.
4. Every API query filters by the logged-in user, and a test checks that one user cannot read the other's data.
5. New columns on tables with data start as optional, so existing rows keep working.

---

## MVP

### Stage 0. Scaffold

- **Goal:** the three parts talk to each other. No features.
- **App:** Expo project with TypeScript and Expo Router, one screen that shows the API status.
- **API:** Actix project with Dockerfile, configuration by environment variables, and `/health`, which also checks the database.
- **Tables:** none. sqlx creates its own migration table.
- **Done when:** the deployed app shows "API OK, database OK" on a phone and on the web.

### Stage 1. Basic access

- **Features (10):** log in with email and password, stay logged in, log out, Argon2id, separate data per person.
- **Tables:** `app_user`, `user_session`
- **Screens:** log in, session
- **Notes:** no public sign-up. Users are created, and passwords changed, with a private command until stage 8. Limit repeated failed logins.
- **Done when:** both users can log in, and a request without a valid session is rejected.

### Stage 2. Accounts and categories

- **Features (3, 1, 9):** create, edit and deactivate accounts and wallets with an opening balance; manage categories with type and color; manage currencies and current rates.
- **Tables:** `currency`, `account_type`, `account`, `category`
- **Also:** `set_updated_at` and its trigger
- **Screens:** accounts, new account, categories, currencies, more
- **Done when:** your real accounts and categories are loaded.

### Stage 3. Transactions (the MVP is ready)

- **Features (1, 3, 8):** record, edit and delete income, expenses and transfers, including buying dollars; see them by month and by week; automatic balances; simple home summary with balances, income and expenses.
- **Tables:** `period`, `transaction` (without `group_id`)
- **Views:** `v_account_balance`
- **Screens:** home, new transaction, edit transaction, month list, week view, accounts, account detail, empty month
- **Notes:** the API creates each month in `period` when it is first needed.
- **Done when:** the app balances match your real accounts.

### MVP test

Use it with real data for at least two weeks, with a change of month if possible. Check before continuing:

- Recording an expense on the phone is quick enough to do every day.
- Balances match the bank and wallets without manual fixes.
- A dollar purchase changes both accounts correctly.
- You wrote down what is missing or annoying. Fix that before stage 4.

---

## Version 1

### Stage 4. Recurring bills

- **Features (2):** bills with a start month and an optional end month, monthly pending bills, confirm payment, change the amount for one month or for future months.
- **Tables:** `recurring_bill`, `recurring_expense` (paid from an account only; without `credit_card_id` and `group_id`)
- **Procedure:** `create_recurring_expenses`, run every month by a scheduled call to the API
- **Screens:** recurring bills, new recurring bill; pending bills on home
- **Done when:** a new month creates its bills once, and confirming one lowers the account balance.

### Stage 5. Credit cards

- **Features (4, 2):** cards and their payment account, installment purchases, pay the card bill, charge recurring bills to a card.
- **Tables:** `credit_card`, `credit_installment` (without `group_id`)
- **Changes:** add `credit_card_id` to `recurring_bill` and `recurring_expense`, make `account_id` optional, require exactly one of the two, and update `create_recurring_expenses`
- **Screens:** cards, new card, installment purchase, pay card
- **Done when:** paying the card bill marks its installments as paid and lowers the account once.

### Stage 6. Savings and indicators

- **Features (3, 9):** savings per month and in total; monthly inflation; monthly dollar rates.
- **Tables:** `inflation`, `exchange_rate`
- **Function and view:** `ars_rate_at`, `v_monthly_savings`
- **Screens:** savings, inflation and dollar
- **Done when:** the months you have used are loaded with inflation and at least one dollar rate.

### Stage 7. Analysis and month-end

- **Features (8, 1):** full home summary, month-end balances and card debt, yearly trends, monthly income, income against inflation and the dollar.
- **Tables:** none. Everything is calculated.
- **Views:** `v_month_end_balance`, `v_month_end_card_debt`, `v_monthly_income`, `v_income_real`, `v_income_foreign`, `v_personal_expense`
- **Screens:** month-end, trends, real income
- **Notes:** the income and expense views start in a simple form. Net income equals gross income until stage 10.
- **Done when:** one closed month matches a manual calculation.

### Stage 8. Complete access (version 1 is ready)

- **Features (10):** log in with Google, reset the password by email, first-steps guide.
- **Tables:** `user_identity`, `password_reset_token`
- **Screens:** log in with Google, forgot password, new password, first steps
- **Needs:** Google sign-in credentials and an email service
- **Done when:** an approved user can enter with Google, an unknown Google account is rejected, and a used or expired reset link fails.

---

## Version 2

### Stage 9. Shared expenses (version 2 is ready)

- **Features (6, 1):** group, split by income, equally or custom, who owes whom, settle debts, shared bills and installments, real spending.
- **Tables:** `user_group`, `group_member`, `expense_split`, `settlement`
- **Changes:** add an optional `group_id` to `transaction`, `credit_installment`, `recurring_bill` and `recurring_expense`; update `create_recurring_expenses`, `v_monthly_income` and `v_personal_expense`
- **Views and procedure:** `v_group_weight`, `v_group_balance`, `v_unsplit_expense`, `split_expense`
- **Screens:** shared balance, split an expense, settle debt, group settings
- **Done when:** after a shared expense and its settlement, both balances are zero.

---

## Version 3

### Stage 10. Taxes

- **Features (5):** taxes linked to an income, pending or paid, payment from any account, undo.
- **Tables:** `tax`
- **Changes:** add the `uq_transaction_owner_type` constraint to `transaction`; update `v_monthly_income` and `v_personal_expense`
- **Procedure:** `pay_tax`
- **Screens:** income and taxes, new tax, pay tax
- **Done when:** a pending tax changes nothing, paying it lowers the account, and undoing it restores the balance.

### Stage 11. Investments (version 3 is ready)

- **Features (7):** positions, deposits, withdrawals, interest and closings, maturity dates and rates.
- **Tables:** `investment_type`, `investment`, `investment_transaction`
- **Changes:** update `v_monthly_income` to separate investment interest
- **Screens:** portfolio, position detail, new investment, record movement
- **Done when:** opening and closing a certificate of deposit leaves only the interest as income, and the database matches `mybills_schema_postgres.sql`.

---

## Tables by stage

| Stage | New tables | Total |
|---|---|---|
| 0 | None | 0 |
| 1 | `app_user`, `user_session` | 2 |
| 2 | `currency`, `account_type`, `account`, `category` | 6 |
| 3 | `period`, `transaction` | 8 |
| 4 | `recurring_bill`, `recurring_expense` | 10 |
| 5 | `credit_card`, `credit_installment` | 12 |
| 6 | `inflation`, `exchange_rate` | 14 |
| 7 | None (6 views) | 14 |
| 8 | `user_identity`, `password_reset_token` | 16 |
| 9 | `user_group`, `group_member`, `expense_split`, `settlement` | 20 |
| 10 | `tax` | 21 |
| 11 | `investment_type`, `investment`, `investment_transaction` | 24 |
