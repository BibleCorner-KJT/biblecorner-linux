/* Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
   KJT Bible Corner.app/Contents/MacOS/KJT Bible Corner: starts the app inside this very program, so that macOS knows it
   by its own name and icon. One program for both kinds of Mac; each part takes the runtime of its own kind. */
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef __arm64__
#define ARCH "arm64"
#else
#define ARCH "x86_64"
#endif
int main(int argc, char **argv) {
    char raw[PATH_MAX], exe[PATH_MAX], res[PATH_MAX + 32], app[PATH_MAX], home[PATH_MAX + 64], lib[PATH_MAX + 128], start[PATH_MAX + 64];
    uint32_t n = sizeof raw;
    if (_NSGetExecutablePath(raw, &n) || !realpath(raw, exe)) return 1;
    strcpy(res, exe);
    *strrchr(res, '/') = 0;              /* Contents/MacOS */
    *strrchr(res, '/') = 0;              /* Contents */
    strcpy(app, res); *strrchr(app, '/') = 0; setenv("KJT_BUNDLE", app, 1);
    strcat(res, "/Resources");
    snprintf(home, sizeof home, "%s/runtime-" ARCH, res);
    snprintf(lib, sizeof lib, "%s/lib/libpython" PYVER ".dylib", home);
    snprintf(start, sizeof start, "%s/app/start.py", res);
    unsetenv("PYTHONPATH"); unsetenv("PYTHONSTARTUP"); unsetenv("PYTHONINSPECT");
    setenv("PYTHONHOME", home, 1); setenv("PYTHONNOUSERSITE", "1", 1); setenv("PYTHONDONTWRITEBYTECODE", "1", 1); setenv("PYTHONUTF8", "1", 1);
    setenv("KJT_RUNTIME", home, 1);
    void *h = dlopen(lib, RTLD_NOW | RTLD_GLOBAL);
    if (!h) { fprintf(stderr, "%s\n", dlerror()); return 1; }
    int (*run)(int, char **) = (int (*)(int, char **)) dlsym(h, "Py_BytesMain");
    if (!run) return 1;
    char *av[3] = { argv[0], start, NULL };
    (void) argc;
    return run(2, av);
}
