# Fiche 2 — PSAppDeployToolkit (PSADT) v4

> PSADT est un **cadre PowerShell open source** qui standardise l'installation des applications en entreprise. Chaque appli est livrée dans un dossier de même structure, avec le même script d'entrée, les mêmes logs et les mêmes codes retour, quel que soit l'installeur de l'éditeur (MSI, EXE…). C'est le standard de fait du packaging Windows (MECM, Intune).

## 1. Pourquoi l'utiliser plutôt qu'un simple `msiexec` ?

| Sans PSADT | Avec PSADT |
|---|---|
| Une ligne de commande différente par appli | Toujours la même commande : `Invoke-AppDeployToolkit.exe -DeploymentType Install` |
| Logs éparpillés, formats différents | Logs centralisés dans `C:\Windows\Logs\Software\` |
| Rien avant / après l'installation | Phases **Pre / Install / Post** : fermer une appli, copier une config, supprimer un raccourci… |
| Pas d'interaction utilisateur | Fenêtres standard : demander de fermer une appli, reporter, avertir d'un redémarrage |
| Désinstallation à réécrire à chaque fois | Install, Uninstall, Repair dans le même script |

## 2. Structure d'un paquet v4

| Élément | Rôle |
|---|---|
| `Invoke-AppDeployToolkit.ps1` | **Le script à modifier** : variables de l'appli + logique install / désinstall / réparation |
| `Invoke-AppDeployToolkit.exe` | Lanceur : c'est lui que MECM ou Intune exécute |
| `Files\` | Les installeurs de l'éditeur (.msi, .exe) |
| `SupportFiles\` | Fichiers annexes (config, licences, scripts) |
| `Config\`, `Strings\`, `Assets\` | Réglages du toolkit, textes des fenêtres, logo |
| `PSAppDeployToolkit\` | Le module lui-même (ne pas modifier) |

En v3, le script s'appelait `Deploy-Application.ps1` : on le croise encore beaucoup chez les clients.

## 3. Le script : ce qu'on modifie

**Les variables de l'appli** (`$adtSession`) : éditeur, nom, version, architecture, langue, révision du paquet, auteur, date. Elles nomment le log et s'affichent dans les fenêtres.

**Trois fonctions**, chacune en trois phases :

| Fonction | Phases |
|---|---|
| `Install-ADTDeployment` | Pre-Install → Install → Post-Install |
| `Uninstall-ADTDeployment` | Pre-Uninstall → Uninstall → Post-Uninstall |
| `Repair-ADTDeployment` | Pre-Repair → Repair → Post-Repair |

## 4. Les commandes utiles

| Commande | Usage |
|---|---|
| `Start-ADTMsiProcess -Action Install -FilePath 'app.msi'` | Installer un MSI de `Files\` (log MSI automatique) |
| `-AdditionalArgumentList 'PROP=valeur'` | Ajouter des propriétés MSI |
| `-Transforms 'perso.mst'` | Appliquer un transform |
| `Start-ADTProcess -FilePath 'setup.exe' -ArgumentList '/S'` | Lancer un installeur EXE |
| `Uninstall-ADTApplication -Name 'App'` | Désinstaller une appli trouvée par son nom |
| `Show-ADTInstallationWelcome -CloseProcesses 'app'` | Demander de fermer une appli avant l'installation |
| `Get-Help <commande> -Examples` | Toujours vérifier la syntaxe exacte ici |

## 5. Lancer un paquet

```powershell
Invoke-AppDeployToolkit.exe -DeploymentType Install   -DeployMode Silent
Invoke-AppDeployToolkit.exe -DeploymentType Uninstall -DeployMode Silent
Invoke-AppDeployToolkit.exe -DeploymentType Repair    -DeployMode Silent
```

`-DeployMode` : `Interactive` (fenêtres affichées), `NonInteractive` (fenêtres sans attente de réponse), `Silent` (rien du tout). Le lanceur **ne demande pas l'élévation** : il faut le lancer en administrateur (MECM le lance en SYSTEM).

## 6. Codes retour

| Code | Signification |
|---|---|
| 0 | Succès |
| 3010 | Succès, redémarrage requis |
| 1603, 1618… | Code transmis par l'installeur MSI |
| 60000 – 68999 | Réservés aux erreurs du toolkit lui-même |
| 69000 – 69999 | Libres pour nos propres codes dans le script |

## 7. Questions d'entretien probables

**« Pourquoi encapsuler un MSI dans PSADT alors que msiexec suffit ? »**
Pour standardiser : même commande, mêmes logs, mêmes codes retour pour toutes les applis du catalogue. Et pour gérer l'avant et l'après : fermer l'appli si elle tourne, poser une configuration, nettoyer une ancienne version.

**« Où regardes-tu quand un déploiement PSADT échoue ? »**
Dans `C:\Windows\Logs\Software\` : le log du toolkit (déroulé phase par phase) et le log MSI généré à côté. Je cherche le code retour, puis la première erreur.

**« L'appli à mettre à jour est ouverte chez l'utilisateur. Que fais-tu ? »**
`Show-ADTInstallationWelcome -CloseProcesses` en phase Pre-Install : l'utilisateur est invité à fermer l'appli, avec possibilité de reporter, et sinon le toolkit la ferme après un délai.
