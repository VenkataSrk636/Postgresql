#!/bin/sh
set -eu
: "${LIQUIBASE_COMMAND_URL:?}" "${LIQUIBASE_COMMAND_USERNAME:?}" "${LIQUIBASE_COMMAND_PASSWORD:?}"
exec docker run --rm --network "${DB_NETWORK:-bridge}" \
  -v "$PWD:/liquibase/changelog:ro" -w /liquibase/changelog \
  -e LIQUIBASE_COMMAND_URL -e LIQUIBASE_COMMAND_USERNAME -e LIQUIBASE_COMMAND_PASSWORD \
  liquibase/liquibase:4.33 --defaults-file=/liquibase/changelog/liquibase.properties --search-path=/liquibase/changelog "$@"
