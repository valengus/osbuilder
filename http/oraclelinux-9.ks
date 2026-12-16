#version=OL9

# Use graphical install
graphical

# Network installation
url --url="https://yum.oracle.com/repo/OracleLinux/OL9/baseos/latest/$basearch/"
repo --name="ol9_appstream" --baseurl="https://yum.oracle.com/repo/OracleLinux/OL9/appstream/$basearch/"
repo --name="ol9_UEKR8" --baseurl="https://yum.oracle.com/repo/OracleLinux/OL9/UEKR8/$basearch/"

%packages
@^minimal-environment
-iwl*-firmware
openssh-server
net-tools
python3
python3-pip
%end

# Disable kdump service
%addon com_redhat_kdump --disable
%end

# Keyboard layouts
keyboard --vckeymap=us --xlayouts='us'

# System language
lang en_US.UTF-8

# Network information
network --bootproto=dhcp --device=link --onboot=yes --activate --hostname=oraclelinux-9

## Disk
zerombr
clearpart --all --initlabel
bootloader --location=mbr --append="crashkernel=no"
autopart --type=plain --nohome --nolvm --noboot --noswap --fstype=xfs

# System timezone
timezone Europe/Kyiv --utc

# Firewall configuration
firewall --enabled --service=ssh

# Root password
rootpw --plaintext --allow-ssh root

# Services
services --enabled=sshd

%post --log=/root/ks-post.log
set -x
# Passwordless sudo for wheel group
echo "%wheel   ALL=(ALL)   NOPASSWD: ALL" > /etc/sudoers.d/wheel
chmod 0440 /etc/sudoers.d/wheel
%end

firstboot --enable
reboot --eject
