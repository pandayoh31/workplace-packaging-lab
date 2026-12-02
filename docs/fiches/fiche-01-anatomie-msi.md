# Fiche 1 — Anatomie d'un MSI

> Un MSI n'est pas un programme : c'est une **base de données** que le moteur Windows Installer (`msiexec.exe`) lit pour savoir quoi installer, où, et dans quel ordre. Ce moteur est **transactionnel** : si une étape échoue, il annule tout (rollback).

## 1. Les identifiants à connaître par cœur

| Identifiant | Rôle | Change quand ? |
|---|---|---|
| **ProductCode** | Identifie un produit dans une version donnée (GUID) | À chaque version majeure |
| **UpgradeCode** | Identifie la *famille* du produit (toutes versions) | Jamais |
| **PackageCode** | Identifie le fichier .msi lui-même | À chaque nouveau build |
| **ProductVersion** | Version (seuls les 3 premiers champs comptent : 25.1.0) | À chaque version |

➡️ Le **ProductCode** sert à désinstaller (`msiexec /x {ProductCode}`) et à **détecter** si l'appli est installée (MECM s'en sert comme méthode de détection).
➡️ L'**UpgradeCode** permet à une nouvelle version de trouver et remplacer l'ancienne (table *Upgrade*).

## 2. Les tables principales (visibles dans Orca)

| Table | Contenu |
|---|---|
| Property | Les propriétés et leurs valeurs par défaut (dont ProductCode, ProductVersion) |
| Feature / Component | Les fonctionnalités et les blocs installables (fichiers + clés de registre) |
| File, Registry, Shortcut | Fichiers, clés de registre et raccourcis posés |
| CustomAction | Actions personnalisées (scripts, .exe) — souvent la source des problèmes |
| InstallExecuteSequence | L'ordre d'exécution des actions |
| Upgrade | Les versions précédentes à remplacer |

## 3. Les propriétés

- **Publiques** = en MAJUSCULES, modifiables en ligne de commande : `INSTALLDIR="D:\Apps"`, `ALLUSERS=1`, `REBOOT=ReallySuppress`.
- **Privées** = en minuscules, internes au MSI.
- `ALLUSERS=1` → installation **par machine** (le cas en entreprise, MECM installe en compte SYSTEM).

## 4. msiexec : les commandes utiles

| Commande | Effet |
|---|---|
| `msiexec /i app.msi` | Installer |
| `msiexec /x app.msi` ou `/x {ProductCode}` | Désinstaller |
| `msiexec /f app.msi` | Réparer |
| `/qn` | Totalement silencieux (aucune fenêtre) |
| `/qb` | Barre de progression basique, sans questions |
| `/norestart` | Ne jamais redémarrer |
| `/l*v chemin.log` | Log complet et détaillé (**toujours**) |
| `TRANSFORMS=perso.mst` | Appliquer un transform |
| `/p correctif.msp` | Appliquer un patch MSI |

Exemple type :
```
msiexec /i "7z.msi" /qn /norestart /l*v "C:\Temp\7zip_install.log"
```

## 5. Les transforms (.MST)

Règle d'or du packageur : **on ne modifie jamais le MSI de l'éditeur.** On crée un fichier **.MST** (transform) qui contient uniquement les différences : propriétés modifiées, raccourci supprimé, mise à jour automatique désactivée… Il s'applique à l'installation avec `TRANSFORMS=`. Outils : Orca (gratuit), Flexera AdminStudio / InstallShield (chez le client).

## 6. Les codes retour

| Code | Signification | Succès ? |
|---|---|---|
| 0 | Succès | ✅ |
| 3010 | Succès, redémarrage requis | ✅ |
| 1641 | Succès, redémarrage lancé | ✅ |
| 1603 | Erreur fatale pendant l'installation | ❌ → lire le log |
| 1605 | Produit non installé (lors d'une désinstallation) | ❌ |
| 1618 | Une autre installation est déjà en cours | ❌ → réessayer plus tard |
| 1619 | Package introuvable ou illisible | ❌ |
| 1638 | Une autre version du produit est déjà installée | ❌ |

## 7. Lire un log en 30 secondes

1. Ouvrir le `.log` et chercher **`value 3`** : la première ligne `Return value 3` indique l'action qui a échoué.
2. Remonter de quelques lignes au-dessus pour lire l'erreur réelle (fichier verrouillé, droits, prérequis manquant…).
3. En fin de log, `MainEngineThread is returning X` donne le code retour final.

## 8. Questions d'entretien probables

**« Quelle différence entre ProductCode et UpgradeCode ? »**
Le ProductCode identifie une version précise du produit, l'UpgradeCode identifie la famille. La nouvelle version utilise l'UpgradeCode pour trouver et remplacer l'ancienne.

**« Ton installation renvoie 1603, que fais-tu ? »**
Je relance avec `/l*v`, je cherche `Return value 3` dans le log, et je lis les lignes juste au-dessus pour trouver la cause réelle.

**« Le client veut désactiver les mises à jour automatiques d'une appli MSI. Tu modifies le MSI ? »**
Non. Je crée un transform (.MST) qui change la propriété concernée, et je l'applique avec `TRANSFORMS=`. Le MSI de l'éditeur reste intact, donc supportable et traçable.
