# Lab 4 - Troubleshooting Log

Workflow: [.github/workflows/broken.yml](.github/workflows/broken.yml) ("Broken CI").
Each fix was pushed to `main` on its own and the workflow was run again, so every
issue below has its own run as evidence. Symptoms are copied from the real run logs.

| Run | Commit | State of the workflow | Result |
| --- | --- | --- | --- |
| [#1](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50119494309) | `3d60543` | All four bugs | ❌ Invalid workflow file |
| [#2](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50119879238) | `e98867e` | Indentation fixed | ⏸️ Queued, no runner, cancelled |
| [#3](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50120596368) | `a5e0a41` | Runner label fixed | ❌ `No module named 'test_ap'` |
| [#4](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50120989475) | `f9d95ca` | Checkout added | ❌ `No module named 'test_ap'` (unchanged) |
| [#5](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50121006179) | `2390f6d` | Isolation test: filename fixed, no checkout | ❌ `No module named 'test_app'` |
| [#6](https://github.com/m1n1m0n0/cloud-devops-course/actions/runs/50121434931) | `007720b` | All four fixed | ✅ `Ran 5 tests … OK`, `done` |

## Issue 1 - YAML Indentation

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

## Issue 2 - Runner Configuration

- **Symptom:** Run #2 started but its `test` job stayed **Queued** with no logs at all.
  After about 3 minutes nothing had changed, so I cancelled it.
- **Root Cause:** `runs-on: ubuntu-lastest` is a typo. No GitHub-hosted or self-hosted runner has
  that label, so GitHub keeps waiting for a matching runner instead of failing the job
  (a job can wait in the queue for up to 24 hours before GitHub cancels it, see
  [Actions limits](https://docs.github.com/en/actions/reference/limits)).
- **Fix:** Changed `ubuntu-lastest` to `ubuntu-latest` (`a5e0a41`).
- **Verification:** Run #3 was picked up immediately and `Set up job` and `setup-python` succeeded.

## Issue 3 - Missing Checkout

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

## Issue 4 - Incorrect Test Filename

- **Symptom:** Run #4 still failed with `ModuleNotFoundError: No module named 'test_ap'`
  even though checkout now worked.
- **Root Cause:** The command used `test_ap.py`, but the file in the repository is `test_app.py`.
  `unittest` tried to import a module called `test_ap`, which does not exist.
- **Fix:** Changed the command to `python -m unittest test_app.py` (`007720b`).
- **Verification:** Run #6 succeeded: `Ran 5 tests in 0.001s`, `OK`, then `done`.

## What the six-step method changed

- **Read logs:** Issues 1 and 2 have no step logs at all. The evidence is the run's annotation
  (Issue 1) and the job's status (Issue 2), not a log line.
- **Isolate:** Issues 3 and 4 give the same error, so a correct fix (checkout) looked like it did
  nothing. Changing one thing per run and testing each cause separately (run #5) is what proved
  both causes.
- **Catch it earlier:** [actionlint](https://github.com/rhysd/actionlint) run locally reports
  Issues 1 and 2 before any push (`could not parse as YAML` and `label "ubuntu-lastest" is unknown`),
  but not Issues 3 and 4, which only show up when the workflow actually runs.
