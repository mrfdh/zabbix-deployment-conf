# Podman / Kubernetes Deployment

This directory contains container orchestration manifests to run the Zabbix monitoring stack inside rootless Podman pods or a lightweight Kubernetes environment. Used for Quadlet for autostart using systemd, not yet tested with actual k8s set up.

## Running with Podman

Podman supports native Kubernetes YAML manifests via `podman play kube`.

### 1. Create Persistent Volumes

Before deploying the pod, ensure the required volume directories or volume claims are created:

```bash
podman volume create zabbix-postgres-data
podman volume create zabbix-snmptraps-data
```

### 2. Start the Pod

```bash
podman play kube zabbix-pod.yml
```

### 3. Check Pod Status

```bash
podman pod ps
podman ps --filter "pod=zabbix-server-pod"
```

### 4. Stop and Clean Up

```bash
podman play kube --down zabbix-pod.yml
```

## Running with Kubernetes (k3s / minikube)

Apply the manifest to your cluster namespace:

```bash
kubectl apply -f zabbix-pod.yml
```
