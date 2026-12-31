# Contributing to BloodNative

Thank you for helping. Contributions are released under the [MIT license](LICENSE). The [guidelines for every BloodApps app](https://github.com/BloodApps/BloodApps.github.io/blob/main/GUIDELINES.md) and the [Code of Conduct](https://github.com/BloodApps/BloodRunner/blob/main/CODE_OF_CONDUCT.md) apply.

## In short

1. Open or pick an [issue](https://github.com/BloodApps/BloodNative/issues) first.
2. Make a branch from the current `main`, called `issue-<number>-<short-name>`.
3. Change one thing, and run `./check.sh`.
4. Open a pull request against `main` with `Closes #<number>`.

## Set up

You need:

- Linux or Windows on an x86-64 processor with AVX2, or a Mac with Apple Silicon
- Bash (on Windows: Git Bash) and `curl`
- Clang 16 or newer. Set `BLOOD_CC` if it is not the `clang` on your `PATH`.
- on Windows also `lld-link`, the MSVC C++ Build Tools and the Windows SDK
- Perl, for the Git hooks

Once per clone, install the hooks that look for private data and check commit messages:

```sh
sh .githooks/install.sh
```

You do not need to install Blood. `./setup.sh` downloads the version named in `workspace.blood` into `build/`, checks its checksum and prints its folder. To call `blood` yourself:

```sh
export PATH="$(./setup.sh):$PATH"
```

A new Blood version needs a new `toolchain` in `workspace.blood` and new checksums in `setup.sh`. The release lists them in `SHA256SUMS.txt`.

## Checks

`./check.sh` runs the same checks as CI, which runs it on Linux and Windows (macOS is [left out for now](https://github.com/BloodApps/BloodApps.github.io/issues/44)). It fails if:

- a `.blood` file has an error, defines nothing, or belongs to no package in `workspace.blood`
- a `package.blood` has no `caps`
- `blood lint` reports a warning
- a test fails

Give a package only the rights in `caps` that it needs. Add a test for what you add or fix.

## Commits

Commit messages follow [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/), for example `feat(files): choose a folder`.

Commit with your GitHub noreply address, shown in your [email settings](https://github.com/settings/emails). Never commit private data: names of people, mail addresses, keys or paths of a computer.

## Pull requests

- One topic per pull request. Link the issue with `Closes #<number>`.
- The title has the format of a commit message, because it becomes the commit message on `main`.
- Say what changed, why and how you checked it.
- A change that users notice adds a line to [CHANGELOG.md](CHANGELOG.md) under `Unreleased`.

CI must pass. A pull request is merged only after the maintainer's OK, even when every check is green. After that OK, the maintainer or the agent may squash-merge, once CI is green.
