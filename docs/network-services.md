# Network Services

## Overview

The RetroHub lab uses an isolated Hyper-V Internal virtual switch. DC01 provides DNS and DHCP services for the lab network.

| Property | Value |
|---|---|
| Virtual switch | `Virtual Switch - LAB-AD` |
| Switch type | Internal |
| IPv4 subnet | `192.168.100.0/24` |
| Default gateway | Not configured |
| DNS domain | `ad.retrohub.test` |

## IP Addressing

| Device | IPv4 address | Assignment |
|---|---|---|
| Host vEthernet | `192.168.100.1/24` | Static |
| DC01 | `192.168.100.10/24` | Static |
| FS01 | `192.168.100.20/24` | Static |
| CLIENT01 | `192.168.100.100/24` | DHCP lease |

## Network Isolation

The Internal switch allows communication between the host and connected virtual machines. It does not bridge the lab directly to the physical LAN.

This is important because DC01 provides DHCP: keeping the lab on an Internal switch prevents its DHCP service from distributing addresses to devices on the physical network.

No default gateway is configured because the lab does not require internet or external network access.

## DNS Configuration

The DNS Server role is installed on DC01.

| Setting | Value |
|---|---|
| DNS server | `192.168.100.10` |
| DNS domain | `ad.retrohub.test` |

Domain clients use DC01 for name resolution. DNS also allows clients to locate Active Directory services through the domain's service (SRV) records.

Useful checks:

```powershell
# Inspect the local DNS configuration
ipconfig /all

# Resolve the domain controller
Resolve-DnsName DC01.ad.retrohub.test

# Query the LDAP service record used for DC discovery
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.ad.retrohub.test

# Check domain controller discovery
nltest /dsgetdc:ad.retrohub.test
```

## DHCP Configuration

The DHCP Server role also runs on DC01. A scope was created for the lab subnet.

| Setting | Value |
|---|---|
| Scope range | `192.168.100.100–192.168.100.200` |
| Subnet mask | `255.255.255.0` |
| Option 006 — DNS server | `192.168.100.10` |
| Option 015 — DNS domain | `ad.retrohub.test` |
| Option 003 — Router | Not configured |

CLIENT01 was configured to obtain its IPv4 settings automatically and received the `192.168.100.100` lease.

Useful client commands:

```powershell
ipconfig /release
ipconfig /renew
ipconfig /all
```

Useful DHCP server commands:

```powershell
Get-DhcpServerv4Scope
Get-DhcpServerv4OptionValue -ScopeId 192.168.100.0
Get-DhcpServerv4Lease -ScopeId 192.168.100.0 -AllLeases
```

## Validation

The network configuration was checked on the host and virtual machines. DHCP lease assignment, DNS resolution, and the static addressing of the servers were validated.

Screenshots are stored in [evidence/network](../evidence/network/).
