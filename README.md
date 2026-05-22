# svc-static

Minimal **static-site blueprint** — serves `HTML/CSS/JS/img` via `nginx:alpine`,
with the site **baked into the image from git**, deployed on
[Dokploy](https://dokploy.com) behind Traefik with HTTPS. Designed to be **copied
per tiny site**: drop files in `site/`, push, deploy.

> Two-layer model: this repo is a **machine-agnostic blueprint**. The per-machine
> wiring — the domain, TLS — lives only in each machine's Dokploy, never in git.
> A basic static site needs no env vars or secrets.

## Make a site

1. Copy this repo to a new `svc-<sitename>` (e.g. `svc-landing`).
2. Replace the contents of `site/` with your own `HTML/CSS/JS/img`.
3. Push, then deploy on Dokploy (below). Push → auto-redeploy.

## Layout

```
.
├── site/                  # the website itself — this is the content you replace
│   ├── index.html
│   ├── css/style.css
│   ├── js/app.js
│   └── img/logo.svg
├── Dockerfile             # FROM nginx:1.27-alpine; COPY site/ → html root
├── docker-compose.yml     # build: ., expose 80, no host ports, dokploy-network
├── .gitignore
└── README.md
```

## Local preview

The compose file has **no host ports** (by design — see conventions), so preview
the site with one of:

- `python3 -m http.server -d site 8000` → open `localhost:8000`, or
- `docker build -t svc-static . && docker run --rm -p 8080:80 svc-static` →
  `localhost:8080`

The `-p 8080:80` is for **local testing only** — never put a `ports:` mapping in
the compose file.

## Deploy on Dokploy

1. **Create → Compose** service in a project.
2. **Source** = this repo, **Branch** `main`, **Compose Path** `docker-compose.yml`.
3. **Domains** → add `‹site›.‹your-domain›`, target service **`app`** port **`80`**,
   **HTTPS = Let's Encrypt**.
4. **Deploy.** No environment variables required. Auto-deploy on push is on by default.

## Conventions (don't break these)

- **No host ports.** Dokploy publishes container ports past the host firewall, so
  any `ports:` entry is internet-facing. Expose via the **Domains** tab (Traefik).
- **Pin image tags** (no `:latest`) — reproducible across machines and time.
- **Nothing machine-specific in git** — the domain comes from Dokploy, not this repo.
- **Config as code** — the site ships baked into the image via the `Dockerfile`
  (runtime bind-mounts from the repo are unreliable on Dokploy).
