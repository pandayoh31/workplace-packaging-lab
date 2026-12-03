# Fiche applicative — <Nom de l'application> <version>

## 1. Identification

| Champ | Valeur |
|---|---|
| Éditeur | |
| Application | |
| Version | |
| Architecture | x64 / x86 |
| Source officielle | (URL de téléchargement) |
| Fichier source | (nom du .msi / .exe) |
| Type d'installeur | MSI / EXE (InstallShield, NSIS, Inno Setup…) / MSIX |
| Outil de fabrication du MSI | (WiX, InstallShield, Advanced Installer…) |
| Licence | |
| Complexité de packaging | Simple / Moyen / Complexe |

## 2. Identifiants MSI

| Champ | Valeur |
|---|---|
| ProductCode | |
| UpgradeCode | |
| ProductVersion | |
| ALLUSERS par défaut | |

## 3. Installation

| Champ | Valeur |
|---|---|
| Commande d'installation | |
| Contexte | Par machine (SYSTEM) / Par utilisateur |
| Dossier d'installation | |
| Raccourcis créés | |
| Clés de registre notables | |
| Redémarrage requis | Oui / Non |
| Prérequis | |
| Personnalisations (transform, paramètres) | |

## 4. Désinstallation

| Champ | Valeur |
|---|---|
| Commande de désinstallation | |
| Résidus après désinstallation | Aucun / (liste) |

## 5. Détection (pour MECM)

| Champ | Valeur |
|---|---|
| Méthode | ProductCode MSI / Fichier + version / Clé de registre |
| Valeur | |

## 6. Recette

Testé sur : poste de référence `PKG-LAB-W11` (Windows 11, snapshot `clean`), le <date>.

| # | Contrôle | Attendu | Résultat |
|---|---|---|---|
| 1 | Installation silencieuse, code retour | 0 ou 3010 | |
| 2 | Log : aucun `Return value 3` | Aucun | |
| 3 | Application présente dans Programmes (comparaison baseline) | 1 ligne ajoutée | |
| 4 | Lancement de l'application | S'ouvre sans erreur | |
| 5 | Raccourcis présents | Oui | |
| 6 | Désinstallation silencieuse, code retour | 0 ou 3010 | |
| 7 | Comparaison baseline après désinstallation | Aucune différence | |
| 8 | Dossier d'installation supprimé | Oui | |

**Verdict :** Conforme / Non conforme

## 7. Problèmes rencontrés et solutions

-
