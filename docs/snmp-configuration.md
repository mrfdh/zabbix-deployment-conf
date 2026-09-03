# Network Device SNMP Configuration Guide

To enable metric collection from network devices, configure SNMP access with restricted community strings and source IP filtering.

---

## 1. MikroTik RouterOS

### Enable SNMPv2c
```routeros
# Set system contact and location
/snmp set enabled=yes contact="NOC Team <noc@example.com>" location="DC-Rack-01"

# Create community string restricted to the Zabbix Server IP
/snmp community add name=noc_community addresses=192.168.10.50/32 read-access=yes
```

### Enable SNMPv3 (Recommended for Production)
```routeros
/snmp community add name=noc_v3 security=private \
    authentication-protocol=SHA1 authentication-password="AuthSecretPassword" \
    encryption-protocol=AES encryption-password="PrivSecretPassword" \
    addresses=192.168.10.50/32
```

---

## 2. Cisco IOS / IOS-XE Switches & Routers

### Configure SNMPv2c with ACL
```cisco
! Define ACL permitting only the Zabbix Server host
ip access-list standard ACL-ZABBIX-POLLER
 permit 192.168.10.50
 deny any log

! Apply SNMP community string tied to the ACL
snmp-server community noc_community RO ACL-ZABBIX-POLLER
snmp-server location DC-Rack-01
snmp-server contact NOC Team <noc@example.com>

! Enable link state and threshold traps
snmp-server enable traps snmp linkdown linkup
snmp-server host 192.168.10.50 version 2c noc_community
```

---

## 3. GPON / EPON OLT (e.g. Hioso, VSOL, ZTE)

Configure the SNMP agent via the OLT CLI or Web GUI:

1. **SNMP Agent**: Enable SNMP Service.
2. **Community String**: Set Read-Only community (e.g., `noc_community`).
3. **Trap Host**: Set Trap Server IP to the Zabbix SNMP Trapper host (`192.168.10.50`), port `162/udp`.
4. **ONU Optical Power Polling**: Ensure low-level discovery (LLD) is active for PON and ONU interface tables to capture RX/TX power in dBm.
