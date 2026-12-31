# BloodNative
Blood packages that give BloodApps apps one way to use sound, secret storage, the browser, files and folders on Linux, Windows, macOS, Android and iOS.

It is for people who write apps in [Blood](https://blood-lang.org/) ([source](https://github.com/anomalyco/blood)).

## Status

**Early stage: the packages are still empty.** You cannot do anything with them yet, and there is no release.

| Package | Meant for |
|---|---|
| [`sound`](sound) | sound |
| [`secrets`](secrets) | keeping keys and passwords in the key store of the system |
| [`browser`](browser) | the browser |
| [`files`](files) | files and folders |
| [`system`](system) | questions to the system |

## Systems

The packages are meant for Linux, Windows, macOS, Android and iOS. So far the checks run on Linux and Windows only. macOS is [left out for now](https://github.com/BloodApps/BloodApps.github.io/issues/44), and nothing has been checked on Android or iOS.

## What it cannot do yet

- It cannot play or record sound.
- It cannot store or read secrets.
- It cannot open anything in a browser.
- It cannot choose, read or write files and folders.

## Work on it

```sh
./check.sh
```

This installs the pinned Blood compiler into `build/` and runs all checks. [CONTRIBUTING.md](CONTRIBUTING.md) says what you need and how changes get in.

## License

[MIT](LICENSE)
