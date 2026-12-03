# Bad Apple on coreboot

A standalone libpayload program which plays monochrome RLE animation from CBFS directly on the firmware framebuffer. No OS or SeaBIOS is needed. The payload halts after playback; this is a QEMU demonstration, not a normal boot ROM.

## Reproduce on NixOS

From this directory:

```sh
nix-shell
git clone --recurse-submodules https://review.coreboot.org/coreboot.git coreboot
cd coreboot
git checkout 0d6176f4c141
git submodule update --init --recursive
cd ..
```

The short revision above is from the successful boot log. If it is unavailable, use your existing checkout or a compatible revision. Put your own `BadApple.mp4` in this directory, then:

```sh
python3 encode.py BadApple.mp4 -o badapple.bin -W 128 -H 96 -f 10
ls -lh badapple.bin
./build.sh
./run.sh
```

Use `COREBOOT_DIR=/path/to/coreboot ./build.sh` for an existing checkout. `./run.sh /path/to/coreboot.rom` runs an existing ROM.

## Troubleshooting

- File not found: use the exact video filename or an absolute path.
- FFmpeg failures are now printed rather than hidden.
- The encoder returns the sorted list of extracted PNGs.
- `CBFS ERROR: allocation failure`: the default libpayload heap is limited even when QEMU has ample RAM. Use a smaller resolution/frame rate, e.g. 96x72 at 8 fps, or increase the libpayload heap in its configuration and rebuild. The blob is inserted uncompressed, but cbfs_map still allocates memory.
- The build targets QEMU i440fx (`-M pc`), 16 MiB ROM and 640x480 framebuffer. The small video is centered, not scaled up.
- The original C payload is retained unchanged. It expects trusted, locally encoded blobs; it does not fully validate malformed frame data.

## Archive contents and verification

Includes the original C payload, Makefile and Nix shell plus corrected encoder, adapted build/configuration and launcher. The exact final local settings used in the successful run were not supplied; the low-resolution defaults are reconstructed from the troubleshooting steps. No original MP4, generated blob, ROM, coreboot checkout or compiler binaries are bundled because they were not uploaded. A full firmware build and QEMU test must be performed locally. Never flash this QEMU ROM to a physical machine.
