
# **1. Common configuration**

I will use the following example naming convention throughout the setup.

| Parameter              | Example value                     |
| ---------------------- | --------------------------------- |
| GitHub owner           | `arumullayaswanth`                |
| GitHub repository      | `multicloud-infra-github-actions-oidc` |
| Branch                 | `main`                            |
| AWS IAM role           | `github-terraform`                |
| GCP project            | `tagent-519207`                   |
| GCP identity pool      | `github-pool`                     |
| GCP identity provider  | `github-provider`                 |
| GCP service account    | `github-terraform`                |
| Azure app registration | `github-terraform`                |
| Azure resource group   | `tagent-production-rg`            |

Replace the example values with your actual configuration wherever necessary.

# **2. AWS — OIDC configuration**

[AWS challenging Microsoft's USD 10bn Pentagon Cloud contract win](https://images.openai.com/static-rsc-4/Q0INyCgYZWJAfe0l4Iv8UvgGSG4gg2Gw31_H0uSXBO6c0UZIi06WuCli869ZgUTp_YajDTrgXALaSYYcSVHUGvP4OI5fmNrQNWhPdQCOJzEtN6YW_GRE8STWBvb706HxjAwqDzsml0PScKxX1WQhvQtRDof6uATsdZSByGTHYUo?purpose=inline)

## **Step 1: Create an OIDC identity provider**

### **Console method**

[How to Configure GitHub Actions OIDC with AWS (Easy Tutorial)](https://images.openai.com/static-rsc-4/rQzmy7RI8DrVrCacsYi4YCpkXa_WWUNvflEMq4-3JNRqKglbM5xQFP2q3SlzWDNm3PSd0TkCBGOlfKN2xbnxgSwqeKnFyhou8su6ICExJXKByVfhkR7CWEO79U6s5T5EOb5AXoJrnWOwTUrwVVx-tWedpVlXn0P4K3z02Dwaw5A?purpose=inline)

[devopscube.com](https://devopscube.com/github-actions-oidc-aws/?utm_source=chatgpt.com)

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

### **CLI method**

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com
```

Verify:

```bash
aws iam list-open-id-connect-providers
```

If you already created the GitHub OIDC provider in your AWS account, reuse it instead of creating another one.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.aws.amazon.com\&sz=32)

AWS Identity and Access Management+1



## **Step 2: Create an IAM role**

### **Console method**

[AWS GitHub Actions OIDC: Secure Access Without Secrets](https://images.openai.com/static-rsc-4/WyoYdVVRcSgvXlZiiQCHzboILMmI6-XdVTUmMQSbMvX6craIniVubZjl28zZ9fdDbgHrs9PRTD5XtegSZMJoQMYr7OFMq938pUxs5NkwhoSnYxfBr3sCGtT0JXWcYoSbDRzl0hdxTRAe7E87AauYCgfA7g_j35Fhup5yKmyMC-E?purpose=inline)

[kubeblogs.com](https://www.kubeblogs.com/secure_aws_resources_using_oidc/?utm_source=chatgpt.com)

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

1. Navigate to **IAM → Roles**.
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
        "Federated": "arn:aws:iam::ACCOUNT_ID:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "EXPECTED_GITHUB_SUBJECT"
        }
      }
    }
  ]
}
```

For a repository using the legacy subject format:

```plaintext
repo:arumullayaswanth/multi-cloud-infrastructure-oidc:ref:refs/heads/main
```

For a repository using immutable subjects:

```plaintext
repo:OWNER@OWNER_ID/REPO@REPO_ID:ref:refs/heads/main
```

The configured subject must match the actual GitHub token subject.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.github.com\&sz=32)

GitHub Docs



### **CLI method**

Save the above JSON as `trust-policy.json`.

```bash
aws iam create-role \
  --role-name github-terraform \
  --assume-role-policy-document file://trust-policy.json
```

To update an existing role:

```bash
aws iam update-assume-role-policy \
  --role-name github-terraform \
  --policy-document file://trust-policy.json
```

## **Step 4: Assign permissions**

### **Console method**

1. Open **IAM → Policies**.
2. Click **Create policy**.
3. Select the JSON editor.
4. Enter your reviewed infrastructure permissions.
5. Click **Next**.
6. Name the policy `github-terraform-policy`.
7. Click **Create policy**.
8. Navigate to **IAM → Roles → github-terraform**.
9. Click **Add permissions → Attach policies**.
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

**IAM → Roles → github-terraform → Summary → ARN**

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

# **3. GCP — Workload Identity Federation**

[InterSystems and Google Cloud | InterSystems](https://images.openai.com/static-rsc-4/I8SeauMMPmCA9zehP9TqJpivQVBQAie1mwVtQ8cFvtVaV80Z-x-LY6c0p_8ugEc5kheecpXHsrPXiLwQFsFxj60DrwdjMkWOquCjwlvpU0zzTRZHebHYUiFYInZ-UNVQyTef_51DoXRG6KbROY-nuwBfpEfys8MkMXLguT_wsmE?purpose=inline)

## **Authentication architecture**

[Schedule GitHub Pages rebuild with GitHub Actions](https://images.openai.com/static-rsc-4/x6UpsVF1rHN17IVr-1eyHb581BV6z5PH7De4E5r7xh2w4r-EOFfMf-_21kSrmHp2u0ksVBSWR-FxdYzPTh3dyxAmlHFsCv0AT3fQqVIN0AONJQtFE_1aaVDTXPw_I7T0QeFiQ24faDrxOUndpL3uPEzA2ojoOONhtH0izBHkl2Y?purpose=inline)

**GitHub Actions**

**OIDC JWT Token**

[Google Cloud Run Guide — CI/CD using Github Actions and Flags (allow unauthenticated, tag and others) | by Yancel Salinas | Medium](https://images.openai.com/static-rsc-4/T_wXZXG-gYkQU9DwYuSirsCLYibO_aRh8tALvLayBYPF0OXeAwdjLbaBJ8VbRDBFAW0kXTrsp_PLU0TL5wP9GX5okQlvy5lcl1-qnX7Yk-PQdDJgSOHglDTgRvRdNTiIDp93xuWxHZvmL3I2n6zri_lLBQduUfvvvbXmH9916nI?purpose=inline)

**Workload Identity Pool & Provider**

**Google Security Token Service**

[Cloud Icons | Identity And Access Management](https://images.openai.com/static-rsc-4/5EaaQzMPkugCek1zJObrrkiYuvKf2LOmpZS7h0fLNSYu6Ab4HPFsOCDlPQVqGe4LBaRWiYAuy3HYqYla3C3etYsQOsx6fIcwBY42dCbrO_G89DFDBkPZc-fWxVPGV3OWN-qyWVVo2ZwGqwYBNSldCTntMkadouTkfICFfAt03S4?purpose=inline)

**Service Account Impersonation**

[Poucas instituições financeiras estão explorando todas as vantagens do Open Finance, aponta Google Cloud - DCD](https://images.openai.com/static-rsc-4/euDgwieQ3556jz7HuJAQL4fMEJKtmziLXA3mTzVQwWkkXN3AMQWwg1v1Q7W6l8mAb_DOzHn5didoI8RlMr9c0emcnXGO4ypr6Bs7K-vVxtAjc0PEqBcdnXDPp8u3wnzEzdEMlzfIyE2GSnpXljw7GFA_b0CoR5q4Pc6vkOIDiao?purpose=inline)

**GCP Infrastructure APIs**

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

### **CLI method**

```bash
gcloud config set project tagent-519207
```

Verify:

```bash
gcloud config get-value project
```

## **Step 2: Enable required APIs**

### **Console method**

[How to Access Google Calendar Information with a Service Account](https://images.openai.com/static-rsc-4/A-43Ykwf_8dm3MvfeTWJY5hxOTZbjOnK2zSHIavXWEPB6XaKF67IpLpeNoio0XfwnARcjBq7l2gDaIWOc0rwwUs0wvkZHJMr9rVEkRVgHL__FS3tA1R6l0ESqL7nzYUbLWGWfri7JA_Y_xy4ySiheGDqVmdFUkFWXsidkezP0_w?purpose=inline)

[cdata.com](https://www.cdata.com/kb/articles/googlecalendar-service-authentication.rst?utm_source=chatgpt.com)

1. Click the navigation menu.
2. Select **APIs & Services**.
3. Click **Library**.
4. Search for **Identity and Access Management (IAM) API**.
5. Open the API.
6. Click **Enable**.
7. Repeat the same process for the following APIs.

| API name                            | API identifier                        |
| ----------------------------------- | ------------------------------------- |
| IAM API                             | `iam.googleapis.com`                  |
| IAM Service Account Credentials API | `iamcredentials.googleapis.com`       |
| Security Token Service API          | `sts.googleapis.com`                  |
| Cloud Resource Manager API          | `cloudresourcemanager.googleapis.com` |
| Compute Engine API                  | `compute.googleapis.com`              |

### **CLI method**

```bash
gcloud services enable \
  iam.googleapis.com \
  iamcredentials.googleapis.com \
  sts.googleapis.com \
  cloudresourcemanager.googleapis.com \
  compute.googleapis.com
```

Other infrastructure services, such as GKE and Cloud SQL, will require additional APIs.

## **Step 3: Create a service account**

### **Console method**

[Using Bitmovin Cloud Connect with GCP](https://images.openai.com/static-rsc-4/iRgic7-n-0UmfG7l3QS5lAYvtuFVrlfcbdtA-4vfSDG8m0xivan92N4Qfnut4nU2hDQUtrDWmsO-3YwmpV2iQ8i3VkX7e8fGXWmieuXHERr4tQiLvZXo8jmbUH9M29wzsAXQz3EeP0gV2FagdWksCXcK0ssgu9Jt8Sb1VnEVCXY?purpose=inline)

[developer.bitmovin.com](https://developer.bitmovin.com/encoding/docs/using-bitmovin-cloud-connect-with-gcp?utm_source=chatgpt.com)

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

Do not create a service account private key.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.cloud.google.com\&sz=32)

docs.cloud.google.com



### **CLI method**

```bash
gcloud iam service-accounts create github-terraform \
  --display-name="GitHub Terraform Deployment" \
  --description="GitHub Actions OIDC Terraform deployment"
```

Service account email:

```plaintext
github-terraform@tagent-519207.iam.gserviceaccount.com
```

## **Step 4: Create a Workload Identity Pool**

### **Console method**

[Google Cloud IAM Authentication | Estuary Documentation](https://images.openai.com/static-rsc-4/QPyozqoai4CcawB4IBI76xnZrXMm30Ishivnv_Loez4aEqlqLUKhVfm8rYoAUO7jze17ecIFMn_9SqCMyLSvYjja9KyKvY6P10DX0EM-PwS2ECKySEOaVaLZzgFl2cKQTduy8xcnWIquUL9g-fq5q6QSeug6LR309Fq1sX7beUI?purpose=inline)

[docs.estuary.dev](https://docs.estuary.dev/guides/iam-auth/gcp/?utm_source=chatgpt.com)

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

### **CLI method**

```bash
gcloud iam workload-identity-pools create github-pool \
  --location="global" \
  --display-name="github-pool" \
  --description="GitHub Actions Identity Federation"
```

## **Step 5: Create a Workload Identity Provider**

### **Console method**

[Secure GitHub Actions with GCP Workload Identity](https://images.openai.com/static-rsc-4/BN78OYMfXjB8YmUp2zwyghD4lZVdQMcICyAwNVe0TC4BMz92MoXh12D3C-vYpvxvmoIGYI-2CSdV2MkvRpz1tA2eU3hFXR9JrFas014VI6Lue31KJZB3eRVwLJ66abcRhtyngEjoE71cmBKGROAwd6XWnUFCVT-w-ozGMOjCWxU?purpose=inline)

[merlin.microworka.com](https://merlin.microworka.com/establish-a-secure-connection-between-github-actions-and-google-cloud-platform-gcp-using-workload-identity-federation?utm_source=chatgpt.com)

1. Continue from the pool creation page.
2. Under provider configuration, select **OpenID Connect (OIDC)**.
3. Enter the following values.

| Field         | Value                                         |
| ------------- | --------------------------------------------- |
| Provider type | OpenID Connect                                |
| Provider name | `github-provider`                             |
| Provider ID   | `github-provider`                             |
| Issuer URL    | `https://token.actions.githubusercontent.com` |
| Audience      | Default audience                              |

4\. Click **Continue**.

## **Step 6: Configure attribute mapping**

[Upload to Google Cloud Storage with GitHub Actions - DEV Community](https://images.openai.com/static-rsc-4/DOTyJm5TCKw2JLNOQP17LXYizpgCRaTcCTikYin7MPH-FP8YN6HuKoEqooKJOnyaCHj39GvMuSjQLt0Wy5h9u8U_ttn_0QOfgZfSJXIDbh7w5SOJamW7yJd-raj3UeePAJCHGvTpPz-Kk1oe4G423QWS-95JGRdexyvjg9DKuuI?purpose=inline)

[dev.to](https://dev.to/adityaokke/upload-to-google-cloud-storage-with-github-actions-2e0a?utm_source=chatgpt.com)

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

Click **Save**.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.cloud.google.com\&sz=32)

docs.cloud.google.com+1



### **CLI method**

```bash
gcloud iam workload-identity-pools providers create-oidc github-provider \
  --location="global" \
  --workload-identity-pool="github-pool" \
  --display-name="GitHub OIDC Provider" \
  --issuer-uri="https://token.actions.githubusercontent.com" \
  --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository,attribute.repository_id=assertion.repository_id,attribute.repository_owner_id=assertion.repository_owner_id,attribute.ref=assertion.ref" \
  --attribute-condition="assertion.repository_owner_id=='OWNER_ID' && assertion.repository_id=='REPO_ID' && assertion.ref=='refs/heads/main'"
```

## **Step 7: Connect the service account to the identity pool**

### **Console method**

[GCP workflow identity federation w/ Github actions...for the rest of us](https://images.openai.com/static-rsc-4/MpyH1VcEPR-1qTCHwgM2A9jE14VAA6A4tADlIgMSWz7n3VF319bw_hkILd1WLSr-0NVq1XaTIIjUyq9OvYGAKcMirr26P6MLqLe04LNGu5aG20jE0xEpoPdtYFPnulnaBH0r46W9C9reCz1u0KY9SMcl1Ko_PliwWVRPmJA-PFs?purpose=inline)

[littlerobots.nl](https://www.littlerobots.nl/blog/google-cloud-workflow-identity-federation-with-github-actions/?utm_source=chatgpt.com)

1. Go to **IAM & Admin → Workload Identity Federation**.
2. Open `github-pool`.
3. Click **Grant access**.
4. Select **Grant access using Service Account impersonation**.
5. Select the `github-terraform` service account.
6. Select **Only identities matching the filter**.
7. Configure the following values.

| Field            | Value                             |
| ---------------- | --------------------------------- |
| Attribute name   | `repository_id`                   |
| Attribute value  | Your numeric GitHub repository ID |
| IAM role granted | Workload Identity User            |

8. Click **Save**.
9. Click **Dismiss**, if displayed.

This allows the restricted GitHub federated identity to impersonate the service account.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.cloud.google.com\&sz=32)

docs.cloud.google.com



### **CLI method**

```bash
PROJECT_ID="tagent-519207"

PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" \
  --format="value(projectNumber)")

gcloud iam service-accounts add-iam-policy-binding \
  "github-terraform@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role="roles/iam.workloadIdentityUser" \
  --member="principalSet://iam.googleapis.com/projects/${PROJECT_NUMBER}/locations/global/workloadIdentityPools/github-pool/attribute.repository_id/REPO_ID"
```

## **Step 8: Assign infrastructure permissions**

### **Console method**

[Validating your IAM setup in GCP. There are 3 ‘A’s that form the pillars… | by Shreya Prabhu | Google Cloud - Community | Medium](https://images.openai.com/static-rsc-4/lUOW_sHYKARIP2lK2QIRNA-9AExvA2yvr9wcQisggZyEUaNKIBnIGOV6BHQErTH8wS5dCwt8TmTldAb5en5qpUKAvPHAGeUVysrdXYcaQoPS_-1hqaZ_Lyx8278gHNWuzqQ5PACCxQ68LQlFilb1DJfoTx22iCTdPdbZ9x9hzcw?purpose=inline)

[medium.com](https://medium.com/google-cloud/validating-your-iam-setup-in-gcp-be9d82d50358?utm_source=chatgpt.com)

1. Open **IAM & Admin → IAM**.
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

### **CLI method**

```bash
gcloud projects add-iam-policy-binding tagent-519207 \
  --member="serviceAccount:github-terraform@tagent-519207.iam.gserviceaccount.com" \
  --role="roles/compute.networkAdmin"
```

## **Step 9: Copy the Workload Identity Provider resource name**

### **Console method**

1. Go to **IAM & Admin → Workload Identity Federation**.
2. Open `github-pool`.
3. Open `github-provider`.
4. Locate the provider resource name, or access its configuration instructions.

Expected format:

```plaintext
projects/PROJECT_NUMBER/locations/global/workloadIdentityPools/github-pool/providers/github-provider
```

### **CLI method**

```bash
gcloud iam workload-identity-pools providers describe github-provider \
  --workload-identity-pool="github-pool" \
  --location="global" \
  --format="value(name)"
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

# **4. Azure — Federated Identity Credentials**

[Microsoft Azure and codecentric AG](https://images.openai.com/static-rsc-4/5FmPxgB_-7wYQ3Zk3mjLwM70n9ec4AkoM3fz_yUkq-2ola7rPemWeC_X786c0_TGLsmAa4CJUQyukGJnhzPBNpNEgsJEgZA9LYPu-KHht2DCQyid1yv5CklRKXNoBvrZZ6cRheNYS3yLsI6sgpnDFXC_8o4PzosghAXdjTQL9Ps?purpose=inline)

## **Authentication architecture**

[Schedule GitHub Pages rebuild with GitHub Actions](https://images.openai.com/static-rsc-4/x6UpsVF1rHN17IVr-1eyHb581BV6z5PH7De4E5r7xh2w4r-EOFfMf-_21kSrmHp2u0ksVBSWR-FxdYzPTh3dyxAmlHFsCv0AT3fQqVIN0AONJQtFE_1aaVDTXPw_I7T0QeFiQ24faDrxOUndpL3uPEzA2ojoOONhtH0izBHkl2Y?purpose=inline)

**GitHub Actions**

**OIDC JWT Token**

[File:Microsoft Entra ID color icon.svg - Wikimedia Commons](https://images.openai.com/static-rsc-4/Dlpi2-mzEzSJE_F6kXS3JV_T5Uf9HIRAYDdWk2P8RhGxiEXbmA5e3lzLkqMzCW1oUMOu2VOyoiaq39pz3I1z2-u8Z7SHxSAjKOheNvXIcD92FgyI0fv1aHQJVDipoDltGrva_FSgyK11wgUQZhgkAvvUdc7eHSW5W7J6n6Lkv4k?purpose=inline)

**Microsoft Entra ID**

[GitHub - nicolaparo/azure-icons · GitHub](https://images.openai.com/static-rsc-4/SdLcg_mpl8nhAvfe98f-nSRiN41a9nc98c5MbHF_inK15YSKYjebpKfjXnU4cTSGuCwWgDXAu1uufcio8nyKFD5DXTtJ6HwnUcJTiMrnr-GcR3UKbLacFti4JRb2PVhtD6HCIMj7--EAsBGRNAYDAvhjE2fgaJTHYALcrmFlYl8?purpose=inline)

**App Registration & Federated Credential**

**Service Principal & Access Token**

**Azure RBAC**

[File:Microsoft Azure.svg - Wikimedia Commons](https://images.openai.com/static-rsc-4/N6uDvuzTbGYBoTdfTSQqaW7ND8m1opDW4w7O3uA_RSAq0YG4aZaZ7v-HYR1td0lc4AYzAdHz4OLBm5lbqKwrniVZxzqoKjFC1PkIOhDm_HeNI2RyZahRwiNZVUFt0ck61WFdWnEDxu1FnGQfeLFQifyMarcHITS-RRE81VYlUyQ?purpose=inline)

**Azure Infrastructure APIs**

## **Step 1: Select your Azure subscription**

### **Console method**

1. Open [Azure Portal](https://portal.azure.com/?utm_source=chatgpt.com).
2. Search for **Subscriptions**.
3. Click **Subscriptions**.
4. Select your active subscription.
5. Copy the Subscription ID.

### **CLI method**

```bash
az login
```

```bash
az account list --output table
```

```bash
az account set --subscription SUBSCRIPTION_ID
```

## **Step 2: Create an App Registration**

### **Console method**

[Apache Camel & Microsoft Entra ID: A Professional Guide to Reading Group Members](https://images.openai.com/static-rsc-4/4PLnvZmqJJWWFEMX9bt1nvMk-bKTRDTWw_-b1-hNQwIrEE3rRw9e3SSpP7g_6sYwOcCfiuP3D60thFXrvFjmxVEZmaOXKa6UT55pnH3zPu8b7eR7s77gpGT3c1KXvnz8nhubm-dKYjf_PbtaRhT9Z9LWgVyWWIgRD5x9UuWiOJA?purpose=inline)

[digitalchange.eu](https://digitalchange.eu/blog/apache-camel-microsoft-entra-id-read-group-members?utm_source=chatgpt.com)

1. In the Azure Portal search bar, search for **Microsoft Entra ID**.
2. Open **Microsoft Entra ID**.
3. Click **App registrations**.
4. Click **New registration**.
5. Enter the following details.

| Field                   | Value                                          |
| ----------------------- | ---------------------------------------------- |
| Name                    | `github-terraform`                             |
| Supported account types | Accounts in this organizational directory only |
| Redirect URI            | Leave empty                                    |

6\. Click **Register**.

### **CLI method**

```bash
az ad app create \
  --display-name github-terraform \
  --sign-in-audience AzureADMyOrg
```

## **Step 3: Copy Application and Tenant IDs**

### **Console method**

[Call an ASP.NET Core web API with cURL - Microsoft identity platform | Microsoft Learn](https://images.openai.com/static-rsc-4/pmyX-10rtF_Uhfks2tz9EDO5HKxMIaXR1JMpwwna3FakYGsIOq26q3Ab_qElFK2p-8dkDM7ykbF9mRwfSPpuw-3OKgLAgczsNYBaGwTbbOn2TsobGijDqrisNfYyrdF0rPXCs4VYaNYwJK_77-PJw4bebnBZcsUFS7jpU19YMaU?purpose=inline)

[learn.microsoft.com](https://learn.microsoft.com/en-us/entra/identity-platform/howto-call-a-web-api-with-curl?utm_source=chatgpt.com)

1. Open **Microsoft Entra ID → App registrations**.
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

### **Console method**

1. Open **Microsoft Entra ID**.
2. Click **Enterprise applications**.
3. Click **All applications**.
4. Search for `github-terraform`.
5. Open the application.
6. Copy its Object ID.

Registering an application through the portal normally creates its corresponding service principal automatically.

### **CLI method**

If using the CLI-based application creation method, create the service principal if it does not already exist:

```bash
az ad sp create --id APPLICATION_CLIENT_ID
```

Verify:

```bash
az ad sp show \
  --id APPLICATION_CLIENT_ID \
  --query "{name:displayName,clientId:appId,objectId:id}"
```

## **Step 5: Create Federated Identity Credentials**

### **Console method**

[Blimped | Deploying to Microsoft 365 using the CLI and federated identity - GitHub edition](https://images.openai.com/static-rsc-4/bWCWvfRjpP46iAdvHwXinwgNAt_lke9QRiQ5amP3E1iW21oIrNM2l_T9vzdybS8ZrTXtuYhvELriW5FkXuwvhwQsNtuK93fOJlK0g4uKkZg8_NZdH7f3CC7enWUGUMibKkreSVAd9yTmw_I2Sebq7BIdzuYQ0OrlBq3Z8wPfzDc?purpose=inline)

[blimped.nl](https://www.blimped.nl/deploying-to-m365-using-cli-and-federated-identity/?utm_source=chatgpt.com)

1. Open **Microsoft Entra ID**.
2. Click **App registrations**.
3. Select `github-terraform`.
4. Click **Certificates & secrets**.
5. Click the **Federated credentials** tab.
6. Click **Add credential**.
7. Select the GitHub Actions deployment scenario.
8. Enter the following values.

| Field           | Value                                         |
| --------------- | --------------------------------------------- |
| Organization    | `arumullayaswanth`                            |
| Repository      | `multi-cloud-infrastructure-oidc`             |
| Entity type     | Branch                                        |
| Branch          | `main`                                        |
| Credential name | `github-main`                                 |
| Issuer          | `https://token.actions.githubusercontent.com` |
| Audience        | `api://AzureADTokenExchange`                  |

9. Verify the generated subject identifier.
10. Click **Add**.

If your repository uses immutable or customized subjects, use the actual subject rather than assuming the portal-generated legacy subject is correct.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://learn.microsoft.com\&sz=32)

Microsoft Learn



### **CLI method**

Create a file named `federated-credential.json`.

```json
{
  "name": "github-main",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "EXPECTED_GITHUB_OIDC_SUBJECT",
  "description": "GitHub Actions Terraform Deployment",
  "audiences": [
    "api://AzureADTokenExchange"
  ]
}
```

Run:

```bash
az ad app federated-credential create \
  --id APPLICATION_OBJECT_ID \
  --parameters federated-credential.json
```

Verify:

```bash
az ad app federated-credential list \
  --id APPLICATION_OBJECT_ID \
  --output table
```

## **Step 6: Create a Resource Group**

### **Console method**

[Verwalten von Ressourcengruppen mit dem Azure-Portal und Azure Resource Manager - Azure Resource Manager | Microsoft Learn](https://images.openai.com/static-rsc-4/X2wyGY45XaI6jUdLUaCogdopkqjJw5WqdDKIHpDTByKGCHe0W8l0d9s-svuN8jIkvbtpj2LwnThCdmfyJQtckPhc7ZICk-E1O2HYi2h3Zto3CaB6PcCLyC4nWvub93MftpVwaP5ukmXaBW-GxFHpU_lfcdvAqf2F8nYr3x7WCeM?purpose=inline)

[learn.microsoft.com](https://learn.microsoft.com/de-de/azure/azure-resource-manager/management/manage-resource-groups-portal?utm_source=chatgpt.com)

1. Search for **Resource groups**.
2. Click **Create**.
3. Select your subscription.
4. Enter the following information.

| Field          | Value                  |
| -------------- | ---------------------- |
| Resource group | `tagent-production-rg` |
| Region         | Central India          |

5. Click **Review + create**.
6. Click **Create**.

### **CLI method**

```bash
az group create \
  --name tagent-production-rg \
  --location centralindia
```

## **Step 7: Assign Azure RBAC permissions**

### **Console method**

[Protection des zones et enregistrements DNS privés - Azure DNS | Microsoft Learn](https://images.openai.com/static-rsc-4/dBYGSNjvtGANrBj0y1MmvH2GO6nW2F3XiQE1WCm3K2e23oV3GT7v2ByJFlKXoAxGlYagitL_Gkcf8NhJjnwK_Z29kRAInMHqM7jtDbbv6AELmXlAwCBBZbCRNqZ90UCSAlmESxARC0mXNd89ZJ8UxoFBcQW6rJlEt9106wSWE1o?purpose=inline)

[learn.microsoft.com](https://learn.microsoft.com/fr-fr/azure/dns/dns-protect-private-zones-recordsets?utm_source=chatgpt.com)

1. Navigate to **Resource groups**.
2. Select `tagent-production-rg`.
3. Click **Access control (IAM)**.
4. Click **Add → Add role assignment**.
5. Search for **Network Contributor**.
6. Select the role.
7. Click **Next**.

[Register a Microsoft Entra app and create a service principal - Microsoft identity platform | Microsoft Learn](https://images.openai.com/static-rsc-4/gYcfbMWA2-JLlW7RQcnLF4FPsqmUf6cZJIHU5gLH-UvAWEZkN-7wGIqFs2UfQxTohwnhYxpJRZsVf8FMdeMreGhnJVayTmpunNJSikOOjcwRiuo38fS35XFdKz-pBpMFtfwiMMcFiXc3qEQgY0wFD8GNoEdPp9KdVXWc2DCetRE?purpose=inline)

[learn.microsoft.com](https://learn.microsoft.com/th-th/entra/identity-platform/howto-create-service-principal-portal?utm_source=chatgpt.com)

8. Select **User, group, or service principal**.
9. Click **Select members**.
10. Search for `github-terraform`.
11. Select the service principal.
12. Click **Select**.
13. Click **Review + assign**.
14. Confirm the role assignment.&#x20;

    [image](https://www.google.com/s2/favicons?domain=https://learn.microsoft.com\&sz=32)

    Microsoft Learn



### **CLI method**

```bash
az role assignment create \
  --assignee-object-id SERVICE_PRINCIPAL_OBJECT_ID \
  --assignee-principal-type ServicePrincipal \
  --role "Network Contributor" \
  --scope "/subscriptions/SUBSCRIPTION_ID/resourceGroups/tagent-production-rg"
```

### **Example infrastructure permissions**

| Infrastructure     | Azure RBAC role                                |
| ------------------ | ---------------------------------------------- |
| Virtual network    | Network Contributor                            |
| Virtual machine    | Virtual Machine Contributor                    |
| AKS                | Azure Kubernetes Service Contributor Role      |
| Storage accounts   | Storage Account Contributor                    |
| Azure SQL          | SQL DB Contributor                             |
| Container registry | Container Registry Contributor and Data Access |
| Monitoring         | Monitoring Contributor                         |
| Key Vault          | Key Vault Contributor                          |

Management-plane permissions and data-plane permissions are different. For example, state access requires appropriate **Storage Blob Data** permissions, while reading Key Vault secrets requires separate data-plane authorization.

## **Step 8: GitHub Actions authentication**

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

# **5. GitHub — Configure Variables and Environments**

[Manual deployment processes | Cloud](https://images.openai.com/static-rsc-4/KOC-60TbGapVA7hOGBfsb3jqkryvaZq9LN70FlNiqsRBjcYnfBpcprshrekoz9PojqmgrWvEHS94bRBrIT8jsC3cuYtyD5C6Ww_dXrLHpk9ibbVEPQti3Ta59UZNvTyR9Epkv9I2o31ghhjSh91YAbDp6ikprxogNunADZZaz28?purpose=inline)

[kasir-barati.github.io](https://kasir-barati.github.io/cloud/deploying-exercises/manual-deploy.html?utm_source=chatgpt.com)

## **Step 1: Add GitHub variables**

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

**Production note:** The examples show one deployment identity per cloud for easier initial setup. For your actual production implementation, create separate plan and apply identities, restrict federation to their respective protected environments, and pin GitHub Actions to verified commit SHAs. The CLI examples have not been executed against your accounts, and the screenshots are illustrative references rather than captures of your actual consoles.
