# SLO/SLA Definitions and Operational Processes

## Service Level Objectives (SLOs)

### Infrastructure SLOs

#### Kubernetes Cluster Availability
- **Target**: 99.9% uptime (8.76 hours downtime/year)
- **Measurement**: Cluster API server availability
- **Monitoring**: Prometheus uptime metric
- **Alerting**: Alert if availability drops below 99.5%

#### Node Availability
- **Target**: 99.5% uptime per node
- **Measurement**: Node Ready status
- **Monitoring**: Kubernetes node metrics
- **Alerting**: Alert if node is NotReady for > 5 minutes

### Application SLOs

#### Application Availability
- **Target**: 99.9% uptime (43.8 minutes downtime/month)
- **Measurement**: HTTP 200 responses / Total requests
- **Monitoring**: Application health endpoints
- **Alerting**: Alert if availability drops below 99.5%

#### API Response Time
- **Target**: P95 latency < 500ms, P99 latency < 1000ms
- **Measurement**: Response time percentiles
- **Monitoring**: Prometheus histogram metrics
- **Alerting**: Alert if P95 > 1000ms or P99 > 2000ms

#### Error Rate
- **Target**: < 0.1% error rate (5xx errors)
- **Measurement**: 5xx errors / Total requests
- **Monitoring**: HTTP status code metrics
- **Alerting**: Alert if error rate > 0.5%

### Database SLOs

#### Database Availability
- **MongoDB**: 99.9% uptime
- **PostgreSQL**: 99.9% uptime
- **Measurement**: Database connection success rate
- **Monitoring**: Database exporter metrics
- **Alerting**: Alert if database is unreachable

#### Database Query Performance
- **Target**: P95 query time < 100ms, P99 < 500ms
- **Measurement**: Query execution time
- **Monitoring**: Database slow query logs
- **Alerting**: Alert if P95 > 500ms

#### Database Replication Lag
- **Target**: < 1 second replication lag
- **Measurement**: Replica lag metrics
- **Monitoring**: Database replication status
- **Alerting**: Alert if lag > 5 seconds

### Observability SLOs

#### Metrics Collection
- **Target**: 99.9% metric collection success rate
- **Measurement**: Scraped metrics / Expected metrics
- **Monitoring**: Prometheus scrape metrics
- **Alerting**: Alert if collection rate < 95%

#### Alert Delivery
- **Target**: 99.9% alert delivery success rate
- **Measurement**: Delivered alerts / Generated alerts
- **Monitoring**: AlertManager metrics
- **Alerting**: Alert if delivery rate < 95%

## Service Level Agreements (SLAs)

### Infrastructure SLA

#### Uptime Commitment
- **Tier 1 (Critical)**: 99.9% uptime
- **Tier 2 (Important)**: 99.5% uptime
- **Tier 3 (Standard)**: 99.0% uptime

#### Response Time Commitments
- **P0 (Critical)**: 15 minutes response time
- **P1 (High)**: 1 hour response time
- **P2 (Medium)**: 4 hours response time
- **P3 (Low)**: 1 business day response time

#### Resolution Time Commitments
- **P0 (Critical)**: 4 hours resolution time
- **P1 (High)**: 8 hours resolution time
- **P2 (Medium)**: 24 hours resolution time
- **P3 (Low)**: 3 business days resolution time

### Support SLA

#### Support Hours
- **Production**: 24/7 support
- **Staging**: Business hours (9 AM - 5 PM, Mon-Fri)
- **Development**: Business hours

#### Escalation Path
1. **Level 1**: On-call engineer (15 minutes)
2. **Level 2**: Senior engineer (1 hour)
3. **Level 3**: Engineering manager (2 hours)
4. **Level 4**: CTO (4 hours)

## Custom Metrics Definitions

### Application Metrics

#### Request Metrics
```yaml
# Example: HTTP request metrics
http_requests_total:
  type: counter
  description: Total number of HTTP requests
  labels:
    - method
    - endpoint
    - status_code

http_request_duration_seconds:
  type: histogram
  description: HTTP request duration in seconds
  buckets: [0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10]
  labels:
    - method
    - endpoint
```

#### Business Metrics
```yaml
# Example: Business-specific metrics
orders_processed_total:
  type: counter
  description: Total number of orders processed
  labels:
    - status
    - payment_method

order_processing_duration_seconds:
  type: histogram
  description: Order processing time
  buckets: [1, 5, 10, 30, 60, 120, 300]
```

