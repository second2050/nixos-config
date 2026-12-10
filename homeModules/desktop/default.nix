args@{
  pkgs,
  inputs,
  userName,
  userHome,
  ...
}:
{
  imports = [
    inputs.zen-browser.homeModules.beta
  ];

  home.packages = with pkgs; [
    kdePackages.breeze
    logseq
    pear-desktop
    pinentry-qt
    rbw
    signal-desktop
    usbkvm
    wl-clipboard
    (
      if builtins.elem stdenv.targetPlatform.system discord.meta.platforms then
        discord.override {
          withOpenASAR = true;
          withVencord = true;
        }
      else
        vesktop
    )
  ];

  programs.zen-browser = {
    enable = true;
    nativeMessagingHosts = [
      pkgs.kdePackages.plasma-browser-integration
    ];
  };

  systemd.user.sessionVariables = {
    MOZ_ENABLE_WAYLAND = 1;
    MOZ_REMOTE_DBUS = 1;
  };
}
