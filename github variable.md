Add these variables to both environments for each cloud: `<cloud>-production-plan` and `<cloud>-production-apply`. In GitHub, go to **Settings → Environments → (environment) → Add variable**.

## AWS

| GitHub variable | Where to find it |
|---|---|
| `AWS_ROLE_ARN` | IAM → Roles → `github-terraform` → **ARN** |
| `AWS_REGION` | Region of your state bucket, for example `us-east-1` |
| `TF_STATE_BUCKET` | S3 → Buckets → bucket **name** only |
| `TF_STATE_KMS_KEY_ARN` | Optional. KMS → Customer managed keys → **ARN**. Leave it unset if the bucket uses default S3 encryption. |

## GCP

### Your values (copy these)

| Variable | Value |
|---|---|
| `GCP_PROJECT_ID` | `tagent-519207` |
| `GCP_WIF_PROVIDER` | `projects/243790639903/locations/global/workloadIdentityPools/github-pool/providers/github-provider` |
| `GCP_SERVICE_ACCOUNT` | `github-terraform@tagent-519207.iam.gserviceaccount.com` |
| `TF_STATE_BUCKET` | `multicloud-terraform-state-243790639903` |

Add all four to both `gcp-production-plan` and `gcp-production-apply`.

### Where to see them in the GCP console

**`GCP_PROJECT_ID`**
1. Click the project name at the top of the console.
2. Copy the **ID** column.

**`GCP_WIF_PROVIDER`**
1. Go to **IAM & Admin** → **Workload Identity Federation**.
2. In the pool list, click the row **GitHub Actions** (ID `github-pool`, Providers `1`).
3. Open the **Providers** tab and click the provider **GitHub Actions**.
4. Click **Edit**.
5. Copy the **Default audience** URL:
   ```text
   https://iam.googleapis.com/projects/243790639903/locations/global/workloadIdentityPools/github-pool/providers/github-provider
   ```
6. Delete `https://iam.googleapis.com/` from the front:
   ```text
   projects/243790639903/locations/global/workloadIdentityPools/github-pool/providers/github-provider
   ```
7. Click **Cancel** to leave without saving.

**`GCP_SERVICE_ACCOUNT`**
1. Go to **IAM & Admin** → **Service Accounts**.
2. Copy the **email** of `github-terraform`.

**`TF_STATE_BUCKET`**
1. Go to **Cloud Storage** → **Buckets**.
2. Copy the bucket **name**.

> Open **Workload** Identity Federation, not **Workforce**.

## Azure

| GitHub variable | Where to find it |
|---|---|
| `AZURE_CLIENT_ID` | Entra ID → App registrations → `github-terraform` → **Application (client) ID** |
| `AZURE_TENANT_ID` | Same page → **Directory (tenant) ID** |
| `AZURE_SUBSCRIPTION_ID` | Subscriptions → **Subscription ID** |
| `AZURE_OBJECT_ID` | Entra ID → **Enterprise applications** → `github-terraform` → **Object ID** |
| `AZURE_VM_SSH_PUBLIC_KEY` | Run `ssh-keygen -t ed25519` and paste the whole contents of the `.pub` file |
| `TF_STATE_RESOURCE_GROUP` | Resource group that holds the state storage account |
| `TF_STATE_STORAGE_ACCOUNT` | Storage accounts → account **name** |
