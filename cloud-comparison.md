# Cloud Provider Comparison

**Student:** Alexey
**Course:** Cloud DevOps & Platform Engineering, Day 1
**Research date:** December 14, 2026. I read the official provider pages listed in [Sources](#sources).

## Contents

1. [Comparison of AWS, Azure and Google Cloud](#1-comparison-of-aws-azure-and-google-cloud)
2. [Understanding each service type](#2-understanding-each-service-type)
3. [Extended service map for DevOps work](#3-extended-service-map-for-devops-work)
4. [Provider research](#4-provider-research)
5. [Free offers side by side](#5-free-offers-side-by-side)
6. [Key differences between the providers](#6-key-differences-between-the-providers)
7. [Scenario: which provider would I choose?](#7-scenario-which-provider-would-i-choose)
8. [Learning notes](#8-learning-notes)
9. [Sources](#sources)

---

## 1. Comparison of AWS, Azure and Google Cloud

The starter table from the lab:

| Service Type | AWS | Azure | Google Cloud |
| --- | --- | --- | --- |
| Virtual Machine | EC2 | Azure Virtual Machines | Compute Engine |
| CI/CD | AWS CodePipeline | Azure Pipelines | Cloud Build |
| Object Storage | Amazon S3 | Azure Blob Storage | Cloud Storage |
| Container Service | Amazon ECS | Azure Container Apps | Google Kubernetes Engine |
| Monitoring | CloudWatch | Azure Monitor | Cloud Monitoring |
| Serverless | AWS Lambda | Azure Functions | Cloud Run Functions |

### Correction: the Container Service row

The three services in that row are not the same kind of service. GKE is managed **Kubernetes**.
Amazon ECS and Azure Container Apps run containers **without** you managing Kubernetes.
When the row is split by type, the services line up correctly:

| Container type | AWS | Azure | Google Cloud |
| --- | --- | --- | --- |
| Managed Kubernetes | Amazon EKS | Azure Kubernetes Service (AKS) | Google Kubernetes Engine (GKE) |
| Containers without Kubernetes | Amazon ECS (on EC2 or Fargate) | Azure Container Apps | Cloud Run |
| Container image registry | Amazon ECR | Azure Container Registry | Artifact Registry |

---

## 2. Understanding each service type

| Service type | What it is | When a DevOps engineer uses it | What I manage vs. what the provider manages |
| --- | --- | --- | --- |
| **Virtual machine** | A software-defined computer (CPU, memory, disk, network) running on the provider's physical servers | Legacy apps, self-hosted tools such as Jenkins or SonarQube, CI runners, anything that needs full OS control | I manage the OS, patches, runtime and app. The provider manages the hardware and hypervisor. |
| **CI/CD** | A service that builds, tests and deploys code automatically when it changes | Running a pipeline on every commit or pull request | I manage the pipeline definition. The provider runs the build machines. |
| **Object storage** | Stores files as objects in buckets or containers, reached over HTTPS, with practically unlimited capacity | Build artifacts, backups, logs, static websites, Terraform state | I manage the data, access policies and encryption settings. The provider manages durability and capacity. |
| **Containers** | Runs packaged applications (images) with their dependencies | Microservices and the same image in dev, test and prod | I manage the image and its configuration. The platform schedules and restarts containers. |
| **Monitoring** | Collects metrics, logs and alerts about apps and infrastructure | Dashboards, alerting, troubleshooting, SLOs | I decide what to measure and when to alert. The provider stores and queries the data. |
| **Serverless functions** | Runs a small piece of code on an event (HTTP request, file upload, queue message), billed per request and duration | Glue code, webhooks, scheduled jobs, event processing | I manage only the code. The provider manages servers, scaling and patching. |

A simple way to remember it: as you move from VMs to containers to serverless, the provider takes over more of the work.

```mermaid
flowchart LR
    VM["Virtual machines<br/>EC2 · Azure VMs · Compute Engine<br/>I manage OS and up"] --> CT["Containers<br/>ECS/EKS · Container Apps/AKS · Cloud Run/GKE<br/>I manage the image"]
    CT --> SL["Serverless functions<br/>Lambda · Azure Functions · Cloud Run functions<br/>I manage only code"]
```

---

## 3. Extended service map for DevOps work

The starter table has six rows. A real DevOps project uses many more services. I mapped the ones
that come up in this course (CI/CD, containers, IaC, monitoring, security):

| Category | AWS | Azure | Google Cloud |
| --- | --- | --- | --- |
| **Compute** – virtual machines | Amazon EC2 | Azure Virtual Machines | Compute Engine |
| **Compute** – app hosting platform (PaaS) | AWS Elastic Beanstalk | Azure App Service | App Engine |
| **Containers** – managed Kubernetes | Amazon EKS | Azure Kubernetes Service | Google Kubernetes Engine |
| **Containers** – containers without Kubernetes | Amazon ECS / AWS Fargate | Azure Container Apps | Cloud Run |
| **Containers** – image registry | Amazon ECR | Azure Container Registry | Artifact Registry |
| **Serverless** – functions | AWS Lambda | Azure Functions | Cloud Run functions |
| **Storage** – object | Amazon S3 | Azure Blob Storage | Cloud Storage |
| **Storage** – block (VM disks) | Amazon EBS | Azure Managed Disks | Persistent Disk |
| **Storage** – shared file system | Amazon EFS | Azure Files | Filestore |
| **Database** – managed relational | Amazon RDS / Aurora | Azure SQL Database / Azure Database for PostgreSQL | Cloud SQL |
| **Database** – NoSQL | Amazon DynamoDB | Azure Cosmos DB | Firestore |
| **Networking** – private network | Amazon VPC | Azure Virtual Network | VPC |
| **Networking** – load balancer | Elastic Load Balancing | Azure Load Balancer / Application Gateway | Cloud Load Balancing |
| **Networking** – DNS | Amazon Route 53 | Azure DNS | Cloud DNS |
| **Networking** – CDN | Amazon CloudFront | Azure Front Door | Cloud CDN |
| **Identity** – access management | AWS IAM | Microsoft Entra ID + Azure RBAC | Cloud IAM |
| **Security** – secrets | AWS Secrets Manager | Azure Key Vault | Secret Manager |
| **DevOps** – CI/CD pipelines | AWS CodePipeline + CodeBuild | Azure Pipelines | Cloud Build |
| **DevOps** – infrastructure as code (native) | AWS CloudFormation | Bicep / ARM templates | Infrastructure Manager (runs Terraform) |
| **Observability** – metrics and alerts | Amazon CloudWatch | Azure Monitor | Cloud Monitoring |
| **Observability** – logs | CloudWatch Logs | Azure Monitor Logs (Log Analytics) | Cloud Logging |
| **Observability** – audit trail | AWS CloudTrail | Azure Activity Log | Cloud Audit Logs |

**Tools that work on all three clouds.** Each cloud has its own IaC language, which is why many
teams use **Terraform** to manage every provider with one tool. Many teams also use **GitHub Actions**
for CI/CD so the pipeline does not depend on any one cloud. This course's Day 2 uses GitHub Actions.

---

## 4. Provider research

These are the five research questions from the lab, answered for each provider.

### Amazon Web Services (AWS)

| Question | Answer |
| --- | --- |
| Virtual machine service | **Amazon EC2** (Elastic Compute Cloud). Billed in one-second increments with a 60-second minimum for Linux instances. |
| CI/CD service | **AWS CodePipeline**, which orchestrates the stages, and **AWS CodeBuild**, which runs the builds and tests. |
| Object storage service | **Amazon S3** (Simple Storage Service) |
| Free offer | **Free plan:** $100 in credits at sign-up, plus up to $100 more for trying key services, for up to $200. The free plan closes **after 6 months or when the credits run out, whichever comes first**. More than 30 services stay free within monthly limits on both the Free and Paid plans. For example, Lambda includes 1 million requests and 400,000 GB-seconds a month, CodeBuild 100 build minutes a month, and CodePipeline one free V1 pipeline a month. |
| Difference from the others | AWS has the most physical locations of the three: **40 Regions and 127 Availability Zones**. Its free offer is now credit-based and time-limited, a change from the older "12 months free" model that many tutorials still describe. |

### Microsoft Azure

| Question | Answer |
| --- | --- |
| Virtual machine service | **Azure Virtual Machines** |
| CI/CD service | **Azure Pipelines**, part of Azure DevOps (with Boards, Repos, Test Plans and Artifacts) |
| Object storage service | **Azure Blob Storage**, inside a Storage Account |
| Free offer | **$200 credit to use within 30 days**. Some services are free for 12 months for new customers, such as **750 hours a month each of B1s, B2pts v2 and B2ats v2 VMs**. More than 65 services are **always free**, such as Azure Functions (1 million requests), Azure DevOps (5 users with unlimited private Git repos) and App Service (up to 10 apps). Azure Pipelines gives private projects **one free Microsoft-hosted job with 1,800 minutes a month**. |
| Difference from the others | Azure has the most regions, **80+ in 34 countries**. It is built around Microsoft identity (Entra ID), so it fits companies that already use Microsoft 365 and Windows Server. Its trial credit is the shortest, at 30 days. |

### Google Cloud (GCP)

| Question | Answer |
| --- | --- |
| Virtual machine service | **Compute Engine** |
| CI/CD service | **Cloud Build**, often with Cloud Deploy for delivery |
| Object storage service | **Cloud Storage**, organized in buckets |
| Free offer | **$300 in credit for 90 days.** It also has a **Free Tier with no end date**, which includes: **1 e2-micro VM a month** in us-west1, us-central1 or us-east1 with 30 GB-months of standard persistent disk; **5 GB-months of Cloud Storage** in US regions; **2,500 Cloud Build minutes a month**; and **2 million Cloud Run functions invocations a month**. |
| Difference from the others | Google Cloud is the only one of the three whose **always-free tier includes a small VM with no end date**. It also has the largest trial credit. It has **43 regions and 130 zones**. Kubernetes started at Google, and GKE is its managed Kubernetes service. |

---

## 5. Free offers side by side

| | AWS | Azure | Google Cloud |
| --- | --- | --- | --- |
| Trial credit | Up to $200 ($100 + up to $100 earned) | $200 | $300 |
| Credit expires after | 6 months (or when used up) | 30 days | 90 days |
| 12-month free services | No: replaced by the credit-based free plan | Yes, for new customers (e.g. 750 h/month of B1s VMs) | No |
| Always-free services | 30+ services with monthly limits | 65+ services | Free Tier with no end date |
| Always-free VM | No | No (VMs are in the 12-month list) | 1 e2-micro in 3 US regions |
| Free CI/CD | CodeBuild 100 min/month; 1 free V1 CodePipeline | Azure Pipelines 1,800 min/month (private projects) | Cloud Build 2,500 min/month |

**What this means for this course:** none of the offers is "free forever". Credits expire, and the
always-free limits are monthly. Before creating any resource I will:

1. Set a **budget alert** (AWS Budgets, Azure Cost Management, or Google Cloud Billing budgets).
2. Use the smallest instance sizes and delete resources after each lab.
3. Keep credentials out of Git, as the lab's security instructions say.

---

## 6. Key differences between the providers

| Area | AWS | Azure | Google Cloud |
| --- | --- | --- | --- |
| Global footprint | 40 Regions, 127 Availability Zones | 80+ regions in 34 countries | 43 regions, 130 zones |
| Identity model | IAM users, roles and policies per account | Microsoft Entra ID tenant with Azure RBAC | Google identities with IAM at organization, folder and project level |
| How resources are grouped | Accounts (grouped with AWS Organizations) | Subscriptions and resource groups | Projects inside folders and an organization |
| Native IaC | CloudFormation (JSON/YAML) | Bicep, which compiles to ARM JSON templates | Infrastructure Manager, which uses Terraform |
| Typical strength | The widest service catalog and the most physical infrastructure | Integration with Microsoft products, Active Directory and hybrid setups | Kubernetes (GKE), data and analytics |

**The idea behind all three is the same.** Each one gives me compute, storage, networking, identity,
CI/CD and monitoring. The names and the console change, but the concepts carry over. If I know what
a VPC, an object store or a managed Kubernetes cluster *is*, I can find its equivalent on any of the three.

---

## 7. Scenario: which provider would I choose?

| Scenario | My choice | Reason |
| --- | --- | --- |
| A student practicing for this course at the lowest cost | **Google Cloud** for a small always-on VM, or **AWS** for the course's AWS labs | GCP's e2-micro has no end date. AWS credits cover 6 months of hands-on practice. |
| A company that runs Microsoft 365 and Active Directory | **Azure** | It reuses the identities the company already has (Entra ID), and Azure DevOps fits that environment. |
| A team building Kubernetes-first microservices | **Google Cloud (GKE)** or **AWS (EKS)** | Both are mature managed Kubernetes services. GKE comes from the team that created Kubernetes. |
| A startup that needs the widest choice of managed services | **AWS** | It has the largest catalog and the most regions to grow into. |

---

## 8. Learning notes

AWS, Azure and Google Cloud provide similar
cloud computing capabilities.
However, their service names, interfaces
and implementations are different.
Understanding cloud concepts makes it easier
to work with multiple cloud providers.

What I learned from the research itself:

- **Service names differ but map one to one.** EC2, Azure VMs and Compute Engine solve the same problem.
- **Not every row in a comparison table is a true match.** ECS, Container Apps and GKE are all
  "container services", but only GKE is Kubernetes. Choosing the wrong one changes how the team
  deploys and operates the application.
- **Free tiers change.** AWS replaced its 12-month free tier with a credit-based plan, so I recorded
  the terms with a date instead of relying on older tutorials.
- **Cost control is part of DevOps.** A budget alert should be the first thing created in a new cloud account.
- **Cross-cloud tools reduce lock-in.** Terraform and GitHub Actions work with all three providers.

---

## Sources

All pages read on December 14, 2026.

### AWS

- [AWS Free Tier](https://aws.amazon.com/free/)
- [AWS Global Infrastructure](https://aws.amazon.com/about-aws/global-infrastructure/)
- [Amazon EC2 pricing](https://aws.amazon.com/ec2/pricing/)
- [AWS Lambda pricing](https://aws.amazon.com/lambda/pricing/)
- [AWS CodeBuild pricing](https://aws.amazon.com/codebuild/pricing/)
- [AWS CodePipeline pricing](https://aws.amazon.com/codepipeline/pricing/)

### Azure

- [Azure free services](https://azure.microsoft.com/en-us/pricing/free-services)
- [Azure free account](https://azure.microsoft.com/en-us/free)
- [Azure global infrastructure](https://azure.microsoft.com/en-us/explore/global-infrastructure/)
- [Azure Pipelines parallel jobs](https://learn.microsoft.com/en-us/azure/devops/pipelines/licensing/concurrent-jobs)
- [Bicep overview](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/overview)

### Google Cloud

- [Free Program features](https://cloud.google.com/free/docs/free-cloud-features)
- [Google Cloud locations](https://cloud.google.com/about/locations)
- [Infrastructure Manager](https://cloud.google.com/infrastructure-manager/docs)
