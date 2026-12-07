# RetroHub — Windows Server & Active Directory Lab

A hands-on infrastructure lab built with Hyper-V, Windows Server 2025, and Active Directory Domain Services (AD DS).

RetroHub simulates the core IT environment of a small organization. The project focuses on Windows infrastructure administration, centralized identity, network services, file access control, Group Policy, and PowerShell automation.

> This is a learning lab, not a production deployment. All organization names, accounts, domain names, and IP addresses are fictional.

## Lab Architecture

The environment contains three virtual machines connected through an isolated Hyper-V Internal switch.

| Component | Role | Address |
|---|---|---|
| DC01 | Active Directory, DNS, DHCP, Group Policy | `192.168.100.10` |
| FS01 | SMB file server | `192.168.100.20` |
| CLIENT01 | Domain-joined Windows workstation | DHCP: `192.168.100.100` |
| Host vEthernet | Host access to the lab network | `192.168.100.1` |

- **Hypervisor:** Microsoft Hyper-V
- **Virtual switch:** `Virtual Switch - LAB-AD`
- **Domain:** `ad.retrohub.test`
- **NetBIOS:** `RETROHUB`
- **Subnet:** `192.168.100.0/24`
- **Network mode:** Hyper-V Internal; no default gateway configured

The Internal switch allows communication between the host and lab VMs while keeping the lab DHCP service isolated from the physical LAN.

## Implemented Features

- Active Directory domain with organizational units and department security groups.
- DNS name resolution for domain services and lab hosts.
- DHCP scope and options for automatic client configuration.
- SMB department shares and a public share.
- Access control using both SMB share permissions and NTFS permissions.
- Access-Based Enumeration (ABE).
- Group Policy for password and account lockout settings, workstation baseline settings, and department drive mapping.
- PowerShell user onboarding from CSV input.
- PowerShell user offboarding workflow, including account disablement, department-group removal, recording departure details, and moving the account to a Disabled Users OU.

## Repository Structure

```text
retrohub-ad-lab/
├── docs/          # Architecture and technical documentation
├── evidence/      # Screenshots of configuration and validation
├── scripts/       # PowerShell automation and sample CSV
└── README.md
```

## Documentation and Evidence

- [Lab architecture](docs/architecture.md) — virtualization, network topology, machines, and IP plan.
- [Configuration reference](docs/configuration.md) — consolidated reference for the services and settings implemented in the lab.
- [Technical documentation](docs/) — topic-specific documents are being developed.

The `evidence/` directory contains screenshots supporting the configuration and validation of the lab, including AD objects, network services, file permissions, GPO results, and automation runs.

## Validation

The lab was tested using domain accounts and the Windows client. Validation activities included:

- Domain and DNS resolution checks.
- DHCP lease assignment to CLIENT01.
- Department-based access tests against SMB shares.
- Group Policy application and mapped-drive checks.
- Execution of onboarding and offboarding scripts.

Screenshots of these activities are organized under `evidence/`.

## Known Limitations

- AD DS, DNS, and DHCP run on the same domain controller to keep the lab compact.
- The network is intentionally isolated and has no configured default gateway.
- The built-in domain Administrator was used during initial lab setup.
- The onboarding script still needs stronger reporting for partial failures, especially if account creation succeeds but group assignment fails.
- The offboarding script needs more robust error handling around each Active Directory operation before it can reliably report completion.
- The environment does not yet include centralized event collection or SIEM monitoring.

## Future Improvements

- Harden and improve error handling in the PowerShell onboarding and offboarding scripts.
- Add Windows event collection and Sysmon.
- Deploy Wazuh for centralized monitoring and security event investigation.
- Add troubleshooting scenarios and document their resolution.
- Review privileged access and introduce dedicated administrative groups.

