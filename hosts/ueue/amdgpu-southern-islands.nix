# Make the R7 370 use amdgpu instead of the legacy radeon driver.
#
# Device ID 0x6810, Southern Islands (SI), Curacao XT / Pitcairn XT -- not
# to be confused with Sea Islands (CIK). amdgpu does not claim SI by
# default, so radeon has to be refused and amdgpu told to accept it.
#
# Borrowed from ../ueue/modules/hosts/ueue/amdgpu-southern-islands.nix.
{
  boot.blacklistedKernelModules = [ "radeon" ];

  # Load amdgpu in initrd (early boot).
  boot.initrd.kernelModules = [ "amdgpu" ];

  boot.kernelParams = [
    "radeon.si_support=0"
    "amdgpu.si_support=1"
  ];

  services.xserver.videoDrivers = [ "amdgpu" ];
}
