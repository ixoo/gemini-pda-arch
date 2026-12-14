// SPDX-License-Identifier: MIT
// Draws the page that setup-progress shows, at build time: 1080x2160 pixels of XRGB, turned
// as the panel is, on standard output. It looks like setup.qml's pages, and has their sizes.
#include <pango/pangocairo.h>
#include <stdint.h>
#include <stdio.h>

static void text(cairo_t *cr, const char *font, double grey, double y, const char *words)
{
	PangoLayout *layout = pango_cairo_create_layout(cr);
	PangoFontDescription *description = pango_font_description_from_string(font);

	pango_layout_set_font_description(layout, description);
	pango_layout_set_width(layout, 274 * PANGO_SCALE);
	pango_layout_set_spacing(layout, 4 * PANGO_SCALE);
	pango_layout_set_text(layout, words, -1);
	cairo_set_source_rgb(cr, grey, grey, grey + 0.03);
	cairo_move_to(cr, 28, y);
	pango_cairo_show_layout(cr, layout);
	pango_font_description_free(description);
	g_object_unref(layout);
}

int main(void)
{
	cairo_surface_t *surface = cairo_image_surface_create(CAIRO_FORMAT_RGB24, 2160, 1080);
	cairo_t *cr = cairo_create(surface);
	const unsigned char *pixels;
	int x, y, stride;

	cairo_scale(cr, 2.25, 2.25);
	cairo_set_source_rgb(cr, 0x15 / 255., 0x17 / 255., 0x1c / 255.);
	cairo_paint(cr);
	cairo_set_source_rgb(cr, 0x1c / 255., 0x1f / 255., 0x26 / 255.);
	cairo_rectangle(cr, 0, 0, 330, 480);
	cairo_fill(cr);
	// An arrow into a tray.
	cairo_set_source_rgb(cr, 0x9f / 255., 0xc3 / 255., 0xf5 / 255.);
	cairo_set_line_width(cr, 3.2);
	cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND);
	cairo_set_line_join(cr, CAIRO_LINE_JOIN_ROUND);
	cairo_move_to(cr, 48, 33); cairo_line_to(cr, 48, 53);
	cairo_move_to(cr, 40, 45); cairo_line_to(cr, 48, 53); cairo_line_to(cr, 56, 45);
	cairo_move_to(cr, 34, 54); cairo_line_to(cr, 34, 63); cairo_line_to(cr, 62, 63); cairo_line_to(cr, 62, 54);
	cairo_stroke(cr);
	text(cr, "DejaVu Sans Bold 28px", 0.93, 90, "Getting ready");
	text(cr, "DejaVu Sans 16px", 0.71, 134, "Installing your system. This takes a few minutes and happens only once.\n\nKeep the charger connected.");
	if (cairo_status(cr) != CAIRO_STATUS_SUCCESS)
		return 1;
	cairo_surface_flush(surface);
	pixels = cairo_image_surface_get_data(surface);
	stride = cairo_image_surface_get_stride(surface);
	for (y = 0; y < 2160; y++)
		for (x = 0; x < 1080; x++) {
			// Opaque, for a display that looks at the fourth byte.
			uint32_t pixel = *(const uint32_t *)(pixels + x * stride + (2159 - y) * 4) | 0xff000000;

			fwrite(&pixel, sizeof(pixel), 1, stdout);
		}
	return fflush(stdout) != 0;
}
