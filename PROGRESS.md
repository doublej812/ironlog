# Iron Log — progress

Session log, newest first. Each entry records what landed, what's
half-finished, the next task, and gotchas worth knowing.

## 2026-12-01 · Bring the repo back in line with production and redeploy

**Done**
- Found that the app in use is the one at `ironlog.hepp.dev` on tinker01,
  not GitHub Pages. This repo was ~750 lines behind it.
- Cloned this repo into `~/dev/iron-log`.
- `bdd726e` — Replaced `ironlog.html` with the live copy from the box (PR #1).
- `2a6e038` — Converted it to LF line endings; content unchanged (PR #2).
- `c445455` — Added `.gitattributes` (`* text=auto eol=lf`) (PR #3).
- Each landed by fast-forwarding `main`, so all three commits keep their SSH
  signatures. The merged branches are deleted locally and on GitHub.
- Checked `tinker01-stacks`: its copy of the page was already
  byte-identical, so it needed no commit.
- Deployed the repo's `ironlog.html` to the box. The served page, the file on
  disk and the repo copy all have the same checksum
  (`8c0e709f1653258fcef52f922e178c25`). The API health check passed and the
  `ironlog-api` container stayed healthy. The previous page is backed up at
  `~/stacks/caddy/sites/ironlog.index.html.bak-20261201-201528`.
- Scaffolded `CLAUDE.md`, `PLAN.md` and this file.

**Half-finished**
- Nothing in progress. The page still lives in two repos (this one and
  `tinker01-stacks`) with no rule for which one wins.

**Next**
- Decide the single source of truth for the page (Milestone 2 in `PLAN.md`).
  This needs your call; once it's made, scripting the deploy follows from it.

**Gotchas**
- The box copy was dated Jun 13 and its checksum differed from
  `tinker01-stacks` (Jun 3), so it looked like newer, uncommitted work. It
  was the same text with CRLF line endings. Compare with
  `git diff --ignore-cr-at-eol` or `tr -d '\r'` before assuming drift.
- `~/stacks` on tinker01 isn't a git checkout. Edits there go nowhere unless
  someone copies them back to the repos.
- `ironlog.hepp.dev` resolves to a tailnet address. Off the tailnet, nothing
  loads, which looks like an outage but isn't.
- zsh treats `?` as a glob: quote `gh api 'repos/.../git/trees/HEAD?recursive=1'`.
- `grep` here is ugrep, which rejects patterns like `.{0,60}hepp` on this
  file ("exceeds complexity limits"). Use a simpler pattern or `rg`.
- `ls` sometimes printed nothing in the Claude Code sandbox. `git ls-files`
  and `test -e` were reliable.