### Infrastructure Metrics

#### Resource Metrics
```yaml
# CPU utilization
node_cpu_usage_percent:
  type: gauge
  description: CPU usage percentage per node
  labels:
    - node
    - instance

# Memory utilization
node_memory_usage_percent:
  type: gauge
  description: Memory usage percentage per node
  labels:
    - node
    - instance

# Disk usage
node_disk_usage_percent:
  type: gauge
  description: Disk usage percentage per node
  labels:
    - node
    - device
```

#### Kubernetes Metrics
```yaml
# Pod status
kube_pod_status_phase:
  type: gauge
  description: Pod phase status
  labels:
    - namespace
    - pod
    - phase

# Deployment replicas
kube_deployment_status_replicas:
  type: gauge
  description: Number of replicas per deployment
  labels:
    - namespace
    - deployment
```

## Performance Monitoring Endpoints

### Health Check Endpoints

#### Application Health Endpoint
```go
// Example: Go health check endpoint
package main

import (
    "encoding/json"
    "net/http"
    "time"
)

type HealthStatus struct {
    Status    string            `json:"status"`
    Timestamp time.Time         `json:"timestamp"`
    Checks    map[string]string `json:"checks"`
}

func healthHandler(w http.ResponseWriter, r *http.Request) {
    status := HealthStatus{
        Status:    "healthy",
        Timestamp: time.Now(),
        Checks: map[string]string{
            "database": checkDatabase(),
            "cache":    checkCache(),
            "external": checkExternalAPI(),
        },
    }

    // If any check fails, set status to unhealthy
    for _, check := range status.Checks {
        if check != "ok" {
            status.Status = "unhealthy"
            w.WriteHeader(http.StatusServiceUnavailable)
            break
        }
    }

    w.Header().Set("Content-Type", "application/json")
    json.NewEncoder(w).Encode(status)
}
```

#### Readiness Endpoint
```go
func readinessHandler(w http.ResponseWriter, r *http.Request) {
    // Check if application is ready to serve traffic
    if isReady() {
        w.WriteHeader(http.StatusOK)
        w.Write([]byte("ready"))
    } else {
        w.WriteHeader(http.StatusServiceUnavailable)
        w.Write([]byte("not ready"))
    }
}
```

#### Liveness Endpoint
```go
func livenessHandler(w http.ResponseWriter, r *http.Request) {
    // Simple liveness check
    w.WriteHeader(http.StatusOK)
    w.Write([]byte("alive"))
}
```

### Metrics Endpoint

```go
// Prometheus metrics endpoint
import (
    "github.com/prometheus/client_golang/prometheus"
    "github.com/prometheus/client_golang/prometheus/promhttp"
)

func metricsHandler() http.Handler {
    return promhttp.Handler()
}

// Register custom metrics
var (
    requestsTotal = prometheus.NewCounterVec(
        prometheus.CounterOpts{
            Name: "http_requests_total",
            Help: "Total number of HTTP requests",
        },
        []string{"method", "endpoint", "status"},
    )

    requestDuration = prometheus.NewHistogramVec(
        prometheus.HistogramOpts{
            Name:    "http_request_duration_seconds",
            Help:    "HTTP request duration",
            Buckets: prometheus.DefBuckets,
        },
        []string{"method", "endpoint"},
    )
)

func init() {
    prometheus.MustRegister(requestsTotal)
    prometheus.MustRegister(requestDuration)
}
```

## Log Collection Strategy

### Log Levels

- **DEBUG**: Detailed information for debugging
- **INFO**: General informational messages
- **WARN**: Warning messages for potential issues
- **ERROR**: Error messages for failures
- **FATAL**: Critical errors causing application shutdown

### Log Collection Architecture

```
Application Pods
    ↓
OpenTelemetry Collector (DaemonSet)
    ↓
    ├──→ Loki (Log Aggregation)
    ├──→ Elasticsearch (Optional)
    └──→ File Storage (Backup)
    ↓
Grafana (Log Visualization)
```

### Log Retention Policy

- **Application Logs**: 30 days
- **Access Logs**: 90 days
- **Audit Logs**: 1 year
- **Security Logs**: 2 years

### Log Collection Configuration

