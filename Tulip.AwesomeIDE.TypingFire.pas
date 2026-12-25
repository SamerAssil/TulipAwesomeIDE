{*******************************************************************************
  TulipAwesomeIDE - Typing Fire (End-of-Line Flame + Enter Line Shockwave Burst)

  Unit:      Tulip.AwesomeIDE.TypingFire
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.TypingFire;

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
  TTulipFireParticle = record
    X, Y: Single;
    VX, VY: Single;
    Size: Single;
    Life: Single;
    MaxLife: Single;
    Hue: Single; // 0 = yellow/white, 0.5 = orange, 1 = deep red
  end;

  { Reusable Skia flame + shockwave renderer }
  TTulipFireRenderer = class
  public
    class procedure DrawFlame(const ACanvas: ISkCanvas; const ABaseX, ABaseY,
      ALineHeight, AHeat, ATime, ASizeScale: Single;
      const AParticles: array of TTulipFireParticle); static;
    class procedure DrawBurst(const ACanvas: ISkCanvas; const ALineRect: TRectF;
      const AOriginX, AProgress: Single;
      const AParticles: array of TTulipFireParticle); static;
  end;

  TTulipTypingFireNotifier = class(TNTACodeEditorNotifier)
  protected
    function AllowedEvents: TCodeEditorEvents; override;
  end;

  TTulipTypingFireOverlay = class(TTulipTransparentSkPaintBox)
  private
    FHeat: Single;
    FTime: Single;
    FLineHeight: Single;
    FSizeScale: Single;
    FAnchorX: Single;
    FAnchorY: Single;
    FParticles: TArray<TTulipFireParticle>;
  protected
    procedure Draw(const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single); override;
  public
    procedure UpdateFlame(const AHeat, ATime, ALineHeight, ASizeScale, AAnchorX, AAnchorY: Single;
      const AParticles: TArray<TTulipFireParticle>);
  end;

  TTulipFireBurstOverlay = class(TTulipTransparentSkPaintBox)
  private
    FOriginX: Single;
    FProgress: Single;
    FParticles: TArray<TTulipFireParticle>;
  protected
    procedure Draw(const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single); override;
  public
    procedure UpdateBurst(const AOriginX, AProgress: Single;
      const AParticles: TArray<TTulipFireParticle>);
  end;

  TTulipTypingFireManager = class(TComponent, IMotionDriver)
  private
    FFlameOverlay: TTulipTypingFireOverlay;
    FBurstOverlay: TTulipFireBurstOverlay;
    FNotifierIndex: Integer;
    FActiveEditor: TWinControl;
    FHeat: Single;
    FTime: Single;
    FLastKeyAgeSec: Single;
    FLineTop: Integer;
    FLineHeight: Integer;
    FLineEndX: Integer;
    FCodeLeft: Integer;
    FCodeRight: Integer;
    FCaretX: Integer;
    FFlameParticles: TArray<TTulipFireParticle>;
    FBurstParticles: TArray<TTulipFireParticle>;
    FBurstActive: Boolean;
    FBurstProgress: Single;
    FBurstOriginLocalX: Single;
    FIsRunning: Boolean;
    { Sliding speed window (last 2.5 seconds) }
    FKeyTicks: array[0..127] of UInt64;
    FKeyCount: Integer;
    FKeyHead: Integer;
    FIgnited: Boolean;
    { Settings }
    FEnabled: Boolean;
    FBurstOnEnter: Boolean;
    FIgnitionCPS: Integer;    // 3..12 chars/sec (~36..144 WPM)
    FMinBurstChars: Integer;  // 8..45 sustained chars in window
    FBurstThreshold: Integer; // 20..100 %
    FFlameSize: Integer;      // 1..10
    procedure SetEnabled(const Value: Boolean);
    procedure SetIgnitionCPS(const Value: Integer);
    procedure SetMinBurstChars(const Value: Integer);
    procedure SetBurstThreshold(const Value: Integer);
    procedure SetFlameSize(const Value: Integer);
    procedure RegisterNotifier;
    procedure UnregisterNotifier;
    procedure RecordKeystrokeTick(const ANow: UInt64);
    procedure ClearKeystrokeTicks;
    function ComputeSustainedSpeed(const ANow: UInt64; out ACountInWindow: Integer;
      out ACPS: Single): Boolean;
    procedure HandleEditorKeyDown(const Editor: TWinControl; Key: Word;
      Shift: TShiftState; var Handled: Boolean);
    procedure RefreshEditorMetrics(AEditor: TWinControl);
    procedure SpawnFlameSparks(ACount: Integer);
    procedure SpawnBurstSparks(const AOriginLocalX, ALineH: Single);
    procedure TriggerBurst(AEditor: TWinControl);
    procedure PositionFlameOverlay(AEditor: TWinControl);
    procedure DetachOverlays;
    procedure StepParticles(var AParticles: TArray<TTulipFireParticle>; const ADt, AGravity: Single);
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
    property BurstOnEnter: Boolean read FBurstOnEnter write FBurstOnEnter;
    property IgnitionCPS: Integer read FIgnitionCPS write SetIgnitionCPS;
    property MinBurstChars: Integer read FMinBurstChars write SetMinBurstChars;
    property BurstThreshold: Integer read FBurstThreshold write SetBurstThreshold;
    property FlameSize: Integer read FFlameSize write SetFlameSize;
  end;

implementation

const
  FLAME_PAD_X = 36;
  FLAME_PAD_TOP = 64;
  FLAME_PAD_BOTTOM = 16;
  BURST_PAD_Y = 22;
  BURST_DURATION_SEC = 0.46;

function FireColor(const AHue: Single; const AAlpha: Byte): TAlphaColor;
var
  T: Single;
  R, G, B: Byte;
begin
  T := EnsureRange(AHue, 0.0, 1.0);
  if T < 0.35 then
  begin
    // White-yellow hot core -> Golden yellow
    R := 255;
    G := Round(255 - (T / 0.35) * 45);
    B := Round(220 - (T / 0.35) * 195);
  end
  else if T < 0.72 then
  begin
    // Golden yellow -> Vivid orange
    R := 255;
    G := Round(210 - ((T - 0.35) / 0.37) * 120);
    B := Round(25 - ((T - 0.35) / 0.37) * 20);
  end
  else
  begin
    // Vivid orange -> Deep fiery crimson
    R := Round(255 - ((T - 0.72) / 0.28) * 55);
    G := Round(90 - ((T - 0.72) / 0.28) * 70);
    B := 5;
  end;

  Result := TAlphaColorF.Create(R / 255, G / 255, B / 255, AAlpha / 255).ToAlphaColor;
end;

{ TTulipFireRenderer }

class procedure TTulipFireRenderer.DrawFlame(const ACanvas: ISkCanvas;
  const ABaseX, ABaseY, ALineHeight, AHeat, ATime, ASizeScale: Single;
  const AParticles: array of TTulipFireParticle);
  function BuildTeardropPath(const CX, BottomY, H, R, TipSway: Single): ISkPath;
  var
    B: ISkPathBuilder;
    ArcRect: TRectF;
    TipY, MidY, LeftX, RightX: Single;
  begin
    B := TSkPathBuilder.Create;
    MidY := BottomY - R;
    TipY := BottomY - H;
    LeftX := CX - R;
    RightX := CX + R;
    ArcRect := TRectF.Create(LeftX, MidY - R, RightX, BottomY);

    // Smooth circular rounded bottom (left -> bottom -> right)
    B.MoveTo(LeftX, MidY);
    B.ArcTo(ArcRect, 180, -180, False);

    // Taper smoothly upward from the rounded base to a flickering flame tip
    B.CubicTo(
      RightX, MidY - H * 0.28,
      CX + R * 0.45 + TipSway * 0.45, TipY + H * 0.26,
      CX + TipSway, TipY
    );
    B.CubicTo(
      CX - R * 0.45 + TipSway * 0.45, TipY + H * 0.26,
      LeftX, MidY - H * 0.28,
      LeftX, MidY
    );
    B.Close;
    Result := B.Detach;
  end;
var
  Heat, HeatCurve, MaxFlameH, FlameH, Radius, InnerH, InnerR: Single;
  Flicker, Sway, GlowRadius: Single;
  HaloPaint, OuterPaint, MidPaint, CorePaint, SparkPaint: ISkPaint;
  OuterPath, InnerPath: ISkPath;
  I: Integer;
  AlphaF: Single;
  CenterPt: TPointF;
begin
  Heat := EnsureRange(AHeat, 0.0, 1.0);
  if Heat < 0.02 then
    Exit;

  // Cap maximum flame height strictly to ALineHeight, and start very tiny at low heat
  MaxFlameH := ALineHeight * (0.55 + (EnsureRange(ASizeScale, 1.0, 10.0) / 10.0) * 0.45);
  HeatCurve := Power(Heat, 1.45);
  Flicker := 1.0 + (Sin(ATime * 18.0) * 0.08 + Sin(ATime * 29.0) * 0.05) * EnsureRange(Heat * 1.2, 0.0, 1.0);
  FlameH := Min(ALineHeight, Max(2.2, HeatCurve * MaxFlameH * Flicker));
  Radius := Max(1.1, FlameH * 0.34);
  Sway := Sin(ATime * 11.0) * (FlameH * 0.10) * Heat;

  // 1. Soft atmospheric fiery halo (circular, proportional to tiny..full flame)
  CenterPt := PointF(ABaseX, ABaseY - Radius);
  GlowRadius := Max(3.5, FlameH * 0.78);
  HaloPaint := TSkPaint.Create;
  HaloPaint.Style := TSkPaintStyle.Fill;
  HaloPaint.AntiAlias := True;
  HaloPaint.MaskFilter := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, Max(1.5, FlameH * 0.26));
  HaloPaint.Shader := TSkShader.MakeGradientRadial(
    CenterPt,
    GlowRadius,
    [FireColor(0.55, Round(EnsureRange(Heat * 1.2, 0.2, 1.0) * 145)), FireColor(0.95, 0)],
    [0.0, 1.0],
    TSkTileMode.Clamp
  );
  ACanvas.DrawCircle(CenterPt, GlowRadius, HaloPaint);

  // 2. Outer teardrop flame (rounded circular bottom + tapering tip)
  OuterPath := BuildTeardropPath(ABaseX, ABaseY, FlameH, Radius, Sway);
  OuterPaint := TSkPaint.Create;
  OuterPaint.Style := TSkPaintStyle.Fill;
  OuterPaint.AntiAlias := True;
  OuterPaint.Shader := TSkShader.MakeGradientLinear(
    PointF(ABaseX, ABaseY),
    PointF(ABaseX, ABaseY - FlameH),
    [FireColor(0.45, Round(235 * EnsureRange(Heat * 1.6, 0.35, 1.0))),
     FireColor(0.88, Round(210 * EnsureRange(Heat * 1.4, 0.25, 1.0)))],
    [0.0, 1.0],
    TSkTileMode.Clamp
  );
  ACanvas.DrawPath(OuterPath, OuterPaint);

  // 3. Inner golden-yellow teardrop flame
  InnerH := FlameH * 0.64;
  InnerR := Radius * 0.58;
  InnerPath := BuildTeardropPath(ABaseX, ABaseY - Max(0.6, Radius * 0.14), InnerH, InnerR, Sway * 0.45);
  MidPaint := TSkPaint.Create;
  MidPaint.Style := TSkPaintStyle.Fill;
  MidPaint.AntiAlias := True;
  MidPaint.Shader := TSkShader.MakeGradientLinear(
    PointF(ABaseX, ABaseY),
    PointF(ABaseX, ABaseY - InnerH),
    [FireColor(0.05, Round(255 * EnsureRange(Heat * 1.6, 0.45, 1.0))),
     FireColor(0.42, Round(220 * EnsureRange(Heat * 1.4, 0.30, 1.0)))],
    [0.0, 1.0],
    TSkTileMode.Clamp
  );
  ACanvas.DrawPath(InnerPath, MidPaint);

  // 4. Tiny white-hot circular heart at the rounded bottom
  CorePaint := TSkPaint.Create;
  CorePaint.Style := TSkPaintStyle.Fill;
  CorePaint.AntiAlias := True;
  CorePaint.Color := FireColor(0.0, Round(250 * EnsureRange(Heat * 1.8, 0.45, 1.0)));
  ACanvas.DrawCircle(
    PointF(ABaseX, ABaseY - Radius * 0.68),
    Max(0.7, Radius * 0.34),
    CorePaint
  );

  // 5. Rising ember sparks
  SparkPaint := TSkPaint.Create;
  SparkPaint.Style := TSkPaintStyle.Fill;
  SparkPaint.AntiAlias := True;
  for I := 0 to High(AParticles) do
  begin
    if AParticles[I].Life <= 0 then
      Continue;
    AlphaF := EnsureRange(AParticles[I].Life / Max(0.01, AParticles[I].MaxLife), 0.0, 1.0);
    SparkPaint.Color := FireColor(AParticles[I].Hue, Round(AlphaF * 255));
    ACanvas.DrawCircle(
      ABaseX + AParticles[I].X,
      ABaseY + AParticles[I].Y,
      Max(0.6, AParticles[I].Size * AlphaF),
      SparkPaint
    );
  end;
