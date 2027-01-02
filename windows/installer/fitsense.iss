; FitSense Windows x64 Installer (Inno Setup 6)
; Build locally on Windows after `flutter build windows --release`:
;   iscc windows\installer\fitsense.iss
;
; Override defaults from CI:
;   iscc /DAppVersion=2.0.0 /DOutputBaseFilename=fitsense-v2.0.0-windows-x64-setup windows\installer\fitsense.iss

#ifndef AppName
  #define AppName "FitSense"
#endif
#ifndef AppVersion
  #define AppVersion "2.0.0"
#endif
#ifndef AppVersionInfo
  #define AppVersionInfo AppVersion + ".0"
#endif
#ifndef AppPublisher
  #define AppPublisher "Anugerah Ahmad Fachrurochim"
#endif
#ifndef AppURL
  #define AppURL "https://github.com/anugerahahmadfachrurochim/mobilefitsense"
#endif
#ifndef AppExeName
  #define AppExeName "FitSense.exe"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\build\windows\x64\runner\Release"
#endif
#ifndef OutputDir
  #define OutputDir "..\..\dist"
#endif
#ifndef OutputBaseFilename
  #define OutputBaseFilename "fitsense-v" + AppVersion + "-windows-x64-setup"
#endif

[Setup]
; Fixed AppId so future upgrades replace the previous installation cleanly.
AppId={{8D7B2B5C-4F1E-4A9A-9D3E-6C1F2A8B7E41}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
AppPublisherURL={#AppURL}
AppSupportURL={#AppURL}/issues
AppUpdatesURL={#AppURL}/releases
VersionInfoVersion={#AppVersionInfo}
VersionInfoCompany={#AppPublisher}
VersionInfoDescription={#AppName} Setup
VersionInfoProductName={#AppName}
VersionInfoProductVersion={#AppVersion}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
AllowNoIcons=yes
LicenseFile=..\..\LICENSE
OutputDir={#OutputDir}
OutputBaseFilename={#OutputBaseFilename}
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExeName}
UninstallDisplayName={#AppName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{group}\{cm:UninstallProgram,{#AppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(AppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
