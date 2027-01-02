# Changelog

All notable changes to BloodNative are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- The packages `sound`, `secrets`, `browser`, `files` and `system`. All but `system` are still empty.
- `system.System.language()` gives the language of the system on Android and iOS, checked in an emulator and a simulator, and on Linux, from `LC_ALL`, `LC_MESSAGES` and `LANG`. An iOS app has to link CoreFoundation. Windows and macOS give an empty string.
- The sources of a website in English and German that says what the packages are for and how far they are. It is not online yet.

### Changed

- The packages are built with Blood 0.0.30 instead of 0.0.28. An app that uses them needs Blood 0.0.30.

[Unreleased]: https://github.com/BloodApps/BloodNative/commits/main
