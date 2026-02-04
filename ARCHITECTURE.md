# Architecture Documentation

## System Architecture Overview

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         On-Premises VMware Environment                       │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                        Management Layer                            │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                    │    │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐            │    │
│  │  │   GitLab     │  │   Ansible    │  │   Terraform  │            │    │
│  │  │   CI/CD      │  │  Controller  │  │   Runner     │            │    │
│  │  │              │  │              │  │              │            │    │
│  │  │ - Pipelines  │  │ - Playbooks  │  │ - State Mgmt │            │    │
│  │  │ - Registry   │  │ - Roles      │  │ - Provision  │            │    │
│  │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘            │    │
│  │         │                  │                  │                    │    │
│  │         └──────────────────┼──────────────────┘                    │    │
│  │                            │                                        │    │
│  └────────────────────────────┼────────────────────────────────────────┘    │
│                               │                                              │
│  ┌────────────────────────────┼──────────────────────────────────────────┐  │
│  │                            │        Kubernetes Cluster (Rancher)      │  │
│  ├────────────────────────────┼──────────────────────────────────────────┤  │
│  │                            │                                           │  │
│  │  ┌─────────────────────────────────────────────────────────────────┐ │  │
│  │  │                    Control Plane Nodes                          │ │  │
│  │  │  ┌──────────┐  ┌──────────┐  ┌──────────┐                      │ │  │
│  │  │  │  etcd    │  │  API     │  │ Scheduler│                      │ │  │
│  │  │  │          │  │ Server   │  │          │                      │ │  │
│  │  │  └──────────┘  └──────────┘  └──────────┘                      │ │  │
│  │  └─────────────────────────────────────────────────────────────────┘ │  │
│  │                                                                       │  │
│  │  ┌─────────────────────────────────────────────────────────────────┐ │  │
│  │  │                    Worker Nodes                                 │ │  │
│  │  │  ┌──────────┐  ┌──────────┐  ┌──────────┐                      │ │  │
│  │  │  │  Kubelet │  │ Container│  │   CNI    │                      │ │  │
│  │  │  │          │  │ Runtime  │  │          │                      │ │  │
│  │  │  └──────────┘  └──────────┘  └──────────┘                      │ │  │
│  │  └─────────────────────────────────────────────────────────────────┘ │  │
│  │                                                                       │  │
│  │  ┌─────────────────────────────────────────────────────────────────┐ │  │
│  │  │              Platform Services (System Namespace)               │ │  │
│  │  ├─────────────────────────────────────────────────────────────────┤ │  │
│  │  │                                                                 │ │  │
│  │  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐        │ │  │
│  │  │  │   Keycloak   │  │   Vault      │  │   Rancher     │        │ │  │
│  │  │  │              │  │              │  │   Manager     │        │ │  │
│  │  │  │ - Auth       │  │ - Secrets    │  │ - UI          │        │ │  │
│  │  │  │ - SSO        │  │ - Encryption │  │ - API         │        │ │  │
│  │  │  │ - RBAC       │  │ - PKI        │  │ - Projects    │        │ │  │
│  │  │  └──────────────┘  └──────────────┘  └──────────────┘        │ │  │
│  │  │                                                                 │ │  │
│  │  │  ┌──────────────────────────────────────────────────────────┐  │ │  │
│  │  │  │            Observability Stack                           │  │ │  │
│  │  │  ├──────────────────────────────────────────────────────────┤  │ │  │
│  │  │  │                                                           │  │ │  │
│  │  │  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │  │ │  │
│  │  │  │  │ OpenTelemetry│  │  Prometheus  │  │   Grafana     │  │  │ │  │
│  │  │  │  │              │  │              │  │              │  │  │ │  │
│  │  │  │  │ - Collector  │  │ - Scraper    │  │ - Dashboards  │  │  │ │  │
│  │  │  │  │ - Exporter   │  │ - Storage    │  │ - Alerts      │  │  │ │  │
│  │  │  │  │ - Traces     │  │ - Rules      │  │ - Visualization│ │  │ │  │
│  │  │  │  └──────────────┘  └──────────────┘  └──────────────┘  │  │ │  │
│  │  │  │                                                           │  │ │  │
│  │  │  │  ┌──────────────┐                                       │  │ │  │
│  │  │  │  │ AlertManager │                                       │  │ │  │
│  │  │  │  │              │                                       │  │ │  │
│  │  │  │  │ - Routing    │                                       │  │ │  │
│  │  │  │  │ - Grouping   │                                       │  │ │  │
│  │  │  │  │ - Notify     │                                       │  │ │  │
│  │  │  │  └──────────────┘                                       │  │ │  │
│  │  │  └──────────────────────────────────────────────────────────┘  │ │  │
│  │  └─────────────────────────────────────────────────────────────────┘ │  │
│  │                                                                       │  │
│  │  ┌─────────────────────────────────────────────────────────────────┐ │  │
│  │  │              Application Services (App Namespaces)               │ │  │
│  │  ├─────────────────────────────────────────────────────────────────┤ │  │
│  │  │                                                                 │ │  │
│  │  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐        │ │  │
│  │  │  │   App 1      │  │   App 2      │  │   App N      │        │ │  │
│  │  │  │              │  │              │  │              │        │ │  │
│  │  │  │ - Frontend   │  │ - Backend    │  │ - Microsvcs  │        │ │  │
│  │  │  │ - Backend    │  │ - API        │  │ - Workers    │        │ │  │
│  │  │  │ - Workers    │  │ - Services   │  │              │        │ │  │
│  │  │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘        │ │  │
│  │  │         │                  │                  │                │ │  │
│  │  │         └──────────────────┼──────────────────┘                │ │  │
│  │  │                            │                                    │ │  │
│  │  │  ┌─────────────────────────┼─────────────────────────────────┐ │ │  │
│  │  │  │                    Database Layer                         │ │ │  │
│  │  │  ├─────────────────────────┼─────────────────────────────────┤ │ │  │
│  │  │  │                         │                                 │ │ │  │
│  │  │  │  ┌──────────────┐       │       ┌──────────────┐         │ │ │  │
│  │  │  │  │   MongoDB    │       │       │  PostgreSQL  │         │ │ │  │
│  │  │  │  │              │       │       │              │         │ │ │  │
│  │  │  │  │ - ReplicaSet│       │       │ - Primary    │         │ │ │  │
│  │  │  │  │ - Sharding  │       │       │ - Replicas   │         │ │ │  │
│  │  │  │  │ - Backup    │       │       │ - Backup     │         │ │ │  │
│  │  │  │  └──────────────┘       │       └──────────────┘         │ │ │  │
│  │  │  │                         │                                 │ │ │  │
│  │  │  │  ┌─────────────────────────────────────────────────────┐ │ │ │  │
│  │  │  │  │              Persistent Storage                      │ │ │ │  │
│  │  │  │  │  - NFS / Ceph / Local Storage                       │ │ │ │  │
│  │  │  │  └─────────────────────────────────────────────────────┘ │ │ │  │
│  │  │  └──────────────────────────────────────────────────────────┘ │ │  │
│  │  └─────────────────────────────────────────────────────────────────┘ │  │
│  │                                                                       │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
│                                                                              │
└──────────────────────────────────────────────────────────────────────────────┘
```

## Component Details

### 1. Infrastructure Layer

#### VMware vSphere
- **Purpose**: Virtualization platform for all VMs
- **Components**:
  - ESXi hosts
  - vCenter Server
  - vSphere Distributed Switch (VDS)
  - Storage (vSAN or NFS)

#### Virtual Machines
- **GitLab VM**: CI/CD pipeline execution
- **Rancher VM**: Kubernetes cluster management
- **Control VM**: Ansible control node
- **Kubernetes Nodes**: Control plane and worker nodes

### 2. Kubernetes Layer (Rancher)

#### Rancher Management
- **Purpose**: Kubernetes cluster lifecycle management
- **Features**:
  - Multi-cluster management
  - RBAC and policies
  - Project and namespace management
  - Application catalog

#### Cluster Components
- **Control Plane**: etcd, API server, scheduler, controller manager
- **Worker Nodes**: Kubelet, container runtime (containerd), CNI plugin
- **Networking**: Calico or Flannel for pod networking
- **Storage**: CSI drivers for persistent volumes

### 3. Platform Services

#### Keycloak
- **Purpose**: Identity and Access Management (IAM)
- **Features**:
  - Single Sign-On (SSO)
  - OAuth2/OIDC provider
  - User federation
  - Role-based access control (RBAC)
- **Deployment**: StatefulSet with PostgreSQL backend

#### HashiCorp Vault
- **Purpose**: Secrets management
- **Features**:
  - Dynamic secrets
  - Encryption as a service
  - PKI management
  - Audit logging
- **Deployment**: StatefulSet with etcd backend
- **Integration**: Vault Agent Injector for automatic secret injection

### 4. Observability Stack

#### OpenTelemetry
- **Purpose**: Unified observability data collection
- **Components**:
  - Collector: Receives, processes, and exports telemetry data
  - Instrumentation: Auto-instrumentation for applications
  - Exporters: Export to Prometheus, Jaeger, etc.
- **Deployment**: DaemonSet for node-level collection

#### Prometheus
- **Purpose**: Metrics collection and storage
- **Components**:
  - Prometheus Server: Scrapes and stores metrics
  - ServiceMonitor: Kubernetes CRD for service discovery
  - Prometheus Operator: Manages Prometheus instances
- **Storage**: Persistent volume for time-series data

#### Grafana
- **Purpose**: Visualization and dashboards
- **Features**:
  - Pre-built dashboards
  - Custom dashboards
  - Alerting rules
  - Data source integration
- **Deployment**: Deployment with persistent storage

#### AlertManager
- **Purpose**: Alert routing and notification
- **Features**:
  - Alert grouping
  - Deduplication
  - Routing rules
  - Notification channels (Email, Slack, PagerDuty)

### 5. Application Layer

#### Application Services
- **Deployment**: Multiple namespaces per team/project
- **Patterns**: Microservices, monoliths, serverless
- **Scaling**: Horizontal Pod Autoscaler (HPA)
- **Networking**: Ingress controllers (NGINX/Traefik)

#### Databases

**MongoDB**
- **Deployment**: StatefulSet with replica set
- **Storage**: Persistent volumes
- **Backup**: Automated backup jobs
- **Monitoring**: MongoDB Exporter for Prometheus

**PostgreSQL**
- **Deployment**: StatefulSet with primary-replica
- **Storage**: Persistent volumes
- **Backup**: pgBackRest or WAL archiving
- **Monitoring**: PostgreSQL Exporter for Prometheus

### 6. CI/CD Layer

#### GitLab CI/CD
- **Purpose**: Automated build, test, and deployment
- **Components**:
  - GitLab Runner: Executes pipeline jobs
  - Container Registry: Stores Docker images
  - CI/CD Pipelines: Multi-stage workflows
- **Features**:
  - Multi-project pipelines
  - Environment promotion
  - Rollback capabilities
  - Security scanning

## Data Flow

### Application Request Flow
```
User Request
    ↓
