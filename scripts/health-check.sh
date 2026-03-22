#!/bin/bash
# Check health status of all services

echo "🔍 Checking service health..."
echo ""

# Check Elasticsearch
echo -n "Elasticsearch (localhost:9200): "
if curl -s http://localhost:9200/_cluster/health 2>/dev/null | grep -q '"status"'; then
    STATUS=$(curl -s http://localhost:9200/_cluster/health | grep -o '"status":"[^"]*"' | cut -d'"' -f4)
    case $STATUS in
        green)  echo "✅ Healthy (green)" ;;
        yellow) echo "⚠️  Degraded (yellow)" ;;
        red)    echo "❌ Unhealthy (red)" ;;
        *)      echo "❓ Unknown status: $STATUS" ;;
    esac
else
    echo "❌ Not responding"
fi

# Check Kibana
echo -n "Kibana (localhost:5601): "
if curl -s http://localhost:5601/api/status 2>/dev/null | grep -q '"overall"'; then
    STATUS=$(curl -s http://localhost:5601/api/status | grep -o '"level":"[^"]*"' | head -1 | cut -d'"' -f4)
    case $STATUS in
        available) echo "✅ Healthy" ;;
        degraded)  echo "⚠️  Degraded" ;;
        *)         echo "❓ Status: $STATUS" ;;
    esac
else
    echo "❌ Not responding"
fi

# Check OTel Collector
echo -n "OTel Collector (localhost:4317): "
if curl -s http://localhost:8888/metrics 2>/dev/null | grep -q 'otelcol_process_uptime'; then
    echo "✅ Healthy"
else
    echo "❌ Not responding"
fi

echo ""

# Check indices
echo "📊 Elasticsearch Indices:"
curl -s "http://localhost:9200/_cat/indices?v&h=index,docs.count,store.size" 2>/dev/null | grep -E "(traces|metrics|logs)" | head -10

echo ""
echo "💡 Tip: Run 'docker compose logs -f <service>' to view logs"
