# What /opt is for: bulk build and VM artifacts, kept off the SSD root.
# The HDD is slower but has more free space, and these are write-once,
# read-rarely files. The mount itself is in ./btrfs.nix.
#
#   /opt/build -- scratch for nix builds. Large builds otherwise land in
#                 /tmp on the SSD and can need many GB at once.
#   /opt/vm    -- qemu/distrobox disk images, owned by the user.
#
# /opt is mounted nofail, so if sda does not enumerate these become plain
# directories on the root filesystem. Degraded, but builds still work.
#
# Borrowed from ../ueue/modules/hosts/ueue/opt-storage.nix.
{
  systemd.tmpfiles.rules = [
    "d /opt/build 0755 root root -"
    "d /opt/vm 0755 jkgoebel users -"
  ];

  # Set build-dir rather than the nix-daemon unit's TMPDIR: root's
  # nix-build and nixos-rebuild build against the store directly without
  # consulting the daemon, so a daemon-only override misses exactly the
  # builds that matter.
  nix.settings.build-dir = "/opt/build";
}
