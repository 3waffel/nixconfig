{
  flake.modules.homeManager.opencode = {
    pkgs,
    lib,
    ...
  }: let
    inherit (pkgs.multiverse) tip;
    opencode-sandbox = pkgs.writeShellApplication {
      name = "opencode";
      text = ''
        for dir in .local/share/opencode .config/opencode .cache/opencode \
                   .cache/nix .apptainer; do
          mkdir -p "$HOME/$dir"
        done
        case "$PWD" in
          "$HOME"|/)
            echo "opencode: run it from a project directory, not $PWD" >&2
            exit 1
            ;;
        esac
        exec ${lib.getExe pkgs.bubblewrap} \
          --die-with-parent \
          --unshare-pid \
          --cap-drop ALL \
          --ro-bind /etc /etc \
          --ro-bind /bin /bin \
          --ro-bind /usr /usr \
          --ro-bind /sys /sys \
          --ro-bind /nix /nix \
          --ro-bind /run/current-system /run/current-system \
          --ro-bind-try /lib /lib \
          --ro-bind-try /lib64 /lib64 \
          --proc /proc \
          --dev /dev \
          --dev-bind-try /dev/fuse /dev/fuse \
          --dir /var/lib/apptainer/mnt/session \
          --tmpfs /tmp \
          --tmpfs /var/tmp \
          --tmpfs "$HOME" \
          --bind "$PWD" "$PWD" \
          --bind "$HOME/.local/share/opencode" "$HOME/.local/share/opencode" \
          --bind "$HOME/.config/opencode" "$HOME/.config/opencode" \
          --bind "$HOME/.cache/opencode" "$HOME/.cache/opencode" \
          --bind "$HOME/.cache/nix" "$HOME/.cache/nix" \
          --bind "$HOME/.apptainer" "$HOME/.apptainer" \
          --ro-bind-try "$HOME/.config/git" "$HOME/.config/git" \
          --ro-bind-try "$HOME/.gitconfig" "$HOME/.gitconfig" \
          --ro-bind-try "$HOME/.config/nix" "$HOME/.config/nix" \
          ${lib.getExe tip.opencode} --standalone "$@"
      '';
    };
  in {
    programs.opencode = {
      enable = true;
      package = opencode-sandbox;
      enableMcpIntegration = true;
      settings = {
        plugins = [
          "@dietrichgebert/ponytail"
          "cc-safety-net"
        ];
        compaction = {
          auto = true;
          buffer = "15%";
        };
        policies = [
          {
            action = "tool.use";
            resource = "shell:sudo *";
            effect = "deny";
          }
          {
            action = "tool.use";
            resource = "shell:git push *";
            effect = "deny";
          }
          {
            action = "tool.use";
            resource = "read:*/.ssh/*";
            effect = "deny";
          }
        ];
        permissions = [
          {
            action = "shell";
            resource = "*";
            effect = "ask";
          }
          {
            action = "shell";
            resource = "git status *";
            effect = "allow";
          }
          {
            action = "shell";
            resource = "git diff *";
            effect = "allow";
          }
          {
            action = "shell";
            resource = "git log *";
            effect = "allow";
          }
          {
            action = "shell";
            resource = "git show *";
            effect = "allow";
          }
          {
            action = "shell";
            resource = "rg *";
            effect = "allow";
          }
          {
            action = "shell";
            resource = "ls *";
            effect = "allow";
          }
          {
            action = "external_directory";
            resource = "*";
            effect = "ask";
          }
        ];
      };
    };

    programs.mcp = {
      enable = true;
      servers = {
        nixos = {
          command = lib.getExe pkgs.mcp-nixos;
        };
        git = {
          command = lib.getExe pkgs.mcp-server-git;
        };
        memory = {
          command = lib.getExe pkgs.mcp-server-memory;
        };
        sequential-thinking = {
          command = lib.getExe pkgs.mcp-server-sequential-thinking;
        };
        fetch = {
          command = lib.getExe pkgs.mcp-server-fetch;
        };
        context7 = {
          command = lib.getExe pkgs.context7-mcp;
        };
        codegraph = {
          command = lib.getExe pkgs.codegraph;
          args = ["serve" "--mcp"];
        };
        deepwiki = {
          url = "https://mcp.deepwiki.com/mcp";
        };
      };
    };
  };
}
