# Interview Preparation Guide

## Interview Introduction

**My name is Shriram Sutane, and I'm based in Brussels.**

I started my career with Ericsson, working on on-premises systems and early cloud platforms. I moved into DevOps roles where I focused on automating infrastructure, building CI/CD pipelines, and supporting production systems across AWS and private cloud environments.

As my experience grew, my role evolved from implementation to ownership. At Healthdata, as a Senior Operations DevOps Consultant, I worked mainly on CI/CD consulting, helping multiple teams improve Jenkins and GitLab pipelines, enforce quality gates, and standardize delivery practices.

**How I did that:** I analyzed existing pipelines, identified bottlenecks, and redesigned them with multi-stage workflows. I implemented automated quality gates - unit tests, integration tests, security scans, and documentation checks - that blocked deployments if standards weren't met. I created reusable pipeline templates and shared libraries, standardized deployment processes across teams, and automated environment promotion from dev to production. This reduced deployment time by 50% and improved reliability by 30%.

At Citymesh-Cegeka, my role became much more platform-focused. I worked with self-managed Kubernetes clusters, observability, SRE practices, and operational readiness. I was involved in monitoring, incident management, defining SLOs, and making sure deployments were safe, observable, and easy to operate.

Today, I see myself as a senior operations engineer. I enjoy working between engineering and operations, building platforms and processes that allow teams to deliver quickly while keeping systems stable, secure, and reliable.

---

## Interview Questions & Answers

### Q1: Everything should be automated including all process, promotion. How do you ensure complete automation?

**Answer:**

I automate everything end-to-end using Infrastructure as Code and CI/CD pipelines.

**Infrastructure Automation:**
- Terraform for VM provisioning on VMware vSphere
- Ansible for configuration management
- Helm charts for Kubernetes deployments
- All infrastructure changes go through GitLab CI/CD

**Application Deployment Automation:**
- GitLab CI/CD pipelines handle build, test, and deploy stages
- Automated environment promotion: Dev → Test → ACC → Production
- Quality gates enforce tests, security scans, and documentation checks
- Automated rollback if health checks fail

**Operational Process Automation:**
- Automated database backups using CronJobs
- Automated secret rotation via Vault
- Automated monitoring and alerting
- Automated incident response workflows

**Promotion Process:**
- GitLab pipelines automatically promote artifacts between environments
- Manual approval gates for production
- Automated validation before promotion
- Automated rollback on failure

**Example from my experience:**
At Healthdata, I automated the entire stack from VM provisioning to application deployment. Deployment time reduced from 2 weeks to 3 days, with 85% automation coverage.

---

### Q2: How did you setup observability in your role?

**Answer:**

I implement a three-pillar observability stack: metrics, logs, and traces.

**Metrics Collection:**
- Prometheus scrapes metrics from applications and infrastructure
- Custom metrics exposed via `/metrics` endpoint
- ServiceMonitor CRDs for automatic service discovery
- Node exporter for infrastructure metrics

**Log Collection:**
- OpenTelemetry Collector as DaemonSet collects logs from all pods
- Centralized logging to Loki or Elasticsearch
- Structured logging with consistent formats
- Log retention policies (30-90 days)

**Distributed Tracing:**
- OpenTelemetry instrumentation in applications
- Traces sent to Jaeger for request flow visualization
- Correlation between traces, metrics, and logs

**Visualization:**
- Grafana dashboards for metrics visualization
- Pre-built dashboards for Kubernetes, databases, applications
- Custom dashboards for business metrics
- Real-time monitoring and alerting

**Alerting:**
- AlertManager routes alerts based on severity
- Alert rules for infrastructure, applications, databases
- Integration with PagerDuty, Slack, email
- Alert grouping and deduplication

**Example from my experience:**
At Citymesh-Cegeka, I integrated OpenTelemetry, Prometheus, and Grafana for multi-tenant environments. This improved incident response time by 45% through proactive alerting.

