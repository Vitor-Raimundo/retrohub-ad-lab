Import-Module ActiveDirectory

$csvPath = Join-Path $PSScriptRoot "new-users.csv"
$employees = Import-Csv -Delimiter ";" -Path $csvPath

$usersCount = $employees.Count
$createdCount = 0
$skippedCount = 0
$failedCount = 0

$ouMap = @{
    "HR" = "OU=HR,OU=Users,OU=RetroHub,DC=ad,DC=retrohub,DC=test"
    "IT" = "OU=IT,OU=Users,OU=RetroHub,DC=ad,DC=retrohub,DC=test"
    "Finance" = "OU=Finance,OU=Users,OU=RetroHub,DC=ad,DC=retrohub,DC=test"
}

$groupMap = @{
    "HR" = "GG_HR"
    "IT" = "GG_IT"
    "Finance" = "GG_Finance"
}

foreach ($employee in $employees) {       
    $user = Get-ADUser -Filter "SamAccountName -eq '$($employee.SamAccountName)'" -ErrorAction SilentlyContinue    
    $ou = $ouMap[$employee.Department]
    $group = $groupMap[$employee.Department]
    $firstName = $employee.FirstName
    $lastName = $employee.LastName
    $fullName = $($firstName + " " + $lastName)
    $samAccountName = $employee.SamAccountName
    
    if (-not $ou -or -not $group) {
        Write-Warning "Departamento '$($employee.Department)' nao mapeado - Usuário não criado!!"
        $skippedCount++
        continue
    }

    if ($user) {
        Write-Warning $fullName ja existe!
        $skippedCount++
        continue
    } else {
        try {
            Write-Host $fullName pode ser criado!
        
            $password = Read-Host "Senha para $fullName" -AsSecureString
        
            New-ADUser -Name $fullName `
                -GivenName $firstName `
                -SurName $lastName `
                -SamAccountName $samAccountName `
                -UserPrincipalName "$($samAccountName + '@ad.retrohub.test')" `
                -Department $employee.Department `
                -Path $ou `
                -AccountPassword $password `
                -Enabled $true `
                -ChangePasswordAtLogon $true `
                -ErrorAction Stop
                
            Write-host $fullName criado com sucesso!
            $createdCount++
        } catch {
            Write-Warning "ERRO: $($_.Exception.Message)"
            $failedCount++
            continue
        }
        
        try {
            Add-ADGroupMember -Identity $group `
                -Members $SamAccountName `
                -ErrorAction Stop
                
            Write-Host "Usuario associado ao grupo!"
        } catch {
            Write-Warning "ERRO: $($_.Exception.Message)"
            continue
        }      
    }
}

