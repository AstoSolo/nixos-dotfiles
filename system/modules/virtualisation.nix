{ pkgs, lib, ... }:

{
  # QEMU / libvirt
  programs.virt-manager.enable = true;

  virtualisation = {
    libvirtd = {
      enable = true;
      qemu.swtpm.enable = true;              # TPM emulation (Windows 11)
      onBoot = "ignore";                     # don't autostart VMs on boot
      onShutdown = "shutdown";               # shut down VMs on host shutdown
      extraOptions = [ "--timeout" "120" ];  # exit libvirtd after 2 min idle
    };
    spiceUSBRedirection.enable = true;       # USB passthrough via SPICE
  };

  # Waydroid
  virtualisation.waydroid.enable = true;

  # Networking for Waydroid
  networking.nftables.enable = true;
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv4.conf.all.forwarding" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };

  environment.systemPackages = with pkgs; [
    looking-glass-client

    # VM tools
    virt-viewer
    virtio-win
    virtiofsd
    win-spice

    # Waydroid tools
    waydroid-helper
    bindfs
    util-linux
  ];

  systemd = {
    tmpfiles.rules = ["f /dev/shm/looking-glass 0660 astosolo kvm -"];
    packages = [ pkgs.waydroid-helper ];

    # Don't start on boot (libvirtd is socket-activated)
    services.libvirtd.wantedBy = lib.mkForce [ ];
    services.libvirt-guests.wantedBy = lib.mkForce [ ];
    services.waydroid-container.wantedBy = lib.mkForce [ ];

    # Start/stop waydroid-mount together with the container
    services.waydroid-mount = {
      wantedBy = [ "waydroid-container.service" ];
      partOf = [ "waydroid-container.service" ];
    };
  };

  users.groups.libvirtd.members = [ "astosolo" ];

  # Allow traffic from VM and Waydroid bridges
  networking.firewall.trustedInterfaces = [ "virbr0" "waydroid0" ];
}