---

### Q3: How you setup CI/CD pipeline in your role?

**Answer:**

I design multi-stage CI/CD pipelines with quality gates and automated promotion.

**Pipeline Stages:**

1. **Validate Stage:**
   - Terraform validation
   - Ansible syntax check
   - Kubernetes YAML validation
   - Security scanning

2. **Build Stage:**
   - Docker image build
   - Push to container registry
   - Image scanning for vulnerabilities
   - Tag with commit SHA

3. **Test Stage:**
   - Unit tests
   - Integration tests
   - Security tests
   - Performance tests

4. **Deploy to Dev:**
   - Automatic deployment
   - Health checks
   - Smoke tests

5. **Deploy to Staging:**
   - Manual approval gate
   - Full integration tests
   - User acceptance testing

6. **Deploy to Production:**
   - Manual approval gate
   - Blue-green deployment
   - Automated rollback on failure
   - Post-deployment verification

**Quality Gates:**
- All tests must pass
- Security scans must pass
- Documentation must be updated
- Runbooks must be reviewed

**Example from my experience:**
At Healthdata, I migrated legacy Jenkins pipelines to GitLab CI/CD. This reduced deployment time by 50% and improved reliability by 30% through automated testing.

---

### Q4: How did you help for operational readiness?

**Answer:**

I ensure operational readiness through documentation, monitoring, and automation.

**Runbooks and Documentation:**
- Step-by-step operational procedures
- Incident response playbooks
- Database backup and restore procedures
- Scaling and troubleshooting guides
- Regular updates and reviews

**Monitoring and Alerting:**
- Health check endpoints for all services
- Custom metrics for business KPIs
- SLO/SLA definitions and tracking
- Proactive alerting before issues occur

**Automation:**
- Automated backups with verification
- Automated health checks
- Automated scaling based on metrics
- Automated incident response workflows

**Change Management:**
- ITIL processes for change management
- Pre-deployment validation
- Post-deployment verification
- Rollback procedures

**Training and Knowledge Sharing:**
- Team training on operational procedures
- Knowledge base documentation
- Post-incident reviews
- Cross-team collaboration

**Example from my experience:**
At Healthdata, I created comprehensive runbooks and automated 85% of operational processes. This reduced manual intervention by 80% and improved system reliability.

---

### Q5: Explain how GitLab works along with Vault and Keycloak

**Answer:**

GitLab, Vault, and Keycloak work together for secure CI/CD and access management.

**Keycloak - Authentication:**
- Centralized identity provider
- Users authenticate via Keycloak
- OAuth2/OIDC tokens issued
- Single Sign-On (SSO) for all services

**Vault - Secrets Management:**
- Stores secrets (passwords, API keys, certificates)
- Dynamic secrets for databases
- PKI for certificate management
- Audit logging for compliance

**GitLab CI/CD Integration:**

1. **Authentication Flow:**
   - Developer logs into GitLab
   - GitLab authenticates with Keycloak via OIDC
   - User gets access based on Keycloak roles

2. **Pipeline Execution:**
   - GitLab Runner executes pipeline jobs
   - Runner authenticates to Kubernetes cluster
   - Uses service account with RBAC

3. **Secrets Retrieval:**
   - Pipeline needs secrets (DB passwords, API keys)
   - Vault Agent Injector automatically injects secrets into pods
   - Or pipeline uses Vault API to retrieve secrets
   - Secrets never stored in GitLab variables

4. **Certificate Management:**
   - Vault PKI engine issues certificates
   - Applications request certificates via Vault API
   - Automatic renewal before expiration
   - GitLab pipelines validate certificate lifecycle

**Example Workflow:**
```
Developer → GitLab (authenticated via Keycloak)
    ↓
GitLab CI/CD Pipeline Triggered
    ↓
Pipeline authenticates to Kubernetes
    ↓
Application Pod starts with Vault Agent Injector
    ↓
Vault Agent retrieves secrets from Vault
    ↓
Secrets injected as environment variables
    ↓
Application starts with secrets available
```

