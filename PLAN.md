# Iron Log — plan

**Next up:** Land this repo's PR #4 and `tinker01-stacks` PR #1 together, then
run the next real deploy through `./deploy.sh`.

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

- [done] Decide the canonical home for the page: this repo (see Decisions)
- [doing] In `tinker01-stacks`, replace `caddy/sites/ironlog/index.html` with a
  README pointing here, and ignore that path so the box's copy can't be
  committed there (`tinker01-stacks` PR #1, open)
- [doing] Script the deploy: `deploy.sh` does backup, upload, swap into place
  and checksum checks. `--check` is verified against production; the upload
  path hasn't run for real yet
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
  750 lines. *(Superseded by the next entry once the copies matched.)*
- **2026-12-01** — This repo is the single source of truth for the page. The
  copies on tinker01 and in `tinker01-stacks` are deploy targets, never edited
  directly. *Reason:* the page's history and the planning files live here;
  `tinker01-stacks` stays infrastructure config. Rebuilding the box needs both
  repos, and `deploy.sh` covers the page.
