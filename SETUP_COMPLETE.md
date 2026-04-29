# ✅ LiveKit Setup Complete!

## 🎉 Your LiveKit Server is Running!

Your locally-built LiveKit server is now running in Docker.

### 📋 Connection Information

```
WebSocket URL:  ws://localhost:7880
API Key:        devkey
API Secret:     secret
Container:      livekit-local
Image:          livekit-server:local
```

## 🚀 Quick Start Commands

```bash
# Check status
./livekit-local.sh status

# View logs
./livekit-local.sh logs

# Test connection
./livekit-local.sh test

# Stop LiveKit
./livekit-local.sh stop

# Start LiveKit
./livekit-local.sh start

# Restart LiveKit
./livekit-local.sh restart
```

## 🔧 Configure Your Proctoring Service

### Option 1: Local Development (Browser connects directly)

Add to `services/proctoring-service/.env`:
```env
LIVEKIT_API_KEY=devkey
LIVEKIT_API_SECRET=secret
LIVEKIT_SERVER_URL=ws://localhost:7880
```

### Option 2: Docker Compose (Service-to-Service)

If your proctoring service runs in Docker:
```env
LIVEKIT_API_KEY=devkey
LIVEKIT_API_SECRET=secret
LIVEKIT_SERVER_URL=ws://livekit-local:7880
```

And connect to the same network:
```bash
docker network connect bridge your-proctoring-container
```

## 🎫 Generate Access Tokens

### Method 1: Install LiveKit CLI (Recommended)

```bash
# macOS
brew install livekit

# Linux
curl -sSL https://get.livekit.io | bash

# Generate token
lk token create \
  --api-key devkey \
  --api-secret secret \
  --join \
  --room my-room \
  --identity user1 \
  --valid-for 24h
```

### Method 2: Use Server SDK

Install a LiveKit server SDK in your proctoring service:

**Node.js:**
```bash
npm install livekit-server-sdk
```

```javascript
const { AccessToken } = require('livekit-server-sdk');

const token = new AccessToken('devkey', 'secret', {
  identity: 'user1',
});
token.addGrant({ roomJoin: true, room: 'my-room' });
const jwt = token.toJwt();
```

**Python:**
```bash
pip install livekit
```

```python
from livekit import AccessToken, VideoGrants

token = AccessToken('devkey', 'secret') \
    .with_identity('user1') \
    .with_grants(VideoGrants(room_join=True, room='my-room'))

jwt = token.to_jwt()
```

**Go:**
```go
import "github.com/livekit/protocol/auth"

token := auth.NewAccessToken("devkey", "secret")
grant := &auth.VideoGrant{
    RoomJoin: true,
    Room:     "my-room",
}
token.AddGrant(grant).SetIdentity("user1")
jwt, _ := token.ToJWT()
```

## 🔄 Making Code Changes

If you modify the LiveKit source code:

```bash
# Rebuild and restart
./livekit-local.sh rebuild

# Or manually:
docker rm -f livekit-local
docker build -t livekit-server:local .
./livekit-local.sh start
```

## 📁 Files Created

- `livekit-local.sh` - Helper script for managing LiveKit
- `livekit-local.yaml` - Configuration file (not currently used in dev mode)
- `docker-compose.local.yml` - Docker Compose file (alternative to docker run)
- `RUN_LIVEKIT_LOCAL.md` - Detailed documentation
- `SETUP_COMPLETE.md` - This file

## 🧪 Test Your Setup

### 1. Test HTTP Connection
```bash
curl http://localhost:7880
# Should return: OK
```

### 2. Check Container Logs
```bash
docker logs livekit-local
# Should show: "starting in development mode"
```

### 3. Test with Example App
Visit https://example.livekit.io and enter:
- URL: `ws://localhost:7880`
- Token: (generate using CLI or SDK)

## 🐛 Troubleshooting

### Container not running?
```bash
./livekit-local.sh status
./livekit-local.sh start
```

### Can't connect from browser?
- Make sure you're using `ws://localhost:7880` (not `wss://`)
- Check firewall settings
- Verify container is running: `docker ps | grep livekit`

### Can't connect from proctoring service?
- **From host**: Use `ws://localhost:7880`
- **From Docker**: Use `ws://livekit-local:7880` and ensure same network

### Port conflicts?
```bash
# Check what's using the ports
lsof -i :7880
lsof -i :7881

# Or use different ports
docker rm -f livekit-local
docker run -d --name livekit-local \
  -p 8880:7880 -p 8881:7881 -p 8882:7882/udp \
  livekit-server:local --dev --bind 0.0.0.0
```

## 📚 Additional Resources

- [LiveKit Documentation](https://docs.livekit.io)
- [LiveKit GitHub](https://github.com/livekit/livekit)
- [LiveKit CLI](https://github.com/livekit/livekit-cli)
- [Server SDKs](https://docs.livekit.io/reference/server/server-apis/)
- [Client SDKs](https://docs.livekit.io/client-sdk-js/)

## 🎯 Next Steps

1. ✅ LiveKit is running
2. ⬜ Configure your proctoring service with the connection details
3. ⬜ Generate access tokens (using CLI or SDK)
4. ⬜ Test the integration
5. ⬜ Build your real-time features!

---

**Need help?** Check `RUN_LIVEKIT_LOCAL.md` for detailed documentation.
