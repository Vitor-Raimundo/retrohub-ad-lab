param(
    [Parameter(Mandatory)]
    [string]$SamAccountName,
    
    [Parameter(Mandatory)]
    [string]$Reason
)

Import-Module ActiveDirectory

$user = Get-ADUser -Identity $SamAccountName -Properties DistinguishedName, Enabled -ErrorAction SilentlyContinue

if (-not $user) {
    Write-Warning "Usuario nao encontrado."
    return
}

if (-not $user.Enabled) {
    Write-Warning "A conta ja esta desabilitada"
    return
}

$groups = Get-ADPrincipalGroupMembership -Identity $user | Where-Object { $_.Name -in 
@("GG_HR", "GG_IT", "GG_Finance") }

Disable-ADAccount -Identity $user
Write-Host "Conta desabilitada."

foreach ($group in $groups) {
    Remove-ADGroupMember -Identity $group -Members $user -Confirm:$false
    Write-Host "Removido do grupo $($group.Name)"
}

$offboardingDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

Set-ADUser -Identity $user `
    -Description "Desabilitado em $offboardingDate" `
    -Replace @{info = "Motivo do desligamento: $Reason"}
    
$disabledOU = "OU=Disabled Users,OU=Users,OU=RetroHub,DC=ad,DC=retrohub,DC=test"    

Move-ADObject -Identity $user.DistinguishedName -TargetPath $disabledOU

Write-Host "Usuario $SamAccountName movido para Disabled Users."
Write-Host "Offboarding concluido."

