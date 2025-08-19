set -e

NAMESPACE="frps-prod"

echo "🚀 Running production validation..."

# Check deployment status
echo "📊 Checking production deployment status..."
kubectl get deployment frps-prod -n ${NAMESPACE}

# Verify high availability setup
REPLICAS=$(kubectl get deployment frps-prod -n ${NAMESPACE} -o jsonpath='{.status.readyReplicas}')
if [ "$REPLICAS" -lt 3 ]; then
    echo "❌ Production should have at least 3 replicas. Current: $REPLICAS"
    exit 1
fi

echo "✅ High availability check passed ($REPLICAS replicas)"

# Check service endpoints
echo "🌐 Validating service endpoints..."
kubectl get endpoints frps-service-prod -n ${NAMESPACE}

# Security validation
echo "🔒 Running security validation..."
# Check if running as non-root
kubectl exec -n ${NAMESPACE} deployment/frps-prod -- id | grep -v "uid=0" || {
    echo "❌ Container running as root (security risk)"
    exit 1
}

echo "✅ Production validation completed successfully"
