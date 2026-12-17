#!/bin/bash

set -euo pipefail

: "${LDAP_ADMIN_PASSWORD:?LDAP_ADMIN_PASSWORD is required}"
: "${LDAP_BOB_PASSWORD:?LDAP_BOB_PASSWORD is required}"
: "${LDAP_ALICE_PASSWORD:?LDAP_ALICE_PASSWORD is required}"

echo "Updating LDAP user credentials..."

ldappasswd \
    -x \
    -H ldap://localhost:389 \
    -D "cn=admin,dc=gateway,dc=local" \
    -y <(printf '%s' "$LDAP_ADMIN_PASSWORD") \
    -T <(printf '%s' "$LDAP_BOB_PASSWORD") \
    "uid=bob,ou=users,dc=gateway,dc=local"

ldappasswd \
    -x \
    -H ldap://localhost:389 \
    -D "cn=admin,dc=gateway,dc=local" \
    -y <(printf '%s' "$LDAP_ADMIN_PASSWORD") \
    -T <(printf '%s' "$LDAP_ALICE_PASSWORD") \
    "uid=alice,ou=users,dc=gateway,dc=local"

echo "LDAP passwords updated successfully."