end;

class procedure TTulipFireRenderer.DrawBurst(const ACanvas: ISkCanvas;
  const ALineRect: TRectF; const AOriginX, AProgress: Single;
  const AParticles: array of TTulipFireParticle);
var
  Prog, EaseOut, Fade, MaxDistL, MaxDistR, LeftEdge, RightEdge, MidY, LineH: Single;
  WaveRect, CoreRect: TRectF;
  GlowPaint, WavePaint, CorePaint, FlarePaint, SparkPaint: ISkPaint;
  I: Integer;
  AlphaF: Single;
begin
  Prog := EnsureRange(AProgress, 0.0, 1.0);
  if Prog >= 1.0 then
    Exit;

  // Ultra-fast outward expansion, smooth fiery fade
  EaseOut := 1.0 - Power(1.0 - Prog, 3.2);
  Fade := Power(1.0 - Prog, 1.55);
  MidY := (ALineRect.Top + ALineRect.Bottom) * 0.5;
  LineH := Max(10.0, ALineRect.Height);

  MaxDistL := Max(20.0, AOriginX - ALineRect.Left);
  MaxDistR := Max(20.0, ALineRect.Right - AOriginX);

  LeftEdge := AOriginX - MaxDistL * EaseOut;
  RightEdge := AOriginX + MaxDistR * EaseOut;

  // 1. Wide blurred crimson/orange shockwave glow sweeping the entire line
  WaveRect := TRectF.Create(LeftEdge, ALineRect.Top - 6.0 * Fade, RightEdge, ALineRect.Bottom + 6.0 * Fade);
  GlowPaint := TSkPaint.Create;
  GlowPaint.Style := TSkPaintStyle.Fill;
  GlowPaint.AntiAlias := True;
  GlowPaint.MaskFilter := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 9.0 + Prog * 6.0);
  GlowPaint.Shader := TSkShader.MakeGradientLinear(
    PointF(LeftEdge, MidY),
    PointF(RightEdge, MidY),
    [FireColor(0.82, Round(235 * Fade)),
     FireColor(0.35, Round(255 * Fade)),
     FireColor(0.05, Round(245 * Fade)),
     FireColor(0.35, Round(255 * Fade)),
     FireColor(0.82, Round(235 * Fade))],
    [0.0, 0.2, 0.5, 0.8, 1.0],
    TSkTileMode.Clamp
  );
  ACanvas.DrawRoundRect(WaveRect, 8, 8, GlowPaint);

  // 2. Crisp blazing inner band covering the line
  WavePaint := TSkPaint.Create;
  WavePaint.Style := TSkPaintStyle.Fill;
  WavePaint.AntiAlias := True;
  WavePaint.Shader := TSkShader.MakeGradientLinear(
    PointF(LeftEdge, MidY),
    PointF(RightEdge, MidY),
    [FireColor(0.75, Round(200 * Fade)),
     FireColor(0.28, Round(210 * Fade)),
     FireColor(0.0, Round(230 * Fade)),
     FireColor(0.28, Round(210 * Fade)),
     FireColor(0.75, Round(200 * Fade))],
    [0.0, 0.22, 0.5, 0.78, 1.0],
    TSkTileMode.Clamp
  );
  ACanvas.DrawRoundRect(TRectF.Create(LeftEdge, ALineRect.Top, RightEdge, ALineRect.Bottom), 5, 5, WavePaint);

  // 3. White-hot center streak blasting horizontally
  CoreRect := TRectF.Create(
    LeftEdge + 6,
    MidY - LineH * 0.18 * Fade,
    RightEdge - 6,
    MidY + LineH * 0.18 * Fade
  );
  if CoreRect.Right > CoreRect.Left then
  begin
    CorePaint := TSkPaint.Create;
    CorePaint.Style := TSkPaintStyle.Fill;
    CorePaint.AntiAlias := True;
    CorePaint.MaskFilter := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 2.2);
    CorePaint.Color := FireColor(0.0, Round(250 * Fade));
    ACanvas.DrawRoundRect(CoreRect, 3, 3, CorePaint);
  end;

  // 4. Twin leading edge shockwave flares (racing left & right)
  FlarePaint := TSkPaint.Create;
  FlarePaint.Style := TSkPaintStyle.Fill;
  FlarePaint.AntiAlias := True;
  FlarePaint.MaskFilter := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 4.5);
  FlarePaint.Color := FireColor(0.08, Round(255 * Fade));
  ACanvas.DrawOval(
    TRectF.Create(LeftEdge - 10, ALineRect.Top - 5, LeftEdge + 12, ALineRect.Bottom + 5),
    FlarePaint
  );
  ACanvas.DrawOval(
    TRectF.Create(RightEdge - 12, ALineRect.Top - 5, RightEdge + 10, ALineRect.Bottom + 5),
    FlarePaint
  );

  // 5. Flying horizontal ember sparks from the blast origin
  SparkPaint := TSkPaint.Create;
  SparkPaint.Style := TSkPaintStyle.Fill;
  SparkPaint.AntiAlias := True;
  for I := 0 to High(AParticles) do
  begin
    if AParticles[I].Life <= 0 then
      Continue;
    AlphaF := EnsureRange(AParticles[I].Life / Max(0.01, AParticles[I].MaxLife), 0.0, 1.0);
    SparkPaint.Color := FireColor(AParticles[I].Hue, Round(AlphaF * 255));
    ACanvas.DrawCircle(
      AOriginX + AParticles[I].X,
      MidY + AParticles[I].Y,
      Max(1.0, AParticles[I].Size * AlphaF),
      SparkPaint
    );
  end;
