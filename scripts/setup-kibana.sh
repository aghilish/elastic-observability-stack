#!/bin/bash
# Create Kibana data views for observability data

KIBANA_URL="${KIBANA_URL:-http://localhost:5601}"

echo "🔧 Setting up Kibana data views..."

# Wait for Kibana to be ready
echo -n "Waiting for Kibana... "
for i in {1..30}; do
    if curl -s "$KIBANA_URL/api/status" > /dev/null 2>&1; then
        echo "Ready"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "Timeout"
        exit 1
    fi
    sleep 2
done

# Create Traces data view
echo -n "Creating Traces data view... "
curl -s -X POST "$KIBANA_URL/api/data_views/data_view" \
  -H "kbn-xsrf: true" \
  -H "Content-Type: application/json" \
  -d '{
    "data_view": {
      "title": "traces-*",
      "name": "Traces",
      "timeFieldName": "@timestamp"
    }
  }' > /dev/null 2>&1 && echo "✅" || echo "⚠️ (may already exist)"

# Create Metrics data view
echo -n "Creating Metrics data view... "
curl -s -X POST "$KIBANA_URL/api/data_views/data_view" \
  -H "kbn-xsrf: true" \
  -H "Content-Type: application/json" \
  -d '{
    "data_view": {
      "title": "metrics-*",
      "name": "Metrics",
      "timeFieldName": "@timestamp"
    }
  }' > /dev/null 2>&1 && echo "✅" || echo "⚠️ (may already exist)"

# Create Logs data view
echo -n "Creating Logs data view... "
curl -s -X POST "$KIBANA_URL/api/data_views/data_view" \
  -H "kbn-xsrf: true" \
  -H "Content-Type: application/json" \
  -d '{
    "data_view": {
      "title": "logs-*",
      "name": "Logs",
      "timeFieldName": "@timestamp"
    }
  }' > /dev/null 2>&1 && echo "✅" || echo "⚠️ (may already exist)"

echo ""
echo "✅ Data views created successfully!"
echo ""
echo "📊 Next steps:"
echo "   1. Open Kibana: $KIBANA_URL"
echo "   2. Go to Analytics > Discover"
echo "   3. Select a data view (Traces, Metrics, or Logs)"
echo "   4. For APM: Go to Observability > APM > Services"
