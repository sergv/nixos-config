{ config, lib, pkgs, ... }:
{
  options.sergv.desktop.kensington-trackball = {
    enable = lib.mkEnableOption "Enable udev rules that automatically configure kensington trackball";
  };

  config = lib.mkIf config.sergv.desktop.kensington-trackball.enable
    (let
       # configureTrackball = pkgs.writeScriptBin "configure-kensington-trackball" ''
       #   #!${pkgs.bash}/bin/bash
       #   set -e
       #   echo "Started" >>/tmp/tmp/log.txt
       #   # Set up acceleration.
       #   ${pkgs.xinput}/bin/xinput --set-prop "Kensington Expert Mouse" "libinput Accel Profile Enabled" 1 0 0
       #   echo "Acceleration configured" >>/tmp/tmp/log.txt
       #   # "Disable" top right button because it won’t get remapped on Windows.
       #   ${pkgs.xinput}/bin/xinput set-button-map "Kensington Expert Mouse" 1 2 3 4 5 6 7 9 9
       #   echo "Button map configured" >>/tmp/tmp/log.txt
       # '';
     in
     {
       # services.udev.extraRules = ''
       #   SUBSYSTEM=="input", ENV{ID_VENDOR_ID}=="047d", ENV{ID_MODEL_ID}=="1020", ENV{ID_INPUT_TRACKBALL}=="1", ACTION=="add", RUN+="${configureTrackball}/bin/configure-kensington-trackball"
       # '';

       services.udev.extraRules = ''
         SUBSYSTEM=="input", ENV{ID_VENDOR_ID}=="047d", ENV{ID_MODEL_ID}=="1020", ENV{ID_INPUT_TRACKBALL}=="1", ACTION=="add", ENV{SYSTEMD_USER_WANTS}+="configure-kensington-trackball.service", TAG+="systemd", SYMLINK+="kensington_trackball"
       '';

       systemd.user.services = {
         "configure-kensington-trackball" = {
           serviceConfig = {
             Restart         = "no";
             Type            = "oneshot";
             RemainAfterExit = "no";
           };

           unitConfig = {
             # Make service stop after device is unplugged.
             BindsTo         = "dev-kensington_trackball.device";
             # Run service only after symlink is created by udev.
             After           = "dev-kensington_trackball.device";
           };

           # Swap top left and top right buttons.
           # xinput set-button-map "Kensington Expert Mouse" 1 8 3 4 5 6 7 2 9
           # Not really needed with current acceleration setup.
           # xinput --set-prop "Kensington Expert Mouse" --type=float "libinput Accel Speed" 0.8
           # # Make bottom left key (aka left click) start and end text selection. But this
           # disables left click.
           # ${pkgs.xinput} --set-prop "libinput Drag Lock Buttons" 1 1
           script = ''
             sleep 1
             # "Disable" top right button because it won’t get remapped on Windows.
             ${pkgs.xinput}/bin/xinput set-button-map "Kensington Expert Mouse" 1 2 3 4 5 6 7 9 9
             # Set up acceleration.
             ${pkgs.xinput}/bin/xinput set-prop "Kensington Expert Mouse" "libinput Accel Profile Enabled" 1 0 0
           '';
           restartIfChanged = false;
         };
       };
     });
}

# ACTION=="add", ATTRS{idVendor}=="0e6a", ATTRS{idProduct}=="030c", ENV{XKBMODEL}="pc105", ENV{XKBLAYOUT}="us", ENV{XKBVARIANT}="dvorak", ENV{XKBOPTIONS}=""
#  ATTRS{id/vendor}=="1a2c"
#   ATTRS{id/version}=="0110"
# ATTRS{name}=="SEMICO   ADXMK1725"
