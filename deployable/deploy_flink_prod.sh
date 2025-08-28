#!/bin/bash

set -euo pipefail

DEPLOYABLE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
YAML_FILE_PATH="${YAML_FILE_PATH:-${DEPLOYABLE_DIR}/yaml}"

NAMESPACE="flink-operator"

echo "🔧 Creating namespace (if not exists)..."
oc get ns "$NAMESPACE" >/dev/null 2>&1 || oc create namespace "$NAMESPACE"

echo "🔐 Applying ServiceAccount..."
oc apply -f "${YAML_FILE_PATH}/flink-serviceaccount.yaml" -n "$NAMESPACE"

echo "🔐 Applying Role..."
oc apply -f "${YAML_FILE_PATH}/flink-role.yaml" -n "$NAMESPACE"

echo "🔐 Applying RoleBinding..."
oc apply -f "${YAML_FILE_PATH}/flink-rolebinding.yaml" -n "$NAMESPACE"

echo "💾 Creating PersistentVolumeClaim for logs..."
oc apply -f "${YAML_FILE_PATH}/flink-logs-pvc.yaml" -n "$NAMESPACE"

echo "💾 Creating PersistentVolumeClaim for data..."
oc apply -f "${YAML_FILE_PATH}/flink-data-pvc.yaml" -n "$NAMESPACE"

echo "💾 Creating PersistentVolumeClaim for HA metadata (optional)..."
if [ -f "${YAML_FILE_PATH}/flink-ha-pvc.yaml" ]; then
  oc apply -f "${YAML_FILE_PATH}/flink-ha-pvc.yaml" -n "$NAMESPACE"
else
  echo "⚠️  Skipping flink-ha-pvc.yaml — file not found."
fi

echo "⚙️  Applying ConfigMap for flink-conf.yaml..."
if [ -f "${YAML_FILE_PATH}/flink-conf-configmap.yaml" ]; then
  oc apply -f "${YAML_FILE_PATH}/flink-conf-configmap.yaml" -n "$NAMESPACE"
else
  echo "⚠️  Skipping flink-conf-configmap.yaml — file not found."
fi

echo "🚀 Deploying production-grade FlinkDeployment..."
oc apply -f "${YAML_FILE_PATH}/prod-flink-deployment.yaml" -n "$NAMESPACE"

echo "🌐 Creating OpenShift Route for Flink Dashboard..."
oc apply -f "${YAML_FILE_PATH}/flink-dashboard-route.yaml" -n "$NAMESPACE"

echo "✅ All production resources deployed successfully in namespace '$NAMESPACE'."