```yaml
# OpenTelemetry Collector configuration
receivers:
  filelog:
    include:
      - /var/log/app/*.log
    operators:
      - type: json_parser
        id: parser-json
      - type: add
        field: source
        value: application

exporters:
  loki:
    endpoint: http://loki.monitoring.svc.cluster.local:3100
    labels:
      resource:
        pod_name: "EXPR($.pod_name)"
        namespace: "EXPR($.namespace)"
```

## ITIL Operational Processes

### Incident Management

#### Process Flow
1. **Incident Detection**: Automated or manual
2. **Incident Logging**: Create ticket with details
3. **Incident Categorization**: Assign category and priority
4. **Initial Response**: Acknowledge and investigate
5. **Incident Resolution**: Fix and verify
6. **Incident Closure**: Document and close ticket

#### Roles and Responsibilities
- **Incident Manager**: Oversees incident process
- **On-Call Engineer**: First responder
- **Subject Matter Expert**: Technical resolution
- **Change Manager**: Coordinates changes

### Problem Management

#### Process Flow
1. **Problem Identification**: From incidents or proactive
2. **Problem Logging**: Create problem ticket
3. **Problem Analysis**: Root cause analysis
4. **Solution Development**: Design fix
5. **Solution Implementation**: Deploy fix
6. **Problem Closure**: Verify and document

#### Root Cause Analysis (RCA)
- **5 Whys**: Iterative questioning
- **Fishbone Diagram**: Cause and effect analysis
- **Timeline Analysis**: Chronological event review

### Change Management

#### Change Types
- **Standard Change**: Pre-approved, low risk
- **Normal Change**: Requires approval
- **Emergency Change**: Urgent, post-approval

#### Change Process
1. **Change Request**: Document change
2. **Change Assessment**: Risk and impact analysis
3. **Change Approval**: CAB (Change Advisory Board) review
4. **Change Planning**: Schedule and prepare
5. **Change Implementation**: Execute change
6. **Change Review**: Post-implementation review

#### Change Advisory Board (CAB)
- **Members**: Engineering leads, SRE, Security, Operations
- **Meetings**: Weekly or as needed
- **Responsibilities**: Review and approve changes

### Release Management

#### Release Types
- **Major Release**: Significant changes, version bump
- **Minor Release**: New features, backward compatible
- **Patch Release**: Bug fixes, security patches

#### Release Process
1. **Release Planning**: Schedule and scope
2. **Release Build**: Compile and package
3. **Release Testing**: QA and integration tests
4. **Release Deployment**: Deploy to environments
5. **Release Verification**: Post-deployment checks
6. **Release Communication**: Notify stakeholders

### Configuration Management

#### Configuration Items (CIs)
- **Infrastructure**: Servers, networks, storage
- **Software**: Applications, databases, middleware
- **Documentation**: Runbooks, procedures, diagrams

#### CMDB (Configuration Management Database)
- **Purpose**: Track all CIs and relationships
- **Updates**: Automated where possible
- **Audits**: Regular verification

### Service Level Management

#### SLM Process
1. **SLA Definition**: Define service levels
2. **SLA Monitoring**: Track metrics
3. **SLA Reporting**: Monthly reports
4. **SLA Review**: Quarterly reviews
5. **SLA Improvement**: Continuous improvement

#### SLA Reporting Template
```
Service Level Report - [Month] [Year]

Service: [Service Name]
SLO Target: [Target]
Actual Performance: [Actual]
Status: [Met/Not Met]

Metrics:
- Availability: [%]
- Response Time: [ms]
- Error Rate: [%]

Incidents:
- Total Incidents: [count]
- P0 Incidents: [count]
- P1 Incidents: [count]

Improvements:
- [Action items]
```

## Operational Dashboards

### Executive Dashboard
- Service availability overview
- Incident summary
- SLA compliance
- Resource utilization

### Operations Dashboard
- Real-time service status
- Active incidents
- Recent deployments
- System health metrics

### Development Dashboard
- Application performance
- Error rates
- Deployment frequency
- Feature usage

## Continuous Improvement

### Metrics Review
- **Frequency**: Weekly
- **Participants**: SRE team, Engineering leads
- **Focus**: SLO performance, trends, improvements

### Post-Incident Reviews
- **Frequency**: Within 48 hours of P0/P1 incidents
- **Participants**: Incident responders, stakeholders
- **Output**: Action items, runbook updates

### Quarterly Business Reviews
- **Frequency**: Quarterly
- **Participants**: All stakeholders
- **Focus**: SLA performance, roadmap, improvements