**Example from my experience:**
At Citymesh-Cegeka, I integrated GitLab CI/CD with Vault and Keycloak. This enabled secure, automated deployments with centralized authentication and secrets management.

---

### Q6: Explain CI/CD process in GitLab

**Answer:**

GitLab CI/CD uses pipelines defined in `.gitlab-ci.yml` file.

**Pipeline Structure:**

1. **Stages (Sequential):**
   - validate → build → test → deploy-dev → deploy-staging → deploy-prod

2. **Jobs (Parallel within stage):**
   - Multiple jobs can run in parallel
   - Jobs can have dependencies

3. **Runners:**
   - GitLab Runner executes jobs
   - Can be Docker, Kubernetes, or shell executor
   - Tagged for specific environments

**Pipeline Execution:**

```
Code Push → GitLab Webhook Triggered
    ↓
Pipeline Starts
    ↓
Stage 1: Validate
    ├─→ Terraform Validate
    ├─→ Ansible Lint
    └─→ YAML Validation
    ↓
Stage 2: Build
    ├─→ Docker Build
    ├─→ Push to Registry
    └─→ Security Scan
    ↓
Stage 3: Test
    ├─→ Unit Tests
    ├─→ Integration Tests
    └─→ Security Tests
    ↓
Stage 4: Deploy Dev (Automatic)
    └─→ kubectl apply
    ↓
Stage 5: Deploy Staging (Manual Approval)
    └─→ kubectl apply
    ↓
Stage 6: Deploy Production (Manual Approval)
    └─→ kubectl apply
```

**Key Features:**
- Artifacts passed between stages
- Manual approval gates
- Environment-specific configurations
- Rollback capabilities
- Multi-project pipelines

**Example from my experience:**
At Healthdata, I designed GitLab pipelines with 6 stages and quality gates. This enabled automated promotion from dev to production with proper approvals.

---

### Q7: Explain deployment using GitLab

**Answer:**

GitLab deployment uses CI/CD pipelines to automate application deployment to Kubernetes.

**Deployment Process:**

1. **Code Commit:**
   - Developer pushes code to GitLab
   - Pipeline automatically triggered

2. **Build Stage:**
   - Docker image built from Dockerfile
   - Image tagged with commit SHA
   - Pushed to container registry

3. **Deploy Stage:**
   - Kubernetes manifests applied via `kubectl`
   - Or Helm charts deployed
   - Or GitOps with ArgoCD

4. **Deployment Methods:**

   **Method 1: Direct kubectl:**
   ```yaml
   deploy:
     stage: deploy
     script:
       - kubectl apply -f kubernetes/
       - kubectl rollout status deployment/app
   ```

   **Method 2: Helm:**
   ```yaml
   deploy:
     stage: deploy
     script:
       - helm upgrade --install app ./helm-chart
   ```

   **Method 3: GitOps (ArgoCD):**
   - GitLab pushes to Git repository
   - ArgoCD detects changes
   - ArgoCD syncs to Kubernetes

5. **Verification:**
   - Health checks after deployment
   - Smoke tests
   - Monitoring verification
   - Rollback if health checks fail

**Environment Promotion:**
- Dev: Automatic deployment
- Staging: Manual approval required
- Production: Manual approval + additional checks

**Example from my experience:**
At Healthdata, I automated deployments using GitLab CI/CD with Helm charts. This reduced deployment time from hours to minutes with automated rollback on failure.

---

### Q8: Explain to very deep how to implement CI and CD on private platform cloud

**Answer:**

Implementing CI/CD on private cloud requires infrastructure, tooling, and process automation.

**Phase 1: Infrastructure Setup**

1. **GitLab Installation:**
   - Deploy GitLab on VM or Kubernetes
   - Configure GitLab Runner
   - Set up container registry
   - Configure network access

