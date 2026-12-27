# The proprietary NVIDIA driver. A machine with a second, integrated GPU
# also has to describe the pair with `hardware.nvidia.prime` in its host
# configuration.
{ config, ... }:

{
  boot.kernelParams = [ "nvidia-drm.fbdev=1" ];

  hardware = {
    graphics.enable = true;

    nvidia = {
      modesetting.enable = true;
      open = false;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  # Hardware cursors do not render on NVIDIA under wlroots compositors.
  environment.sessionVariables.WLR_NO_HARDWARE_CURSORS = "1";
}
