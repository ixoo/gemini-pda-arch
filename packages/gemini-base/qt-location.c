// SPDX-License-Identifier: MIT
/*
 * Gives web pages a location in qutebrowser. QtWebEngine (6.140.0) never sets the positioning
 * methods it prefers, so Qt's GeoClue plugin (6.12.1) asks GeoClue for accuracy "none", and
 * GeoClue never answers. This sets them on each source as it is created.
 *
 * Preloaded by the qutebrowser wrapper beside this file. The two functions stand in for Qt's
 * own, under their C++ symbol names.
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stddef.h>

#define SOURCE "_ZN22QGeoPositionInfoSource"
#define ALL_METHODS 0xffffffffu

static void *qt(const char *name)
{
	/* PyQt loads the library privately, so RTLD_NEXT would not find it. */
	void *lib = dlopen("libQt6Positioning.so.6", RTLD_LAZY | RTLD_NOLOAD);

	return lib ? dlsym(lib, name) : NULL;
}

static void *prefer_all(void *source)
{
	void (*set)(void *, unsigned int) =
		qt(SOURCE "30setPreferredPositioningMethodsE6QFlagsINS_17PositioningMethodEE");

	if (source && set)
		set(source, ALL_METHODS);
	return source;
}

/* QGeoPositionInfoSource::createDefaultSource(QObject *) */
void *_ZN22QGeoPositionInfoSource19createDefaultSourceEP7QObject(void *parent)
{
	void *(*real)(void *) = qt(SOURCE "19createDefaultSourceEP7QObject");

	return real ? prefer_all(real(parent)) : NULL;
}

/* QGeoPositionInfoSource::createSource(const QString &, QObject *) */
void *_ZN22QGeoPositionInfoSource12createSourceERK7QStringP7QObject(const void *name, void *parent)
{
	void *(*real)(const void *, void *) = qt(SOURCE "12createSourceERK7QStringP7QObject");

	return real ? prefer_all(real(name, parent)) : NULL;
}
