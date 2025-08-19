Automated deployment pipeline for FRP using GitHub Actions and Kubernetes.

## Environments
- **dev**: Auto-deploy on push to `dev` branch
- **staging**: Auto-deploy on push to `staging` branch  
- **production**: Auto-deploy on version tags (v1.0.0, etc.)

## Workflow
1. Push code to respective branch
2. Automated tests run (unit, security, linting)
3. Docker image built and pushed to ghcr.io
4. Kubernetes deployment updated
5. Health checks and tests executed
6. Slack notification sent

## Required Secrets
Configure in GitHub Settings > Secrets and Variables > Actions:

### Repository Secrets
- `KUBE_CONFIG_DEV` - Base64 encoded kubeconfig for dev cluster
- `KUBE_CONFIG_STAGING` - Base64 encoded kubeconfig for staging cluster
- `KUBE_CONFIG_PROD` - Base64 encoded kubeconfig for production cluster
- `SLACK_WEBHOOK` - Slack webhook URL for notifications (optional)

### Environment Setup
Go to GitHub repo Settings > Environments and create:
- dev
- staging  
- production (with protection rules)

## Usage

### Deploy to Development
```bash
git checkout dev
git push origin dev
```

### Deploy to Staging
```bash
git checkout staging
git merge dev
git push origin staging
```

### Deploy to Production
```bash
git checkout dev
git tag v1.0.0
git push origin v1.0.0
```

## Monitoring

### Check Deployment Status
```bash
# Check pods
kubectl get pods -n frps-{env} -l app=frps

# Check deployment
kubectl get deployment frps-{env} -n frps-{env}

# Check services
kubectl get svc -n frps-{env}
```

### View Logs
```bash
# Application logs
kubectl logs -f deployment/frps-{env} -n frps-{env}

# Previous container logs
kubectl logs deployment/frps-{env} -n frps-{env} --previous
```

## Troubleshooting

### Deployment Issues
```bash
# Check deployment events
kubectl describe deployment frps-{env} -n frps-{env}

# Check pod events
kubectl describe pods -n frps-{env} -l app=frps

# Force restart deployment
kubectl rollout restart deployment/frps-{env} -n frps-{env}
```

### Rollback Procedure
```bash
# Quick rollback to previous version
kubectl rollout undo deployment/frps-{env} -n frps-{env}

# Rollback to specific revision
kubectl rollout undo deployment/frps-{env} -n frps-{env} --to-revision=2

# Check rollback status
kubectl rollout status deployment/frps-{env} -n frps-{env}
```

### Pipeline Failures
1. Check GitHub Actions logs: https://github.com/gahana-r/frp/actions
2. Verify secrets are configured correctly
3. Check Kubernetes cluster connectivity
4. Validate Docker image was built successfully

## Configuration

### Kubernetes Resources
- **Dev**: 1 replica, 256Mi memory, 200m CPU
- **Staging**: 1 replica, 256Mi memory, 200m CPU
- **Production**: 3 replicas, 512Mi memory, 500m CPU

### Security
- Non-root user execution
- Security context configured
- Resource limits enforced
- Health checks configured

## Maintenance

### Regular Tasks
1. Update base images monthly
2. Review resource usage quarterly
3. Rotate secrets as needed
4. Monitor log retention

### Scaling
Adjust replicas in deployment.yaml:
```yaml
spec:
  replicas: 5  # Increase as needed
```

## Support
- Pipeline issues: Check GitHub Actions logs
- Deployment issues: Check Kubernetes events
- Application issues: Check container logs

