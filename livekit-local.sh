#!/bin/bash

# LiveKit Local Docker Helper Script

set -e

CONTAINER_NAME="livekit-local"
IMAGE_NAME="livekit-server:local"

case "$1" in
  build)
    echo "🔨 Building LiveKit Docker image..."
    docker build -t $IMAGE_NAME .
    echo "✅ Build complete!"
    ;;
    
  start)
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
      echo "🔄 Container exists, starting..."
      docker start $CONTAINER_NAME
    else
      echo "🚀 Creating and starting LiveKit container..."
      docker run -d \
        --name $CONTAINER_NAME \
        -p 7880:7880 \
        -p 7881:7881 \
        -p 7882:7882/udp \
        $IMAGE_NAME \
        --dev \
        --bind 0.0.0.0
    fi
    echo "✅ LiveKit started!"
    echo "   URL: ws://localhost:7880"
    echo "   API Key: devkey"
    echo "   API Secret: secret"
    ;;
    
  stop)
    echo "🛑 Stopping LiveKit..."
    docker stop $CONTAINER_NAME
    echo "✅ LiveKit stopped!"
    ;;
    
  restart)
    echo "🔄 Restarting LiveKit..."
    docker restart $CONTAINER_NAME
    echo "✅ LiveKit restarted!"
    ;;
    
  logs)
    docker logs -f $CONTAINER_NAME
    ;;
    
  status)
    echo "📊 LiveKit Status:"
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
      echo "✅ LiveKit is running"
      docker ps | grep $CONTAINER_NAME
    else
      echo "❌ LiveKit is not running"
    fi
    ;;
    
  test)
    echo "🧪 Testing LiveKit connection..."
    if curl -s http://localhost:7880 > /dev/null 2>&1; then
      echo "✅ LiveKit is reachable on http://localhost:7880"
    else
      echo "❌ Cannot reach LiveKit on http://localhost:7880"
      echo "   Make sure LiveKit is running: ./livekit-local.sh start"
    fi
    ;;
    
  token)
    echo "🎫 Token generation requires LiveKit CLI"
    echo ""
    echo "Install LiveKit CLI:"
    echo "  brew install livekit  # macOS"
    echo "  curl -sSL https://get.livekit.io | bash  # Linux"
    echo ""
    echo "Then generate token:"
    echo "  lk token create \\"
    echo "    --api-key devkey --api-secret secret \\"
    echo "    --join --room my-room --identity user1 \\"
    echo "    --valid-for 24h"
    echo ""
    echo "Or use a server SDK (Node.js, Go, Python, etc.)"
    ;;
    
  shell)
    echo "🐚 Opening shell in LiveKit container..."
    docker exec -it $CONTAINER_NAME sh
    ;;
    
  rebuild)
    echo "🔄 Rebuilding LiveKit..."
    docker rm -f $CONTAINER_NAME 2>/dev/null || true
    docker build -t $IMAGE_NAME .
    docker run -d \
      --name $CONTAINER_NAME \
      -p 7880:7880 \
      -p 7881:7881 \
      -p 7882:7882/udp \
      $IMAGE_NAME \
      --dev \
      --bind 0.0.0.0
    echo "✅ Rebuild complete!"
    ;;
    
  clean)
    echo "🧹 Cleaning up LiveKit..."
    docker rm -f $CONTAINER_NAME 2>/dev/null || true
    echo "✅ Cleanup complete!"
    ;;
    
  remove-image)
    echo "🗑️  Removing LiveKit image..."
    docker rm -f $CONTAINER_NAME 2>/dev/null || true
    docker rmi $IMAGE_NAME 2>/dev/null || true
    echo "✅ Image removed!"
    ;;
    
  *)
    echo "LiveKit Local Docker Helper"
    echo ""
    echo "Usage: $0 {build|start|stop|restart|logs|status|test|token|shell|rebuild|clean|remove-image}"
    echo ""
    echo "Commands:"
    echo "  build         - Build Docker image from source"
    echo "  start         - Start LiveKit container"
    echo "  stop          - Stop LiveKit container"
    echo "  restart       - Restart LiveKit container"
    echo "  logs          - View LiveKit logs (follow mode)"
    echo "  status        - Check if LiveKit is running"
    echo "  test          - Test connection to LiveKit"
    echo "  token         - Generate access token (usage: token [room] [identity])"
    echo "  shell         - Open shell in LiveKit container"
    echo "  rebuild       - Rebuild image and restart container"
    echo "  clean         - Remove container (keeps image)"
    echo "  remove-image  - Remove container and image"
    echo ""
    echo "Examples:"
    echo "  $0 build"
    echo "  $0 start"
    echo "  $0 token my-room user123"
    echo "  $0 logs"
    exit 1
    ;;
esac
