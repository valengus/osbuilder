```bash
packer init oraclelinux.pkr.hcl

export VBOX_LOG_DEST=nofile
packer build -force -only='virtualbox-iso.*' .

vagrant up --provider virtualbox
```


```bash
packer init oraclelinux.pkr.hcl

packer build -only='qemu.*' .
vagrant up --provider libvirt
```