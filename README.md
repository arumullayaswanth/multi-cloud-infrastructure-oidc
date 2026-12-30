Yaswanth, you can build a **secure multi-cloud infrastructure deployment platform using GitHub Actions, Terraform and OIDC authentication** across AWS, Google Cloud and Microsoft Azure.

Previously, you used GitHub Actions with AWS OIDC to deploy infrastructure without storing permanent AWS access keys. We can extend the same approach to GCP and Azure without storing cloud access keys or client secrets in GitHub.

I'll use Terraform as the common Infrastructure as Code tool for all three cloud providers.

# **Multi-Cloud Infrastructure Deployment Using GitHub Actions & OIDC**

## **1. Architecture overview**

## **2. OIDC authentication comparison**

All three cloud providers trust the same GitHub OIDC token issuer:

```plaintext
https://token.actions.githubusercontent.com
```

However, each cloud provider has a different mechanism for establishing trust and granting permissions.

| Feature                        | AWS                         | GCP                                    | Azure                                 |
| ------------------------------ | --------------------------- | -------------------------------------- | ------------------------------------- |
| Identity service               | AWS IAM                     | Google Cloud IAM                       | Microsoft Entra ID                    |
| Authentication mechanism       | OIDC identity provider      | Workload Identity Federation           | Federated Identity Credential         |
| Deployment identity            | IAM Role                    | Service Account or federated principal | Service Principal or managed identity |
| Token exchange                 | AWS STS                     | Google Security Token Service          | Microsoft Entra ID                    |
| Permission management          | IAM Policies                | IAM Roles                              | Azure RBAC                            |
| GitHub authentication action   | `configure-aws-credentials` | `auth`                                 | `login`                               |
| Permanent access keys required | No                          | No                                     | No                                    |
| Terraform provider             | `aws`                       | `google`                               | `azurerm`                             |
| Terraform remote state         | S3                          | Cloud Storage                          | Azure Blob Storage                    |
| Resource isolation             | AWS Account                 | GCP Project                            | Azure Subscription / Resource Group   |

## **3. Multi-cloud infrastructure services comparison**

| Infrastructure       | AWS             | GCP                 | Azure                      |
| -------------------- | --------------- | ------------------- | -------------------------- |
| Virtual network      | VPC             | VPC                 | VNet                       |
| Virtual machine      | EC2             | Compute Engine      | Azure VM                   |
| Kubernetes           | EKS             | GKE                 | AKS                        |
| Object storage       | S3              | Cloud Storage       | Blob Storage               |
| Managed database     | RDS             | Cloud SQL           | Azure SQL / Azure Database |
| Container registry   | ECR             | Artifact Registry   | ACR                        |
| Serverless functions | Lambda          | Cloud Run functions | Azure Functions            |
| Monitoring           | CloudWatch      | Cloud Monitoring    | Azure Monitor              |
| Secret management    | Secrets Manager | Secret Manager      | Key Vault                  |
| DNS                  | Route 53        | Cloud DNS           | Azure DNS                  |
| Firewall             | Security Groups | VPC Firewall        | Network Security Groups    |

## **4. How OIDC works internally**

The authentication process is almost the same across all three clouds.

Developer pushes code to GitHub

GitHub Actions starts

Requests OIDC JWT token

Cloud validates token and trust conditions

Cloud issues temporary credentials

Terraform Plan and Apply

Infrastructure deployed

OIDC handles authentication, while IAM policies and RBAC handle authorization. Successfully authenticating does not automatically give GitHub permission to create infrastructure.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.github.com\&sz=32)

GitHub Docs+1



## **5. AWS — OIDC configuration**

