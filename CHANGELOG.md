# Changelog

All notable changes to BloodNative are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- The packages `sound`, `secrets`, `browser`, `files` and `system`. All but `system` are still empty.
- `system.System.language()` gives the language of the system on Android and iOS, checked in an emulator and a simulator. An iOS app has to link CoreFoundation. Other systems give an empty string.

[Unreleased]: https://github.com/BloodApps/BloodNative/commits/main
