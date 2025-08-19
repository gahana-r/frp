set -e

ENVIRONMENT=$1
NAMESPACE="frps-${ENVIRONMENT}"

echo "🧪 Running integration tests for $ENVIRONMENT environment..."

# Check deployment health
echo "🏥 Checking deployment health..."
kubectl get deployment frps-${ENVIRONMENT} -n ${NAMESPACE}

# Verify all replicas are ready
EXPECTED_REPLICAS=$(kubectl get deployment frps-${ENVIRONMENT} -n ${NAMESPACE} -o jsonpath='{.spec.replicas}')
READY_REPLICAS=$(kubectl get deployment frps-${ENVIRONMENT} -n ${NAMESPACE} -o jsonpath='{.status.readyReplicas}')

if [ "$EXPECTED_REPLICAS" != "$READY_REPLICAS" ]; then
    echo "❌ Not all replicas are ready. Expected: $EXPECTED_REPLICAS, Ready: $READY_REPLICAS"
    exit 1
fi

# Test configuration
echo "⚙️ Testing configuration..."
kubectl exec -n ${NAMESPACE} deployment/frps-${ENVIRONMENT} -- cat /app/conf/frps.ini | head -10

echo "✅ Integration tests completed successfully for $ENVIRONMENT"
