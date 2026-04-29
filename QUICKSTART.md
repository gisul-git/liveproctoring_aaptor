# LiveKit Quick Start

## 🚀 Start LiveKit (Choose One Method)

### Method 1: Using Helper Script (Recommended)
```bash
./livekit-dev.sh start
```

### Method 2: Using Docker Compose
```bash
docker-compose -f docker-compose.livekit.yml up -d
```

### Method 3: Using Docker Run
```bash
docker run --rm -d \
  --name livekit \
  -p 7880:7880 \
  -p 7881:7881 \
  -p 50000-60000:50000-60000/udp \
  livekit/livekit-server:latest \
  --dev \
  --bind 0.0.0.0
```

## ✅ Verify It's Working

```bash
# Test connection
curl http://localhost:7880
# Should return: missing authorization header (this is good!)

# Or use helper script
./livekit-dev.sh test
```

## 🔑 Connection Details

```
WebSocket URL: ws://localhost:7880
API Key:       devkey
API Secret:    secret
```

## 🎫 Generate Access Token

```bash
# Using helper script
./livekit-dev.sh token my-room user123

# Using docker exec
docker exec livekit-dev livekit-server generate-token \
  --api-key devkey \
  --api-secret secret \
  --room my-room \
  --identity user1 \
  --valid-for 24h
```

## 📝 Configure Your Proctoring Service

### For Local Development (.env file)
```env
LIVEKIT_API_KEY=devkey
LIVEKIT_API_SECRET=secret
LIVEKIT_SERVER_URL=ws://localhost:7880
```

### For Docker Compose (same network)
```env
LIVEKIT_API_KEY=devkey
LIVEKIT_API_SECRET=secret
LIVEKIT_SERVER_URL=ws://livekit:7880
```

## 🛠️ Common Commands

```bash
./livekit-dev.sh start     # Start LiveKit
./livekit-dev.sh stop      # Stop LiveKit
./livekit-dev.sh restart   # Restart LiveKit
./livekit-dev.sh logs      # View logs
./livekit-dev.sh status    # Check status
./livekit-dev.sh test      # Test connection
./livekit-dev.sh clean     # Remove everything
```

## 🐛 Troubleshooting

### Can't connect to localhost:7880?
1. Check if running: `docker ps | grep livekit`
2. Check logs: `docker logs livekit-dev`
3. Restart: `./livekit-dev.sh restart`

### Proctoring service can't connect?
- From host: use `ws://localhost:7880`
- From Docker: use `ws://livekit:7880` and ensure same network

### WebRTC not working?
- Ensure UDP ports 50000-60000 are not blocked
- Check firewall settings
- Verify `--bind 0.0.0.0` is in the command

## 📚 Full Documentation

See [LIVEKIT_INTEGRATION.md](./LIVEKIT_INTEGRATION.md) for complete guide.
