#!/bin/bash

# CrowdGains Kubernetes Installer
# Deploys CrowdGains to an existing Kubernetes cluster

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

# Logging functions
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

success() {
    echo -e "${GREEN}✅ $1${NC}"
}

error() {
    echo -e "${RED}❌ $1${NC}"
    exit 1
}

# Check if kubectl is available
check_kubectl() {
    if ! command -v kubectl &> /dev/null; then
        error "kubectl is not installed. Please install kubectl and configure access to your Kubernetes cluster."
    fi
    
    # Test cluster connectivity
    if ! kubectl cluster-info &> /dev/null; then
        error "Cannot connect to Kubernetes cluster. Please check your kubeconfig."
    fi
    
    success "Kubernetes cluster access verified"
}

# Load environment variables from .env file
load_env() {
    if [[ ! -f ".env" ]]; then
        error ".env file not found. Please run the Docker installer first to generate configuration."
    fi
    
    source .env
    success "Configuration loaded from .env"
}

# Replace placeholders in Kubernetes manifests
configure_k8s_manifests() {
    log "Configuring Kubernetes manifests..."
    
    # Create temporary directory for configured manifests
    mkdir -p k8s-configured
    
    # Copy and configure postgres.yaml
    sed -e "s/REPLACE_WITH_DB_PASSWORD/${POSTGRES_PASSWORD}/g" \
        k8s/postgres.yaml > k8s-configured/postgres.yaml
    
    # Copy and configure crowdgains.yaml
    sed -e "s/REPLACE_WITH_JWT_SECRET/${JWT_SECRET}/g" \
        -e "s/REPLACE_WITH_COMPANY_NAME/${COMPANY_NAME}/g" \
        -e "s/REPLACE_WITH_ADMIN_EMAIL/${ADMIN_EMAIL}/g" \
        -e "s/REPLACE_WITH_ADMIN_PASSWORD/${ADMIN_PASSWORD}/g" \
        k8s/crowdgains.yaml > k8s-configured/crowdgains.yaml
    
    # Copy namespace (no changes needed)
    cp k8s/namespace.yaml k8s-configured/
    
    success "Kubernetes manifests configured"
}

# Deploy to Kubernetes
deploy_to_k8s() {
    log "Deploying CrowdGains to Kubernetes..."
    
    # Apply manifests in order
    kubectl apply -f k8s-configured/namespace.yaml
    kubectl apply -f k8s-configured/postgres.yaml
    kubectl apply -f k8s-configured/crowdgains.yaml
    
    success "CrowdGains deployed to Kubernetes"
}

# Wait for deployment to be ready
wait_for_deployment() {
    log "Waiting for deployment to be ready..."
    
    # Wait for postgres
    kubectl wait --for=condition=available --timeout=300s deployment/postgres -n crowdgains
    
    # Wait for crowdgains
    kubectl wait --for=condition=available --timeout=300s deployment/crowdgains -n crowdgains
    
    success "Deployment is ready"
}

# Get service information
get_service_info() {
    log "Getting service information..."
    
    echo ""
    echo "🎉 CrowdGains deployed to Kubernetes!"
    echo "=================================="
    echo ""
    
    # Get service details
    kubectl get services -n crowdgains
    
    echo ""
    echo "📋 Access Information:"
    echo "   Namespace: crowdgains"
    echo "   Service: crowdgains"
    echo ""
    echo "🔧 Management Commands:"
    echo "   Status:  kubectl get pods -n crowdgains"
    echo "   Logs:    kubectl logs -f deployment/crowdgains -n crowdgains"
    echo "   Scale:   kubectl scale deployment/crowdgains --replicas=2 -n crowdgains"
    echo ""
    
    # Try to get LoadBalancer IP
    EXTERNAL_IP=$(kubectl get service crowdgains -n crowdgains -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || echo "")
    if [[ -n "$EXTERNAL_IP" ]]; then
        echo "🌐 External Access: http://$EXTERNAL_IP"
    else
        echo "🌐 To access externally, configure ingress or port-forward:"
        echo "   kubectl port-forward service/crowdgains 8080:80 -n crowdgains"
        echo "   Then access at: http://localhost:8080"
    fi
    
    echo ""
    echo "👤 Login Details:"
    echo "   Email: $ADMIN_EMAIL"
    echo "   Password: $ADMIN_PASSWORD"
    echo ""
}

# Cleanup function
cleanup() {
    log "Cleaning up temporary files..."
    rm -rf k8s-configured
}

# Main function
main() {
    echo "🚀 Deploying CrowdGains to Kubernetes..."
    echo ""
    
    check_kubectl
    load_env
    configure_k8s_manifests
    deploy_to_k8s
    wait_for_deployment
    get_service_info
    cleanup
}

# Run main function
main "$@"
