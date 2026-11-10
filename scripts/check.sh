#!/usr/bin/env bash
# One entry point for local and CI checks. Needs: terraform, checkov. No cloud account needed.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== terraform fmt"
terraform fmt -check -recursive

for dir in modules/* live/management live/ipam live/platform/dev live/platform/stage live/platform/prod; do
  echo "== $dir: init, validate"
  terraform -chdir="$dir" init -backend=false -input=false >/dev/null
  terraform -chdir="$dir" validate
done

for dir in modules/*; do
  if [ -d "$dir/tests" ]; then
    echo "== $dir: test"
    terraform -chdir="$dir" test
  fi
done

echo "== checkov"
checkov -d modules --quiet --compact --framework terraform
checkov -d live --quiet --compact --framework terraform

echo "ALL CHECKS PASSED"
