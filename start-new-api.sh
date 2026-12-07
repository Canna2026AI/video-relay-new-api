#!/bin/sh
set -eu

SQL_DSN=${SQL_DSN:-${DATABASE_URL:-}}
: "${SQL_DSN:?Set SQL_DSN or connect a Postgres database with DATABASE_URL}"
: "${SESSION_SECRET:?Set the New API session secret}"
: "${CRYPTO_SECRET:?Set the New API encryption secret}"
export SQL_DSN

if [ -n "${VERCEL_URL:-}" ]; then
    export SESSION_COOKIE_SECURE=true
    export SESSION_COOKIE_TRUSTED_URL="${SESSION_COOKIE_TRUSTED_URL:-https://$VERCEL_URL}"
fi

exec /new-api --log-dir= "$@"
