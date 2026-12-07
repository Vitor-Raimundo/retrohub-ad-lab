# Group Policy

## Overview

Group Policy is used to apply centralized security and workstation settings in the RetroHub domain.

Three main Group Policy Objects (GPOs) were created and linked to the relevant domain or OU locations.

## GPO Summary

| GPO | Link location | Purpose |
|---|---|---|
| `GPO - Domain Password and Lockout Policy` | Domain root | Domain password and account lockout settings |
| `GPO - Workstation Security Baseline` | `Computers/Workstations` OU | Basic workstation security settings |
| `GPO - Department Drive Mapping` | `Users` OU | Department and public network drive mapping |

## Domain Password and Lockout Policy

This GPO is linked at the domain level.

| Setting | Configured value |
|---|---|
| Password history | 10 passwords |
| Minimum password length | 12 characters |
| Password complexity | Enabled |
| Account lockout threshold | 5 invalid attempts |
| Account lockout duration | 15 minutes |
| Reset lockout counter after | 15 minutes |

## Workstation Security Baseline

This GPO is linked to the Workstations OU.

Configured settings:

- Windows Defender Firewall enabled for Domain, Private, and Public profiles.
- Machine inactivity limit set to 600 seconds.
- Guest account disabled.

The objective is to apply a consistent baseline to domain workstations.

## Department Drive Mapping

This GPO is linked to the Users OU and uses Group Policy Preferences (Drive Maps).

Item-level targeting applies department drives according to security group membership.

| User group | Drive | UNC path |
|---|---|---|
| HR | H: | `\\FS01\HR` |
| IT | I: | `\\FS01\IT` |
| Finance | F: | `\\FS01\Finance` |
| Domain Users | P: | `\\FS01\Public` |

The Public drive is mapped for domain users, while each department drive is targeted to its corresponding group.

## Validation

Policy application was checked from CLIENT01 using domain user sessions and Group Policy reporting tools.

Useful commands:

```powershell
# Display the resultant policy for the current user and computer
gpresult /r

# Generate a detailed HTML report
gpresult /h "$env:USERPROFILE\Desktop\gpresult.html"

# Force a policy refresh
gpupdate /force

# Check Windows Defender Firewall profile state
Get-NetFirewallProfile | Select-Object Name, Enabled
```

The drive mappings were checked after signing in with users from the HR, IT, and Finance departments.

Evidence is stored in [evidence/group-policy](../evidence/group-policy/).
