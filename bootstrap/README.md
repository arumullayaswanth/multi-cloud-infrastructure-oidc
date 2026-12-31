# Bootstrap Explained

## What is bootstrap?


Before GitHub Actions can create cloud infrastructure, it needs permission to access AWS, GCP, or Azure. Terraform also needs a safe location to store its state files.

Previously, you may have created these resources manually in a cloud console

### AWS initial setup

- IAM OIDC provider
- IAM role for GitHub Actions
- IAM permissions
- S3 bucket for Terraform state
- KMS key for state encryption
- GitHub environment variables

### GCP initial setup

- Workload Identity Pool
- Workload Identity Provider
- Service account
- IAM permissions
- Cloud Storage bucket for Terraform state
- GitHub environment variables

### Azure initial setup

- Microsoft Entra application
- Service principal
- Federated identity credentials
- Azure RBAC permissions
- Storage account and container for Terraform state
- GitHub environment variables

All these one-time initial setup activities are called **bootstrap**.

> [!IMPORTANT]
> **The main advantage is that instead of manually creating OIDC and state storage through three different cloud consoles, you now define that entire initial setup as Terraform code and manage it through GitHub.**

## Bootstrap versus main infrastructure

![Bootstrap versus main infrastructure](../images/Bootstrap%20vs%20Main%20Infrastructure.png)

> Bootstrap is a setup process. It is not a separate tool or a special Terraform command.

## Manual bootstrap versus automated bootstrap

There are two ways to complete the initial setup.

| Manual bootstrap | Automated bootstrap |
|---|---|
| Create resources in the cloud console | Create resources using Terraform |
| Follow click-by-click configuration | Run `terraform plan` and `terraform apply` |
| Create IAM or RBAC manually | Create IAM or RBAC from code |
| Create the state bucket manually | Create the state bucket from code |
| Repeat changes manually | Track and repeat changes with Terraform |

Both approaches perform the same kind of setup.

If you previously created OIDC, IAM permissions, and state storage through the AWS, GCP, or Azure console, you already completed **manual bootstrap**.

The Terraform files in this directory provide **automated bootstrap**.

## Is the `bootstrap/` folder mandatory?

No.

If OIDC, deployment permissions, and remote state storage already exist in all three clouds, you do not need to run this directory.

You can directly use:

```text
multi-cloud-infrastructure-oidc/
|-- aws/
|-- gcp/
|-- azure/
`-- .github/
    `-- workflows/
```

The `bootstrap/` folder is useful when you want to:

- Automate the initial setup
- Keep OIDC and state-storage configuration as code
- Reproduce the setup in another account, project, or subscription
- Review changes through Terraform plans
- Maintain the setup consistently over time

Do not run automated bootstrap over manually created resources unless you first import those resources into Terraform state. Otherwise, Terraform may try to create duplicates.

## Simple project workflow

![Bootstrap workflow](../images/bootstrap%20workflow.png)

The complete project has three steps.

### Step 1: Bootstrap

Create the initial trust, permissions, and remote state storage.

```text
GitHub OIDC trust
Cloud deployment identity
IAM or RBAC permissions
Remote Terraform state storage
```

This step is normally completed once. Run it again only when the initial setup needs to change.

### Step 2: GitHub configuration

Copy bootstrap outputs into GitHub environment variables and configure deployment approvals.

Examples:

```text
AWS_ROLE_ARN
GCP_WIF_PROVIDER
GCP_SERVICE_ACCOUNT
AZURE_CLIENT_ID
AZURE_TENANT_ID
AZURE_SUBSCRIPTION_ID
TF_STATE_BUCKET
TF_STATE_RESOURCE_GROUP
TF_STATE_STORAGE_ACCOUNT
```

### Step 3: Infrastructure deployment

Run GitHub Actions to create the main cloud resources.

Examples:

```text
VPC, VNet, and subnets
EC2, Compute Engine, and Azure VM
EKS, GKE, and AKS
S3, Cloud Storage, and Blob Storage
RDS, Cloud SQL, and Azure SQL
Container registries
Monitoring
Secrets
Firewall rules
```

You can repeat the infrastructure deployment whenever the main infrastructure changes.

## How the authentication flow works

