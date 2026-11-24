{ inputs, self, ... }@topLevel:
{
  flake.nixosModules.host-gpd =
    { pkgs, config, ... }:
    let
      inherit (config.custom.constants) user;
    in
    {

      imports =
        with topLevel.config.flake.nixosModules;
      [
        games
          i3
          sddm
          messaging
          # japanese
          virt
          # tailscale
          # syncthing

          games
          eden

          inputs.nixos-hardware.nixosModules.framework-13th-gen-intel
      ]
      ++ [
      inputs.home-manager.nixosModules.home-manager
      {
        home-manager.users.${user} = {
          imports = with topLevel.config.flake.homeModules; [
            browser
# passwordManager
          ];
        };
      }
      ];

      powerManagement.enable = true;

      security.protectKernelImage = false;

      hardware.bluetooth.enable = true;
      services.blueman.enable = true;

      services.handheld-daemon = {
        enable = true;
        user = user;
        ui = {
          enable = true;
        };
      };

      # HHD 4.1.12 does not know the Win 4's `bmi260` IIO name on newer kernels.
      services.handheld-daemon.package = pkgs.handheld-daemon.overridePythonAttrs (
        old: {
          postPatch = old.postPatch + ''
            substituteInPlace src/hhd/controller/physical/imu.py --replace-fail 'IMU_NAMES = ["bmi323-imu", "BMI0160", "BMI0260", "i2c-10EC5280:00", "i2c-BOSC0260:00"]' 'IMU_NAMES = ["bmi260", "bmi323-imu", "BMI0160", "BMI0260", "i2c-10EC5280:00", "i2c-BOSC0260:00"]'
          '';
        }
      );

      # HHD calls `mount` by name to set up configfs for the IIO hrtimer.
      systemd.services.handheld-daemon.path = [ pkgs.util-linux ];

      swapDevices = 
        [ 
          {
            device = "/var/lib/swapfile";
            size = 12*1024;
          }
        ];

      services.xserver.displayManager.sessionCommands = ''
        keyboardId=$(
            ${pkgs.xorg.xinput}/bin/xinput list --id-only 'HAILUCK CO.,LTD USB KEYBOARD'
            )
        if [[ $keyboardId ]]; then 
          ${pkgs.xorg.setxkbmap}/bin/setxkbmap -device $keyboardId -option ctrl:swapcaps
            fi
            '';

    };
}