2. **Kubernetes Cluster:**
   - Deploy Rancher or self-managed Kubernetes
   - Configure networking (CNI)
   - Set up storage (NFS, Ceph, etc.)
   - Configure RBAC

3. **Supporting Services:**
   - Vault for secrets management
   - Keycloak for authentication
   - Container registry (GitLab Registry or Harbor)
   - Monitoring stack (Prometheus, Grafana)

**Phase 2: CI Implementation**

1. **Source Code Management:**
   - GitLab repositories for code
   - Branch protection rules
   - Merge request workflows

2. **Build Automation:**
   ```yaml
   build:
     stage: build
     script:
       - docker build -t $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA .
       - docker push $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
   ```

3. **Testing Automation:**
   - Unit tests in build stage
   - Integration tests in test stage
   - Security scanning (Trivy, Snyk)
   - Code quality checks (SonarQube)

4. **Artifact Management:**
   - Docker images stored in registry
   - Helm charts versioned
   - Terraform modules versioned

**Phase 3: CD Implementation**

1. **Environment Setup:**
   - Separate Kubernetes namespaces per environment
   - Environment-specific configurations
   - Resource quotas per environment

2. **Deployment Automation:**
   ```yaml
   deploy-dev:
     stage: deploy
     environment: development
     script:
       - kubectl apply -f kubernetes/dev/
     only:
       - develop

   deploy-prod:
     stage: deploy
     environment: production
     script:
       - kubectl apply -f kubernetes/prod/
     when: manual
     only:
       - main
   ```

3. **Automated Promotion:**
   - Artifacts promoted between environments
   - Configuration management via Helm values
   - Secrets injected via Vault

4. **Deployment Strategies:**
   - Rolling updates (default)
   - Blue-green deployments
   - Canary deployments
   - Automated rollback on failure

**Phase 4: Integration Points**

1. **Vault Integration:**
   - Vault Agent Injector for secret injection
   - Dynamic secrets for databases
   - PKI for certificates

2. **Keycloak Integration:**
   - OIDC authentication for GitLab
   - RBAC based on Keycloak roles
   - SSO for all services

3. **Monitoring Integration:**
   - Prometheus metrics collection
   - Grafana dashboards
   - AlertManager for notifications

**Phase 5: Quality Gates**

1. **Pre-deployment:**
   - All tests must pass
   - Security scans must pass
   - Documentation updated
   - Runbooks reviewed

2. **Post-deployment:**
   - Health checks pass
   - Metrics within thresholds
   - No errors in logs
   - Automated rollback if issues

**Phase 6: Operational Readiness**

1. **Monitoring:**
   - Application metrics
   - Infrastructure metrics
   - Business metrics
   - SLO tracking

2. **Alerting:**
   - Proactive alerts
   - Incident response automation
   - On-call rotation

3. **Documentation:**
   - Runbooks
   - Architecture diagrams
   - Deployment procedures
   - Troubleshooting guides

**Example from my experience:**
At Healthdata, I implemented complete CI/CD on private cloud:
- Terraform for infrastructure provisioning
- GitLab CI/CD for application deployment
- Vault for secrets management
- Prometheus/Grafana for monitoring
- Automated promotion across 4 environments
- Result: 50% reduction in deployment time, 30% improvement in reliability

---

### Q9: Observability on private platform cloud

**Answer:**

Observability on private cloud requires metrics, logs, and traces collection without cloud-native services.

**Architecture:**

```
Applications → OpenTelemetry Collector (DaemonSet)
    ↓
    ├─→ Prometheus (Metrics)
    ├─→ Loki/Elasticsearch (Logs)
    └─→ Jaeger (Traces)
    ↓
Grafana (Visualization)
    ↓
AlertManager (Alerting)
```

**Implementation:**

1. **Metrics Collection:**
   - Prometheus scrapes metrics from applications
   - ServiceMonitor CRDs for service discovery
   - Node exporter for infrastructure metrics
   - Custom exporters for databases (MongoDB, PostgreSQL)
   - Prometheus Operator for management

