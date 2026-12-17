#define AppName "FPARL"
#define AppVersion "0.1.0"
#define AppPublisher "FPARL"
#define AppExeName "FPARL.exe"

[Setup]
AppId={{2760C779-8057-45C7-A1B1-12826B3D6F64}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\FPARL
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
OutputDir=..\dist
OutputBaseFilename=FPARL-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\{#AppExeName}
PrivilegesRequired=admin
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "..\dist\FPARL.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\assets\fonts\DEJAVU-LICENSE.txt"; DestDir: "{app}\licenses"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\FPARL"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\FPARL"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "Launch FPARL"; Flags: postinstall nowait skipifsilent

[Code]
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  SavePath: String;
begin
  if CurUninstallStep = usUninstall then begin
    SavePath := ExpandConstant('{userappdata}\Godot\app_userdata\FPARL');
    if DirExists(SavePath) and
       (MsgBox('Remove FPARL saved runs and local data too?' + #13#10 + #13#10 +
               'Choose No to keep your save data.', mbConfirmation, MB_YESNO) = IDYES) then
      DelTree(SavePath, True, True, True);
  end;
end;
