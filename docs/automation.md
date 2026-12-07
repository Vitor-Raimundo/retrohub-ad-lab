# PowerShell Automation

## Overview

The RetroHub lab includes two PowerShell scripts for common Active Directory account lifecycle tasks:

- `New-RetroHubUsers.ps1` — onboarding from a CSV file.
- `Disable-RetroHubUser.ps1` — offboarding an existing account.

Both scripts use the Active Directory PowerShell module and should be run from a system with the module installed and an account with sufficient AD permissions.

## User Onboarding

### Input

The onboarding script reads `scripts/new-users.csv`. The CSV uses a semicolon delimiter and these columns:

```csv
FirstName;LastName;SamAccountName;Department
Diego;Nunes;diego.nunes;HR
Elisa;Prado;elisa.prado;IT
Felipe;Costa;felipe.costa;Finance
```

### Workflow

For each record, the script:

1. Imports the CSV data.
2. Checks whether the department has a configured OU and security group mapping.
3. Checks whether the SamAccountName already exists.
4. Prompts for an initial password.
5. Creates an enabled AD user and requires a password change at first logon.
6. Attempts to add the account to its department group.

Department mappings:

| Department | Target OU | Security group |
|---|---|---|
| HR | `OU=HR,OU=Users,OU=RetroHub,...` | `GG_HR` |
| IT | `OU=IT,OU=Users,OU=RetroHub,...` | `GG_IT` |
| Finance | `OU=Finance,OU=Users,OU=RetroHub,...` | `GG_Finance` |

### Execution

Run from the repository root or any location, provided the CSV remains beside the script:

```powershell
.\scripts\New-RetroHubUsers.ps1
```

The script locates the CSV relative to its own path using `$PSScriptRoot`.

## User Offboarding

### Parameters

The offboarding script requires:

- `SamAccountName` — the account to process.
- `Reason` — the reason for the departure.

Example:

```powershell
.\scripts\Disable-RetroHubUser.ps1 -SamAccountName "diego.nunes" -Reason "End of contract"
```

### Workflow

The current script:

1. Looks up the account and checks whether it is enabled.
2. Disables the AD account.
3. Removes memberships in the department groups `GG_HR`, `GG_IT`, and `GG_Finance`.
4. Records the offboarding date in the Description attribute and the reason in the `info` attribute.
5. Moves the account to the `Disabled Users` OU under `RetroHub/Users`.

## Current Limitations and Improvements

The scripts are functional lab exercises, but their error handling and reporting need improvement before they can be treated as reliable administrative automation.

- Onboarding currently does not provide a complete final execution summary.
- A failure during group assignment is not included in the failure counter; the account may already have been created.
- Offboarding operations are not all protected by explicit error handling. A command can fail without the script reliably stopping the workflow.
- Production workflows should include stronger input validation, logging, confirmation controls, and verification after each operation.

Evidence of the script executions is stored in [evidence/automation](../evidence/automation/).
