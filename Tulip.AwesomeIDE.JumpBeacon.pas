{*******************************************************************************
  TulipAwesomeIDE - Jump Beacon (Line Highlight Pulse on Large Caret Jumps)

  Unit:      Tulip.AwesomeIDE.JumpBeacon
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.JumpBeacon;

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
  Vcl.ExtCtrls,
  Vcl.Graphics,
  Vcl.Skia,
  ToolsAPI,
  ToolsAPI.Editor,
  Tulip.FluentMotion.VCL.Interfaces,
  Tulip.FluentMotion.VCL.Engine,
  Tulip.AwesomeIDE.Common;

type
  TTulipJumpBeaconOverlay = class(TTulipTransparentSkPaintBox)
  private
    FBeaconColor: TColor;
    FAlpha: Byte;
  protected
    procedure Draw(const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single); override;
  public
    procedure SetBeaconState(const AColor: TColor; const AAlpha: Byte);
  end;

  TTulipJumpBeaconManager = class(TComponent, IMotionDriver)
  private
    FOverlay: TTulipJumpBeaconOverlay;
    FTimer: TTimer;
    FLastEditor: TWinControl;
    FLastLogicalLine: Integer;
    FLastCaretY: Integer;
    FEnabled: Boolean;
    FMinJumpLines: Integer;
    FDurationMs: Integer;
    FOpacity: Integer;
    FBeaconColor: TColor;
    FProgress: Single;
    FIsRunning: Boolean;
    procedure SetEnabled(const Value: Boolean);
    procedure SetMinJumpLines(const Value: Integer);
    procedure SetDurationMs(const Value: Integer);
    procedure SetOpacity(const Value: Integer);
    procedure HandleCaretMoved(AEditor: TWinControl; const AX, AY: Integer);
    procedure OnPollTimer(Sender: TObject);
    procedure TriggerBeacon(AEditor: TWinControl; const ALineTop, ALineHeight, ACodeLeft, ACodeRight: Integer);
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
    property MinJumpLines: Integer read FMinJumpLines write SetMinJumpLines;
    property DurationMs: Integer read FDurationMs write SetDurationMs;
    property Opacity: Integer read FOpacity write SetOpacity;
    property BeaconColor: TColor read FBeaconColor write FBeaconColor;
  end;

implementation

{ TTulipJumpBeaconOverlay }

procedure TTulipJumpBeaconOverlay.SetBeaconState(const AColor: TColor; const AAlpha: Byte);
begin
  FBeaconColor := AColor;
  FAlpha := AAlpha;
  Invalidate;
end;

procedure TTulipJumpBeaconOverlay.Draw(const ACanvas: ISkCanvas;
  const ADest: TRectF; const AOpacity: Single);
var
  FillPaint, AccentPaint: ISkPaint;
  AccentRect: TRectF;
begin
  if FAlpha < 2 then
    Exit;

  FillPaint := TSkPaint.Create;
  FillPaint.Style := TSkPaintStyle.Fill;
  FillPaint.Shader := TSkShader.MakeGradientLinear(
    PointF(ADest.Left, ADest.Top),
    PointF(ADest.Right, ADest.Top),
    ColorToSkAlphaColor(FBeaconColor, FAlpha),
    ColorToSkAlphaColor(FBeaconColor, Round(FAlpha * 0.14)),
    TSkTileMode.Clamp
  );
  ACanvas.DrawRect(ADest, FillPaint);

  AccentRect := TRectF.Create(ADest.Left, ADest.Top, ADest.Left + 4, ADest.Bottom);
  AccentPaint := TSkPaint.Create;
  AccentPaint.Style := TSkPaintStyle.Fill;
  AccentPaint.Color := ColorToSkAlphaColor(FBeaconColor, Min(255, Round(FAlpha * 2.0)));
  ACanvas.DrawRect(AccentRect, AccentPaint);
end;

{ TTulipJumpBeaconManager }

constructor TTulipJumpBeaconManager.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FEnabled := True;
  FMinJumpLines := 5;
  FDurationMs := 450;
  FOpacity := 60;
  FBeaconColor := $00FF9E44;
  FLastLogicalLine := -1;
  FLastCaretY := -1;
  FProgress := 1.0;
  FIsRunning := False;
  LoadSettings;

  FOverlay := TTulipJumpBeaconOverlay.Create(Self);
  FOverlay.Visible := False;
  RegisterCaretMovedListener(HandleCaretMoved);

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 45;
  FTimer.OnTimer := OnPollTimer;
  FTimer.Enabled := True;
end;

destructor TTulipJumpBeaconManager.Destroy;
begin
  if Assigned(FTimer) then
    FTimer.Enabled := False;
  UnregisterCaretMovedListener(HandleCaretMoved);
  Stop;
  DetachOverlay;
  inherited Destroy;
end;

procedure TTulipJumpBeaconManager.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FLastEditor) then
  begin
    FLastEditor := nil;
    Stop;
    DetachOverlay;
  end;