```text
1. Run bootstrap locally with administrator access
                         |
                         v
2. Cloud trusts this GitHub repository and its environments
                         |
                         v
3. GitHub Actions requests an OIDC token
                         |
                         v
4. Cloud verifies the token and returns temporary credentials
                         |
                         v
5. Terraform creates the main infrastructure
```

No permanent AWS access key, GCP service-account key, or Azure client secret is stored in GitHub.

## What this bootstrap directory creates

```text
bootstrap/
|-- aws/
|   |-- GitHub OIDC provider
|   |-- IAM deployment role and policy
|   |-- S3 state bucket
|   `-- KMS encryption key
|-- gcp/
|   |-- Required APIs
|   |-- Workload Identity Pool and provider
|   |-- Deployment service account and IAM
|   `-- Cloud Storage state bucket
`-- azure/
    |-- State resource group
    |-- Entra application and service principal
    |-- Federated identity credentials
    |-- Azure RBAC assignments
    `-- Storage account and state container
```

It does not create the main application infrastructure. The `aws/`, `gcp/`, and `azure/` directories contain that infrastructure.

## Where do we run bootstrap?

Run bootstrap locally from your computer, not from the main GitHub Actions workflow.

Repository path:

```text
C:\Users\Yaswanth Reddy\OneDrive - vitap.ac.in\Desktop\multi-cloud-infrastructure-oidc
```

Why locally? GitHub Actions cannot use OIDC until the cloud has been configured to trust GitHub. Your local administrator login creates that trust for the first time.

## Before running bootstrap

Install:

- Terraform
- AWS CLI
- Google Cloud CLI
- Azure CLI

Confirm Terraform:

```cmd
terraform version
```

Always verify that you are connected to the correct cloud account before applying anything.

## Run AWS bootstrap

Log in to AWS with an authorized local profile and verify the account:

```cmd
aws sts get-caller-identity
```

Run Terraform:

```cmd
terraform -chdir=bootstrap/aws init
terraform -chdir=bootstrap/aws fmt -check
terraform -chdir=bootstrap/aws validate
terraform -chdir=bootstrap/aws plan -out=tfplan
terraform -chdir=bootstrap/aws apply tfplan
terraform -chdir=bootstrap/aws output
```

Important: review and validate the AWS deployment IAM policy before applying it. The policy grants broad permissions to the services managed by this project.

AWS outputs are used as these GitHub variables:

| Bootstrap output | GitHub variable |
|---|---|
| `aws_role_arn` | `AWS_ROLE_ARN` |
| `aws_region` | `AWS_REGION` |
| `state_bucket_name` | `TF_STATE_BUCKET` |
| `state_kms_key_arn` | `TF_STATE_KMS_KEY_ARN` |

## Run GCP bootstrap

Authenticate locally:

```cmd
gcloud auth application-default login
gcloud auth application-default set-quota-project YOUR_PROJECT_ID
gcloud config set project YOUR_PROJECT_ID
```

Create `bootstrap/gcp/terraform.tfvars`:

```hcl
project_id           = "YOUR_GCP_PROJECT_ID"
github_owner_id      = "YOUR_NUMERIC_GITHUB_OWNER_ID"
github_repository_id = "YOUR_NUMERIC_GITHUB_REPOSITORY_ID"
```

Run Terraform:

```cmd
terraform -chdir=bootstrap/gcp init
terraform -chdir=bootstrap/gcp fmt -check
terraform -chdir=bootstrap/gcp validate
terraform -chdir=bootstrap/gcp plan -out=tfplan
terraform -chdir=bootstrap/gcp apply tfplan
terraform -chdir=bootstrap/gcp output
```

GCP outputs are used as these GitHub variables:

| Bootstrap output | GitHub variable |
|---|---|
| `gcp_project_id` | `GCP_PROJECT_ID` |
| `gcp_project_number` | `GCP_PROJECT_NUMBER` |
| `gcp_wif_provider` | `GCP_WIF_PROVIDER` |
| `gcp_service_account` | `GCP_SERVICE_ACCOUNT` |
| `state_bucket_name` | `TF_STATE_BUCKET` |

## Run Azure bootstrap

Authenticate locally and select the subscription:

```cmd
az login
az account set --subscription "YOUR_SUBSCRIPTION_ID"
az account show
```

Create `bootstrap/azure/terraform.tfvars`:

