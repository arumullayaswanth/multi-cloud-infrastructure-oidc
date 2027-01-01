# **Multi-Cloud Infrastructure Deployment Using GitHub Actions & OIDC**

## **1. Architecture overview**

![Multi-cloud Terraform OIDC architecture](images/multi-cloud-terraform-oidc-architecture.png.webp)

![Multi-cloud Terraform OIDC architecture overview](images/multi-cloud-terraform-oidc-architecture1.png.webp)

## **2. OIDC authentication comparison**

![Multi-cloud OIDC authentication flow](images/multi-cloud-oidc-authentication-flow.png.webp)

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
| Managed database     | RDS + Secrets Manager | Cloud SQL + Secret Manager | Azure SQL + Key Vault      |
| Container registry   | ECR             | Artifact Registry   | ACR                        |
| Monitoring           | CloudWatch      | Cloud Monitoring    | Azure Monitor              |
| Secret management    | Secrets Manager | Secret Manager      | Key Vault                  |
| Firewall             | Security Groups | VPC Firewall        | Network Security Groups    |



# **1. Common configuration**

I will use the following example naming convention throughout the setup.

| Parameter              | Example value                     |
| ---------------------- | --------------------------------- |
| GitHub owner           | `arumullayaswanth`                |
| GitHub repository      | `multi-cloud-infrastructure-oidc` |
| GitHub environments     | `aws-production-apply`, `gcp-production-apply`, `azure-production-apply` |
| AWS IAM role           | `github-terraform`                |
| GCP project            | `tagent-519207`                   |
| GCP identity pool      | `github-pool`                     |
| GCP identity provider  | `github-provider`                 |
| GCP service account    | `github-terraform`                |
| Azure app registration | `github-terraform`                |
| Azure resource group   | `tagent-production-rg`            |

Replace the example values with your actual configuration wherever necessary.

# **2. AWS â€” OIDC configuration**

## **Step 1: Create an OIDC identity provider**

### **Console method**

![AWS: create an OIDC identity provider](images/Create%20an%20OIDC%20identity%20provider%20pic-1.jpg)

1. Open the [AWS Management Console](https://console.aws.amazon.com/?utm_source=chatgpt.com).
2. Search for **IAM**.
3. Click **IAM**.
4. Click **Identity providers** in the left navigation.
5. Click **Add provider**.
6. Select **OpenID Connect**.
7. Enter the following values.

| Field         | Value                                         |
| ------------- | --------------------------------------------- |
| Provider type | OpenID Connect                                |
| Provider URL  | `https://token.actions.githubusercontent.com` |
| Audience      | `sts.amazonaws.com`                           |

8\. Click **Add provider**.

## **Step 2: Create an IAM role**

### **Console method**

![AWS: create an IAM role](images/Create%20an%20IAM%20role%20pic-2.jpg)

1. Open **IAM**.
2. Click **Roles**.
3. Click **Create role**.
4. Under Trusted entity type, select **Web identity**.
5. Select the GitHub OIDC identity provider.
6. Select the audience `sts.amazonaws.com`.
7. Enter your GitHub organization or username.
8. Enter the repository name.
9. Enter the branch `main`, if using branch-based authentication.
10. Click **Next**.
11. Select your custom IAM deployment policy.
12. Click **Next**.
13. Enter the role name `github-terraform`.
14. Click **Create role**.

## **Step 3: Configure the trust policy**

### **Console method**

1. Navigate to **IAM â†’ Roles**.
2. Search for `github-terraform`.
3. Open the role.
4. Click **Trust relationships**.
5. Click **Edit trust policy**.
6. Paste the following policy.
7. Click **Update policy**.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::713939171080:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:arumullayaswanth@164642237/multi-cloud-infrastructure-oidc@1517675625:*"
        }
      }
    }
  ]
}

