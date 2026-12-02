# Iron Log — plan

**Next up:** Decide which repo is the single source of truth for the page
(this one or `tinker01-stacks`), then make deploys flow from it.

Statuses: `[todo]` `[doing]` `[done]` `[blocked]`

## Milestone 1 — Repo matches production

- [done] Sync `ironlog.html` with the live tinker01 copy (`bdd726e`, PR #1)
- [done] Normalize `ironlog.html` to LF line endings (`2a6e038`, PR #2)
- [done] Add `.gitattributes` to keep LF (`c445455`, PR #3)
- [done] Deploy the repo version to tinker01; verified the served file
  matches the repo byte for byte
- [done] Confirm `tinker01-stacks` has the same page (byte-identical, no
  change needed)

## Milestone 2 — One source of truth

- [todo] Decide the canonical home for the page: this repo, or
  `tinker01-stacks/caddy/sites/ironlog/index.html`
- [todo] Remove the other copy, or sync it automatically from the canonical one
- [todo] Script the deploy (backup, upload, swap into place, checksum check)
  instead of running the commands in `CLAUDE.md` by hand
- [todo] Decide what to do with the GitHub Pages site: turn it off, or keep it
  as an offline demo (its sync points at the tailnet API)
- [todo] Delete the deploy backup on the box once the new page has proven out:
  `~/stacks/caddy/sites/ironlog.index.html.bak-20261201-201528`

## Decisions

- **2026-12-01** — Land changes on a branch with a PR, then fast-forward
  `main` locally and push. *Reason:* keeps history linear and keeps the SSH
  signatures; GitHub's merge or squash buttons create commits signed by GitHub
  instead.
- **2026-12-01** — Store text files with LF endings, enforced by
  `.gitattributes`. *Reason:* matches `tinker01-stacks`. A CRLF copy from the
  box inflated a diff and made identical files look different.
- **2026-12-01** — Keep the filename `ironlog.html` here, even though it's
  deployed as `index.html`. *Reason:* keeps the file's history and gives
  readable diffs.
- **2026-12-01** — Treat the live tinker01 copy as the version of record.
  *Reason:* it's the one in daily use; this repo had fallen behind by about
  750 lines.
