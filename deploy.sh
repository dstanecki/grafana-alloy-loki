#!/usr/bin/env bash
set -euo pipefail

NS="system"
GRAFANA_RELEASE="my-grafana"
LOKI_RELEASE="loki"
ALLOY_RELEASE="my-alloy"

# Ensure helm repos
helm repo add grafana https://grafana.github.io/helm-charts >/dev/null 2>&1 || true
helm repo update

# Create namespace if needed
kubectl get ns "$NS" >/dev/null 2>&1 || kubectl create ns "$NS"

# --- App under test ----------------------------------------------------------
kubectl apply -f helloworld.yaml

# --- Dashboards (ConfigMap with label grafana_dashboard=1) -------------------
kubectl apply -f dashboard-configmap.yaml

# --- Loki first --------------------------------------------------------------
# Assumes loki-values.yaml enables gateway if your Grafana datasource points to it.
helm upgrade --install "$LOKI_RELEASE" grafana/loki \
  -n "$NS" -f loki-values.yaml --create-namespace

# Wait for Loki (gateway and distributed components if enabled)
kubectl -n "$NS" rollout status deploy/"$LOKI_RELEASE"-gateway --timeout=180s || true

# --- Alloy (agent/collector) -------------------------------------------------
# Make Alloy ConfigMap idempotent
kubectl create configmap alloy-config \
  -n "$NS" \
  --from-file=config.alloy=./config.alloy \
  --dry-run=client -o yaml | kubectl apply -f -

helm upgrade --install "$ALLOY_RELEASE" grafana/alloy \
  -n "$NS" -f alloy-values.yaml

# --- Grafana ------------------------------------------------------------
helm upgrade --install "$GRAFANA_RELEASE" grafana/grafana \
  -n "$NS" -f grafana-values.yaml

# Wait for Grafana
kubectl -n "$NS" rollout status deploy/"$GRAFANA_RELEASE" --timeout=300s

# --- Handy outputs -----------------------------------------------------------
echo "Grafana admin password:"
kubectl get secret "$GRAFANA_RELEASE" -n "$NS" -o jsonpath='{.data.admin-password}' | base64 -d; echo

echo "Grafana service URL:"
minikube service "$GRAFANA_RELEASE" -n "$NS" --url || true