```


The `*` at the end matches what GitHub adds after the repository. The workflow job uses `environment: ${{ matrix.cloud }}-production-apply` (line 48 of `deploy-infrastructure.yml`), so for AWS GitHub sends:
```plaintext
repo:arumullayaswanth@164642237/multi-cloud-infrastructure-oidc@1517675625:environment:aws-production-apply
```
GitHub creates the `aws-production-apply` environment automatically on the first run if it does not exist.

To allow only that environment, replace the `*` with `environment:aws-production-apply`.
For a repository using the legacy subject format:

```plaintext
repo:arumullayaswanth/multi-cloud-infrastructure-oidc:environment:aws-production-apply
```

For a repository using immutable subjects:

```plaintext
repo:OWNER@OWNER_ID/REPO@REPO_ID:environment:aws-production-apply
```



## **Step 4: Assign permissions**

### **Console method**

![AWS IAM console](images/aws%20Console%20method-1.jpg)

1. Open **IAM â†’ Policies**.
2. Click **Create policy**.
3. Select the JSON editor.
4. Enter your reviewed infrastructure permissions.
5. Click **Next**.
6. Name the policy `github-terraform-policy`.
7. Click **Create policy**.
8. Navigate to **IAM â†’ Roles â†’ github-terraform**.
9. Click **Add permissions â†’ Attach policies**.
10. Select your custom policy.
11. Click **Add permissions**.

### **CLI method**

```bash
aws iam attach-role-policy \
  --role-name github-terraform \
  --policy-arn arn:aws:iam::ACCOUNT_ID:policy/github-terraform-policy
```

Do not assign `AdministratorAccess` to the deployment role.

## **Step 5: Copy the role ARN**

Navigate to:

**IAM â†’ Roles â†’ github-terraform â†’ Summary â†’ ARN**

Example:

```plaintext
arn:aws:iam::ACCOUNT_ID:role/github-terraform
```

## **Step 6: GitHub Actions authentication**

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
      aws-region: ${{ vars.AWS_REGION }}

  - name: Verify Authentication
    run: aws sts get-caller-identity
```

---


# **3. GCP Workload Identity Federation**

![GCP Workload Identity Federation](images/Workload%20Identity%20Federation.png)

## **Step 1: Select your GCP project**

### **Console method**

