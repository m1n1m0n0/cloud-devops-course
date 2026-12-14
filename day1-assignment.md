# Day 1 Assignment

## Cloud Service Model & Responsibility Map

**Student Name:** Alexey

**Course:** Cloud DevOps & Platform Engineering

---

## Background: the three cloud service models

Every application needs the same layers, from the physical data center up to the data. The service
model decides **where the line falls** between what the provider manages and what I manage.

| Layer | On-premises | IaaS | PaaS | SaaS |
| --- | :---: | :---: | :---: | :---: |
| Data and content | **Me** | **Me** | **Me** | **Me** |
| User accounts and access | **Me** | **Me** | **Me** | **Me** |
| Application code | **Me** | **Me** | **Me** | Provider |
| Runtime and middleware (e.g. Python, Java, web server) | **Me** | **Me** | Provider | Provider |
| Operating system and patches | **Me** | **Me** | Provider | Provider |
| Virtualization | **Me** | Provider | Provider | Provider |
| Servers, storage, networking hardware | **Me** | Provider | Provider | Provider |
| Physical data center (power, cooling, building security) | **Me** | Provider | Provider | Provider |

```mermaid
flowchart LR
    ONP["On-premises<br/>I manage everything"] --> IAAS["IaaS<br/>I manage OS and up<br/>e.g. EC2, Azure VMs"]
    IAAS --> PAAS["PaaS<br/>I manage code and data<br/>e.g. App Service, Elastic Beanstalk"]
    PAAS --> SAAS["SaaS<br/>I manage data and access<br/>e.g. Gmail, GitHub"]
```

**A comparison I find useful ("pizza as a service"):** IaaS is renting a kitchen. I bring the
ingredients and cook. PaaS is a take-and-bake pizza: the hard part is done, and I finish it. SaaS
is eating at the restaurant: I just order.

---

## Task 1: Identify Cloud Service Models

These are applications and services I use regularly, classified **from my point of view as the
user**. I included more than the required three so that every model has at least one example.

| Application | Service Model | Why? |
| --- | --- | --- |
| Gmail | SaaS | A complete email application. I only sign in and use it. Google runs the servers, OS, storage, spam filtering and updates. |
| GitHub | SaaS | I host code, review pull requests and run Actions in a finished web application. I never see or manage GitHub's servers. |
| Google Drive | SaaS | Ready-to-use file storage and sharing. I manage my files and who they are shared with, nothing else. |
| Azure App Service | PaaS | I deploy my web application code, and Azure provides the OS, the runtime (e.g. Python or .NET), patching and scaling. I manage the code and app settings. |
| AWS Elastic Beanstalk | PaaS | I upload an application, and AWS creates and manages the EC2 instances, load balancer and auto scaling for it. I focus on the code. |
| Amazon EC2 | IaaS | I get a virtual machine. I choose the OS image, patch it, install the runtime and deploy the app myself. AWS manages only the hardware, network and hypervisor. |
| Google Compute Engine | IaaS | The same model on Google Cloud: a VM where the operating system and everything above it is my job. |

### Why is Gmail SaaS and not IaaS?

I consume the **finished application**. I do not create a server, install an operating system or
deploy any code. If Gmail were IaaS, I would have to rent a VM, install and secure a mail server,
and keep it patched myself. With SaaS, all of that is Google's job, and I manage only my account and
my data.

### How to decide the model quickly

I ask one question: **"What is the lowest layer I am responsible for?"**

- The operating system → **IaaS**
- Only my application code → **PaaS**
- Only my data and my account → **SaaS**

---

## Task 2: Shared Responsibility Model

**Selected Service:** Gmail (SaaS)

### Provider Responsibilities (Google)

1. **Maintain physical data center infrastructure:** buildings, power, cooling, physical access
   control and hardware replacement.
2. **Maintain the underlying service infrastructure:** servers, storage, networking, the operating
   systems and the Gmail application itself, including patching and keeping the service available.
3. **Protect data in storage and in transit:** encrypt mail between data centers and over HTTPS,
   and keep data durable with backups and replication.
4. **Provide security features:** spam and phishing filtering, malware scanning, suspicious sign-in
   detection, and the option of 2-Step Verification.

### Customer Responsibilities (me)

1. **Protect account credentials:** use a strong, unique password and turn on 2-Step Verification.
2. **Configure account access and permissions:** review which third-party apps have access to my
   account, and remove devices and app passwords I no longer use.
3. **Protect the data I send and share:** not email passwords, tokens or personal documents, and
   check recipients before sending.
4. **Recognize phishing:** Google filters most phishing mail, but if I click a link and type my
   password into a fake page, that breach is my responsibility.

### Responsibility map for Gmail

| Area | Google | Me |
| --- | :---: | :---: |
| Data center and hardware | ✔ | |
| Servers, OS and Gmail software | ✔ | |
| Service availability and backups | ✔ | |
| Spam, malware and phishing filters | ✔ | |
| Encryption of the service | ✔ | |
| My password and 2-Step Verification | | ✔ |
| Third-party app access to my account | | ✔ |
| What I send, share and forward | | ✔ |
| Not falling for phishing | | ✔ |

### Key takeaway

**Using SaaS does not remove customer responsibility.** Most real-world SaaS breaches do not come
from the provider's data center. They come from stolen passwords, missing multi-factor authentication
or data shared with the wrong people, and all of those are on the customer side. AWS describes the
same idea as security **"of"** the cloud (the provider) versus security **"in"** the cloud (the
customer).