end;

{ TTulipTypingFireNotifier }

function TTulipTypingFireNotifier.AllowedEvents: TCodeEditorEvents;
begin
  Result := [cevKeyboardEvents];
end;

{ TTulipTypingFireOverlay }

procedure TTulipTypingFireOverlay.UpdateFlame(const AHeat, ATime, ALineHeight,
  ASizeScale, AAnchorX, AAnchorY: Single; const AParticles: TArray<TTulipFireParticle>);
begin
  FHeat := AHeat;
  FTime := ATime;
  FLineHeight := ALineHeight;
  FSizeScale := ASizeScale;
  FAnchorX := AAnchorX;
  FAnchorY := AAnchorY;
  FParticles := AParticles;
  Invalidate;
end;

procedure TTulipTypingFireOverlay.Draw(const ACanvas: ISkCanvas;
  const ADest: TRectF; const AOpacity: Single);
begin
  TTulipFireRenderer.DrawFlame(
    ACanvas, FAnchorX, FAnchorY, FLineHeight, FHeat, FTime, FSizeScale, FParticles);
end;

{ TTulipFireBurstOverlay }

procedure TTulipFireBurstOverlay.UpdateBurst(const AOriginX, AProgress: Single;
  const AParticles: TArray<TTulipFireParticle>);
