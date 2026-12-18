# Cloud DevOps Course

[![CI](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/ci.yml/badge.svg)](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/ci.yml)
[![Deploy](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/deploy.yml/badge.svg)](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/deploy.yml)
[![Docs check](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/docs-check.yml/badge.svg)](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/docs-check.yml)

**Live site:** <https://m1n1m0n0.github.io/cloud-devops-course/>

## How this pipeline works

```mermaid
flowchart LR
    A["Commit to main"] --> B["CI: unit tests"]
    B --> C["Build Docker image"]
    C --> D["Smoke test container"]
    D --> E{"Manual approval"}
    E -- approved --> F["Deploy to GitHub Pages"]
    F --> G["Live website"]
    B -- failed --> X["Stop: live site unchanged"]
    D -- failed --> X
    E -- rejected --> X
```

When I commit a website change to `main`, the [Build and Deploy](.github/workflows/deploy.yml) workflow
first runs the same unit tests as [CI](.github/workflows/ci.yml); in a company this could be AWS CodeBuild,
Azure Pipelines or Google Cloud Build. If the tests pass, it builds a Docker image with Nginx and the
website, which a company would also store in Amazon ECR, Azure Container Registry or Google Artifact
Registry. A smoke test then starts the container and checks that it serves exactly the page in
[site/index.html](site/index.html). Next, the pipeline waits at the `github-pages` environment until a
reviewer approves, like an approval action in AWS CodePipeline, an environment approval in Azure
Pipelines or an approval in Google Cloud Deploy. After approval, the deploy job publishes the website to
GitHub Pages, which could be Amazon S3 with CloudFront, Azure Static Web Apps or Firebase Hosting. If
the tests or the smoke test fail, or the reviewer rejects the release, the live website stays as it was.

## Student Introduction

Name: Alexey

Course: Cloud DevOps & Platform Engineering

## About This Repository

This repository contains my practical exercises,
assignments, and learning activities related to
Cloud Computing, DevOps, and Platform Engineering.

## Learning Goals

- Understand Cloud Computing fundamentals.
- Learn Git and GitHub.
- Understand AWS, Azure, and Google Cloud.
- Learn DevOps and CI/CD.
- Understand Platform Engineering.
- Build practical DevOps projects.

## Learning Journey

Day 1: Cloud DevOps Fundamentals

Day 2: Git and CI/CD

Day 3: Containers and Infrastructure as Code

Day 4: Intermediate DevOps and Platform Engineering

Day 5: Integration and Final Project

## Day 1 Completed

I successfully created my first GitHub repository
and learned about AWS, Azure and Google Cloud.
I also learned how commits and version history work.

## Day 2 Completed

I built my first CI pipeline with GitHub Actions. A small Python app ([app.py](app.py))
is tested by [test_app.py](test_app.py) on every push and pull request
([ci.yml](.github/workflows/ci.yml)). I broke the app on purpose in a pull request,
watched CI turn red, fixed it, and merged only after the check was green again.
Details, run links and screenshots are in [day2-assignment.md](day2-assignment.md).

## Day 3 Completed

Docker and GitHub Actions → GitHub Pages were done in a separate repository,
[cloud-devops-lab3a](https://github.com/m1n1m0n0/cloud-devops-lab3a)
([write-up](https://github.com/m1n1m0n0/cloud-devops-lab3a/blob/main/lab3-assignment.md)).

## Day 4 Completed

[![IaC Check](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/iac.yml/badge.svg)](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/iac.yml)

I fixed a deliberately broken workflow ([broken.yml](.github/workflows/broken.yml)) one bug at a
time and documented each failure in [troubleshooting-log.md](troubleshooting-log.md). I stored a
practice API key as a GitHub secret, and I run Terraform ([infra/main.tf](infra/main.tf)) through
GitHub Actions ([iac.yml](.github/workflows/iac.yml)): fmt, init, validate, plan and apply.
The scaling recommendation, run links, the Terraform state experiment, the challenges and the
assessment answers are in
[day4-assignment.md](day4-assignment.md).

## Day 5 Completed

I added a manual approval gate to the deployment, released version 2.0 of the website through it,
and documented the pipeline with badges, a diagram and an explanation
([above](#how-this-pipeline-works)). Run links, screenshots and the two problems I solved are in
[day5-assignment.md](day5-assignment.md).

## Repository Checks

Every push to `main` and every pull request runs the
[Docs check](.github/workflows/docs-check.yml) workflow in GitHub Actions:

| Job | Tool | What it catches |
| --- | --- | --- |
| Markdown lint | [markdownlint-cli2](https://github.com/DavidAnson/markdownlint-cli2) | Broken tables, missing blank lines, bare URLs, inconsistent headings |
| Link check | [lychee](https://github.com/lycheeverse/lychee) | Dead links to provider pages and broken `#anchor` links in the tables of contents |

The lint rules are in [.markdownlint.jsonc](.markdownlint.jsonc). The same checks can be run
locally with Docker before pushing:

```bash
docker run --rm -v "$PWD:/workdir" davidanson/markdownlint-cli2:v0.24.2 "**/*.md"
docker run --rm -v "$PWD:/input" -w /input lycheeverse/lychee:0.24.2 --include-fragments "./**/*.md"
```
