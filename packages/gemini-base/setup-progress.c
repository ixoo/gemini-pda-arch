// SPDX-License-Identifier: MIT
// The page with a bar that the first start shows while finish-root installs the packages. It
// draws on the framebuffer, as nothing else is there yet.
// usage: setup-progress PAGE <PERCENTAGES
// Standard input has one number from 0 to 100 a line. After 100 the page stays, so the boot's
// messages don't show, until the next program resets the console. At an end without 100 the
// console's text comes back. Exits 1, and changes nothing, on a framebuffer it doesn't know.
#include <fcntl.h>
#include <linux/fb.h>
#include <linux/kd.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <unistd.h>

enum { WIDTH = 1080, HEIGHT = 2160 };		// of the panel, which is used turned

static uint32_t *screen;
static size_t stride;

// A rounded bar along the turned screen's width, in its pixels.
static void bar(int length, uint32_t colour)
{
	const int left = 796, top = 531, thick = 18, r = thick / 2;
	int x, y;

	for (x = 0; x < length; x++)
		for (y = 0; y < thick; y++) {
			int dx = x < r ? r - x : x >= length - r ? x - (length - r - 1) : 0;
			int dy = y < r ? r - y : y - r + 1;

			if (dx * dx + dy * dy <= r * r + r)
				screen[(HEIGHT - 1 - left - x) * stride + top + y] = colour;
		}
}

int main(int argc, char **argv)
{
	struct fb_var_screeninfo var;
	struct fb_fix_screeninfo fix;
	int console = open("/dev/tty1", O_RDWR | O_NOCTTY | O_CLOEXEC);
	int fb = open("/dev/fb0", O_RDWR | O_CLOEXEC);
	FILE *page = argc == 2 ? fopen(argv[1], "r") : NULL;
	char line[16];
	int percent = 0, y;

	if (console < 0 || fb < 0 || !page || ioctl(fb, FBIOGET_VSCREENINFO, &var) || ioctl(fb, FBIOGET_FSCREENINFO, &fix))
		return 1;
	if (var.xres != WIDTH || var.yres != HEIGHT || var.bits_per_pixel != 32 || var.red.offset != 16 || var.yoffset)
		return 1;
	stride = fix.line_length / 4;
	screen = mmap(NULL, (size_t)fix.line_length * HEIGHT, PROT_READ | PROT_WRITE, MAP_SHARED, fb, 0);
	if (screen == MAP_FAILED || ioctl(console, KDSETMODE, KD_GRAPHICS))
		return 1;
	for (y = 0; y < HEIGHT; y++)
		if (fread(screen + y * stride, 4, WIDTH, page) != WIDTH)
			break;
	bar(1310, 0xff2b2e35);
	while (percent < 100 && fgets(line, sizeof(line), stdin)) {
		int now = atoi(line);

		if (now <= percent || now > 100)
			continue;
		percent = now;
		bar(18 + (1310 - 18) * percent / 100, 0xff9fc3f5);
	}
	if (percent < 100)
		ioctl(console, KDSETMODE, KD_TEXT);
	return 0;
}
