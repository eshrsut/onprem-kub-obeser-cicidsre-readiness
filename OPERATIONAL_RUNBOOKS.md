# Operational Runbooks

## Table of Contents

1. [Incident Response](#incident-response)
2. [Service Health Checks](#service-health-checks)
3. [Database Operations](#database-operations)
4. [Kubernetes Operations](#kubernetes-operations)
5. [Backup and Restore](#backup-and-restore)
6. [Scaling Operations](#scaling-operations)
7. [Security Incidents](#security-incidents)
8. [Change Management](#change-management)

## Incident Response

### Severity Levels

- **P0 (Critical)**: Service completely down, data loss risk
- **P1 (High)**: Major functionality impaired, affecting many users
- **P2 (Medium)**: Partial functionality impaired, workaround available
- **P3 (Low)**: Minor issues, no immediate impact

### Incident Response Process (ITIL)

#### 1. Incident Detection
- **Automated**: Alerts from AlertManager
- **Manual**: User reports, monitoring dashboards

#### 2. Incident Logging
```bash
# Create incident ticket
# Include:
# - Severity level
# - Affected services
# - Error messages
# - Timeline
```

#### 3. Incident Categorization
- **Category**: Infrastructure, Application, Database, Security
- **Priority**: Based on severity and impact

#### 4. Initial Response
```bash
# Check service status
kubectl get pods --all-namespaces
kubectl get nodes

# Check logs
kubectl logs -f <pod-name> -n <namespace>

# Check metrics in Grafana
# Review AlertManager alerts
```

#### 5. Escalation
- **P0**: Immediate escalation to on-call engineer
- **P1**: Escalate within 15 minutes
- **P2**: Escalate within 1 hour
- **P3**: Escalate within 4 hours

#### 6. Resolution
- Document root cause
- Implement fix
- Verify resolution
- Update monitoring

#### 7. Post-Incident Review
- Conduct post-mortem
- Update runbooks
- Implement preventive measures

### Common Incident Scenarios

#### Scenario 1: Kubernetes Node Down

**Symptoms:**
- Pods in Pending state
- Node showing NotReady status

**Steps:**
```bash
# 1. Check node status
kubectl get nodes
kubectl describe node <node-name>

# 2. Check node resources
kubectl top node <node-name>

# 3. Check node logs (if accessible)
ssh <node-ip>
journalctl -u kubelet -n 100

# 4. Restart kubelet (if needed)
systemctl restart kubelet

# 5. If node is unrecoverable, drain and remove
kubectl drain <node-name> --ignore-daemonsets --delete-emptydir-data
kubectl delete node <node-name>
```

**Resolution:**
- Restart kubelet service
- Replace node if hardware failure
- Update node pool if needed

#### Scenario 2: Database Connection Failures

**Symptoms:**
- Application errors: "Cannot connect to database"
- Database pods not ready

**Steps:**
```bash
# 1. Check database pods
kubectl get pods -n databases
kubectl describe pod <db-pod> -n databases

# 2. Check database logs
kubectl logs <db-pod> -n databases

# 3. Check database service
kubectl get svc -n databases
kubectl describe svc <db-service> -n databases

# 4. Test database connectivity
kubectl exec -it <app-pod> -n <namespace> -- \
  nc -zv <db-service>.<namespace>.svc.cluster.local 5432

# 5. Check network policies
kubectl get networkpolicies -n databases
```

**Resolution:**
- Restart database pods if needed
- Fix network policies
- Verify credentials in Vault
- Check persistent volume claims

#### Scenario 3: High Memory Usage

**Symptoms:**
- Pods being OOMKilled
- High memory metrics in Grafana

**Steps:**
```bash
# 1. Identify high memory pods
kubectl top pods --all-namespaces --sort-by=memory

# 2. Check pod resource limits
kubectl describe pod <pod-name> -n <namespace>

# 3. Check application logs for memory leaks
kubectl logs <pod-name> -n <namespace> | grep -i memory

# 4. Review HPA configuration
kubectl get hpa --all-namespaces
```

**Resolution:**
- Increase resource limits
- Fix memory leaks in application
- Scale horizontally
- Optimize application code

## Service Health Checks

### Daily Health Checks

```bash
#!/bin/bash
# scripts/daily-health-check.sh

echo "=== Kubernetes Cluster Health ==="
kubectl get nodes
kubectl get pods --all-namespaces | grep -v Running

echo "=== Service Endpoints ==="
kubectl get endpoints --all-namespaces

echo "=== Persistent Volumes ==="
kubectl get pv
kubectl get pvc --all-namespaces

echo "=== Database Status ==="
kubectl exec -it mongodb-0 -n databases -- mongosh --eval "rs.status()"
kubectl exec -it postgresql-0 -n databases -- psql -U postgres -c "SELECT version();"

echo "=== Observability Stack ==="
kubectl get pods -n monitoring
curl -s http://prometheus.monitoring.svc.cluster.local:9090/-/healthy
curl -s http://grafana.monitoring.svc.cluster.local:3000/api/health
```

### Application Health Endpoints

**Standard Health Check Endpoint:**
```yaml
# Example: /health endpoint
livenessProbe:
  httpGet:
    path: /health
    port: 8080
  initialDelaySeconds: 30
  periodSeconds: 10

readinessProbe:
  httpGet:
    path: /ready
    port: 8080
  initialDelaySeconds: 5
  periodSeconds: 5
```

**Custom Health Check Script:**
```bash
#!/bin/bash
# monitoring/endpoints/health-check.sh

# Check application health
check_app_health() {
    local app_url=$1
    local response=$(curl -s -o /dev/null -w "%{http_code}" $app_url/health)
    
    if [ "$response" == "200" ]; then
        echo "✓ $app_url is healthy"
        return 0
    else
        echo "✗ $app_url is unhealthy (HTTP $response)"
        return 1
    fi
}

# Check database connectivity
check_db_health() {
    kubectl exec -it postgresql-0 -n databases -- \
        psql -U postgres -c "SELECT 1" > /dev/null 2>&1
    
    if [ $? -eq 0 ]; then
        echo "✓ PostgreSQL is healthy"
        return 0
    else
        echo "✗ PostgreSQL is unhealthy"
        return 1
    fi
}

# Run checks
check_app_health "http://app1.example.com"
check_db_health
```

## Database Operations

### MongoDB Operations

#### Backup MongoDB
```bash
#!/bin/bash
# scripts/backup-mongodb.sh

NAMESPACE=databases
POD_NAME=mongodb-0
BACKUP_DIR=/backups/mongodb
DATE=$(date +%Y%m%d_%H%M%S)

# Create backup
kubectl exec -it $POD_NAME -n $NAMESPACE -- \
    mongodump --out /tmp/backup-$DATE

# Copy backup from pod
kubectl cp $NAMESPACE/$POD_NAME:/tmp/backup-$DATE $BACKUP_DIR/backup-$DATE

# Compress backup
tar -czf $BACKUP_DIR/backup-$DATE.tar.gz $BACKUP_DIR/backup-$DATE

# Upload to backup storage (example)
# aws s3 cp $BACKUP_DIR/backup-$DATE.tar.gz s3://backups/mongodb/
```

#### Restore MongoDB
```bash
#!/bin/bash
# scripts/restore-mongodb.sh

BACKUP_FILE=$1
NAMESPACE=databases
POD_NAME=mongodb-0

# Copy backup to pod
kubectl cp $BACKUP_FILE $NAMESPACE/$POD_NAME:/tmp/restore.tar.gz

# Extract and restore
kubectl exec -it $POD_NAME -n $NAMESPACE -- \
    bash -c "cd /tmp && tar -xzf restore.tar.gz && mongorestore /tmp/restore"
```

#### MongoDB Replica Set Management
```bash
# Check replica set status
kubectl exec -it mongodb-0 -n databases -- mongosh --eval "rs.status()"

# Add member to replica set
kubectl exec -it mongodb-0 -n databases -- mongosh --eval \
  "rs.add('mongodb-1.databases.svc.cluster.local:27017')"

# Remove member from replica set
kubectl exec -it mongodb-0 -n databases -- mongosh --eval \
  "rs.remove('mongodb-2.databases.svc.cluster.local:27017')"
```

### PostgreSQL Operations

#### Backup PostgreSQL
```bash
#!/bin/bash
# scripts/backup-postgresql.sh

NAMESPACE=databases
POD_NAME=postgresql-0
BACKUP_DIR=/backups/postgresql
DATE=$(date +%Y%m%d_%H%M%S)
DB_NAME=appdb

# Create backup
kubectl exec -it $POD_NAME -n $NAMESPACE -- \
    pg_dump -U postgres $DB_NAME > $BACKUP_DIR/backup-$DATE.sql

# Compress backup
gzip $BACKUP_DIR/backup-$DATE.sql

# Upload to backup storage
# aws s3 cp $BACKUP_DIR/backup-$DATE.sql.gz s3://backups/postgresql/
```

#### Restore PostgreSQL
```bash
#!/bin/bash
# scripts/restore-postgresql.sh

BACKUP_FILE=$1
NAMESPACE=databases
POD_NAME=postgresql-0
DB_NAME=appdb

# Restore database
kubectl exec -i $POD_NAME -n $NAMESPACE -- \
    psql -U postgres $DB_NAME < $BACKUP_FILE
```

#### PostgreSQL Replication Management
```bash
# Check replication status
kubectl exec -it postgresql-0 -n databases -- \
    psql -U postgres -c "SELECT * FROM pg_stat_replication;"

# Promote replica to primary (if needed)
kubectl exec -it postgresql-1 -n databases -- \
    psql -U postgres -c "SELECT pg_promote();"
```

## Kubernetes Operations

### Pod Management

#### Restart Pods
```bash
# Restart deployment
kubectl rollout restart deployment/<deployment-name> -n <namespace>

# Delete pod (will be recreated)
kubectl delete pod <pod-name> -n <namespace>

# Scale deployment
kubectl scale deployment <deployment-name> --replicas=3 -n <namespace>
```

#### Debug Pod Issues
```bash
# Describe pod
kubectl describe pod <pod-name> -n <namespace>

# Check pod logs
kubectl logs <pod-name> -n <namespace>
kubectl logs <pod-name> -n <namespace> --previous  # Previous container

# Execute command in pod
kubectl exec -it <pod-name> -n <namespace> -- /bin/bash

# Check pod events
kubectl get events -n <namespace> --sort-by='.lastTimestamp'
```

### Resource Management

#### Check Resource Usage
```bash
# Node resources
kubectl top nodes

# Pod resources
kubectl top pods --all-namespaces

# Resource quotas
kubectl get resourcequota --all-namespaces
```

#### Update Resource Limits
```bash
# Edit deployment
kubectl edit deployment <deployment-name> -n <namespace>

# Or patch
kubectl patch deployment <deployment-name> -n <namespace> -p \
  '{"spec":{"template":{"spec":{"containers":[{"name":"<container>","resources":{"limits":{"memory":"2Gi"}}}]}}}}'
```

### Network Troubleshooting

```bash
# Check services
kubectl get svc --all-namespaces
kubectl describe svc <service-name> -n <namespace>

# Check endpoints
kubectl get endpoints --all-namespaces

# Test connectivity
kubectl run -it --rm debug --image=busybox --restart=Never -- \
    wget -O- http://<service-name>.<namespace>.svc.cluster.local

# Check network policies
kubectl get networkpolicies --all-namespaces
kubectl describe networkpolicy <policy-name> -n <namespace>
```

## Backup and Restore

### Infrastructure Backup

#### Terraform State Backup
```bash
#!/bin/bash
# scripts/backup-terraform-state.sh

# Backup Terraform state to S3 or Git
cd terraform
terraform state pull > terraform-state-$(date +%Y%m%d).json

# Or use remote backend
# Configure S3 backend in backend.tf
```

#### Kubernetes Configuration Backup
```bash
#!/bin/bash
# scripts/backup-k8s-config.sh

BACKUP_DIR=/backups/k8s-config
DATE=$(date +%Y%m%d_%H%M%S)

# Backup all resources
kubectl get all --all-namespaces -o yaml > $BACKUP_DIR/all-resources-$DATE.yaml

# Backup specific namespaces
for ns in keycloak vault databases monitoring; do
    kubectl get all -n $ns -o yaml > $BACKUP_DIR/$ns-$DATE.yaml
done

# Backup secrets (encrypted)
kubectl get secrets --all-namespaces -o yaml > $BACKUP_DIR/secrets-$DATE.yaml
```

### Restore Procedures

#### Restore Kubernetes Resources
```bash
# Restore from backup
kubectl apply -f /backups/k8s-config/all-resources-YYYYMMDD.yaml

# Restore specific namespace
kubectl apply -f /backups/k8s-config/keycloak-YYYYMMDD.yaml
```

## Scaling Operations

### Horizontal Pod Autoscaling

```bash
# Check HPA status
kubectl get hpa --all-namespaces

# Create HPA
kubectl autoscale deployment <deployment-name> \
  --cpu-percent=70 \
  --min=2 \
  --max=10 \
  -n <namespace>

# Update HPA
kubectl patch hpa <hpa-name> -n <namespace> -p \
  '{"spec":{"minReplicas":3,"maxReplicas":15}}'
```

### Manual Scaling

```bash
# Scale deployment
kubectl scale deployment <deployment-name> --replicas=5 -n <namespace>

# Scale statefulset
kubectl scale statefulset <statefulset-name> --replicas=3 -n <namespace>
```

## Security Incidents

### Security Incident Response

#### 1. Detection
- Review security alerts
- Check audit logs
- Monitor unauthorized access attempts

#### 2. Containment
```bash
# Isolate affected pods
kubectl delete pod <compromised-pod> -n <namespace>

# Revoke access
kubectl delete secret <compromised-secret> -n <namespace>

# Update network policies
kubectl apply -f kubernetes/security/network-policies/isolate-pod.yaml
```

#### 3. Investigation
```bash
# Check pod logs
kubectl logs <pod-name> -n <namespace>

# Check audit logs
kubectl get events --all-namespaces --sort-by='.lastTimestamp'

# Review Vault audit logs
kubectl exec -it vault-0 -n vault -- vault audit list
```

#### 4. Remediation
- Rotate compromised credentials
- Update security policies
- Patch vulnerabilities
- Update runbooks

### Credential Rotation

#### Rotate Vault Secrets
```bash
# Rotate root token
kubectl exec -it vault-0 -n vault -- vault operator rotate

# Rotate database credentials
kubectl exec -it vault-0 -n vault -- vault write database/rotate-root/my-database
```

#### Rotate Kubernetes Secrets
```bash
# Update secret
kubectl create secret generic <secret-name> \
  --from-literal=password=<new-password> \
  -n <namespace> \
  --dry-run=client -o yaml | kubectl apply -f -

# Restart pods to pick up new secret
kubectl rollout restart deployment/<deployment-name> -n <namespace>
```

## Change Management

### Change Request Process (ITIL)

#### 1. Change Request
- Document change details
- Assess impact
- Get approval

#### 2. Change Planning
- Create rollback plan
- Schedule maintenance window
- Notify stakeholders

#### 3. Change Implementation
```bash
# Test in dev environment first
kubectl apply -f kubernetes/applications/app1/dev/

# Verify in dev
# Then promote to staging
kubectl apply -f kubernetes/applications/app1/staging/

# Finally deploy to production
kubectl apply -f kubernetes/applications/app1/production/
```

#### 4. Change Verification
- Verify service health
- Check metrics
- Monitor for issues

#### 5. Change Closure
- Document results
- Update documentation
- Close change request

### Deployment Process

```bash
# 1. Review changes
git diff

# 2. Test locally (if possible)
# 3. Create merge request
# 4. Run CI/CD pipeline
# 5. Deploy to dev
# 6. Run integration tests
# 7. Deploy to staging
# 8. User acceptance testing
# 9. Deploy to production
# 10. Post-deployment verification
```

## Performance Monitoring

### Custom Metrics Collection

See `monitoring/metrics/` for custom metrics definitions and collection scripts.

### Performance Tuning

```bash
# Identify slow queries (PostgreSQL)
kubectl exec -it postgresql-0 -n databases -- \
    psql -U postgres -c "SELECT * FROM pg_stat_statements ORDER BY total_time DESC LIMIT 10;"

# Check MongoDB slow operations
kubectl exec -it mongodb-0 -n databases -- mongosh --eval \
  "db.currentOp({'active': true, 'secs_running': {'$gt': 5}})"
```

## Maintenance Windows

### Planned Maintenance Checklist

- [ ] Notify stakeholders
- [ ] Create change request
- [ ] Backup all systems
- [ ] Document rollback procedure
- [ ] Schedule maintenance window
- [ ] Perform maintenance
- [ ] Verify system health
- [ ] Close change request

### Maintenance Scripts

See `scripts/maintenance/` for maintenance automation scripts.
