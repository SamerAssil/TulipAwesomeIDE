{*******************************************************************************
  TulipAwesomeIDE - Build & Save Floating Toasts Manager

  Unit:      Tulip.AwesomeIDE.Toasts
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.Toasts;

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.Diagnostics,
  System.Math,
  System.Win.Registry,
  Vcl.Controls,
  ToolsAPI,
  ToolsAPI.Editor,
  Tulip.AwesomeIDE.Common,
  Tulip.AwesomeIDE.ToastForm;

type
  TTulipToastsManager = class;

  TTulipToastsCompileNotifier = class(TNotifierObject, IOTACompileNotifier)
  private
    FManager: TTulipToastsManager;
  public
    constructor Create(AManager: TTulipToastsManager);
    procedure DetachManager;
    procedure ProjectCompileStarted(const Project: IOTAProject; Mode: TOTACompileMode);
    procedure ProjectCompileFinished(const Project: IOTAProject; Result: TOTACompileResult);
    procedure ProjectGroupCompileStarted(Mode: TOTACompileMode);
    procedure ProjectGroupCompileFinished(Result: TOTACompileResult);
  end;

  TTulipToastsEditorNotifier = class(TNTACodeEditorNotifier)
  protected
    function AllowedEvents: TCodeEditorEvents; override;
  end;

  TTulipToastsManager = class(TComponent)
  private
    FToastForm: TTulipToastForm;
    FCompileNotifier: TTulipToastsCompileNotifier;
    FCompileNotifierIndex: Integer;
    FEditorNotifierIndex: Integer;
    FCompileWatch: TStopwatch;
    FEnabled: Boolean;
    FShowBuildToasts: Boolean;
    FShowSaveToasts: Boolean;
    FShakeOnError: Boolean;
    FDurationMs: Integer;
    FPosition: TTulipToastPosition;
    procedure SetDurationMs(const Value: Integer);
    procedure RegisterNotifiers;
    procedure UnregisterNotifiers;
    procedure HandleCompileStarted;
    procedure HandleCompileFinished(const AProjectName: string; const AResult: TOTACompileResult);
    procedure HandleEditorKeyDown(const Editor: TWinControl; Key: Word;
      Shift: TShiftState; var Handled: Boolean);
    function EnsureToastForm: TTulipToastForm;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LoadSettings;
    procedure SaveSettings;
    procedure ShowNotification(const ATitle, ASubtitle: string; const AKind: TTulipToastKind);
    procedure TestToast;
    procedure TestToastPreview(const APosition: TTulipToastPosition;
      const ADurationMs: Integer; const AShakeOnError: Boolean);

    property Enabled: Boolean read FEnabled write FEnabled;
    property ShowBuildToasts: Boolean read FShowBuildToasts write FShowBuildToasts;
    property ShowSaveToasts: Boolean read FShowSaveToasts write FShowSaveToasts;
    property ShakeOnError: Boolean read FShakeOnError write FShakeOnError;
    property DurationMs: Integer read FDurationMs write SetDurationMs;
    property Position: TTulipToastPosition read FPosition write FPosition;
  end;

implementation

{ TTulipToastsCompileNotifier }

constructor TTulipToastsCompileNotifier.Create(AManager: TTulipToastsManager);
begin
  inherited Create;
  FManager := AManager;
end;

procedure TTulipToastsCompileNotifier.DetachManager;
begin
  FManager := nil;
end;

procedure TTulipToastsCompileNotifier.ProjectCompileStarted(const Project: IOTAProject;
  Mode: TOTACompileMode);
begin
  if Assigned(FManager) then
    FManager.HandleCompileStarted;
end;

procedure TTulipToastsCompileNotifier.ProjectCompileFinished(const Project: IOTAProject;
  Result: TOTACompileResult);
var
  ProjName: string;
begin
  if not Assigned(FManager) then
    Exit;
  if Assigned(Project) then
    ProjName := ExtractFileName(Project.FileName)
  else
    ProjName := 'Project';
  FManager.HandleCompileFinished(ProjName, Result);
end;

procedure TTulipToastsCompileNotifier.ProjectGroupCompileStarted(Mode: TOTACompileMode);
begin
  if Assigned(FManager) then
    FManager.HandleCompileStarted;
end;

procedure TTulipToastsCompileNotifier.ProjectGroupCompileFinished(Result: TOTACompileResult);
begin
  if Assigned(FManager) then
    FManager.HandleCompileFinished('Project Group', Result);
end;

{ TTulipToastsEditorNotifier }

function TTulipToastsEditorNotifier.AllowedEvents: TCodeEditorEvents;
begin
  Result := [cevKeyboardEvents];
end;

{ TTulipToastsManager }

constructor TTulipToastsManager.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FCompileNotifierIndex := -1;
  FEditorNotifierIndex := -1;
  FEnabled := True;
  FShowBuildToasts := True;
  FShowSaveToasts := True;
  FShakeOnError := True;
  FDurationMs := 2600;
  FPosition := tpBottomRight;
  LoadSettings;
  RegisterNotifiers;
end;

destructor TTulipToastsManager.Destroy;
begin
  UnregisterNotifiers;
  FreeAndNil(FToastForm);
  inherited Destroy;
end;

procedure TTulipToastsManager.SetDurationMs(const Value: Integer);
begin
  FDurationMs := EnsureRange(Value, 1000, 6000);
end;

procedure TTulipToastsManager.LoadSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly(TULIP_IDE_REG_ROOT + 'Toasts') then
    begin
      FEnabled := SafeRegReadBool(Reg, 'Enabled', FEnabled);
      FShowBuildToasts := SafeRegReadBool(Reg, 'ShowBuildToasts', FShowBuildToasts);
      FShowSaveToasts := SafeRegReadBool(Reg, 'ShowSaveToasts', FShowSaveToasts);
      FShakeOnError := SafeRegReadBool(Reg, 'ShakeOnError', FShakeOnError);
      FDurationMs := SafeRegReadInt(Reg, 'DurationMs', FDurationMs, 1000, 6000);
      FPosition := TTulipToastPosition(SafeRegReadInt(Reg, 'Position', Ord(FPosition),
        Ord(Low(TTulipToastPosition)), Ord(High(TTulipToastPosition))));
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipToastsManager.SaveSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_WRITE);
  try
    try
      Reg.RootKey := HKEY_CURRENT_USER;
      if Reg.OpenKey(TULIP_IDE_REG_ROOT + 'Toasts', True) then
      begin
        Reg.WriteBool('Enabled', FEnabled);
        Reg.WriteBool('ShowBuildToasts', FShowBuildToasts);
        Reg.WriteBool('ShowSaveToasts', FShowSaveToasts);
        Reg.WriteBool('ShakeOnError', FShakeOnError);
        Reg.WriteInteger('DurationMs', FDurationMs);
        Reg.WriteInteger('Position', Ord(FPosition));
      end;
    except
      on E: ERegistryException do
        OutputDebugString(PChar('TulipAwesomeIDE Toasts.SaveSettings error: ' + E.Message));
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipToastsManager.RegisterNotifiers;
var
  CompileServices: IOTACompileServices;
  EditorServices: INTACodeEditorServices;
  EdNotifier: TTulipToastsEditorNotifier;