### The same idea for the other models

| | IaaS (EC2) | PaaS (Azure App Service) | SaaS (Gmail) |
| --- | --- | --- | --- |
| Who patches the OS? | **Me** | Provider | Provider |
| Who secures the application code? | **Me** | **Me** | Provider |
| Who configures network access (firewall, security groups)? | **Me** | **Me** (app access rules) | Provider |
| Who controls user access and data? | **Me** | **Me** | **Me** |

As I move from IaaS to SaaS my share gets smaller, but **identity, access and data are always mine**.

---

## Task 3: Explain DevOps

DevOps is a way of working in which the people who build software and the people who run it in
production work as one team and share responsibility for it from the first commit to the running
service. Its foundation is **Culture**: developers and operations collaborate, own outcomes together,
and treat failures as lessons instead of blaming each other. **Automation** replaces repetitive manual
steps such as building, testing, security scanning and deploying with pipelines that run the same way
on every change, so software is delivered faster and with fewer mistakes. Teams use **Measurement**
to know whether this is working, tracking data such as deployment frequency, lead time for changes,
change failure rate and time to restore service. Through **Lean** work in small batches and **Sharing**
knowledge such as runbooks and post-incident reviews, the team keeps improving continuously.

### CALMS in practice

| Pillar | Meaning | How I see it in real work |
| --- | --- | --- |
| **C** – Culture | Collaboration and shared ownership | Developers join on-call and incident reviews, and operations take part in design reviews. |
| **A** – Automation | Automate repetitive work | A CI/CD pipeline (e.g. GitHub Actions) builds, tests and deploys on every push. Infrastructure is defined as code. |
| **L** – Lean | Small batches, less waste | Small pull requests that are reviewed and merged quickly, instead of one large release every few months. |
| **M** – Measurement | Track performance using data | The four DORA metrics, plus monitoring and alerting on the running application. |
| **S** – Sharing | Share knowledge and lessons | README files, runbooks, blameless post-mortems and shared dashboards. |

### How today's lab maps to the DevOps lifecycle

| Stage | What I did today |
| --- | --- |
| 1. Plan | Planned the repository structure: README, comparison and assignment files |
| 2. Code | Created and edited Markdown files in the repository |
| 3–6. Build, Test, Release, Deploy | Not yet. Day 2 adds a GitHub Actions CI pipeline to this repository. |
| 7. Operate | GitHub hosts and serves the repository |
| 8. Monitor | Commit history shows who changed what, and when |

---

## Task 4: My Learning Outcomes

### 1. What did you learn about cloud computing?

Cloud computing is renting computing resources (servers, storage, databases, networking) **on
demand over the internet** and paying only for what you use, instead of buying and running your own
hardware. Its main benefits are speed (a server in minutes instead of weeks), elasticity (scaling up
and down with demand), and global reach (AWS alone has 40 Regions). AWS, Azure and Google Cloud offer
the same building blocks under different names: for example, EC2, Azure Virtual Machines and Compute
Engine are all virtual machines. I also learned that free tiers are limited by time or amount, so
cost control (budget alerts, deleting unused resources) is part of working in the cloud.

### 2. What is the difference between IaaS, PaaS and SaaS?

The difference is **how much of the stack the provider manages**:

- **IaaS (Infrastructure as a Service):** the provider gives me virtual machines, storage and
  networks. I manage the operating system, runtime, application and data. Examples: Amazon EC2,
  Azure Virtual Machines, Google Compute Engine.
- **PaaS (Platform as a Service):** the provider also manages the OS and runtime. I deploy only my
  code and manage my data. Examples: Azure App Service, AWS Elastic Beanstalk, Google App Engine.
- **SaaS (Software as a Service):** the provider runs the whole application. I just use it and
  manage my account and data. Examples: Gmail, GitHub, Google Drive.

More control means more responsibility. IaaS gives the most control and the most work, and SaaS the least of both.

### 3. Why is version control important?

Version control records **every change** with who made it, when, and why (the commit message).
This makes it possible to:

- **Collaborate:** many developers work on the same code without overwriting each other.
- **Review:** changes are inspected in pull requests before they are merged.
- **Trace problems:** when a deployment breaks, the history shows exactly which change caused it.
- **Recover:** go back to the last working version.
- **Automate:** CI/CD pipelines start from commits, so version control is the trigger for DevOps automation.

I saw this in today's lab: the Commits page shows each change to my README and comparison file, with
the author, the time and the exact lines changed.

### 4. What is the purpose of GitHub?

Git is the version control tool, and **GitHub is a cloud platform that hosts Git repositories** and
adds collaboration around them:

- Public or private repositories that a team can access from anywhere
- Pull requests and code review
- Issues and Projects for planning work
- **GitHub Actions** for CI/CD automation (used in Day 2)
- Security features such as secret scanning and Dependabot alerts

It is also a public portfolio. This `cloud-devops-course` repository will show the work I do in this
course.

---

## Conclusion

I have completed the Day 1 Cloud DevOps assignment.

In this assignment I classified seven real services into IaaS, PaaS and SaaS. I mapped the shared
responsibility for Gmail and compared it with IaaS and PaaS. I explained DevOps using all five CALMS
pillars. The main lesson is that **the cloud moves responsibility; it does not remove it**. Whatever
the service model, my identity, my access settings and my data remain my responsibility.
