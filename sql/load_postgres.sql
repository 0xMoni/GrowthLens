-- GrowthLens - load cleaned CSVs into PostgreSQL
-- Run from the repo root:  psql -d growthlens -f sql/load_postgres.sql
\copy campaigns     FROM 'data/clean/campaigns.csv'     WITH (FORMAT csv, HEADER true)
\copy users         FROM 'data/clean/users.csv'         WITH (FORMAT csv, HEADER true)
\copy user_activity FROM 'data/clean/user_activity.csv' WITH (FORMAT csv, HEADER true)
\copy subscriptions FROM 'data/clean/subscriptions.csv' WITH (FORMAT csv, HEADER true)
ANALYZE;
