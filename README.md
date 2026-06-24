# Covered Call Optimizer

A single-page web app for modeling covered-call income. Pull the strike and
expiration levers and premiums update from real option-chain data. Includes a
LEAPS-vs-rolling comparison, payoff chart, scenario table, and tax/assignment math.

**Enter any ticker** in the top bar:
- If it matches the **built-in snapshot** (AMD, embedded in `index.html`), it
  loads instantly and works fully offline.
- Otherwise the app **fetches a live chain** for that symbol. Because CBOE sends
  no CORS headers, the browser can't call it directly — so the nginx container
  proxies `GET /chain/<TICKER>.json` to CBOE server-side (same-origin). This is
  why the deployed image bundles `default.conf`; opening `index.html` as a bare
  file only gives you the embedded AMD snapshot.

`index.html` itself is one self-contained file (the AMD snapshot, CSS, and JS are
all inline). The only thing the container adds is the `/chain/` proxy for live
tickers.

> The embedded AMD chain is a frozen snapshot (see the date in the page banner).
> Live tickers are CBOE delayed quotes fetched on demand.

---

## Deploy on Synology with Portainer (Repository stack)

1. **Portainer → Stacks → Add stack → "Repository".**
2. Repository URL: `https://github.com/<your-user>/<your-repo>`
   - Reference: `refs/heads/main`
   - Compose path: `docker-compose.yml`
   - (Private repo? Toggle **Authentication** and paste a GitHub Personal Access
     Token with `repo` scope. Public repo needs no auth.)
3. **Deploy the stack.** Portainer builds the image from the `Dockerfile` and
   starts the container. The app is now served on the Synology at
   **`http://<synology-lan-ip>:8842`** — open that to confirm it works.

To change the host port, edit `ports:` in `docker-compose.yml` (e.g. `"9000:80"`)
and redeploy.

---

## Route coveredcalls.techsmart.synology.me to it

### 1. DNS
`synology.me` DDNS hostnames support **wildcard subdomains**, so
`coveredcalls.techsmart.synology.me` should already resolve to the same IP as
`techsmart.synology.me`. Verify with `ping coveredcalls.techsmart.synology.me`.
(If it doesn't resolve, you can add the subdomain in your DNS / Synology DDNS
settings, or use a wildcard `*.techsmart.synology.me` record.)

### 2. Reverse proxy
**Control Panel → Login Portal → Advanced → Reverse Proxy → Create:**

| Source                                   | Destination            |
|------------------------------------------|------------------------|
| Protocol: **HTTPS**                      | Protocol: **HTTP**     |
| Hostname: `coveredcalls.techsmart.synology.me` | Hostname: `localhost` |
| Port: `443`                              | Port: `8842`           |

Save. (No WebSocket needed — it's a static page.)

### 3. Certificate (HTTPS)
**Control Panel → Security → Certificate.** Use a Let's Encrypt cert that covers
the subdomain — easiest is a **wildcard** `*.techsmart.synology.me`, or add
`coveredcalls.techsmart.synology.me` as a Subject Alternative Name. Then
**Settings → assign** that cert to the reverse-proxy service.

Visit **https://coveredcalls.techsmart.synology.me** — done.

---

## Redeploying after a code change
This stack **builds an image** (`docker-compose.yml` uses `build: .`), so updates
need a rebuild — not just an image re-pull:

1. Merge changes to `main` on GitHub.
2. Portainer → **Stacks → coveredcalls → Pull and redeploy** (a.k.a. "Update the
   stack"). For a build-based stack this re-clones the repo and **rebuilds the
   image** from the `Dockerfile`, picking up new `index.html` / `default.conf`.

> If your stack was created from a **plain web-editor nginx compose** (just
> `image: nginx:alpine`, no `build:`), the `/chain/` proxy won't exist and live
> tickers will 404. Recreate it as a **Repository** stack pointing at this repo
> (compose path `docker-compose.yml`) so the `Dockerfile` + `default.conf` are used.

## Refreshing the embedded AMD snapshot
The baked-in AMD chain is static. To refresh it, regenerate `index.html` (re-pull
the CBOE chain and re-embed), commit, push, redeploy as above. Live tickers don't
need this — they're always fetched fresh.

---

## Local test (optional)
```bash
docker compose up --build -d   # http://localhost:8842  (live tickers work via the proxy)
docker compose down
```
Opening `index.html` directly in a browser also works, but only the embedded AMD
snapshot — live tickers need the container's `/chain/` proxy.