Load Balancer / Ingress
    ↓
Application Pod (with OpenTelemetry instrumentation)
    ↓
Database (MongoDB/PostgreSQL)
    ↓
Response
    ↓
Metrics/Traces sent to OpenTelemetry Collector
    ↓
Prometheus (metrics) / Jaeger (traces)
    ↓
Grafana (visualization)
```

### CI/CD Flow
```
Developer Push
    ↓
GitLab CI/CD Pipeline Triggered
    ↓
Build Stage (Docker build)
    ↓
Test Stage (Unit tests, integration tests)
    ↓
Security Scan
    ↓
Deploy to Dev Environment
    ↓
Integration Tests
    ↓
Deploy to Staging (manual approval)
    ↓
Deploy to Production (manual approval)
    ↓
Post-deployment Verification
```

### Observability Flow
```
Application Pods
    ↓
OpenTelemetry Collector (DaemonSet)
    ↓
    ├──→ Prometheus (Metrics)
    ├──→ Jaeger (Traces)
    └──→ Loki (Logs)
    ↓
Grafana (Visualization)
    ↓
AlertManager (Alerts)
    ↓
Notification Channels
```

## Network Architecture

### Network Segments
- **Management Network**: GitLab, Ansible, Terraform runners
- **Kubernetes Network**: Pod and service networking
- **Storage Network**: Database and storage traffic
- **External Network**: Ingress and egress traffic

### Security Zones
- **DMZ**: External-facing services (Ingress)
- **Application Zone**: Application pods
- **Database Zone**: Database instances
- **Management Zone**: Administrative tools

## Storage Architecture

### Storage Classes
- **Fast SSD**: For databases and high IOPS workloads
- **Standard**: For general application storage
- **Archive**: For backup and long-term storage

### Backup Strategy
- **Database**: Daily full backups, hourly incremental
- **Configuration**: Git-based version control
- **Persistent Volumes**: Snapshot-based backups

## High Availability

### Control Plane
- **Multi-master**: 3 control plane nodes
- **etcd**: Clustered with quorum
- **Load Balancing**: HAProxy or keepalived

### Applications
- **Replicas**: Minimum 2 replicas per service
- **Pod Disruption Budgets**: Ensure availability during updates
- **Health Checks**: Liveness and readiness probes

### Databases
- **MongoDB**: Replica set with 3 members
- **PostgreSQL**: Primary-replica with automatic failover

## Security Architecture

### Authentication & Authorization
- **Keycloak**: Centralized authentication
- **Kubernetes RBAC**: Namespace-level permissions
- **Service Accounts**: Pod-level authentication

### Secrets Management
- **Vault**: Centralized secrets storage
- **Kubernetes Secrets**: Encrypted at rest
- **Vault Agent**: Automatic secret injection

### Network Security
- **Network Policies**: Pod-to-pod communication rules
- **TLS**: End-to-end encryption
- **Ingress**: TLS termination

## Scalability Considerations

### Horizontal Scaling
- **Pods**: HPA based on CPU/memory/custom metrics
- **Nodes**: Cluster Autoscaler (if supported)
- **Databases**: Read replicas for read scaling

### Vertical Scaling
- **Resource Limits**: Adjustable per namespace
- **Node Sizing**: VM resource allocation

## Disaster Recovery

### Backup Strategy
- **Infrastructure**: Terraform state backups
- **Kubernetes**: etcd snapshots
- **Databases**: Automated backups
- **Configuration**: Git repository

### Recovery Procedures
- **RTO**: 4 hours
- **RPO**: 1 hour
- **Failover**: Automated database failover
- **Restore**: Documented restore procedures
