# Configuration Guide

## 1. Overview

This document describes the configuration of the main infrastructure services deployed in the RetroHub Active Directory Lab.

The environment consists of three virtual machines running on an isolated Hyper-V network:

- DC01 — Domain Controller, DNS and DHCP.
- FS01 — File Server.
- CLIENT01 — Domain workstation.

The configuration covers Active Directory, DNS, DHCP, SMB file services, NTFS permissions, Group Policy, and PowerShell administration.

## 2. Active Directory Domain Services

### 2.1 Domain Deployment

Active Directory Domain Services (AD DS) was installed on DC01.

The server was promoted to a domain controller by creating a new forest with the following configuration:

| Property | Value |
|---|---|
| Domain | `ad.retrohub.test` |
| NetBIOS Name | `RETROHUB` |
| Domain Controller | DC01 |
| Server IP | `192.168.100.10` |

The domain provides centralized authentication, user management, computer management, and policy administration.

### 2.2 Organizational Units

The following Organizational Unit (OU) structure was created:

```text
RetroHub
├── Users
│   ├── HR
│   ├── IT
│   └── Finance
├── Computers
│   ├── Workstations
│   └── Servers
└── Groups
```

The structure separates user accounts, computer objects, and security groups according to their administrative purpose.

### 2.3 Security Groups and Users

Three Global Security groups were created to represent the organization's departments:

| Group | Department |
|---|---|
| `GG_HR` | Human Resources |
| `GG_IT` | Information Technology |
| `GG_Finance` | Finance |

Test accounts were created and assigned to their respective organizational units and security groups.

| User | Username | Department | Group |
|---|---|---|---|
| Ana Souza | `ana.souza` | HR | `GG_HR` |
| Bruno Lima | `bruno.lima` | IT | `GG_IT` |
| Carla Mendes | `carla.mendes` | Finance | `GG_Finance` |

These accounts were used to validate authentication, resource access, and Group Policy behavior.

## 3. DNS Configuration

The DNS Server role was deployed on DC01.

The server provides internal name resolution for domain-joined machines.

| Configuration | Value |
|---|---|
| DNS Server | `192.168.100.10` |
| DNS Domain | `ad.retrohub.test` |
| Primary DNS Host | DC01 |

DNS is essential for Active Directory because domain clients rely on DNS records to locate domain controllers and other domain services.

The configuration was validated by checking:

- Host A records.
- Active Directory domain controller SRV records.
- Client DNS configuration.
- Domain controller discovery.

The following commands can be used to inspect the DNS configuration:

```powershell
Resolve-DnsName DC01.ad.retrohub.test

Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.ad.retrohub.test

ipconfig /all
```

## 4. DHCP Configuration

The DHCP Server role was installed on DC01.

A DHCP scope was created for the `192.168.100.0/24` subnet.

### 4.1 Scope Configuration

| Property | Value |
|---|---|
| Scope Start | `192.168.100.100` |
| Scope End | `192.168.100.200` |
| Subnet Mask | `255.255.255.0` |
| DNS Server | `192.168.100.10` |
| DNS Domain | `ad.retrohub.test` |
| Default Gateway | Not configured |

The scope automatically assigns IPv4 addresses to client machines.

### 4.2 DHCP Options

The following DHCP options were configured:

- Option 006: DNS Server — `192.168.100.10`.
- Option 015: DNS Domain Name — `ad.retrohub.test`.
- Option 003: Router — Not configured.

No default gateway was configured because the network is isolated.

### 4.3 Client Configuration

CLIENT01 was initially configured with a static IP address.

The configuration was changed to obtain an IPv4 address automatically through DHCP.

The client successfully received the address `192.168.100.100`.

Useful verification commands:

```powershell
ipconfig /release
ipconfig /renew
ipconfig /all
```

## 5. File Services and SMB Configuration

FS01 was configured as the centralized file server.

The server uses Windows Server 2025 Server Core.

### 5.1 Directory Structure

The following directory structure was created:

```text
C:\Shares
├── HR
├── IT
├── Finance
└── Public
```

Each directory was exposed through a separate SMB share.

| Share | UNC Path |
|---|---|
| HR | `\\FS01\HR` |
| IT | `\\FS01\IT` |
| Finance | `\\FS01\Finance` |
| Public | `\\FS01\Public` |

