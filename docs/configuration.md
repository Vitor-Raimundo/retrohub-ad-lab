# Configuration Reference

This document is a concise reference to the main configuration values and services implemented in the RetroHub lab. The [architecture document](architecture.md) describes the topology and machine roles; the topic-specific documents in this directory will contain deeper implementation details as they are completed.

## 1. Environment

| Property | Value |
|---|---|
| Hypervisor | Microsoft Hyper-V |
| Virtual switch | `Virtual Switch - LAB-AD` |
| Switch type | Internal |
| Domain | `ad.retrohub.test` |
| NetBIOS name | `RETROHUB` |
| Network | `192.168.100.0/24` |
| Default gateway | Not configured |

The Internal switch permits communication between the host and the lab virtual machines while isolating the lab DHCP service from the physical LAN.

## 2. Virtual Machines

| Machine | Operating system | Main roles | IPv4 |
|---|---|---|---|
| DC01 | Windows Server 2025 Desktop Experience | AD DS, DNS, DHCP, GPMC | `192.168.100.10/24` |
| FS01 | Windows Server 2025 Server Core | File Server, SMB | `192.168.100.20/24` |
| CLIENT01 | Windows Pro | Domain workstation | DHCP: `192.168.100.100` |

The host's virtual Ethernet adapter uses `192.168.100.1/24`.

## 3. Network Services

### DNS

DNS is hosted on DC01.

- DNS server: `192.168.100.10`
- DNS domain: `ad.retrohub.test`

Useful checks:

```powershell
Resolve-DnsName DC01.ad.retrohub.test
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.ad.retrohub.test
ipconfig /all
```

### DHCP

The DHCP Server role runs on DC01.

| Setting | Value |
|---|---|
| Scope | `192.168.100.100–192.168.100.200` |
| Subnet mask | `255.255.255.0` |
| Option 006 — DNS | `192.168.100.10` |
| Option 015 — DNS domain | `ad.retrohub.test` |
| Option 003 — Router | Not configured |

CLIENT01 obtains its IPv4 configuration automatically from this scope.

## 4. Active Directory

Domain: `ad.retrohub.test`  
NetBIOS: `RETROHUB`

The lab uses the following OU organization:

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

The default Domain Controllers OU is retained for domain controller computer accounts.

Department security groups:

| Group | Department |
|---|---|
| `GG_HR` | Human Resources |
| `GG_IT` | Information Technology |
| `GG_Finance` | Finance |

Test user accounts were created in their respective department OUs and assigned to the corresponding groups.

## 5. File Services

FS01 hosts the following directories and SMB shares:

| Directory | UNC path | Intended access |
|---|---|---|
| `C:\Shares\HR` | `\\FS01\HR` | `GG_HR` |
| `C:\Shares\IT` | `\\FS01\IT` | `GG_IT` |
| `C:\Shares\Finance` | `\\FS01\Finance` | `GG_Finance` |
| `C:\Shares\Public` | `\\FS01\Public` | Domain Users |

Both SMB share permissions and NTFS permissions are configured. Effective access is constrained by the combination of the two permission layers.

ABE is enabled to hide inaccessible files and folders within a share. It does not hide the names of separate SMB shares from users browsing the server.

## 6. Group Policy

The lab contains three main GPOs:

| GPO | Link | Purpose |
|---|---|---|
| `GPO - Domain Password and Lockout Policy` | Domain | Password and account lockout baseline |
| `GPO - Workstation Security Baseline` | `Computers/Workstations` | Firewall, inactivity limit, Guest account |
| `GPO - Department Drive Mapping` | `Users` | Department and public network drives |

Password and lockout settings:

- Password history: 10
- Minimum password length: 12 characters
- Password complexity: enabled
- Account lockout threshold: 5 invalid attempts
- Account lockout duration: 15 minutes
- Lockout counter reset: 15 minutes

Workstation baseline:

- Windows Defender Firewall enabled for Domain, Private, and Public profiles.
- Machine inactivity limit: 600 seconds.
- Guest account disabled.

Drive mapping uses Group Policy Preferences with item-level targeting:

| Department | Drive | UNC path |
|---|---|---|
| HR | H: | `\\FS01\HR` |
| IT | I: | `\\FS01\IT` |
| Finance | F: | `\\FS01\Finance` |
| Domain users | P: | `\\FS01\Public` |

## 7. PowerShell Automation

### Onboarding — `New-RetroHubUsers.ps1`

The script imports employee records from `scripts/new-users.csv`, maps each department to an OU and security group, checks whether the account already exists, prompts for an initial password, creates the AD account, and attempts to add it to the department group.

The CSV uses a semicolon delimiter and the following columns:

```csv
FirstName;LastName;SamAccountName;Department
Diego;Nunes;diego.nunes;HR
Elisa;Prado;elisa.prado;IT
Felipe;Costa;felipe.costa;Finance
```

### Offboarding — `Disable-RetroHubUser.ps1`

The script accepts a SamAccountName and a departure reason. It checks whether the account exists and is enabled, then attempts to:

1. Disable the AD account.
2. Remove membership in the department security group.
3. Record the departure date in the account description and the reason in the `info` attribute.
4. Move the account to the Disabled Users OU.

The script currently performs these operations in sequence. Its error handling should be strengthened so that a failed operation cannot be mistaken for a fully completed offboarding process.

## 8. Lab Scope and Limitations

This environment is designed for practice and demonstration, not production use.

- AD DS, DNS, and DHCP share one server.
- The virtual network is isolated and has no default gateway.
- Initial setup used the built-in domain Administrator account.
- The scripts are functional learning exercises and still require improvements to validation, error handling, and execution reporting.
- Centralized log collection, Sysmon, and SIEM monitoring are not yet deployed.

