# Cold-start prompt — implement `svc-static`

Paste the block below into a fresh Claude Code session opened in
`/home/ivan/projects/svc-static`.

---

You're working in `/home/ivan/projects/svc-static` (github `yokeloop/svc-static`) —
a deployment blueprint in a personal catalog of services deployed via Dokploy. It
was just stamped from a generic template and currently holds only the template
skeleton.

**Goal:** turn it into a **minimal static-site blueprint** — serve HTML/CSS/JS/img
via `nginx:alpine`, with the site content **baked into the image from git**,
deployed by Dokploy behind Traefik (HTTPS). It's meant to be **copied per tiny
site**: drop files in `site/`, push, deploy.

**Read first and treat as binding:**
1. `./CLAUDE.md` — hard conventions (no host `ports:`, pin image tags, two-layer
   model, config-as-code via baking, validation). These are constraints.
2. `./docs/PLAN.md` — the exact, file-by-file plan. Implement it as written.

**Do:**
- Implement `docs/PLAN.md` end to end: create `site/` (example page + css/js/svg),
  replace `Dockerfile` (`nginx:1.27-alpine`, `COPY site/`), replace
  `docker-compose.yml` (`build: .`, `expose: "80"`, **no `ports:`**, memory limit,
  healthcheck, `dokploy-network`), delete `.env.example` and `config/`, and update
  `README.md` + the "What this repo is" section of `CLAUDE.md` for the static-site
  case.
- Validate locally (don't deploy): `docker compose config -q`; `docker build`;
  run with a **temporary** `-p 8080:80` and `curl localhost:8080` to confirm it
  serves `index.html` and assets. The `-p` is for the smoke test only — never add
  `ports:` to the compose file.

**Don't:**
- Don't deploy (the user does that in Dokploy), don't `git push`.
- Don't invent env vars or secrets — a basic static site needs none.
- Don't keep anything machine-specific (domains, secrets) in the repo.

**When done:** summarize the diff, show the smoke-test output, and stop for review.
The user commits via yoke (`/gca`).