begin
  FOriginX := AOriginX;
  FProgress := AProgress;
  FParticles := AParticles;
  Invalidate;
end;

procedure TTulipFireBurstOverlay.Draw(const ACanvas: ISkCanvas;
  const ADest: TRectF; const AOpacity: Single);
var
  LineR: TRectF;
begin
  LineR := TRectF.Create(ADest.Left, ADest.Top + BURST_PAD_Y, ADest.Right, ADest.Bottom - BURST_PAD_Y);
  TTulipFireRenderer.DrawBurst(ACanvas, LineR, FOriginX, FProgress, FParticles);
end;

{ TTulipTypingFireManager }

constructor TTulipTypingFireManager.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FNotifierIndex := -1;
  FEnabled := True;
  FBurstOnEnter := True;
  FIgnitionCPS := 6;      // ~72 WPM sustained speed required to ignite
  FMinBurstChars := 20;   // Must sustain typing for at least 20 chars in window
  FBurstThreshold := 50;
  FFlameSize := 8;
  FLineHeight := 18;
  FHeat := 0.0;
  FTime := 0.0;
  FLastKeyAgeSec := 0.0;
  FBurstActive := False;
  FBurstProgress := 1.0;
  FIsRunning := False;
  ClearKeystrokeTicks;
  SetLength(FFlameParticles, 28);
  SetLength(FBurstParticles, 42);
  LoadSettings;

  FFlameOverlay := TTulipTypingFireOverlay.Create(Self);
  FFlameOverlay.Visible := False;
  FBurstOverlay := TTulipFireBurstOverlay.Create(Self);
  FBurstOverlay.Visible := False;

  RegisterNotifier;