```hcl
subscription_id = "YOUR_AZURE_SUBSCRIPTION_ID"
tenant_id       = "YOUR_AZURE_TENANT_ID"
```

Run Terraform:

```cmd
terraform -chdir=bootstrap/azure init
terraform -chdir=bootstrap/azure fmt -check
terraform -chdir=bootstrap/azure validate
terraform -chdir=bootstrap/azure plan -out=tfplan
terraform -chdir=bootstrap/azure apply tfplan
terraform -chdir=bootstrap/azure output
```

Azure outputs are used as these GitHub variables:

| Bootstrap output | GitHub variable |
|---|---|
| `azure_client_id` | `AZURE_CLIENT_ID` |
| `azure_tenant_id` | `AZURE_TENANT_ID` |
| `azure_subscription_id` | `AZURE_SUBSCRIPTION_ID` |
| `azure_object_id` | `AZURE_OBJECT_ID` |
| `state_resource_group_name` | `TF_STATE_RESOURCE_GROUP` |
| `state_storage_account_name` | `TF_STATE_STORAGE_ACCOUNT` |

The main Azure deployment also needs `AZURE_VM_SSH_PUBLIC_KEY`.

## GitHub environments

Create these environments in:

```text
GitHub repository > Settings > Environments
```

```text
aws-production-plan
aws-production-apply

gcp-production-plan
gcp-production-apply

azure-production-plan
azure-production-apply
```

The spelling must match exactly because the environment name is part of the OIDC identity.

Add the cloud outputs to the matching environments. Set the state storage names as plain values. They are not stored in the code.

Configure required reviewers for production apply environments.

## Run the main deployment

After bootstrap and GitHub configuration:

1. Open the repository's **Actions** page.
2. Select **Deploy multi-cloud infrastructure**.
3. Click **Run workflow**.
4. Choose `aws`, `gcp`, or `azure`.
5. Run `plan` first.
6. Review the result.
7. Run `apply` after approval.

Example:

```text
cloud: aws
operation: plan
```

GitHub Actions then authenticates through OIDC, connects to remote Terraform state, and creates a Terraform plan for the selected environment.

## Important state information

Bootstrap state is local:

```text
bootstrap/aws/terraform.tfstate
bootstrap/gcp/terraform.tfstate
bootstrap/azure/terraform.tfstate
```

Main infrastructure state is remote:

```text
AWS   -> S3
GCP   -> Cloud Storage
Azure -> Blob Storage
```

Do not commit local state or `terraform.tfvars` files. Keep encrypted backups of the bootstrap state files. You need them later if you change OIDC, IAM, RBAC, or state-storage configuration.

## When should bootstrap run again?

Run bootstrap again only when changing its setup, for example:

- The repository owner or name changes
- A GitHub environment name changes
- Deployment permissions change
- The OIDC trust configuration changes
- Remote state storage changes

For normal VPC, VM, Kubernetes, database, storage, and monitoring changes, run the GitHub Actions infrastructure workflow instead.

## Common questions

### Is bootstrap a Terraform command?

No. Bootstrap is the name of the initial setup process. This project uses normal Terraform commands to automate that process.

### Must every Terraform project have a `bootstrap/` folder?

No. It is a project design choice. This folder keeps the initial identity and state setup as code.

### Can GitHub Actions create its own first OIDC role?

Not through OIDC alone. The cloud must already trust GitHub before GitHub can receive cloud credentials. That first trust is created manually or by running bootstrap locally with an authorized identity.

### Can I skip bootstrap after manual setup?

Yes. If all required OIDC identities, permissions, state storage, and GitHub variables already exist, use the main workflow directly.

### Should I run `terraform destroy` inside bootstrap?

Normally, no. Destroying bootstrap can remove state access and GitHub authentication while the main infrastructure still exists.

## One-minute summary

```text
Bootstrap = one-time initial cloud setup

Manual bootstrap:
Create OIDC, permissions, and state storage in the console.

Automated bootstrap:
Create the same resources using Terraform from this directory.

After bootstrap:
Copy outputs to GitHub environments.

Normal deployments:
Use GitHub Actions to create and update the main infrastructure.
```

The `bootstrap/` folder is optional. The bootstrap process is required only when the initial OIDC trust, permissions, and remote state storage do not already exist.