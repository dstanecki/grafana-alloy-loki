# Grafana + Alloy + Loki Take-Home Assessment

## Overview
Deploys the testcontainers/helloworld:1.2.0 Docker image and NodePort service to "default" namespace. Deploys up-to-date versions of Grafana, Alloy and Loki to the "system" namespace of the cluster. Using the configuration files in this repo, the stack is pre-configured to collect and store pod logs within the cluster (no PersistentVolume or external storage needed). A pre-configured Grafana dashboard displays the logs from helloworld pods and allows users to search the logs for a given string.

## Prerequisites:
- helm 
- kubectl
- minikube

## Deployment Instructions: 
1. chmod +x deploy.sh
2. ./deploy.sh

## Components
- Helm values (grafana-values.yaml, loki-values.yaml, alloy-values.yaml)
- config.alloy (used by deploy.sh to create a ConfigMap for Alloy)
- dashboard-configmap.yaml (Referenced by grafana-values.yaml to create a dashboard with hello-world pod logs and search text box)

## Access Grafana 
The deploy script outputs the grafana admin password and service link. You can navigate to that link in your browser and view "Hello world" pod logs under "Dashboards".
