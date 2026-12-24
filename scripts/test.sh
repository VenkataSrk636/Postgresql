#!/bin/sh
set -eu
export DB_NETWORK="employee-test-$$-$(date +%s)"
export LIQUIBASE_COMMAND_URL=jdbc:postgresql://db:5432/postgres
export LIQUIBASE_COMMAND_USERNAME=postgres
export LIQUIBASE_COMMAND_PASSWORD="$(openssl rand -hex 16)"
docker network create "$DB_NETWORK" >/dev/null
trap 'docker rm -fv "$DB_NETWORK" >/dev/null; docker network rm "$DB_NETWORK" >/dev/null' EXIT
docker run -d --name "$DB_NETWORK" --network "$DB_NETWORK" --network-alias db \
  -e POSTGRES_PASSWORD="$LIQUIBASE_COMMAND_PASSWORD" postgres:17-alpine >/dev/null
docker exec "$DB_NETWORK" sh -c 'for i in $(seq 30); do pg_isready -h localhost -U postgres && exit 0; sleep 1; done; exit 1'
sql() { docker exec -i "$DB_NETWORK" psql -U postgres -v ON_ERROR_STOP=1 -At "$@"; }
lb=./scripts/liquibase.sh
$lb validate
$lb update-sql
$lb update
$lb update
sql <<'SQL'
INSERT INTO hr.departments (department_name) VALUES ('Engineering');
CALL hr.add_employee('Alex', ' Alex@Example.org ', 1);
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM hr.get_employee(1) WHERE email='alex@example.org')
       OR NOT EXISTS (SELECT FROM hr.employee_details WHERE department_name='Engineering')
    THEN RAISE EXCEPTION 'Employee lookup failed'; END IF;
    BEGIN
        CALL hr.add_employee('Duplicate', 'alex@example.org', 1);
        RAISE EXCEPTION 'Expected duplicate rejection';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;
    BEGIN
        CALL hr.add_employee('Missing', 'missing@example.org', 99);
        RAISE EXCEPTION 'Expected foreign key rejection';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
END;
$$;
SQL
count=$(sql -c 'SELECT count(*) FROM databasechangelog')
$lb rollback-count --count="$count"
test "$(sql -c "SELECT to_regnamespace('hr') IS NULL")" = t
$lb update
test "$(sql -c 'SELECT count(*) FROM databasechangelog')" = "$count"
