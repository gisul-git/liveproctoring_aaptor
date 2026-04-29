#!/bin/bash

# LiveKit Development Helper Script

set -e

COMPOSE_FILE="docker-compose.livekit.yml"
CONTAINER_NAME="livekit-dev"

case "$1" in
  start)
    echo "🚀 Starting LiveKit server..."
    docker-compose -f $COMPOSE_FILE up -d
    echo "✅ LiveKit started!"
    echo "   URL: ws://localhost:7880"
    echo "   API Key: devkey"
    echo "   API Secret: secret"
    ;;
    
  stop)
    echo "🛑 Stopping LiveKit server..."
    docker-compose -f $COMPOSE_FILE down
    echo "✅ LiveKit stopped!"
    ;;
    
  restart)
    echo "🔄 Restarting LiveKit server..."
    docker-compose -f $COMPOSE_FILE restart
    echo "✅ LiveKit restarted!"
    ;;
    
  logs)
    docker-compose -f $COMPOSE_FILE logs -f
    ;;
    
  status)
    echo "📊 LiveKit Status:"
    docker ps | grep livekit || echo "❌ LiveKit is not running"
    ;;
    
  test)
    echo "🧪 Testing LiveKit connection..."
    if curl -s http://localhost:7880 > /dev/null 2>&1; then
      echo "✅ LiveKit is reachable on http://localhost:7880"
    else
      echo "❌ Cannot reach LiveKit on http://localhost:7880"
      echo "   Make sure LiveKit is running: ./livekit-dev.sh start"
    fi
    ;;
    
  token)
    ROOM=${2:-"test-room"}
    IDENTITY=${3:-"user-$(date +%s)"}
    echo "🎫 Generating access token..."
    docker exec $CONTAINER_NAME livekit-server generate-token \
      --api-key devkey \
      --api-secret secret \
      --room "$ROOM" \
      --identity "$IDENTITY" \
      --valid-for 24h
    ;;
    
  shell)
    echo "🐚 Opening shell in LiveKit container..."
    docker exec -it $CONTAINER_NAME sh
    ;;
    
  clean)
    echo "🧹 Cleaning up LiveKit..."
    docker-compose -f $COMPOSE_FILE down -v
    echo "✅ Cleanup complete!"
    ;;
    
  *)
    echo "LiveKit Development Helper"
    echo ""
    echo "Usage: $0 {start|stop|restart|logs|status|test|token|shell|clean}"
    echo ""
    echo "Commands:"
    echo "  start    - Start LiveKit server"
    echo "  stop     - Stop LiveKit server"
    echo "  restart  - Restart LiveKit server"
    echo "  logs     - View LiveKit logs (follow mode)"
    echo "  status   - Check if LiveKit is running"
    echo "  test     - Test connection to LiveKit"
    echo "  token    - Generate access token (usage: token [room] [identity])"
    echo "  shell    - Open shell in LiveKit container"
    echo "  clean    - Stop and remove all LiveKit data"
    echo ""
    echo "Examples:"
    echo "  $0 start"
    echo "  $0 token my-room user123"
    echo "  $0 logs"
    exit 1
    ;;
esac
