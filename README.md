# PostgreSQL migrations

The employee database demonstrates Liquibase 4.33 on PostgreSQL 17.
Run commands from the repository root with Docker, a POSIX shell and OpenSSL.

## Test locally

```sh
./scripts/test.sh
```

This creates a private Docker network and a temporary database. It validates
the XML, prints the planned SQL, applies the release twice, checks employee
creation, email normalization, uniqueness, department references and reads,
then rolls back all changes and reapplies them. Test rows stay in Docker.

## Release layout

`liquibase.properties` selects `employee_db/db.changelog-master.xml`.
The master includes release changelogs in deployment order.

| v1.0.0 directory | Purpose |
| --- | --- |
| schemas, tables | Create hr, departments and employees |
| constraints, indexes | Reference departments and index the referencing column |
| functions, procedures | Look up an employee by ID and insert an employee |
| views, triggers | Join department names and trim and lowercase email before writes |
| rollback | Drop SQL objects in reverse changeset order |

Use XML for structural changes and reference PostgreSQL SQL files with
`splitStatements="false"` for routine bodies. Keep each script to one statement.
To add a release, create a new directory under `employee_db/releases`, assign
unique changeset IDs, add rollback logic and append the release include to
the master. Preserve applied files and paths. Extend the tests and submit a
pull request describing data impact, dependencies and recovery steps.

## Jenkins

Use a trusted multibranch Pipeline agent with Docker access, OpenSSL and
Credentials Binding. Keep deployment credentials unavailable to untrusted
builds. TEST_ONLY is the default. For each target (DEV, QA, UAT, PROD)
configure a secret text credential such as `employee-DEV-url` containing a
Docker-reachable JDBC URL and a username/password credential such as
`employee-DEV-db`. The database must exist and the role must be able to
create the hr schema and Liquibase tracking tables.

On main, select one target per build. Review the SQL before approving.
Promote the same tested commit through the environments in order.
The job does not enforce promotion order. Never commit credentials.

## Recovery

With LIQUIBASE_COMMAND_URL, LIQUIBASE_COMMAND_USERNAME and
LIQUIBASE_COMMAND_PASSWORD supplied by a secret manager, inspect history
and preview the exact number of changesets to reverse. Example for one change:

```sh
./scripts/liquibase.sh history
./scripts/liquibase.sh rollback-count-sql --count=1
```

After review and backup, use `rollback-count --count=1` for that example.
Reversing table creation deletes rows. Prefer a corrective release for
populated databases. The initial migration expects no existing hr schema.

## Original repository setup

The following commands are retained for historical reference only.

```sh
echo "# Postgresql" >> README.md
git init
git add README.md
git commit -m "first commit"
git branch -M main
git remote add origin https://github.com/VenkataSrk636/Postgresql.git
git push -u origin main

```
