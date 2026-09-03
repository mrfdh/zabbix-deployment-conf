# NOC Alerting & Escalation Guide

A critical component of a Network Operations Center (NOC) stack is automated alerting to ensure minimal Mean Time to Detect (MTTD) and Mean Time to Respond (MTTR).

---

## Escalation Matrix & Severity Mapping

| Severity | Color | Trigger Condition Example | Notification Channel | Response SLA |
| :--- | :--- | :--- | :--- | :--- |
| **Information** | Blue | Device rebooted, config change | NOC Logging / Audit Log | N/A |
| **Warning** | Yellow | ONU RX power between -24 dBm and -25 dBm | Telegram / Discord NOC Channel | 4 Hours |
| **Average** | Orange | Interface utilization > 80%, high temp | Telegram / Slack Channel | 1 Hour |
| **High** | Light Red | Core switch CPU > 85% for 5 mins | On-Call Engineer Pager / SMS | 30 Mins |
| **Disaster** | Red | Core uplink linkDown, OLT PON port loss | PagerDuty / Phone Call / Urgent Bot | < 15 Mins |

---

## Setting Up Telegram Bot Alerts in Zabbix

Zabbix includes native Telegram media type support:

1. Create a Telegram bot via `@BotFather` and retrieve the Bot Token.
2. Obtain your NOC Group Chat ID (e.g. `-100xxxxxxxxxx`).
3. In Zabbix Web UI:
   - Go to **Alerts** -> **Media types**.
   - Select **Telegram**.
   - Set the parameter `bot_token` to your bot token.
4. Add user media:
   - Go to **Users** -> **Users** -> your user profile -> **Media**.
   - Add **Telegram** with your `chat_id`.
5. Verify alert messages contain key contextual fields:
   - Host Name and IP address
   - Interface name & current traffic/optical power reading
   - Event duration & recovery notice
