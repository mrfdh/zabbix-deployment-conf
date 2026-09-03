#!/usr/bin/env bash
# ==============================================================================
# Script: test-snmp-trap.sh
# Purpose: Sends a simulated SNMPv2 trap (linkDown) to the Zabbix SNMP Trapper
# Requires: snmptrap (net-snmp-utils / snmp package)
# Usage: ./scripts/test-snmp-trap.sh [TARGET_HOST] [PORT] [COMMUNITY]
# ==============================================================================

set -euo pipefail

TARGET_HOST="${1:-127.0.0.1}"
TARGET_PORT="${2:-162}"
COMMUNITY="${3:-public}"

echo "[*] Sending simulated SNMP trap to ${TARGET_HOST}:${TARGET_PORT} (Community: ${COMMUNITY})..."

if ! command -v snmptrap &> /dev/null; then
    echo "[!] Error: 'snmptrap' command not found."
    echo "    Install Net-SNMP tools:"
    echo "      Ubuntu/Debian: sudo apt-get install snmp"
    echo "      RHEL/Fedora:   sudo dnf install net-snmp-utils"
    echo "      Arch Linux:    sudo pacman -S net-snmp"
    exit 1
fi

# Send IF-MIB::linkDown trap
# OID: .1.3.6.1.6.3.1.1.5.3 (linkDown)
# Variable: ifIndex.1 = 1, ifDescr.1 = "sfp-sfpplus1-Uplink", ifAdminStatus.1 = 1, ifOperStatus.1 = 2 (down)
snmptrap -v 2c -c "${COMMUNITY}" "${TARGET_HOST}:${TARGET_PORT}" "" \
    1.3.6.1.6.3.1.1.5.3 \
    1.3.6.1.2.1.2.2.1.1.1 i 1 \
    1.3.6.1.2.1.2.2.1.2.1 s "sfp-sfpplus1-Uplink" \
    1.3.6.1.2.1.2.2.1.8.1 i 2

echo "[✓] Simulated linkDown trap dispatched successfully."
echo "    Check Zabbix Server logs or 'Monitoring -> Latest data' for host trap reception."
