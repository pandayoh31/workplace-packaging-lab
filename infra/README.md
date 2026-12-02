# Infra du lab : un poste de test Windows 11 en Infrastructure as Code

Un `vagrant up` crée une VM Windows 11 propre et configurée. Un snapshot `clean` permet de revenir à ce poste propre avant chaque test de paquet, en quelques secondes.

## Pourquoi c'est construit comme ça

En centre de services, un paquet se teste toujours sur un **poste de référence** (le « master ») : même OS, même configuration, rien d'autre d'installé. Sinon, on ne sait pas si un bug vient du paquet ou du poste. Ici :

- **Vagrant** décrit la VM dans un fichier texte (`Vagrantfile`) → reproductible, versionné dans Git.
- **VirtualBox** fait tourner la VM.
- **3 scripts PowerShell** la configurent (provisioning).
- **Un snapshot** fige le poste propre ; on y revient avant chaque test.

## Fichiers

| Fichier | Rôle |
|---|---|
| `Vagrantfile` | Image de base, ressources (8 Go, 4 vCPU), dossier partagé, ordre des scripts |
| `infra/provision/01-base.ps1` | Fuseau horaire, clavier FR, politique d'exécution, Windows Update coupé, pas de veille, dossiers de travail |
| `infra/provision/02-tools.ps1` | Pester 5 (tests), Process Monitor et Autoruns (analyse d'installeurs) |
| `infra/provision/03-baseline.ps1` | Inventaire des programmes du poste propre → `logs/baseline-programmes.csv` |

Le repo est partagé dans la VM sous `C:\Lab` : on édite sur l'hôte, on teste dans la VM.

## Commandes (depuis le dossier du repo, sur l'hôte)

| Action | Commande |
|---|---|
| Créer et configurer la VM (1re fois : 30 à 60 min) | `vagrant up` |
| Figer le poste propre | `vagrant snapshot save clean` |
| Revenir au poste propre avant un test | `vagrant snapshot restore clean --no-provision` |
| Lancer une commande dans la VM depuis l'hôte | `vagrant powershell -c "Get-ChildItem C:\Lab"` |
| Éteindre / rallumer | `vagrant halt` / `vagrant up` |
| Tout détruire et recommencer | `vagrant destroy -f` puis `vagrant up` |
| Rejouer le provisioning | `vagrant provision` |

Identifiants de la VM : `vagrant` / `vagrant`.

## Cycle de test d'un paquet

1. `vagrant snapshot restore clean --no-provision`
2. Dans la VM : installer le paquet depuis `C:\Lab\packages\...`, en silencieux, avec log.
3. Vérifier : code retour, log, test Pester, comparaison avec `baseline-programmes.csv`.
4. Désinstaller et vérifier que le poste est revenu à l'état initial.
5. Noter le résultat dans la recette du paquet.

## Dépannage

- **VM très lente, tortue verte dans la barre d'état VirtualBox** : l'hyperviseur Windows (Hyper-V, activé par Windows Sandbox) est actif et VirtualBox tourne par-dessus. Désactiver Windows Sandbox dans « Fonctionnalités Windows », puis redémarrer.
- **`vagrant up` bloque sur « Waiting for machine to boot »** : le premier démarrage de Windows est long, le délai est de 20 minutes. Si ça échoue, `vagrant reload`.
- **Erreur de version VirtualBox non supportée** : mettre à jour Vagrant vers la dernière version.
- **Licence** : l'image est une évaluation Windows 11 Entreprise de 90 jours. À l'expiration, `vagrant destroy -f` puis `vagrant box update` et `vagrant up`.