end;

procedure TTulipJumpBeaconManager.SetMinJumpLines(const Value: Integer);
begin
  FMinJumpLines := EnsureRange(Value, 2, 30);
end;

procedure TTulipJumpBeaconManager.SetDurationMs(const Value: Integer);
begin
  FDurationMs := EnsureRange(Value, 150, 1200);
end;

procedure TTulipJumpBeaconManager.SetOpacity(const Value: Integer);
begin
  FOpacity := EnsureRange(Value, 10, 100);
end;

procedure TTulipJumpBeaconManager.LoadSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly(TULIP_IDE_REG_ROOT + 'JumpBeacon') then
    begin
      FEnabled := SafeRegReadBool(Reg, 'Enabled', FEnabled);
      FMinJumpLines := SafeRegReadInt(Reg, 'MinJumpLines', FMinJumpLines, 2, 30);
      FDurationMs := SafeRegReadInt(Reg, 'DurationMs', FDurationMs, 150, 1200);
      FOpacity := SafeRegReadInt(Reg, 'Opacity', FOpacity, 10, 100);
      FBeaconColor := SafeRegReadColor(Reg, 'BeaconColor', FBeaconColor);
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipJumpBeaconManager.SaveSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_WRITE);
  try
    try
      Reg.RootKey := HKEY_CURRENT_USER;
      if Reg.OpenKey(TULIP_IDE_REG_ROOT + 'JumpBeacon', True) then
      begin
        Reg.WriteBool('Enabled', FEnabled);
        Reg.WriteInteger('MinJumpLines', FMinJumpLines);
        Reg.WriteInteger('DurationMs', FDurationMs);
        Reg.WriteInteger('Opacity', FOpacity);
        Reg.WriteInteger('BeaconColor', Integer(FBeaconColor));
      end;
    except
      on E: ERegistryException do
        OutputDebugString(PChar('TulipAwesomeIDE JumpBeacon.SaveSettings error: ' + E.Message));
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipJumpBeaconManager.SetEnabled(const Value: Boolean);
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

procedure TTulipJumpBeaconManager.DetachOverlay;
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
  FLastLogicalLine := -1;
  FLastCaretY := -1;
end;

procedure TTulipJumpBeaconManager.TriggerBeacon(AEditor: TWinControl;
  const ALineTop, ALineHeight, ACodeLeft, ACodeRight: Integer);
var
  BarLeft, BarW: Integer;
begin
  if not Assigned(AEditor) or not AEditor.HandleAllocated then
    Exit;

  BarLeft := Max(0, ACodeLeft);
  BarW := Max(40, ACodeRight - BarLeft);
  if BarW <= 40 then
    BarW := Max(40, AEditor.ClientWidth - BarLeft);

  if FOverlay.Parent <> AEditor then
    FOverlay.Parent := AEditor;

  FOverlay.SetBounds(BarLeft, ALineTop, BarW, Max(10, ALineHeight));
  FOverlay.Visible := True;
  if Assigned(FOverlay.Parent) and (FOverlay.Parent.ControlCount > 0) and
     (FOverlay.Parent.Controls[FOverlay.Parent.ControlCount - 1] <> FOverlay) then
    FOverlay.BringToFront;
  FProgress := 0.0;
  FOverlay.SetBeaconState(FBeaconColor, Round(EnsureRange(FOpacity, 10, 100) * 2.55));
  Start;
end;

procedure TTulipJumpBeaconManager.HandleCaretMoved(AEditor: TWinControl;
  const AX, AY: Integer);
var
  LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine: Integer;
  LineJump, PxJump: Integer;
  ShouldTrigger: Boolean;