### 5.2 Access Control

Access permissions were configured according to department membership.

| Resource | Authorized Users |
|---|---|
| HR | `GG_HR` |
| IT | `GG_IT` |
| Finance | `GG_Finance` |
| Public | Domain Users |

Administrative principals retain administrative access.

Both SMB share permissions and NTFS permissions participate in the effective access decision.

The more restrictive combination determines the final access result.

### 5.3 Access-Based Enumeration

Access-Based Enumeration (ABE) was enabled on the SMB shares.

ABE hides files and folders inside a share when users do not have permission to access them.

However, ABE does not automatically hide the names of separate SMB shares when browsing the file server.

Therefore, users may still see share names such as HR, IT, and Finance, even when they cannot access their contents.

ABE is treated as a usability feature rather than a replacement for access control.

## 6. Group Policy Configuration

Three Group Policy Objects (GPOs) were created to centralize security and workstation configuration.

### 6.1 Domain Password and Lockout Policy

**GPO:** `GPO - Domain Password and Lockout Policy`

**Link:** Domain level.

Configured settings:

| Setting | Value |
|---|---|
| Password History | 10 passwords |
| Minimum Password Length | 12 characters |
| Password Complexity | Enabled |
| Account Lockout Threshold | 5 invalid attempts |
| Account Lockout Duration | 15 minutes |
| Reset Lockout Counter After | 15 minutes |

These settings establish baseline password and account lockout requirements for the domain.

### 6.2 Workstation Security Baseline

**GPO:** `GPO - Workstation Security Baseline`

**Link:** `Computers/Workstations` OU.

Configured settings:

- Windows Defender Firewall enabled for Domain, Private, and Public profiles.
- Interactive logon machine inactivity limit set to 600 seconds.
- Guest account disabled.

The objective is to establish basic security settings for domain workstations.

### 6.3 Department Drive Mapping

**GPO:** `GPO - Department Drive Mapping`

**Link:** `Users` OU.

Drive Maps Group Policy Preferences were configured with item-level targeting based on security group membership.

| Department | Drive | Network Path |
|---|---|---|
| HR | H: | `\\FS01\HR` |
| IT | I: | `\\FS01\IT` |
| Finance | F: | `\\FS01\Finance` |
| All domain users | P: | `\\FS01\Public` |

This configuration automatically maps the appropriate network drives when users sign in.

## 7. PowerShell Administration

PowerShell was used for administrative tasks and workflow automation.

Two scripts were developed as part of the project.

### 7.1 User Onboarding

**Script:** `New-RetroHubUsers.ps1`

The onboarding script uses CSV input to automate employee account creation.

Main operations:

1. Import employee records from a CSV file.
2. Validate department information.
3. Determine the target OU and security group.
4. Check for existing accounts.
5. Create Active Directory user accounts.
6. Set an initial password during execution.
7. Enable the account and require a password change at first logon.
8. Add the user to the appropriate department group.
9. Provide an execution summary.

The exercise also covered input validation, duplicate detection, and error handling.

### 7.2 User Offboarding

**Script:** `Disable-RetroHubUser.ps1`

The offboarding script accepts a SamAccountName and a departure reason.

Main operations:

1. Locate and validate the Active Directory account.
2. Stop execution if the account does not exist or is already disabled.
3. Disable the account.
4. Remove department-group memberships.
5. Record the departure date and reason in AD attributes.
6. Move the account to a dedicated disabled-users OU.

The workflow focuses on preserving account information while disabling access.

In a real organization, additional actions would be necessary to revoke VPN access, cloud sessions, application permissions, authentication tokens, and other external access.

## 8. Configuration Principles

The following principles guided the implementation:

- Centralized identity management through Active Directory.
- Department-based access control through security groups.
- Separation of file storage and domain controller responsibilities.
- Centralized workstation configuration through Group Policy.
- Automation of repetitive administrative tasks.
- Network isolation to protect the physical LAN.
- Validation of configurations through administrative commands and user-level testing.

## 9. Limitations

This is a learning environment rather than a production deployment.

Some configurations were simplified for lab purposes, including the use of a single server for AD DS, DNS, and DHCP.

The environment also uses the built-in domain Administrator during initial setup.

A production implementation would require additional considerations regarding privileged access, service availability, monitoring, backup, and disaster recovery.
