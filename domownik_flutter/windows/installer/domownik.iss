; Installer of the Windows app (Inno Setup 6), built by .github/workflows/deploy_desktop.yaml:
;   ISCC /DAppVersion=0.24.0 /DSourceDir=<folder with domownik.exe> /DOutputDir=<folder> domownik.iss
; WinSparkle runs the same file with /SILENT to update the app (scripts/windows_appcast.sh).

[Setup]
; Identifies the app between versions. Never change it.
AppId={{D8CB1A32-7432-43B8-929F-850562F6449B}
AppName=Domownik
AppVersion={#AppVersion}
AppPublisher=kowalinski.dev
; For this person only, so neither installing nor updating asks for an administrator.
PrivilegesRequired=lowest
DefaultDirName={autopf}\Domownik
DisableDirPage=yes
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; An update waits for no one: whatever is left of the running app is closed, and [Run] opens the new version.
CloseApplications=force
RestartApplications=no
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\domownik.exe
OutputDir={#OutputDir}
OutputBaseFilename=Domownik-Setup-{#AppVersion}
WizardStyle=modern
Compression=lzma2
SolidCompression=yes

[Languages]
Name: "pl"; MessagesFile: "compiler:Languages\Polish.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[InstallDelete]
; Assets the new version no longer has.
Type: filesandordirs; Name: "{app}\data"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Domownik"; Filename: "{app}\domownik.exe"

[Registry]
; Look for updates without asking first. The path is company and product name from runner/Runner.rc.
Root: HKCU; Subkey: "Software\kowalinski.dev\domownik\WinSparkle"; ValueType: string; ValueName: "CheckForUpdates"; ValueData: "1"; Flags: createvalueifdoesntexist uninsdeletekey

[Run]
; No `skipifsilent`: after an update the app comes back by itself.
Filename: "{app}\domownik.exe"; Description: "{cm:LaunchProgram,Domownik}"; Flags: nowait postinstall
