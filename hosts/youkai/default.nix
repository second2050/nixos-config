# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  pkgs,
  inputs,
  lib,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./services.nix
  ];

  # setup device bootloader and kernel cmdline
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = false;
  };

  # hardware stuff
  hardware = { };

  # enable modules
  karui = {
    base.enable = true;
    server.enable = true;
  };

  # networking options
  networking = {
    hostName = "youkai";
    domain = "karui.moe";
    hostId = "0874c3e4";
    interfaces = {
      ens18 = {
        ipv6.addresses = [
          {
            address = "2a14:d107:1:c::2051";
            prefixLength = 64;
          }
        ];
      };
      ens19 = {
        ipv4.addresses = [
          {
            address = "185.98.25.193";
            prefixLength = 31;
          }
        ];
        ipv6.addresses = [
          {
            address = "2a14:d100:0:1032::100";
            prefixLength = 64;
          }
        ];
      };
    };
    defaultGateway6 = {
      address = "2a14:d107:1:c::1";
      interface = "ens18";
    };
    defaultGateway = {
      address = "185.98.25.192";
      interface = "ens19";
    };
  };
  services.resolved = {
    enable = true;
  };

  # host specific packages
  environment.systemPackages = [ ];
  programs.nh = {
    clean.enable = true;
    flake = "github:second2050/nixos-config";
  };
  nix.settings = {
    substituters = [ "https://tranquil.cachix.org" ];
    trusted-public-keys = [ "tranquil.cachix.org-1:PoO+mGL6a6LcJiPakMDHN4E218/ei/7v2sxeDtNkSRg=" ];
  };
  services.qemuGuest.enable = true;
  services.openssh.ports = [ 2222 ]; # knot-rs should listen on port 22 (see ./services.nix)

  # Initial NixOS Version, do *not* change.
  # For more information, see `man configuration.nix`
  # or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion
  system.stateVersion = "26.11"; # Did you read the comment?
}
