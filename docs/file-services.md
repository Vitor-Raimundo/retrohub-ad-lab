# File Services

## Overview

FS01 is the RetroHub file server. It runs Windows Server 2025 Server Core and is joined to the `ad.retrohub.test` domain.

| Property | Value |
|---|---|
| Server | FS01 |
| Operating system | Windows Server 2025 Server Core |
| IPv4 address | `192.168.100.20/24` |
| File protocol | SMB |
| Base directory | `C:\Shares` |

The Server Core installation provides an opportunity to administer a server primarily through command-line and remote management tools.

## Directory and Share Structure

The following directories were created on FS01 and published as SMB shares:

```text
C:\Shares
├── HR
├── IT
├── Finance
└── Public
```

| Share | UNC path | Intended access |
|---|---|---|
| HR | `\\FS01\HR` | `GG_HR` |
| IT | `\\FS01\IT` | `GG_IT` |
| Finance | `\\FS01\Finance` | `GG_Finance` |
| Public | `\\FS01\Public` | Domain Users |

## Access Control: SMB and NTFS

Access is controlled at two levels:

- **SMB share permissions** determine access over the network share.
- **NTFS permissions** determine access to the underlying file-system folders and files.

Both permission layers apply to network access. The effective result is constrained by the most restrictive combination of the two.

Department security groups are used instead of assigning permissions individually to each user. Department members receive Change at the SMB share level and Modify on the corresponding NTFS folder. The Public share is available to Domain Users. Administrative principals retain administrative access.

## Access-Based Enumeration

Access-Based Enumeration (ABE) is enabled on the SMB shares.

ABE hides files and folders within a share when the user does not have permission to access them. It improves the browsing experience but is not an access-control mechanism by itself.

ABE also does not automatically hide the names of separate SMB shares. A user may see the HR, IT, and Finance share names while still being denied access to their contents.

## Validation

Access was tested using department accounts:

| Test account | Expected access |
|---|---|
| Ana Souza (HR) | HR and Public; denied IT and Finance |
| Bruno Lima (IT) | IT and Public; denied HR and Finance |
| Carla Mendes (Finance) | Finance and Public; denied HR and IT |

These tests validate that access is restricted by department membership and that the Public share is available to domain users.

Evidence is stored in [evidence/file-services](../evidence/file-services/).