end;

destructor TTulipTypingFireManager.Destroy;
begin
  UnregisterNotifier;
  Stop;
  DetachOverlays;
  inherited Destroy;
end;

procedure TTulipTypingFireManager.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FActiveEditor) then
  begin
    FActiveEditor := nil;
    Reset;
  end;
end;

procedure TTulipTypingFireManager.SetIgnitionCPS(const Value: Integer);
begin
  FIgnitionCPS := EnsureRange(Value, 3, 12);
end;

procedure TTulipTypingFireManager.SetMinBurstChars(const Value: Integer);
begin
  FMinBurstChars := EnsureRange(Value, 8, 45);
end;

procedure TTulipTypingFireManager.SetBurstThreshold(const Value: Integer);
begin
  FBurstThreshold := EnsureRange(Value, 20, 100);
end;

procedure TTulipTypingFireManager.SetFlameSize(const Value: Integer);
begin
  FFlameSize := EnsureRange(Value, 1, 10);
end;

procedure TTulipTypingFireManager.LoadSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly(TULIP_IDE_REG_ROOT + 'TypingFire') then
    begin
      FEnabled := SafeRegReadBool(Reg, 'Enabled', FEnabled);
      FBurstOnEnter := SafeRegReadBool(Reg, 'BurstOnEnter', FBurstOnEnter);
      FIgnitionCPS := SafeRegReadInt(Reg, 'IgnitionCPS', FIgnitionCPS, 3, 12);
      FMinBurstChars := SafeRegReadInt(Reg, 'MinBurstChars', FMinBurstChars, 8, 45);
      FBurstThreshold := SafeRegReadInt(Reg, 'BurstThreshold', FBurstThreshold, 20, 100);
      FFlameSize := SafeRegReadInt(Reg, 'FlameSize', FFlameSize, 1, 10);
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipTypingFireManager.SaveSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_WRITE);
  try
    try
      Reg.RootKey := HKEY_CURRENT_USER;
      if Reg.OpenKey(TULIP_IDE_REG_ROOT + 'TypingFire', True) then
      begin
        Reg.WriteBool('Enabled', FEnabled);
        Reg.WriteBool('BurstOnEnter', FBurstOnEnter);
        Reg.WriteInteger('IgnitionCPS', FIgnitionCPS);
        Reg.WriteInteger('MinBurstChars', FMinBurstChars);
        Reg.WriteInteger('BurstThreshold', FBurstThreshold);
        Reg.WriteInteger('FlameSize', FFlameSize);
      end;
    except
      on E: ERegistryException do
        OutputDebugString(PChar('TulipAwesomeIDE TypingFire.SaveSettings error: ' + E.Message));
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipTypingFireManager.SetEnabled(const Value: Boolean);
begin
  if FEnabled = Value then
    Exit;
  FEnabled := Value;
  if not FEnabled then
    Reset;
end;

procedure TTulipTypingFireManager.RegisterNotifier;
var
  EditorServices: INTACodeEditorServices;
  Notifier: TTulipTypingFireNotifier;
begin
  if Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
  begin
    Notifier := TTulipTypingFireNotifier.Create;
    Notifier.OnEditorKeyDown := HandleEditorKeyDown;
    FNotifierIndex := EditorServices.AddEditorEventsNotifier(Notifier);
  end;
end;

procedure TTulipTypingFireManager.UnregisterNotifier;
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

