# Setup Guide

## Prerequisites

- Docker Desktop or Docker Engine with Compose V2
- At least 4GB RAM available for Docker
- Ports 5601, 9200, 4317, 4318 available

## Quick Start

```bash
# Clone the repository
git clone https://github.com/aghilish/elastic-observability-stack.git
cd elastic-observability-stack

# Start the stack
./scripts/start.sh

# Or manually:
docker compose up -d
```

## Accessing Services

| Service | URL | Description |
|---------|-----|-------------|
| Kibana | http://localhost:5601 | Visualization & APM |
| Elasticsearch | http://localhost:9200 | Search & analytics |
| OTLP gRPC | localhost:4317 | Traces, metrics, logs |
| OTLP HTTP | http://localhost:4318 | Traces, metrics, logs |

## Sending Telemetry Data

### From .NET Application

```csharp
builder.Services.AddOpenTelemetry()
    .WithTracing(tracing => tracing
        .AddAspNetCoreInstrumentation()
        .AddOtlpExporter(options => {
            options.Endpoint = new Uri("http://localhost:4317");
        }));
```

### From Node.js Application

```javascript
const { NodeTracerProvider } = require('@opentelemetry/sdk-trace-node');
const { OTLPTraceExporter } = require('@opentelemetry/exporter-trace-otlp-grpc');

const exporter = new OTLPTraceExporter({
  url: 'http://localhost:4317',
});
```

### From Python Application

```python
from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter

exporter = OTLPSpanExporter(endpoint="localhost:4317", insecure=True)
```

### Test with cURL

Send a test log:

```bash
curl -X POST http://localhost:4318/v1/logs \
  -H "Content-Type: application/json" \
  -d '{
    "resourceLogs": [{
      "resource": {
        "attributes": [{"key": "service.name", "value": {"stringValue": "test-service"}}]
      },
      "scopeLogs": [{
        "logRecords": [{
          "timeUnixNano": "'$(date +%s)000000000'",
          "body": {"stringValue": "Hello from test!"},
          "severityText": "INFO"
        }]
      }]
    }]
  }'
```

## Viewing Data in Kibana

1. Open http://localhost:5601
2. Run `./scripts/setup-kibana.sh` to create data views
3. Go to **Analytics > Discover** to see logs
4. Go to **Observability > APM > Services** to see traces

## Resource Requirements

### Default Configuration

- Elasticsearch: 2GB heap
- Kibana: ~1GB
- OTel Collector: ~200MB

### Minimal Configuration

Use `docker-compose.minimal.yml` for lower resource usage:

```bash
docker compose -f docker-compose.minimal.yml up -d
```

## Stopping the Stack

```bash
./scripts/stop.sh

# Or manually:
docker compose down

# To remove all data:
docker compose down -v
```
