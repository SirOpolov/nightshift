# Working in Nightshift

Instructions for agents, not a README: keep this file as rules for working on the repo without breaking it. When a change affects it (new files, build, workflow, conventions), update it in the same commit.

iOS 26 SwiftUI shift planner. App code in `Nightshift/`, tests in `NightshiftTests/`, project defined in `project.yml` (XcodeGen, no `.xcodeproj` in git).

## Rules
- The repo is public. Never write private, personal or unreleased information into code, comments, commits, the README or this file.
- In the README and release notes, describe only what the app does today.
- `tasks/` and `graphify-out/` are local only, never commit them.
- Stored data must survive every update: keep the keys `theme`, `accent`, `language`, `textSize` and the files `entries.json`, `schichten.json`, `overtime.json` compatible, or migrate them with a tested free function.

## Build and test
- Do not expect a local Swift or Xcode toolchain. GitHub Actions `macos-26` (`.github/workflows/build.yml`) is the only build: it runs `xcodegen generate`, the tests and an unsigned Release build.
- After a push: `gh run list --limit 1`, `gh run watch <id> --exit-status`, on failure `gh run view <id> --log-failed`.

## Where code goes
- Theme, settings sections, language, calendar grid and dates, forms, export and JSON data files come from the `GlassSkeleton` package (`GlassUI`, `GlassCalendar`, `GlassExport`, `GlassStorage`). Use them, never copy their code into the app. Generic changes belong in glass-skeleton, released as a new tag first.
- App specific code stays here: shift types, `Store`, `Stats`, `Backup`, report content, views.

## Conventions
- Pure logic in free functions with tests, thin views.
- Every user facing string through `tr(...)`, keys in English, every key in both `en.lproj` and `de.lproj` `Localizable.strings` (`StringsTests` checks parity).
- Dates from `GlassCalendar` are noon: compare days with `dayKey`, never raw `Date` order against `.now`.

## Releases
- Bump `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` in `project.yml`, update the README if features changed.
- Tag `vX.Y.Z` annotated, `git push origin main vX.Y.Z`. The tag build publishes `Nightshift.ipa` as a GitHub release.
