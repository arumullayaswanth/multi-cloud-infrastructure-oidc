#!/usr/bin/env bash
# Create a normal plan or a destroy plan, show it, and report whether it
# has changes. -detailed-exitcode returns 0 = no changes, 1 = error, 2 = changes.
set -euo pipefail

plan_args=(-input=false -out=tfplan -detailed-exitcode)
if [ "$OPERATION" = "destroy" ]; then
  plan_args+=(-destroy)
fi

set +e
terraform plan "${plan_args[@]}"
code=$?
set -e

case "$code" in
  0) has_changes=false ;;
  2) has_changes=true ;;
  *) echo "::error::terraform plan failed."; exit "$code" ;;
esac

echo "has_changes=${has_changes}" >> "$GITHUB_OUTPUT"

# Summary shown on the run page.
{
  echo "## ${CLOUD}: ${OPERATION}"
  if [ "$has_changes" = "false" ]; then
    echo "No changes. Nothing to ${OPERATION}."
  else
    echo '```text'
    terraform show -no-color tfplan | grep -E '^\s+# |^Plan:' || true
    echo '```'
  fi
} >> "$GITHUB_STEP_SUMMARY"
