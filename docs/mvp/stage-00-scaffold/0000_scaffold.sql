-- MyBills - Stage 0: scaffold
-- No tables in this stage: it only proves that the app, API and database connect.
-- PostgreSQL 15+. Run it on an empty database.
-- psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -1 -f 0000_scaffold.sql

-- Used by GET /health to check the connection.
SELECT 1;
