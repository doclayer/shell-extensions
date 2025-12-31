; Doclayer Shell Extension Installer
; Inno Setup Script
; https://jrsoftware.org/isinfo.php

#define MyAppName "Doclayer"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "Doclayer"
#define MyAppURL "https://doclayer.ai"

[Setup]
AppId={{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
OutputBaseFilename=DoclayerSetup-{#MyAppVersion}
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Files]
; Shell Extension DLL
Source: "..\DoclayerShellExtension\bin\Release\net8.0-windows\DoclayerShellExtension.dll"; DestDir: "{app}"; Flags: ignoreversion regserver
Source: "..\DoclayerShellExtension\bin\Release\net8.0-windows\DoclayerShellExtension.comhost.dll"; DestDir: "{app}"; Flags: ignoreversion

; Dependencies
Source: "..\DoclayerShellExtension\bin\Release\net8.0-windows\Microsoft.Data.Sqlite.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\DoclayerShellExtension\bin\Release\net8.0-windows\SQLitePCLRaw.*.dll"; DestDir: "{app}"; Flags: ignoreversion

; Icons
Source: "..\Assets\doclayer-icon.ico"; DestDir: "{localappdata}\Doclayer\icons"; Flags: ignoreversion
Source: "..\Assets\badge-processing.ico"; DestDir: "{localappdata}\Doclayer\icons"; Flags: ignoreversion
Source: "..\Assets\badge-completed.ico"; DestDir: "{localappdata}\Doclayer\icons"; Flags: ignoreversion
Source: "..\Assets\badge-failed.ico"; DestDir: "{localappdata}\Doclayer\icons"; Flags: ignoreversion

[Registry]
; Context Menu Handler registration
Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\Shell Extensions\Approved"; ValueType: string; ValueName: "{{8A7C5E3D-9B4F-4A2E-B1C6-D5E8F9A0B3C2}"; ValueData: "Doclayer Context Menu"; Flags: uninsdeletevalue

; Register for all files
Root: HKCR; Subkey: "*\shellex\ContextMenuHandlers\Doclayer"; ValueType: string; ValueData: "{{8A7C5E3D-9B4F-4A2E-B1C6-D5E8F9A0B3C2}"; Flags: uninsdeletekey

; Register for directories
Root: HKCR; Subkey: "Directory\shellex\ContextMenuHandlers\Doclayer"; ValueType: string; ValueData: "{{8A7C5E3D-9B4F-4A2E-B1C6-D5E8F9A0B3C2}"; Flags: uninsdeletekey

; Icon Overlay Handlers - Note: Prefix with space to get priority (alphabetical order)
Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\Explorer\ShellIconOverlayIdentifiers\ DoclayerProcessing"; ValueType: string; ValueData: "{{7B8C4D5E-6A9F-4C3B-A2D1-E8F7C6B5A4D3}"; Flags: uninsdeletekey
Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\Explorer\ShellIconOverlayIdentifiers\ DoclayerCompleted"; ValueType: string; ValueData: "{{9C1D2E3F-7B8A-4D5C-B6E7-F8A9C0D1E2F3}"; Flags: uninsdeletekey
Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\Explorer\ShellIconOverlayIdentifiers\ DoclayerFailed"; ValueType: string; ValueData: "{{A2B3C4D5-8E9F-4A5B-C6D7-E8F9A0B1C2D3}"; Flags: uninsdeletekey

[Run]
; Restart Explorer to load shell extension
Filename: "{cmd}"; Parameters: "/c taskkill /f /im explorer.exe & start explorer.exe"; Flags: runhidden; StatusMsg: "Restarting Explorer..."

[UninstallRun]
; Restart Explorer on uninstall
Filename: "{cmd}"; Parameters: "/c taskkill /f /im explorer.exe & start explorer.exe"; Flags: runhidden

[Code]
// Custom code for installation

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
  begin
    // Create Doclayer directory in LocalAppData
    ForceDirectories(ExpandConstant('{localappdata}\Doclayer'));
    ForceDirectories(ExpandConstant('{localappdata}\Doclayer\icons'));
  end;
end;
