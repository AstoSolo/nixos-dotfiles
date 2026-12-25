{ pkgs, ... }:

{
  imports =
    [
      ../../default.nix
      ./hardware-configuration.nix
      ./disko.nix
    ];

  fileSystems."/mnt/hard-drive-data" = {
    device = "/dev/disk/by-label/Hard\\x20Drive\\x20Data";
    fsType = "ntfs3";
    options = [ "defaults" "uid=1000" "gid=100" ];
  };
  
  boot.initrd.kernelModules = [ "vfio_pci" "vfio" "vfio_iommu_type1" "amdgpu" ];
  boot.kernelParams = [
    "video=DP-3:1920x1080@60"
    "amd_iommu=on" "iommu=pt"
    "vfio-pci.ids=1002:1638,1002:1637"   # iGPU Cezanne + HDMI-audio
    "vfio-pci.disable_idle_d3=1"

    # GTT 16 GiB (16 × 262144)
    "ttm.pages_limit=4194304"
    "ttm.page_pool_size=4194304"

    # zswap
    "zswap.enabled=1"
    "zswap.compressor=zstd"
    "zswap.max_pool_percent=20"
    
    "pcie_acs_override=downstream,multifunction"
  ];

  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 16 * 1024;
  }];

  boot.extraModprobeConfig = ''
    softdep amdgpu pre: vfio-pci
    softdep snd_hda_intel pre: vfio-pci
  '';

  # ntsync for Proton
  services.udev.extraRules = ''
    KERNEL=="ntsync", MODE="0666"
  '';

  boot.loader.limine = {
    efiInstallAsRemovable = true;
    resolution = "2560x1440";
    style.interface.resolution = "2560x1440";
  };

  networking.hostName = "nixos-desktop";
  networking.networkmanager.enable = true;

  services.lact.enable = true;
  hardware.amdgpu.overdrive.enable = true;

  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;

  environment.systemPackages = with pkgs; [    
    rocmPackages.rocm-smi
  ];
}
