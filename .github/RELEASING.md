# Build and release setup

Branch and version-tag builds generate `.release/CHANGELOG.md` before packaging.
The generated file is ignored by Git, used by BigWigs Packager, and saved with
ZIP artifacts. Historical root `CHANGELOG.md` is preserved.

## Player-facing notes

- `feat:` and `feat(scope):` subjects appear under Added.
- `fix:` and `fix(scope):` subjects appear under Fixed.
- `perf:` and `perf(scope):` subjects appear under Improved.
- `(internal)` scopes, other prefixes, merge subjects, and duplicate notes are omitted.
- `!` marks a breaking change. Without matching commits, notes say Maintenance release.

Write subjects for players. Prefixes and scopes are stripped from the notes.
Branch builds include changes since the latest reachable version tag; tag builds
include changes since the previous reachable version tag. Both workflows fetch
full history. Without an earlier version tag, matching full-history commits are used.

## Versions and packages

Keep `## Version: @project-version@` in the addon TOC. Packager replaces the token
in ZIPs. Unpackaged source displays `X-PreviousVersion` followed by `-git`.

ZIP filenames and upload labels use `ElvUI_ToolTipTweaks-{project-version}`.
Version tags accept forms such as `2.3`, `v2.3`, and `2.3-beta.1`.
Pushing a version tag starts publication; branch pushes create development builds.

## Credentials

Uploads use `CF_API_TOKEN` (with `CF_API_KEY` accepted as a fallback) and
`WAGO_API_TOKEN` repository secrets. The release workflow supplies `GITHUB_TOKEN`
to packager as `GH_API_TOKEN` and grants `contents: write` for GitHub Releases.
Project IDs remain in the addon TOC. Never store credentials in source files.

## Local checks

Run `python .github/scripts/test_changelog.py` for isolated Git-history tests.
To preview development notes, create `.release`, then run
`python .github/scripts/changelog.py --output .release/CHANGELOG.md`.
These commands do not package, upload, or send Discord messages.
