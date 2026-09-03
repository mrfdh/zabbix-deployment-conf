# SNMP MIBs Directory

This folder is designated for custom and vendor-specific Management Information Base (MIB) files.

## Common Vendor MIBs

- **MikroTik**: `MIKROTIK-MIB.txt` (RouterOS system, health, interfaces)
- **Hioso / EPON / GPON OLT**: Vendor OLT MIBs for PON port metrics, ONU optical power, and status
- **Cisco Systems**: `CISCO-PROCESS-MIB`, `CISCO-ENTITY-SENSOR-MIB`
- **Standard IETF**: `IF-MIB`, `SNMPv2-MIB`, `HOST-RESOURCES-MIB`

## How to Mount MIBs in Docker

If you have custom MIBs, you can mount this directory into the `zabbix-server` and `zabbix-snmptraps` services in `docker-compose.yml`:

```yaml
volumes:
  - ./snmp/mibs:/usr/share/snmp/mibs:ro
```
