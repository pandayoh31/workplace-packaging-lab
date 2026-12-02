# 03-baseline.ps1 — Photo du poste propre, avant tout test
# On liste les programmes installés : après chaque test, on compare à cette liste.
$ErrorActionPreference = 'Stop'

# Les 2 emplacements où Windows enregistre les programmes (64 bits et 32 bits)
$keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'

# PSChildName = nom de la clé de registre = ProductCode pour un MSI
$apps = Get-ItemProperty -Path $keys -ErrorAction SilentlyContinue |
    Where-Object DisplayName |
    Select-Object DisplayName, DisplayVersion, Publisher, PSChildName |
    Sort-Object DisplayName

New-Item -ItemType Directory -Path 'C:\Lab\logs' -Force | Out-Null
$apps | Export-Csv -Path 'C:\Lab\logs\baseline-programmes.csv' -NoTypeInformation -Encoding UTF8

Write-Host "Baseline : $($apps.Count) programmes installés -> logs\baseline-programmes.csv"
Write-Host 'Étape suivante sur l''hôte : vagrant snapshot save clean'
