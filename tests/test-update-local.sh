#!/usr/bin/env bash

# Comportamiento del flujo local de update-upstream (scripts/update-local.sh):
# con upstream sin cambios NO corre update_package.sh; con cambio sí, y le pasa
# UPSTREAM_VERSION y ARCHIVE_SHA256 tomados de la salida de check_upstream.sh.

set -euo pipefail

die() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CASE_DIR=""

new_case() {
  CASE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/ravn-webapps-arch-test.XXXXXX")"
  mkdir "$CASE_DIR/scripts"
  cp "$REPO_ROOT/scripts/update-local.sh" "$CASE_DIR/scripts/"
}

stub_check() {
  cat > "$CASE_DIR/scripts/check_upstream.sh"
  chmod +x "$CASE_DIR/scripts/check_upstream.sh"
}

stub_update_package() {
  cat > "$CASE_DIR/scripts/update_package.sh"
  chmod +x "$CASE_DIR/scripts/update_package.sh"
}

# Caso 1: changed=false no debe invocar update_package.sh.
new_case
stub_check <<'STUB'
#!/usr/bin/env bash
echo 'changed=false'
echo 'upstream_tag=v1.1.8'
echo 'upstream_version=1.1.8'
STUB
stub_update_package <<'STUB'
#!/usr/bin/env bash
echo 'update_package.sh corrio con upstream sin cambios' >&2
exit 99
STUB
if (cd "$CASE_DIR" && scripts/update-local.sh >"$CASE_DIR/out.log" 2>&1); then :; else
  die "update-local.sh termino != 0 con changed=false: ver $CASE_DIR/out.log"
fi
grep -q '^changed=false$' "$CASE_DIR/out.log" || die 'la salida de check_upstream.sh no llega al stdout del flujo'
rm -rf "$CASE_DIR"

# Caso 2: changed=true debe invocar update_package.sh con las dos variables.
new_case
stub_check <<'STUB'
#!/usr/bin/env bash
echo 'changed=true'
echo 'upstream_tag=v1.1.9'
echo 'upstream_version=1.1.9'
echo 'archive_sha256=0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef'
STUB
stub_update_package <<'STUB'
#!/usr/bin/env bash
printf 'UPSTREAM_VERSION=%s\n' "$UPSTREAM_VERSION" > env-capturado
printf 'ARCHIVE_SHA256=%s\n' "$ARCHIVE_SHA256" >> env-capturado
STUB
(cd "$CASE_DIR" && scripts/update-local.sh >"$CASE_DIR/out.log" 2>&1) || die "update-local.sh termino != 0 con changed=true: ver $CASE_DIR/out.log"
grep -q '^UPSTREAM_VERSION=1.1.9$' "$CASE_DIR/env-capturado" || die 'no se paso UPSTREAM_VERSION a update_package.sh'
grep -q '^ARCHIVE_SHA256=0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef$' "$CASE_DIR/env-capturado" || die 'no se paso ARCHIVE_SHA256 a update_package.sh'
rm -rf "$CASE_DIR"

echo 'OK: update-local respeta changed y pasa las variables correctas.'
