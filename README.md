# Enterprise Zabbix Network Monitoring Stack

[![Docker Compose](https://img.shields.io/badge/Docker%20Compose-v2+-blue?logo=docker&logoColor=white)](https://www.docker.com/)
[![Zabbix](https://img.shields.io/badge/Zabbix-Enterprise%20Monitoring-red?logo=zabbix&logoColor=white)](https://www.zabbix.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15--Alpine-336791?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![SNMP](https://img.shields.io/badge/Protocol-SNMPv2c%20%7C%20SNMPv3%20%7C%20Traps-success)](#architecture)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A containerized, production-tuned **Zabbix Network Monitoring Stack** designed for ISP core networks and FTTH (Fiber-to-the-Home) infrastructure. Originally developed and operated during my tenure as a **NOC Engineer Intern**, this stack delivers real-time telemetry, asynchronous SNMP trap ingestion, and proactive fault detection across network switches, routers, and Optical Line Terminals (OLTs).

---

## Production Dashboards

### 1. FTTH GPON / EPON OLT Optical Budget Monitoring
Monitors PON ports and per-subscriber ONU optical receive power (RX Power in dBm). Enables proactive detection of fiber bending, dirty connectors, or attenuation before customer-impacting outages occur.

![OLT GPON Optical Dashboard](docs/images/olt-gpon-optical-dashboard.png)

* **Key Insights Tracked:**
  * **Optical Signal Classification:** Honeycomb status indicators for ONU optical power (`-18 to -23 dBm` normal, `-24 to -25 dBm` warning, `< -26 dBm` critical attenuation).
  * **Hardware Uptime & Errors:** Inbound/outbound packet error tracking and uptime per OLT chassis.
  * **Multi-PON Port Segregation:** Dedicated telemetry across PON 1 through PON 4 distribution trees.

---

### 2. Core & Distribution Switch Telemetry
Monitors L2/L3 infrastructure switches handling multi-gigabit traffic across high-capacity SFP+ uplinks.

![Switch Metrics Dashboard](docs/images/switch-metrics-dashboard.png)

* **Key Insights Tracked:**
  * **Interface Throughput:** High-speed 10G SFP+ uplink utilization in Gbps and Mbps.
  * **Interface State Matrix:** Honeycomb visualization of active vs. down interfaces.
  * **Hardware Health:** Real-time CPU load gauges and mainboard thermal sensors (°C) with predictive thresholds.

---

## System Architecture

```
┌────────────────────────────────────────────────────────┐
│               Managed Network Infrastructure           │
│   • Core/Distribution Switches (MikroTik)              │
│   • FTTH OLTs (Hioso, GPON/EPON) & Customer ONUs       │
└────────────────┬───────────────────────┬───────────────┘
                 │ Polling (SNMP Get)    │ Asynchronous Traps (UDP 162)
                 ▼                       ▼
      ┌────────────────────┐   ┌────────────────────┐
      │   Zabbix Server    │   │  Zabbix SNMP Traps │
      │   (Core Poller)    │   │  (snmptrapd daemon)│
      └─────────┬──────────┘   └─────────┬──────────┘
                │                        │ Ingest Traps
                │   Shared Data / Events │
                ├────────────────────────┘
                ▼
      ┌────────────────────┐          ┌────────────────────┐
      │     PostgreSQL     │◀─────────┤   Zabbix Web UI    │
      │    (Metrics DB)    │          │  (Nginx + PHP-FPM) │
      └────────────────────┘          └──────────▲─────────┘
                                                 │ HTTPS / HTTP:8180
                                                 │
                                           [ NOC Engineers ]
```

---

## Stack Components & Capacity Tuning

| Service | Container Image | Port Binding | Resource Limit | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **PostgreSQL** | `postgres:15-alpine` | Internal | `256 MB RAM` | Relational storage for metrics, history, triggers, and configuration. |
| **Zabbix Server** | `zabbix-server-pgsql:latest` | `127.0.0.1:10051`<br>`127.0.0.1:10050` | `384 MB RAM` | Central polling engine with 20 general pollers and 20 dedicated SNMP pollers. |
| **SNMP Trapper** | `zabbix-snmptraps:alpine-latest` | `0.0.0.0:162/udp` | `256 MB RAM` | Receives spontaneous linkDown/linkUp and hardware alerts immediately without waiting for poll intervals. |
| **Zabbix Web** | `zabbix-web-nginx-pgsql:latest` | `127.0.0.1:8180` | `512 MB RAM` | Nginx-driven responsive dashboard and management UI. |

### Why Dedicated SNMP Pollers?
Standard Zabbix pollers handle ICMP, agent queries, and simple checks. Allocating **20 dedicated SNMP pollers** (`ZBX_STARTSNMPPOLLERS=20`) isolates SNMP queue latency, ensuring that large MIB walks or slow SNMP devices never starve general health checks.

---

## Repository Structure

```text
zabbix-deployment-conf/
├── .env.example                      # Production environment template
├── .gitignore                        # Git exclusion rules
├── LICENSE                           # MIT License
├── README.md                         # Main documentation & showcase
├── docker-compose.yml                # Docker Compose orchestration file
│
├── docs/                             # Engineering guides & documentation
│   ├── images/                       # High-resolution dashboard screenshots
│   ├── snmp-configuration.md         # Device setup guide (Cisco, MikroTik, OLT)
│   └── alerting-guide.md             # Incident escalation & Telegram bot alerting
│
├── deployments/
│   └── podman-kube/
│       ├── README.md                 # Podman Play / Kube guide
│       └── zabbix-pod.yml            # Podman/Kubernetes pod definition
│
├── templates/                        # Zabbix XML/YAML host templates
│   ├── README.md                     # Template import & LLD guide
│   └── template-network-switch-snmp.yaml # Switch CPU, Temp, SFP+ template
│
├── snmp/                             # SNMP Trap & MIB resources
│   ├── snmptrapd.conf.example        # snmptrapd daemon configuration
│   └── mibs/                         # Directory for custom vendor MIBs
│
└── scripts/                          # NOC operational helper scripts
    ├── backup-db.sh                  # Automated PostgreSQL backup with retention
    └── test-snmp-trap.sh             # Sends simulated SNMP traps for verification
```

---

## Quick Start

### Prerequisites
* [Docker Engine](https://docs.docker.com/engine/install/) (v24.0+) & Docker Compose (v2.0+)
* Net-SNMP utilities (optional, for testing trap ingestion)

### 1. Clone & Configure Environment

```bash
git clone https://github.com/mrfdh/zabbix-deployment-conf.git
cd zabbix-deployment-conf

# Copy environment template
cp .env.example .env

# Edit passwords and configuration
nano .env
```

### 2. Launch the Stack

```bash
docker compose up -d
```

Verify that all containers are healthy:

```bash
docker compose ps
```

### 3. Access the Web Dashboard

Open your browser and navigate to:
* **URL:** `http://localhost:8180`
* **Default Username:** `Admin`
* **Default Password:** `zabbix`

> [!IMPORTANT]
> Immediately change the default admin password upon initial login under **User settings** -> **Profile**.

---

## 🛠️ Operations & Verification

### Test SNMP Trap Reception
Verify that the `zabbix-snmptraps` container is properly capturing and processing UDP 162 packets:

```bash
./scripts/test-snmp-trap.sh 127.0.0.1 162 public
```

### Automated Database Backup
Create a compressed timestamped dump of the PostgreSQL database:

```bash
./scripts/backup-db.sh ./backups
```

---

## Security Best Practices

1. **Localhost Binding:** By default, Web and Server ports bind to `127.0.0.1`. In production, expose the Web UI exclusively through a reverse proxy (Nginx, Traefik, or Caddy) with TLS/HTTPS, or restrict access through a WireGuard / OpenVPN management network.
2. **SNMPv3:** For production environments spanning untrusted segments, utilize SNMPv3 with `authPriv` (SHA-256 authentication and AES encryption) rather than unencrypted SNMPv2c community strings.
3. **Restricted SNMP ACLs:** On target switches and routers, always bind SNMP communities to dedicated management IP access lists. See the [SNMP Configuration Guide](docs/snmp-configuration.md).

---

## License

Distributed under the [MIT License](LICENSE). Feel free to use, modify, and distribute for personal and professional infrastructure projects.
