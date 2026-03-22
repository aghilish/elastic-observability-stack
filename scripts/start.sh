#!/bin/bash
# Start the Elastic Observability Stack with health checks

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

echo "🚀 Starting Elastic Observability Stack..."

# Start the stack
docker compose up -d

echo "⏳ Waiting for services to be healthy..."

# Wait for Elasticsearch
echo -n "  Elasticsearch: "
for i in {1..60}; do
    if curl -s http://localhost:9200/_cluster/health > /dev/null 2>&1; then
        echo "✅ Ready"
        break
    fi
    if [ $i -eq 60 ]; then
        echo "❌ Timeout"
        exit 1
    fi
    sleep 2
done

# Wait for Kibana
echo -n "  Kibana: "
for i in {1..90}; do
    if curl -s http://localhost:5601/api/status > /dev/null 2>&1; then
        echo "✅ Ready"
        break
    fi
    if [ $i -eq 90 ]; then
        echo "❌ Timeout"
        exit 1
    fi
    sleep 2
done

# Check OTel Collector
echo -n "  OTel Collector: "
for i in {1..30}; do
    if curl -s http://localhost:8888/metrics > /dev/null 2>&1; then
        echo "✅ Ready"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "⚠️  Not responding (may still be starting)"
        break
    fi
    sleep 2
done

echo ""
echo "✅ Elastic Observability Stack is ready!"
echo ""
echo "📊 Access points:"
echo "   • Kibana:         http://localhost:5601"
echo "   • Elasticsearch:  http://localhost:9200"
echo "   • OTLP gRPC:      localhost:4317"
echo "   • OTLP HTTP:      http://localhost:4318"
echo ""
echo "💡 Tips:"
echo "   • View logs: docker compose logs -f"
echo "   • Stop stack: ./scripts/stop.sh"
echo "   • Create data views: ./scripts/setup-kibana.sh"
