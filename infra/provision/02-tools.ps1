# 02-tools.ps1 — Outils de test, volontairement minimes
# Règle : rien d'installé dans "Programmes et fonctionnalités", pour garder une baseline propre.
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

Write-Host '==> [1/3] Galerie PowerShell (source des modules)'
Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
Set-PSRepository -Name PSGallery -InstallationPolicy Trusted

Write-Host '==> [2/3] Pester 5 : tests de recette automatiques'
# -SkipPublisherCheck : Windows embarque un vieux Pester 3.4 signé différemment
Install-Module -Name Pester -MinimumVersion 5.0 -Force -SkipPublisherCheck -Scope AllUsers

Write-Host '==> [3/3] Sysinternals : Process Monitor (voir ce qu''écrit un installeur) et Autoruns'
foreach ($tool in 'ProcessMonitor', 'Autoruns') {
    $zip = "C:\Temp\$tool.zip"
    Invoke-WebRequest -Uri "https://download.sysinternals.com/files/$tool.zip" -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath "C:\Tools\$tool" -Force
    Remove-Item -Path $zip
}

Write-Host 'Outils OK'