begin
  if Supports(BorlandIDEServices, IOTACompileServices, CompileServices) then
  begin
    FCompileNotifier := TTulipToastsCompileNotifier.Create(Self);
    FCompileNotifierIndex := CompileServices.AddNotifier(FCompileNotifier);
  end;

  if Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
  begin
    EdNotifier := TTulipToastsEditorNotifier.Create;
    EdNotifier.OnEditorKeyDown := HandleEditorKeyDown;
    FEditorNotifierIndex := EditorServices.AddEditorEventsNotifier(EdNotifier);
  end;
end;

procedure TTulipToastsManager.UnregisterNotifiers;
var
  CompileServices: IOTACompileServices;
  EditorServices: INTACodeEditorServices;
begin
  if Assigned(FCompileNotifier) then
  begin
    FCompileNotifier.DetachManager;
    FCompileNotifier := nil;
  end;

  if (FCompileNotifierIndex >= 0) and
     Supports(BorlandIDEServices, IOTACompileServices, CompileServices) then
  begin
    CompileServices.RemoveNotifier(FCompileNotifierIndex);
    FCompileNotifierIndex := -1;
  end;

  if (FEditorNotifierIndex >= 0) and
     Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
  begin
    EditorServices.RemoveEditorEventsNotifier(FEditorNotifierIndex);
    FEditorNotifierIndex := -1;
  end;
end;

function TTulipToastsManager.EnsureToastForm: TTulipToastForm;
begin
  if not Assigned(FToastForm) then
    FToastForm := TTulipToastForm.Create(nil);
  Result := FToastForm;
end;

procedure TTulipToastsManager.ShowNotification(const ATitle, ASubtitle: string;
  const AKind: TTulipToastKind);
begin
  EnsureToastForm.ShowToast(ATitle, ASubtitle, AKind, FPosition, FDurationMs, FShakeOnError);
end;

procedure TTulipToastsManager.TestToast;
begin
  ShowNotification('Build Succeeded', 'TulipAwesomeIDE.bpl  •  0.75s', tkSuccess);
end;

procedure TTulipToastsManager.TestToastPreview(const APosition: TTulipToastPosition;
  const ADurationMs: Integer; const AShakeOnError: Boolean);
begin
  EnsureToastForm.ShowToast(
    'Build Succeeded',
    'TulipAwesomeIDE.bpl  •  0.75s',
    tkSuccess,
    APosition,
    EnsureRange(ADurationMs, 1000, 6000),
    AShakeOnError);
end;

procedure TTulipToastsManager.HandleCompileStarted;
begin
  FCompileWatch := TStopwatch.StartNew;
end;

procedure TTulipToastsManager.HandleCompileFinished(const AProjectName: string;
  const AResult: TOTACompileResult);
var
  ElapsedSec: Double;
  SubText: string;
begin
  if FCompileWatch.IsRunning then
  begin
    FCompileWatch.Stop;
    ElapsedSec := FCompileWatch.Elapsed.TotalSeconds;
  end
  else
    ElapsedSec := 0.0;

  if not FEnabled or not FShowBuildToasts then
    Exit;

  SubText := Format('%s  •  %.2fs', [AProjectName, ElapsedSec]);

  case AResult of
    crOTASucceeded:
      ShowNotification('Build Succeeded', SubText, tkSuccess);
    crOTAFailed:
      ShowNotification('Build Failed', SubText, tkError);
  end;
end;

procedure TTulipToastsManager.HandleEditorKeyDown(const Editor: TWinControl;
  Key: Word; Shift: TShiftState; var Handled: Boolean);
begin
  if not FEnabled or not FShowSaveToasts then
    Exit;

  if (Key = Ord('S')) and (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    if ssShift in Shift then
      ShowNotification('All Files Saved', 'All modified units saved cleanly', tkInfo)
    else
      ShowNotification('File Saved', 'Active unit saved cleanly', tkInfo);
  end;
end;

end.
