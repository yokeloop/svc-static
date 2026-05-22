# template-service

Template for per-service **deployment blueprints** that run on
[Dokploy](https://dokploy.com). Stamp a new `svc-<name>` from this template:
Docker Compose deployed from git — **Traefik-only (no host ports)**, pinned
images, config-as-code, secrets in Dokploy env. One blueprint, deployable on any
machine.

> Two-layer model: this repo (and every `svc-*`) is a **machine-agnostic
> blueprint**. The **per-machine wiring** — domain, secrets, limits — lives only
> in each machine's Dokploy, never in git.

## Use this template

1. In GitHub repo **Settings → check "Template repository"** (one-time, on this
   repo) so it shows **"Use this template"**.
2. Create a new repo from it, named **`svc-<name>`** (e.g. `svc-litellm`).
3. Fill in the files (see checklist below) and push.
4. Deploy it on Dokploy (steps below). Push → auto-redeploy.

## Layout

```
.
├── docker-compose.yml   # the service: no host ports, on dokploy-network, pinned image, ${ENV}-driven
├── Dockerfile           # OPTIONAL — only to bake config/ into the image; else delete
├── config/              # OPTIONAL — code-managed config files baked at build time
├── .env.example         # names of env vars/secrets (values go in Dokploy)
├── .gitignore           # keeps .env / secrets out of git
└── README.md            # adapt: what the service is + its specifics
```

## Conventions (don't break these)

- **No host ports.** Dokploy publishes container ports past the host firewall, so
  any `ports:` entry is internet-facing. Expose via the **Domains** tab (Traefik).
- **Pin image tags** (no `:latest`) — reproducible across machines and time.
- **Nothing machine-specific in git** — no domains, secrets, or machine names.
  Everything that varies comes from env set in Dokploy; reference it as `${VAR}`.
- **Secrets never committed** — `.env` is gitignored; `.env.example` lists names only.
- **Config as code** — if the service needs config files, **bake them** via the
  `Dockerfile` (runtime bind-mounts from the repo are unreliable on Dokploy).
- The web-facing service joins **`dokploy-network`**; private deps (db, cache)
  stay on an `internal` network, off `dokploy-network`.

## Deploy on Dokploy

1. **Create → Compose** service in a project.
2. **Source** = this repo (Git provider or HTTPS URL), **Branch** `main`,
   **Compose Path** `docker-compose.yml`.
3. **Environment** = the vars from `.env.example`, with real values (secrets here,
   not in git).
4. **Domains** → add `‹name›.‹your-domain›`, target service **`app`**, the port
   from `expose:`, **HTTPS = Let's Encrypt**.
5. **Deploy.** Auto-deploy on push is on by default.

## New-service checklist

- [ ] Repo named `svc-<name>`; this README adapted to the service.
- [ ] `docker-compose.yml`: real **pinned** image (or `build: .`), correct
      `expose:` port, required `${ENV}` mapped, memory limit tuned, healthcheck set.
- [ ] No `ports:` anywhere.
- [ ] `.env.example` lists every env var (secrets included, values blank).
- [ ] If config files are needed: `config/` + `Dockerfile` (`build: .`); else both deleted.
- [ ] Deployed on Dokploy with domain + HTTPS; verified only 443 is public.
