#!/usr/bin/env bash
# Initialize the Terraform backend for the selected cloud.
# State storage names come from GitHub variables, so none are hardcoded.
set -euo pipefail

case "$CLOUD" in
  aws)
    : "${AWS_TF_STATE_BUCKET:?Set the AWS_TF_STATE_BUCKET GitHub variable}"
    args=(
      -backend-config="bucket=${AWS_TF_STATE_BUCKET}"
      -backend-config="key=production/terraform.tfstate"
      -backend-config="region=${AWS_STATE_REGION}"
      -backend-config="use_lockfile=true"
      -backend-config="encrypt=true"
    )
    if [ -n "${AWS_TF_STATE_KMS_KEY_ARN:-}" ]; then
      args+=(-backend-config="kms_key_id=${AWS_TF_STATE_KMS_KEY_ARN}")
    fi
    ;;
  gcp)
    : "${GCP_TF_STATE_BUCKET:?Set the GCP_TF_STATE_BUCKET GitHub variable}"
    args=(
      -backend-config="bucket=${GCP_TF_STATE_BUCKET}"
      -backend-config="prefix=production/terraform"
    )
    ;;
  azure)
    : "${AZURE_TF_STATE_RESOURCE_GROUP:?Set the AZURE_TF_STATE_RESOURCE_GROUP GitHub variable}"
    : "${AZURE_TF_STATE_STORAGE_ACCOUNT:?Set the AZURE_TF_STATE_STORAGE_ACCOUNT GitHub variable}"
    args=(
      -backend-config="resource_group_name=${AZURE_TF_STATE_RESOURCE_GROUP}"
      -backend-config="storage_account_name=${AZURE_TF_STATE_STORAGE_ACCOUNT}"
      -backend-config="container_name=tfstate"
      -backend-config="key=production.terraform.tfstate"
      -backend-config="use_oidc=true"
      -backend-config="use_azuread_auth=true"
    )
    ;;
  *)
    echo "::error::Unknown cloud '$CLOUD'."
    exit 1
    ;;
esac

terraform init -input=false "${args[@]}"
