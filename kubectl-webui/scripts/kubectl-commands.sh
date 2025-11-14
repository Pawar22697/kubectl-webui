#!/bin/bash

#═══════════════════════════════════════════════════════════
#
#  Kubectl Web UI - Command Execution Script
#  Version: 1.0.1
#
#  🔧 Engineered by: Shubham Pawar
#  LinkedIn: https://www.linkedin.com/in/pawarshubham
#  GitHub: https://github.com/Pawar22697
#
#═══════════════════════════════════════════════════════════

SCRIPT_VERSION="1.0.1"
ACTION=$1
NAMESPACE=$2
POD_NAME=$3
ADDITIONAL_PARAM=$4

NAMESPACE=${NAMESPACE:-default}

echo "========================================="
echo "Kubectl Web UI v${SCRIPT_VERSION}"
echo "Action: $ACTION | Namespace: $NAMESPACE"
if [ -n "$POD_NAME" ]; then
    echo "Resource: $POD_NAME"
fi
echo "========================================="
echo ""

pod_exists() {
    kubectl get pod "$1" -n "$2" &>/dev/null
    return $?
}

get_pod_status() {
    kubectl get pod "$1" -n "$2" -o jsonpath='{.status.phase}' 2>/dev/null
}

check_pod_controller() {
    local pod_name=$1
    local namespace=$2
    local owner_kind=$(kubectl get pod "$pod_name" -n "$namespace" -o jsonpath='{.metadata.ownerReferences[0].kind}' 2>/dev/null)
    local owner_name=$(kubectl get pod "$pod_name" -n "$namespace" -o jsonpath='{.metadata.ownerReferences[0].name}' 2>/dev/null)
    
    if [ -z "$owner_kind" ]; then
        echo "STANDALONE"
    else
        echo "$owner_kind:$owner_name"
    fi
}

