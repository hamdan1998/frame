## Summary

Describe what this pull request changes and why.

Closes #(issue)

## Type of Change

- [ ] Bug fix (non-breaking change that fixes an issue)
- [ ] New feature (non-breaking change that adds functionality)
- [ ] Localization / RTL improvement
- [ ] Documentation / build tooling
- [ ] Refactor / performance polish

## Verification Checklist

- [ ] Code compiles cleanly with Swift 6 (`StrictConcurrency`) and zero new warnings
- [ ] Views use `@ViewState` (aliased to `SwiftUI.State`) rather than `@State` for Apple Command Line Tools compatibility
- [ ] All new or modified user-facing strings are localized via `L10n` across all 8 languages and verified in Arabic RTL
- [ ] Unit tests pass (`swift test`, including `LocalizationTests`)
- [ ] `./scripts/build_app.sh` succeeds and produces a valid signed `dist/Frame.app`
- [ ] No hardcoded personal paths, secrets, or generated build artifacts (`.build/`, `dist/`, `.DS_Store`) are included

## Screenshots (if UI changed)

Attach Light Mode / Dark Mode (or RTL) screenshots when modifying views.