procedure TTulipTypingFireManager.DetachOverlays;
begin
  if Assigned(FActiveEditor) then
  begin
    FActiveEditor.RemoveFreeNotification(Self);
    FActiveEditor := nil;
  end;
  if Assigned(FFlameOverlay) then
  begin
    FFlameOverlay.Visible := False;
    FFlameOverlay.Parent := nil;
  end;
  if Assigned(FBurstOverlay) then
  begin
    FBurstOverlay.Visible := False;
    FBurstOverlay.Parent := nil;
  end;
end;

procedure TTulipTypingFireManager.RefreshEditorMetrics(AEditor: TWinControl);
var
  Pt: TPoint;
  LogicalLine: Integer;
begin
  if not Assigned(AEditor) or not AEditor.HandleAllocated then
    Exit;
  if GetFocus <> AEditor.Handle then
    Exit;
  if GetCaretPos(Pt) then
  begin
    FCaretX := Pt.X;
    GetEditorLineMetrics(AEditor, Pt.Y, FLineTop, FLineHeight, FLineEndX,
      FCodeLeft, FCodeRight, LogicalLine);
    // Guarantee the fire stays at the end of the line (at least caret X if line grew before paint)
    if FLineEndX < Pt.X then
      FLineEndX := Pt.X;
  end;
end;

procedure TTulipTypingFireManager.PositionFlameOverlay(AEditor: TWinControl);
var
  BaseX, BaseY, W, H, LeftPos, TopPos: Integer;
  PadTop: Integer;
begin
  if not Assigned(AEditor) or not Assigned(FFlameOverlay) then
    Exit;

  PadTop := Round(FLAME_PAD_TOP * Max(1.0, FLineHeight / 18.0));
  // Keep a generous gap after the end of the line (scales cleanly with zoom)
  BaseX := FLineEndX + Round(Max(32, FLineHeight * 1.9));
  BaseY := FLineTop + FLineHeight - 1;
  W := FLAME_PAD_X * 2;
  H := PadTop + FLAME_PAD_BOTTOM;
  LeftPos := BaseX - FLAME_PAD_X;
  TopPos := BaseY - PadTop;

  if FFlameOverlay.Parent <> AEditor then
    FFlameOverlay.Parent := AEditor;

  FFlameOverlay.SetBounds(LeftPos, TopPos, W, H);
  if FHeat > 0.02 then
  begin
    if not FFlameOverlay.Visible then
      FFlameOverlay.Visible := True;
    if Assigned(FFlameOverlay.Parent) and (FFlameOverlay.Parent.ControlCount > 0) and
       (FFlameOverlay.Parent.Controls[FFlameOverlay.Parent.ControlCount - 1] <> FFlameOverlay) then
      FFlameOverlay.BringToFront;
  end;
end;

procedure TTulipTypingFireManager.SpawnFlameSparks(ACount: Integer);
var
  I, Spawned: Integer;
begin
  Spawned := 0;
  for I := 0 to High(FFlameParticles) do
  begin
    if FFlameParticles[I].Life <= 0 then
    begin
      FFlameParticles[I].X := (Random * 14.0 - 7.0) * (0.6 + FHeat);
      FFlameParticles[I].Y := -Random * 6.0;
      FFlameParticles[I].VX := (Random * 26.0 - 13.0);
      FFlameParticles[I].VY := -(35.0 + Random * (55.0 + FHeat * 60.0));
      FFlameParticles[I].Size := 1.4 + Random * (1.8 + FHeat * 2.0);
      FFlameParticles[I].MaxLife := 0.25 + Random * 0.45;
      FFlameParticles[I].Life := FFlameParticles[I].MaxLife;
      FFlameParticles[I].Hue := Random * 0.75;
      Inc(Spawned);
      if Spawned >= ACount then
        Break;
    end;
  end;
end;

procedure TTulipTypingFireManager.SpawnBurstSparks(const AOriginLocalX, ALineH: Single);
var
  I: Integer;
  Dir: Single;
begin
  for I := 0 to High(FBurstParticles) do
  begin
    if (I mod 2) = 0 then
      Dir := 1.0
    else
      Dir := -1.0;
    FBurstParticles[I].X := Dir * Random * 16.0;
    FBurstParticles[I].Y := (Random - 0.5) * ALineH * 1.1;
    FBurstParticles[I].VX := Dir * (140.0 + Random * 580.0);
    FBurstParticles[I].VY := (Random - 0.5) * 90.0;
    FBurstParticles[I].Size := 1.8 + Random * 3.2;
    FBurstParticles[I].MaxLife := 0.22 + Random * 0.26;
    FBurstParticles[I].Life := FBurstParticles[I].MaxLife;
    FBurstParticles[I].Hue := Random * 0.7;
  end;
end;

procedure TTulipTypingFireManager.TriggerBurst(AEditor: TWinControl);
var
  BurstLeft, BurstW: Integer;
