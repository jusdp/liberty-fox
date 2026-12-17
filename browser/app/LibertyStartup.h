// SPDX-License-Identifier: MPL-2.0
#ifndef LibertyStartup_h
#define LibertyStartup_h

#include <shellapi.h>
#include <shlobj.h>
#include <string>

namespace liberty {
using Path = std::wstring;

static bool MakeDir(const Path& path) {
  int rv = SHCreateDirectoryExW(nullptr, path.c_str(), nullptr);
  return rv == ERROR_SUCCESS || rv == ERROR_ALREADY_EXISTS;
}

static bool SaveMode(const Path& root, const char* mode) {
  HANDLE file = CreateFileW((root + L"\\mode.txt").c_str(), GENERIC_WRITE,
                            0, nullptr, CREATE_NEW, FILE_ATTRIBUTE_NORMAL, nullptr);
  if (file == INVALID_HANDLE_VALUE) return false;
  DWORD count = 0;
  bool ok = WriteFile(file, mode, 8, &count, nullptr) && count == 8;
  CloseHandle(file);
  return ok;
}

static bool Install(const Path& app, const Path& dest) {
  if (!MakeDir(dest)) return false;
  Path target = dest + L"\\app";
  if (GetFileAttributesW(target.c_str()) != INVALID_FILE_ATTRIBUTES) return false;
  Path from = app;
  from.push_back(0);
  Path to = dest;
  to.push_back(0);
  SHFILEOPSTRUCTW op{};
  op.wFunc = FO_COPY;
  op.pFrom = from.c_str();
  op.pTo = to.c_str();
  op.fFlags = FOF_NOCONFIRMATION | FOF_NOCONFIRMMKDIR | FOF_NOERRORUI;
  if (SHFileOperationW(&op) || op.fAnyOperationsAborted ||
      !SaveMode(dest, "standard")) return false;
  Path exe = target + L"\\firefox.exe";
  wchar_t programs[MAX_PATH];
  if (SUCCEEDED(SHGetFolderPathW(nullptr, CSIDL_PROGRAMS, nullptr, 0, programs))) {
    IShellLinkW* link = nullptr;
    if (SUCCEEDED(CoCreateInstance(CLSID_ShellLink, nullptr, CLSCTX_INPROC_SERVER,
                                   IID_IShellLinkW, (void**)&link))) {
      IPersistFile* file = nullptr;
      if (SUCCEEDED(link->SetPath(exe.c_str())) &&
          SUCCEEDED(link->QueryInterface(IID_IPersistFile, (void**)&file))) {
        file->Save((Path(programs) + L"\\Liberty Fox.lnk").c_str(), TRUE);
        file->Release();
      }
      link->Release();
    }
  }
  STARTUPINFOW si{};
  si.cb = sizeof(si);
  PROCESS_INFORMATION pi{};
  if (!CreateProcessW(exe.c_str(), nullptr, nullptr, nullptr, FALSE, 0,
                      nullptr, target.c_str(), &si, &pi)) return false;
  CloseHandle(pi.hThread);
  CloseHandle(pi.hProcess);
  return true;
}

// 1 continues startup, 0 exits normally, -1 reports an error.
static int Prepare() {
  wchar_t buffer[MAX_PATH];
  DWORD size = GetModuleFileNameW(nullptr, buffer, MAX_PATH);
  if (!size || size >= MAX_PATH) return -1;
  Path app(buffer);
  app.resize(app.find_last_of(L'\\'));
  if (GetFileAttributesW((app + L"\\liberty.ini").c_str()) ==
      INVALID_FILE_ATTRIBUTES) return 1;
  Path root = app.substr(0, app.find_last_of(L'\\'));
  Path marker = root + L"\\mode.txt";
  if (FAILED(SHGetFolderPathW(nullptr, CSIDL_LOCAL_APPDATA, nullptr, 0, buffer)))
    return -1;
  Path local(buffer);
  char mode[10]{};
  HANDLE file = CreateFileW(marker.c_str(), GENERIC_READ, FILE_SHARE_READ,
                            nullptr, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
  bool portable;
  if (file == INVALID_HANDLE_VALUE) {
    if (GetLastError() != ERROR_FILE_NOT_FOUND) return -1;
    int choice = MessageBoxW(nullptr,
        L"Liberty Fox peut contacter Mozilla et des services tiers au démarrage.\n"
        L"Consultez PRIVACY.md avant de choisir. Annuler quitte sans installation.\n\n"
        L"Oui : mode portable, profil dans le dossier Data.\n"
        L"Non : installation standard pour ce compte Windows.\n"
        L"Annuler : quitter.", L"Liberty Fox",
        MB_YESNOCANCEL | MB_ICONQUESTION | MB_DEFBUTTON3);
    if (choice == IDNO)
      return Install(app, local + L"\\Programs\\LibertyFox") ? 0 : -1;
    if (choice != IDYES) return 0;
    if (!MakeDir(root + L"\\Data\\Profile") || !SaveMode(root, "portable"))
      return -1;
    portable = true;
  } else {
    DWORD count = 0;
    bool ok = ReadFile(file, mode, 9, &count, nullptr) && count == 8;
    CloseHandle(file);
    if (!ok || (strcmp(mode, "portable") && strcmp(mode, "standard"))) return -1;
    portable = !strcmp(mode, "portable");
  }
  Path profile = (portable ? root + L"\\Data" : local + L"\\LibertyFox") + L"\\Profile";
  if (portable) {
    Path data = root + L"\\Data";
    if (_wputenv_s(L"MOZ_APP_DATA", data.c_str()) ||
        _wputenv_s(L"MOZ_LOCAL_APP_DATA", data.c_str())) return -1;
  }
  if (!MakeDir(profile) || _wputenv_s(L"XRE_PROFILE_PATH", profile.c_str()) ||
      _wputenv_s(L"XRE_PROFILE_LOCAL_PATH", profile.c_str())) return -1;
  return 1;
}
}  // namespace liberty
#endif
