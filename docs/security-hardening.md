# Security Configuration and Hardening

## Overview

This document describes the security-related configurations implemented in the RetroHub lab and distinguishes them from improvements that have not yet been deployed.

The environment is a learning lab, not a production security baseline.

## Implemented Controls

### Network Isolation

The lab uses a Hyper-V Internal switch with no default gateway.

- Lab virtual machines can communicate with one another and with the host.
- The lab DHCP service is isolated from the physical LAN.
- The environment does not rely on external network connectivity.

### Identity and Access Management

- User accounts are organized into department OUs.
- Global Security groups represent department membership.
- Department resource access is assigned through groups rather than individual user entries.
- The domain password and account lockout GPO establishes a baseline for password length, complexity, history, and lockout behavior.

### File Access Control

- SMB share permissions and NTFS permissions are both configured.
- Department shares are restricted to the corresponding department group.
- The Public share is available to Domain Users.
- Access-Based Enumeration hides inaccessible content within shares but is not treated as a replacement for permissions.

### Workstation Baseline

The Workstation Security Baseline GPO configures:

- Windows Defender Firewall enabled for Domain, Private, and Public profiles.
- Machine inactivity limit of 600 seconds.
- Guest account disabled.

## Administrative and Lab Limitations

The following points are important when interpreting the current implementation:

- AD DS, DNS, and DHCP run on the same server to keep the lab compact.
- The built-in domain Administrator was used during initial setup.
- The lab does not yet include centralized event collection, Sysmon, or a SIEM.
- The PowerShell lifecycle scripts still need stronger error handling, logging, and execution reporting.
- The current controls are a basic lab baseline and do not represent a complete hardening standard.

## Planned Security Improvements

Potential next steps for the lab:

1. Create dedicated administrative groups and avoid using the built-in Administrator for routine administration.
2. Review privileged group membership and apply least privilege.
3. Improve PowerShell script validation, error handling, and audit logging.
4. Deploy Sysmon on Windows systems for richer endpoint telemetry.
5. Forward Windows events to Wazuh for centralized monitoring and investigation.
6. Create detection and investigation exercises based on authentication and endpoint events.
