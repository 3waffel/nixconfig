{
  flake.modules.nixos.steam = {pkgs, ...}: let
    inherit (pkgs.multiverse) tip;
  in {
    nixpkgs.overlays = [
      (final: prev: {
        # https://github.com/NixOS/nixpkgs/issues/587088
        extest = tip.extest;
      })
    ];

    hardware.steam-hardware.enable = true;
    programs.gamemode.enable = true;
    programs.gamescope = {
      enable = true;
      enableWsi = true; # HDR
      capSysNice = true;
    };

    # https://wiki.nixos.org/wiki/Steam
    programs.steam = {
      enable = true;
      package = tip.steamWithMillennium;
      extraPackages = with pkgs; [hidapi];
      extraCompatPackages = with tip; [dwproton-bin];
      extest.enable = true;
      protontricks.enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      # add a session to the display manager
      gamescopeSession.enable = true;
    };
  };
}
