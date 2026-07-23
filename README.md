# Zabbix Network Monitoring

Zabbix monitoring stack for network infrastructure devices, built during my tenure as a NOC Engineer Intern.

## Overview

This repository contains the Zabbix configuration used to monitor network devices including routers, switches, OLTs, and other SNMP-enabled infrastructure equipment. The setup provides real-time visibility into device health, performance metrics, and fault detection across the network.

## Architecture

```
┌─────────────┐     ┌──────────────────┐     ┌───────────────┐
│  Network    │────▶│  Zabbix Server   │────▶│  PostgreSQL   │
│  Devices    │     │  (SNMP Polling)  │     │  (Metrics DB) │
│  (SNMP)     │     └────────┬─────────┘     └───────────────┘
└─────────────┘              │
                    ┌────────▼─────────┐
                    │  Zabbix Web UI   │
                    │  (Nginx)         │
                    └──────────────────┘

SNMP Traps:  Network Devices ──▶ SNMP Trap Receiver (UDP 162)
```

## Images

![Screenshot 1](ZABBIX2.png) ![Screenshot 2](ZABBIX3.png)

## Components

| Service             | Description                                      |
|---------------------|--------------------------------------------------|
| **PostgreSQL**      | Database backend for metrics and configuration   |
| **Zabbix Server**   | Core monitoring engine with SNMP pollers         |
| **Zabbix SNMP Traps** | Ingest SNMP trap notifications from devices    |
| **Zabbix Web**      | Nginx-served dashboard and administration UI     |

## Key Features

- SNMP Monitoring, polls network devices via SNMP for metrics such as interface utilization, CPU/memory load, temperature, and uptime
- SNMP Trap Receiver, captures asynchronous trap notifications (link down/up, threshold breaches, hardware failures) on port `162/udp`
- Scalable Polling, configured with 20 general pollers and 20 dedicated SNMP pollers for handling large device fleets
- Web Dashboard, browser-based interface for visualizing data, configuring triggers, and managing alerts
- Resource Limits, memory and resource constraints defined per service to operate efficiently on limited infrastructure

## Deployment

### Docker Compose

```bash
docker compose up -d
```

### Kubernetes / Podman Pod

Generated from Podman pod configuration:

```bash
kubectl create -f zabbix-kube.yml
```

## Access

| Service          | Endpoint            |
|------------------|---------------------|
| Zabbix Web UI    | `http://localhost:8180` |
| Zabbix Agent     | `localhost:10050`   |
| Zabbix Server    | `localhost:10051`   |
| SNMP Traps       | `udp://:162`        |

## Environment

| Variable              | Value          |
|-----------------------|----------------|
| Timezone              | Asia/Jakarta   |
| Database              | PostgreSQL 15  |
| SNMP Pollers          | 20             |
| Cache Size            | 256M           |

## Context

This project was developed during my internship as a NOC (Network Operations Center) Engineer, where I was responsible for maintaining and monitoring the organization's network infrastructure. The setup provided critical visibility into network device health and enabled proactive incident response.
