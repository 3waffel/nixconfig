{
  flake.modules.nixos.steam = {pkgs, ...}: {
    hardware.steam-hardware.enable = true;

    programs.gamemode.enable = true;

    nixpkgs.overlays = [
      (final: prev: {
        # https://github.com/NixOS/nixpkgs/issues/587088
        extest = pkgs.multiverse.tip.extest;
      })
    ];

    programs.steam = {
      enable = true;
      package = pkgs.multiverse.tip.steamWithMillennium;
      extest.enable = true;
      protontricks.enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
    };
  };
}
