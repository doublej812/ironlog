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

`ironlog.html` in this repo is the source of truth. Change it here, then
deploy. The other copies are deploy targets and are never edited directly:

- `~/stacks/caddy/sites/ironlog/index.html` on tinker01. `~/stacks` is
  **not** a git checkout, so edits made there are recorded nowhere.
- `caddy/sites/ironlog/index.html` in `doublej812/tinker01-stacks`, until
  `tinker01-stacks` PR #1 replaces it with a pointer here. Until that lands,
  keep it identical after each deploy.

## Testing

Open `ironlog.html` in a browser. Sync only works on the tailnet.

## Deploying to tinker01

```bash
./deploy.sh --check   # read-only: is the served page the repo's page?
./deploy.sh           # deploy the committed ironlog.html
```

The script refuses uncommitted or CRLF content, and does nothing if the page
is already live. It backs up the live page next to the served folder, uploads
the new one, moves it into place in one step so a half-written file is never
served, then checks the file on disk and the served page against the repo. On
a mismatch it prints the rollback command. Caddy serves straight from disk, so
no restart is needed. Needs the tailnet and `ssh tinker01`.

## Conventions

- LF line endings, enforced by `.gitattributes`.
- Commits are SSH-signed. Land changes on a branch with a PR, then
  fast-forward `main` locally and push, so history stays linear and signed.
  GitHub's merge button would replace the signature.
- Commit subjects are imperative ("Add X").

## Never

- Never commit secrets, passwords, keys or IP addresses. **This repo is public.**
- Never edit the page on the box or in `tinker01-stacks`. Change
  `ironlog.html` here and deploy it.
- Never put backups inside `sites/ironlog/`, because Caddy serves that folder.
- Never commit CRLF line endings.
