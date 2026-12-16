packer {
  required_plugins {
    virtualbox = {
      version = "~> 1"
      source  = "github.com/hashicorp/virtualbox"
    }
    ansible = {
      version = "~> 1"
      source  = "github.com/hashicorp/ansible"
    }
    qemu = {
      version = "~> 1"
      source  = "github.com/hashicorp/qemu"
    }
    vagrant = {
      version = "~> 1"
      source  = "github.com/hashicorp/vagrant"
    }
  }
}

locals {
  date = formatdate("YYYYMMDD", timestamp())

  distros = {

    "oraclelinux-9" = {
      iso_url       = "https://yum.oracle.com/ISOS/OracleLinux/OL9/u9/x86_64/OracleLinux-R9-U9-x86_64-boot.iso"
      iso_checksum  = "sha256:d14fe7f199db92a994710984b871cfb39d7f93f4a165d18f0481c1d9f35deefd"
      guest_os_type = "Oracle_64"
      boot_command = [
        "<up>", "<tab>", " net.ifnames=0 inst.text inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/oraclelinux-9.ks vga=792", "<enter>", "<wait>"
      ]
    }

    "oraclelinux-10" = {
      iso_url       = "https://yum.oracle.com/ISOS/OracleLinux/OL10/u3/x86_64/OracleLinux-R10-U3-x86_64-boot.iso"
      iso_checksum  = "sha256:7913cc16ebbb4d6a51395815180334987942784ab1dd250a54f5cd72836f2ed5"
      guest_os_type = "Oracle_64"
      boot_command = [
        "<up>", "e", "<down><down>", "<leftCtrlOn>e<leftCtrlOff>", "<spacebar>",
        "net.ifnames=0 inst.text inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/oraclelinux-10.ks vga=792",
        "<leftCtrlOn>x<leftCtrlOff>",
      ]
    }

  }
}

source "qemu" "base" {
  accelerator        = "kvm"
  http_directory     = "http"
  boot_wait          = "10s"
  cpu_model          = "host"
  cpus               = 2
  memory             = 4 * 1024
  disk_discard       = "unmap"
  disk_detect_zeroes = "unmap"
  disk_interface     = "virtio-scsi"
  machine_type       = "q35"
  disk_compression   = false
  disk_image         = false
  disk_size          = 12 * 1024
  firmware           = ""
  format             = "qcow2"
  headless           = false
  net_device         = "virtio-net"
  shutdown_command   = "shutdown -P now"
  ssh_username       = "root"
  ssh_password       = "root"
  ssh_timeout        = "2h"
}

source "virtualbox-iso" "base" {
  http_directory       = "http"
  headless             = false
  guest_additions_mode = "disable"
  cpus                 = 2
  memory               = 4 * 1024
  disk_size            = 12 * 1024
  boot_wait            = "10s"
  format               = "ovf"
  shutdown_command     = "shutdown -P now"
  ssh_username         = "root"
  ssh_password         = "root"
  ssh_timeout          = "2h"
  vboxmanage_post = [
    ["modifyvm", "{{.Name}}", "--cpus", 1],
    ["modifyvm", "{{.Name}}", "--memory", 1024],
  ]
}

build {

  dynamic "source" {
    for_each = local.distros
    labels   = ["source.qemu.base"]

    content {
      name             = source.key
      vm_name          = "packer-${source.key}"
      iso_url          = source.value.iso_url
      iso_checksum     = source.value.iso_checksum
      boot_command     = source.value.boot_command
      output_directory = "output/${source.key}-qemu"
    }
  }

  dynamic "source" {
    for_each = local.distros
    labels   = ["source.virtualbox-iso.base"]

    content {
      name             = source.key
      vm_name          = "packer-${source.key}"
      iso_url          = source.value.iso_url
      iso_checksum     = source.value.iso_checksum
      boot_command     = source.value.boot_command
      guest_os_type    = source.value.guest_os_type
      output_directory = "output/${source.key}-virtualbox"
    }
  }

  provisioner "ansible" {
    roles_path    = "./ansible/roles"
    playbook_file = "./ansible/${source.name}.yml"
    use_proxy     = false
    extra_arguments = [
      "-e", "ansible_user=root",
      "-e", "ansible_password=root",
    ]
    ansible_env_vars = [
      "ANSIBLE_PIPELINING=True",
      "ANSIBLE_REMOTE_TEMP=/tmp",
      "ANSIBLE_SCP_EXTRA_ARGS=-O",
      "ANSIBLE_HOST_KEY_CHECKING=False",
    ]
  }

  post-processors {
    post-processor "vagrant" {
      compression_level    = 9
      keep_input_artifact  = true
      vagrantfile_template = "vagrant/${source.name}.Vagrantfile"
      output               = "output/${source.name}-${source.type}-${local.date}.box"
    }

    post-processor "shell-local" {
      inline = [
        "vagrant box add --force ${source.name} output/${source.name}-${source.type}-${local.date}.box",
      ]
    }
  }
}
