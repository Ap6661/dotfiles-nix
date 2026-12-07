{ inputs, ... }:
{

  flake.nixosModules.messaging =
    {
      pkgs,
      ...
    }:
    {
      environment.systemPackages = with pkgs; [
        (discord.override {
          withOpenASAR = true;
          withVencord = true;
        })

        # Used for running discord the first time or when vencord breaks
        (writers.writeBashBin "vanillaDiscord" ''
          pkill .Discord-wrapp 
          export NIXPKGS_ALLOW_UNFREE=1; nix run nixpkgs#discord --impure
        '')

        telegram-desktop
        # (writeScriptBin "element-desktop" /* bash */ ''
        #   ${pkgs.element-desktop}/bin/element-desktop --password-store="gnome-libsecret" $@
        # '')
        inputs.sable.packages.${pkgs.stdenv.hostPlatform.system}.sable-desktop
      ];

      services.gnome.gnome-keyring.enable = true;
    };
}
