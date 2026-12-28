# Images

The five partition images (`system.img`, `system_ext.img`, `product.img`,
`vendor_boot.img`, `vbmeta.img`) are not stored in this Git repository because
they total about 6.9 GB. They are distributed in the HazeOS release archive
(see the GitHub Releases page; the archive is kept under GitHub's 2 GiB
per-file limit by hosting it separately).

Verify every file before flashing with `SHA256SUMS` from the release archive
(the same file is in the repository root; the five image hashes are also in
the top-level `README.md` and the release notes).

To flash from a checkout of this repository, copy the five `.img` files from
the release archive into this `images/` folder and copy the archive's
`platform-tools/` folder to the repository root, then run the flash script
from the repository root:

- Windows: `flash-windows.bat`
- Linux: `flash-linux.sh`
- macOS: `flash-macos.sh`

The scripts check that all five images and the bundled platform-tools exist
before changing anything. They wipe `userdata` and `metadata` (full data wipe).
