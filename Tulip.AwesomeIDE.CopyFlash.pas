{*******************************************************************************
  TulipAwesomeIDE - Copy / Cut / Paste Visual Flash Feedback

  Unit:      Tulip.AwesomeIDE.CopyFlash
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.CopyFlash;

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Math,
  System.Win.Registry,
  System.Skia,
  Vcl.Controls,
  Vcl.Graphics,
  Vcl.Skia,
  ToolsAPI,
  ToolsAPI.Editor,
  Tulip.FluentMotion.VCL.Interfaces,
  Tulip.FluentMotion.VCL.Engine,
  Tulip.AwesomeIDE.Common;

type
  TTulipCopyFlashNotifier = class(TNTACodeEditorNotifier)
  protected
    function AllowedEvents: TCodeEditorEvents; override;
  end;

  TTulipCopyFlashOverlay = class(TTulipTransparentSkPaintBox)
  private
    FFlashColor: TColor;
    FAlpha: Byte;
  protected
    procedure Draw(const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single); override;
  public
    procedure SetFlashState(const AColor: TColor; const AAlpha: Byte);
  end;

  TTulipCopyFlashManager = class(TComponent, IMotionDriver)
  private
    FOverlay: TTulipCopyFlashOverlay;
    FLastEditor: TWinControl;
    FNotifierIndex: Integer;
    FEnabled: Boolean;
    FDurationMs: Integer;
    FOpacity: Integer;
    FCopyColor: TColor;
    FPasteColor: TColor;
    FActiveColor: TColor;
    FProgress: Single;
    FIsRunning: Boolean;
    procedure SetEnabled(const Value: Boolean);
    procedure SetDurationMs(const Value: Integer);
    procedure SetOpacity(const Value: Integer);
    procedure RegisterNotifier;
    procedure UnregisterNotifier;
    procedure HandleEditorKeyDown(const Editor: TWinControl; Key: Word;
      Shift: TShiftState; var Handled: Boolean);
    procedure TriggerFlash(AEditor: TWinControl; const AColor: TColor);
    procedure DetachOverlay;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LoadSettings;
    procedure SaveSettings;

    { IMotionDriver }
    function GetControl: TControl;
    procedure AddPhase(const APhase: IMotionPhase);
    procedure ClearPhases;
    procedure Start;
    procedure Stop;
    procedure Reset;
    procedure Pause;
    procedure Resume;
    function IsRunning: Boolean;
    function IsPaused: Boolean;
    procedure Tick(const ADeltaTimeSec: Single);
    procedure SetRepeatCount(const ACount: Integer);
    procedure SetAutoreverse(const AEnabled: Boolean);
    procedure SetSpeed(const ASpeed: Single);
    function GetSpeed: Single;
    procedure Seek(const AProgress: Single);

    property Enabled: Boolean read FEnabled write SetEnabled;
    property DurationMs: Integer read FDurationMs write SetDurationMs;
    property Opacity: Integer read FOpacity write SetOpacity;
    property CopyColor: TColor read FCopyColor write FCopyColor;
    property PasteColor: TColor read FPasteColor write FPasteColor;
  end;

implementation

{ TTulipCopyFlashNotifier }

function TTulipCopyFlashNotifier.AllowedEvents: TCodeEditorEvents;
begin
  Result := [cevKeyboardEvents];
end;

{ TTulipCopyFlashOverlay }

procedure TTulipCopyFlashOverlay.SetFlashState(const AColor: TColor; const AAlpha: Byte);
begin
  FFlashColor := AColor;
  FAlpha := AAlpha;
  Invalidate;
end;

procedure TTulipCopyFlashOverlay.Draw(const ACanvas: ISkCanvas;
  const ADest: TRectF; const AOpacity: Single);
var
  FillPaint: ISkPaint;
begin
  if FAlpha < 2 then
    Exit;

  FillPaint := TSkPaint.Create;
  FillPaint.Style := TSkPaintStyle.Fill;
  FillPaint.AntiAlias := True;
  FillPaint.Color := ColorToSkAlphaColor(FFlashColor, FAlpha);
  ACanvas.DrawRoundRect(ADest, 3, 3, FillPaint);
end;

{ TTulipCopyFlashManager }

constructor TTulipCopyFlashManager.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FNotifierIndex := -1;
  FEnabled := True;
  FDurationMs := 320;
  FOpacity := 50;
  FCopyColor := $00FFD43B;  // Crisp cyan-blue for Copy
  FPasteColor := $0066D12E; // Fresh green for Paste/Cut
  FActiveColor := FCopyColor;
  FProgress := 1.0;
  FIsRunning := False;
  LoadSettings;

  FOverlay := TTulipCopyFlashOverlay.Create(Self);
  FOverlay.Visible := False;
  RegisterNotifier;
end;

destructor TTulipCopyFlashManager.Destroy;
begin
  UnregisterNotifier;
  Stop;
  DetachOverlay;
  inherited Destroy;
end;

procedure TTulipCopyFlashManager.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FLastEditor) then
  begin
    FLastEditor := nil;
    Stop;
    DetachOverlay;
  end;
