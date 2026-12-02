# -*- mode: ruby -*-
# Poste de test Windows 11 pour le lab de packaging.
# Une commande ("vagrant up") cree la VM, la configure, et la laisse prete a tester.

VM_NAME  = "pkg-lab-win11"
VM_RAM   = 8192   # Mo : 8 Go sur les 32 du T480
VM_CPUS  = 4

Vagrant.configure("2") do |config|
  # Image de base : Windows 11 Entreprise (evaluation 90 jours), maintenue par Gusztav Varga
  config.vm.box          = "gusztavvargadr/windows-11"
  config.vm.hostname     = "PKG-LAB-W11"
  config.vm.guest        = :windows
  config.vm.communicator = "winrm"        # Vagrant pilote Windows via WinRM (pas SSH)
  config.vm.boot_timeout = 1200           # le premier demarrage de Windows est long

  # Le repo de l'hote est visible dans la VM sous C:\Lab
  # (on edite sur l'hote avec VS Code, on teste dans la VM)
  config.vm.synced_folder ".", "/vagrant", disabled: true
  config.vm.synced_folder ".", "C:/Lab"

  config.vm.provider "virtualbox" do |vb|
    vb.name   = VM_NAME
    vb.gui    = true                      # on veut voir le bureau pour la recette
    vb.memory = VM_RAM
    vb.cpus   = VM_CPUS
    vb.customize ["modifyvm", :id, "--clipboard-mode", "bidirectional"]
    vb.customize ["modifyvm", :id, "--vram", "128"]
  end

  # Provisioning : 3 scripts PowerShell, executes une seule fois, en administrateur
  config.vm.provision "base",     type: "shell", path: "infra/provision/01-base.ps1"
  config.vm.provision "tools",    type: "shell", path: "infra/provision/02-tools.ps1"
  config.vm.provision "baseline", type: "shell", path: "infra/provision/03-baseline.ps1"
end
