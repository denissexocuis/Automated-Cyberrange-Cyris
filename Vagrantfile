#  crea una VM Debian 13 con CyRIS ya instalado
#  Para quien no tiene (ni quiere armar a mano) un Debian 13.
#
#  Uso:
#    vagrant up          # crea la VM Debian 13 y corre instalar.sh solo
#    vagrant ssh         # entra a la VM
#    vagrant destroy     # la borra
#
#  Requiere el plugin de libvirt (en host Linux con KVM):
#    vagrant plugin install vagrant-libvirt
#
#  nota: CyRIS crea VMs DENTRO de esta VM, así que necesitas KVM anidado
#  activado en el host (lv.nested = true + kvm_intel/kvm_amd nested=1).

Vagrant.configure("2") do |config|
  # Caja base Debian 13 (Trixie). Si no existe en tu Vagrant Cloud,
  # usa "debian/testing64" o genera la tuya con Packer.
  config.vm.box = "debian/trixie64"
  config.vm.hostname = "cyris-host"

  # libvirt (recomendado en Linux con KVM) ----
  config.vm.provider :libvirt do |lv|
    lv.memory = 6144            # 6 GB (ajusta a tu RAM)
    lv.cpus   = 2
    lv.nested = true            # KVM anidado: CyRIS crea VMs dentro
    lv.cpu_mode = "host-passthrough"
  end

  # VirtualBox (descomenta si no usas libvirt) ----
  # config.vm.provider "virtualbox" do |vb|
  #   vb.memory = 6144
  #   vb.cpus   = 2
  #   vb.customize ["modifyvm", :id, "--nested-hw-virt", "on"]  # VT-x anidado
  # end

  # Copia el repo dentro de la VM
  config.vm.synced_folder ".", "/home/vagrant/proyecto"

  # Instala CyRIS automáticamente al crear la VM
  config.vm.provision "shell", inline: <<-SHELL
    cd /home/vagrant/proyecto
    chmod +x instalar.sh
    sudo ./instalar.sh
  SHELL
end