begin
  if not Assigned(AEditor) or not AEditor.HandleAllocated then
    Exit;

  BurstLeft := Max(0, FCodeLeft);
  BurstW := Max(80, FCodeRight - BurstLeft);
  if BurstW <= 80 then
    BurstW := Max(80, AEditor.ClientWidth - BurstLeft);

  if FBurstOverlay.Parent <> AEditor then
    FBurstOverlay.Parent := AEditor;

  FBurstOriginLocalX := EnsureRange(FCaretX - BurstLeft, 0, BurstW);
  FBurstOverlay.SetBounds(BurstLeft, FLineTop - BURST_PAD_Y, BurstW,
    Max(10, FLineHeight) + (BURST_PAD_Y * 2));
  FBurstOverlay.Visible := True;
  FBurstOverlay.BringToFront;
  FBurstActive := True;
  FBurstProgress := 0.0;
  SpawnBurstSparks(FBurstOriginLocalX, FLineHeight);
  // Keep a small residual ember heat after burst
  FHeat := FHeat * 0.30;
  Start;
end;

procedure TTulipTypingFireManager.StepParticles(var AParticles: TArray<TTulipFireParticle>;
  const ADt, AGravity: Single);
var
  I: Integer;
begin
  for I := 0 to High(AParticles) do
  begin
    if AParticles[I].Life > 0 then
    begin
      AParticles[I].Life := AParticles[I].Life - ADt;
      AParticles[I].X := AParticles[I].X + AParticles[I].VX * ADt;
      AParticles[I].Y := AParticles[I].Y + AParticles[I].VY * ADt;
      AParticles[I].VY := AParticles[I].VY + AGravity * ADt;
    end;
  end;
end;

procedure TTulipTypingFireManager.ClearKeystrokeTicks;
begin
  FKeyCount := 0;
  FKeyHead := 0;
  FIgnited := False;
end;

procedure TTulipTypingFireManager.RecordKeystrokeTick(const ANow: UInt64);
begin
  FKeyTicks[FKeyHead] := ANow;
  FKeyHead := (FKeyHead + 1) and 127;
  if FKeyCount < 128 then
    Inc(FKeyCount);
end;

function TTulipTypingFireManager.ComputeSustainedSpeed(const ANow: UInt64;
  out ACountInWindow: Integer; out ACPS: Single): Boolean;
const
  WINDOW_MS = 2500;
var
  I, Idx: Integer;
  AgeMs: UInt64;
  LastTick: UInt64;
begin
  ACountInWindow := 0;
  ACPS := 0.0;
  if FKeyCount = 0 then
    Exit(False);

  // If the user paused for > 1.0s, break the burst immediately
  LastTick := FKeyTicks[(FKeyHead - 1 + 128) and 127];
  if (ANow < LastTick) or ((ANow - LastTick) > 1000) then
    Exit(False);

  for I := 0 to FKeyCount - 1 do
  begin
    Idx := (FKeyHead - 1 - I + 128) and 127;
    if ANow < FKeyTicks[Idx] then
      Continue;
    AgeMs := ANow - FKeyTicks[Idx];
    if AgeMs <= WINDOW_MS then
      Inc(ACountInWindow)
    else
      Break;
  end;

  ACPS := ACountInWindow / (WINDOW_MS / 1000.0);
  Result := (ACountInWindow >= FMinBurstChars) and (ACPS >= FIgnitionCPS);
end;

procedure TTulipTypingFireManager.HandleEditorKeyDown(const Editor: TWinControl;
  Key: Word; Shift: TShiftState; var Handled: Boolean);
var
  NowTick: UInt64;
  CountInWin: Integer;
  CPS: Single;
begin
  if not FEnabled or not Assigned(Editor) then
    Exit;

  if (ssCtrl in Shift) or (ssAlt in Shift) then
    Exit;

  case Key of
    VK_SHIFT, VK_CONTROL, VK_MENU, VK_LWIN, VK_RWIN,
    VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN,
    VK_HOME, VK_END, VK_PRIOR, VK_NEXT,
    VK_ESCAPE, VK_CAPITAL, VK_NUMLOCK,
    VK_F1..VK_F12:
      Exit;
  end;

  if FActiveEditor <> Editor then
  begin
    if Assigned(FActiveEditor) then
      FActiveEditor.RemoveFreeNotification(Self);
    FActiveEditor := Editor;
    FActiveEditor.FreeNotification(Self);
  end;
  RefreshEditorMetrics(Editor);

  // Trigger dramatic horizontal line burst when pressing Enter at high sustained heat
  if (Key = VK_RETURN) and FBurstOnEnter and FIgnited and
     (FHeat >= (EnsureRange(FBurstThreshold, 20, 100) / 100.0)) then
  begin
    TriggerBurst(Editor);
    ClearKeystrokeTicks;
    Exit;
  end;

  NowTick := GetTickCount64;
  RecordKeystrokeTick(NowTick);
  FLastKeyAgeSec := 0.0;

  if ComputeSustainedSpeed(NowTick, CountInWin, CPS) then
  begin
    if not FIgnited then
    begin
      FIgnited := True;
      // Start tiny on ignition
      FHeat := Max(FHeat, 0.06);
    end;
    PositionFlameOverlay(Editor);
    if FHeat > 0.25 then
      SpawnFlameSparks(1 + Round(FHeat * 1.5));
    Start;
  end;
