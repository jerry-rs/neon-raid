# Neon Raid

A zero-dependency, single-file HTML5 space shooter built with native Canvas rendering and synthesized Web Audio sound effects.
Features multi-level weapon upgrades, diverse enemy types, bullet-hell boss fights, power-ups, bombs, combos, and local high-score persistence, supporting desktop mouse/keyboard as well as mobile touch controls.

The entire game (HTML / CSS / JavaScript) is inlined in [`index.html`](./index.html), requiring no backend, database, or external assets.

---

## 1. Run Locally

Simplest way: double-click `index.html` to open it in your browser.

Or serve it with any static HTTP server:

```bash
# Option A: Python
python3 -m http.server 8080
# Then visit http://localhost:8080

# Option B: Node (if installed)
npx serve .
```

> Note: High scores and settings are stored in the browser's `localStorage`; audio unlocks after the first click or key press.

---

## 2. Docker Deployment (Recommended)

### Option 1: Docker Compose

```bash
# Build and start in the background (default host port 8080)
docker compose up -d --build

# Open in browser
open http://localhost:8080
```

Change the host port (for example, to port 80):

```bash
# Override temporarily via environment variable
WEB_PORT=80 docker compose up -d

# Or set it in a .env file
cp .env.example .env
# Edit .env: WEB_PORT=80
docker compose up -d
```

Common operations commands:

```bash
docker compose logs -f        # Follow logs
docker compose ps             # Check status / health check
docker compose restart        # Restart container
docker compose down           # Stop and remove container
```

### Option 2: Plain Docker Commands

```bash
# Build image
docker build -t neon-raid:latest .

# Run container
docker run -d \
  --name neon-raid \
  -p 8080:80 \
  --restart unless-stopped \
  neon-raid:latest

# Verify
curl http://localhost:8080/healthz   # Outputs ok
curl -I http://localhost:8080/        # 200 OK
```

Stop / remove:

```bash
docker rm -f neon-raid
```

### Restricted Networks: Docker Hub Pull Timeout

If the build fails with `failed to fetch anonymous token ... auth.docker.io ... i/o timeout`,
your network cannot reach Docker Hub directly. The base image is configurable via a build argument, so you can use a registry mirror in any of the following ways:

```bash
# Option A: Pass temporarily via environment variable (Compose forwards it as a build arg)
NGINX_IMAGE=docker.m.daocloud.io/library/nginx:1.27-alpine \
  docker compose up -d --build

# Option B: Persist in .env
cp .env.example .env
#   Edit .env and uncomment the NGINX_IMAGE=...daocloud... line
docker compose up -d --build

# Option C: Pass via --build-arg when using plain docker build
docker build \
  --build-arg NGINX_IMAGE=docker.m.daocloud.io/library/nginx:1.27-alpine \
  -t neon-raid:latest .
```

You can also configure `registry-mirrors` in Docker Desktop under **Settings -> Docker Engine**, then restart Docker and rebuild.

---

## 3. Server / Reverse Proxy Deployment

The image exposes only port 80 and serves pure static files, making it easy to place behind Nginx, Caddy, Traefik, or a cloud load balancer. If serving over HTTPS, terminate TLS at the reverse proxy and forward traffic to port `80` of the container.

Updating the game: replace `index.html`, then rebuild and restart:

```bash
docker compose up -d --build
```

Because Nginx serves `index.html` with `no-cache`, players receive the updated version immediately on refresh.

---

## 4. Directory Structure

```
.
├── index.html          # Complete game code (inlined HTML/CSS/JS, ~76KB)
├── nginx.conf          # Nginx config: gzip, security headers, caching, /healthz
├── Dockerfile          # Image build based on nginx:1.27-alpine
├── docker-compose.yml  # Compose orchestration (ports / restart policy / healthcheck)
├── .env.example        # Sample environment variables for port & base image
├── .dockerignore       # Docker build context ignore rules
└── README.md           # This documentation
```

---

## 5. Quick Controls

| Action | Controls |
|---|---|
| Move fighter | Mouse movement / `WASD` / Arrow keys / Touch drag on mobile |
| Fire | Auto-fire |
| Bomb (clears enemy bullets + AoE damage) | `Space` / `B` / Bottom-right button on mobile |
| Pause / Resume | `P` / `Esc` |
| Mute / Unmute | `M` |

Power-ups: `P` Firepower upgrade · `S` Shield · `B` Bomb · `+` Extra life.
A giant Mothership appears every 5 waves and drops abundant power-ups when defeated. Have fun!
