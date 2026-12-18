# Day 4 Assignment: Troubleshoot, Secure, and Automate Infrastructure as Code

**Student Name:** Alexey
**Course:** Cloud DevOps & Platform Engineering
**Date:** December 17, 2026
**Lab:** Day 4 – Lab 4: Troubleshoot, Secure, and Automate Infrastructure as Code (IaC)

## Contents

1. [Summary](#summary)
2. [Scaling recommendation](#scaling-recommendation)
3. [Troubleshooting log entries](#troubleshooting-log-entries)
4. [Lab evidence](#lab-evidence)
5. [Part A: Troubleshoot the broken CI pipeline](#part-a-troubleshoot-the-broken-ci-pipeline)
6. [Part B: Secure secrets using GitHub](#part-b-secure-secrets-using-github)
7. [Part C: Infrastructure as Code with Terraform](#part-c-infrastructure-as-code-with-terraform)
8. [Terraform state: why every run says "1 to add"](#terraform-state-why-every-run-says-1-to-add)
9. [Extension challenges](#extension-challenges)
10. [Improvements beyond the handout](#improvements-beyond-the-handout)
11. [Assessment questions](#assessment-questions)
12. [Deliverables checklist](#deliverables-checklist)
13. [What I learned](#what-i-learned)

---

## Summary

- **Daily assignment:** the [scaling recommendation](#scaling-recommendation) (horizontal, min 2,
  max 12, 3 AZs, Amazon EC2 Auto Scaling) and the four
  [troubleshooting log entries](#troubleshooting-log-entries) come first. The full Lab 4 write-up
  follows.
- **Part A:** I pushed the deliberately broken `Broken CI` workflow and fixed its four bugs one
  commit at a time, running the workflow after every fix. That gave 6 runs: an invalid-file
  failure, a job stuck in the queue, two identical import errors, an isolation run on a side
  branch, and the final green run. Everything is recorded in
  [troubleshooting-log.md](troubleshooting-log.md).
- **Part B:** I stored the fake practice key as the repository secret `DEMO_API_KEY`. Every
  IaC run prints only `Secret length is 16 characters`, and GitHub masks the value as `***`.
- **Part C:** [infra/main.tf](infra/main.tf) and [.github/workflows/iac.yml](.github/workflows/iac.yml)
  run `fmt → init → validate → plan → apply` on every change. 7 IaC Check runs, all green.
- **Extensions:** all 4 challenges are done, each with its own run. I also fixed a bug that
  Challenge 1 would cause in the handout's workflow, removed a Node.js 20 deprecation
  warning, and made `apply` use the saved plan.

## Scaling recommendation

**Scenario:** a community college registration site normally gets 100 requests/second and 1,200
at enrollment opening. One instance handles 200 requests/second.

**Recommendation: scale horizontally**, with identical instances behind a load balancer. The peak
is 12 times normal traffic. A single bigger machine would have a size ceiling, usually needs a
restart to resize, and would still be a single point of failure on the busiest day. For this to
work the app must be stateless, so sessions and registrations live in a shared store or database.

| Question | Calculation | Answer |
| --- | --- | --- |
| Bare minimum, normal | 100 ÷ 200 = 0.5, round up | 1 instance |
| Bare minimum, peak | 1,200 ÷ 200 | 6 instances, all at 100% |
| Planned load per instance | 70% of 200, to leave headroom | 140 requests/second |
| Instances at peak | 1,200 ÷ 140 = 8.6, round up | **9 instances** (about 67% busy) |
| One AZ lost at peak | 9 − 3 = 6 left; 6 × 200 = 1,200 | Still carries the peak, with no spare |

- **Autoscaling min 2, max 12.** One instance could carry normal traffic, but a minimum of 2 keeps
  the site up if one fails. The maximum of 12 handles 12 × 140 = 1,680 requests/second,
  40% above the forecast, and also caps the bill.
- **Availability zones: 3.** Two is the minimum for high availability, but with 2 AZs I would need
  12 instances at peak to keep 6 after losing one. With 3 AZs, 9 are enough.
- **Service: Amazon EC2 Auto Scaling (AWS)**, with an Application Load Balancer. A
  [target tracking policy](https://docs.aws.amazon.com/autoscaling/ec2/userguide/as-scaling-target-tracking.html)
  on `ALBRequestCountPerTarget` holds 140 requests/second, entered as 8,400 because the metric counts
  per minute.
- **Opening time is known, so do not wait for the metric.** New instances need time to start. A
  [scheduled action](https://docs.aws.amazon.com/autoscaling/ec2/userguide/ec2-auto-scaling-scheduled-scaling.html)
  raises the minimum to 9 before enrollment opens.
- **Cost-control action: a second scheduled action lowers the minimum back to 2** after the rush, so
  autoscaling can remove idle instances. If the rush lasts one day, that week costs
  (9 × 24) + (2 × 144) = 504 instance-hours, instead of 9 × 168 = 1,512 for running 9 all week:
  about 67% less.

The 70% target and the one-day rush are my assumptions. I would load test before enrollment to
check the 200 requests/second figure, and make sure the database can handle the peak too, because
adding web instances does not scale the database.

---

## Troubleshooting log entries

These are the four entries from [troubleshooting-log.md](troubleshooting-log.md). The run numbers
are linked in [Broken CI runs](#broken-ci-runs-part-a).

### Issue 1 - YAML Indentation

- **Symptom:** The push created a failed run named after the file path
  (`.github/workflows/broken.yml`) instead of "Broken CI", with no jobs and the annotation
  `Invalid workflow file: .github/workflows/broken.yml#L6 - You have an error in your yaml syntax on line 6`.
  Starting it manually was refused: `gh workflow run broken.yml` returned
  `HTTP 422: Workflow does not have 'workflow_dispatch' trigger`.
- **Root Cause:** `- name: Say done` was indented with 5 spaces instead of 6, so it was not a
  valid item of the `steps:` list. The parser could not read the file at all, so GitHub could
  not even see the workflow's name or its `workflow_dispatch` trigger.
- **Fix:** Indented `- name: Say done` to line up with `- name: Run tests` (`e98867e`).
- **Verification:** The workflow appeared as "Broken CI" and could be run manually (run #2).

### Issue 2 - Runner Configuration

- **Symptom:** Run #2 started but its `test` job stayed **Queued** with no logs at all.
  After about 3 minutes nothing had changed, so I cancelled it.
- **Root Cause:** `runs-on: ubuntu-lastest` is a typo. No GitHub-hosted or self-hosted runner has
  that label, so GitHub keeps waiting for a matching runner instead of failing the job
  (a job can wait in the queue for up to 24 hours before GitHub cancels it, see
  [Actions limits](https://docs.github.com/en/actions/reference/limits)).
- **Fix:** Changed `ubuntu-lastest` to `ubuntu-latest` (`a5e0a41`).
- **Verification:** Run #3 was picked up immediately and `Set up job` and `setup-python` succeeded.

### Issue 3 - Missing Checkout

- **Symptom:** Run #3 failed in `Run tests`:

  ```text
  ERROR: test_ap (unittest.loader._FailedTest.test_ap)
  ImportError: Failed to import test module: test_ap
  ModuleNotFoundError: No module named 'test_ap'
  ```

- **Root Cause:** There was no `actions/checkout` step, so the runner's workspace was empty and
  none of the repository files (`app.py`, `test_app.py`) existed on the runner.
- **Fix:** Added `- uses: actions/checkout@v5` as the first step (`f9d95ca`).
- **Verification:** Run #4 shows `Run actions/checkout@v5` succeeding, **but the error message did not
  change**, because Issue 4 produces exactly the same error. To prove the checkout problem on its
  own, I ran the workflow on a separate branch `lab4-isolate-checkout` with only the filename
  corrected and no checkout (run #5). It still failed with `No module named 'test_app'`,
  so the correct filename alone is not enough: checkout really was missing.

### Issue 4 - Incorrect Test Filename

- **Symptom:** Run #4 still failed with `ModuleNotFoundError: No module named 'test_ap'`
  even though checkout now worked.
- **Root Cause:** The command used `test_ap.py`, but the file in the repository is `test_app.py`.
  `unittest` tried to import a module called `test_ap`, which does not exist.
- **Fix:** Changed the command to `python -m unittest test_app.py` (`007720b`).
- **Verification:** Run #6 succeeded: `Ran 5 tests in 0.001s`, `OK`, then `done`.

---

## Lab evidence

| Item | Link |
| --- | --- |
| Broken CI workflow | [.github/workflows/broken.yml](.github/workflows/broken.yml) |
| Troubleshooting log | [troubleshooting-log.md](troubleshooting-log.md) |
| Terraform configuration | [infra/main.tf](infra/main.tf) |
| Provider lock file | [infra/.terraform.lock.hcl](infra/.terraform.lock.hcl) |
| IaC workflow | [.github/workflows/iac.yml](.github/workflows/iac.yml) |
| All IaC Check runs | [Actions → IaC Check](https://github.com/m1n1m0n0/cloud-devops-course/actions/workflows/iac.yml) |

### Broken CI runs (Part A)

| Run | Commit | Change | Result |
| --- | --- | --- | --- |
| [#1](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50119494309) | `3d60543` | Add deliberately broken CI workflow | ❌ Invalid workflow file (line 6) |
| [#2](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50119879238) | `e98867e` | Fix YAML indentation | ⏸️ Queued, no runner; cancelled after ~3 min |
| [#3](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50120596368) | `a5e0a41` | Fix GitHub Actions runner | ❌ `No module named 'test_ap'` |
| [#4](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50120989475) | `f9d95ca` | Add missing checkout action | ❌ Same error as #3 |
| [#5](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50121006179) | `2390f6d` | Isolation branch: filename fixed, no checkout | ❌ `No module named 'test_app'` |
| [#6](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50121434931) | `007720b` | Fix Python test filename | ✅ `Ran 5 tests … OK`, `done` |

### IaC Check runs (Parts B and C, challenges)

| Run | Commit | Change | Plan | Generated file | Secret step |
| --- | --- | --- | --- | --- | --- |
| [#1](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50122615904) | `88b2276` | Add automated Terraform CI pipeline | 1 to add | `environment=dev`, `replicas=2` | length 16 |
| [#2](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50122648508) | `ceeeb4f` | Increase application replicas to 3 | 1 to add | `replicas=3` | length 16 |
| [#3](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50123540228) | `52faa7e` | Upgrade setup-terraform to v4, pin Terraform 1.17.3 | 1 to add | `replicas=3` | length 16 |
| [#4](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50123681802) | `0aeafa7` | Apply the saved plan | 1 to add, `Saved the plan to: tfplan` | `replicas=3` | length 16 |
| [#5](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50123830288) | `1f1ce8d` | Challenge 1: staging | 1 to add | `environment=staging` | length 16 |
| [#6](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50123975589) | `89ae7e8` | Challenge 2: replicas 5 | 1 to add | `replicas=5` | length 16 |
| [#7](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50124116970) | `d842462` | Challenge 3: application_name | 1 to add | `application_name=student-app` | length 16 |

The regular [CI](.github/workflows/ci.yml) and [Docs check](.github/workflows/docs-check.yml)
workflows also ran on every push to `main` during this lab and stayed green.

![IaC Check run history: 7 green runs from "Add automated Terraform CI pipeline" to "Challenge 3: add application_name variable"](docs/images/day4/lab4-c2-iac-run-history.png)

---

## Part A: Troubleshoot the broken CI pipeline

The full symptom, root cause, fix and verification for each bug are in
[Troubleshooting log entries](#troubleshooting-log-entries). Here is how the six-step method played out.

| Step | What I did |
| --- | --- |
| 1. Identify | Workflow `broken.yml`, job `test`. Symptom changed after each fix: invalid file → queued → import error. |
| 2. Reproduce | Ran the workflow after every commit (`gh workflow run broken.yml`). Runs #3 and #4 hitting the identical error confirmed it was repeatable, not a flaky runner. |
| 3. Read logs | Bugs 1 and 2 leave **no step logs**: the evidence is the run annotation and the job status. Bugs 3 and 4 show the first useful line `ModuleNotFoundError`. |
| 4. Isolate | One fix per commit. Because bugs 3 and 4 give the same error, I added a side branch with only the filename fixed (run #5) to prove the checkout bug on its own. |
| 5. Fix | Smallest change each time: one indent, one label, one step, one filename. |
| 6. Verify and document | Run #6 green, then [troubleshooting-log.md](troubleshooting-log.md). |

### Run #1: the file itself is invalid

`- name: Say done` was indented with 5 spaces instead of 6. GitHub could not parse the file,
so the run is named after the file path, has no jobs, and the workflow could not be started
manually (`gh workflow run` answered `HTTP 422: Workflow does not have 'workflow_dispatch' trigger`).

![Run #1 failed: Invalid workflow file .github/workflows/broken.yml#L6](docs/images/day4/lab4-a1-invalid-yaml.png)

### Run #2: waiting for a runner that does not exist

With the YAML fixed, `runs-on: ubuntu-lastest` matches no runner, so the job never starts and
never fails on its own. It just stays queued.

![Run #2 status Queued, job test never started](docs/images/day4/lab4-a2-waiting-runner.png)

### Runs #3 and #4: one error message, two causes

```text
ERROR: test_ap (unittest.loader._FailedTest.test_ap)
ImportError: Failed to import test module: test_ap
ModuleNotFoundError: No module named 'test_ap'
Ran 1 test in 0.001s
FAILED (errors=1)
```

Run #3 (no checkout) and run #4 (checkout added) print exactly this. Adding checkout was
correct, but the symptom did not move, because the filename bug produces the same error.
Run #5 on the branch `lab4-isolate-checkout` fixed only the filename and still failed with
`No module named 'test_app'`, which proves both causes are real.

![Run #3 failed in Run tests with exit code 1](docs/images/day4/lab4-a3-no-checkout.png)

### Run #6: green

![Run #6 succeeded: Broken CI on commit 007720b](docs/images/day4/lab4-a5-green.png)

The final workflow is in [.github/workflows/broken.yml](.github/workflows/broken.yml).

### Catching bugs before pushing

[actionlint](https://github.com/rhysd/actionlint) v1.7.12 run locally on each stage:

| Stage | actionlint |
| --- | --- |
| Original file | `could not parse as YAML: did not find expected key [syntax-check]` |
| Indentation fixed | `label "ubuntu-lastest" is unknown … [runner-label]` |
| Runner fixed, no checkout, wrong filename | no findings |

A linter catches structure (bugs 1 and 2), but not logic (bugs 3 and 4). Those are only found
by running the pipeline, which is why reading run logs is still the core skill.

---

## Part B: Secure secrets using GitHub

I created the repository secret `DEMO_API_KEY` under Settings → Secrets and variables →
Actions. The value is the handout's fake practice key; it is not written anywhere in this
repository. The last step of [iac.yml](.github/workflows/iac.yml) uses it:

```yaml
- name: Use a secret safely
  env:
    DEMO_KEY: ${{ secrets.DEMO_API_KEY }}
  run: echo "Secret length is ${#DEMO_KEY} characters"
```

What the log shows in every IaC run:

```text
env:
  DEMO_KEY: ***
Secret length is 16 characters
```

GitHub replaced the value with `***` in the step's environment listing, and the step prints only
the length. A length of 16 also proves the secret was really set: if it were missing, the
expression would be an empty string and the step would still pass, printing `0 characters`.

### Part B questions

**Why are we using GitHub Secrets?**
To give a workflow a credential without putting the credential in the code. The value is
encrypted at rest, only injected into the runner at run time, and masked in logs. It can be
rotated in one place without a commit.

**Why should passwords not be stored in Git repositories?**
Everyone who can read the repository (in a public repo, everyone) can read the password,
and Git keeps it in history forever: deleting it in a later commit does not remove it from old
commits, forks or clones. Bots scan public GitHub for keys within minutes. A leaked key must
be treated as compromised and rotated.

**What is the difference between a normal environment variable and a GitHub Secret?**
A normal `env:` value is written in the workflow file, so it is visible in the repository and
printed in clear text in the logs. A secret is stored encrypted outside the code, cannot be
read back from the GitHub UI after saving, is not given to workflows triggered from forks, and
is masked as `***` if it appears in the log. Inside the step both end up as ordinary environment
variables, which is why the step itself must still avoid echoing the value.

---

## Part C: Infrastructure as Code with Terraform

### The configuration

[infra/main.tf](infra/main.tf) as it is now, after the challenges. The handout's original had
`environment = "dev"`, `replicas = 2` and no `application_name`; the tables below quote IaC
Check #1, which ran that original version.

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "environment" {
  type    = string
  default = "staging"
}

variable "replicas" {
  type    = number
  default = 5
}

variable "application_name" {
  type    = string
  default = "student-app"
}

resource "local_file" "app_config" {
  filename = "${path.module}/config-${var.environment}.txt"
  content  = "app=my-site\napplication_name=${var.application_name}\nenvironment=${var.environment}\nreplicas=${var.replicas}\n"
}

output "config_file" {
  value = local_file.app_config.filename
}
```

| Block | Meaning |
| --- | --- |
| `terraform { required_providers }` | Uses the `hashicorp/local` provider, any 2.x version from 2.5 (`~> 2.5`). The runner installed **2.9.1**, the version recorded in the lock file. |
| `variable "environment"` / `"replicas"` / `"application_name"` | Typed inputs with defaults. They can be overridden with `-var` or `TF_VAR_*` without editing the file. |
| `resource "local_file" "app_config"` | Type `local_file`, name `app_config`. Desired state: one text file with this name and content. |
| `filename` | `path.module` is the module folder. The workflow runs in `infra`, so run #1's plan shows `./config-dev.txt`. |
| `content` | The variables are interpolated into the text. |
| `output "config_file"` | Printed after apply, run #1: `config_file = "./config-dev.txt"`. |

### The workflow

```mermaid
flowchart LR
    A["git push to main<br/>changes infra/** or iac.yml"] --> B["GitHub Actions<br/>IaC Check"]
    B --> C["checkout"]
    C --> D["setup-terraform v4<br/>Terraform 1.17.3"]
    D --> E["fmt -check"]
    E --> F["init<br/>provider from lock file"]
    F --> G["validate"]
    G --> H["plan -out=tfplan"]
    H --> I["apply tfplan"]
    I --> J["cat config-*.txt"]
    J --> K["secret step<br/>prints length only"]
```

| Step | What I saw in the logs (IaC Check #1, before the challenges) |
| --- | --- |
| Terraform Format | `terraform fmt -check` exits 0: the file is already formatted. |
| Terraform Initialize | `Reusing version 2.9.1 of hashicorp/local from the dependency lock file`, `Installed hashicorp/local v2.9.1 (signed by HashiCorp)`. |
| Terraform Validate | `Success! The configuration is valid.` |
| Terraform Plan | `# local_file.app_config will be created`, `Plan: 1 to add, 0 to change, 0 to destroy.` |
| Terraform Apply | `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`, `config_file = "./config-dev.txt"` |
| Display Generated Configuration | `app=my-site`, `environment=dev`, `replicas=2` (run #1) |
| Use a secret safely | `Secret length is 16 characters` |

![IaC Check #1 succeeded on commit 88b2276, with the Node.js 20 warning that run #3 removed](docs/images/day4/lab4-c1-iac-first-run.png)

The generated file was never written by hand and is never committed (`infra/config-*.txt` is in
[.gitignore](.gitignore)): it exists only because Terraform built it from code.

---

## Terraform state: why every run says "1 to add"

After changing `replicas` from 2 to 3, IaC Check #2 still planned **1 to add**, not a change.
Each workflow run gets a brand-new hosted runner, and the `terraform.tfstate` file written by
the previous run was destroyed with the previous runner. Terraform compares the code with
its state, finds no state, and plans everything as new.

To see what the same change does when state *is* kept, I ran it on my own machine
(Terraform 1.17.1, same `main.tf`):

```text
$ terraform apply -auto-approve          # replicas = 2, state saved locally
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

$ terraform plan                         # nothing changed
Terraform has compared your real infrastructure against your configuration
and found no differences, so no changes are needed.

$ terraform plan -var replicas=3
  # local_file.app_config must be replaced
      ~ content = <<-EOT # forces replacement
          - replicas=2
          + replicas=3
Plan: 1 to add, 0 to change, 1 to destroy.
```

So with state, Terraform knows the file exists and plans a **replacement** (`local_file` cannot
edit a file in place, so any content change destroys and recreates it). Without state, it
cannot know about the old file, so it would "add" a second copy. With real cloud resources
that is how you end up with duplicate servers, or with errors because a name is already taken.

In production, state lives in a shared **remote backend** with locking, for example an S3
bucket (with native S3 locking), an Azure Storage blob, Google Cloud Storage or HCP Terraform.
Every run then reads the same state, and only one run can change it at a time. This lab
deliberately has no backend; its runner-local state must not be copied as a pattern.

---

## Extension challenges

### Challenge 1: environment customization

Changed `environment` to `"staging"` (`1f1ce8d`). The handout's display step
`cat config-dev.txt` would now fail, because Terraform writes `config-staging.txt` instead.
I reproduced that locally before pushing:

```text
$ cat config-dev.txt
cat: config-dev.txt: No such file or directory   (exit 1)
```

So the same commit changes the step to `cat config-*.txt`. IaC Check #5 printed
`environment=staging`. Lesson: a pipeline step that hard-codes an output name breaks as soon
as the input changes. Reading the name from Terraform (`terraform output -raw config_file`)
or using a pattern keeps them in sync.

### Challenge 2: increase replicas

Changed `replicas` from 3 to 5 (`89ae7e8`). IaC Check #6 printed `replicas=5`.

### Challenge 3: add another variable

Added `variable "application_name"` with default `"student-app"` and a new line in `content`
(`d842462`). IaC Check #7 printed:

```text
app=my-site
application_name=student-app
environment=staging
replicas=5
```

### Challenge 4: explain the pipeline

1. **Commit and push.** I change [infra/main.tf](infra/main.tf) and push to `main`.
2. **Trigger.** GitHub sees that the push touched `infra/**` (or the workflow file itself), which
   matches `on.push.paths`, and starts **IaC Check**. Pushes that only change Markdown or Python
   do not start it. It can also be started by hand (`workflow_dispatch`).
3. **Runner.** A fresh `ubuntu-latest` VM is created for the `terraform` job. All `run:` steps
   use `infra` as the working directory.
4. **Checkout.** `actions/checkout` copies the repository onto the runner.
5. **Install.** `hashicorp/setup-terraform@v4` installs Terraform 1.17.3.
6. **fmt -check.** Fails the run if the code is not formatted.
7. **init.** Downloads the `hashicorp/local` provider at the version pinned in
   `.terraform.lock.hcl` and checks its signature.
8. **validate.** Checks syntax, types and references without touching anything.
9. **plan.** Compares code with state (empty on a fresh runner), prints the proposed changes
   and saves them to `tfplan`.
10. **apply.** Executes exactly that saved plan and creates `config-<environment>.txt`.
11. **Display.** Prints the generated file as proof.
12. **Secret.** GitHub injects `DEMO_API_KEY` into one step's environment; the step prints only its
    length and the log masks the value.
13. **Result.** Any failing step stops the job and marks the run red; otherwise the run is green.
    The runner, its files and its state are then deleted.

---

## Improvements beyond the handout

Each one is its own commit and its own green run, so it can be reviewed separately.

| Change | Why |
| --- | --- |
| Commit [infra/.terraform.lock.hcl](infra/.terraform.lock.hcl), generated for `linux_amd64` and `windows_amd64` (`9934201`) | `terraform init` says to commit it. Every run now uses provider 2.9.1 with checked hashes instead of whatever is newest. |
| `.gitignore` for `.terraform/`, `*.tfstate*`, `infra/config-*.txt`, `infra/tfplan` | Running Terraform locally must not commit state (it can contain secrets) or generated files. |
| `hashicorp/setup-terraform@v3` → `@v4` (`52faa7e`) | Runs #1 and #2 warned: *"Node.js 20 is deprecated … hashicorp/setup-terraform@v3"*. v4 runs on Node.js 24; runs #3 to #7 have no annotations. |
| `terraform_version: "1.17.3"` instead of the default `latest` | A new Terraform release can no longer change the pipeline without a commit. |
| `plan -out=tfplan` + `apply tfplan` instead of `apply -auto-approve` (`0aeafa7`) | The handout's apply calculates a new plan. Applying the saved file guarantees that what is applied is exactly what was shown. |
| `cat config-*.txt` (`1f1ce8d`) | Keeps the display step working for any environment (Challenge 1). |

I kept the handout's action versions (`checkout@v5`, `setup-python@v6`) in `broken.yml`,
because Part A is about the four planted bugs, and they produced no warnings.

---

## Assessment questions

**1. What is the purpose of `actions/checkout`?**
It downloads the repository at the commit being built into the runner's workspace. A runner
starts empty; without checkout, steps cannot see `app.py`, `test_app.py` or `main.tf`
(runs #3 and #5).

**2. What happens when the runner label is incorrect?**
The job is queued and waits for a runner with that label. GitHub does not fail it straight
away, because a self-hosted runner with that label could still come online. There are no logs.
The job sits in the queue until it is cancelled, or until GitHub cancels it after
[24 hours](https://docs.github.com/en/actions/reference/limits). Run #2 is an example.

**3. Why is YAML indentation important?**
In YAML, indentation *is* the structure: it decides which list or map a line belongs to. One
space wrong (5 instead of 6) made the whole file unparseable. GitHub then could not read
anything, not even the name or the trigger, so the workflow could not be run at all (run #1).

**4. What is the difference between `terraform plan` and `terraform apply`?**
`plan` is read-only: it compares code, state and real infrastructure and prints what it
*would* do (`Plan: 1 to add, 0 to change, 0 to destroy`). `apply` does it and updates the
state. With `-out=tfplan`, `apply tfplan` performs exactly the reviewed plan.

**5. Why should we use GitHub Secrets?**
To keep credentials out of the code and its history, stored encrypted, injected only at run
time, masked in logs, and changed in one place. See [Part B](#part-b-questions).

**6. How do we access a GitHub Secret inside a workflow?**
With the expression `${{ secrets.NAME }}`, normally mapped to an environment variable for a
single step: `env: DEMO_KEY: ${{ secrets.DEMO_API_KEY }}`. The script then reads `$DEMO_KEY`.

**7. What does `terraform init` do?**
It prepares the working directory: it configures the backend (local here), downloads the
providers in `required_providers` into `.terraform/`, and creates or follows
`.terraform.lock.hcl`. In our runs: `Reusing version 2.9.1 of hashicorp/local from the dependency lock file`.

**8. What is Terraform State?**
The file (`terraform.tfstate`) where Terraform records which real objects it manages and their
attributes, mapping each resource in code (`local_file.app_config`) to the real object. `plan`
compares the code against this record. No state means Terraform believes nothing exists.

**9. Why is remote state important in production?**
Runners and laptops are temporary, and a team has many of them. Remote state keeps one
shared, durable copy, so every run sees what already exists (no duplicates, see the
[state experiment](#terraform-state-why-every-run-says-1-to-add)). Locking stops two applies
from changing it at once, and the backend adds encryption, access control and versioning.

**10. Why should we not print secrets in GitHub Actions logs?**
Logs are read by many people, can be downloaded, and are kept for months. Masking is only a
safety net: it fails if the value is transformed (base64, split, URL-encoded), so a printed
secret can leak. Print facts about it, like the length, never the value.

---

## Deliverables checklist

- [x] Broken CI workflow successfully executed ([run #6](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50121434931))
- [x] All four intentional bugs identified and fixed (one commit and one run each)
- [x] [troubleshooting-log.md](troubleshooting-log.md) created
- [x] `DEMO_API_KEY` configured in GitHub Secrets (length 16 in every IaC run)
- [x] Terraform [main.tf](infra/main.tf) created
- [x] IaC Check workflow created ([iac.yml](.github/workflows/iac.yml))
- [x] Terraform fmt, init, validate, plan, and apply executed
- [x] Generated `config-dev.txt` verified in Actions logs
- [x] Replicas changed from 2 to 3 and workflow rerun ([IaC #2](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50122648508))
- [x] Extension challenges 1 to 4
- [x] Daily assignment: scaling recommendation with calculation, and the four log entries

---

## What I learned

1. **The first useful evidence is not always a log line.** An invalid workflow has only an
   annotation, and a wrong runner label has only a "Queued" status. Knowing where to look is
   half of troubleshooting.
2. **Change one thing at a time, and expect a correct fix not to change the symptom.**
   Adding checkout was right, but the error did not move, because a second bug produced the
   same message. Without isolation (run #5) it would be easy to undo a good fix.
3. **Linters find structure, runs find logic.** actionlint caught bugs 1 and 2 before any push,
   but only real runs exposed bugs 3 and 4.
4. **A secret's job is not finished when it is stored.** The workflow must also avoid printing
   it, and the step should prove the secret is set (length 16, not 0).
5. **Terraform's plan is only as good as its state.** "1 to add" on every run is harmless with a
   local file but would duplicate real servers. Remote state with locking is not optional
   for a team.
6. **Pin what the pipeline depends on.** The provider lock file, a fixed Terraform version and an
   up-to-date setup action turn "works today" into "works the same next month".
