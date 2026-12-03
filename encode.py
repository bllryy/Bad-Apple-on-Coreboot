#!/usr/bin/env python3
import argparse, os, subprocess, sys, tempfile, struct
from PIL import Image

def varint(n, out):
    while True:
        b = n & 0x7f
        n >>= 7
        if n:
            out.append(b | 0x80)
        else:
            out.append(b)
            return

def rle_frame(bits):
    out = bytearray()
    cur = 0
    run = 0
    for b in bits:
        if b == cur:
            run += 1
        else:
            varint(run, out)
            cur = b
            run = 1
    varint(run, out)
    return out

def extract(video, w, h, fps, tmp):
    subprocess.run(
        ["ffmpeg", "-y", "-i", video, "-vf",
         f"fps={fps},scale={w}:{h}:flags=bilinear,format=gray",
         os.path.join(tmp, "f%06d.png")],
        check=True)
    return sorted(f for f in os.listdir(tmp) if f.endswith(".png"))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("video")
    ap.add_argument("-o", "--out", default="badapple.bin")
    ap.add_argument("-W", "--width", type=int, default=128)
    ap.add_argument("-H", "--height", type=int, default=96)
    ap.add_argument("-f", "--fps", type=int, default=10)
    ap.add_argument("-t", "--threshold", type=int, default=128)
    a = ap.parse_args()

    with tempfile.TemporaryDirectory() as tmp:
        files = extract(a.video, a.width, a.height, a.fps, tmp)
        frames = bytearray()
        for fn in files:
            img = Image.open(os.path.join(tmp, fn)).convert("L")
            px = img.load()
            bits = bytearray(a.width * a.height)
            i = 0
            for y in range(a.height):
                for x in range(a.width):
                    bits[i] = 1 if px[x, y] >= a.threshold else 0
                    i += 1
            enc = rle_frame(bits)
            frames += struct.pack("<I", len(enc))
            frames += enc

        with open(a.out, "wb") as fh:
            fh.write(b"BAPL")
            fh.write(struct.pack("<HHHH", a.width, a.height, a.fps, 0))
            fh.write(struct.pack("<I", len(files)))
            fh.write(frames)

    sz = os.path.getsize(a.out)
    print(f"{a.out}: {len(files)} frames, {sz} bytes ({sz/1024/1024:.2f} MiB)")

if __name__ == "__main__":
    main()
