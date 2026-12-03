#include <libpayload.h>
#include <cbfs.h>

static u32 rdv(const u8 **p)
{
	u32 v = 0;
	int s = 0;
	for (;;) {
		u8 b = *(*p)++;
		v |= (u32)(b & 0x7f) << s;
		if (!(b & 0x80))
			return v;
		s += 7;
	}
}

int main(void)
{
	struct cb_framebuffer *fb = &lib_sysinfo.framebuffer;
	if (!fb || !fb->physical_address) {
		printf("no linear framebuffer\n");
		halt();
	}

	volatile u8 *base = (volatile u8 *)(uintptr_t)fb->physical_address;
	u32 bpl = fb->bytes_per_line;
	u32 bpp = fb->bits_per_pixel;
	u32 Bpp = bpp / 8;

	u32 white = (((1u << fb->red_mask_size) - 1) << fb->red_mask_pos) |
		    (((1u << fb->green_mask_size) - 1) << fb->green_mask_pos) |
		    (((1u << fb->blue_mask_size) - 1) << fb->blue_mask_pos);

	size_t size = 0;
	const u8 *d = cbfs_map("badapple", &size);
	if (!d || size < 16 || d[0] != 'B' || d[1] != 'A' || d[2] != 'P' || d[3] != 'L') {
		printf("badapple blob missing or bad\n");
		halt();
	}

	u32 w = d[4] | (d[5] << 8);
	u32 h = d[6] | (d[7] << 8);
	u32 fps = d[8] | (d[9] << 8);
	u32 frames = d[12] | (d[13] << 8) | (d[14] << 16) | (d[15] << 24);

	u32 ox = (fb->x_resolution > w) ? (fb->x_resolution - w) / 2 : 0;
	u32 oy = (fb->y_resolution > h) ? (fb->y_resolution - h) / 2 : 0;
	u32 delay = fps ? (1000 / fps) : 33;

	const u8 *p = d + 16;
	for (u32 f = 0; f < frames; f++) {
		u32 nb = p[0] | (p[1] << 8) | (p[2] << 16) | (p[3] << 24);
		p += 4;
		const u8 *end = p + nb;

		u32 vx = 0, vy = 0, color = 0;
		while (p < end) {
			u32 run = rdv(&p);
			u32 pix = color ? white : 0;
			while (run--) {
				if (vx < w && vy < h &&
				    ox + vx < fb->x_resolution &&
				    oy + vy < fb->y_resolution) {
					volatile u8 *q = base +
						(oy + vy) * bpl + (ox + vx) * Bpp;
					if (Bpp == 4)
						*(volatile u32 *)q = pix;
					else if (Bpp == 2)
						*(volatile u16 *)q = pix;
					else {
						q[0] = pix & 0xff;
						q[1] = (pix >> 8) & 0xff;
						q[2] = (pix >> 16) & 0xff;
					}
				}
				if (++vx == w) {
					vx = 0;
					vy++;
				}
			}
			color ^= 1;
		}
		mdelay(delay);
	}

	halt();
	return 0;
}
