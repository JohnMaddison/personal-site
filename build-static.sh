#!/bin/bash

# Build the static site into dist/ for Cloudflare Pages.
# Usage: bash build-static.sh
#
# Personal details are not stored in the repo. On Cloudflare they come from the
# project's build variables; locally they are read from .env (see .env.example).
# This does the same substitution as src/dockerfile.

set -euo pipefail
cd "$(dirname "$0")"

vars=(CONTACT_PHONE CONTACT_EMAIL CONTACT_LOCATION CONTACT_BORN COMPANY_ORG_NR COMPANY_ADDRESS COMPANY_BANKGIRO)

# Fill in anything missing from the environment from .env
for var in "${vars[@]}"; do
    if [ -z "${!var:-}" ] && [ -f .env ]; then
        value=$(sed -n "s/^${var}=//p" .env | tail -n 1)
        value=${value#[\"\']}; value=${value%[\"\']}
        printf -v "$var" '%s' "$value"
    fi
    if [ -z "${!var:-}" ]; then
        echo "Error: $var is not set (see .env.example)" >&2
        exit 1
    fi
done

# Phone and email are stored reversed + base64 encoded (decoded on click by the
# script in index.html) so they never appear as plain text in the page.
enc() {
    printf '%s' "$1" | awk '{ for (i = length($0); i > 0; i--) printf "%s", substr($0, i, 1) }' | base64 | tr -d '\n'
}
CONTACT_PHONE_ENC=$(enc "$CONTACT_PHONE")
CONTACT_EMAIL_ENC=$(enc "$CONTACT_EMAIL")

page=$(cat src/index.html)
for var in CONTACT_PHONE_ENC CONTACT_EMAIL_ENC CONTACT_LOCATION CONTACT_BORN COMPANY_ORG_NR COMPANY_ADDRESS COMPANY_BANKGIRO; do
    placeholder="\${${var}}"
    page=${page//"$placeholder"/"${!var}"}
done

rm -rf dist
mkdir dist
printf '%s\n' "$page" > dist/index.html
cp src/favicon.svg src/john.png src/_headers dist/

if grep -q '\${[A-Z_]*}' dist/index.html; then
    echo "Error: unfilled placeholder left in dist/index.html" >&2
    exit 1
fi

echo "Built dist/"