end;

{ IMotionDriver }

function TTulipTypingFireManager.GetControl: TControl;
begin
  Result := FFlameOverlay;
end;

procedure TTulipTypingFireManager.AddPhase(const APhase: IMotionPhase);
begin
end;

procedure TTulipTypingFireManager.ClearPhases;
begin
  Reset;
end;

procedure TTulipTypingFireManager.Start;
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

procedure TTulipTypingFireManager.Stop;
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

procedure TTulipTypingFireManager.Reset;
var
  I: Integer;
begin
  Stop;
  ClearKeystrokeTicks;
  FHeat := 0.0;
  FBurstActive := False;
  FBurstProgress := 1.0;
  for I := 0 to High(FFlameParticles) do
    FFlameParticles[I].Life := 0;
  for I := 0 to High(FBurstParticles) do
    FBurstParticles[I].Life := 0;
  DetachOverlays;
end;

procedure TTulipTypingFireManager.Pause;
begin
end;

procedure TTulipTypingFireManager.Resume;
begin
end;

function TTulipTypingFireManager.IsRunning: Boolean;
begin
  Result := FIsRunning;
end;

function TTulipTypingFireManager.IsPaused: Boolean;
begin
  Result := False;
end;

procedure TTulipTypingFireManager.Tick(const ADeltaTimeSec: Single);
var
  Dt: Single;
  NowTick: UInt64;
  CountInWin: Integer;
  CPS, TargetHeat, LerpRate, PadTop: Single;
  I: Integer;
  AnyFlameAlive: Boolean;
begin
  if not FIsRunning then
    Exit;

  Dt := EnsureRange(ADeltaTimeSec, 0.001, 0.05);
  FTime := FTime + Dt;
  FLastKeyAgeSec := FLastKeyAgeSec + Dt;
  NowTick := GetTickCount64;

  // Update active burst shockwave on Enter
  if FBurstActive then
  begin
    FBurstProgress := FBurstProgress + (Dt / BURST_DURATION_SEC);
    StepParticles(FBurstParticles, Dt, 35.0);
    if FBurstProgress >= 1.0 then
    begin
      FBurstActive := False;
      FBurstProgress := 1.0;
      if Assigned(FBurstOverlay) then
        FBurstOverlay.Visible := False;
    end
    else if Assigned(FBurstOverlay) then
      FBurstOverlay.UpdateBurst(FBurstOriginLocalX, FBurstProgress, FBurstParticles);
  end;

  // Smoothly track sustained typing speed (grow when faster, shrink & vanish when slower)
  if ComputeSustainedSpeed(NowTick, CountInWin, CPS) then
    TargetHeat := EnsureRange((CPS - FIgnitionCPS) / Max(1.8, FIgnitionCPS * 0.75), 0.12, 1.0)
  else
    TargetHeat := 0.0;

  if TargetHeat > FHeat then
    LerpRate := 1.0 - Exp(-4.5 * Dt)
  else
    LerpRate := 1.0 - Exp(-2.6 * Dt);

  FHeat := FHeat + (TargetHeat - FHeat) * LerpRate;
  if FHeat < 0.02 then
  begin
    FHeat := 0.0;
    FIgnited := False;
  end;

  if (FHeat > 0.20) and (Random < (Dt * (3.0 + FHeat * 10.0))) then
    SpawnFlameSparks(1);

  StepParticles(FFlameParticles, Dt, -20.0);

  AnyFlameAlive := False;
  for I := 0 to High(FFlameParticles) do
    if FFlameParticles[I].Life > 0 then
    begin
      AnyFlameAlive := True;
      Break;
    end;

  if (FHeat > 0.02) or AnyFlameAlive then
  begin
    if Assigned(FActiveEditor) and (GetActiveEditControl = FActiveEditor) then
    begin
      RefreshEditorMetrics(FActiveEditor);
      PositionFlameOverlay(FActiveEditor);
      PadTop := Round(FLAME_PAD_TOP * Max(1.0, FLineHeight / 18.0));
      FFlameOverlay.UpdateFlame(FHeat, FTime, FLineHeight, FFlameSize,
        FLAME_PAD_X, PadTop, FFlameParticles);
    end
    else if Assigned(FFlameOverlay) then
      FFlameOverlay.Visible := False;
  end
  else if Assigned(FFlameOverlay) and FFlameOverlay.Visible then
    FFlameOverlay.Visible := False;

  if (FHeat <= 0.02) and (not AnyFlameAlive) and (not FBurstActive) then
    Stop;
end;

procedure TTulipTypingFireManager.SetRepeatCount(const ACount: Integer);
begin
end;

procedure TTulipTypingFireManager.SetAutoreverse(const AEnabled: Boolean);
begin
end;

procedure TTulipTypingFireManager.SetSpeed(const ASpeed: Single);
begin
end;

function TTulipTypingFireManager.GetSpeed: Single;
begin
  Result := 1.0;
end;

procedure TTulipTypingFireManager.Seek(const AProgress: Single);
begin
end;

end.