end;

procedure TTulipCopyFlashManager.SetDurationMs(const Value: Integer);
begin
  FDurationMs := EnsureRange(Value, 120, 900);
end;

procedure TTulipCopyFlashManager.SetOpacity(const Value: Integer);
begin
  FOpacity := EnsureRange(Value, 10, 100);
end;

procedure TTulipCopyFlashManager.LoadSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly(TULIP_IDE_REG_ROOT + 'CopyFlash') then
    begin
      FEnabled := SafeRegReadBool(Reg, 'Enabled', FEnabled);
      FDurationMs := SafeRegReadInt(Reg, 'DurationMs', FDurationMs, 120, 900);
      FOpacity := SafeRegReadInt(Reg, 'Opacity', FOpacity, 10, 100);
      FCopyColor := SafeRegReadColor(Reg, 'CopyColor', FCopyColor);
      FPasteColor := SafeRegReadColor(Reg, 'PasteColor', FPasteColor);
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipCopyFlashManager.SaveSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_WRITE);
  try
    try
      Reg.RootKey := HKEY_CURRENT_USER;
      if Reg.OpenKey(TULIP_IDE_REG_ROOT + 'CopyFlash', True) then
      begin
        Reg.WriteBool('Enabled', FEnabled);
        Reg.WriteInteger('DurationMs', FDurationMs);
        Reg.WriteInteger('Opacity', FOpacity);
        Reg.WriteInteger('CopyColor', Integer(FCopyColor));
        Reg.WriteInteger('PasteColor', Integer(FPasteColor));
      end;
    except
      on E: ERegistryException do
        OutputDebugString(PChar('TulipAwesomeIDE CopyFlash.SaveSettings error: ' + E.Message));
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipCopyFlashManager.SetEnabled(const Value: Boolean);
begin
  if FEnabled = Value then
    Exit;
  FEnabled := Value;
  if not FEnabled then
  begin
    Stop;
    DetachOverlay;
  end;
end;

procedure TTulipCopyFlashManager.RegisterNotifier;
var
  EditorServices: INTACodeEditorServices;
  Notifier: TTulipCopyFlashNotifier;
begin
  if Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
  begin
    Notifier := TTulipCopyFlashNotifier.Create;
    Notifier.OnEditorKeyDown := HandleEditorKeyDown;
    FNotifierIndex := EditorServices.AddEditorEventsNotifier(Notifier);
  end;
end;

procedure TTulipCopyFlashManager.UnregisterNotifier;
var
  EditorServices: INTACodeEditorServices;
begin
  if (FNotifierIndex >= 0) and
     Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
  begin
    EditorServices.RemoveEditorEventsNotifier(FNotifierIndex);
    FNotifierIndex := -1;
  end;
end;

procedure TTulipCopyFlashManager.DetachOverlay;
begin
  if Assigned(FLastEditor) then
  begin
    FLastEditor.RemoveFreeNotification(Self);
    FLastEditor := nil;
  end;
  if Assigned(FOverlay) then
  begin
    FOverlay.Visible := False;
    FOverlay.Parent := nil;
  end;
end;

procedure TTulipCopyFlashManager.TriggerFlash(AEditor: TWinControl; const AColor: TColor);
var
  Pt: TPoint;
  LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine: Integer;
