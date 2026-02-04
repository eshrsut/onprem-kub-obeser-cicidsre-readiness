#!/bin/bash
# Health check script for applications

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
NAMESPACE="${NAMESPACE:-default}"
TIMEOUT="${TIMEOUT:-10}"

echo "=== Health Check Report ==="
echo "Namespace: $NAMESPACE"
echo "Timestamp: $(date)"
echo ""

# Function to check HTTP endpoint
check_http_endpoint() {
    local url=$1
    local name=$2
    
    response=$(curl -s -o /dev/null -w "%{http_code}" --max-time $TIMEOUT "$url" || echo "000")
    
    if [ "$response" == "200" ]; then
        echo -e "${GREEN}✓${NC} $name is healthy (HTTP $response)"
        return 0
    else
        echo -e "${RED}✗${NC} $name is unhealthy (HTTP $response)"
        return 1
    fi
}

# Function to check Kubernetes pod
check_pod() {
    local pod_name=$1
    local namespace=$2
    
    status=$(kubectl get pod "$pod_name" -n "$namespace" -o jsonpath='{.status.phase}' 2>/dev/null || echo "NotFound")
    
    if [ "$status" == "Running" ]; then
        echo -e "${GREEN}✓${NC} Pod $pod_name is $status"
        return 0
    else
        echo -e "${RED}✗${NC} Pod $pod_name is $status"
        return 1
    fi
}

# Check Kubernetes cluster
echo "=== Kubernetes Cluster ==="
nodes=$(kubectl get nodes --no-headers 2>/dev/null | wc -l)
if [ "$nodes" -gt 0 ]; then
    echo -e "${GREEN}✓${NC} Cluster has $nodes node(s)"
else
    echo -e "${RED}✗${NC} No nodes found"
fi

# Check pods in namespace
echo ""
echo "=== Pods in $NAMESPACE ==="
pods=$(kubectl get pods -n "$NAMESPACE" --no-headers 2>/dev/null | awk '{print $1}')
if [ -z "$pods" ]; then
    echo -e "${YELLOW}⚠${NC} No pods found in namespace $NAMESPACE"
else
    for pod in $pods; do
        check_pod "$pod" "$NAMESPACE"
    done
fi

# Check services
echo ""
echo "=== Services in $NAMESPACE ==="
services=$(kubectl get svc -n "$NAMESPACE" --no-headers 2>/dev/null | awk '{print $1}')
if [ -z "$services" ]; then
    echo -e "${YELLOW}⚠${NC} No services found in namespace $NAMESPACE"
else
    for svc in $services; do
        endpoints=$(kubectl get endpoints "$svc" -n "$NAMESPACE" -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null || echo "")
        if [ -n "$endpoints" ]; then
            echo -e "${GREEN}✓${NC} Service $svc has endpoints"
        else
            echo -e "${RED}✗${NC} Service $svc has no endpoints"
        fi
    done
fi

# Check application health endpoints (if configured)
echo ""
echo "=== Application Health Endpoints ==="
if [ -n "$HEALTH_ENDPOINTS" ]; then
    IFS=',' read -ra ENDPOINTS <<< "$HEALTH_ENDPOINTS"
    for endpoint in "${ENDPOINTS[@]}"; do
        IFS='|' read -ra PARTS <<< "$endpoint"
        check_http_endpoint "${PARTS[1]}" "${PARTS[0]}"
    done
fi

# Summary
echo ""
echo "=== Summary ==="
failed_checks=$(grep -c "✗" <<< "$(cat)" || echo "0")
if [ "$failed_checks" -eq 0 ]; then
    echo -e "${GREEN}All checks passed${NC}"
    exit 0
else
    echo -e "${RED}$failed_checks check(s) failed${NC}"
    exit 1
fi
