; OMNICheck_DB_Installer.iss  — simple sequential run with your exact layout

[Setup]
AppName=OMNICheck DB Runner
AppVersion=1.0.0
DefaultDirName={pf}\OMNICheck_DB
DisableDirPage=yes
DisableProgramGroupPage=yes
OutputDir=My Installer
OutputBaseFilename=OMNICheck_DB_Runner
Compression=lzma2
SolidCompression=yes
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64
Uninstallable=no
CloseApplications=force

[Files]
; Root files (from your screenshot)
Source: "PostgreSQL_Installer_FIXED.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "BackupScript.bat";                DestDir: "{app}"; Flags: ignoreversion
Source: "postgresql-17.5-3-windows-x64.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "psqlodbc-setup.exe";                DestDir: "{app}"; Flags: ignoreversion

; Support folder (recurses into assets/ and includes your .backup files)
Source: "Support-files\*"; DestDir: "{app}\Support-files"; Flags: recursesubdirs createallsubdirs ignoreversion

[Run]
; Run the two batches back-to-back from {app}
Filename: "{cmd}"; Parameters: "/c ""{app}\PostgreSQL_Installer_FIXED.bat"""; WorkingDir: "{app}"; Flags: waituntilterminated; StatusMsg: "Running PostgreSQL_Installer_FIXED.bat..."
Filename: "{cmd}"; Parameters: "/c ""{app}\BackupScript.bat""";                WorkingDir: "{app}"; Flags: waituntilterminated; StatusMsg: "Running BackupScript.bat..."
