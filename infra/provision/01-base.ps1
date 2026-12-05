# 01-base.ps1 — Configuration de base du poste de test
# Lancé par Vagrant en administrateur, au premier "vagrant up" uniquement.
$ErrorActionPreference = 'Stop'

Write-Host '==> [1/7] Fuseau horaire Paris et clavier AZERTY'
Set-TimeZone -Id 'Romance Standard Time'
Set-WinUserLanguageList -LanguageList (New-WinUserLanguageList -Language 'fr-FR') -Force

Write-Host '==> [2/7] Politique d''exécution : autoriser les scripts du lab (dossier partagé C:\Lab)'
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope LocalMachine -Force

Write-Host '==> [3/7] Windows Update automatique désactivé (le poste de référence ne doit pas bouger)'
$au = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'
New-Item -Path $au -Force | Out-Null
Set-ItemProperty -Path $au -Name 'NoAutoUpdate' -Value 1 -Type DWord

Write-Host '==> [4/7] Microsoft Store : pas de téléchargement automatique ni d''applis suggérées'
# Constat en recette (05/12) : le Store avait installé Copilot après la baseline -> dérive du poste de référence
$store = 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore'
New-Item -Path $store -Force | Out-Null
Set-ItemProperty -Path $store -Name 'AutoDownload' -Value 2 -Type DWord
$cloud = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'
New-Item -Path $cloud -Force | Out-Null
Set-ItemProperty -Path $cloud -Name 'DisableWindowsConsumerFeatures' -Value 1 -Type DWord

Write-Host '==> [5/7] Explorateur : extensions et fichiers cachés visibles'
$adv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Set-ItemProperty -Path $adv -Name 'HideFileExt' -Value 0 -Type DWord
Set-ItemProperty -Path $adv -Name 'Hidden' -Value 1 -Type DWord

Write-Host '==> [6/7] Pas de mise en veille pendant les installations longues'
powercfg /change standby-timeout-ac 0
powercfg /change monitor-timeout-ac 0
powercfg /change hibernate-timeout-ac 0

Write-Host '==> [7/7] Dossiers de travail'
# C:\Windows\Logs\Software = dossier de logs par défaut de PSAppDeployToolkit
'C:\Temp', 'C:\Tools', 'C:\Windows\Logs\Software' |
    ForEach-Object { New-Item -ItemType Directory -Path $_ -Force | Out-Null }

Write-Host 'Base OK'
