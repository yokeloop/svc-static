# Static site baked into nginx at build time (content ships from git, not a mount).
# Pin the tag. nginx:alpine serves /usr/share/nginx/html on port 80 by default.
FROM nginx:1.27-alpine
COPY site/ /usr/share/nginx/html/
# Optional: drop in a custom server config for caching/SPA fallback/headers.
# If you do, your server block MUST include `listen [::]:80;` alongside `listen 80;` —
# the stock default.conf you're replacing listens on IPv6 too, and the healthcheck
# probes localhost (→ ::1). Omit it and the container goes unhealthy → Traefik drops it.
# COPY nginx.conf /etc/nginx/conf.d/default.conf
