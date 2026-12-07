{
  flake.modules.nixos.steam = {pkgs, ...}: let
    pkgs' = pkgs.multiverse.tip;
  in {
    hardware.steam-hardware.enable = true;

    programs.gamemode.enable = true;

    nixpkgs.overlays = [
      (final: prev: {
        # https://github.com/NixOS/nixpkgs/issues/587088
        extest = pkgs'.extest;
      })
    ];

    # https://wiki.nixos.org/wiki/Steam
    programs.steam = {
      enable = true;
      package = pkgs'.steamWithMillennium;
      extraPackages = with pkgs; [hidapi];
      extest.enable = true;
      protontricks.enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      # add a session to the display manager
      gamescopeSession.enable = true;
    };

    programs.gamescope = {
      enable = true;
      enableWsi = true; # HDR
      capSysNice = true;
    };
  };
}
