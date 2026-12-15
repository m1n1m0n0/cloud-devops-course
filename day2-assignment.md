# Day 2 Assignment: Annotate Your Pipeline

**Student Name:** Alexey
**Course:** Cloud DevOps & Platform Engineering
**Date:** December 15, 2026
**Lab:** Build Your First CI/CD Pipeline Using GitHub Actions

## Contents

1. [Lab evidence](#lab-evidence)
2. [Task 1: Explain the YAML](#task-1-explain-the-yaml)
3. [Task 2: Draw the CI pipeline](#task-2-draw-the-ci-pipeline)
4. [Student observations](#student-observations)
5. [Breaking and fixing the build](#breaking-and-fixing-the-build)
6. [Troubleshooting experiments](#troubleshooting-experiments)
7. [Extended challenges](#extended-challenges)
8. [Task 3: Cloud CI/CD comparison](#task-3-cloud-cicd-comparison)
9. [Task 4: Scenario-based question](#task-4-scenario-based-question)
10. [Task 5: Reflection](#task-5-reflection)
11. [What I learned](#what-i-learned)

---

## Lab evidence

| Item | Link |
| --- | --- |
| Repository | [m1n1m0n0/cloud-devops-course](https://github.com/m1n1m0n0/cloud-devops-course) |
| Application | [app.py](app.py) |
| Unit tests | [test_app.py](test_app.py) |
| Workflow | [.github/workflows/ci.yml](.github/workflows/ci.yml) |
| Merged pull request | [PR #2: break-it into main](https://github.com/m1n1m0n0/cloud-devops-course/pull/2) |

Every CI run from the core lab, in order:

| Run | Trigger | Commit | Result | What it shows |
| --- | --- | --- | --- | --- |
| [CI #1](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/49634163643) | push to `main` | `dfaf83b` Add GitHub Actions CI pipeline | ✅ success | First pipeline run, 2 tests OK |
| [CI #2](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/49634467481) | pull request #2 | `f145e6c` Update app.py (the bug) | ❌ failure | `AssertionError: -1 != 5` |
| [CI #3](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/49634869564) | pull request #2 | `3a3d1a5` Fix addition function | ✅ success | Fix verified, 2 tests OK |
| [CI #4](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/49635689977) | push to `main` | `286c82a` Merge pull request #2 | ✅ success | `main` is green after the merge |

### Screenshot: successful CI execution (CI #1)

![CI #1 on main succeeded: test_add ok, test_greet ok, Ran 2 tests, OK](docs/images/day2/ci-success-main.png)

### Screenshot: failed CI execution (CI #2)

![CI #2 failed: test_add FAIL, AssertionError -1 != 5, exit code 1](docs/images/day2/ci-failed-pr2.png)

### Screenshot: corrected CI execution (CI #3)

![CI #3 succeeded: test_add ok, test_greet ok, Ran 2 tests, OK](docs/images/day2/ci-fixed-pr2.webp)

### Screenshot: merged pull request

![PR #2 merged into main in commit 286c82a](docs/images/day2/pr2-merged.webp)

---

## Task 1: Explain the YAML

My final `ci.yml`, including the manual trigger and the `build` job from the extended challenges:

```yaml
name: CI

on:
  push:
    branches: [ main ]
  pull_request:
  workflow_dispatch:

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
      - name: Run unit tests
        run: python -m unittest -v

  build:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - name: Build message
        run: echo "Application build successful"
```

### The required elements, in my own words

| Element | My explanation |
| --- | --- |
| `name` | The label of the workflow. "CI" is what I see in the Actions tab and next to the check on a pull request. Without it, GitHub shows the file path instead. |
| `on` | The list of events that start the workflow. Mine reacts to three: a push to `main`, any pull request event, and a manual button click (`workflow_dispatch`). If nothing in `on` matches, the workflow never runs. |
| `jobs` | The work to do, split into named jobs. Each job gets its own fresh machine. Jobs run in parallel by default; `needs` makes one wait for another. |
| `runs-on` | Which machine a job runs on. `ubuntu-latest` is a GitHub-hosted Linux virtual machine that is created for the job and thrown away after it. In my runs, `ubuntu-latest` meant the `ubuntu-26.04` runner image. |
| `uses: actions/checkout` | Runs a ready-made action that copies my repository's code onto the runner. The runner starts empty, so without this step there is no `app.py` or `test_app.py` to test. |
| `run` | Runs a shell command on the runner. `python -m unittest -v` finds files named `test*.py`, runs every `test_` method, and prints each result. If the command exits with a non-zero code, the step and the job fail. |

### Other elements in the file

| Element | What it does |
| --- | --- |
| `branches: [ main ]` | Limits the push trigger to `main`. Pushes to other branches do not start CI on their own; they are tested through their pull request. |
| `pull_request:` | Runs CI when a pull request is opened or gets new commits. This is the trigger that caught my bug before it reached `main`. |
| `workflow_dispatch:` | Adds a **Run workflow** button in the Actions tab, so I can start CI by hand without pushing anything. |
| `steps` | The ordered list of things a job does. If a step fails, the steps after it are skipped by default. |
| `with` | Inputs for an action. Here it tells `setup-python` which version to install. |
| `python-version: "3.12"` | Quoted on purpose. Unquoted, YAML would read `3.10` as the number `3.1`, so quoting version numbers is a good habit. |
| `needs: test` | Makes `build` wait for `test` and run only if `test` succeeded. |
| `@v5`, `@v6` | The major version of each action. A tag like `v5` can be moved by the action's owner; pinning a full commit SHA is the stricter option (my Docs check workflow uses SHA pins). Newer majors exist (`checkout` and `setup-python` are both at v7), and v5/v6 still work. |

---

## Task 2: Draw the CI pipeline

```mermaid
flowchart TD
    A["Trigger: push to main,<br/>pull request, or manual run"] --> B["GitHub starts a fresh<br/>ubuntu-latest runner"]
    B --> C["actions/checkout@v5<br/>copies the repository"]
    C --> D["actions/setup-python@v6<br/>installs Python 3.12"]
    D --> E["python -m unittest -v<br/>runs every test"]
    E -->|all tests pass| F["Job test: ✅ green"]
    E -->|any test fails| G["Job test: ❌ red<br/>build is skipped"]
    F --> H["Job build runs<br/>(needs: test)"]
    H --> I["Workflow ✅ green check<br/>on the commit or PR"]
```

| Stage | What happens | What I saw in my runs |
| --- | --- | --- |
| 1. Trigger | An event listed under `on` happens. | CI #1 started from my push to `main`; CI #2 and #3 from pull request #2. |
| 2. Runner | GitHub creates a clean virtual machine for the job. | Runner image `ubuntu-26.04`. Each job finished in about 5–9 seconds. |
| 3. Checkout | The code is copied onto the runner. | For pull requests, the runner checks out a temporary **merge commit** of the PR into `main` (for CI #3 it was `8664821…`, not my branch commit `3a3d1a5`). CI tests the code as it would look after merging. |
| 4. Python setup | The requested Python version is installed and put on the PATH. | `Successfully set up CPython (3.12.16)` |
| 5. Test execution | `unittest` discovers `test_app.py` and runs each test method. | 2 tests in the core lab, 5 after the challenges. |
| 6. Final result | Exit code 0 means a green check; anything else means red. | A red run printed `Error: Process completed with exit code 1.` |

---

## Student observations

Answers for Part 4, taken from the logs of CI #1:

| Question | Answer |
| --- | --- |
| What triggered the pipeline? | My push of commit `dfaf83b` ("Add GitHub Actions CI pipeline") to `main`. The run page says "pushed by m1n1m0n0". |
| Which operating system did the runner use? | Ubuntu: the GitHub-hosted runner image `ubuntu-26.04`, selected by `runs-on: ubuntu-latest`. |
| Which Python version was installed? | CPython **3.12.16**: I asked for `"3.12"` and setup-python picked the newest 3.12 patch release. |
| How many tests were executed? | 2 (`test_add` and `test_greet`): "Ran 2 tests … OK". |
| What does the green check indicate? | Every step of every job exited with code 0: the code was checked out, Python was installed, and all tests passed for that exact commit. It does not prove the app has no bugs, only that it passes the tests I wrote. |

One difference from the handout: Python 3.12 prints the full test path, so the real output is `test_add (test_app.TestApp.test_add) ... ok`, not `test_add (test_app.TestApp) ... ok`.

---

## Breaking and fixing the build

### What I did (GitHub Flow)

```mermaid
gitGraph
    commit id: "Add app"
    commit id: "Add unit tests"
    commit id: "Add CI pipeline"
    branch break-it
    commit id: "Update app.py (bug)" type: REVERSE
    commit id: "Fix addition function"
    checkout main
    merge break-it id: "Merge PR #2"
```

1. Created the `break-it` branch with `return a - b` in `add()`.
2. Opened pull request #2. CI #2 ran and failed.
3. Pushed "Fix addition function" to the same branch. CI #3 ran on the same pull request and passed.
4. Merged the pull request. CI #4 ran on `main` and passed.

### The failure, from the CI #2 log

```text
test_add (test_app.TestApp.test_add) ... FAIL
test_greet (test_app.TestApp.test_greet) ... ok

======================================================================
FAIL: test_add (test_app.TestApp.test_add)
----------------------------------------------------------------------
Traceback (most recent call last):
  File "/home/runner/work/cloud-devops-course/cloud-devops-course/test_app.py", line 7, in test_add
    self.assertEqual(add(2, 3), 5)
AssertionError: -1 != 5

----------------------------------------------------------------------
Ran 2 tests in 0.001s

FAILED (failures=1)
Error: Process completed with exit code 1.
```

### Questions from Part 5

| Question | Answer |
| --- | --- |
| Why did the pipeline fail? | `add()` subtracted instead of adding, so the assertion in `test_add` was false. `unittest` exited with code 1, which marks the step, the job and the check as failed. |
| Which test failed? | `test_add`, at line 7 of `test_app.py`. `test_greet` still passed because `greet()` was not changed. |
| What was the expected value? | `5` (the right side of `assertEqual(add(2, 3), 5)`). |
| What was the actual value? | `-1`, because `2 - 3 = -1`. `assertEqual` prints it as `actual != expected`: `-1 != 5`. |
| Why was `main` not affected? | The bug only existed on the `break-it` branch. A pull request is a proposal: nothing reaches `main` until it is merged, and I merged only after the fix turned the check green. |

### Two things I noticed

- **The pull request shows "Files changed 0".** The bug commit and the fix commit cancel each other out, so the final diff of PR #2 is empty, even though the history keeps both commits. The pull request still has value: the red and green runs on it are the record that CI catches a broken `add()`.
- **An AI reviewer also caught it.** GitHub Copilot's automatic review on PR #2 flagged the subtraction as a high-severity issue. A review comment does not block a merge on its own; a failing required check can. Automated tests are the reliable gate, and a reviewer is the second opinion.

---

## Troubleshooting experiments

Part 7 asks for four deliberate mistakes. I reproduced them in a `python:3.12-slim` Docker container. It runs CPython 3.12.16, the same version as the GitHub runner, and the same command as the workflow, `python -m unittest -v`. The `pipeline.txt` case cannot be reproduced locally, because the symptom is that GitHub never starts the workflow at all.

| # | What I changed | What happens | How I identified it | How I fixed it |
| --- | --- | --- | --- | --- |
| 1 | Renamed `.github/workflows/ci.yml` to `pipeline.txt` | No CI run is created and no "CI" check appears on the commit or pull request. There is no error message. | GitHub only reads `.yml` / `.yaml` files inside `.github/workflows/`. The clue is something missing, not something red: the Actions tab has no new run. | Rename it back to `.github/workflows/ci.yml`. |
| 2 | Renamed `test_app.py` to `app_test.py` | `Ran 0 tests` and `NO TESTS RAN`; the step exits with code **5**, so the job fails. | Discovery only loads files that match `test*.py`. "Ran 0 tests" means discovery found nothing, not that the tests passed. | Rename it back to `test_app.py`. |
| 3 | Changed the expected value in `test_add` from `5` to `10` | `AssertionError: 5 != 10`, exit code 1. | Same pattern as the `break-it` bug, but reversed: the actual value `5` is correct and the expectation is wrong. A failing test can be a bug in the test, not in the app. | Restore `self.assertEqual(add(2, 3), 5)`. |
| 4 | Removed the `actions/checkout` step | The runner has no repository files: `Ran 0 tests`, `NO TESTS RAN`, exit code **5**. | Same output as #2. The difference shows in the log: there is no "Run actions/checkout" step, and `ls` would show an empty working directory. | Put `- uses: actions/checkout@v5` back as the first step. |

All four files were restored after testing; the repository contains only the correct versions.

### Corrections to the handout's troubleshooting table

- **Zero tests is a failure, not a pass.** Since Python 3.12, `unittest` exits with code 5 when it runs no tests, so experiments #2 and #4 turn the job red. On Python 3.11 and older the same run would end with exit code 0, and the pipeline would be **green with zero tests**, which is the more dangerous outcome.
- **`ModuleNotFoundError` comes from a different mistake.** It appears when `test_app.py` can be found but `app.py` cannot, for example when `app.py` is moved into a subfolder. `unittest` then reports `ImportError: Failed to import test module: test_app`, caused by `ModuleNotFoundError: No module named 'app'`. A missing checkout does not produce it, because without checkout there is no test file to import from.

---

## Extended challenges

All four challenges are on the `day2-challenges` branch.

### Challenge 1: Multiply

```python
def multiply(a, b):
    return a * b
```

Test: `self.assertEqual(multiply(4, 5), 20)`. Result: 3 tests pass.

### Challenge 2: Divide, with a division-by-zero check

```python
def divide(a, b):
    if b == 0:
        raise ValueError("Cannot divide by zero")
    return a / b
```

```python
def test_divide(self):
    self.assertEqual(divide(10, 4), 2.5)

def test_divide_by_zero(self):
    with self.assertRaises(ValueError) as ctx:
        divide(10, 0)
    self.assertEqual(str(ctx.exception), "Cannot divide by zero")
```

- `10 / 4` was chosen on purpose: the answer `2.5` proves that `/` is true division and not integer division.
- Python would raise `ZeroDivisionError` without the check. Raising `ValueError` with a clear message tells the caller what was wrong with *their input*.
- The second test checks the message as well as the exception type, so a different `ValueError` from somewhere else would not pass by accident.

Result: all **5 tests** pass:

```text
test_add (test_app.TestApp.test_add) ... ok
test_divide (test_app.TestApp.test_divide) ... ok
test_divide_by_zero (test_app.TestApp.test_divide_by_zero) ... ok
test_greet (test_app.TestApp.test_greet) ... ok
test_multiply (test_app.TestApp.test_multiply) ... ok

----------------------------------------------------------------------
Ran 5 tests in 0.001s

OK
```

### Challenge 3: Manual trigger

Adding `workflow_dispatch:` under `on:` puts a **Run workflow** button on the CI page of the Actions tab. It is useful for re-running CI without a new commit, for example to check that a pipeline still passes on a newer runner image.

### Challenge 4: A second job

```mermaid
flowchart LR
    T["Push / Pull request /<br/>Run workflow"] --> J1["Job 1: test<br/>checkout → setup Python → unit tests"]
    J1 -->|"needs: test<br/>(only on success)"| J2["Job 2: build<br/>echo Application build successful"]
    J2 --> OK["✅ Pipeline successful"]
```

`needs: test` turns two parallel jobs into a sequence. If any test fails, `build` is shown as **skipped**, so nothing gets built from broken code. That is the basic rule of a CI/CD pipeline: each stage only runs on top of a green stage before it.

---

## Task 3: Cloud CI/CD comparison

| Purpose | AWS | Azure | Google Cloud | GitHub Actions (this lab) |
| --- | --- | --- | --- | --- |
| Pipeline orchestration | CodePipeline | Azure Pipelines | Cloud Build triggers / Cloud Deploy | A workflow file in `.github/workflows/` |
| Build and test | CodeBuild | Azure Pipelines agents | Cloud Build | Jobs on GitHub-hosted runners (`runs-on`) |
| Deployment | CodeDeploy | Pipelines release stages | Cloud Deploy | A deployment job, usually gated by an environment with required reviewers |

How the providers compare with my workflow:

- **The same idea under different names.** Every row is "something starts the pipeline, a machine builds and tests, then something deploys". My workflow file plays the role of CodePipeline, my `test` job the role of CodeBuild, and a future deploy job would play the role of CodeDeploy.
- **AWS splits the work across separate services**, so a full pipeline means wiring CodePipeline, CodeBuild and CodeDeploy together.
- **Azure Pipelines keeps everything in one service**: the pipeline, its agents (the equivalent of runners) and its release stages.
- **Google Cloud splits build and delivery**: Cloud Build builds and tests on a trigger, and Cloud Deploy promotes releases through targets such as staging and production.
- **Where the code lives matters.** My repository is on GitHub, so GitHub Actions needs no extra connection. All three cloud services can also be triggered from a GitHub repository.

---

## Task 4: Scenario-based question

A hospital scheduling application should use **Continuous Delivery**, not Continuous Deployment. Every change should still pass automated tests and be ready to release at any time. However, a human approval should decide when it goes to production, because a bad release could cause missed or double-booked patient appointments and may need sign-off for compliance. Continuous Deployment, where every green build goes live automatically, suits lower-risk applications better, where a quick rollback is an acceptable answer to a mistake.

---

## Task 5: Reflection

- **What caused my CI pipeline to fail?** On the `break-it` branch I changed `return a + b` to `return a - b`. `add(2, 3)` then returned `-1` instead of `5`, so `test_add` failed and the CI check on pull request #2 turned red.
- **How did I identify the error?** I clicked **Details** next to the failed check, opened the `test` job and expanded **Run unit tests**. The log named the failing test (`test_add`), the file and line (`test_app.py`, line 7), and the values (`AssertionError: -1 != 5`). The second test still passed, which told me the problem was in `add()` only, not in the setup.
- **How did I fix it?** I changed the line back to `return a + b` and committed "Fix addition function" to the same `break-it` branch. The pull request ran CI again on its own; when it was green, I merged it, and the run on `main` was green too.
- **Why should a developer never merge code with failing tests?** `main` is what everybody builds on and what gets deployed. A red check means the code is known to be broken, and merging it passes the bug on to every teammate and possibly to users. It also teaches the team to ignore red checks, and then the pipeline stops protecting anything. The cheapest moment to fix a bug is in the pull request, before it is merged.

---

## What I learned

1. **CI is a contract checked on every change.** I wrote the rule once (`add(2, 3)` must be `5`), and GitHub checked it automatically on every push and pull request.
2. **Read the log from the bottom up.** The useful lines were the last ones: the assertion, the test name and the exit code.
3. **Pull requests test the merge, not just the branch.** CI ran on a temporary merge commit, so it showed what `main` would become.
4. **Zero tests should never look green.** Python 3.12's exit code 5 protects against a misnamed test file or a missing checkout. On older versions I would need to check the test count myself.
5. **A test can be wrong too.** Experiment #3 failed with the correct app code, so before "fixing" the app it is worth asking whether the expectation is right.
6. **Keep secrets out of the repository.** This repository is public, so the workflow uses no tokens or passwords. If it ever needs one, it belongs in GitHub encrypted secrets, not in the YAML.
