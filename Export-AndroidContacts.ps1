param(
    [Parameter(Mandatory = $false)]
    [string]$OutputPath = 'C:\Exports\android_contacts.csv'
)

try {
    Import-Module ActiveDirectory -ErrorAction Stop
}
catch {
    Write-Error "Failed to load the ActiveDirectory module. $_"
    exit 1
}

try {
    $users = Get-ADUser -Filter 'Enabled -eq $true' -Properties GivenName, Surname, Mobile, mail -ErrorAction Stop
}
catch {
    Write-Error "Failed to query Active Directory for users. $_"
    exit 1
}

$filteredUsers = $users | Where-Object { $_.Mobile -and $_.mail }

if (-not $filteredUsers) {
    Write-Warning 'No enabled users with both a mobile number and email address were found.'
    return
}

try {
    $outputDirectory = Split-Path -Path $OutputPath -Parent
    if ($outputDirectory -and -not (Test-Path -Path $outputDirectory)) {
        [void][System.IO.Directory]::CreateDirectory($outputDirectory)
    }

    $filteredUsers
    | Select-Object @{Name = 'Name'; Expression = { $_.GivenName }},
                    @{Name = 'Surname'; Expression = { $_.Surname }},
                    @{Name = 'Mobile'; Expression = { $_.Mobile }},
                    @{Name = 'Email'; Expression = { $_.mail }}
    | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8

    Write-Host "Export completed successfully. Contacts saved to '$OutputPath'."
}
catch {
    Write-Error "Failed to export contacts to CSV. $_"
    exit 1
}