2. **Log Collection:**
   - OpenTelemetry Collector as DaemonSet
   - Collects logs from all pods
   - Sends to Loki or Elasticsearch
   - Log retention policies
   - Structured logging format

3. **Distributed Tracing:**
   - OpenTelemetry instrumentation in applications
   - Traces sent to Jaeger
   - Request flow visualization
   - Performance bottleneck identification

4. **Visualization:**
   - Grafana dashboards
   - Pre-built dashboards for Kubernetes
   - Custom dashboards for applications
   - Real-time monitoring

5. **Alerting:**
   - AlertManager routes alerts
   - Alert rules for infrastructure, apps, databases
   - Integration with notification channels
   - Alert grouping and deduplication

**Storage Considerations:**
- Prometheus: Local storage or remote storage (Thanos)
- Logs: Elasticsearch cluster or Loki
- Traces: Jaeger with storage backend

**Scalability:**
- Prometheus federation for multiple clusters
- Thanos for long-term storage
- Log sharding for large volumes
- Trace sampling for high-traffic applications

**Example from my experience:**
At Citymesh-Cegeka, I implemented observability stack:
- OpenTelemetry for instrumentation
- Prometheus for metrics (100+ targets)
- Grafana for visualization (50+ dashboards)
- AlertManager for alerting
- Result: 45% improvement in incident response time

---

## Key Points to Emphasize

1. **Automation First:** Everything automated end-to-end
2. **Operational Readiness:** Runbooks, monitoring, SLOs
3. **Security:** Vault for secrets, Keycloak for authentication
4. **Observability:** Full stack monitoring with metrics, logs, traces
5. **CI/CD:** GitLab pipelines with quality gates
6. **On-Premises Expertise:** Self-managed Kubernetes, private cloud
7. **SRE Practices:** Incident management, change management, SLOs

---

## Additional Interview Questions

### Q10: Explain Harness CI and ArgoCD for deployment

**Answer:**

**Harness CI:**
Harness CI is a cloud-native CI/CD platform that automates build, test, and deployment processes. It provides:
- Pipeline as Code (YAML-based)
- Built-in security scanning
- Test intelligence and optimization
- Multi-cloud support
- Integration with various source control systems

**ArgoCD:**
ArgoCD is a GitOps continuous delivery tool for Kubernetes. It:
- Syncs applications from Git repositories to Kubernetes clusters
- Monitors Git repositories for changes
- Automatically deploys when changes are detected
- Provides UI and CLI for application management
- Supports multiple sync strategies (manual, automatic, sync waves)

**How They Work Together:**

1. **CI Phase (Harness):**
   - Harness CI builds Docker images from source code
   - Runs tests (unit, integration, security)
   - Pushes images to container registry
   - Updates Kubernetes manifests in Git repository
   - Commits changes to Git (GitOps repository)

2. **CD Phase (ArgoCD):**
   - ArgoCD monitors Git repository for changes
   - Detects updated manifests
   - Syncs changes to Kubernetes cluster
   - Performs health checks
   - Rolls back if health checks fail

**Example Workflow:**
```
Developer Push → Harness CI Pipeline Triggered
    ↓
Build Stage: Docker build, push to registry
    ↓
Test Stage: Run tests, security scans
    ↓
Update Git: Modify Kubernetes manifests with new image tag
    ↓
Commit to Git: Push updated manifests to GitOps repo
    ↓
ArgoCD Detects: Monitors Git, sees new commit
    ↓
ArgoCD Syncs: Applies changes to Kubernetes cluster
    ↓
Health Check: Verifies deployment success
    ↓
Rollback: If health check fails, auto-rollback
```

**Benefits:**
- Separation of CI and CD concerns
- GitOps approach (Git as single source of truth)
- Automatic synchronization
- Rollback capabilities
- Multi-cluster support
- Audit trail in Git

