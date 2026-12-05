# btrfs mounts and maintenance. Devices and fsTypes for / and /boot come
# from ./hardware-configuration.nix; only options are set here.
# What /opt is FOR lives in ./opt-storage.nix.
#
# Borrowed from ../ueue/modules/hosts/ueue/btrfs.nix.
let
  # Shared btrfs mount options.
  #   compress=zstd:3 -- level 3 is the sweet spot; higher levels cost CPU
  #                      for little gain on mixed data. Applies to NEW
  #                      writes only; existing extents need
  #                      `btrfs filesystem defragment -r -czstd <path>` to
  #                      be rewritten compressed.
  #   noatime          -- don't write an access timestamp on every read.
  btrfsOpts = [
    "compress=zstd:3"
    "noatime"
  ];
in
{
  # Root lives on the SSD (sdb2). Setting only the options here keeps
  # ./hardware-configuration.nix untouched and regenerable.
  fileSystems."/".options = btrfsOpts;

  # Dedicated /home and /opt on the HDD (sda) -- without these, both live
  # on the small SSD root.
  #   nofail -- sda is a secondary spinning disk. Without this, a drive
  #             that fails to enumerate drops the whole boot to emergency
  #             mode rather than coming up degraded.
  fileSystems."/home" = {
    device = "/dev/disk/by-uuid/0d791d9a-1f07-4bb6-859e-a32dc07e688a";
    fsType = "btrfs";
    options = btrfsOpts ++ [
      "nofail"
      "subvol=@home"
    ];
  };

  fileSystems."/opt" = {
    device = "/dev/disk/by-uuid/f74c4c42-cbdd-4b06-809c-5b84ce98c0e9";
    fsType = "btrfs";
    options = btrfsOpts ++ [
      "nofail"
      "subvol=@opt"
    ];
  };

  # Verify checksums across all three btrfs volumes. /home and /opt sit on
  # a spinning disk; scrub is online and safe to run against a mounted,
  # in-use filesystem.
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [
      "/"
      "/home"
      "/opt"
    ];
  };
}
