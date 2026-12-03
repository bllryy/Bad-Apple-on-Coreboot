with import <nixpkgs> { };

mkShell {
  packages = [
    coreboot-toolchain.i386

    gnumake
    gcc
    flex
    bison
    ncurses
    pkg-config
    openssl
    zlib
    m4
    git
    which

    coreboot-utils
    flashrom

    qemu

    ffmpeg

    python3
    python3Packages.pillow
    python3Packages.numpy
  ];

  shellHook = ''
    export XGCCPATH="${coreboot-toolchain.i386}/bin/"
  '';
}
