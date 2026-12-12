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

## Source fallback maintenance

After successful package publication, a separate job checks out current `main`
and updates only `X-PreviousVersion` in the addon TOC. It commits the change as
`chore(internal)` and uses a normal push. It does not alter the published ZIP,
artifacts, or release notes. The job runs even if a later Discord announcement
fails, provided packaging succeeded.

Only stable numeric tags, optionally prefixed with `v`, advance the fallback.
Prereleases leave it unchanged. The updater checks the latest reachable stable
tag by Git history so delayed older jobs cannot replace a newer release's value.
Releases not reachable from `main` are skipped. Source-update jobs are serialized.

Repository rules must allow the workflow bot to push this metadata commit to
`main`. If rules or a concurrent push reject it, the job fails visibly; the
published package remains unchanged. After resolving the rejection, rerun only
the source-version job. Do not rerun publication or announcements for this repair.

Run `python .github/scripts/test_update_source_version.py` for isolated tests of
stable updates, stale jobs, branch reachability, prereleases, and TOC preservation.
The updater command is
`python .github/scripts/update_source_version.py --tag TAG`; it edits the local
TOC when eligible but does not commit or push by itself.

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

## Discord announcements

Development notifications use the `DISCORD_COMMITS_WEBHOOK` secret and are skipped
when it is absent. They include all pushed commit details, including internal
commits, and the Repooc Reforged banner after a successful build.

Release announcements use `ANNOUNCER_BOT_TOKEN` and news channel
`1164433316976537620`. The bot needs permission to view the channel, send messages,
embed links, and publish its messages there. The sender posts release notes,
addon-page links, the community banner, and ToolTip Tweaks support:
https://discord.com/channels/1162274244487561216/1266225294315094036.
Missing bot credentials skip the announcement.

Set repository variable `DISCORD_RELEASE_FORMAT` to `embed` (default) or `v2`.
Both formats carry the same release details and crosspost the sent message.
Changing the variable affects future posts. Components V2 still needs a live
end-to-end publishing test; there is no automatic resend in another format.
Long notes are shortened with a link to the full GitHub release.

If posting succeeds but crossposting fails, the sender reports the existing
message ID. Publish that message manually or use
`python .github/scripts/announce_release.py --message-id MESSAGE_ID` with the same
bot/channel environment variables. This retries publication without posting a
duplicate. Rerunning the entire release job can post again.

The optional `DEPLOY_REPOOC_ORG` secret refreshes the community website. A missing
hook skips the refresh; a failed refresh is reported without blocking Discord.

Run `python .github/scripts/test_announce_release.py` for payload and mocked
send/publish checks. For a local payload preview, set `GITHUB_REF_NAME` and
`GITHUB_REPOSITORY`, then run
`python .github/scripts/announce_release.py --dry-run --format embed --changelog .release/CHANGELOG.md`
(or use `--format v2`). Dry runs do not send requests or require a bot token.

## Development commit messages

Branch builds use the addon-owned `.github/scripts/announce_commits.py` sender
with the existing `DISCORD_COMMITS_WEBHOOK` secret. These are ordinary webhook
messages: they are never published or crossposted and need no announcement bot.
Release publishing remains controlled by the separate release workflow.

`DISCORD_COMMITS_FORMAT` is a repository variable: `v2` (default) or `embed`.
Components V2 uses a branded container with addon/branch information, linked
commit titles, authors, short body excerpts, compare/build links, and a community
banner on the final part. Both formats use the same commit groups. All pushed
commit entries are included, including internal commits; long text is shortened
with links to full commits. The sender splits at five commits or the text budget,
whichever comes first, so large pushes do not exceed Discord's message limits.

HTTP failures fail the notification step. Rate-limit responses receive bounded
retries using Discord's retry delay; uncertain sends are not automatically retried.
Successful message IDs appear in logs and the Actions step summary. After a
partial failure, inspect Discord and resume using the original push event and
`--start-part N` from the error. Rerunning the whole job can duplicate earlier parts.
No automatic format fallback resends an uncertain message.

Run `python .github/scripts/test_announce_commits.py` for offline payload and
mocked-delivery tests. To preview payload JSON without secrets or network calls:

```sh
python .github/scripts/announce_commits.py --event push-event.json --addon-name "ToolTip Tweaks" --dry-run
```

Add `--format embed` to inspect the alternate layout. Tests and dry runs never
send messages. Live webhook rendering still requires an actual branch build.
