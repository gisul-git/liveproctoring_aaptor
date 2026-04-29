# LiveKit Integration Guide

## Quick Start

### 1. Start LiveKit Server (Development Mode)

```bash
docker-compose -f docker-compose.livekit.yml up -d
```

### 2. Verify LiveKit is Running

```bash
# Check container status
docker ps | grep livekit

# Check logs
docker logs livekit-dev

# Test HTTP endpoint
curl http://localhost:7880
```

### 3. Configure Your Proctoring Service

Add these environment variables to your proctoring service:

**For services/proctoring-service/.env:**
```env
LIVEKIT_API_KEY=devkey
LIVEKIT_API_SECRET=secret
LIVEKIT_SERVER_URL=ws://localhost:7880
```

**For Docker Compose (if proctoring service runs in Docker):**

If your proctoring service uses docker-compose, you need to:

1. **Option A**: Export environment variables before running compose:
```bash
export LIVEKIT_API_KEY=devkey
export LIVEKIT_API_SECRET=secret
export LIVEKIT_SERVER_URL=ws://livekit:7880  # Use service name for container-to-container
docker-compose up
```

2. **Option B**: Add to your docker-compose.yml:
```yaml
services:
  proctoring-service:
    environment:
      - LIVEKIT_API_KEY=devkey
      - LIVEKIT_API_SECRET=secret
      - LIVEKIT_SERVER_URL=ws://livekit:7880
    networks:
      - livekit-network

networks:
  livekit-network:
    external: true
```

3. **Option C**: Create a `.env` file in your compose directory:
```env
LIVEKIT_API_KEY=devkey
LIVEKIT_API_SECRET=secret
LIVEKIT_SERVER_URL=ws://livekit:7880
```

### 4. Network Configuration

**Important**: If your proctoring service runs in Docker, it needs to be on the same network as LiveKit:

```bash
# Connect your service to LiveKit network
docker network connect livekit-network your-proctoring-container
```

Or in docker-compose:
```yaml
networks:
  livekit-network:
    external: true
```

## Connection URLs

### From Host Machine (Browser/Local App)
```
ws://localhost:7880
```

### From Docker Container (Service-to-Service)
```
ws://livekit:7880
```

### Production (with HTTPS/WSS)
```
wss://your-domain.com
```

## Generate Access Tokens

### Using Docker Exec
```bash
docker exec livekit-dev livekit-server generate-token \
  --api-key devkey \
  --api-secret secret \
  --room my-room \
  --identity user1 \
  --valid-for 24h
```

### Using LiveKit CLI (Install separately)
```bash
# Install CLI
brew install livekit  # macOS
# or
curl -sSL https://get.livekit.io | bash  # Linux

# Generate token
lk token create \
  --api-key devkey \
  --api-secret secret \
  --join \
  --room my-room \
  --identity user1 \
  --valid-for 24h
```

## Port Requirements

Make sure these ports are accessible:

- **7880**: HTTP/WebSocket (main API)
- **7881**: TCP fallback for WebRTC
- **50000-60000/udp**: WebRTC media traffic

## Troubleshooting

### Container Not Reachable

1. Check if container is running:
```bash
docker ps | grep livekit
```

2. Check logs for errors:
```bash
docker logs livekit-dev
```

3. Verify port binding:
```bash
docker port livekit-dev
```

4. Test connection:
```bash
curl http://localhost:7880
# Should return: missing authorization header
```

### Connection Refused from Proctoring Service

If your proctoring service can't connect:

1. **Check network**: Ensure both containers are on the same network
```bash
docker network inspect livekit-network
```

2. **Use correct URL**: 
   - From host: `ws://localhost:7880`
   - From container: `ws://livekit:7880`

3. **Check firewall**: Ensure UDP ports 50000-60000 are not blocked

### WebRTC Connection Issues

1. Ensure UDP ports are properly exposed
2. Check if `--bind 0.0.0.0` is set in the command
3. For production, configure `use_external_ip: true` in config

## Management Commands

```bash
# Start LiveKit
docker-compose -f docker-compose.livekit.yml up -d

# Stop LiveKit
docker-compose -f docker-compose.livekit.yml down

# View logs
docker-compose -f docker-compose.livekit.yml logs -f

# Restart LiveKit
docker-compose -f docker-compose.livekit.yml restart

# Remove everything (including volumes)
docker-compose -f docker-compose.livekit.yml down -v
```

## Production Deployment

For production, use the production config:

```bash
# Edit livekit-config.yaml with your settings
# Then start with production compose file
docker-compose -f docker-compose.livekit-prod.yml up -d
```

Key production changes:
- Set `use_external_ip: true` in config
- Use strong API keys (not devkey/secret)
- Enable HTTPS/WSS with proper certificates
- Configure TURN servers if behind NAT
- Set up Redis for multi-node deployment

## Resources

- [LiveKit Documentation](https://docs.livekit.io)
- [LiveKit Docker Hub](https://hub.docker.com/r/livekit/livekit-server)
- [LiveKit Ports & Firewall](https://docs.livekit.io/home/self-hosting/ports-firewall/)
- [LiveKit Local Development](https://docs.livekit.io/home/self-hosting/local/)
