# AMD Covered Call Optimizer

A single-page web app for modeling covered-call income on an AMD position. Pull
the strike and expiration levers and premiums update from a **real option-chain
snapshot** (CBOE delayed quotes, baked into the page). Includes a LEAPS-vs-rolling
comparison, payoff chart, scenario table, and tax/assignment math.

The whole app is **one self-contained file** (`index.html`) — option data, CSS,
and JS are all inline. No backend, no network calls, works offline.

> The embedded chain is a frozen snapshot (see the date in the page banner). It
> does not auto-update. To refresh, regenerate `index.html` and redeploy.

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

## Updating the market-data snapshot
The option chain is embedded in `index.html`. To refresh it, regenerate the file
(re-pull the CBOE chain and re-bake), commit, push, then in Portainer **Pull and
redeploy** the stack (enable "Re-pull image" / rebuild). Everything else stays
the same.

---

## Local test (optional)
```bash
docker compose up --build -d   # http://localhost:8842
docker compose down
```
Or just open `index.html` directly in any browser.
