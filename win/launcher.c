/* Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
   "KJT Bible Corner.exe": starts the app inside this very program, so that Windows knows it by its own name and icon. */
#define UNICODE
#define _UNICODE
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define N 4096
static void set(const wchar_t *k, const wchar_t *v) { SetEnvironmentVariableW(k, v); _wputenv_s(k, v ? v : L""); }
int WINAPI wWinMain(HINSTANCE h, HINSTANCE p, LPWSTR cmd, int show) {
    static wchar_t me[N], dir[N], rt[N], bin[N], lib[N], start[N], path[N * 9], old[N * 8];
    wchar_t *w = wcsstr(cmd, L"--wait="); HMODULE py; int (*run)(int, wchar_t **); wchar_t *av[3];
    (void) h; (void) p; (void) show;
    if (w) { HANDLE o = OpenProcess(SYNCHRONIZE, FALSE, (DWORD) _wtoi(w + 7)); if (o) { WaitForSingleObject(o, 20000); CloseHandle(o); } }
    CreateMutexW(NULL, FALSE, L"KJTBibleCorner"); set(L"KJT_SECOND", GetLastError() == ERROR_ALREADY_EXISTS ? L"1" : NULL);
    GetModuleFileNameW(NULL, me, N); wcscpy(dir, me); *wcsrchr(dir, L'\\') = 0;
    swprintf(rt, N, L"%ls\\runtime", dir); swprintf(bin, N, L"%ls\\bin", rt); swprintf(start, N, L"%ls\\app\\start.py", dir);
    swprintf(lib, N, L"%ls\\" PYDLL, bin);
    GetEnvironmentVariableW(L"SystemRoot", old, N); swprintf(path, N * 9, L"%ls;%ls\\System32;%ls;%ls\\System32\\Wbem", bin, old, old, old);
    set(L"PATH", path); set(L"PYTHONPATH", NULL); set(L"PYTHONSTARTUP", NULL); set(L"PYTHONINSPECT", NULL);
    set(L"PYTHONHOME", rt); set(L"PYTHONNOUSERSITE", L"1"); set(L"PYTHONDONTWRITEBYTECODE", L"1"); set(L"PYTHONUTF8", L"1");
    set(L"KJT_RUNTIME", rt); set(L"KJT_BUNDLE", dir); SetDllDirectoryW(bin);
    SetErrorMode(SEM_FAILCRITICALERRORS);
    py = LoadLibraryExW(lib, NULL, LOAD_WITH_ALTERED_SEARCH_PATH);
    run = py ? (int (*)(int, wchar_t **)) (void *) GetProcAddress(py, "Py_Main") : NULL;
    if (!run) { MessageBoxW(NULL, L"A part of the app is missing. Please install KJT Bible Corner again from knowingjesus.today/apps", L"KJT Bible Corner", MB_ICONERROR); return 1; }
    av[0] = me; av[1] = start; av[2] = NULL;
    return run(2, av);
}
