# Troubleshooting

## Wazuh

### Agent not connecting
- Check agent status: `sudo systemctl status wazuh-agent`
- Check manager IP in `/var/ossec/etc/ossec.conf` on agent.
- Confirm ports 1514/1515 TCP open from agent to manager.
- Check manager: `sudo /var/ossec/bin/agent_control -l`
- Logs: `/var/ossec/logs/ossec.log`

### No alerts appearing
- Confirm log source is configured (`localfile` block).
- Check `wazuh-analysisd -t` for rule errors.
- Use `wazuh-logtest` to test rule matching.
- Verify time sync (NTP) across hosts.

### Rule syntax error
- Run: `sudo /var/ossec/bin/wazuh-analysisd -t`
- Common issues: duplicate IDs, missing closing tags, invalid `if_sid` references.

## Suricata

### Suricata not starting
- `sudo suricata -T -c /etc/suricata/suricata.yaml -v`
- Check interface name matches (`ip a`).
- Ensure mirror interface is up: `sudo ip link set eth1 up promisc on`

### No alerts in eve.json
- Confirm HOME_NET matches lab subnet.
- Confirm traffic is mirrored to the sensor interface: `sudo tcpdump -i eth1 -c 10`
- Confirm rules loaded: check `suricata.log` for "rules loaded".
- Confirm local.rules is in the configured rule path.

### High CPU/memory
- Reduce `detect.profile` to `low`.
- Limit enabled rule sets.
- Disable unused app-layer protocols.

## pfSensor / pfSense

### No syslog reaching Wazuh
- Verify remote syslog config points to `10.10.20.10:514`.
- Test with `logger -n 10.10.20.10 -P 514 "pfsensor test"`.
- Check pfSense firewall allows UDP 514 to SOC zone.

### Mirror not working
- Confirm SPAN interface assigned and enabled.
- Confirm Suricata sensor NIC is on vmbr3.
- Run tcpdump on Suricata: `sudo tcpdump -i eth1`.

## MISP

### API 403/401
- Verify API key in `.env`.
- Confirm user has API access in MISP.
- Check base URL and TLS certificate.

### Slow enrichment
- Limit feed size.
- Use local caching for repeated lookups (future improvement).

## IRIS

### Case creation fails
- Verify API key and URL.
- Check IRIS service health: `docker compose ps` (if Docker deployment).
- Confirm JSON payload matches API version.

## Tailscale

### Can't reach management
- `tailscale status` on both ends.
- Check ACL policy allows the device tag/user.
- Confirm routes/advertised IPs if using subnet routing.

## SSH / PuTTY

### Connection refused
- `sudo systemctl status ssh`
- Check UFW: `sudo ufw status`
- Confirm correct IP/port.

### Key auth fails
- Check permissions: `~/.ssh` 700, `authorized_keys` 600.
- Check `/etc/ssh/sshd_config` allows pubkey auth.
- Review `/var/log/auth.log`.

## General

### Time drift (breaks correlation)
- `timedatectl status` on all nodes.
- Enable chrony/ntp and point to same source.
- Wazuh/Suricata timestamps must be consistent.
