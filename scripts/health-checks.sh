#!/bin/bash
# Comprehensive health check script

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "=== Comprehensive Health Check ==="
echo "Timestamp: $(date)"
echo ""

# Check Kubernetes cluster
echo "=== Kubernetes Cluster ==="
if kubectl cluster-info &>/dev/null; then
    echo -e "${GREEN}✓${NC} Kubernetes cluster is accessible"
    
    # Check nodes
    nodes=$(kubectl get nodes --no-headers 2>/dev/null | wc -l)
    ready_nodes=$(kubectl get nodes --no-headers 2>/dev/null | grep -c Ready || echo "0")
    echo "  Total nodes: $nodes"
    echo "  Ready nodes: $ready_nodes"
    
    if [ "$nodes" -eq "$ready_nodes" ] && [ "$nodes" -gt 0 ]; then
        echo -e "${GREEN}✓${NC} All nodes are ready"
    else
        echo -e "${RED}✗${NC} Some nodes are not ready"
    fi
else
    echo -e "${RED}✗${NC} Cannot access Kubernetes cluster"
    exit 1
fi

# Check namespaces
echo ""
echo "=== Namespaces ==="
namespaces=("keycloak" "vault" "databases" "monitoring" "default")
for ns in "${namespaces[@]}"; do
    if kubectl get namespace "$ns" &>/dev/null; then
        echo -e "${GREEN}✓${NC} Namespace $ns exists"
    else
        echo -e "${YELLOW}⚠${NC} Namespace $ns does not exist"
    fi
done

# Check pods
echo ""
echo "=== Pod Status ==="
for ns in "${namespaces[@]}"; do
    if kubectl get namespace "$ns" &>/dev/null; then
        pods=$(kubectl get pods -n "$ns" --no-headers 2>/dev/null | wc -l)
        running=$(kubectl get pods -n "$ns" --no-headers 2>/dev/null | grep -c Running || echo "0")
        echo "  Namespace $ns: $running/$pods pods running"
    fi
done

# Check services
echo ""
echo "=== Services ==="
for ns in "${namespaces[@]}"; do
    if kubectl get namespace "$ns" &>/dev/null; then
        services=$(kubectl get svc -n "$ns" --no-headers 2>/dev/null | wc -l)
        if [ "$services" -gt 0 ]; then
            echo -e "${GREEN}✓${NC} Namespace $ns has $services service(s)"
        fi
    fi
done

# Check databases
echo ""
echo "=== Databases ==="
if kubectl get pod -n databases mongodb-0 &>/dev/null; then
    echo -e "${GREEN}✓${NC} MongoDB pod exists"
else
    echo -e "${YELLOW}⚠${NC} MongoDB pod not found"
fi

if kubectl get pod -n databases postgresql-0 &>/dev/null; then
    echo -e "${GREEN}✓${NC} PostgreSQL pod exists"
else
    echo -e "${YELLOW}⚠${NC} PostgreSQL pod not found"
fi

# Check observability stack
echo ""
echo "=== Observability Stack ==="
if kubectl get pod -n monitoring -l app.kubernetes.io/name=prometheus &>/dev/null; then
    echo -e "${GREEN}✓${NC} Prometheus is running"
else
    echo -e "${YELLOW}⚠${NC} Prometheus not found"
fi

if kubectl get pod -n monitoring -l app.kubernetes.io/name=grafana &>/dev/null; then
    echo -e "${GREEN}✓${NC} Grafana is running"
else
    echo -e "${YELLOW}⚠${NC} Grafana not found"
fi

if kubectl get pod -n monitoring -l app=opentelemetry-collector &>/dev/null; then
    echo -e "${GREEN}✓${NC} OpenTelemetry Collector is running"
else
    echo -e "${YELLOW}⚠${NC} OpenTelemetry Collector not found"
fi

echo ""
echo "=== Health Check Complete ==="
