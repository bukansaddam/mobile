# AKAR Interactive Web Demo (Static Distribution)

Pre-built, zero-secret static bundle of the AKAR interactive mobile demo, ready to be served at `/mobile/` on the same origin as the landing page.

## Contents

- `index.html`, `main.dart.js`, `flutter_bootstrap.js`, `canvaskit/`, `assets/`, `demo_assets/` — Self-hosted Flutter Web release build (`--base-href /mobile/`, `--no-web-resources-cdn`, `WEB_DEMO=true`).
- `nginx.conf.example` — Production Nginx `/mobile/` location block with CSP (`'wasm-unsafe-eval'`, OSM/Carto tile allowlist), `X-Frame-Options: SAMEORIGIN`, and cache-control rules.
- `Dockerfile` — Standalone `nginx:alpine` container serving `/mobile/` on port `80` (for containerized reverse-proxy deployments).

## Quick Start (Docker)

```bash
docker build -t akar-web-demo .
docker run -d -p 8080:80 --name akar-web-demo akar-web-demo
# Open http://localhost:8080/mobile/
```

## Quick Start (Nginx Reverse Proxy)

Copy the static bundle to `/usr/share/nginx/html/mobile/` (excluding `nginx.conf.example`, `Dockerfile`, `README.md`) and include `nginx.conf.example` inside your main HTTPS `server {}` block.

## Query Parameters & `postMessage` Bridge

- Standalone mode: `/mobile/` (390×844 phone bezel + role switcher + theme toggle + Quick Jump + Reset).
- Embed mode: `/mobile/?embed=true&role=masyarakat&theme=light` (full-bleed viewport for `<iframe>`).
- Same-origin `postMessage` commands supported from parent window:
  - `{ type: 'akar-demo:set-role', role: 'masyarakat' | 'linmas' }`
  - `{ type: 'akar-demo:set-theme', theme: 'light' | 'dark' }`
  - `{ type: 'akar-demo:navigate', route: '<slug>' }`
  - `{ type: 'akar-demo:reset' }`
