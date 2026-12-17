{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot = {
    initrd = {
      availableKernelModules = [
        "xhci_pci"
        "thunderbolt"
        "vmd"
        "nvme"
        "usbhid"
        "usb_storage"
        "sr_mod"
      ];
      kernelModules = [
        "vfio_pci"
        "vfio"
        "vfio_iommu_type1"
      ];
    };
    loader = {
      grub = {
        theme = "${pkgs.minimal-grub-theme}";
        enable = true;
        efiSupport = true;
        configurationLimit = 5;
        device = "nodev";
      };
      efi = {
        canTouchEfiVariables = true;
      };
    };
    kernelModules = [
      "kvm-intel"
      "v4l2loopback"
    ];
    extraModulePackages = [
      (config.boot.kernelPackages.v4l2loopback.overrideAttrs (old: {
        installFlags = (old.installFlags or [ ]) ++ [ "DEPMOD=true" ];
      }))
    ];
    kernelParams = [
      "intel_iommu=on"
      "intel_pstate=active"
      "intel_idle.max_cstate=1"
      "zswap.enabled=1"
      "zswap.compressor=zstd"
      "zswap.max_pool_percent=20"
    ];
    extraModprobeConfig = ''
      options kvm_intel nested=1
      options v4l2loopback devices=1 video_nr=1 card_label="Camera" exclusive_caps=1
    '';
    kernelPackages = pkgs.linuxKernel.packages.linux_zen;
    kernel.sysctl = {
      "net.ipv4.ip_forward" = 1;
      "net.ipv6.conf.default.forwarding" = 1;
      "net.ipv6.conf.all.forwarding" = 1;
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
      "vm.swappiness" = 25;
    };
    binfmt.emulatedSystems = [
      "aarch64-linux"
      "riscv64-linux"
      "s390x-linux"
      "loongarch64-linux"
      "i686-windows"
      "x86_64-windows"
    ];
  };
  hardware = {
    bluetooth= {
      enable = true;
      powerOnBoot = true;
    };
    graphics = {
      enable = true;
      enable32Bit = true;
    };
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/2ead3d3d-8708-430b-b8f2-31f8fbdddc1b";
      fsType = "btrfs";
      options = [
        "subvol=root"
        "compress=zstd"
      ];
    };
    "/home" = {
      device = "/dev/disk/by-uuid/2ead3d3d-8708-430b-b8f2-31f8fbdddc1b";
      fsType = "btrfs";
      options = [
        "subvol=home"
        "compress=zstd"
      ];
    };
    "/nix" = {
      device = "/dev/disk/by-uuid/2ead3d3d-8708-430b-b8f2-31f8fbdddc1b";
      fsType = "btrfs";
      options = [
        "subvol=nix"
        "noatime"
        "compress=zstd"
      ];
    };
    "/boot" = {
      device = "/dev/disk/by-uuid/16AE-CB1C";
      fsType = "vfat";
      options = [
        "fmask=0022"
        "dmask=0022"
      ];
    };
  };

  swapDevices = [ { device = "/dev/disk/by-uuid/3e6eff8e-96e2-4be0-99f2-8b9db88988d2"; } ];
  zramSwap = {
    enable = true;
    memoryPercent = 25;
  };

  networking = {
    hostName = "listder";
    networkmanager = {
      enable = true;
      # settings.keyfile.unmanaged-devices = "interface-name:wlo1";
    };
    firewall = {
      checkReversePath = false;
      enable = false;
    };
  };

  networking.useDHCP = lib.mkDefault true;
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  # powerManagement.cpuFreqGovernor = lib.mkDefault "powersave";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
