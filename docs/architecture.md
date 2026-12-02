# Lab Architecture

## 1. Overview

The RetroHub Active Directory Lab is a virtualized infrastructure environment designed to simulate the core services of a small organization.

The architecture uses multiple Windows Server virtual machines and a Windows client to demonstrate centralized identity management, internal networking, name resolution, dynamic IP configuration, and file services.

The environment was built using Hyper-V and an isolated internal virtual switch to ensure that lab services remain separated from the physical network.

## 2. Virtualization Environment

| Component | Configuration |
|---|---|
| Hypervisor | Microsoft Hyper-V |
| Server OS | Windows Server 2025 |
| Client OS | Windows Pro |
| Network Type | Hyper-V Internal Switch |
| Virtual Switch | Virtual Switch - LAB-AD |
| Domain | ad.retrohub.test |
| Network | 192.168.100.0/24 |

The internal virtual switch allows communication between the host and the virtual machines while keeping the lab network isolated from the physical LAN.

## 3. Network Topology

```mermaid
flowchart TD
    HOST["Host Machine<br/>192.168.100.1"]
    SWITCH["Hyper-V Internal Switch<br/>LAB-AD"]

    DC["DC01<br/>192.168.100.10<br/>AD DS / DNS / DHCP"]
    FS["FS01<br/>192.168.100.20<br/>File Server"]
    CLIENT["CLIENT01<br/>DHCP: 192.168.100.100<br/>Windows Client"]

    HOST --- SWITCH
    SWITCH --- DC
    SWITCH --- FS
    SWITCH --- CLIENT
```

All virtual machines communicate through the same isolated IPv4 subnet.

No default gateway is configured because the lab is intentionally isolated and does not require external network connectivity.

## 4. Infrastructure Components

### 4.1 DC01 — Domain Controller

**Operating System:** Windows Server 2025 Desktop Experience

**IP Address:** `192.168.100.10/24`

DC01 provides the central identity and network services for the environment.

Installed roles and services:

- Active Directory Domain Services (AD DS)
- DNS Server
- DHCP Server
- Group Policy Management Console (GPMC)

Main responsibilities:

- Centralized authentication and directory management.
- Domain and organizational unit administration.
- Internal DNS resolution.
- Automatic IPv4 address assignment.
- Centralized Group Policy management.

### 4.2 FS01 — File Server

**Operating System:** Windows Server 2025 Server Core

**IP Address:** `192.168.100.20/24`

FS01 provides centralized file storage and access control through SMB shares and NTFS permissions.

Main responsibilities:

- Department-based file sharing.
- SMB share administration.
- NTFS permission management.
- Access control through Active Directory security groups.

The Server Core installation was selected to practice command-line and remote server administration while maintaining a smaller server installation footprint.

### 4.3 CLIENT01 — Domain Workstation

**Operating System:** Windows Pro

**IP Configuration:** DHCP

**Initial DHCP Lease:** `192.168.100.100`

CLIENT01 represents an employee workstation joined to the Active Directory domain.

Main responsibilities:

- Domain authentication.
- User-level Group Policy application.
- Automatic network configuration through DHCP.
- Access to department and public file shares.
- Validation of centralized security and configuration policies.

## 5. Domain Structure

The Active Directory domain uses the following configuration:

| Property | Value |
|---|---|
| Domain Name | `ad.retrohub.test` |
| NetBIOS Name | `RETROHUB` |
| Domain Controller | DC01 |
| DNS Server | `192.168.100.10` |

The organizational structure separates users, computers, and security groups.

```text
ad.retrohub.test
└── RetroHub
    ├── Users
    │   ├── HR
    │   ├── IT
    │   └── Finance
    ├── Computers
    │   ├── Workstations
    │   └── Servers
    └── Groups
```

The default Domain Controllers OU remains responsible for domain controller computer accounts.

## 6. IP Addressing Plan

The lab uses the `192.168.100.0/24` subnet.

| Device / Range | IP Address | Assignment |
|---|---|---|
| Host vEthernet | `192.168.100.1` | Static |
| DC01 | `192.168.100.10` | Static |
| FS01 | `192.168.100.20` | Static |
| CLIENT01 | `192.168.100.100` | DHCP lease |
| DHCP Scope | `192.168.100.100–200` | Dynamic |

Additional address ranges are reserved for infrastructure expansion and future lab systems.

The DHCP scope distributes addresses between `192.168.100.100` and `192.168.100.200`.

The following DHCP options are configured:

- Option 006 — DNS Server: `192.168.100.10`
- Option 015 — DNS Domain Name: `ad.retrohub.test`
- Option 003 — Router: Not configured

## 7. Network Isolation and Security

The lab uses an Internal Hyper-V virtual switch instead of an External switch.

This design provides:

- Communication between lab virtual machines.
- Communication between the host and the lab network.
- Separation from the physical LAN.
- Protection against accidentally exposing the lab DHCP service to the physical network.

The absence of a default gateway also prevents the lab from relying on an external router for connectivity.

## 8. Architecture Summary

The architecture separates infrastructure responsibilities across three virtual machines:

- **DC01:** Centralized identity, DNS, DHCP, and Group Policy services.
- **FS01:** Departmental file services and access control.
- **CLIENT01:** Domain workstation used for authentication and functional testing.

This design provides a practical foundation for learning Windows Server administration and can be extended with additional infrastructure and security monitoring components.

Future improvements may include dedicated administrative groups, centralized event collection, Sysmon deployment, and SIEM integration.
