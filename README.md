# osbuilder

Builds Oracle Linux 9 and 10 Vagrant boxes for VirtualBox and libvirt using Packer and Ansible.

## Requirements

- Packer
- Ansible (+ `ansible.posix`, `community.general` collections)
- Vagrant
- VirtualBox and/or QEMU/KVM + `vagrant-libvirt` plugin

## Layout

```
oraclelinux.pkr.hcl   # Packer template, distro list in locals.distros
http/                 # kickstart files (<distro>.ks)
ansible/              # playbooks (<distro>.yml) and the oraclelinux-template role
vagrant/              # Vagrantfile templates embedded into boxes (<distro>.Vagrantfile)
Vagrantfile           # test VMs from the built boxes
```

## Build

```bash
packer init .
```

VirtualBox:

```bash
packer build -force -only='virtualbox-iso.*' .
vagrant up --provider virtualbox
```

libvirt:

```bash
packer build -force -only='qemu.*' .
vagrant up --provider libvirt
```

Single distro:

```bash
packer build -force -only='qemu.oraclelinux-9' .
```

Boxes are written to `output/` and added to Vagrant under the distro name (`oraclelinux-9`, `oraclelinux-10`).

## Adding a distro

1. Add an entry to `locals.distros` in `oraclelinux.pkr.hcl`.
2. Create `http/<distro>.ks`, `ansible/<distro>.yml`, `vagrant/<distro>.Vagrantfile`.

## Access

Login `root`, password `root`. For test environments only.