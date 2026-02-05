# Interview Quick Reference - One-Liner Answers

## Introduction (Brief Version)

**My name is Shriram Sutane, and I'm based in Brussels.**

I started with Ericsson on on-prem systems, moved to DevOps automating infrastructure and CI/CD pipelines. At Healthdata, I helped multiple teams improve Jenkins and GitLab pipelines by redesigning them with multi-stage workflows, implementing automated quality gates (tests, security scans, documentation checks), and creating reusable templates. This reduced deployment time by 50% and improved reliability by 30%.

At Citymesh-Cegeka, I focused on self-managed Kubernetes, observability, and SRE practices - monitoring, incident management, and SLOs.

Today, I'm a senior operations engineer building platforms that enable fast delivery while maintaining stability and security.

## Quick Answers (Simple & To the Point)

### Q: Everything should be automated including all process, promotion?

**Answer:** I automate everything using Terraform for infrastructure, Ansible for configuration, GitLab CI/CD for deployments. Environment promotion is automated with quality gates - Dev deploys automatically, Staging and Production require manual approval. Database backups, secret rotation, monitoring - all automated.

---

### Q: How did you setup observability in your role?

**Answer:** Three-pillar approach: Prometheus for metrics, OpenTelemetry Collector for logs, Jaeger for traces. Grafana for visualization, AlertManager for alerts. Applications expose `/metrics` endpoint, ServiceMonitor CRDs auto-discover services. At Citymesh-Cegeka, this improved incident response by 45%.

---

### Q: How you setup CI/CD pipeline in your role?

**Answer:** Multi-stage GitLab pipeline: validate → build → test → deploy-dev → deploy-staging → deploy-prod. Quality gates enforce tests and security scans. Dev deploys automatically, Staging and Production require approval. At Healthdata, this reduced deployment time by 50%.

---

### Q: How did you help for operational readiness?

**Answer:** Created runbooks for all operations, automated health checks and backups, defined SLOs and tracked them in Grafana, implemented ITIL processes for incident and change management. Automated 85% of operational tasks, reducing manual work by 80%.

---

### Q: Explain how GitLab works along with Vault and Keycloak?

**Answer:** Keycloak provides SSO authentication for GitLab users. GitLab CI/CD pipelines retrieve secrets from Vault via Vault Agent Injector or API. Vault stores passwords, API keys, certificates. Applications get secrets injected automatically when pods start. Secure, automated, compliant.

---

### Q: Explain CI/CD process in GitLab?

**Answer:** Code push triggers pipeline with stages: validate (Terraform, Ansible checks), build (Docker image), test (unit, integration), deploy-dev (automatic), deploy-staging (manual approval), deploy-prod (manual approval). Quality gates block promotion if tests fail. Artifacts passed between stages.

---

### Q: Explain deployment using GitLab?

**Answer:** GitLab pipeline builds Docker image, pushes to registry. Deploy stage runs `kubectl apply` or `helm install` to Kubernetes. Health checks verify deployment. Automatic rollback if health checks fail. Environment-specific configs via Helm values or Kustomize.

---

### Q: Explain to very deep how to implement CI and CD on private platform cloud?

**Answer:** 

**CI:** GitLab on VM/Kubernetes, GitLab Runner executes jobs. Build stage creates Docker images, pushes to registry. Test stage runs unit/integration tests. Quality gates enforce security scans.

**CD:** Deploy stage applies Kubernetes manifests via kubectl or Helm. Vault injects secrets automatically. Keycloak provides authentication. Prometheus monitors deployments. Automated promotion: Dev→Staging→Production with approval gates.

**Infrastructure:** Terraform provisions VMs, Ansible configures them, Rancher manages Kubernetes. All automated via GitLab pipelines.

At Healthdata, I implemented this end-to-end, reducing deployment time from 2 weeks to 3 days.

---

### Q: Observability on private platform cloud?

**Answer:** OpenTelemetry Collector (DaemonSet) collects metrics, logs, traces. Prometheus stores metrics, Loki/Elasticsearch stores logs, Jaeger stores traces. Grafana visualizes everything. AlertManager sends alerts. No cloud services needed - all self-managed. At Citymesh-Cegeka, monitored 100+ targets with 50+ dashboards.

---

### Q: Explain Harness CI and ArgoCD for deployment?

**Answer:** Harness CI builds Docker images, runs tests, pushes to registry, updates Git manifests. ArgoCD monitors Git, detects changes, syncs to Kubernetes automatically. GitOps approach - Git is single source of truth. Benefits: separation of CI/CD, automatic sync, easy rollback via Git revert. At Healthdata, integrated ArgoCD with GitLab CI for GitOps workflows.

---

### Q: How do you implement CI/CD with Harness and ArgoCD on private cloud?

**Answer:** Deploy Harness CI on Kubernetes/VM, configure runners. Deploy ArgoCD on Kubernetes, configure Git access. Harness CI builds images, updates GitOps repo with new tags. ArgoCD monitors Git, auto-syncs to cluster. Multi-environment: dev auto-sync, staging/prod manual approval. Rollback via Git revert or ArgoCD CLI.

---

### Q: What are differences between Harness CI and GitLab CI/CD?

**Answer:** Harness CI: enterprise features, test intelligence, built-in security, commercial license. GitLab CI/CD: open-source, integrated Git repo, YAML pipelines, extensive plugins. Harness better for enterprise compliance, GitLab better for integrated Git+CI/CD. At Healthdata, used GitLab CI/CD for cost-effectiveness and team familiarity.

---

### Q: Explain ArgoCD GitOps approach and deployment strategies?

**Answer:** GitOps: Git as single source of truth, declarative configs, automated sync. ArgoCD syncs Git state to cluster. Strategies: manual sync (production), automatic sync (dev/staging), sync waves (dependency order). Rollback via Git revert or ArgoCD CLI. Multi-cluster support. At Healthdata, implemented GitOps with zero-downtime deployments.

---

## Key Numbers to Mention

- **85%** infrastructure automation
- **50%** reduction in deployment time
- **30%** improvement in reliability
- **45%** faster incident response
- **>95%** Vault uptime
- **100+** microservices migrated
- **Zero downtime** Kubernetes migrations

---

## Technology Stack Mention

- **Infrastructure:** Terraform, Ansible, VMware vSphere
- **Kubernetes:** Rancher, RKE2, OpenShift
- **CI/CD:** GitLab CI/CD, Jenkins, ArgoCD
- **Secrets:** HashiCorp Vault
- **Auth:** Keycloak, OIDC, SAML
- **Observability:** Prometheus, Grafana, OpenTelemetry, AlertManager
- **Databases:** MongoDB, PostgreSQL, Redis
- **Scripting:** Python, Bash, Ansible

---

## Job Requirements Match

✅ 5+ years self-managed Kubernetes (Rancher, OpenShift)  
✅ Networking (Cisco, Juniper, load balancing)  
✅ CI/CD (GitLab, Jenkins, ArgoCD)  
✅ ITIL processes (incident, change, problem management)  
✅ SLO/SLA management  
✅ Runbooks and documentation  
✅ Monitoring (Prometheus, Grafana)  
✅ English C1 level  