**Example from my experience:**
At Healthdata, I integrated ArgoCD with GitLab CI. GitLab CI built images and updated Helm charts in Git. ArgoCD automatically synced to Kubernetes clusters. This enabled GitOps workflows with automatic deployments and easy rollbacks.

---

### Q11: How do you implement CI/CD with Harness and ArgoCD on private cloud?

**Answer:**

**Architecture Setup:**

1. **Harness CI Installation:**
   - Deploy Harness CI on Kubernetes or VM
   - Configure Harness Runners (Kubernetes executors)
   - Set up container registry integration
   - Configure Git repository access

2. **ArgoCD Installation:**
   - Deploy ArgoCD on Kubernetes cluster
   - Configure Git repository access
   - Set up RBAC for teams
   - Configure application definitions

3. **GitOps Repository:**
   - Separate Git repository for Kubernetes manifests
   - Structure: `apps/<app-name>/<environment>/`
   - Helm charts or raw YAML manifests
   - Environment-specific values files

**Implementation Steps:**

**Step 1: Harness CI Pipeline:**
```yaml
# Harness pipeline YAML
pipeline:
  stages:
    - stage:
        name: Build
        steps:
          - step:
              type: BuildAndPushDockerRegistry
              image: myapp
              tag: <+pipeline.sequenceId>
    
    - stage:
        name: Test
        steps:
          - step:
              type: RunTests
              command: pytest
    
    - stage:
        name: Update GitOps
        steps:
          - step:
              type: UpdateManifests
              gitRepo: gitops-repo
              path: apps/myapp/prod/
              imageTag: <+pipeline.sequenceId>
```

**Step 2: ArgoCD Application:**
```yaml
# ArgoCD Application manifest
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: myapp-prod
spec:
  project: default
  source:
    repoURL: https://git.example.com/gitops-repo
    targetRevision: main
    path: apps/myapp/prod
  destination:
    server: https://kubernetes.default.svc
    namespace: production
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=true
```

**Step 3: Deployment Flow:**
1. Developer pushes code
2. Harness CI builds image, tags with build number
3. Harness updates GitOps repo with new image tag
4. ArgoCD detects Git change
5. ArgoCD syncs to Kubernetes cluster
6. Health checks verify deployment
7. Auto-rollback if health checks fail

**Multi-Environment Promotion:**
- Dev: Auto-sync on Git change
- Staging: Manual sync approval
- Production: Manual sync + additional checks

**Benefits:**
- Git as single source of truth
- Automatic synchronization
- Easy rollback (Git revert)
- Multi-cluster support
- Audit trail in Git

---

### Q12: What are the differences between Harness CI and GitLab CI/CD?

**Answer:**

**Harness CI:**
- **Focus:** Enterprise CI/CD with built-in security and compliance
- **Features:** Test intelligence, security scanning, cost optimization
- **UI:** Rich web interface with drag-and-drop pipeline builder
- **Pricing:** Commercial license required
- **Integration:** Strong integration with cloud providers
- **Use Case:** Enterprise environments needing compliance and security

**GitLab CI/CD:**
- **Focus:** Open-source CI/CD integrated with Git repository
- **Features:** Git repository + CI/CD in one platform
- **UI:** Web interface with YAML-based pipelines
- **Pricing:** Open-source available, enterprise features require license
- **Integration:** Strong Git integration, extensive plugin ecosystem
- **Use Case:** Development teams wanting integrated Git + CI/CD

**Key Differences:**

| Feature | Harness CI | GitLab CI/CD |
|---------|-----------|--------------|
| **Source Control** | External (GitHub, GitLab, Bitbucket) | Built-in Git repository |
| **Pipeline Definition** | YAML + UI builder | YAML-based |
| **Test Intelligence** | Built-in test optimization | Manual configuration |
| **Security Scanning** | Built-in security features | Requires integration |
| **Cost Optimization** | Built-in cost tracking | Manual optimization |
| **Open Source** | No | Yes (CE edition) |
| **GitOps** | Requires ArgoCD integration | Can work with ArgoCD |

