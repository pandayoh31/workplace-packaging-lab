# Fiche applicative — 7-Zip 26.06 (x64)

## 1. Identification

| Champ | Valeur |
|---|---|
| Éditeur | Igor Pavlov |
| Application | 7-Zip (archiveur de fichiers) |
| Version | 26.06 (2026-11-06) |
| Architecture | x64 |
| Source officielle | https://7-zip.org/download.html |
| Fichier source | `7z2606-x64.msi` |
| Type d'installeur | MSI |
| Outil de fabrication du MSI | WiX Toolset (propriétés `WixUI_*` dans la table Property) |
| Licence | Gratuite, y compris en entreprise (GNU LGPL, BSD 3-clause, restriction unRAR) |
| Complexité de packaging | Simple |

## 2. Identifiants MSI

| Champ | Valeur |
|---|---|
| ProductCode | `{23170F69-40C1-2702-2606-000001000000}` |
| UpgradeCode | `{23170F69-40C1-2702-0000-000004000000}` |
| PackageCode | `{23170F69-40C1-2702-2606-000002000000}` |
| ProductVersion | 26.06.00.0 |
| ALLUSERS par défaut | 2 (par machine si administrateur, sinon par utilisateur) |

L'éditeur intègre la version (`2606`) dans le ProductCode : chaque version a un ProductCode différent, l'UpgradeCode reste identique d'une version à l'autre.

## 3. Installation

| Champ | Valeur |
|---|---|
| Commande d'installation | `msiexec /i "7z2606-x64.msi" ALLUSERS=1 /qn /norestart /l*v "<dossier de logs>\7zip_install.log"` |
| Contexte | Par machine (`ALLUSERS=1` forcé en ligne de commande, confirmé ligne 53 du log : 2 → 1) |
| Dossier d'installation | `C:\Program Files\7-Zip\` |
| Raccourcis créés | Menu Démarrer (tous les utilisateurs) : `7-Zip\7-Zip File Manager`, `7-Zip\7-Zip Help` |
| Clés de registre notables | `HKLM\Software\7-Zip` (Path, Path64) ; `HKCU\Software\7-Zip` (Path, Path64) ; extensions du shell (menu contextuel et glisser-déposer) sous `HKCR\*`, `Directory`, `Folder`, `Drive` ; `App Paths\7zFM.exe` |
| Redémarrage requis | Non (code retour 0) |
| Prérequis | Aucun |
| Personnalisations (transform, paramètres) | Aucun transform. Seule personnalisation : `ALLUSERS=1` |

## 4. Désinstallation

| Champ | Valeur |
|---|---|
| Commande de désinstallation | `msiexec /x {23170F69-40C1-2702-2606-000001000000} /qn /norestart /l*v "<dossier de logs>\7zip_uninstall.log"` |
| Résidus après désinstallation | Aucun dans Programmes et fonctionnalités ni dans `C:\Program Files\7-Zip` (supprimé). `HKCU\Software\7-Zip` non vérifié. |

## 5. Détection (pour MECM)

| Champ | Valeur |
|---|---|
| Méthode | ProductCode MSI |
| Valeur | `{23170F69-40C1-2702-2606-000001000000}` |

## 6. Recette

Testé sur : poste de référence `PKG-LAB-W11` (Windows 11 Entreprise, VM Vagrant, snapshot `clean`), le 03/12/2026.

| # | Contrôle | Attendu | Résultat |
|---|---|---|---|
| 1 | Installation silencieuse, code retour | 0 ou 3010 | ✅ 0 |
| 2 | Log : aucun `Return value 3` | Aucun | ✅ Aucun |
| 3 | Application présente dans Programmes (comparaison baseline) | 1 ligne ajoutée | ✅ 7-Zip 26.06 (x64 edition), PSChildName = ProductCode |
| 4 | Lancement de l'application | S'ouvre sans erreur | ⏳ Non testé |
| 5 | Raccourcis présents | Oui | ⏳ Non vérifié à l'écran (création confirmée par le log, lignes 750-751) |
| 6 | Désinstallation silencieuse, code retour | 0 ou 3010 | ✅ 0 |
| 7 | Comparaison baseline après désinstallation | Aucune différence | ✅ Aucune différence |
| 8 | Dossier d'installation supprimé | Oui | ✅ `Test-Path` = False |

**Verdict :** Conforme sous réserve des contrôles 4 et 5.

## 7. Problèmes rencontrés et observations

- Aucun problème bloquant.
- Le MSI écrit des clés dans **HKCU** (`Software\7-Zip`, log lignes 770-772). En déploiement MECM (compte SYSTEM), ces clés iraient dans le profil de SYSTEM et non dans celui des utilisateurs. Sans impact pour 7-Zip (simple chemin d'installation) ; à surveiller sur des applications dont la configuration utilisateur est indispensable (solution : Active Setup).
- `MsiSystemRebootPending = 1` dans le log : un redémarrage était déjà en attente sur le poste (lié au provisioning), sans effet sur l'installation.
