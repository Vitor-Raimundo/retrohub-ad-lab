# Active Directory Domain Services

## Overview

Active Directory Domain Services (AD DS) provides centralized identity and computer management for the RetroHub lab. The domain controller is DC01, running Windows Server 2025.

| Property | Value |
|---|---|
| Domain | `ad.retrohub.test` |
| NetBIOS name | `RETROHUB` |
| Domain controller | DC01 |
| DC01 IPv4 | `192.168.100.10/24` |
| DNS server | `192.168.100.10` |

## Organizational Unit Structure

The domain uses OUs to organize user accounts, computers, and groups by administrative purpose.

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

The default **Domain Controllers** OU is retained for domain controller computer accounts.

## Department Security Groups

Three Global Security groups provide department-based membership:

| Group | Department |
|---|---|
| `GG_HR` | Human Resources |
| `GG_IT` | Information Technology |
| `GG_Finance` | Finance |

Test users were created and placed in their corresponding department OUs:

| Display name | SamAccountName | Department | Group |
|---|---|---|---|
| Ana Souza | `ana.souza` | HR | `GG_HR` |
| Bruno Lima | `bruno.lima` | IT | `GG_IT` |
| Carla Mendes | `carla.mendes` | Finance | `GG_Finance` |

Additional test accounts were created to exercise the onboarding automation.

## Domain Services

DC01 hosts the following roles:

- **AD DS:** centralized directory, authentication, users, groups, computers, and OUs.
- **DNS:** internal name resolution required by domain clients and domain controller discovery.
- **DHCP:** dynamic IPv4 configuration for the lab subnet.
- **Group Policy Management:** centralized configuration of domain and workstation policies.

DNS and DHCP details are documented in [Network Services](network-services.md). GPO configuration is covered in [Group Policy](group-policy.md).

## Useful Administration Commands

Run these commands from a system with the Active Directory PowerShell module and appropriate permissions.

```powershell
# List domain information
Get-ADDomain

# List organizational units
Get-ADOrganizationalUnit -Filter *

# List department security groups
Get-ADGroup -Filter 'Name -like "GG_*"'

# List users in the domain
Get-ADUser -Filter * -Properties Department

# Inspect a specific account and its group memberships
Get-ADUser ana.souza -Properties MemberOf, Department
Get-ADPrincipalGroupMembership ana.souza
```

## Validation

The lab's AD configuration was checked through the AD administrative tools and user-level tests. Evidence is stored in [evidence/active-directory](../evidence/active-directory/).

Validation includes the domain and OU structure, security groups, group membership, user accounts, and the availability of core domain services.