begin
  if not FEnabled or not Assigned(AEditor) then
    Exit;

  if not GetEditorLineMetrics(AEditor, AY, LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine) then
    Exit;

  if AEditor <> FLastEditor then
  begin
    ShouldTrigger := Assigned(FLastEditor);
    if Assigned(FLastEditor) then
      FLastEditor.RemoveFreeNotification(Self);
    FLastEditor := AEditor;
    FLastEditor.FreeNotification(Self);
    FLastLogicalLine := LogicalLine;
    FLastCaretY := LineTop;
    if ShouldTrigger then
      TriggerBeacon(AEditor, LineTop, LineH, CodeLeft, CodeRight);
    Exit;
  end;

  ShouldTrigger := False;
  if (LogicalLine > 0) and (FLastLogicalLine > 0) then
  begin
    LineJump := Abs(LogicalLine - FLastLogicalLine);
    if LineJump >= Max(2, FMinJumpLines) then
      ShouldTrigger := True;
  end
  else if FLastCaretY >= 0 then
  begin
    PxJump := Abs(LineTop - FLastCaretY);
    if PxJump >= (Max(2, FMinJumpLines) * Max(10, LineH)) then
      ShouldTrigger := True;
  end;

  FLastLogicalLine := LogicalLine;
  FLastCaretY := LineTop;

  if ShouldTrigger then
    TriggerBeacon(AEditor, LineTop, LineH, CodeLeft, CodeRight);
end;

procedure TTulipJumpBeaconManager.OnPollTimer(Sender: TObject);
var
  Editor: TWinControl;
  Pt: TPoint;
begin
  if not FEnabled then
    Exit;

  Editor := GetActiveEditControl;
  if not Assigned(Editor) then
  begin
    if Assigned(FLastEditor) and not FIsRunning then
      DetachOverlay;
    Exit;
  end;

  if Editor.HandleAllocated and (GetFocus = Editor.Handle) and GetCaretPos(Pt) then
    HandleCaretMoved(Editor, Pt.X, Pt.Y);
end;

{ IMotionDriver }

function TTulipJumpBeaconManager.GetControl: TControl;
begin
  Result := FOverlay;
end;

procedure TTulipJumpBeaconManager.AddPhase(const APhase: IMotionPhase);
begin
end;

procedure TTulipJumpBeaconManager.ClearPhases;
begin
  Stop;
end;

procedure TTulipJumpBeaconManager.Start;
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

procedure TTulipJumpBeaconManager.Stop;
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

procedure TTulipJumpBeaconManager.Reset;
begin
  Stop;
  FProgress := 1.0;
  if Assigned(FOverlay) then
    FOverlay.Visible := False;
end;

procedure TTulipJumpBeaconManager.Pause;
begin
end;

procedure TTulipJumpBeaconManager.Resume;
begin
end;

function TTulipJumpBeaconManager.IsRunning: Boolean;
begin
  Result := FIsRunning;
end;

function TTulipJumpBeaconManager.IsPaused: Boolean;
begin
  Result := False;
end;

procedure TTulipJumpBeaconManager.Tick(const ADeltaTimeSec: Single);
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
  DurSec := Max(0.15, FDurationMs / 1000.0);
  FProgress := FProgress + (Dt / DurSec);
  if FProgress >= 1.0 then
  begin
    FProgress := 1.0;
    FOverlay.Visible := False;
    Stop;
    Exit;
  end;

  EaseOut := Power(1.0 - FProgress, 2.2);
  MaxAlpha := Round(EnsureRange(FOpacity, 10, 100) * 2.55);
  CurAlpha := Round(MaxAlpha * EaseOut);
  FOverlay.SetBeaconState(FBeaconColor, CurAlpha);
end;

procedure TTulipJumpBeaconManager.SetRepeatCount(const ACount: Integer);
begin
end;

procedure TTulipJumpBeaconManager.SetAutoreverse(const AEnabled: Boolean);
begin
end;

procedure TTulipJumpBeaconManager.SetSpeed(const ASpeed: Single);
begin
end;

function TTulipJumpBeaconManager.GetSpeed: Single;
begin
  Result := 1.0;
end;

procedure TTulipJumpBeaconManager.Seek(const AProgress: Single);
begin
end;

end.