case $ACTION in
    
    "diagnose-pod")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Pod name required"
            exit 1
        fi
        
        echo "🔍 DIAGNOSING POD: $POD_NAME"
        echo ""
        
        if ! pod_exists "$POD_NAME" "$NAMESPACE"; then
            echo "❌ Pod not found!"
            exit 1
        fi
        
        STATUS=$(get_pod_status "$POD_NAME" "$NAMESPACE")
        echo "📊 Current Status: $STATUS"
        echo ""
        
        CONTROLLER=$(check_pod_controller "$POD_NAME" "$NAMESPACE")
        if [ "$CONTROLLER" = "STANDALONE" ]; then
            echo "⚠️  Warning: This is a STANDALONE pod"
        else
            IFS=':' read -r CONTROLLER_KIND CONTROLLER_NAME <<< "$CONTROLLER"
            echo "🎛️  Managed by: $CONTROLLER_KIND/$CONTROLLER_NAME"
        fi
        echo ""
        
        echo "📋 POD INFORMATION:"
        kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o wide
        echo ""
        
        echo "📦 CONTAINERS IN POD:"
        CONTAINERS=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.containers[*].name}')
        CONTAINER_COUNT=$(echo "$CONTAINERS" | wc -w)
        echo "Total Containers: $CONTAINER_COUNT"
        echo ""
        
        for CONTAINER in $CONTAINERS; do
            echo "═══════════════════════════════════════════"
            echo "🔍 CONTAINER: $CONTAINER"
            echo "═══════════════════════════════════════════"
            
            IMAGE=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.spec.containers[?(@.name=='$CONTAINER')].image}")
            echo "🖼️  Image: $IMAGE"
            
            CONTAINER_READY=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.status.containerStatuses[?(@.name=='$CONTAINER')].ready}")
            echo "📊 Ready: $CONTAINER_READY"
            
            RESTARTS=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.status.containerStatuses[?(@.name=='$CONTAINER')].restartCount}" 2>/dev/null || echo "0")
            if [ "$RESTARTS" -gt 0 ]; then
                echo "⚠️  Restarts: $RESTARTS"
            fi
            
            WAITING_REASON=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.status.containerStatuses[?(@.name=='$CONTAINER')].state.waiting.reason}" 2>/dev/null)
            if [ -n "$WAITING_REASON" ]; then
                echo "⚠️  Waiting: $WAITING_REASON"
            fi
            
            TERMINATED_REASON=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.status.containerStatuses[?(@.name=='$CONTAINER')].state.terminated.reason}" 2>/dev/null)
            if [ -n "$TERMINATED_REASON" ]; then
                echo "⚠️  Terminated: $TERMINATED_REASON"
            fi
            
            echo ""
            echo "💾 RESOURCES:"
            CPU_REQ=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.spec.containers[?(@.name=='$CONTAINER')].resources.requests.cpu}")
            CPU_LIM=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.spec.containers[?(@.name=='$CONTAINER')].resources.limits.cpu}")
            MEM_REQ=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.spec.containers[?(@.name=='$CONTAINER')].resources.requests.memory}")
            MEM_LIM=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.spec.containers[?(@.name=='$CONTAINER')].resources.limits.memory}")
            echo "  CPU: ${CPU_REQ:-none}/${CPU_LIM:-none}"
            echo "  Memory: ${MEM_REQ:-none}/${MEM_LIM:-none}"
            echo ""
        done
        
        echo "📅 RECENT EVENTS:"
        kubectl get events -n "$NAMESPACE" --field-selector involvedObject.name="$POD_NAME" --sort-by='.lastTimestamp' | tail -10
        ;;
    
    "analyze-logs")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Pod name required"
            exit 1
        fi
        
        CONTAINER_NAME=$ADDITIONAL_PARAM
        echo "📜 ANALYZING LOGS: $POD_NAME"
        echo ""
        
        if [ -n "$CONTAINER_NAME" ]; then
            LOGS=$(kubectl logs "$POD_NAME" -n "$NAMESPACE" -c "$CONTAINER_NAME" --tail=200 2>&1)
        else
            LOGS=$(kubectl logs "$POD_NAME" -n "$NAMESPACE" --tail=200 2>&1)
        fi
        
        echo "🔍 ERROR ANALYSIS:"
        echo ""
        
        ERRORS=$(echo "$LOGS" | grep -i "error\|exception\|fatal" | tail -10)
        if [ -n "$ERRORS" ]; then
            echo "❌ Errors found:"
            echo "$ERRORS"
            echo ""
        fi
        
        echo "📋 RECENT LOGS (Last 50 lines):"
        echo "$LOGS" | tail -50
        ;;
    
    "check-resources")
        echo "📊 RESOURCE ANALYSIS"
        echo ""
        echo "🖥️  NODES:"
        kubectl top nodes 2>/dev/null || echo "⚠️  Metrics unavailable"
        echo ""
        echo "📦 PODS IN $NAMESPACE:"
        kubectl top pods -n "$NAMESPACE" 2>/dev/null || echo "⚠️  Metrics unavailable"
        ;;
    
    "network-check")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Pod/Service name required"
            exit 1
        fi
        
        echo "🌐 NETWORK DIAGNOSTICS: $POD_NAME"
        echo ""
        
        if kubectl get service "$POD_NAME" -n "$NAMESPACE" &>/dev/null; then
            echo "📋 SERVICE:"
            kubectl get service "$POD_NAME" -n "$NAMESPACE" -o wide
            echo ""
            echo "🎯 ENDPOINTS:"
            kubectl get endpoints "$POD_NAME" -n "$NAMESPACE"
        elif kubectl get pod "$POD_NAME" -n "$NAMESPACE" &>/dev/null; then
            POD_IP=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath='{.status.podIP}')
            echo "📍 Pod IP: $POD_IP"
        else
            echo "❌ Resource not found"
            exit 1
        fi
        ;;
    
    "validate-config")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Pod name required"
            exit 1
        fi
        
        echo "⚙️  CONFIG VALIDATION: $POD_NAME"
        echo ""
        
        echo "📦 CONFIGMAPS:"
        CONFIGMAPS=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.volumes[*].configMap.name}' 2>/dev/null)
        if [ -n "$CONFIGMAPS" ]; then
            for cm in $CONFIGMAPS; do
                if kubectl get configmap "$cm" -n "$NAMESPACE" &>/dev/null; then
                    echo "✅ $cm"
                else
                    echo "❌ $cm (NOT FOUND)"
                fi
            done
        else
            echo "None"
        fi
        
        echo ""
        echo "🔐 SECRETS:"
        SECRETS=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.volumes[*].secret.secretName}' 2>/dev/null)
        if [ -n "$SECRETS" ]; then
            for secret in $SECRETS; do
                if kubectl get secret "$secret" -n "$NAMESPACE" &>/dev/null; then
                    echo "✅ $secret"
                else
                    echo "❌ $secret (NOT FOUND)"
                fi
            done
        else
            echo "None"
        fi
        ;;
    
    "compare-pods")
        if [ -z "$POD_NAME" ] || [ -z "$ADDITIONAL_PARAM" ]; then
            echo "❌ Error: Two pod names required"
            exit 1
        fi
        
        echo "🔄 COMPARING PODS"
        echo "Pod 1: $POD_NAME"
        echo "Pod 2: $ADDITIONAL_PARAM"
        echo ""
        
        echo "📊 STATUS:"
        echo "Pod 1: $(get_pod_status "$POD_NAME" "$NAMESPACE")"
        echo "Pod 2: $(get_pod_status "$ADDITIONAL_PARAM" "$NAMESPACE")"
        echo ""
        
        echo "🖼️  IMAGES:"
        echo "Pod 1: $(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.containers[*].image}')"
        echo "Pod 2: $(kubectl get pod "$ADDITIONAL_PARAM" -n "$NAMESPACE" -o jsonpath='{.spec.containers[*].image}')"
        ;;
    
    "restart-pod")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Pod name required"
            exit 1
        fi
        
        if ! pod_exists "$POD_NAME" "$NAMESPACE"; then
            echo "❌ Pod not found"
            exit 1
        fi
        
        CONTROLLER=$(check_pod_controller "$POD_NAME" "$NAMESPACE")
        
        if [ "$CONTROLLER" = "STANDALONE" ]; then
            echo "❌ CANNOT RESTART STANDALONE POD"
            echo "This pod is not managed by any controller."
            echo "If deleted, it will NOT be recreated."
            exit 1
        else
            IFS=':' read -r CONTROLLER_KIND CONTROLLER_NAME <<< "$CONTROLLER"
            echo "✅ Pod managed by: $CONTROLLER_KIND/$CONTROLLER_NAME"
            echo "Deleting pod..."
            kubectl delete pod "$POD_NAME" -n "$NAMESPACE"
            echo "✅ Pod will be recreated automatically"
        fi
        ;;
    
    "force-pull-image")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Deployment name required"
            exit 1
        fi
        
        if ! kubectl get deployment "$POD_NAME" -n "$NAMESPACE" &>/dev/null; then
            echo "❌ Deployment not found"
            exit 1
        fi
        
        kubectl patch deployment "$POD_NAME" -n "$NAMESPACE" -p "{\"spec\":{\"template\":{\"metadata\":{\"annotations\":{\"kubectl.kubernetes.io/restartedAt\":\"$(date +%Y-%m-%dT%H:%M:%S%z)\"}}}}}"
        echo "✅ Deployment updated - pods will restart"
        ;;
    
    "scale-deployment")
        if [ -z "$POD_NAME" ] || [ -z "$ADDITIONAL_PARAM" ]; then
            echo "❌ Error: Deployment name and replica count required"
            exit 1
        fi
        
        REPLICAS=$ADDITIONAL_PARAM
        
        if ! [[ "$REPLICAS" =~ ^[0-9]+$ ]]; then
            echo "❌ Replica count must be a number"
            exit 1
        fi
        
        if ! kubectl get deployment "$POD_NAME" -n "$NAMESPACE" &>/dev/null; then
            echo "❌ Deployment not found"
            exit 1
        fi
        
        kubectl scale deployment "$POD_NAME" -n "$NAMESPACE" --replicas="$REPLICAS"
        echo "✅ Deployment scaled to $REPLICAS replicas"
        ;;
    
    "cleanup-failed-pods")
        echo "🧹 CLEANING UP FAILED PODS"
        
        FAILED=$(kubectl get pods -n "$NAMESPACE" --field-selector=status.phase=Failed -o name 2>/dev/null)
        if [ -n "$FAILED" ]; then
            echo "Deleting failed pods..."
            echo "$FAILED" | xargs kubectl delete -n "$NAMESPACE"
        else
            echo "No failed pods"
        fi
        
        COMPLETED=$(kubectl get pods -n "$NAMESPACE" --field-selector=status.phase=Succeeded -o name 2>/dev/null)
        if [ -n "$COMPLETED" ]; then
            echo "Deleting completed pods..."
            echo "$COMPLETED" | xargs kubectl delete -n "$NAMESPACE"
        else
            echo "No completed pods"
        fi
        
        echo "✅ Cleanup complete"
        ;;
    
    "get-pods")
        echo "📋 PODS IN $NAMESPACE"
        kubectl get pods -n "$NAMESPACE" -o wide
        ;;
    
    "get-pod-containers")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Pod name required"
            exit 1
        fi
        
        echo "📦 CONTAINERS IN: $POD_NAME"
        echo ""
        
        CONTAINERS=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.containers[*].name}')
        COUNT=0
        for CONTAINER in $CONTAINERS; do
            COUNT=$((COUNT + 1))
            IMAGE=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.spec.containers[?(@.name=='$CONTAINER')].image}")
            READY=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath="{.status.containerStatuses[?(@.name=='$CONTAINER')].ready}")
            echo "$COUNT. $CONTAINER"
            echo "   Image: $IMAGE"
            echo "   Ready: $READY"
            echo ""
        done
        ;;
    
    "get-deployments")
        echo "📊 DEPLOYMENTS IN $NAMESPACE"
        kubectl get deployments -n "$NAMESPACE" -o wide
        ;;
    
    "describe-deployment")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Deployment name required"
            exit 1
        fi
        
        echo "📊 DEPLOYMENT: $POD_NAME"
        kubectl describe deployment "$POD_NAME" -n "$NAMESPACE"
        ;;
    
    "get-statefulsets")
        echo "📊 STATEFULSETS IN $NAMESPACE"
        kubectl get statefulsets -n "$NAMESPACE" -o wide 2>/dev/null || echo "No StatefulSets found"
        ;;
    
    "describe-statefulset")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: StatefulSet name required"
            exit 1
        fi
        
        echo "📊 STATEFULSET: $POD_NAME"
        kubectl describe statefulset "$POD_NAME" -n "$NAMESPACE"
        ;;
    
    "get-daemonsets")
        echo "📊 DAEMONSETS IN $NAMESPACE"
        kubectl get daemonsets -n "$NAMESPACE" -o wide 2>/dev/null || echo "No DaemonSets found"
        ;;
    
    "describe-daemonset")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: DaemonSet name required"
            exit 1
        fi
        
        echo "📊 DAEMONSET: $POD_NAME"
        kubectl describe daemonset "$POD_NAME" -n "$NAMESPACE"
        ;;
    
    "get-services")
        echo "🌐 SERVICES IN $NAMESPACE"
        kubectl get services -n "$NAMESPACE" -o wide
        ;;
    
    "describe-service")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Service name required"
            exit 1
        fi
        
        echo "🌐 SERVICE: $POD_NAME"
        kubectl describe service "$POD_NAME" -n "$NAMESPACE"
        ;;
    
    "get-nodes")
        echo "🖥️  CLUSTER NODES"
        kubectl get nodes -o wide
        echo ""
        echo "📊 RESOURCE USAGE:"
        kubectl top nodes 2>/dev/null || echo "⚠️  Metrics unavailable"
        ;;
    
    "describe-node")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Node name required"
            exit 1
        fi
        
        echo "🖥️  NODE: $POD_NAME"
        kubectl describe node "$POD_NAME"
        ;;
    
    "get-namespaces")
        echo "📦 NAMESPACES"
        kubectl get namespaces
        ;;
    
    "get-events")
        echo "📅 RECENT EVENTS IN $NAMESPACE"
        kubectl get events -n "$NAMESPACE" --sort-by='.lastTimestamp' | tail -20
        ;;
    
    "get-logs")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Pod name required"
            exit 1
        fi
        
        CONTAINER_NAME=$ADDITIONAL_PARAM
        if [ -n "$CONTAINER_NAME" ]; then
            kubectl logs "$POD_NAME" -n "$NAMESPACE" -c "$CONTAINER_NAME" --tail=100
        else
            kubectl logs "$POD_NAME" -n "$NAMESPACE" --tail=100
        fi
        ;;
    
    "get-previous-logs")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Pod name required"
            exit 1
        fi
        
        CONTAINER_NAME=$ADDITIONAL_PARAM
        if [ -n "$CONTAINER_NAME" ]; then
            kubectl logs "$POD_NAME" -n "$NAMESPACE" -c "$CONTAINER_NAME" --previous --tail=100 2>/dev/null || echo "⚠️  No previous logs"
        else
            kubectl logs "$POD_NAME" -n "$NAMESPACE" --previous --tail=100 2>/dev/null || echo "⚠️  No previous logs"
        fi
        ;;
    
    "describe-pod")
        if [ -z "$POD_NAME" ]; then
            echo "❌ Error: Pod name required"
            exit 1
        fi
        kubectl describe pod "$POD_NAME" -n "$NAMESPACE"
        ;;
    
    *)
        echo "❌ Unknown action: $ACTION"
        exit 1
        ;;
esac

exit 0
