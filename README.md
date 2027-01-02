# BloodNative
Blood packages that give BloodApps apps one way to use sound, secret storage, the browser, files and folders on Linux, Windows, macOS, Android and iOS.

It is for people who write apps in [Blood](https://blood-lang.org/) ([source](https://github.com/anomalyco/blood)).

## Status

**Early stage: there is one call so far.** `system.System.language()` asks for the language of the system, such as `de-DE`. The other packages are still empty, and there is no release.

| Package | Meant for |
|---|---|
| [`sound`](sound) | sound |
| [`secrets`](secrets) | keeping keys and passwords in the key store of the system |
| [`browser`](browser) | the browser |
| [`files`](files) | files and folders |
| [`system`](system) | questions to the system (so far: its language) |

## Systems

The packages are meant for Linux, Windows, macOS, Android and iOS. `./check.sh` runs on Linux and Windows and tries the language call on Linux. macOS is [left out for now](https://github.com/BloodApps/BloodApps.github.io/issues/44). [Separate jobs](.github/workflows/mobile.yml) try it on phones:

| System | `system.System.language()` |
|---|---|
| Android | reads the language setting correctly in an emulator; not tried on a real device |
| iOS | answers correctly in the Simulator; not tried on a real device. The app has to link CoreFoundation |
| Linux | reads `LC_ALL`, `LC_MESSAGES` and `LANG`, in this order |
| Windows, macOS | not written yet: gives an empty string |

## What it cannot do yet

- It cannot play or record sound.
- It cannot store or read secrets.
- It cannot open anything in a browser.
- It cannot choose, read or write files and folders.
- It cannot tell the language on Windows or macOS.

## Work on it

```sh
./check.sh
```

This installs the pinned Blood compiler into `build/` and runs all checks. [CONTRIBUTING.md](CONTRIBUTING.md) says what you need and how changes get in.

## Website

The page for `bloodnative.bloodapps.org` (English and German) is built from [`site/app.json`](site/app.json) with the [website template of BloodTheme](https://github.com/BloodApps/BloodTheme/tree/main/web), at the commit named in [`site/build.sh`](site/build.sh). It is not online yet.

```sh
sh site/build.sh
python3 -m http.server -d _site
```

Change `site/app.json` together with this README, so that both say the same about what exists.

## License

[MIT](LICENSE)
