# Cloud Provider Comparison

## Comparison of AWS, Azure and Google Cloud

| Service Type | AWS | Azure | Google Cloud |
|---|---|---|---|
| Virtual Machine | EC2 | Azure Virtual Machines | Compute Engine |
| CI/CD | AWS CodePipeline | Azure Pipelines | Cloud Build |
| Object Storage | Amazon S3 | Azure Blob Storage | Cloud Storage |
| Container Service | Amazon ECS | Azure Container Apps | Google Kubernetes Engine |
| Monitoring | CloudWatch | Azure Monitor | Cloud Monitoring |
| Serverless | AWS Lambda | Azure Functions | Cloud Run Functions |

### Note on the Container Service row

The three services in that row are not exact equivalents. Matched by type:

| Container type | AWS | Azure | Google Cloud |
|---|---|---|---|
| Managed Kubernetes | Amazon EKS | Azure Kubernetes Service (AKS) | Google Kubernetes Engine (GKE) |
| Managed containers without Kubernetes | Amazon ECS (with Fargate) | Azure Container Apps | Cloud Run |

## Provider Research

I read each provider's official free-offer page on December 14, 2026.
Free-tier terms change, so these are the terms shown on that date.

| Question | AWS | Azure | Google Cloud |
|---|---|---|---|
| Virtual machine service | Amazon EC2 | Azure Virtual Machines | Compute Engine |
| CI/CD service | AWS CodePipeline (with CodeBuild) | Azure Pipelines (part of Azure DevOps) | Cloud Build |
| Object storage service | Amazon S3 | Azure Blob Storage | Cloud Storage |
| Free offer | Free plan: $100 in credits at sign-up, plus up to $100 more for trying key services. The plan ends after 6 months or when the credits run out, whichever comes first. More than 30 services are always free within monthly limits. | $200 credit to use within 30 days. Some services are free for 12 months, such as 750 hours a month of B1s, B2pts v2 and B2ats v2 VMs. More than 65 services are always free, such as 1 million Azure Functions requests a month. | $300 in credit for 90 days. An Always Free tier with no end date includes one e2-micro VM a month (us-west1, us-central1 or us-east1), 5 GB-months of Cloud Storage in US regions, and 2,500 Cloud Build minutes a month. |
| One difference | The free plan is credit-based and closes after 6 months. A paid plan keeps the always-free limits. | It has the shortest trial (30 days), but a separate list of services stays free for 12 months. | It has the largest trial credit, and its Always Free VM and storage are limited to specific US regions. |

Sources:

- AWS Free Tier: https://aws.amazon.com/free/
- Azure free services: https://azure.microsoft.com/en-us/pricing/free-services
- Google Cloud Free Program: https://cloud.google.com/free/docs/free-cloud-features

## Learning Notes

AWS, Azure and Google Cloud provide similar
cloud computing capabilities.
However, their service names, interfaces
and implementations are different.
Understanding cloud concepts makes it easier
to work with multiple cloud providers.

The free offers differ too. AWS and Google Cloud lead with credits
that expire. Azure combines a short credit with 12 months of free
services. All three keep a set of always-free services with monthly
limits. None of the offers means "free forever", so a budget alert is
the first thing to set up on any new account.
