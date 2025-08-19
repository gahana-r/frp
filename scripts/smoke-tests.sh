set -e

ENVIRONMENT=$1
NAMESPACE="frps-${ENVIRONMENT}"

echo "🔍 Running smoke tests for $ENVIRONMENT environment..."

# Wait for deployment to be ready
echo "⏳ Waiting for deployment to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/frps-${ENVIRONMENT} -n ${NAMESPACE}

# Check if pods are running
echo "📊 Checking pod status..."
kubectl get pods -n ${NAMESPACE} -l app=frps

# Test service endpoints
echo "🌐 Testing service connectivity..."
SERVICE_NAME="frps-service-${ENVIRONMENT}"

# Port forward for testing (run in background)
kubectl port-forward svc/${SERVICE_NAME} 7000:7000 -n ${NAMESPACE} &
PORTFORWARD_PID=$!
sleep 5

# Test main FRP port
echo "🔌 Testing FRP main port (7000)..."
timeout 10 bash -c "until nc -z localhost 7000; do sleep 1; done" || {
    echo "❌ Failed to connect to FRP port 7000"
    kill $PORTFORWARD_PID 2>/dev/null || true
    exit 1
}

# Cleanup port forwards
kill $PORTFORWARD_PID 2>/dev/null || true

echo "✅ Smoke tests completed successfully for $ENVIRONMENT"
