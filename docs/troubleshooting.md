# Troubleshooting Notes

## Overview

This document collects practical checks for common issues in the RetroHub environment. The commands are diagnostic starting points; the exact cause should be confirmed from command output and event logs rather than assumed.

## Network Connectivity

### Check IP Configuration

Run on the affected machine:

```powershell
ipconfig /all
Get-NetIPConfiguration
```

Confirm that:

- DC01 uses `192.168.100.10/24`.
- FS01 uses `192.168.100.20/24`.
- CLIENT01 receives an address in the DHCP scope.
- The DNS server configured on domain clients is `192.168.100.10`.
- No default gateway is expected in this isolated lab.

### Check Basic Connectivity

```powershell
Test-NetConnection 192.168.100.10
Test-NetConnection 192.168.100.20
```

A failed connection should be investigated alongside IP configuration, virtual switch attachment, firewall state, and the service being tested.

## DNS and Domain Discovery

```powershell
Resolve-DnsName DC01.ad.retrohub.test
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.ad.retrohub.test
nltest /dsgetdc:ad.retrohub.test
```

If domain discovery fails, check that the client points to DC01 for DNS and that the client can reach the domain controller over the lab network.

## DHCP

On CLIENT01:

```powershell
ipconfig /release
ipconfig /renew
ipconfig /all
```

On DC01:

```powershell
Get-DhcpServerv4Scope
Get-DhcpServerv4Lease -ScopeId 192.168.100.0 -AllLeases
Get-DhcpServerv4OptionValue -ScopeId 192.168.100.0
```

Check that the scope is active, the client is connected to the correct Hyper-V switch, and the configured DNS option points to DC01.

## Group Policy

On CLIENT01, run:

```powershell
gpupdate /force
gpresult /r
gpresult /h "$env:USERPROFILE\Desktop\gpresult.html"
```

When a policy or drive mapping is missing, check:

- Whether the user or computer is in the OU targeted by the GPO.
- Whether the GPO is linked and enabled.
- Whether security filtering or item-level targeting applies to the account.
- Whether the user can resolve and reach FS01 for drive mapping.

## SMB Access

From CLIENT01, test the relevant share path:

```powershell
Test-Path \\FS01\HR
Test-Path \\FS01\IT
Test-Path \\FS01\Finance
Test-Path \\FS01\Public
```

If access is denied, inspect both the SMB share permissions and the NTFS permissions on FS01. Also confirm the user's current department-group membership and sign-in session; group membership changes may require a new logon to update the user's access token.

## PowerShell Automation

Before running either script, confirm:

- The Active Directory module is available.
- The execution account has the required permissions.
- The target OU and department groups exist.
- The CSV file is present beside the onboarding script and uses the expected semicolon delimiter.
- The offboarding target OU exists before moving an account.

Inspect an account after an automation run:

```powershell
Get-ADUser -Identity "ana.souza" -Properties Enabled, Department, Description, info, MemberOf
Get-ADPrincipalGroupMembership "ana.souza"
```

## Troubleshooting Workflow

1. Identify the affected machine, user, resource, and observed behavior.
2. Check local IP and DNS configuration.
3. Test connectivity to the relevant server.
4. Verify the related service and its configuration.
5. Check permissions, group membership, OU placement, and GPO scope where applicable.
6. Re-test using the affected user account.
7. Record the cause, corrective action, and validation result.

This document is a starting checklist and can be expanded with real incidents and their resolutions as the lab evolves.
