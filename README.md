# agents_docs_cli

`agents_docs_cli` syncs repository-backed library docs into a local `.docs/`
folder and injects a compact retrieval index into `AGENTS.md` or `CLAUDE.md`.

The project started as an extraction of a project-local Flutter docs script and
is being rebuilt as a standalone Dart CLI with explicit source definitions,
version-aware refs, and repeatable agent-facing docs indexing.

## Status

This repository is early, but already usable for the core sync flow.

Implemented now:
- GitHub-backed file and directory downloads over HTTPS
- local manifest caching in `.docs/.manifest.json`
- stale-file cleanup within selected source subtrees
- compact pipe-delimited index generation
- marker-based patching for `AGENTS.md` / `CLAUDE.md`
- built-in source registry for `riverpod`, `freezed`, `go_router`, `flutter`,
  and `dart`
- exact dependency-version tag-prefix resolution for versioned sources such as
  Riverpod
- fixture-backed and opt-in live tests

Not finished yet:
- `docsmd.yaml` config loading
- `--init`
- alternate patch modes beyond `require-markers`
- custom source definitions from config

## Why this exists

Agent eval results from Vercel showed that passive retrieval context in
`AGENTS.md` can outperform on-demand skill usage for reference material. This
tool is designed to make that workflow repeatable for Flutter and Dart library
docs without scraping live sites.

## Current model

The CLI is repository-first.

- It pulls docs from source repositories, not rendered sites.
- It supports authored docs trees such as `website/docs` or `src/content`.
- It supports standard Dart package-layout docs artifacts.
- `pub.dev` is optional metadata, not a required dependency.

## Local development

Install dependencies:

```bash
dart pub get
```

Run tests:

```bash
dart test
```

Run analyzer:

```bash
dart analyze
```

## Live verification against real docs

The default test suite uses fixtures and stubbed transports only.

To verify against real upstream docs, run the opt-in live suite:

```bash
AGENTS_DOCS_RUN_LIVE_TESTS=1 dart test test/live/live_sync_test.dart
```

If you hit GitHub rate limits, provide a token:

```bash
GITHUB_TOKEN=your_token AGENTS_DOCS_RUN_LIVE_TESTS=1 \
  dart test test/live/live_sync_test.dart
```

Current live coverage includes:
- `flutter/website` on `main`
- `dart-lang/site-www` on `main`
- `rrousselGit/riverpod` via dependency-driven resolution to tag
  `riverpod-v3.0.0`

This keeps the project honest against both multiple source shapes and real
versioned docs.

## TDD workflow

This project is being built test-first.

Rules:
- write one failing test first
- implement the minimum code to pass
- refactor only after green
- keep fixture tests as the default safety net
- keep live upstream verification opt-in

## Planned CLI shape

The target CLI surface is:

```bash
agents_docs_cli --target AGENTS.md --only=flutter
```

Planned follow-up flags include:
- `--config`
- `--init`
- `--patch-mode`
- `--list-sources`
- `--dry-run`

## Repository layout

```text
bin/                    CLI entrypoint
lib/src/cli/            command orchestration
lib/src/fetch/          GitHub transport
lib/src/index/          index generation + patching
lib/src/manifest/       cache manifest behavior
lib/src/project/        local project inspection
lib/src/resolution/     ref resolution
lib/src/sources/        source models + built-ins
test/                   fixture and live tests
```

## Notes

- The default docs directory is `.docs/`.
- The current index format intentionally matches the existing multi-line
  pipe-delimited structure.
- Live-site scraping is out of scope.
