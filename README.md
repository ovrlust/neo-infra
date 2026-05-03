# neo-infra

Docker Compose setup for the NEO Discord Bot — nginx reverse proxy, TLS, automated deploys on push.

---

## Stack

- **Docker Compose** — bot, nginx, and Watchtower defined as services
- **nginx** — TLS termination, HTTP to HTTPS redirect, rate limiting
- **Watchtower** — polls for updated images and restarts containers automatically
- **GitHub Actions** — push to main, SSH into the server, pull and redeploy

---

## How it works

```mermaid
flowchart LR
    A(["`**git push**
    main`"]) --> B["`**GitHub Actions**
    deploy.yml`"]
    B -->|SSH| C["`**Server**
    /opt/neo-infra`"]
    C --> D["`**Docker Compose**
    pull · build · up`"]
    D --> E["`**nginx**
    TLS · rate limit
    reverse proxy`"]
    D --> F["`**neo-bot**
    Discord bot
    + SQLite`"]
    D --> G["`**Watchtower**
    auto-update
    on new image`"]
    E -->|proxy_pass| F
```

---

## Structure

```
neo-infra/
├── docker-compose.yml        # service definitions
├── nginx/
│   └── nginx.conf            # TLS, rate limiting, reverse proxy
├── .github/workflows/
│   └── deploy.yml            # push-to-deploy via SSH
├── .env.example              # required environment variables
└── Makefile                  # make up / logs / deploy / clean
```

---

## Setup

**1. Clone on your server:**
```bash
git clone https://github.com/ovrlust/neo-infra /opt/neo-infra
cd /opt/neo-infra
cp .env.example .env
```

**2. Add TLS certs:**
```bash
mkdir -p nginx/certs
# drop fullchain.pem and privkey.pem from certbot here
```

**3. Start:**
```bash
make up
```

---

## GitHub Actions deploy

Add these to your repo secrets (`Settings → Secrets`):

| Secret | Value |
|---|---|
| `SERVER_HOST` | server IP or hostname |
| `SERVER_USER` | SSH user |
| `SERVER_SSH_KEY` | private SSH key |

Push to `main` and it deploys.

---

## Makefile

```
make up        # build and start all services
make down      # stop everything
make restart   # restart the bot container only
make logs      # tail bot logs
make deploy    # pull latest and redeploy
make clean     # stop, remove volumes, prune images
```