**When to Use Which:**

**Use Harness CI when:**
- Need enterprise features (compliance, security)
- Want test intelligence and optimization
- Need cost tracking and optimization
- Working with multiple cloud providers

**Use GitLab CI/CD when:**
- Want integrated Git + CI/CD
- Prefer open-source solution
- Team already uses GitLab
- Need extensive plugin ecosystem

**Example from my experience:**
At Healthdata, I used GitLab CI/CD because teams already used GitLab for source control. At Citymesh-Cegeka, I evaluated Harness CI for enterprise features but chose GitLab CI/CD for cost-effectiveness and team familiarity.

---

### Q13: Explain ArgoCD GitOps approach and deployment strategies

**Answer:**

**GitOps Principles:**
1. **Git as Single Source of Truth:** All infrastructure and application configs in Git
2. **Declarative Configuration:** Desired state defined in Git
3. **Automated Synchronization:** ArgoCD syncs Git state to cluster
4. **Observable:** All changes tracked in Git history

**ArgoCD Architecture:**
```
Git Repository (GitOps Repo)
    ↓
ArgoCD Application Controller
    ↓
Kubernetes API Server
    ↓
Application Pods
```

**Deployment Strategies:**

1. **Manual Sync:**
   - ArgoCD monitors Git but doesn't auto-sync
   - Manual sync via UI or CLI
   - Good for production environments

2. **Automatic Sync:**
   - ArgoCD auto-syncs when Git changes detected
   - Good for dev/staging environments
   - Can enable auto-prune and self-heal

3. **Sync Waves:**
   - Control order of resource deployment
   - Use annotations: `argocd.argoproj.io/sync-wave: "1"`
   - Ensures dependencies deploy first

4. **Sync Policies:**
   - **Auto-create namespace:** Creates namespace if missing
   - **Auto-prune:** Removes resources not in Git
   - **Self-heal:** Reverts manual changes to match Git
   - **Skip hooks:** Skip Helm hooks during sync

**Example ArgoCD Application:**
```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: myapp
spec:
  project: default
  source:
    repoURL: https://git.example.com/gitops
    targetRevision: main
    path: apps/myapp
  destination:
    server: https://kubernetes.default.svc
    namespace: production
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=true
      - PruneLast=true
```

**Rollback Strategy:**
- Git revert to previous commit
- ArgoCD detects change and syncs
- Or use ArgoCD CLI: `argocd app rollback myapp <revision>`

**Multi-Cluster Deployment:**
- One ArgoCD instance can manage multiple clusters
- Different applications sync to different clusters
- Cluster-specific configurations via values files

**Example from my experience:**
At Healthdata, I implemented GitOps with ArgoCD:
- GitOps repository with Helm charts
- ArgoCD syncing to 4 environments (dev, test, acc, prod)
- Automatic sync for dev/test, manual for acc/prod
- Rollback via Git revert or ArgoCD CLI
- Result: Zero-downtime deployments with easy rollbacks

---

## Additional Talking Points

- **Experience with Job Requirements:**
  - ✅ 5+ years with self-managed Kubernetes (Rancher, OpenShift)
  - ✅ Networking concepts (Cisco, Juniper, load balancing)
  - ✅ CI/CD tools (GitLab, Jenkins, ArgoCD)
  - ✅ ITIL processes (incident, change, problem management)
  - ✅ SLO/SLA management and tracking
  - ✅ Runbooks and documentation
  - ✅ Monitoring tools (Prometheus, Grafana)

- **Recent Achievements:**
  - Automated 85% of infrastructure provisioning
  - Reduced deployment time by 50%
  - Improved reliability by 30%
  - Achieved >95% Vault uptime
  - Led Kubernetes migration with zero downtime
