# Troubleshooting Guide

## Common Issues

### Elasticsearch won't start

**Symptom:** Container exits immediately or health check fails

**Solutions:**

1. Check available memory:
   ```bash
   docker stats
   ```
   Elasticsearch needs at least 2GB. Reduce heap size if needed:
   ```yaml
   environment:
     - "ES_JAVA_OPTS=-Xms1g -Xmx1g"
   ```

2. Check vm.max_map_count (Linux):
   ```bash
   sudo sysctl -w vm.max_map_count=262144
   ```

3. Check Docker Desktop memory allocation (macOS/Windows):
   - Docker Desktop > Settings > Resources > Memory: 4GB+

### Kibana shows "Elasticsearch unavailable"

**Symptom:** Kibana UI shows error connecting to Elasticsearch

**Solutions:**

1. Check Elasticsearch is healthy:
   ```bash
   curl http://localhost:9200/_cluster/health
   ```

2. Check container logs:
   ```bash
   docker compose logs elasticsearch
   docker compose logs kibana
   ```

3. Wait longer - Kibana may timeout before ES is ready:
   ```bash
   docker compose restart kibana
   ```

### OTel Collector not receiving data

**Symptom:** No traces/metrics appear in Kibana

**Solutions:**

1. Verify collector is running:
   ```bash
   curl http://localhost:8888/metrics
   ```

2. Check collector logs:
   ```bash
   docker compose logs otel-collector
   ```

3. Enable debug output in config:
   ```yaml
   exporters:
     debug:
       verbosity: detailed
   ```

4. Test OTLP endpoint:
   ```bash
   # Send test log via HTTP
   curl -X POST http://localhost:4318/v1/logs \
     -H "Content-Type: application/json" \
     -d '{"resourceLogs":[{"scopeLogs":[{"logRecords":[{"body":{"stringValue":"test"}}]}]}]}'
   ```

### Port already in use

**Symptom:** `Error: bind: address already in use`

**Solutions:**

1. Find what's using the port:
   ```bash
   lsof -i :9200
   lsof -i :5601
   ```

2. Change ports in docker-compose.yml:
   ```yaml
   ports:
     - "9201:9200"  # Changed from 9200
   ```

### Data not appearing in Kibana

**Symptom:** Data views show "No results found"

**Solutions:**

1. Check if indices exist:
   ```bash
   curl "http://localhost:9200/_cat/indices?v"
   ```

2. Create data views:
   ```bash
   ./scripts/setup-kibana.sh
   ```

3. Verify time range in Kibana (top right) - expand to "Last 24 hours" or more

### High memory usage

**Symptom:** Docker or host running out of memory

**Solutions:**

1. Use minimal configuration:
   ```bash
   docker compose down
   docker compose -f docker-compose.minimal.yml up -d
   ```

2. Reduce Elasticsearch heap:
   ```yaml
   environment:
     - "ES_JAVA_OPTS=-Xms512m -Xmx512m"
   ```

3. Limit collector memory in config:
   ```yaml
   processors:
     memory_limiter:
       limit_mib: 200
   ```

## Viewing Logs

```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f elasticsearch
docker compose logs -f kibana
docker compose logs -f otel-collector
```

## Resetting Everything

```bash
# Stop and remove all containers and volumes
docker compose down -v

# Remove images (force fresh pull)
docker compose down --rmi all

# Start fresh
docker compose up -d
```

## Health Check Script

Run the built-in health check:

```bash
./scripts/health-check.sh
```

This will show the status of all services and any issues.