1. Open [Google Cloud Console](https://console.cloud.google.com/?utm_source=chatgpt.com).
2. Click the project selector at the top.
3. Select your organization, if applicable.
4. Select your `tagent` project.
5. Verify the project ID.

| Parameter    | Value           |
| ------------ | --------------- |
| Project name | `tagent`        |
| Project ID   | `tagent-519207` |


## **Step 2: Enable required APIs**

### **Console method**

![GCP: enable required APIs](images/gcp%20Enable%20required%20APIs.png)

1. Click the navigation menu.
2. Select **APIs & Services**.
3. Click **Library**.
4. Search for **Identity and Access Management (IAM) API**.
5. Open the API.
6. Click **Enable**.
7. Repeat the same process for the following APIs.

| API name                            | API identifier                        |
| ----------------------------------- | ------------------------------------- |
| Identity and Access Management (IAM) API| `iam.googleapis.com`                  |
| IAM Service Account Credentials API | `iamcredentials.googleapis.com`       |
| Security Token Service API          | `sts.googleapis.com`                  |
| Cloud Resource Manager API          | `cloudresourcemanager.googleapis.com` |
| Compute Engine API                  | `compute.googleapis.com`              |



## **Step 3: Create a service account**

![GCP: create a service account](images/Create%20a%20service%20account.png)

1. Open the navigation menu.
2. Click **IAM & Admin**.
3. Click **Service Accounts**.
4. Click **Create service account**.
5. Enter the following information.

| Field                | Value                               |
| -------------------- | ----------------------------------- |
| Service account name | `github-terraform`                  |
| Service account ID   | `github-terraform`                  |
| Description          | GitHub Actions Terraform deployment |

6. Click **Create and continue**.
7. Skip the optional broad project permission assignment for now.
8. Click **Continue**, if displayed.
9. Click **Done**.


Service account email:

```plaintext
github-terraform@tagent-519207.iam.gserviceaccount.com
```

## **Step 4: Create a Workload Identity Pool**

![GCP: create a Workload Identity Pool](images/Create%20a%20Workload%20Identity%20Pool.png)

1. **Create an identity pool**

1. Open **IAM & Admin**.
2. Click **Workload Identity Federation**.
3. Click **Create pool**, or **Get started** if this is your first pool.
4. Enter the following details.

| Field       | Value                              |
| ----------- | ---------------------------------- |
| Pool name   | `github-pool`                      |
| Pool ID     | `github-pool`                      |
| Description | GitHub Actions Identity Federation |
| Enabled     | Yes                                |

5\. Click **Continue**. 

2. **Add a provider to pool**
   
1. Continue from the pool creation page.
2. Under provider configuration, select **OpenID Connect (OIDC)**.
3. Enter the following values.

| Field         | Value                                         |
| ------------- | --------------------------------------------- |
| Provider type | OpenID Connect                                |
| Provider name | `github-provider`                             |
| Provider ID   | `github-provider`                             |
| Issuer URL(GitHub Actions (OIDC) Issuer URL)    | `https://token.actions.githubusercontent.com` |
| Audience      | Default audience                              |

4\. Click **Continue**.

3. **Configure attribute mapping**
---
- This is the attribute mapping on your GCP Workload Identity provider. It controls how GitHub's OIDC token is turned into identity values that Google can check.

**How it works.** When the workflow runs, GitHub issues a signed token with claims such as `sub`, `repository` and `ref`. In each mapping, the right side (`assertion.X`) reads claim `X` from that token. The left side is the Google attribute that receives the value.

| Google attribute | Token claim | What it holds |
|---|---|---|
| `google.subject` | `sub` | The main identity of the caller. Required. GitHub sets it to something like `repo:owner/repo:environment:gcp-production-apply`. |
| `attribute.repository` | `repository` | The repo name, for example `arumullayaswanth/multi-cloud-infrastructure-oidc`. |
| `attribute.repository_id` | `repository_id` | The repo's numeric ID. It stays the same if the repo is renamed. |
| `attribute.repository_owner_id` | `repository_owner_id` | The numeric ID of the owning user or organization. |
| `attribute.ref` | `ref` | The branch or tag that triggered the run, for example `refs/heads/main`. |
---


Under **Configure provider attributes**, add the following mappings.

| Google attribute                | OIDC expression                 |
| ------------------------------- | ------------------------------- |
| `google.subject`                | `assertion.sub`                 |
| `attribute.repository`          | `assertion.repository`          |
| `attribute.repository_id`       | `assertion.repository_id`       |
| `attribute.repository_owner_id` | `assertion.repository_owner_id` |
| `attribute.ref`                 | `assertion.ref`                 |

Under **Attribute conditions**, enter:

```plaintext
assertion.repository_owner_id == 'OWNER_ID' &&
assertion.repository_id == 'REPO_ID' &&
assertion.ref == 'refs/heads/main'
```

Replace `OWNER_ID` and `REPO_ID` with the actual numeric GitHub IDs.
- example : 
```bash
assertion.repository_owner_id == '164642237' &&
assertion.repository_id == '1517675625' &&
assertion.ref == 'refs/heads/main'
```

- save

## **Step 5: Connect the service account to the identity pool**


1. Go to **IAM & Admin â†’ Workload Identity Federation**.
2. Open `github-pool`.
3. Click **Grant access**.
4. Select **Grant access using Service Account impersonation**.
5. Select the `github-terraform` service account.
6. Select **Only identities matching the filter**.
7. Configure the following values.

| Field            | Value                             |   Attribute value  | 
| ---------------- | --------------------------------- |------------------- | 
| Attribute name   | `repository_id`                   |  1517675625        | 
| Attribute value  | Your numeric GitHub repository ID |                    | 
| IAM role granted | Workload Identity User            |

8. Click **Save**.
9. Click **Dismiss**, if displayed.


## **Step 5: Assign infrastructure permissions**

### **Console method**


1. Open **IAM & Admin â†’ IAM**.
2. Click **Grant access**.
3. Under New principals, enter:

```plaintext
github-terraform@tagent-519207.iam.gserviceaccount.com
```

4. Click **Select a role**.
5. Search for **Compute Network Admin**.
6. Select the role.
7. Click **Save**.

Add additional roles only when required by your Terraform modules.

| Infrastructure    | Example IAM role                 |
| ----------------- | -------------------------------- |
| VPC               | `roles/compute.networkAdmin`     |
| Compute Engine    | `roles/compute.instanceAdmin.v1` |
| GKE               | `roles/container.admin`          |
| Cloud Storage     | `roles/storage.admin`            |
| Cloud SQL         | `roles/cloudsql.admin`           |
| Artifact Registry | `roles/artifactregistry.admin`   |
| Secret Manager    | `roles/secretmanager.admin`      |
| Firewall rules    | `roles/compute.securityAdmin`    |

These are candidate predefined resource-management roles, not a recommendation to grant all of them automatically. Prefer scoped custom roles where practical.


## **Step 7: Copy the Workload Identity Provider resource name**

### **Console method**

1. Go to **IAM & Admin â†’ Workload Identity Federation**.
2. Open `github-pool`.
3. Open `github-provider`.
4. Locate the provider resource name, or access its configuration instructions.

Expected format:

```plaintext
projects/PROJECT_NUMBER/locations/global/workloadIdentityPools/github-pool/providers/github-provider
```

## **Step 10: GitHub Actions authentication**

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
    env:
      GCP_PROJECT_ID: ${{ vars.GCP_PROJECT_ID }}
    run: gcloud projects describe "$GCP_PROJECT_ID"
```

### Your values (copy these)

| Variable | Value |
|---|---|
| `GCP_PROJECT_ID` | `tagent-519207` |
| `GCP_WIF_PROVIDER` | `projects/243790639903/locations/global/workloadIdentityPools/github-pool/providers/github-provider` |
| `GCP_SERVICE_ACCOUNT` | `github-terraform@tagent-519207.iam.gserviceaccount.com` |
| `GCP_TF_STATE_BUCKET` | `multicloud-terraform-state-243790639903` |

Add all four to both `gcp-production-plan` and `gcp-production-apply`.

--- 

# **4. Azure - Federated Identity Credentials**
![Azure federated identity credentials overview](images/Azure%20%E2%80%94%20Federated%20Identity%20Credentials.png)


## **Step 1: Select your Azure subscription**

### **Console method**

1. Open [Azure Portal](https://portal.azure.com/?utm_source=chatgpt.com).
2. Search for **Subscriptions**.
3. Click **Subscriptions**.
4. Select your active subscription.
5. Copy the Subscription ID.


## **Step 2: Create an App Registration**

![Azure: create an app registration](images/Create%20an%20App%20Registration%20pic-1.jpg)

1. In the Azure Portal search bar, search for **Microsoft Entra ID**.
2. Open **Microsoft Entra ID**.
3. Click **App registrations**.
4. Click **New registration**.
5. Enter the following details.

| Field                   | Value                                          |
| ----------------------- | ---------------------------------------------- |
| Name                    | `github-terraform`                             |
| Supported account types | Default Directory only - Single tenant         |
| Redirect URI            | Leave empty                                    |

6\. Click **Register**.


## **Step 3: Copy Application and Tenant IDs**

![Azure: application and tenant IDs](images/Copy%20Application%20and%20Tenant%20IDs%20pic-2.jpg)


1. Open **Microsoft Entra ID â†’ App registrations**.
2. Select `github-terraform`.
3. Open **Overview**.
4. Copy the following values.

| Azure field             | GitHub variable         |
| ----------------------- | ----------------------- |
| Application (client) ID | `AZURE_CLIENT_ID`       |
| Directory (tenant) ID   | `AZURE_TENANT_ID`       |
| Subscription ID         | `AZURE_SUBSCRIPTION_ID` |

The application Object ID is different from the service principal Object ID and the Application (client) ID.

## **Step 4: Verify the service principal**


1. Open **Microsoft Entra ID**.
2. Click **Enterprise applications**.
3. Click **All applications**.
4. Search for `github-terraform`.
5. Open the application.
6. Copy its Object ID.

Registering an application through the portal normally creates its corresponding service principal automatically.

## **Step 5: Create Federated Identity Credentials**

![Azure: federated identity credentials](images/Create%20Federated%20Identity%20Credentials%20pic-3.jpg)



1. Open **Microsoft Entra ID**.
2. Click **App registrations**.
3. Select `github-terraform`.
4. Click **Certificates & secrets**.
5. Click the **Federated credentials** tab.
6. Click **Add credential**.
7. Select the GitHub Actions deployment scenario.
8. Enter the following values.

| Field            | Value                                         |
| ---------------- | --------------------------------------------- |
| Organization     | `arumullayaswanth`                            |
| Organization ID  | `164642237`                                   |
| Repository       | `multi-cloud-infrastructure-oidc`             |
| Repository ID    | `1517675625`                                  |
| Entity type      | Environment                                   |
| Environment name | `azure-production-apply`                      |
| Credential name  | `github-azure-production-apply`               |
| Issuer           | `https://token.actions.githubusercontent.com` |
| Audience         | `api://AzureADTokenExchange`                  |

9. Verify the generated subject identifier. It must read:
   ```text
   repo:arumullayaswanth@164642237/multi-cloud-infrastructure-oidc@1517675625:environment:azure-production-apply
   ```
10. Click **Add**.

> The repository has immutable OIDC subjects turned on, so the subject contains the owner ID and repository ID. Find the IDs with `gh api repos/arumullayaswanth/multi-cloud-infrastructure-oidc --jq '.id, .owner.id'`.



## **Step 6: Create a Resource Group**

![Azure: create a resource group](images/Create%20a%20Resource%20Group%20pic-4.jpg)


1. Search for **Resource groups**.
2. Click **Create**.
3. Select your subscription.
4. Enter the following information.

| Field          | Value                  |
| -------------- | ---------------------- |
| Resource group | `tagent-production-rg` |
| Region         | East US                |

5. Click **Review + create**.
6. Click **Create**.

## **Step 7: Assign Azure RBAC permissions**
![Azure: assign RBAC permissions](images/Assign%20Azure%20RBAC%20permissions%20pic-5.jpg)
Terraform creates its own resource group (`multicloud-production-rg`) and everything in it, so give `github-terraform` the **Owner** role on the **subscription**, not on a resource group. Owner gives full access: it can create every resource and the AKS and Key Vault role assignments.

### **Assign Owner on the subscription**
1. Search for **Subscriptions**.
2. Select your subscription.
3. Click **Access control (IAM)**.
4. Click **Add → Add role assignment**.
5. Click the **Privileged administrator roles** tab.
6. Select **Owner**.
7. Click **Next**.
![Azure RBAC role assignment](images/Assign%20Azure%20RBAC%20permissions%20pic-6.jpg)
8. Select **User, group, or service principal**.
9. Click **Select members**.
10. Search for `github-terraform`.
11. Select it and click **Select**.
12. Click **Next**.
13. Under **What user can do**, select **Allow user to assign all roles except privileged administrator roles Owner, UAA, RBAC (Recommended)**.
14. Click **Review + assign**.
15. Click **Review + assign** again to confirm.
16. Wait 1 to 2 minutes before running the workflow.

> The state storage account still needs **Storage Blob Data Contributor** (Step 8). Owner does not include access to blob data.

## **Step 8: Create the Terraform state storage account**

### **1. Create the storage account**
1. Search for **Storage accounts**.
2. Click **Create**.
3. Select resource group `tagent-production-rg`.
4. Enter the name `mctfstate12345`.
5. Click **Review + create**.
6. Click **Create**.

### **2. Create the container**
1. Open the storage account.
2. Click **Data storage → Containers**.
3. Click **+ Container**.
4. Enter `tfstate`.
5. Click **Create**.

### **3. Assign Storage Blob Data Contributor**
1. In the storage account, click **Access control (IAM)**.
2. Click **Add → Add role assignment**.
3. Select **Storage Blob Data Contributor**.
4. Click **Next**.
5. Click **Select members**.
6. Select `github-terraform`.
7. Click **Review + assign**.

## **Step 9: GitHub Actions authentication**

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


## Azure

| GitHub variable | Where to find it |
|---|---|
| `AZURE_CLIENT_ID` | Entra ID → App registrations → `github-terraform` → **Application (client) ID** |
| `AZURE_TENANT_ID` | Same page → **Directory (tenant) ID** |
| `AZURE_SUBSCRIPTION_ID` | Subscriptions → **Subscription ID** |
| `AZURE_TF_STATE_RESOURCE_GROUP` | `tagent-production-rg`, the resource group that holds the state storage account (Step 6) |
| `AZURE_TF_STATE_STORAGE_ACCOUNT` | `mctfstate12345` |


# **5. GitHub â€” Configure Variables and Environments**


## **Step 1: Add GitHub variables**

![GitHub: configure variables and environments](images/GitHub%20Configure%20Variables%20and%20Environments.jpg)

1. Open your GitHub repository.
2. Click **Settings**.
3. Expand **Secrets and variables**.
4. Click **Actions**.
5. Click the **Variables** tab.
6. Click **New repository variable**.
7. Enter the variable name and value.
8. Click **Add variable**.

For production, preferably configure these variables at the environment level.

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
| `AWS_TF_STATE_BUCKET`   | AWS |
| `GCP_TF_STATE_BUCKET`   | GCP |
| `AWS_TF_STATE_KMS_KEY_ARN`  | AWS (optional) |
| `AZURE_TF_STATE_RESOURCE_GROUP` | Azure |
| `AZURE_TF_STATE_STORAGE_ACCOUNT` | Azure |

## **Step 2: Create protected GitHub environments**

1. Open your repository.
2. Click **Settings**.
3. Click **Environments**.
4. Click **New environment**.
5. Create the following environments.

| AWS                    | GCP                    | Azure                    |
| ---------------------- | ---------------------- | ------------------------ |
| `aws-production-plan`  | `gcp-production-plan`  | `azure-production-plan`  |
| `aws-production-apply` | `gcp-production-apply` | `azure-production-apply` |

6. Configure deployment branch restrictions to allow only `main`.
7. Configure required reviewers for the production apply environments, where supported by your GitHub plan.
8. Prevent self-approval where supported.
9. Add environment-specific variables.

**Important:** If your workflow references a GitHub environment, the default OIDC subject is environment-based instead of branch-based.

Example:

```plaintext
repo:OWNER/REPOSITORY:environment:aws-production-apply
```

Update the corresponding cloud trust policy accordingly, including immutable IDs where applicable.

Terraform state storage names are not hardcoded. Set them as GitHub variables and the workflow passes them to `terraform init`. AWS uses `AWS_TF_STATE_BUCKET` and GCP uses `GCP_TF_STATE_BUCKET`. AWS can also use `AWS_TF_STATE_KMS_KEY_ARN` when the bucket uses a customer-managed KMS key. Azure uses `AZURE_TF_STATE_RESOURCE_GROUP` and `AZURE_TF_STATE_STORAGE_ACCOUNT`. The workflow maps the Azure OIDC values to the `ARM_*` variables used by Terraform.

## **Step 3: Terraform project layout**

Each cloud uses reusable modules under `<cloud>/modules` and deployable roots under `<cloud>/environments/production`.

Before the first workflow run:

1. Bootstrap the remote-state storage described below.
2. Configure each protected GitHub environment and ensure its OIDC subject matches the cloud trust configuration.
3. Add the cloud variables and state storage names to that GitHub environment.
4. Review regions, CIDRs, instance sizes, Kubernetes API CIDRs, retention, high availability, and projected cost.
5. Run `plan` first. Use the protected `*-apply` environment only after reviewing that plan.

Database passwords are generated by Terraform and written to the cloud-native secret store. They are also held in Terraform state because Terraform creates both the database and secret value, so remote state must be encrypted and tightly access-controlled.

# **6. Final comparison**

| Configuration step | AWS                   | GCP                        | Azure                 |
| ------------------ | --------------------- | -------------------------- | --------------------- |
| Step 1             | IAM Identity Provider | Enable APIs                | Select Subscription   |
| Step 2             | IAM Role              | Service Account            | App Registration      |
| Step 3             | Trust Policy          | Workload Identity Pool     | Service Principal     |
| Step 4             | Subject and Audience  | Workload Identity Provider | Federated Credential  |
| Step 5             | Trust Conditions      | Attribute Mapping          | Subject and Audience  |
| Step 6             | IAM Policy            | Workload Identity User     | Azure RBAC            |
| Step 7             | Role ARN              | Provider Resource Name     | Client and Tenant IDs |
| Step 8             | GitHub Variables      | GitHub Variables           | GitHub Variables      |
| Step 9             | Authentication Test   | Authentication Test        | Authentication Test   |

## **Official references**

- [AWS IAM OIDC Configuration](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_create_oidc.html?utm_source=chatgpt.com)
- [GCP Workload Identity Federation](https://cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines?utm_source=chatgpt.com)
- [Azure Federated Identity Credentials](https://learn.microsoft.com/en-us/entra/workload-id/workload-identity-federation-create-trust?utm_source=chatgpt.com)
- [GitHub OIDC Reference](https://docs.github.com/en/actions/reference/security/oidc?utm_source=chatgpt.com)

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

