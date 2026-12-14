# Day 1 Assignment

## Cloud Service Model & Responsibility Map

**Student Name:** Alexey Raykhman

**Course:** Cloud DevOps & Platform Engineering

---

## Task 1: Identify Cloud Service Models

These are three services I use regularly, classified from my point of view as a user.

| Application | Service Model | Why? |
|---|---|---|
| GitHub | SaaS | I use a finished application in the browser to host code and review changes. GitHub runs the servers, storage and software. |
| AWS Elastic Beanstalk | PaaS | I upload my application code, and AWS provides and manages the servers, runtime, load balancer and scaling. I manage only the code and its settings. |
| Amazon EC2 | IaaS | I get a virtual machine. I choose and patch the operating system, install the runtime and run the application myself. AWS manages only the hardware, network and virtualization. |

## Task 2: Shared Responsibility Model

**Selected Service:** GitHub (SaaS)

### Provider Responsibilities

1. Run and secure the data centers, servers, storage and network that GitHub runs on.
2. Keep the GitHub application patched and available, and back up the data stored in it.
3. Offer security features such as two-factor authentication, secret scanning and audit logs.

### Customer Responsibilities

1. Protect my account with a strong password and two-factor authentication.
2. Control who has access to my repositories, and choose whether each repository is public or private.
3. Never commit passwords, tokens or personal data, because anything I push to a public repository can be copied.

Using SaaS does not remove my responsibility. The provider secures the service, and I secure my account and my data.

## Task 3: Explain DevOps

DevOps is a way of working in which the people who build software and the people who run it share
responsibility for it from the first commit to production. **Culture** is the base: developers and
operations work as one team, own failures together, and learn from them without blaming people.
**Automation** turns repeated manual steps such as building, testing and deploying into pipelines
that run the same way on every commit. **Measurement** shows whether this works: deployment
frequency, lead time, change failure rate and time to restore service tell the team where to improve.
Through **Sharing**, the team writes down and passes on what it learns, so problems are not solved twice.

## Task 4: My Learning Outcomes

1. **What did you learn about cloud computing?**
   With cloud computing, I rent computing resources on demand and pay only for what I use, instead of buying
   and running my own hardware. AWS, Azure and Google Cloud offer the same basic building blocks
   (virtual machines, storage, CI/CD, containers, monitoring and serverless) under different names.
   Their free offers are limited in time or amount, so costs still need watching.

2. **What is the difference between IaaS, PaaS and SaaS?**
   The difference is how much of the stack the provider manages.
   - With IaaS (for example EC2), the provider runs the hardware and virtualization, and I manage the operating system, runtime, application and data.
   - With PaaS (for example Elastic Beanstalk or Azure App Service), the provider also manages the operating system and runtime, and I manage only my code and data.
   - With SaaS (for example Gmail or GitHub), the provider runs the whole application, and I manage only my account, my access settings and my data.

3. **Why is version control important?**
   Every change is recorded with who made it, when and why. Teams can review changes, work in parallel
   and find the commit that broke something. They can also go back to a working version. CI/CD
   pipelines also start from commits, so version control is the starting point of automation.

4. **What is the purpose of GitHub?**
   GitHub hosts Git repositories online. It adds collaboration on top of Git: pull requests and code
   review, issues, and GitHub Actions for CI/CD. It also gives each project a public or private home
   that a team can share.

## Conclusion

I have completed the Day 1 Cloud DevOps assignment.
