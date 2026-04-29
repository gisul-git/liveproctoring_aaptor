# LiveKit Local Docker Setup

## ✅ Status: Running

Your LiveKit server is built from source and running in Docker.

## Quick Commands

```bash
./livekit-local.sh status    # Check if running
./livekit-local.sh logs      # View logs
./livekit-local.sh test      # Test connection
./livekit-local.sh stop      # Stop server
./livekit-local.sh start     # Start server
./livekit-local.sh rebuild   # Rebuild after code changes
```

## Connection Details

```
URL:        ws://localhost:7880
API Key:    devkey
API Secret: secret
```

## For Your Proctoring Service

Add to `.env`:
```env
LIVEKIT_API_KEY=devkey
LIVEKIT_API_SECRET=secret
LIVEKIT_SERVER_URL=ws://localhost:7880
```

## Documentation

- `SETUP_COMPLETE.md` - Complete setup guide
- `RUN_LIVEKIT_LOCAL.md` - Detailed documentation
- `livekit-local.sh` - Management script

## Test Connection

```bash
curl http://localhost:7880
# Should return: OK
```
