# AGENTS.md

Guidance for AI agents and contributors working in this repository.

## Language

The primary language of this project is **English**. All of the following must be written in English:

- Source code (identifiers, comments, docstrings)
- Documentation (`README.md`, other docs)
- Commit messages
- Pull request titles and descriptions
- Issues and code review comments

Even if a request or discussion happens in another language, the artifacts committed to this repository should be in English.

## Project overview

A macOS extension for previewing configuration files (YAML / JSON / TOML) with Quick Look in Finder. See `README.md` for details.

## Build

The `.xcodeproj` is generated from `project.yml` with XcodeGen.

```sh
make project   # Generate the .xcodeproj from project.yml
make build     # Release build
make clean     # Remove build artifacts
```