begin
  if not Assigned(AEditor) or not AEditor.HandleAllocated then
    Exit;
  if GetFocus <> AEditor.Handle then
    Exit;
  if not GetCaretPos(Pt) then
    Exit;

  if not GetEditorLineMetrics(AEditor, Pt.Y, LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine) then
    Exit;
  if FLastEditor <> AEditor then
  begin
    if Assigned(FLastEditor) then
      FLastEditor.RemoveFreeNotification(Self);
    FLastEditor := AEditor;
    FLastEditor.FreeNotification(Self);
  end;
  if FOverlay.Parent <> AEditor then
    FOverlay.Parent := AEditor;

  FActiveColor := AColor;
  FOverlay.SetBounds(Max(0, CodeLeft), LineTop, Max(40, CodeRight - Max(0, CodeLeft)), Max(10, LineH));
  FOverlay.Visible := True;
  FOverlay.BringToFront;
  FProgress := 0.0;
  FOverlay.SetFlashState(FActiveColor, Round(EnsureRange(FOpacity, 10, 100) * 2.55));
  Start;
end;

procedure TTulipCopyFlashManager.HandleEditorKeyDown(const Editor: TWinControl;
  Key: Word; Shift: TShiftState; var Handled: Boolean);
begin
  if not FEnabled then
    Exit;

  if (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    if (Key = Ord('C')) or (Key = VK_INSERT) then
      TriggerFlash(Editor, FCopyColor)
    else if (Key = Ord('V')) or (Key = Ord('X')) then
      TriggerFlash(Editor, FPasteColor);
  end
  else if (ssShift in Shift) and (Key = VK_INSERT) then
    TriggerFlash(Editor, FPasteColor);
end;

{ IMotionDriver }

function TTulipCopyFlashManager.GetControl: TControl;
begin
  Result := FOverlay;
end;

procedure TTulipCopyFlashManager.AddPhase(const APhase: IMotionPhase);
begin
end;

procedure TTulipCopyFlashManager.ClearPhases;
begin
  Stop;
end;

procedure TTulipCopyFlashManager.Start;
var
  LDriver: IMotionDriver;
  LEngine: TFluentMotionEngine;
begin
  if FIsRunning then
    Exit;
  LEngine := TFluentMotionEngine.Instance;
  if Assigned(LEngine) and Supports(Self, IMotionDriver, LDriver) then
  begin
    FIsRunning := True;
    LEngine.RegisterDriver(LDriver);
  end;
end;

procedure TTulipCopyFlashManager.Stop;
var
  LDriver: IMotionDriver;
  LEngine: TFluentMotionEngine;
begin
  if not FIsRunning then
    Exit;
  FIsRunning := False;
  LEngine := TFluentMotionEngine.Instance;
  if Assigned(LEngine) and Supports(Self, IMotionDriver, LDriver) then
    LEngine.UnregisterDriver(LDriver);
end;

procedure TTulipCopyFlashManager.Reset;
begin
  Stop;
  FProgress := 1.0;
  if Assigned(FOverlay) then
    FOverlay.Visible := False;
end;

procedure TTulipCopyFlashManager.Pause;
begin
end;

procedure TTulipCopyFlashManager.Resume;
begin
end;

function TTulipCopyFlashManager.IsRunning: Boolean;
begin
  Result := FIsRunning;
end;

function TTulipCopyFlashManager.IsPaused: Boolean;
begin
  Result := False;
end;

procedure TTulipCopyFlashManager.Tick(const ADeltaTimeSec: Single);
var
  Dt, DurSec, EaseOut: Single;
  MaxAlpha, CurAlpha: Byte;
begin
  if not FIsRunning or not Assigned(FOverlay) or not Assigned(FOverlay.Parent) then
  begin
    Stop;
    Exit;
  end;

  Dt := EnsureRange(ADeltaTimeSec, 0.001, 0.05);
  DurSec := Max(0.10, FDurationMs / 1000.0);
  FProgress := FProgress + (Dt / DurSec);
  if FProgress >= 1.0 then
  begin
    FProgress := 1.0;
    FOverlay.Visible := False;
    Stop;
    Exit;
  end;

  EaseOut := Power(1.0 - FProgress, 2.0);
  MaxAlpha := Round(EnsureRange(FOpacity, 10, 100) * 2.55);
  CurAlpha := Round(MaxAlpha * EaseOut);
  FOverlay.SetFlashState(FActiveColor, CurAlpha);
end;

procedure TTulipCopyFlashManager.SetRepeatCount(const ACount: Integer);
begin
end;

procedure TTulipCopyFlashManager.SetAutoreverse(const AEnabled: Boolean);
begin
end;

procedure TTulipCopyFlashManager.SetSpeed(const ASpeed: Single);
begin
end;

function TTulipCopyFlashManager.GetSpeed: Single;
begin
  Result := 1.0;
end;

procedure TTulipCopyFlashManager.Seek(const AProgress: Single);
begin
end;

end.
