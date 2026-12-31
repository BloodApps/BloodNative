# Branch rules

`main.json` is a GitHub ruleset for the default branch. GitHub does not apply it by itself.

## Import

The CI workflow (`.github/workflows/ci.yml`) has to be on `main` first, or the required checks never report. On a free GitHub plan, rulesets only work in public repositories.

Open **Settings > Rules > Rulesets > New ruleset > Import a ruleset** and choose `main.json`.

## What it enforces

- Changes reach `main` only through a pull request, merged by squash. The pull request title should become the commit message. For that, choose **Default to pull request title** for squash merges under **Settings > General > Pull Requests**.
- The CI check `blood` (Linux, Windows; macOS is [left out for now](https://github.com/BloodApps/BloodApps.github.io/issues/44)) must pass, and so must the check for private data (`private-data.yml`).
- Review conversations must be resolved. No approval is required, so a sole maintainer can merge.
- `main` cannot be force pushed or deleted.

Nobody can bypass these rules, administrators included. If a direct push is ever needed, add **Repository admin** to the bypass list first and remove it afterwards.

If a job in `ci.yml` or `private-data.yml` is renamed, update the check names here and in the imported ruleset.
