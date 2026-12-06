{ ... }:
{
  # Primary user: present on every host through the workstation profile.
  flake.nixosModules.userEarn =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = config.preferences.user.name;
    in
    {
      users.users.${user} = {
        description = lib.mkDefault user;
        packages = with pkgs; [
          hypnotix
        ];
      };
      services.dotfiles.users.${user}.mappings = {
        ".pi/agent/models.json" = "pi/agent/models.json";
      };
    };
}