[Amazon Web Services führen die AWS European Sovereign Cloud ein](https://images.openai.com/static-rsc-4/WWPi4IBKuMmJaLFfQ1ByC9_f_frNqb1bUYvptTIWQSQL342EVIMZiCulcs-NE_HUGYufOq_DtinBCW6_E08-6oGtQjjdEwA7Rh1rCPJKKcNNY-rcTRfq20Eg7MoVws7Mi1GDNdUiuWN40U5s7kToIEn8khPZiNH1PZ65jwP5BsI?purpose=inline)

### **Step 1: Create an identity provider**

Navigate to:

**AWS Console → IAM → Identity providers → Add provider**

| Parameter     | Value                                         |
| ------------- | --------------------------------------------- |
| Provider type | OpenID Connect                                |
| Provider URL  | `https://token.actions.githubusercontent.com` |
| Audience      | `sts.amazonaws.com`                           |

### **Step 2: Create an IAM role**

Navigate to IAM → Roles → Create role.

| Parameter         | Value                                   |
| ----------------- | --------------------------------------- |
| Trusted entity    | Web identity                            |
| Identity provider | GitHub OIDC                             |
| Role name         | `github-terraform-role`                 |
| Permissions       | Custom infrastructure deployment policy |

### **Step 3: Configure the trust policy**

The following example uses an immutable GitHub repository subject. Replace all placeholders with your actual values.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::ACCOUNT_ID:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:OWNER@OWNER_ID/REPO@REPO_ID:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

### **Step 4: GitHub Actions authentication**

```yaml
permissions:
  id-token: write
  contents: read

steps:
  - name: Checkout
    uses: actions/checkout@v4

  - name: Authenticate AWS
    uses: aws-actions/configure-aws-credentials@v4
    with:
      role-to-assume: ${{ vars.AWS_ROLE_ARN }}
      aws-region: us-east-1

  - name: Verify Authentication
    run: aws sts get-caller-identity
```

Official documentation: [AWS OIDC configuration](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws?utm_source=chatgpt.com)

## **6. GCP — Workload Identity Federation**

[Google Cloud’s Munich Sovereign Cloud Hub and Its Implications for European Digital Infrastructure](https://images.openai.com/static-rsc-4/Tof8rX5cKjxoBOcB-If9QO8LP4U6Eh3PtF2Jj31nWCMnYC-4sxBiWrykorrssBvP2cS8svEt4eiYbIGNqwpnIpk4zKJ9CckCFwlG8c22KwmwdFMz18Lpu-Tg5MmxhwW8feOxd1Cwu_Gbe8nK2TIhHzeL1z6HKMvmQcZAZryJILE?purpose=inline)

In GCP, instead of creating an AWS-style IAM OIDC provider and role, we will use a Workload Identity Pool, an OIDC provider and a service account.

GitHub Actions OIDC Token

Workload Identity Pool

OIDC Provider + Attribute Condition

Google Security Token Service

Service Account Impersonation

GCP Infrastructure

### **Step 1: Enable required APIs**

Open Google Cloud Shell.

```bash
gcloud config set project YOUR_PROJECT_ID

gcloud services enable \
  iam.googleapis.com \
  iamcredentials.googleapis.com \
  sts.googleapis.com \
  cloudresourcemanager.googleapis.com \
  compute.googleapis.com
```

### **Step 2: Create a service account**

```bash
gcloud iam service-accounts create github-terraform \
  --display-name="GitHub Terraform Deployment"
```

Service account email:

```plaintext
github-terraform@YOUR_PROJECT_ID.iam.gserviceaccount.com
```

### **Step 3: Create a Workload Identity Pool**

Console navigation:

**IAM & Admin → Workload Identity Federation → Create Pool**

```bash
gcloud iam workload-identity-pools create github-pool \
  --location="global" \
  --display-name="GitHub Actions Pool"
```

### **Step 4: Create an OIDC provider**

```bash
gcloud iam workload-identity-pools providers create-oidc github-provider \
  --location="global" \
  --workload-identity-pool="github-pool" \
  --display-name="GitHub OIDC Provider" \
  --issuer-uri="https://token.actions.githubusercontent.com" \
  --attribute-mapping="google.subject=assertion.sub,attribute.repository_id=assertion.repository_id,attribute.repository_owner_id=assertion.repository_owner_id,attribute.ref=assertion.ref" \
  --attribute-condition="assertion.repository_owner_id=='OWNER_ID' && assertion.repository_id=='REPO_ID' && assertion.ref=='refs/heads/main'"
```

Using numeric repository and owner IDs prevents relying solely on reusable repository names.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.cloud.google.com\&sz=32)

Google Cloud Documentation



### **Step 5: Allow service account impersonation**

```bash
PROJECT_ID=$(gcloud config get-value project)

PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" \
  --format="value(projectNumber)")

gcloud iam service-accounts add-iam-policy-binding \
  "github-terraform@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role="roles/iam.workloadIdentityUser" \
  --member="principalSet://iam.googleapis.com/projects/${PROJECT_NUMBER}/locations/global/workloadIdentityPools/github-pool/attribute.repository_id/REPO_ID"
```

### **Step 6: Assign infrastructure permissions**

For example, to manage Compute Engine networking:

```bash
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:github-terraform@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role="roles/compute.networkAdmin"
```

Add other narrowly scoped roles depending on the resources Terraform needs to create.

### **Step 7: GitHub Actions authentication**

```yaml
permissions:
  id-token: write
  contents: read

steps:
  - name: Checkout
    uses: actions/checkout@v4

  - name: Authenticate GCP
    uses: google-github-actions/auth@v3
    with:
      workload_identity_provider: ${{ vars.GCP_WIF_PROVIDER }}
      service_account: ${{ vars.GCP_SERVICE_ACCOUNT }}

  - name: Setup Google Cloud CLI
    uses: google-github-actions/setup-gcloud@v3

  - name: Verify Authentication
    run: gcloud auth list
```

Official documentation: [GCP Workload Identity Federation setup](https://docs.cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines?utm_source=chatgpt.com)

## **7. Azure — Federated Identity Credentials**

[Microsoft 365 للتعليم | Microsoft Education](https://images.openai.com/static-rsc-4/8_VSrI_XbP8jymhl4PPs4gLWXvu2uOKz5X4FErZ0OGGkWaMTbwsP02oMnz6pWF0tbrKG3izZk7RPqvt9HaPFL4JxRTruJ52LbD2SgOnFJh6qgqhp2q8aTVpMEsRAyvJKL3M4HbbiupyORoDZuhFgqurD86AKHsd-PzYwkjzpkLk?purpose=inline)

Azure uses Microsoft Entra ID and Federated Identity Credentials.

GitHub Actions OIDC Token

Microsoft Entra ID

Federated Identity Credential

Service Principal + Access Token

Azure RBAC Authorization

Azure Infrastructure

### **Step 1: Create an app registration**

Navigate to:

**Azure Portal → Microsoft Entra ID → App registrations → New registration**

| Parameter        | Value              |
| ---------------- | ------------------ |
| Application name | `github-terraform` |
| Account type     | Single tenant      |
| Redirect URI     | Not required       |

Using Azure CLI:

```bash
az ad app create --display-name github-terraform
```

### **Step 2: Create a service principal**

```bash
az ad sp create --id YOUR_APPLICATION_CLIENT_ID
```

### **Step 3: Configure federated credentials**

Navigate to:

**App registrations → github-terraform → Certificates & secrets → Federated credentials → Add credential**

| Parameter       | Value                                         |
| --------------- | --------------------------------------------- |
| Issuer          | `https://token.actions.githubusercontent.com` |
| Audience        | `api://AzureADTokenExchange`                  |
| Repository      | Your GitHub repository                        |
| Branch          | `main`                                        |
| Credential name | `github-main`                                 |

Make sure the configured subject matches the actual GitHub OIDC subject.

### **Step 4: Assign Azure RBAC permissions**

```bash
az role assignment create \
  --assignee-object-id SERVICE_PRINCIPAL_OBJECT_ID \
  --assignee-principal-type ServicePrincipal \
  --role "Contributor" \
  --scope "/subscriptions/SUBSCRIPTION_ID/resourceGroups/RESOURCE_GROUP"
```

For production, replace Contributor with a narrower custom or built-in role where possible.

### **Step 5: GitHub Actions authentication**

```yaml
permissions:
  id-token: write
  contents: read

steps:
  - name: Checkout
    uses: actions/checkout@v4

  - name: Authenticate Azure
    uses: azure/login@v2
    with:
      client-id: ${{ vars.AZURE_CLIENT_ID }}
      tenant-id: ${{ vars.AZURE_TENANT_ID }}
      subscription-id: ${{ vars.AZURE_SUBSCRIPTION_ID }}

  - name: Verify Authentication
    run: az account show
```

Official documentation: [Azure OIDC configuration](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-azure?utm_source=chatgpt.com)

## **8. GitHub repository variables comparison**

Navigate to:

**GitHub Repository → Settings → Secrets and variables → Actions → Variables**

| Variable                | Cloud |
| ----------------------- | ----- |
| `AWS_ROLE_ARN`          | AWS   |
| `AWS_REGION`            | AWS   |
| `GCP_PROJECT_ID`        | GCP   |
| `GCP_PROJECT_NUMBER`    | GCP   |
| `GCP_WIF_PROVIDER`      | GCP   |
| `GCP_SERVICE_ACCOUNT`   | GCP   |
| `AZURE_CLIENT_ID`       | Azure |
| `AZURE_TENANT_ID`       | Azure |
| `AZURE_SUBSCRIPTION_ID` | Azure |

These are configuration identifiers, not permanent authentication credentials.

You do not need to create or store:

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- GCP service account JSON private keys
- `AZURE_CLIENT_SECRET`

## **9. Terraform remote backend comparison**

| Feature          | AWS              | GCP                   | Azure                         |
| ---------------- | ---------------- | --------------------- | ----------------------------- |
| Backend          | `s3`             | `gcs`                 | `azurerm`                     |
| Storage          | S3 bucket        | GCS bucket            | Storage account and container |
| State locking    | S3 lockfile      | Native state locking  | Blob lease                    |
| State versioning | S3 versioning    | Object versioning     | Blob versioning               |
| Authentication   | Assumed IAM role | Federated credentials | Entra ID OIDC                 |

### **AWS backend**

```hcl
terraform {
  backend "s3" {
    bucket       = "aws-terraform-state-example"
    key          = "dev/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}
```

### **GCP backend**

```hcl
terraform {
  backend "gcs" {
    bucket = "gcp-terraform-state-example"
    prefix = "dev/terraform"
  }
}
```

### **Azure backend**

```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "terraform-state-rg"
    storage_account_name = "tfstateexample"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
    use_oidc             = true
    use_azuread_auth     = true
  }
}
```

For Azure Terraform execution, configure the relevant `ARM_CLIENT_ID`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID` and `ARM_USE_OIDC` environment variables. Grant the deployment identity appropriate Blob data permissions for the state container.

Create the backend storage before running the main Terraform deployment.

## **10. Recommended GitHub repository**

**Repository name**

`multi-cloud-infrastructure-oidc`

**Repository description**

Secure multi-cloud infrastructure provisioning across AWS, Google Cloud and Microsoft Azure using Terraform, GitHub Actions, OIDC and short-lived cloud credentials.

&#x20;Copy

### **Repository folder structure**

```plaintext
multi-cloud-infrastructure-oidc/
│
├── README.md
├── .gitignore
│
├── docs/
│   ├── 01-introduction.md
│   ├── 02-oidc-fundamentals.md
│   ├── 03-multicloud-comparison.md
│   ├── 04-aws-oidc-setup.md
│   ├── 05-gcp-oidc-setup.md
│   ├── 06-azure-oidc-setup.md
│   ├── 07-terraform-remote-state.md
│   ├── 08-github-actions-setup.md
│   ├── 09-security-best-practices.md
│   ├── 10-troubleshooting.md
│   └── 11-cleanup.md
│
├── bootstrap/
│   ├── aws/
│   ├── gcp/
│   └── azure/
│
├── infrastructure/
│   ├── aws/
│   │   ├── main.tf
│   │   ├── providers.tf
│   │   ├── variables.tf
│   │   ├── backend.tf
│   │   └── outputs.tf
│   │
│   ├── gcp/
│   │   ├── main.tf
│   │   ├── providers.tf
│   │   ├── variables.tf
│   │   ├── backend.tf
│   │   └── outputs.tf
│   │
│   └── azure/
│       ├── main.tf
│       ├── providers.tf
│       ├── variables.tf
│       ├── backend.tf
│       └── outputs.tf
│
├── .github/
│   └── workflows/
│       ├── aws-deploy.yml
│       ├── gcp-deploy.yml
│       ├── azure-deploy.yml
│       └── multicloud-deploy.yml
│
└── architecture/
    └── multicloud-architecture.png
```

I recommend keeping separate Terraform states and deployment identities for each cloud. If the Azure deployment fails, it should not prevent you from independently managing AWS or GCP.

## **11. Complete project implementation roadmap**

1

Phase 1

**OIDC fundamentals**

JWT, issuer, audience, subject and token exchange

2

Phase 2

**AWS authentication**

IAM OIDC provider, IAM role and trust policy

3

Phase 3

**GCP authentication**

Workload Identity Pool, provider and service account

4

Phase 4

**Azure authentication**

Entra ID, service principal, federation and RBAC

5

Phase 5

**Terraform remote state**

S3, GCS and Azure Blob Storage

6

Phase 6

**Multi-cloud networking**

AWS VPC, GCP VPC and Azure VNet

7

Phase 7

**Compute infrastructure**

EC2, Compute Engine and Azure VM

8

Phase 8

**Storage infrastructure**

S3, Cloud Storage and Blob Storage

9

Phase 9

**CI/CD pipelines**

Individual and unified GitHub Actions workflows

10

Phase 10

**Production security**

Least privilege, branch protection and deployment approvals

11

Phase 11

**Monitoring and troubleshooting**

CloudWatch, Cloud Monitoring and Azure Monitor

12

Phase 12

**Infrastructure cleanup**

Controlled Terraform destroy and cost verification

## **12. Important production considerations**

GitHub introduced immutable OIDC subject formats for repositories created after July 15, 2026. Older repositories may still use the original name-based subject. Make sure your AWS and Azure trust configurations match your actual repository's subject format.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.github.com\&sz=32)

GitHub Docs



Also, use protected deployment environments, separate development and production identities, restricted IAM permissions, encrypted remote state and manual approval for production deployments. Pin GitHub Actions to verified commit SHAs in production.

The examples above are configuration templates, not infrastructure that has already been deployed or tested against your accounts. I have selected Terraform, separate cloud states and service-account-based GCP federation as the project defaults.

## **13. GitHub documentation package**

For your GitHub notes, I recommend creating a complete repository package containing:

- Detailed step-by-step Markdown documentation.
- AWS, GCP and Azure OIDC comparisons.
- Console and CLI configuration instructions.
- Complete Terraform infrastructure code.
- GitHub Actions YAML workflows.
- Architecture diagrams.
- Security, troubleshooting and cleanup documentation.

We can maintain this as a **zero-to-hero multi-cloud DevOps project**, rather than keeping everything inside a single README file.

&#x20;Create complete GitHub project ZIP
