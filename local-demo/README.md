# Local release demo

Use local-demo/master.xml from the repository root with Liquibase 4.33.
v2.0.0 creates ccaas.release_demo. v2.1.0 adds nullable release_notes
(varchar 500), preserving existing rows. PostgreSQL takes a table lock.
Review update-sql for each environment before approving the same Git revision
in DEV, QA, UAT and PROD. Verify the column and databasechangelog after each
deployment. A rollback drops release_notes and any values stored there.
Keep credentials and Jenkins job configuration outside this public branch.
