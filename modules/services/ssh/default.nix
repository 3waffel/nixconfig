{
  flake.modules.homeManager.ssh = {pkgs, ...}: {
    programs.ssh = {
      enable = true;
      package = pkgs.openssh_gssapi;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          ForwardAgent = false;
          AddKeysToAgent = "yes";
          Compression = true;
          ServerAliveInterval = 0;
          ServerAliveCountMax = 3;
          HashKnownHosts = false;
          UserKnownHostsFile = "~/.ssh/known_hosts";
          ControlMaster = "auto";
          ControlPath = "~/.ssh/cm/%r@%h:%p";
          ControlPersist = "1h";
        };
      };
    };

    # Control socket directory for ControlMaster.
    home.file.".ssh/cm/.keep".text = "";
  };

  flake.modules.nixos.ssh = {config, ...}: {
    networking.firewall.allowedTCPPorts = config.services.openssh.ports;

    services.openssh = {
      enable = true;
      ports = [22];
      settings.PasswordAuthentication = false;
    };
  };
}
