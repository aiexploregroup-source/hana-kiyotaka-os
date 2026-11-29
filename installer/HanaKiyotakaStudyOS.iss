; ==========================================================================
;  Hana Kiyotaka Study OS  -  Installer + Uninstaller   (Inno Setup 6.1+)
; --------------------------------------------------------------------------
;  What is in here
;    * Fully dark, custom-drawn wizard (welcome, location, shortcuts,
;      installing, finished) with a gradient accent system
;    * Segmented, gradient progress bar with rotating study tips
;    * Dark title bar + accent caption colour on Windows 11 (DWM)
;    * Upgrade detection  (Welcome back / Update button / in-place upgrade)
;    * Step tracker in the header ("STEP 2 OF 3 - SHORTCUTS")
;    * Finish page summary card (install path + chosen shortcuts)
;    * Optional "launch at sign-in" task
;    * Bundled Inter / DM Sans / Plus Jakarta Sans typography (private load,
;      no system-wide font install) in both Setup and the uninstaller
;    * Styled uninstaller: dark progress window, farewell card, and a
;      "keep or delete my study data" choice  (silent: /PURGE removes data)
;    * Closes the running app automatically before installing / removing
;    * Optional artwork: app.ico, wizard-image.bmp and wizard-small.bmp are
;      used only if they exist next to this script - the build never breaks
;
;  Build:   ISCC.exe HanaKiyotakaStudyOS.iss
;  Silent:  HanaKiyotakaStudyOS-Setup.exe /VERYSILENT /SUPPRESSMSGBOXES
;  Remove:  unins000.exe /VERYSILENT /PURGE      (PURGE also deletes user data)
; ==========================================================================

#if Ver < 0x06010000
  #error This script needs Inno Setup 6.1 or newer.
#endif

#define MyAppName      "Hana Kiyotaka Study OS"
#define MyAppVersion   "1.0.0"
#define MyAppPublisher "Raj Kumar"
#define DataPublisher  "Hana Kiyotaka"
#define MyAppExeName   "hana_kiyotaka_study_os.exe"
#define WindowsBuild   "..\build\windows\x64\runner\Release"
#define RegKey         "Software\Hana Kiyotaka\Study OS"

; ---- optional artwork (detected at compile time) -------------------------
#if FileExists(SourcePath + "\app.ico")
  #define HasIcon
  #define ShortcutIcon "{app}\app.ico"
#else
  #define ShortcutIcon "{app}\hana_kiyotaka_study_os.exe"
#endif
#if FileExists(SourcePath + "\wizard-image.bmp")
  #define HasWizardImage
#endif
#if FileExists(SourcePath + "\wizard-small.bmp")
  #define HasWizardSmall
#endif

