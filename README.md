# RetroHub — Windows Server & Active Directory Lab

A hands-on infrastructure lab built with Hyper-V, Windows Server, and Active Directory Domain Services.

## Project Overview

RetroHub is a simulated corporate environment designed to practice Windows infrastructure administration, centralized identity management, network services, file sharing, and security policies.

The lab includes a domain controller, a file server, and a Windows client connected to an isolated virtual network.

## Lab Architecture

- **Virtualization:** Hyper-V
- **Domain:** `ad.retrohub.test`
- **Domain Controller:** DC01 — `192.168.100.10`
- **File Server:** FS01 — `192.168.100.20`
- **Windows Client:** CLIENT01
- **Network:** Isolated virtual network (`192.168.100.0/24`)

## Implemented Features

- Active Directory Domain Services (AD DS)
- Organizational Units (OUs) and department-based security groups
- DNS and DHCP configuration
- SMB file shares with NTFS permissions
- Access-Based Enumeration (ABE)
- Group Policy Objects (GPOs)
- Department-based network drive mapping
- User onboarding automation with PowerShell
- User offboarding workflow under development

## Documentation

Detailed technical documentation is available in the [`docs/`](docs/) directory.

## Security Considerations

This is a learning environment, not a production-ready infrastructure.

The project includes security configurations and validation exercises. Known limitations and areas for improvement are documented as part of the project.

## Future Improvements

- Active Directory security hardening
- Infrastructure troubleshooting scenarios
- Centralized log monitoring with Wazuh
- Windows event monitoring with Sysmon

## Disclaimer

All names, users, domains, and IP addresses in this project are fictional and used exclusively for educational purposes.
