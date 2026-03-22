#!/bin/bash
# Stop the Elastic Observability Stack gracefully

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

echo "🛑 Stopping Elastic Observability Stack..."

# Stop and remove containers
docker compose down

echo "✅ Stack stopped successfully"
echo ""
echo "💡 Data is preserved in Docker volumes."
echo "   To remove all data: docker compose down -v"
