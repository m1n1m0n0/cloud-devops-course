# Cloud DevOps Course

[![CI](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/ci.yml/badge.svg)](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/ci.yml)
[![Docs check](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/docs-check.yml/badge.svg)](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/docs-check.yml)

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
