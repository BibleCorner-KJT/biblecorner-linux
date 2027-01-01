; Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
; The installer: for this user only (no administrator), in the user's own folder; takes the old version's place.
[Setup]
AppId={{6B1D9E0C-7C0A-4F52-9B60-4B4A54424331}
AppName=KJT Bible Corner
AppVersion={#APPVER}
AppVerName=KJT Bible Corner {#APPVER}
AppPublisher=The KJT team, Knowing Jesus Today
AppPublisherURL=https://knowingjesus.today/apps/
VersionInfoVersion={#APPVER}
DefaultDirName={localappdata}\Programs\KJT Bible Corner
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
DisableWelcomePage=no
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
OutputDir={#OUT}
OutputBaseFilename=KJT-Bible-Corner-{#APPVER}-windows-setup
SetupIconFile={#OUT}\app.ico
UninstallDisplayIcon={app}\KJT Bible Corner.exe
UninstallDisplayName=KJT Bible Corner
#ifdef FAST
Compression=lzma2/fast
#else
Compression=lzma2/max
#endif
SolidCompression=yes
LZMANumBlockThreads=4
WizardStyle=modern
ShowLanguageDialog=no
CloseApplications=no
[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
#if FileExists(CompilerPath + "\Languages\Arabic.isl")
Name: "ar"; MessagesFile: "compiler:Languages\Arabic.isl"
#endif
#if FileExists(CompilerPath + "\Languages\Spanish.isl")
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"
#endif
#if FileExists(CompilerPath + "\Languages\French.isl")
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
#endif
#if FileExists(CompilerPath + "\Languages\Russian.isl")
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"
#endif
#if FileExists(CompilerPath + "\Languages\German.isl")
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
#endif
#if FileExists(CompilerPath + "\Languages\BrazilianPortuguese.isl")
Name: "pt"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"
#endif
#if FileExists(CompilerPath + "\Languages\Dutch.isl")
Name: "nl"; MessagesFile: "compiler:Languages\Dutch.isl"
#endif
#if FileExists(CompilerPath + "\Languages\Polish.isl")
Name: "pl"; MessagesFile: "compiler:Languages\Polish.isl"
#endif
#if FileExists(CompilerPath + "\Languages\Swedish.isl")
Name: "sv"; MessagesFile: "compiler:Languages\Swedish.isl"
#endif
#if FileExists(CompilerPath + "\Languages\Ukrainian.isl")
Name: "uk"; MessagesFile: "compiler:Languages\Ukrainian.isl"
#endif
#if FileExists(CompilerPath + "\Languages\Turkish.isl")
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"
#endif
[Tasks]
Name: desktopicon; Description: "{cm:CreateDesktopIcon}"
[InstallDelete]
Type: filesandordirs; Name: "{app}\app"
Type: filesandordirs; Name: "{app}\runtime"
[Files]
Source: "{#SRC}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion
[Icons]
Name: "{autoprograms}\KJT Bible Corner"; Filename: "{app}\KJT Bible Corner.exe"; AppUserModelID: "today.knowingjesus.KJT"
Name: "{autodesktop}\KJT Bible Corner"; Filename: "{app}\KJT Bible Corner.exe"; AppUserModelID: "today.knowingjesus.KJT"; Tasks: desktopicon
[Run]
Filename: "{app}\KJT Bible Corner.exe"; Description: "{cm:LaunchProgram,KJT Bible Corner}"; Flags: nowait postinstall skipifsilent
Filename: "{app}\KJT Bible Corner.exe"; Flags: nowait; Check: Reopen
[UninstallDelete]
Type: filesandordirs; Name: "{app}\app"
Type: filesandordirs; Name: "{app}\runtime"
[Code]
function Reopen: Boolean;
begin
  Result := WizardSilent and (ExpandConstant('{param:REOPEN|0}') = '1');
end;
function InitializeSetup: Boolean;
var I: Integer;
begin
  { the app closes first: an update waits for it, a person is asked }
  I := 0;
  while CheckForMutexes('KJTBibleCorner') and WizardSilent and (I < 240) do begin Sleep(250); I := I + 1; end;
  Result := True;
  while Result and CheckForMutexes('KJTBibleCorner') do
    Result := (not WizardSilent) and (MsgBox('Please close KJT Bible Corner first.', mbInformation, MB_RETRYCANCEL) = IDRETRY);
end;
