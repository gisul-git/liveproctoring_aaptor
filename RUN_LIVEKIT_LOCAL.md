# Running LiveKit Locally with Docker

## ✅ Your LiveKit is Already Running!

Your locally-built LiveKit server is now running in Docker.

### Connection Details

```
WebSocket URL: ws://localhost:7880
API Key:       devkey
API Secret:    secret
```

## Quick Commands

### Check Status
```bash
docker ps | grep livekit
```

### View Logs
```bash
docker logs livekit-local
docker logs -f livekit-local  # Follow mode
```

### Stop LiveKit
```bash
docker stop livekit-local
```

### Start LiveKit (if stopped)
```bash
docker start livekit-local
```

### Restart LiveKit
```bash
docker restart livekit-local
```

### Remove Container
```bash
docker rm -f livekit-local
```

## Generate Access Token

```bash
docker exec livekit-local /livekit-server generate-token \
  --api-key devkey \
  --api-secret secret \
  --room my-room \
  --identity user1 \
  --valid-for 24h
```

## Rebuild Image (if you make code changes)

```bash
# 1. Stop and remove old container
docker rm -f livekit-local

# 2. Rebuild image
docker build -t livekit-server:local .

# 3. Start new container
docker run -d \
  --name livekit-local \
  -p 7880:7880 \
  -p 7881:7881 \
  -p 7882:7882/udp \
  livekit-server:local \
  --dev \
  --bind 0.0.0.0
```

## Configure Your Proctoring Service

### For Local Development (.env file)
Add to `services/proctoring-service/.env`:
```env
LIVEKIT_API_KEY=devkey
LIVEKIT_API_SECRET=secret
LIVEKIT_SERVER_URL=ws://localhost:7880
```

### For Docker Compose (if proctoring service runs in Docker)
```env
LIVEKIT_API_KEY=devkey
LIVEKIT_API_SECRET=secret
LIVEKIT_SERVER_URL=ws://livekit-local:7880
```

And connect to the same network:
```bash
docker network connect bridge your-proctoring-container
```

## Test Connection

```bash
# Should return "OK"
curl http://localhost:7880
```

## Troubleshooting

### Container won't start - port conflict
If you get "address already in use" errors:

1. Check what's using the ports:
```bash
lsof -i :7880
lsof -i :7881
```

2. Stop conflicting services or use different ports:
```bash
docker run -d \
  --name livekit-local \
  -p 8880:7880 \
  -p 8881:7881 \
  -p 8882:7882/udp \
  livekit-server:local \
  --dev \
  --bind 0.0.0.0
```

### Can't connect from proctoring service
- From host machine: use `ws://localhost:7880`
- From Docker container: use `ws://livekit-local:7880` and ensure same network

### View detailed logs
```bash
docker logs livekit-local --tail 100
```

## Production Configuration

For production, create a config file and mount it:

```bash
docker run -d \
  --name livekit-prod \
  -p 7880:7880 \
  -p 7881:7881 \
  -p 50000-50100:50000-50100/udp \
  -v $(pwd)/livekit-local.yaml:/config.yaml \
  livekit-server:local \
  --config /config.yaml \
  --bind 0.0.0.0
```

## Notes

- **Dev Mode**: Currently running with `--dev` flag (uses default devkey/secret)
- **UDP Ports**: Using single UDP port 7882 to avoid conflicts. For production, use a range like 50000-50100
- **Bind Address**: `--bind 0.0.0.0` is required for Docker to accept external connections
- **Node ID**: Check logs for the assigned node ID (e.g., ND_Tmp2Na6tAFvV)
