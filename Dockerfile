# Static site baked into nginx at build time (content ships from git, not a mount).
# Pin the tag. nginx:alpine serves /usr/share/nginx/html on port 80 by default.
FROM nginx:1.27-alpine
COPY site/ /usr/share/nginx/html/
# Optional: drop in a custom server config for caching/SPA fallback/headers:
# COPY nginx.conf /etc/nginx/conf.d/default.conf
