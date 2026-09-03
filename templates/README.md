# Zabbix Monitoring Templates

This directory contains production-ready Zabbix templates tailored for network infrastructure and ISP/FTTH monitoring.

## Included Templates

| Template File | Description | Target Hardware | Key Metrics |
| :--- | :--- | :--- | :--- |
| `template-network-switch-snmp.yaml` | Core & Distribution Switch Telemetry | MikroTik, Cisco, Ubiquiti EdgeSwitch | CPU load, chassis temperature (°C), uptime, SFP+ interface traffic |
| `template-olt-hioso.yaml` | OLT Hioso Telemetry | Hioso | Uplink Ethernet/SFP interface, Per PON -- ONU Rx Power, etc. |
| `template-olt-hsgq.yaml` | OLT HSGQ Telemetry | HSGQ | Uplink Ethernet/SFP interface, ONU Rx Power, etc. |

## FTTH / OLT Optical Monitoring Architecture

As highlighted in the project dashboard (`docs/images/olt-gpon-optical-dashboard.png`), monitoring Optical Line Terminals (OLTs) focuses on the optical link budget:

- **PON Port Health**: Aggregate traffic, total registered ONUs/ONTs, and packet error counters.
- **ONU RX Optical Power (dBm)**:
  - **Healthy Signal**: `-18 dBm` to `-23 dBm` (Optimal GPON/EPON range)
  - **Warning Threshold**: `-24 dBm` to `-25 dBm` (Slight attenuation; potential dirty connector or macro-bend)
  - **Critical / Disaster**: `< -26 dBm` or `LOS (Loss of Signal)` (Imminent dropouts or fiber cut)

## How to Import Templates

1. Log into the Zabbix Web UI (`http://localhost:8180`).
<!-- 2. Navigate to **Data collection** -> **Templates** (or **Configuration** -> **Templates** depending on Zabbix version). -->
2. Navigate to **Data collection** -> **Hosts**.
3. Click **Import** in the upper-right corner.
4. Select the desired `.yaml` template file from this directory.
5. Check **Update existing** and/or **Create new** (if there is already other hosts so that it wont override it), then click **Import**.
