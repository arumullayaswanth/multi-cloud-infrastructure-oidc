# Bootstrap Deployment Steps

Bootstrap is a one-time setup. It creates the GitHub login trust, the deployment identity and the Terraform state storage. After this, GitHub Actions deploys the main infrastructure.

## Status

| Cloud | Account | Region | Resources | Status |
|---|---|---|---|---|
| GCP | Project `tagent-519207` | `us-east1` | 30 | Deployed |
| AWS | Account `713939171080` | `us-east-1` | 10 | Deployed |
| Azure | Subscription `9e678ea6-2b05-4aa6-9d08-949ba1ed5e23` | `eastus` | 14 | Deployed |

## Step 0: Install the tools

| Tool | Check command |
|---|---|
| Terraform 1.9 or later | `terraform version` |
| Google Cloud CLI | `gcloud --version` |
| AWS CLI v2 | `aws --version` |
| Azure CLI | `az version` |

If `gcloud` says **"Python was not found"** in Git Bash, point it at the Python bundled with the SDK:

```bash
export CLOUDSDK_PYTHON="/c/Users/Yaswanth Reddy/AppData/Local/Google/Cloud SDK/google-cloud-sdk/platform/bundledpython/python.exe"
```

## Step 1: GCP

### 1.1 Log in

```cmd
gcloud auth login
gcloud config set project tagent-519207
gcloud auth application-default login
gcloud auth application-default set-quota-project tagent-519207
```

`gcloud auth login` is for gcloud commands. `gcloud auth application-default login` is for Terraform. You need both.

### 1.2 Find your GitHub IDs

GCP trusts your repository by its numeric IDs, not its name:

```cmd
curl -s https://api.github.com/repos/arumullayaswanth/multi-cloud-infrastructure-oidc
```

Look for `"id"` (repository ID) and `"owner" > "id"` (owner ID).

| ID | Value |
|---|---|
| Owner ID | `164642237` |
| Repository ID | `1517675625` |

### 1.3 Create the input file

`bootstrap/gcp/terraform.tfvars`:

```hcl
project_id           = "tagent-519207"
github_owner_id      = "164642237"
github_repository_id = "1517675625"
```

### 1.4 Plan and apply

```cmd
terraform -chdir=bootstrap/gcp init
terraform -chdir=bootstrap/gcp validate
terraform -chdir=bootstrap/gcp plan -out=tfplan
terraform -chdir=bootstrap/gcp apply tfplan
terraform -chdir=bootstrap/gcp output
```

```cmd
terraform -chdir=bootstrap/gcp apply
terraform -chdir=bootstrap/aws apply
terraform -chdir=bootstrap/azure apply

terraform -chdir=bootstrap/gcp destroy
terraform -chdir=bootstrap/aws destroy
terraform -chdir=bootstrap/azure destroy
```

Read the plan before running `apply`. It should show `30 to add, 0 to change, 0 to destroy`.

### 1.5 What it created

- 12 Google APIs turned on
- Workload Identity pool `github-pool` and provider `github-provider`, trusting only repository `1517675625`
- Service account `github-terraform` with 12 project roles
- State bucket `multicloud-terraform-state-243790639903` (versioned, public access blocked)

## Step 2: AWS

### 2.1 Log in and check the account

```cmd
aws sts get-caller-identity
```

Confirm the `Account` is `713939171080` before continuing.

### 2.2 Check for an existing GitHub OIDC provider

An AWS account can have only one GitHub OIDC provider. If one exists, reuse it:

```cmd
aws iam list-open-id-connect-providers
```

If the list contains `token.actions.githubusercontent.com`, set `create_oidc_provider = false`. This account already had one, used by other roles, so it was reused.

### 2.3 Create the input file

`bootstrap/aws/terraform.tfvars`:

```hcl
aws_region           = "us-east-1"
create_oidc_provider = false
```

### 2.4 Plan and apply

