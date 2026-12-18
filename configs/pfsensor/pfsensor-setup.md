# pfSensor (pfSense) Setup

## Role
pfSensor is the lab's network sensor/firewall node. It provides:
- Segmented routing/firewalling between zones
- Syslog export to Wazuh
- Traffic mirroring (SPAN) to Suricata

## Interface assignment

| pfSense name | Proxmox NIC | Zone | IP |
|---|---|---|---:|
| WAN/MGMT | net0 (vmbr0) | Management | 10.10.10.1/24 |
| SOC | net1 (vmbr1) | SOC | 10.10.20.1/24 |
| MON | net2 (vmbr2) | Monitored | 10.10.30.1/24 |
| SPAN | net3 (vmbr3) | Mirror | no IP |

## Syslog forwarding
- Status: System Logs -> Settings -> Remote Logging: Enabled
- Remote log server: `10.10.20.10:514`
- Protocol: UDP
- Contents: Firewall events, system events, DHCP, DNS resolver (as needed)

## Firewall rules (summary)

### MON (Monitored) interface
- ALLOW TCP from MON net to 10.10.20.10 port 1514-1515 (Wazuh agent)
- ALLOW UDP/TCP from MON net to 10.10.10.1 port 53 (DNS)
- ALLOW UDP from MON net to NTP server port 123
- ALLOW TCP from MON net to internet ports 80/443 (updates/testing)
- DENY all other to SOC/MGMT

### SOC interface
- ALLOW SOC net to MISP/IRIS/Wazuh as needed (intra-SOC)
- ALLOW TCP from 10.10.20.10 to 10.10.20.20/30 port 443 (integrations)
- DENY SOC initiated to MON except established/related

### MGMT
- ALLOW admin (Tailscale source/VPN) to Proxmox/SOC management ports
- DENY inbound from WAN

## Traffic mirroring
- Assign SPAN interface with no IP.
- Use bridge/mirror method appropriate to pfSense version/hardware.
- Lab alternative: use Proxmox bridge mirroring (`ovs` or `tc`/span port) to mirror MON traffic to vmbr3.
- Verify: run `tcpdump -i eth1` on Suricata and generate traffic from endpoint01.

## Hardening
- Change default admin password.
- Disable WAN admin access.
- Enable HTTPS for WebGUI.
- Use strong DNS settings; disable unnecessary services.
- Keep pfSense updated on deployment server only.
