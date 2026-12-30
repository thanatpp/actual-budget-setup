# Actual Budget Self-Hosted Setup

Docker Compose setup for self-hosting [Actual Budget](https://actualbudget.org/) with:

- **Actual Server** (`actualbudget/actual-server`) — web app and sync server on port `5006` with Tailscale HTTPS certificates
- **Actual HTTP API** (`jhonderson/actual-http-api`) — REST API wrapper on port `5007` for integrations/mobile apps/automations
- **Automated Backups** (`rodriguestiago0/actualbudget-backup`) — daily scheduled backups to S3-compatible storage via `rclone`, plus a `manual-sync.sh` script for on-demand backups

## Services & Resource Limits

| Service | Image | Port | Memory | CPUs |
| --- | --- | --- | --- | --- |
| `actual_server` | `actualbudget/actual-server:26.11.0` | `5006` | `512m` | `0.5` |
| `actual-api` | `jhonderson/actual-http-api:26.6.1` | `5007` | `512m` | `0.5` |
| `actualbudget-backup` | `rodriguestiago0/actualbudget-backup:v1.0.8` | — | `256m` | `0.25` |

## Prerequisites

- Docker & Docker Compose v2
- [Tailscale](https://tailscale.com/) with HTTPS Certificates enabled (for `tailscale cert`)
- An `rclone`-supported backup destination (e.g. S3, Cloudflare R2, MinIO, Backblaze B2)

## Setup

### 1. Configure environment variables

```bash
cp .env.example .env
```

Edit `.env` and fill in your password, API key, Sync ID, and Tailscale domain.

### 2. Prepare data directories and Tailscale HTTPS certs

```bash
mkdir -p actual-data data actualbudget-rclone-data/rclone
```

Generate Tailscale TLS certificates into `actual-data/`:

```bash
cd actual-data
sudo tailscale cert your-host.your-tailnet.ts.net
cd ..
```

Create `actual-data/config.json` from the example and update the filenames to match your `TAILSCALE_DOMAIN`:

```bash
cp config.example.json actual-data/config.json
```

### 3. Configure rclone backup remote

Copy the example config (or run `rclone config`) and place it at `actualbudget-rclone-data/rclone/rclone.conf`:

```bash
cp rclone.conf.example actualbudget-rclone-data/rclone/rclone.conf
```

Make sure the section name matches `RCLONE_REMOTE_NAME` in `.env` (default: `ActualBudgetBackup`).

### 4. Start the stack

```bash
docker compose up -d
```

Actual Budget will be reachable over your Tailnet at:

```text
https://your-host.your-tailnet.ts.net:5006
```

## Manual Backup

To trigger a one-off backup immediately using the settings in `.env`:

```bash
./manual-sync.sh
```

## Notes

- **Security:** Keep `.env`, `actual-data/`, `data/`, and `actualbudget-rclone-data/` out of version control (already listed in `.gitignore`).
- **Tailscale certs:** Remember to periodically renew Tailscale certificates (they expire every 90 days) and restart `actual_server` after renewal.
- **Sync ID:** On first run, open Actual Budget, create/import your budget, then copy the Sync ID from **Settings -> Show advanced settings -> Sync ID** into `.env` and recreate the backup container (`docker compose up -d actualbudget-backup`).
