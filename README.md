# quicklook-config

A macOS extension for previewing configuration files with Quick Look (the space bar) in Finder.

Supported formats:

- YAML (`.yml` / `.yaml`)
- JSON (`.json`)
- TOML (`.toml`)

It renders a readable, monospaced preview with syntax highlighting powered by Highlightr.

## Requirements

- macOS 13.0 or later
- Xcode 16 or later
- Swift 5.9

## Build

The `.xcodeproj` is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen). XcodeGen (version 2.45.3) is downloaded automatically into `bin/` by the `Makefile`.

```sh
make project   # Generate the .xcodeproj from project.yml
make build     # Release build
make clean     # Remove build artifacts
```

## Installation

1. Build with `make build`, or download `QuickLookConfig.zip` from GitHub Releases.
2. Launch `QuickLookConfig.app` once. macOS registers the Quick Look extension automatically.
3. Select a YAML / JSON / TOML file in Finder and press the space bar to see the preview.

You can check the registration status with `qlmanage -m plugins`.

## Project structure

| Path | Description |
| --- | --- |
| `QuickLookConfig/` | Host app used to deliver the extension |
| `QuickLookConfigExtension/` | The Quick Look Preview Extension itself |
| `Sources/QuickLookConfigKit/` | Highlight rendering logic (shared between the extension and SwiftPM) |
| `project.yml` | XcodeGen project definition |
| `Package.swift` | SwiftPM definition for the shared logic |
| `Makefile` | Build tasks |

## CI / Release

- **Release** (`.github/workflows/release.yml`): On a `v*` tag push or manual dispatch, it runs a Release build → packages the `.app` into a zip → outputs the SHA256 → creates a GitHub Release automatically.
- **Build** (`.github/workflows/build.yml`): CI that runs a Release build. Its triggers are currently disabled.

## License

This project is licensed under the [MIT License](LICENSE).