```cmd
terraform -chdir=bootstrap/aws init
terraform -chdir=bootstrap/aws validate
terraform -chdir=bootstrap/aws plan -out=tfplan
terraform -chdir=bootstrap/aws apply tfplan
terraform -chdir=bootstrap/aws output
```

The plan should show `10 to add, 0 to change, 0 to destroy`.

### 2.5 What it created

- IAM role `github-terraform`, trusting only `aws-production-plan` and `aws-production-apply`
- IAM policy `multicloud-terraform-deployment`, attached to the role
- KMS key with rotation, alias `alias/multicloud-terraform-state`
- State bucket `multicloud-terraform-state-713939171080-us-east-1` (versioned, KMS-encrypted, public access blocked, HTTPS only)

## Step 3: Azure

### 3.1 Log in and check the subscription

```cmd
az login
az account set --subscription "9e678ea6-2b05-4aa6-9d08-949ba1ed5e23"
az account show
```

Your account needs **Owner** on the subscription and permission to create Entra ID app registrations.

### 3.2 Create the input file

`bootstrap/azure/terraform.tfvars`:

```hcl
subscription_id = "9e678ea6-2b05-4aa6-9d08-949ba1ed5e23"
tenant_id       = "706076b1-c6b4-4df3-88c5-a5b65bc7818a"
location        = "eastus"
```

### 3.3 Plan and apply

```cmd
terraform -chdir=bootstrap/azure init
terraform -chdir=bootstrap/azure validate
terraform -chdir=bootstrap/azure plan -out=tfplan
terraform -chdir=bootstrap/azure apply tfplan
terraform -chdir=bootstrap/azure output
```

The plan should show `14 to add, 0 to change, 0 to destroy`. Apply takes about 4 minutes because it waits 90 seconds for a role to take effect.


## Step 4: Add the GitHub variables

Open each environment, click **Add environment variable**, and add the values below. Add each cloud's variables to **both** its plan and apply environments.

### GCP: `gcp-production-plan` and `gcp-production-apply`

| Variable | Value |
|---|---|
| `GCP_PROJECT_ID` | `tagent-519207` |
| `GCP_WIF_PROVIDER` | `projects/243790639903/locations/global/workloadIdentityPools/github-pool/providers/github-provider` |
| `GCP_SERVICE_ACCOUNT` | `github-terraform@tagent-519207.iam.gserviceaccount.com` |
| `TF_STATE_BUCKET` | `multicloud-terraform-state-243790639903` |

### AWS: `aws-production-plan` and `aws-production-apply`

| Variable | Value |
|---|---|
| `AWS_ROLE_ARN` | `arn:aws:iam::713939171080:role/github-terraform` |
| `AWS_REGION` | `us-east-1` |
| `TF_STATE_BUCKET` | `multicloud-terraform-state-713939171080-us-east-1` |
| `TF_STATE_KMS_KEY_ARN` | `arn:aws:kms:us-east-1:713939171080:key/c6791cd2-7788-4fa7-a925-61be400d4ddb` |

### Azure: `azure-production-plan` and `azure-production-apply`

| Variable | Value |
|---|---|
| `AZURE_CLIENT_ID` | `bd1c8df9-1e2a-427b-a7e9-cd4260dc0523` |
| `AZURE_TENANT_ID` | `706076b1-c6b4-4df3-88c5-a5b65bc7818a` |
| `AZURE_SUBSCRIPTION_ID` | `9e678ea6-2b05-4aa6-9d08-949ba1ed5e23` |
| `AZURE_OBJECT_ID` | `eceb3973-5be4-4cac-9cc0-34f4713779eb` |
| `TF_STATE_RESOURCE_GROUP` | `terraform-state-rg` |
| `TF_STATE_STORAGE_ACCOUNT` | `mctfstateigfy64if` |
| `AZURE_VM_SSH_PUBLIC_KEY` | Your SSH public key (see below) |


## Step 5: Protect the bootstrap state

Bootstrap state is stored on your computer only:

```text
bootstrap/gcp/terraform.tfstate
bootstrap/aws/terraform.tfstate
bootstrap/azure/terraform.tfstate
```