[Setup]
AppId={{8F2C6F1A-6B4D-4F0B-9C3A-7D5E2A1B9C44}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppCopyright=Copyright (C) 2026 {#MyAppPublisher}
VersionInfoVersion={#MyAppVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoProductName={#MyAppName}
VersionInfoDescription={#MyAppName} Setup
VersionInfoCopyright=Copyright (C) 2026 {#MyAppPublisher}
#ifdef HasIcon
SetupIconFile=app.ico
#endif
#ifdef HasWizardImage
WizardImageFile=wizard-image.bmp
#endif
#ifdef HasWizardSmall
WizardSmallImageFile=wizard-small.bmp
#endif
WizardImageStretch=no
UninstallDisplayName={#MyAppName}
UninstallDisplayIcon={#ShortcutIcon}
UninstallFilesDir={app}\uninstall
DefaultDirName={localappdata}\Programs\Hana Kiyotaka Study OS
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
DisableWelcomePage=no
DisableDirPage=no
DisableReadyPage=yes
AllowNoIcons=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
UsedUserAreasWarning=no
OutputDir=..\dist
OutputBaseFilename=HanaKiyotakaStudyOS-Setup
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
WizardSizePercent=115,110
ShowLanguageDialog=no
SetupMutex=HanaKiyotakaStudyOSSetupMutex
CloseApplications=yes
CloseApplicationsFilter=*.exe,*.dll
RestartApplications=no
UninstallRestartComputer=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Messages]
WelcomeLabel2=Choose where to install and which shortcuts to create.
FinishedHeadingLabel=Installation complete
FinishedLabel=Hana Kiyotaka Study OS is ready. Open it now or close this dialog.
WizardSelectDir=Pick a home for your workspace
SelectDirDesc=Where should Study OS live?
SelectDirLabel3=Setup will install Study OS into the folder below.
SelectDirBrowseLabel=Press Next to continue, or Browse to choose another folder.
WizardSelectTasks=Make it yours
SelectTasksDesc=Choose how you want to reach Study OS.
SelectTasksLabel2=Select the shortcuts and behaviour you want, then press Install.
WizardInstalling=Setting up your workspace
InstallingLabel=Hang tight - Setup is unpacking Study OS.
StatusExtractFiles=Unpacking your workspace...
ExitSetupTitle=Leave setup?
ExitSetupMessage=Study OS is not installed yet.%n%nExit anyway?
ConfirmUninstall=Remove %1 from this computer?%n%nYou can reinstall at any time, and you will be asked about your study data in a moment.
UninstallStatusLabel=Clearing %1 from your computer...
UninstalledAll=%1 has been removed. See you at the next study session.

[CustomMessages]
english.Tip1=Study in focused blocks of 25 to 50 minutes, then take a real break away from the screen.
english.Tip2=Write tomorrow's first task before you stop today. Starting is the hardest part.
english.Tip3=Review beats re-reading. Quiz yourself on yesterday's material before learning anything new.
english.Tip4=One clear target per session. Small wins stack into big progress.
english.Tip5=Sleep is a study tool. Memory is consolidated while you rest.
english.Farewell=Your sessions and targets are kept separate from the app, so nothing is lost unless you choose to delete it.

[Tasks]
Name: "startmenuicon"; Description: "Create a Start Menu shortcut"; GroupDescription: "Shortcuts:"
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts:"; Flags: unchecked
Name: "autostart"; Description: "Launch Study OS when I sign in to Windows"; GroupDescription: "Behaviour:"; Flags: unchecked

[Files]
Source: "{#WindowsBuild}\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#WindowsBuild}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Excludes: "*.iss,*.pdb,{#MyAppExeName}"
#ifdef HasIcon
Source: "app.ico"; DestDir: "{app}"; DestName: "app.ico"; Flags: ignoreversion
#endif

; Private UI fonts for Setup - extracted to {tmp} and loaded for this process
; only. They are never installed system-wide.
Source: "fonts\Inter-Regular.ttf"; Flags: dontcopy
Source: "fonts\Inter-Medium.ttf"; Flags: dontcopy
Source: "fonts\Inter-SemiBold.ttf"; Flags: dontcopy
Source: "fonts\Inter-Bold.ttf"; Flags: dontcopy
Source: "fonts\DMSans-Regular.ttf"; Flags: dontcopy
Source: "fonts\DMSans-Medium.ttf"; Flags: dontcopy
Source: "fonts\DMSans-Bold.ttf"; Flags: dontcopy
Source: "fonts\PlusJakartaSans-Regular.ttf"; Flags: dontcopy
Source: "fonts\PlusJakartaSans-SemiBold.ttf"; Flags: dontcopy
Source: "fonts\PlusJakartaSans-Bold.ttf"; Flags: dontcopy

; The uninstaller cannot call ExtractTemporaryFile, so keep the same private
; UI fonts beside the installed app for its dark progress window.
Source: "fonts\Inter-Regular.ttf"; DestDir: "{app}\fonts"; Flags: ignoreversion
Source: "fonts\Inter-Medium.ttf"; DestDir: "{app}\fonts"; Flags: ignoreversion
Source: "fonts\Inter-SemiBold.ttf"; DestDir: "{app}\fonts"; Flags: ignoreversion
Source: "fonts\Inter-Bold.ttf"; DestDir: "{app}\fonts"; Flags: ignoreversion
Source: "fonts\DMSans-Regular.ttf"; DestDir: "{app}\fonts"; Flags: ignoreversion
Source: "fonts\DMSans-Medium.ttf"; DestDir: "{app}\fonts"; Flags: ignoreversion
Source: "fonts\DMSans-Bold.ttf"; DestDir: "{app}\fonts"; Flags: ignoreversion
Source: "fonts\PlusJakartaSans-Regular.ttf"; DestDir: "{app}\fonts"; Flags: ignoreversion
Source: "fonts\PlusJakartaSans-SemiBold.ttf"; DestDir: "{app}\fonts"; Flags: ignoreversion
Source: "fonts\PlusJakartaSans-Bold.ttf"; DestDir: "{app}\fonts"; Flags: ignoreversion

[Icons]
Name: "{userdesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{#ShortcutIcon}"; Tasks: desktopicon
Name: "{userprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{#ShortcutIcon}"; Tasks: startmenuicon
Name: "{userprograms}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"; IconFilename: "{#ShortcutIcon}"; Tasks: startmenuicon

[Registry]
; Install record - used for upgrade detection and removed on uninstall
Root: HKCU; Subkey: "{#RegKey}"; ValueType: string; ValueName: "InstallPath"; ValueData: "{app}"; Flags: uninsdeletekey
Root: HKCU; Subkey: "{#RegKey}"; ValueType: string; ValueName: "Version"; ValueData: "{#MyAppVersion}"
; Optional launch-at-sign-in
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "{#MyAppName}"; ValueData: """{app}\{#MyAppExeName}"""; Tasks: autostart; Flags: uninsdeletevalue

[InstallDelete]
; Wipe stale bundled assets before an upgrade so old files never linger
Type: filesandordirs; Name: "{app}\data"

[UninstallRun]
; Make sure the app is not running while files are removed
Filename: "{sys}\taskkill.exe"; Parameters: "/F /IM {#MyAppExeName}"; Flags: runhidden skipifdoesntexist; RunOnceId: "StopStudyOS"

[UninstallDelete]
Type: filesandordirs; Name: "{localappdata}\{#MyAppName}\Cache"
Type: filesandordirs; Name: "{app}"

[Code]
const
  { Colours are BGR ($00BBGGRR) }
  BodyFont      = 'Inter';
  DisplayFont   = 'Plus Jakarta Sans';
  AccentFont    = 'DM Sans';
  FR_PRIVATE    = $10;
  Ink        = $00100906;   { #060910 }
  Deep       = $0020100B;   { #0B1020 }
  Surface    = $00271811;   { #111827 }
  Elevated   = $0040241B;   { #1B2440 }
  Cyan       = $00EED322;   { #22D3EE }
  Violet     = $00FA8BA7;   { #A78BFA }
  Pink       = $00B672F4;   { #F472B6 }
  Amber      = $0024BFFB;   { #FBBF24 }
  TextColor  = $00FCFAF8;   { #F8FAFC }
  MutedColor = $00B8A394;   { #94A3B8 }
  Success    = $0099D334;   { #34D399 }

var
  IsUpgrade: Boolean;
  PurgeData: Boolean;
  LastTip: Integer;
  StepLabel: TLabel;
  FinishPathText: TNewStaticText;
  FinishShortcutText: TNewStaticText;
  OpenBtn: TPanel;
  CloseBtn: TPanel;
  TrackPanel: TPanel;
  PctLabel: TLabel;
  TipBody: TNewStaticText;
  Segs: array[0..27] of TPanel;
  LoadedFontPaths: array[0..9] of String;
  LoadedFontCount: Integer;

function DwmSetWindowAttribute(hWnd: Integer; dwAttribute: Integer; var pvAttribute: Integer; cbAttribute: Integer): Integer;
external 'DwmSetWindowAttribute@dwmapi.dll stdcall delayload';
function AddFontResourceEx(const Filename: String; Flags: Integer; Reserved: Integer): Integer;
external 'AddFontResourceExW@gdi32.dll stdcall delayload';
function RemoveFontResourceEx(const Filename: String; Flags: Integer; Reserved: Integer): Boolean;
external 'RemoveFontResourceExW@gdi32.dll stdcall delayload';

{ ------------------------------------------------------------------------ }
{  Helpers                                                                  }
{ ------------------------------------------------------------------------ }

procedure CloseInstaller;
begin
  { On the finished page the native buttons are hidden, but their OnClick
    handlers still perform Inno's normal, clean shutdown. }
  WizardForm.NextButton.OnClick(WizardForm.NextButton);
end;

{ Load the bundled UI fonts privately for the lifetime of this process.
  FR_PRIVATE means no system-wide install and no administrator rights. }
procedure LoadOneFont(const Name: String);
var
  Path: String;
begin
  ExtractTemporaryFile(Name);
  Path := ExpandConstant('{tmp}\' + Name);
  if AddFontResourceEx(Path, FR_PRIVATE, 0) > 0 then
  begin
    LoadedFontPaths[LoadedFontCount] := Path;
    LoadedFontCount := LoadedFontCount + 1;
  end;
end;

procedure LoadInstallerFonts;
begin
  if LoadedFontCount > 0 then
    Exit;

  LoadOneFont('Inter-Regular.ttf');
  LoadOneFont('Inter-Medium.ttf');
  LoadOneFont('Inter-SemiBold.ttf');
  LoadOneFont('Inter-Bold.ttf');
  LoadOneFont('DMSans-Regular.ttf');
  LoadOneFont('DMSans-Medium.ttf');
  LoadOneFont('DMSans-Bold.ttf');
  LoadOneFont('PlusJakartaSans-Regular.ttf');
  LoadOneFont('PlusJakartaSans-SemiBold.ttf');
  LoadOneFont('PlusJakartaSans-Bold.ttf');
end;

{ During uninstall, ExtractTemporaryFile is not available. The uninstaller
  loads the private font copies stored beside the installed app instead. }
procedure LoadUninstallerFont(const Name: String);
var
  Path: String;
begin
  Path := ExpandConstant('{app}\fonts\' + Name);
  if FileExists(Path) then
    if AddFontResourceEx(Path, FR_PRIVATE, 0) > 0 then
    begin
      LoadedFontPaths[LoadedFontCount] := Path;
      LoadedFontCount := LoadedFontCount + 1;
    end;
end;

procedure LoadUninstallerFonts;
begin
  if LoadedFontCount > 0 then
    Exit;

  LoadUninstallerFont('Inter-Regular.ttf');
  LoadUninstallerFont('Inter-Medium.ttf');
  LoadUninstallerFont('Inter-SemiBold.ttf');
  LoadUninstallerFont('Inter-Bold.ttf');
  LoadUninstallerFont('DMSans-Regular.ttf');
  LoadUninstallerFont('DMSans-Medium.ttf');
  LoadUninstallerFont('DMSans-Bold.ttf');
  LoadUninstallerFont('PlusJakartaSans-Regular.ttf');
  LoadUninstallerFont('PlusJakartaSans-SemiBold.ttf');
  LoadUninstallerFont('PlusJakartaSans-Bold.ttf');
end;

procedure UnloadInstallerFonts;
var
  I: Integer;
begin
  for I := 0 to LoadedFontCount - 1 do
    RemoveFontResourceEx(LoadedFontPaths[I], FR_PRIVATE, 0);
  LoadedFontCount := 0;
end;

function HasSwitch(const Name: String): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to ParamCount do
    if CompareText(ParamStr(I), Name) = 0 then
    begin
      Result := True;
      Exit;
    end;
end;

{ Linear blend between two BGR colours. Pos goes 0..Total }
function Blend(C1, C2, Pos, Total: Integer): Integer;
var
  R1, G1, B1, R2, G2, B2: Integer;
begin
  if Total <= 0 then
  begin
    Result := C1;
    Exit;
  end;
  R1 := C1 and $FF;
  G1 := (C1 shr 8) and $FF;
  B1 := (C1 shr 16) and $FF;
  R2 := C2 and $FF;
  G2 := (C2 shr 8) and $FF;
  B2 := (C2 shr 16) and $FF;
  Result := (R1 + ((R2 - R1) * Pos) div Total)
         or ((G1 + ((G2 - G1) * Pos) div Total) shl 8)
         or ((B1 + ((B2 - B1) * Pos) div Total) shl 16);
end;

{ Dark title bar + Windows 11 caption / border colours. Silently ignored on
  builds that do not understand the attributes. }
procedure ThemeWindow(Handle: Integer);
var
  V: Integer;
begin
  try
    V := 1;
    DwmSetWindowAttribute(Handle, 20, V, SizeOf(V));
    DwmSetWindowAttribute(Handle, 19, V, SizeOf(V));
    V := Ink;
    DwmSetWindowAttribute(Handle, 35, V, SizeOf(V));
    V := Elevated;
    DwmSetWindowAttribute(Handle, 34, V, SizeOf(V));
    V := TextColor;
    DwmSetWindowAttribute(Handle, 36, V, SizeOf(V));
  except
  end;
end;

procedure StyleControl(C: TControl);
var
  I: Integer;
begin
  if C is TNewStaticText then
  begin
    TNewStaticText(C).Font.Name := BodyFont;
    TNewStaticText(C).Font.Color := TextColor;
  end;
  if C is TButton then
    TButton(C).Font.Name := AccentFont;
  if C is TEdit then
  begin
    TEdit(C).Color := Deep;
    TEdit(C).Font.Name := BodyFont;
    TEdit(C).Font.Color := TextColor;
  end;
  if C is TNewCheckBox then
  begin
    TNewCheckBox(C).Font.Name := BodyFont;
    TNewCheckBox(C).Font.Color := TextColor;
  end;
  if C is TNewRadioButton then
  begin
    TNewRadioButton(C).Font.Name := BodyFont;
    TNewRadioButton(C).Font.Color := TextColor;
  end;
  if C is TNewCheckListBox then
  begin
    TNewCheckListBox(C).Color := Surface;
    TNewCheckListBox(C).Font.Name := BodyFont;
    TNewCheckListBox(C).Font.Color := TextColor;
    TNewCheckListBox(C).Flat := True;
  end;
  if C is TNewNotebookPage then
    TNewNotebookPage(C).Color := Ink;
  if C is TPanel then
  begin
    TPanel(C).ParentBackground := False;
    TPanel(C).Color := Ink;
    TPanel(C).Font.Name := BodyFont;
  end;
  if C is TWinControl then
  begin
    for I := 0 to TWinControl(C).ControlCount - 1 do
      StyleControl(TWinControl(C).Controls[I]);
  end;
end;

{ Width is in raw pixels; Left / Top / Height are design units (scaled here) }
function CreateText(Parent: TWinControl; AText: String; ALeft, ATop, AWidth, AHeight, ASize: Integer; ABold: Boolean; AColor: Integer): TNewStaticText;
begin
  Result := TNewStaticText.Create(Parent);
  Result.Parent := Parent;
  Result.AutoSize := False;
  Result.WordWrap := True;
  Result.Font.Name := BodyFont;
  Result.Font.Size := ASize;
  Result.Font.Color := AColor;
  if ABold then
    Result.Font.Style := [fsBold]
  else
    Result.Font.Style := [];
  Result.Left := ScaleX(ALeft);
  Result.Top := ScaleY(ATop);
  Result.Width := AWidth;
  Result.Height := ScaleY(AHeight);
  Result.Caption := AText;
end;

function CreateDisplayText(Parent: TWinControl; AText: String; ALeft, ATop, AWidth, AHeight, ASize: Integer; ABold: Boolean; AColor: Integer): TNewStaticText;
begin
  Result := CreateText(Parent, AText, ALeft, ATop, AWidth, AHeight, ASize, ABold, AColor);
  Result.Font.Name := DisplayFont;
end;

function CreateAccentText(Parent: TWinControl; AText: String; ALeft, ATop, AWidth, AHeight, ASize: Integer; ABold: Boolean; AColor: Integer): TNewStaticText;
begin
  Result := CreateText(Parent, AText, ALeft, ATop, AWidth, AHeight, ASize, ABold, AColor);
  Result.Font.Name := AccentFont;
end;

{ Right-aligned text. Left is a raw pixel position of the label's RIGHT edge }
function CreateRightText(Parent: TWinControl; AText: String; ARight, ATop, AWidth, AHeight, ASize: Integer; AColor: Integer): TLabel;
begin
  Result := TLabel.Create(Parent);
  Result.Parent := Parent;
  Result.AutoSize := False;
  Result.Alignment := taRightJustify;
  Result.Font.Name := AccentFont;
  Result.Font.Size := ASize;
  Result.Font.Color := AColor;
  Result.Font.Style := [fsBold];
  Result.Width := AWidth;
  Result.Height := ScaleY(AHeight);
  Result.Left := ARight - AWidth;
  Result.Top := ATop;
  Result.Caption := AText;
end;

{ A flat coloured block - the building brick for every custom visual }
function CreateBlock(Parent: TWinControl; ALeft, ATop, AWidth, AHeight, AColor: Integer): TPanel;
begin
  Result := TPanel.Create(Parent);
  Result.Parent := Parent;
  Result.Caption := '';
  Result.BevelOuter := bvNone;
  Result.ParentBackground := False;
  Result.Color := AColor;
  Result.Left := ALeft;
  Result.Top := ATop;
  Result.Width := AWidth;
  Result.Height := AHeight;
end;

{ Horizontal gradient built from N thin blocks. All values are raw pixels }
procedure CreateGradient(Parent: TWinControl; ATop, AHeight, AWidth, N, C1, C2: Integer);
var
  I, L, R: Integer;
  P: TPanel;
begin
  for I := 0 to N - 1 do
  begin
    L := (AWidth * I) div N;
    R := (AWidth * (I + 1)) div N;
    P := CreateBlock(Parent, L, ATop, R - L, AHeight, Blend(C1, C2, I, N - 1));
  end;
end;

function CreateButton(Parent: TWinControl; ACaption: String; ALeft, ATop, AWidth, AHeight, AFill, AText: Integer; AOnClick: TNotifyEvent): TPanel;
begin
  Result := CreateBlock(Parent, ScaleX(ALeft), ATop, ScaleX(AWidth), ScaleY(AHeight), AFill);
  Result.Caption := ACaption;
  Result.Font.Name := AccentFont;
  Result.Font.Size := 10;
  Result.Font.Style := [fsBold];
  Result.Font.Color := AText;
  Result.Cursor := crHand;
  Result.OnClick := AOnClick;
end;

procedure CreateFeatureCard(Parent: TWinControl; AIndex, ACardW, ATop: Integer; ANum, ATitle, ABody: String; AAccent: Integer);
var
  Card: TPanel;
begin
  Card := CreateBlock(Parent, ScaleX(32) + AIndex * (ACardW + ScaleX(12)), ATop, ACardW, ScaleY(96), Surface);
  CreateBlock(Card, 0, 0, ACardW, ScaleY(3), AAccent);
  CreateAccentText(Card, ANum, 14, 14, ACardW - ScaleX(28), 14, 8, True, AAccent);
  CreateDisplayText(Card, ATitle, 14, 30, ACardW - ScaleX(28), 22, 12, True, TextColor);
  CreateText(Card, ABody, 14, 56, ACardW - ScaleX(28), 34, 9, False, MutedColor);
end;

procedure AddItem(var S: String; Item: String);
begin
  if S <> '' then
    S := S + ', ';
  S := S + Item;
end;

{ ------------------------------------------------------------------------ }
{  Click handlers                                                           }
{ ------------------------------------------------------------------------ }

procedure OpenAppClick(Sender: TObject);
var
  ResultCode: Integer;
begin
  if not Exec(ExpandConstant('{app}\{#MyAppExeName}'), '', ExpandConstant('{app}'), SW_SHOWNORMAL, ewNoWait, ResultCode) then
    MsgBox('Hana Kiyotaka Study OS could not be opened. Start it from the shortcut instead.', mbError, MB_OK);
  CloseInstaller;
end;

procedure CloseDialogClick(Sender: TObject);
begin
  CloseInstaller;
end;

{ ------------------------------------------------------------------------ }
{  Wizard construction                                                      }
{ ------------------------------------------------------------------------ }

procedure BuildWelcomePage;
var
  P: TWinControl;
  CardW: Integer;
  Eyebrow, Title, Sub: String;
  Foot: TNewStaticText;
begin
  P := WizardForm.WelcomePage;
  WizardForm.WizardBitmapImage.Visible := False;

  if IsUpgrade then
  begin
    Eyebrow := 'UPDATE  /  01';
    Title := 'Welcome back.';
    Sub := 'An earlier version was found. Setup will update it in place and keep all of your data.';
  end
  else
  begin
    Eyebrow := 'SETUP  /  01';
    Title := 'A sharper way to study.';
    Sub := 'Choose a location and the shortcuts you want. Setup takes less than a minute.';
  end;

  CreateGradient(P, 0, ScaleY(5), P.Width, 56, Cyan, Violet);
  CreateAccentText(P, Eyebrow, 32, 30, P.Width div 2, 18, 9, True, Cyan);
  CreateRightText(P, 'v{#MyAppVersion}', P.Width - ScaleX(32), ScaleY(30), ScaleX(80), 18, 9, MutedColor);
  CreateDisplayText(P, Title, 32, 52, P.Width - ScaleX(64), 44, 22, True, TextColor);
  CreateText(P, Sub, 32, 100, P.Width - ScaleX(80), 40, 10, False, MutedColor);

  CardW := (P.Width - ScaleX(64) - ScaleX(24)) div 3;
  CreateFeatureCard(P, 0, CardW, ScaleY(152), '01', 'PLAN', 'Targets that stay visible.', Cyan);
  CreateFeatureCard(P, 1, CardW, ScaleY(152), '02', 'FOCUS', 'Sessions with less friction.', Violet);
  CreateFeatureCard(P, 2, CardW, ScaleY(152), '03', 'INSIGHT', 'Progress where it matters.', Success);

  Foot := CreateText(P, 'No administrator rights required  ' + #183 + '  Windows x64', 32, 0, P.Width - ScaleX(240), 18, 8, False, MutedColor);
  Foot.Top := P.Height - ScaleY(38);
end;

procedure BuildFinishPage;
var
  P: TWinControl;
  Card: TPanel;
  Title, Sub: String;
begin
  P := WizardForm.FinishedPage;
  WizardForm.WizardBitmapImage2.Visible := False;
  WizardForm.FinishedHeadingLabel.Visible := False;
  WizardForm.FinishedLabel.Visible := False;

  if IsUpgrade then
  begin
    Title := 'Updated and ready.';
    Sub := 'Study OS was updated in place. Your data was left untouched.';
  end
  else
  begin
    Title := 'You''re all set.';
    Sub := 'Hana Kiyotaka Study OS is installed and ready to open.';
  end;

  CreateGradient(P, 0, ScaleY(5), P.Width, 56, Success, Cyan);
  CreateAccentText(P, 'READY  /  04', 32, 30, P.Width div 2, 18, 9, True, Success);
  CreateDisplayText(P, Title, 32, 52, P.Width - ScaleX(64), 44, 22, True, TextColor);
  CreateText(P, Sub, 32, 98, P.Width - ScaleX(64), 22, 10, False, MutedColor);

  Card := CreateBlock(P, ScaleX(32), ScaleY(132), P.Width - ScaleX(64), ScaleY(100), Surface);
  CreateBlock(Card, 0, 0, ScaleX(4), Card.Height, Success);
  CreateAccentText(Card, 'INSTALLED TO', 16, 10, Card.Width - ScaleX(32), 14, 8, True, MutedColor);
  FinishPathText := CreateAccentText(Card, '', 16, 26, Card.Width - ScaleX(32), 32, 9, False, Cyan);
  CreateAccentText(Card, 'SHORTCUTS', 16, 62, Card.Width - ScaleX(32), 14, 8, True, MutedColor);
  FinishShortcutText := CreateText(Card, '', 16, 78, Card.Width - ScaleX(32), 18, 9, False, TextColor);

  OpenBtn := CreateButton(P, 'Open app', 32, P.Height - ScaleY(72), 180, 42, Cyan, Ink, @OpenAppClick);
  CloseBtn := CreateButton(P, 'Close this dialog', 224, P.Height - ScaleY(72), 170, 42, Elevated, TextColor, @CloseDialogClick);
end;

procedure BuildInstallingPage;
var
  Pg: TWinControl;
  Card: TPanel;
  I, Pad, InnerW, L, R: Integer;
begin
  Pg := WizardForm.InstallingPage;
  WizardForm.ProgressGauge.Visible := False;

  Pad := ScaleX(3);
  TrackPanel := CreateBlock(Pg, WizardForm.ProgressGauge.Left, WizardForm.ProgressGauge.Top, WizardForm.ProgressGauge.Width, ScaleY(22), Surface);
  InnerW := TrackPanel.Width - 2 * Pad;
  for I := 0 to 27 do
  begin
    L := (InnerW * I) div 28;
    R := (InnerW * (I + 1)) div 28;
    Segs[I] := CreateBlock(TrackPanel, Pad + L, Pad, R - L - ScaleX(2), TrackPanel.Height - 2 * Pad, Blend(Cyan, Violet, I, 27));
    Segs[I].Visible := False;
  end;

  WizardForm.FileNameLabel.Top := TrackPanel.Top + TrackPanel.Height + ScaleY(10);
  WizardForm.FileNameLabel.Width := TrackPanel.Width - ScaleX(80);
  WizardForm.FileNameLabel.Font.Name := AccentFont;
  WizardForm.FileNameLabel.Font.Size := 8;
  WizardForm.FileNameLabel.Font.Color := MutedColor;

  PctLabel := CreateRightText(Pg, '0%', TrackPanel.Left + TrackPanel.Width, TrackPanel.Top + TrackPanel.Height + ScaleY(6), ScaleX(70), 24, 13, Cyan);

  Card := CreateBlock(Pg, TrackPanel.Left, TrackPanel.Top + ScaleY(78), TrackPanel.Width, ScaleY(92), Surface);
  CreateBlock(Card, 0, 0, ScaleX(4), Card.Height, Violet);
  CreateAccentText(Card, 'STUDY TIP', 18, 12, Card.Width - ScaleX(36), 14, 8, True, Violet);
  TipBody := CreateText(Card, CustomMessage('Tip1'), 18, 32, Card.Width - ScaleX(36), 54, 10, False, TextColor);
  LastTip := 1;
end;

procedure InitializeWizard;
begin
  { Silent installs must keep Inno's native wizard flow intact. }
  if WizardSilent then
    Exit;

  LoadInstallerFonts;
  WizardForm.Caption := '{#MyAppName} - Setup';
  WizardForm.Color := Ink;
  WizardForm.Font.Name := BodyFont;
  WizardForm.Font.Size := 9;
  WizardForm.Font.Color := TextColor;
  ThemeWindow(WizardForm.Handle);
  StyleControl(WizardForm);

  { Header strip used by the inner pages }
  WizardForm.MainPanel.Color := Deep;
  WizardForm.WizardSmallBitmapImage.Visible := False;
  WizardForm.Bevel.Visible := False;
  WizardForm.Bevel1.Visible := False;
  WizardForm.PageNameLabel.Font.Name := DisplayFont;
  WizardForm.PageNameLabel.Font.Size := 12;
  WizardForm.PageNameLabel.Font.Style := [fsBold];
  CreateGradient(WizardForm.MainPanel, WizardForm.MainPanel.Height - ScaleY(3), ScaleY(3), WizardForm.MainPanel.Width, 56, Cyan, Violet);
  StepLabel := CreateRightText(WizardForm.MainPanel, '', WizardForm.MainPanel.Width - ScaleX(22), ScaleY(12), ScaleX(240), 16, 8, Cyan);

  BuildWelcomePage;
  BuildInstallingPage;
  BuildFinishPage;
end;

procedure DeinitializeSetup;
begin
  UnloadInstallerFonts;
end;

{ ------------------------------------------------------------------------ }
{  Wizard events                                                            }
{ ------------------------------------------------------------------------ }

function InitializeSetup(): Boolean;
begin
  IsUpgrade := RegValueExists(HKEY_CURRENT_USER, '{#RegKey}', 'InstallPath');
  Result := True;
end;

procedure CurPageChanged(CurPageID: Integer);
var
  S: String;
begin
  if WizardSilent then
    Exit;

  if CurPageID = wpFinished then
  begin
    WizardForm.NextButton.Visible := False;
    WizardForm.CancelButton.Visible := False;
    WizardForm.BackButton.Visible := False;

    S := '';
    if WizardIsTaskSelected('startmenuicon') then AddItem(S, 'Start Menu');
    if WizardIsTaskSelected('desktopicon') then AddItem(S, 'Desktop');
    if WizardIsTaskSelected('autostart') then AddItem(S, 'Launch at sign-in');
    if S = '' then S := 'None selected';
    FinishShortcutText.Caption := S;
    FinishPathText.Caption := ExpandConstant('{app}');
  end
  else if CurPageID = wpInstalling then
  begin
    WizardForm.NextButton.Visible := False;
    WizardForm.CancelButton.Visible := False;
    WizardForm.BackButton.Visible := False;
  end
  else
  begin
    WizardForm.NextButton.Visible := True;
    WizardForm.CancelButton.Visible := True;
    WizardForm.BackButton.Visible := True;

    if CurPageID = wpWelcome then
    begin
      WizardForm.WelcomeLabel1.Caption := ' ';
      WizardForm.WelcomeLabel2.Caption := ' ';
      WizardForm.NextButton.Caption := 'Get started >';
    end
    else if CurPageID = wpSelectTasks then
    begin
      if IsUpgrade then
        WizardForm.NextButton.Caption := 'Update'
      else
        WizardForm.NextButton.Caption := SetupMessage(msgButtonInstall);
    end
    else
      WizardForm.NextButton.Caption := SetupMessage(msgButtonNext);
  end;

  case CurPageID of
    wpSelectDir:
      begin
        StepLabel.Caption := 'STEP 1 OF 3  ' + #183 + '  LOCATION';
        WizardForm.PageDescriptionLabel.Top := WizardForm.PageNameLabel.Top + ScaleY(24);
      end;
    wpSelectTasks: StepLabel.Caption := 'STEP 2 OF 3  ' + #183 + '  SHORTCUTS';
    wpInstalling:  StepLabel.Caption := 'STEP 3 OF 3  ' + #183 + '  INSTALLING';
  else
    StepLabel.Caption := '';
  end;
end;

{ Drives the segmented gradient bar, the percentage and the rotating tips }
procedure CurInstallProgressChanged(CurProgress, MaxProgress: Integer);
var
  Pct, Lit, I, Tip: Integer;
begin
  if WizardSilent then
    Exit;

  if MaxProgress <= 0 then
    Exit;

  Pct := Trunc(CurProgress * 100.0 / MaxProgress);
  if Pct < 0 then Pct := 0;
  if Pct > 100 then Pct := 100;

  Lit := (Pct * 28) div 100;
  for I := 0 to 27 do
    Segs[I].Visible := I < Lit;

  PctLabel.Caption := IntToStr(Pct) + '%';

  Tip := (Pct div 20) + 1;
  if Tip > 5 then Tip := 5;
  if Tip <> LastTip then
  begin
    LastTip := Tip;
    TipBody.Caption := CustomMessage('Tip' + IntToStr(Tip));
  end;
end;

{ ------------------------------------------------------------------------ }
{  Uninstaller                                                              }
{ ------------------------------------------------------------------------ }

function InitializeUninstall(): Boolean;
begin
  PurgeData := HasSwitch('/PURGE');
  Result := True;
end;

procedure InitializeUninstallProgressForm;
var
  F: TUninstallProgressForm;
  Card: TPanel;
begin
  LoadUninstallerFonts;
  F := UninstallProgressForm;
  F.Color := Ink;
  F.Font.Name := BodyFont;
  F.Font.Color := TextColor;
  ThemeWindow(F.Handle);
  StyleControl(F);

  F.MainPanel.Color := Deep;
  F.WizardSmallBitmapImage.Visible := False;
  F.PageNameLabel.Font.Name := DisplayFont;
  F.PageNameLabel.Font.Size := 12;
  F.PageNameLabel.Font.Style := [fsBold];
  CreateGradient(F.MainPanel, F.MainPanel.Height - ScaleY(3), ScaleY(3), F.MainPanel.Width, 56, Amber, Pink);

  Card := CreateBlock(F.InnerPage, F.ProgressBar.Left, F.ProgressBar.Top + F.ProgressBar.Height + ScaleY(28), F.ProgressBar.Width, ScaleY(76), Surface);
  CreateBlock(Card, 0, 0, ScaleX(4), Card.Height, Amber);
  CreateAccentText(Card, 'GOODBYE FOR NOW', 18, 10, Card.Width - ScaleX(36), 14, 8, True, Amber);
  CreateText(Card, CustomMessage('Farewell'), 18, 30, Card.Width - ScaleX(36), 42, 9, False, TextColor);
end;

procedure DeinitializeUninstall;
begin
  UnloadInstallerFonts;
end;

{ Asks whether the user's own study data should go too }
function AskDeleteData(): Boolean;
var
  Labels: array[0..1] of String;
begin
  Labels[0] := 'Keep my data'#13#10'Recommended. A reinstall picks up exactly where you left off.';
  Labels[1] := 'Delete everything'#13#10'Permanently removes sessions, targets and settings.';
  Result := TaskDialogMsgBox('Keep your study data?',
    'Your sessions, targets and settings are stored separately from the app.',
    mbConfirmation, MB_YESNO,
    Labels,
    0) = IDNO;
end;

procedure PurgeUserData;
begin
  DelTree(ExpandConstant('{userappdata}\{#MyAppName}'), True, True, True);
  DelTree(ExpandConstant('{localappdata}\{#MyAppName}'), True, True, True);
  DelTree(ExpandConstant('{userappdata}\{#DataPublisher}\hana_kiyotaka_study_os'), True, True, True);
  RemoveDir(ExpandConstant('{userappdata}\{#DataPublisher}'));
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
  begin
    if (not PurgeData) and (not UninstallSilent) then
      PurgeData := AskDeleteData();
    if PurgeData then
      PurgeUserData;
    RegDeleteKeyIfEmpty(HKEY_CURRENT_USER, 'Software\{#DataPublisher}');
  end;
end;
