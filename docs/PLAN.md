# Plan — turn `svc-static` into a minimal static-site blueprint

## Context

`svc-static` (github `yokeloop/svc-static`) is a deployment blueprint in a personal
catalog of Dokploy-deployed services. It was just stamped from the generic
`template-service` and currently holds the template skeleton (placeholder
`docker-compose.yml`, `Dockerfile`, empty `config/`, `.env.example`, `README.md`,
`CLAUDE.md`).

**Goal:** make it a **minimal static-site blueprint** — serve `HTML/CSS/JS/img`
via `nginx:alpine`, with the site **baked into the image** from git, deployed by
Dokploy behind Traefik with HTTPS. Designed to be **copied per tiny site**: drop
files in `site/`, push, deploy.

Follow `CLAUDE.md` (hard conventions) — especially: **no `ports:`**, **pin image
tags**, nothing machine-specific in git, web service on `dokploy-network`.

## Target tree

```
svc-static/
├── site/                      # the website itself (this is the content)
│   ├── index.html
│   ├── css/style.css
│   ├── js/app.js
│   └── img/logo.svg
├── Dockerfile                 # FROM nginx:alpine; COPY site/ → html root
├── docker-compose.yml         # build: ., expose 80, no ports, dokploy-network
├── .gitignore                 # keep
├── README.md                  # rewritten for the static-site use case
├── CLAUDE.md                  # "What this repo is" updated to static-site
└── docs/PLAN.md, docs/cold-start-prompt.md
```

Removed vs the template: `.env.example` (a basic static site needs no env) and
`config/` (the "config" is `site/`).

## Changes, file by file

### CREATE `site/index.html`
Minimal, real page that references the css/js/img so the build is verifiable:
```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>svc-static</title>
  <link rel="icon" href="/img/logo.svg" type="image/svg+xml">
  <link rel="stylesheet" href="/css/style.css">
</head>
<body>
  <main class="wrap">
    <img src="/img/logo.svg" alt="" width="64" height="64">
    <h1>It works 🎉</h1>
    <p>Edit <code>site/</code>, <code>git push</code> — Dokploy rebuilds and serves it.</p>
  </main>
  <script src="/js/app.js"></script>
</body>
</html>
```

### CREATE `site/css/style.css`
```css
:root { color-scheme: light dark; }
* { box-sizing: border-box; }
body { margin: 0; font: 16px/1.5 system-ui, sans-serif; }
.wrap { min-height: 100dvh; display: grid; place-content: center; justify-items: center; gap: .5rem; text-align: center; padding: 2rem; }
h1 { margin: .25rem 0; }
code { background: color-mix(in oklab, currentColor 12%, transparent); padding: .1em .35em; border-radius: .35em; }
```

### CREATE `site/js/app.js`
```js
// Tiny placeholder — proves JS is wired up.
console.log("svc-static: hello");
```

### CREATE `site/img/logo.svg`
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
  <rect width="64" height="64" rx="12" fill="#111"/>
  <text x="32" y="43" font-size="34" text-anchor="middle" fill="#fff" font-family="monospace">S</text>
</svg>
```

### REPLACE `Dockerfile`
```dockerfile
# Static site baked into nginx at build time (content ships from git, not a mount).
# Pin the tag. nginx:alpine serves /usr/share/nginx/html on port 80 by default.
FROM nginx:1.27-alpine
COPY site/ /usr/share/nginx/html/
# Optional: drop in a custom server config for caching/SPA fallback/headers:
# COPY nginx.conf /etc/nginx/conf.d/default.conf
```

### REPLACE `docker-compose.yml`
Keep service name **`app`** (Dokploy Domain targets it; CLAUDE.md/README refer to it).
```yaml
# svc-static — static site (HTML/CSS/JS/img) baked into nginx, served via Traefik.
# No host ports: expose 80 and route through Dokploy → Domains. Pin images.
services:
  app:
    build: .
    restart: unless-stopped
    expose:
      - "80"                 # put 80 in Dokploy → Domains; never add `ports:`
    deploy:
      resources:
        limits:
          memory: 64M        # nginx static is tiny; host has no swap
    healthcheck:
      test: ["CMD-SHELL", "wget -qO /dev/null http://localhost/ || exit 1"]
      interval: 30s
      timeout: 5s
      retries: 3
    networks:
      - dokploy-network

networks:
  dokploy-network:
    external: true           # created by Dokploy — do not redefine
```

### DELETE
- `.env.example` — no env/secrets for a basic static site.
- `config/` (and `config/.gitkeep`) — content lives in `site/`.

### REWRITE `README.md`
Static-site focused. Include:
- One-liner: minimal static-site blueprint (nginx, baked from git, Dokploy+Traefik+TLS).
- **Make a site:** copy this repo to `svc-<sitename>` → replace `site/` contents → push.
- **Layout** (the target tree above).
- **Local preview** (no ports in compose, so use one of):
  - `python3 -m http.server -d site 8000` → open `localhost:8000`, or
  - `docker build -t svc-static . && docker run --rm -p 8080:80 svc-static` → `localhost:8080`
    (the `-p` is for local testing only — never put `ports:` in the compose file).
- **Deploy on Dokploy:** Compose service → repo + branch `main` + Compose Path
  `docker-compose.yml` → Domain `‹site›.‹domain›` targeting service `app` port `80`,
  HTTPS = Let's Encrypt → Deploy. No env required.
- Keep the conventions reference (no `ports:`, pinned image).

### EDIT `CLAUDE.md`
Update only the **"What this repo is"** section: this is the **static-site
blueprint** — `nginx:alpine` serving the contents of `site/` (baked via the
Dockerfile); copied per site; needs no env/secrets. Leave the two-layer model and
hard-conventions sections intact (still apply).

## Validation (run, don't deploy)

```sh
docker compose config -q                       # schema valid, no ${VAR} needed now
docker build -t svc-static .                   # image builds, site/ baked in
docker run --rm -d -p 8080:80 --name s svc-static
curl -fsS localhost:8080/ | head              # serves index.html
curl -fsS -o /dev/null -w '%{http_code}\n' localhost:8080/css/style.css   # 200
docker rm -f s
```
Then confirm the blueprint has **no `ports:`** anywhere.

## Out of scope / don't
- Don't deploy — the user does that in Dokploy.
- Don't add env vars/secrets — a basic static site needs none.
- Don't add `ports:` (use the local `-p` only for the smoke test).
- Don't push or commit unless asked (user commits via yoke `/gca`).

## User action (GitHub, not code)
Optionally mark `svc-static` as a **Template repository** in GitHub settings so new
sites can be stamped with "Use this template".
