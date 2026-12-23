#!/usr/bin/env bash
set -euo pipefail

# Core packages (most are official repos)
yay -S --needed qemu-full virt-manager virt-viewer dnsmasq bridge-utils \
  libguestfs edk2-ovmf iptables-nft openbsd-netcat swtpm

# Optional but useful for virtio-gpu Vulkan (Venus) in guests
# Works on Intel hosts too — it just uses whatever GPU the host is rendering with
yay -S --needed vulkan-virtio

# Enable nested virtualization (Intel)
echo "options kvm_intel nested=1" | sudo tee /etc/modprobe.d/kvm-intel.conf

# Libvirt socket permissions
echo "Add these lines to /etc/libvirt/libvirtd.conf if they aren't already there:"
echo 'unix_sock_group = "libvirt"'
echo 'unix_sock_rw_perms = "0770"'

sudo usermod -aG libvirt "$USER"
sudo systemctl enable --now libvirtd

echo "Done. Log out and back in (or reboot) so the libvirt group takes effect."
echo "Check virtualization with: grep -Eoc '(vmx|svm)' /proc/cpuinfo"
