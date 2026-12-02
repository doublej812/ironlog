# Iron Log

Read `PLAN.md` and the top entry of `PROGRESS.md` before doing anything else.
They are the source of truth for what's done and what's next.

## What this is

A single-file workout logging app: `ironlog.html` (HTML, CSS and JS in one
file). No build step, no dependencies, no tests. Data lives in the browser's
localStorage and syncs to a self-hosted API at `https://ironlog.hepp.dev/api/`
using a password the user types in. Nothing secret is embedded in the page.

## Where it runs

- **Production:** `https://ironlog.hepp.dev`, reachable only on the tailnet.
  Caddy on the Hetzner box (`ssh tinker01`) serves
  `~/stacks/caddy/sites/ironlog/index.html` and proxies `/api/*` to the
  `ironlog-api` container.
- **Backend code** is not in this repo. It lives in the private repo
  `doublej812/tinker01-stacks` under `ironlog-api/` (Python, Postgres
  database `ironlog`).
- **GitHub Pages** also publishes this repo's `main` at
  `doublej812.github.io/ironlog/ironlog.html`. Nobody uses it, and its sync
  points at the tailnet API. See `PLAN.md`.

## Copies of the page

The page exists in three places. Keep them identical:

1. `ironlog.html` in this repo
2. `caddy/sites/ironlog/index.html` in `doublej812/tinker01-stacks`
3. `~/stacks/caddy/sites/ironlog/index.html` on tinker01. `~/stacks` is
   **not** a git checkout, so edits made there are recorded nowhere.

## Testing

Open `ironlog.html` in a browser. Sync only works on the tailnet.

## Deploying to tinker01

Back up the current page, upload the new one next to the served folder, then
move it into place in one step so a half-written file is never served.
Caddy serves straight from disk, so no restart is needed.

```bash
scp ironlog.html tinker01:stacks/caddy/sites/.ironlog-index.html.new
ssh tinker01 's=~/stacks/caddy/sites; cp -p $s/ironlog/index.html $s/ironlog.index.html.bak-$(date +%Y%m%d-%H%M%S) && chmod 664 $s/.ironlog-index.html.new && mv $s/.ironlog-index.html.new $s/ironlog/index.html'
```

Verify: `curl -s https://ironlog.hepp.dev/ | md5` must equal `md5 -q ironlog.html`.
Then update the `tinker01-stacks` copy to match.

## Conventions

- LF line endings, enforced by `.gitattributes`.
- Commits are SSH-signed. Land changes on a branch with a PR, then
  fast-forward `main` locally and push, so history stays linear and signed.
  GitHub's merge button would replace the signature.
- Commit subjects are imperative ("Add X").

## Never

- Never commit secrets, passwords, keys or IP addresses. **This repo is public.**
- Never edit the copy on the box without committing it back to the repos.
- Never put backups inside `sites/ironlog/`, because Caddy serves that folder.
- Never commit CRLF line endings.
