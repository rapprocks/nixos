{ inputs, ... }:
{
  flake.nixosModules.cli =
    { pkgs, ... }:
    {
      users.defaultUserShell = pkgs.zsh;
      environment.variables.EDITOR = "nvim";

      # ── CORE CLI PACKAGES ──
      environment.systemPackages = with pkgs; [
        wget
        curl
        git
        eza
        fzf
        fd
        dig
        tmux
        bat
        tldr
        jq
        uv
        ripgrep
        lsof
        yazi
        htop
        btop
        fastfetch
        screen
        nixd
        typescript
        nodejs
        temporal-cli
        terraform
        ansible
        tree
        sops
        opencode
        pi-coding-agent
        claude-code
        lazygit
        herdr
        devenv
        hunk
        agent-browser
        inputs.nixvim.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      # ── SHELL (ZSH + Starship) ──
      programs.zsh = {
        enable = true;
        autosuggestions.enable = true;
        syntaxHighlighting.enable = true;
        enableCompletion = true;
        enableLsColors = true;
        ohMyZsh = {
          enable = true;
          plugins = [ "colored-man-pages" ];
        };
        shellInit = ''
          export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:$PATH"
        '';
        shellAliases = {
          ip = "ip --color";
          cp = "rsync -ah --progress";
          dot = "cd ~/.dotfiles";
          dev = "cd ~/Development";
          tree = "tree -C";
          weather = "curl -S 'https://wttr.in/Stockholm?1F'";
          cat = "bat";
          #cat = "bat --style plain";
          ga = "git add";
          gst = "git status";
          gcm = "git commit -m";
          gp = "git push";
          gpum = "git push -u origin main";
          oc = "opencode";
          ta = "tmux attach";
          vim = "nvim";
          vi = "nvim";
          nsp = "nix-shell -p";
          rb = ''sudo nixos-rebuild switch --flake "/home/$USER/nixconf#$HOST"'';
          conf = "~/nixconf";
          ls = "eza --group-directories-first";
          ll = "eza -l --group-directories-first";
          la = "eza -a --group-directories-first";
          lt = "eza --tree --group-directories-first";
          lla = "eza -la --group-directories-first";
          dv = "devenv";
        };
      };

      programs.fzf = {
        keybindings = true;
        fuzzyCompletion = true;
      };

      programs.starship = {
        enable = true;
        settings = {
          add_newline = false;
          character = {
            success_symbol = "[➜](bold green)";
            error_symbol = "[➜](bold red)";
          };
        };
      };
    };
}
