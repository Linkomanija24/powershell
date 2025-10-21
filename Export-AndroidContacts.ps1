[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$OutputPath = "C:\Exports\android_contacts.csv"
)

try {
    Import-Module ActiveDirectory -ErrorAction Stop
}
catch {
    Write-Error "Failed to load the ActiveDirectory module. $_"
    exit 1
}

try {
    $users = Get-ADUser -Filter 'Enabled -eq $true' -Properties GivenName, Surname, Mobile, mail
}
catch {
    Write-Error "Failed to query Active Directory for users. $_"
    exit 1
}

if (-not $users) {
    Write-Warning 'No enabled users were returned from Active Directory.'
}

$contacts = foreach ($user in $users) {
    $hasMobile = -not [string]::IsNullOrWhiteSpace($user.Mobile)
    $hasMail = -not [string]::IsNullOrWhiteSpace($user.mail)

    if ($hasMobile -and $hasMail) {
        [pscustomobject]@{
            Name    = $user.GivenName
            Surname = $user.Surname
            Mobile  = $user.Mobile
            Email   = $user.mail
        }
    }
}

if (-not $contacts) {
    Write-Warning 'No contacts with both mobile number and email were found to export.'
    exit 0
}

try {
    $directory = Split-Path -Path $OutputPath -Parent
    if ($directory -and -not (Test-Path -LiteralPath $directory)) {
        New-Item -ItemType Directory -Path $directory -Force | Out-Null
    }

    $contacts |
        Sort-Object Name, Surname |
        Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8

    Write-Host "Contact export completed successfully. File saved to '$OutputPath'."
}
catch {
    Write-Error "Failed to export contacts to CSV. $_"
    exit 1
}
