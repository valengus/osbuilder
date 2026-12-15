Vagrant.configure(2) do |config|

  config.ssh.username = 'root'
  config.ssh.password = 'root'

  config.vm.provider :libvirt do |libvirt|
    libvirt.driver           = "kvm"
    libvirt.qemu_use_session = false
    libvirt.cpus             = 2
    libvirt.memory           = 2 * 1024
    libvirt.disk_bus         = "virtio"
    libvirt.graphics_type    = "spice"
    libvirt.nic_model_type   = "virtio"
    libvirt.sound_type       = "ich9"
    libvirt.video_type       = "virtio"
    libvirt.channel :type  => 'spicevmc', :target_name => 'com.redhat.spice.0',     :target_type => 'virtio'
    libvirt.channel :type  => 'unix',     :target_name => 'org.qemu.guest_agent.0', :target_type => 'virtio'
    libvirt.random  :model => 'random'
  end

  config.vm.provider :virtualbox do |virtualbox, override|
    virtualbox.cpus   = 2
    virtualbox.memory = 4 * 1024
    virtualbox.gui    = true
  end

  # Disable NFS sharing (==> default: Mounting NFS shared folders...)
  config.vm.synced_folder ".", "/vagrant", disabled: true

end
