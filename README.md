# Elastic Observability Stack

A complete local observability environment with Elasticsearch, Kibana, and OpenTelemetry Collector for development and testing.

## Features

- **Elasticsearch 8.x** - Single-node cluster for search and analytics
- **Kibana** - Visualization, APM UI, and log exploration
- **OpenTelemetry Collector** - Multi-signal collection (traces, metrics, logs)
- **Health Checks** - Automatic service health verification
- **Easy Setup** - Single command startup with scripts

## Architecture

```
Your Application
      │
      │ OTLP (gRPC :4317 / HTTP :4318)
      ▼
┌─────────────────────┐
│  OTel Collector     │
│  - Batch processing │
│  - Resource enrichment │
│  - ElasticAPM proc  │
└─────────┬───────────┘
          │
          ▼
┌─────────────────────┐
│   Elasticsearch     │◄──── curl localhost:9200
│   (localhost:9200)  │
└─────────┬───────────┘
          │
          ▼
┌─────────────────────┐
│      Kibana         │◄──── http://localhost:5601
│  - APM Service Map  │
│  - Discover         │
│  - Dashboards       │
└─────────────────────┘
```

## Quick Start

```bash
# Clone the repository
git clone https://github.com/aghilish/elastic-observability-stack.git
cd elastic-observability-stack

# Start the stack
./scripts/start.sh

# Create data views in Kibana
./scripts/setup-kibana.sh
```

### Access Points

| Service | URL | Purpose |
|---------|-----|---------|
| Kibana | http://localhost:5601 | Visualization & APM |
| Elasticsearch | http://localhost:9200 | API & search |
| OTLP gRPC | localhost:4317 | Application telemetry |
| OTLP HTTP | http://localhost:4318 | Application telemetry |

## Sending Telemetry

### Configure Your Application

Point your OpenTelemetry SDK to the collector:

```bash
# Environment variables
OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317
OTEL_EXPORTER_OTLP_PROTOCOL=grpc
```

### Test with cURL

```bash
# Send a test log
curl -X POST http://localhost:4318/v1/logs \
  -H "Content-Type: application/json" \
  -d '{
    "resourceLogs": [{
      "resource": {
        "attributes": [{"key": "service.name", "value": {"stringValue": "test"}}]
      },
      "scopeLogs": [{
        "logRecords": [{
          "body": {"stringValue": "Hello World!"},
          "severityText": "INFO"
        }]
      }]
    }]
  }'
```

## Configuration

### Minimal Setup (Less Resources)

```bash
docker compose -f docker-compose.minimal.yml up -d
```

### Custom Collector Config

Edit `otel-collector-config.yaml` to customize:
- Sampling rates
- Additional processors
- Different export destinations

## Scripts

| Script | Purpose |
|--------|---------|
| `./scripts/start.sh` | Start stack with health checks |
| `./scripts/stop.sh` | Stop stack gracefully |
| `./scripts/health-check.sh` | Check service status |
| `./scripts/setup-kibana.sh` | Create data views |

## Viewing Data in Kibana

1. **Traces**: Observability → APM → Services
2. **Logs**: Analytics → Discover → Select "Logs" data view
3. **Metrics**: Analytics → Discover → Select "Metrics" data view

## Requirements

- Docker Desktop 4.0+ or Docker Engine 20.10+
- 4GB+ RAM available for Docker
- Ports 5601, 9200, 4317, 4318 available

## Troubleshooting

See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) for common issues.

Quick checks:
```bash
# Service health
./scripts/health-check.sh

# View logs
docker compose logs -f

# Reset everything
docker compose down -v
```

## License

MIT License - See [LICENSE](LICENSE) for details.
