{*******************************************************************************
  TulipAwesomeIDE - Delphi IDE Expert Registration

  Unit:      Tulip.AwesomeIDE.Wizard
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.Wizard;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  Winapi.Windows,
  Vcl.Dialogs,
  ToolsAPI,
  Tulip.FluentMotion.VCL.Engine,
  Tulip.AwesomeIDE.Common,
  Tulip.AwesomeIDE.SmoothCaret,
  Tulip.AwesomeIDE.Options,
  Tulip.AwesomeIDE.JumpBeacon,
  Tulip.AwesomeIDE.JumpBeaconFrame,
  Tulip.AwesomeIDE.CopyFlash,
  Tulip.AwesomeIDE.CopyFlashFrame,
  Tulip.AwesomeIDE.GlidingLine,
  Tulip.AwesomeIDE.GlidingLineFrame,
  Tulip.AwesomeIDE.Toasts,
  Tulip.AwesomeIDE.ToastsFrame,
  Tulip.AwesomeIDE.TypingFire,
  Tulip.AwesomeIDE.TypingFireFrame,
  Tulip.AwesomeIDE.PreviewFrame;

type
  TTulipAwesomeIDEWizard = class(TNotifierObject, IOTAWizard)
  private
    FCaretManager: TTulipSmoothCaretManager;
    FJumpBeaconManager: TTulipJumpBeaconManager;
    FCopyFlashManager: TTulipCopyFlashManager;
    FGlidingLineManager: TTulipGlidingLineManager;
    FToastsManager: TTulipToastsManager;
    FTypingFireManager: TTulipTypingFireManager;
    FOptionsList: TList<INTAAddInOptions>;
    procedure RegisterOptionsPages;
    procedure UnregisterOptionsPages;
    procedure RegisterPage(const AEnvOptions: INTAEnvironmentOptionsServices;
      const AOpt: INTAAddInOptions);
  public
    constructor Create;
    destructor Destroy; override;

    { IOTAWizard }
    function GetIDString: string;
    function GetName: string;
    function GetState: TWizardState;
    procedure Execute;
  end;

procedure Register;

implementation

{$IF (not Declared(TULIP_FLUENT_MOTION_VCL_API_VERSION)) or (TULIP_FLUENT_MOTION_VCL_API_VERSION < 10001)}
  {$MESSAGE FATAL 'TulipAwesomeIDE requires TulipFluentMotion-vcl v1.0.1 or newer. Please update TulipFluentMotion-vcl and rebuild TulipFluentMotionVCL.dproj first.'}
{$IFEND}

const
  REQUIRED_FLUENT_MOTION_API_VERSION = 10001; // v1.0.1+

function CheckFluentMotionRuntimeVersion: Boolean;
type
  TGetApiVersionFunc = function: Integer; stdcall;
var
  LMod: HMODULE;
  LGetApiVersion: TGetApiVersionFunc;
  LMsgServices: IOTAMessageServices;
  LNotice: string;
begin
  Result := False;
  try
    LMod := FindClassHInstance(TFluentMotionEngine);
    if LMod <> 0 then
    begin
      @LGetApiVersion := GetProcAddress(LMod, 'TulipFluentMotionVCL_GetApiVersion');
      if Assigned(LGetApiVersion) and (LGetApiVersion >= REQUIRED_FLUENT_MOTION_API_VERSION) then
        Exit(True);
    end;
  except
    Result := False;
  end;

  LNotice :=
    'TulipAwesomeIDE requires TulipFluentMotion-vcl v1.0.1 or newer.' + sLineBreak +
    'Please update TulipFluentMotion-vcl, rebuild Packages\TulipFluentMotionVCL.dproj, and restart RAD Studio.';

  if Supports(BorlandIDEServices, IOTAMessageServices, LMsgServices) then
    LMsgServices.AddTitleMessage('[TulipAwesomeIDE] ' + StringReplace(LNotice, sLineBreak, ' ', [rfReplaceAll]));

  TThread.ForceQueue(nil,
    procedure
    begin
      MessageDlg(LNotice, mtWarning, [mbOK], 0);
    end);
end;

procedure Register;
begin
  if not CheckFluentMotionRuntimeVersion then
    Exit;

  RegisterPackageWizard(TTulipAwesomeIDEWizard.Create);
end;

{ TTulipAwesomeIDEWizard }

constructor TTulipAwesomeIDEWizard.Create;
begin
  inherited Create;
  FOptionsList := TList<INTAAddInOptions>.Create;

  FCaretManager := TTulipSmoothCaretManager.Create(nil);
  FJumpBeaconManager := TTulipJumpBeaconManager.Create(nil);
  FCopyFlashManager := TTulipCopyFlashManager.Create(nil);
  FGlidingLineManager := TTulipGlidingLineManager.Create(nil);
  FToastsManager := TTulipToastsManager.Create(nil);
  FTypingFireManager := TTulipTypingFireManager.Create(nil);

  RegisterOptionsPages;
end;

destructor TTulipAwesomeIDEWizard.Destroy;
begin
  UnregisterOptionsPages;
  FreeAndNil(FTypingFireManager);
  FreeAndNil(FToastsManager);
  FreeAndNil(FGlidingLineManager);
  FreeAndNil(FCopyFlashManager);
  FreeAndNil(FJumpBeaconManager);
  FreeAndNil(FCaretManager);
  FreeAndNil(FOptionsList);
  inherited Destroy;
end;

procedure TTulipAwesomeIDEWizard.RegisterPage(
  const AEnvOptions: INTAEnvironmentOptionsServices; const AOpt: INTAAddInOptions);
begin
  FOptionsList.Add(AOpt);
  AEnvOptions.RegisterAddInOptions(AOpt);
end;

procedure TTulipAwesomeIDEWizard.RegisterOptionsPages;
var
  EnvOptions: INTAEnvironmentOptionsServices;
begin
  if not Supports(BorlandIDEServices, INTAEnvironmentOptionsServices, EnvOptions) then
    Exit;

  RegisterPage(EnvOptions, TTulipAwesomeIDEOptions.Create(FCaretManager));
  RegisterPage(EnvOptions, TTulipFeatureOptions.Create(
    'TulipAwesomeIDE (Beta).Jump Beacon', TTulipJumpBeaconFrame, FJumpBeaconManager));
  RegisterPage(EnvOptions, TTulipFeatureOptions.Create(
    'TulipAwesomeIDE (Beta).Copy / Paste Flash', TTulipCopyFlashFrame, FCopyFlashManager));
  RegisterPage(EnvOptions, TTulipFeatureOptions.Create(
    'TulipAwesomeIDE (Beta).Gliding Active Line', TTulipGlidingLineFrame, FGlidingLineManager));
  RegisterPage(EnvOptions, TTulipFeatureOptions.Create(
    'TulipAwesomeIDE (Beta).Build & Save Toasts', TTulipToastsFrame, FToastsManager));
  RegisterPage(EnvOptions, TTulipFeatureOptions.Create(
    'TulipAwesomeIDE (Beta).Typing Fire', TTulipTypingFireFrame, FTypingFireManager));
  RegisterPage(EnvOptions, TTulipFeatureOptions.Create(
    'TulipAwesomeIDE (Beta).Motion Preview', TTulipPreviewFrame, Self));
end;

procedure TTulipAwesomeIDEWizard.UnregisterOptionsPages;
var
  EnvOptions: INTAEnvironmentOptionsServices;
  I: Integer;
  OptObj: TObject;
begin
  if not Assigned(FOptionsList) then
    Exit;

  for I := FOptionsList.Count - 1 downto 0 do
  begin
    OptObj := FOptionsList[I] as TObject;
    if OptObj is TTulipFeatureOptions then
      TTulipFeatureOptions(OptObj).DetachManager
    else if OptObj is TTulipAwesomeIDEOptions then
      TTulipAwesomeIDEOptions(OptObj).DetachManager;
  end;

  if Supports(BorlandIDEServices, INTAEnvironmentOptionsServices, EnvOptions) then
  begin
    for I := FOptionsList.Count - 1 downto 0 do
      EnvOptions.UnregisterAddInOptions(FOptionsList[I]);
  end;
  FOptionsList.Clear;
end;

procedure TTulipAwesomeIDEWizard.Execute;
begin
  if Assigned(FCaretManager) then
  begin
    FCaretManager.Enabled := not FCaretManager.Enabled;
    FCaretManager.SaveSettings;
  end;
end;

function TTulipAwesomeIDEWizard.GetIDString: string;
begin
  Result := 'Tulip.AwesomeIDE.Suite';
end;

function TTulipAwesomeIDEWizard.GetName: string;
begin
  Result := 'TulipAwesomeIDE Visual & UX Suite v' + TULIP_IDE_VERSION;
end;

function TTulipAwesomeIDEWizard.GetState: TWizardState;
begin
  Result := [wsEnabled];
end;

end.
