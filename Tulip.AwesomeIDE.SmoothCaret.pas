{*******************************************************************************
  TulipAwesomeIDE - True VS Code-Style Smooth Caret with Skia Motion Effects

  Unit:      Tulip.AwesomeIDE.SmoothCaret
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
*******************************************************************************}
unit Tulip.AwesomeIDE.SmoothCaret;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  Winapi.PsAPI,
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Math,
  System.Generics.Collections,
  System.Win.Registry,
  System.Skia,
  Vcl.Controls,
  Vcl.ExtCtrls,
  Vcl.Graphics,
  Vcl.Forms,
  Vcl.Skia,
  ToolsAPI,
  ToolsAPI.Editor,
  Tulip.FluentMotion.VCL.Interfaces,
  Tulip.FluentMotion.VCL.Engine,
  Tulip.AwesomeIDE.Common;

type
  TCaretPhysicsPreset = (cpSmooth, cpSpringy, cpSnappy);
  TTailStyle = (tsTaperedComet, tsRibbon, tsSoftShadow);

  TTulipSmoothCaretControl = class(TSkPaintBox)
  private
    FAlpha: Byte;
    FCaretColor: TColor;
    FCaretWidth: Integer;
    FLineHeight: Integer;
    FSubPixelX: Single;
    FSubPixelY: Single;
    FVelX: Single;
    FVelY: Single;
    FPulseProgress: Single; // >= 1.0 means inactive
    FMotionGlow: Boolean;
    FElasticLean: Boolean;
    FMotionBlur: Boolean;
    FLandingPulse: Boolean;
    procedure SetAlpha(const Value: Byte);
    procedure SetLineHeight(const Value: Integer);
    procedure CMHitTest(var Message: TCMHitTest); message CM_HITTEST;
  protected
    procedure Draw(const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetMotionState(const AX, AY, AVelX, AVelY, APulseProgress: Single);
    property Alpha: Byte read FAlpha write SetAlpha;
    property CaretColor: TColor read FCaretColor write FCaretColor;
    property CaretWidth: Integer read FCaretWidth write FCaretWidth;
    property LineHeight: Integer read FLineHeight write SetLineHeight;
    property MotionGlow: Boolean read FMotionGlow write FMotionGlow;
    property ElasticLean: Boolean read FElasticLean write FElasticLean;
    property MotionBlur: Boolean read FMotionBlur write FMotionBlur;
    property LandingPulse: Boolean read FLandingPulse write FLandingPulse;
  end;

  TTulipSpeedTailControl = class(TSkPaintBox)
  private
    FTailPt: TPointF;
    FHeadPt: TPointF;
    FLineHeight: Single;
    FTrailColor: TColor;
    FVisibleAlpha: Byte;
    FTailStyle: TTailStyle;
    FTailOpacity: Integer; // 10..100
    FTailBlur: Integer;    // 0..10
    procedure CMHitTest(var Message: TCMHitTest); message CM_HITTEST;
  protected
    procedure Draw(const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure UpdateTail(const ATailPt, AHeadPt: TPointF; const ALineHeight: Integer;
      const AColor: TColor; const AEnabled: Boolean);
    procedure HideTail;
    property TailStyle: TTailStyle read FTailStyle write FTailStyle;
    property TailOpacity: Integer read FTailOpacity write FTailOpacity;
    property TailBlur: Integer read FTailBlur write FTailBlur;
  end;

  { Continuous VSync Motion Driver powered by TulipFluentMotion-vcl TFluentMotionEngine }
  TTulipSmoothCaretDriver = class(TComponent, IMotionDriver)
  private
    FCaretControl: TTulipSmoothCaretControl;
    FTailControl: TTulipSpeedTailControl;
    FCurrentX: Single;
    FCurrentY: Single;
    FTargetX: Single;
    FTargetY: Single;
    FVelX: Single;
    FVelY: Single;
    FTailX: Single;
    FTailY: Single;
    FTailVelX: Single;
    FTailVelY: Single;
    FSmoothTime: Single;
    FPhysicsPreset: TCaretPhysicsPreset;
    FSpeedTailEnabled: Boolean;
    FTailLengthMultiplier: Single;
    FTailColorOverride: TColor;
    FUseCustomTailColor: Boolean;
    FPulseProgress: Single;
    FPulseActive: Boolean;
    FIsRunning: Boolean;
    FIsPaused: Boolean;
    FSpeed: Single;
    procedure ApplyState;
    class procedure SmoothDampAxis(var ACurrent, AVelocity: Single;
      const ATarget, ASmoothTime, ADt: Single); static;
    class procedure SpringAxis(var ACurrent, AVelocity: Single;
      const ATarget, ASmoothTime, ADampingRatio, ADt: Single); static;
  public
    constructor Create(AControl: TTulipSmoothCaretControl; ATailControl: TTulipSpeedTailControl); reintroduce;
    destructor Destroy; override;

    procedure SetTarget(const AX, AY: Single; const AImmediate: Boolean; const ATriggerPulse: Boolean = False);
    procedure SetGlideSpeedLevel(const ALevel: Integer);
    procedure SetTailLengthLevel(const ALevel: Integer);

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

    property SmoothTime: Single read FSmoothTime write FSmoothTime;
    property PhysicsPreset: TCaretPhysicsPreset read FPhysicsPreset write FPhysicsPreset;
    property SpeedTailEnabled: Boolean read FSpeedTailEnabled write FSpeedTailEnabled;
    property UseCustomTailColor: Boolean read FUseCustomTailColor write FUseCustomTailColor;
    property TailColorOverride: TColor read FTailColorOverride write FTailColorOverride;
  end;

  TTulipSmoothCaretNotifier = class(TNTACodeEditorNotifier)
  protected
    function AllowedEvents: TCodeEditorEvents; override;
  end;

  TTulipSmoothCaretManager = class(TComponent)
  private
    class var FActiveInstance: TTulipSmoothCaretManager;
  private
    FTimer: TTimer;
    FCaret: TTulipSmoothCaretControl;
    FTail: TTulipSpeedTailControl;
    FMotionDriver: TTulipSmoothCaretDriver;
    FLastEditor: TWinControl;
    FLastCaretPos: TPoint;
    FCachedLineHeight: Integer;
    FCachedCaretColor: TColor;
    FNotifierIndex: Integer;
    FIdleTicks: Cardinal;
    FBlinkPhase: Double;
    FEnabled: Boolean;
    FBlinkEnabled: Boolean;
    FPauseBlinkOnTyping: Boolean;
    FExplicitModeOnly: Boolean;
    FBlinkSpeed: Integer;
    FGlideSpeed: Integer;
    FPhysicsPreset: TCaretPhysicsPreset;
    FMotionGlow: Boolean;
    FElasticLean: Boolean;
    FMotionBlur: Boolean;
    FLandingPulse: Boolean;
    FSpeedTail: Boolean;
    FTailStyle: TTailStyle;
    FTailLength: Integer;   // 1..10
    FTailOpacity: Integer;  // 10..100
    FTailBlur: Integer;     // 0..10
    FUseCustomTailColor: Boolean;
    FCustomTailColor: TColor;
    FUseCustomColor: Boolean;
    FCustomColor: TColor;
    FIsTypingAction: Boolean;
    FLastTypingTick: UInt64;
    procedure SetEnabled(const Value: Boolean);
    procedure SetBlinkEnabled(const Value: Boolean);
    procedure SetPauseBlinkOnTyping(const Value: Boolean);
    procedure SetExplicitModeOnly(const Value: Boolean);
    procedure SetBlinkSpeed(const Value: Integer);
    procedure SetGlideSpeed(const Value: Integer);
    procedure SetPhysicsPreset(const Value: TCaretPhysicsPreset);
    procedure SetMotionGlow(const Value: Boolean);
    procedure SetElasticLean(const Value: Boolean);
    procedure SetMotionBlur(const Value: Boolean);
    procedure SetLandingPulse(const Value: Boolean);
    procedure SetSpeedTail(const Value: Boolean);
    procedure SetTailStyle(const Value: TTailStyle);
    procedure SetTailLength(const Value: Integer);
    procedure SetTailOpacity(const Value: Integer);
    procedure SetTailBlur(const Value: Integer);
    procedure SetUseCustomTailColor(const Value: Boolean);
    procedure SetCustomTailColor(const Value: TColor);
    procedure SetUseCustomColor(const Value: Boolean);
    procedure SetCustomColor(const Value: TColor);
    procedure RefreshCaretColor;
    procedure ApplyEffectFlagsToCaret;
    procedure RegisterEditorNotifier;
    procedure UnregisterEditorNotifier;
    procedure HandleEditorScrolled(const Editor: TWinControl; const Direction: TCodeEditorScrollDirection);
    procedure HandleEditorResized(const Editor: TWinControl);
    procedure HandleEditorKeyDown(const Editor: TWinControl; Key: Word; Shift: TShiftState; var Handled: Boolean);
    procedure OnTimerTick(Sender: TObject);
    function GetEditorLineHeight(AEditor: TWinControl): Integer;
    function ResolveNativeCaretColor: TColor;
    procedure AttachEditor(AEditor: TWinControl; const AInitialPos: TPoint);
    procedure DetachCaret;
    procedure NotifyCaretMoved(const AX, AY: Integer; const AImmediate: Boolean);
    procedure DispatchPendingCaretMove;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LoadSettings;
    procedure SaveSettings;
    property Enabled: Boolean read FEnabled write SetEnabled;
    property BlinkEnabled: Boolean read FBlinkEnabled write SetBlinkEnabled;
    property PauseBlinkOnTyping: Boolean read FPauseBlinkOnTyping write SetPauseBlinkOnTyping;
    property ExplicitModeOnly: Boolean read FExplicitModeOnly write SetExplicitModeOnly;
    property BlinkSpeed: Integer read FBlinkSpeed write SetBlinkSpeed;
    property GlideSpeed: Integer read FGlideSpeed write SetGlideSpeed;
    property PhysicsPreset: TCaretPhysicsPreset read FPhysicsPreset write SetPhysicsPreset;
    property MotionGlow: Boolean read FMotionGlow write SetMotionGlow;
    property ElasticLean: Boolean read FElasticLean write SetElasticLean;
    property MotionBlur: Boolean read FMotionBlur write SetMotionBlur;
    property LandingPulse: Boolean read FLandingPulse write SetLandingPulse;
    property SpeedTail: Boolean read FSpeedTail write SetSpeedTail;
    property TailStyle: TTailStyle read FTailStyle write SetTailStyle;
    property TailLength: Integer read FTailLength write SetTailLength;
    property TailOpacity: Integer read FTailOpacity write SetTailOpacity;
    property TailBlur: Integer read FTailBlur write SetTailBlur;
    property UseCustomTailColor: Boolean read FUseCustomTailColor write SetUseCustomTailColor;
    property CustomTailColor: TColor read FCustomTailColor write SetCustomTailColor;
    property UseCustomColor: Boolean read FUseCustomColor write SetUseCustomColor;
    property CustomColor: TColor read FCustomColor write SetCustomColor;
  end;

implementation

const
  CARET_PAD_X = 18;
  CARET_PAD_Y = 10;

type
  TShowCaretFunc = function(AWnd: HWND): BOOL; stdcall;
  TSetCaretPosFunc = function(AX, AY: Integer): BOOL; stdcall;

  TIATPatchEntry = record
    SlotAddr: PPointer;
    OriginalPtr: Pointer;
  end;

  PImageImportDescriptor = ^TImageImportDescriptor;
  TImageImportDescriptor = packed record
    OriginalFirstThunk: DWORD;
    TimeDateStamp: DWORD;
    ForwarderChain: DWORD;
    Name: DWORD;
    FirstThunk: DWORD;
  end;

var
  GOrigShowCaret: TShowCaretFunc;
  GOrigSetCaretPos: TSetCaretPosFunc;
  GIATPatches: TList<TIATPatchEntry>;
  GHooksInstalled: Boolean;
  GPendingCaretQueued: Boolean;
  GPendingCaretWnd: HWND;
  GPendingCaretX: Integer;
  GPendingCaretY: Integer;

function IsEditControlHandle(AHandle: HWND): Boolean;
var
  ClassBuf: array[0..63] of Char;
begin
  Result := False;
  if AHandle = 0 then
    Exit;
  if GetClassName(AHandle, ClassBuf, Length(ClassBuf)) > 0 then
    Result := SameText(ClassBuf, 'TEditControl');
end;

function HookedShowCaret(AWnd: HWND): BOOL; stdcall;
var
  TargetWnd: HWND;
begin
  TargetWnd := AWnd;
  if TargetWnd = 0 then
    TargetWnd := GetFocus;

  if Assigned(TTulipSmoothCaretManager.FActiveInstance) and
     TTulipSmoothCaretManager.FActiveInstance.Enabled and
     IsEditControlHandle(TargetWnd) then
  begin
    HideCaret(TargetWnd);
    Result := True;
    Exit;
  end;

  if Assigned(GOrigShowCaret) then
    Result := GOrigShowCaret(AWnd)
  else
    Result := Winapi.Windows.ShowCaret(AWnd);
end;

function HookedSetCaretPos(X, Y: Integer): BOOL; stdcall;
var
  FocusWnd: HWND;
begin
  if Assigned(GOrigSetCaretPos) then
    Result := GOrigSetCaretPos(X, Y)
  else
    Result := Winapi.Windows.SetCaretPos(X, Y);

  FocusWnd := GetFocus;
  if IsEditControlHandle(FocusWnd) and Assigned(TTulipSmoothCaretManager.FActiveInstance) then
  begin
    GPendingCaretWnd := FocusWnd;
    GPendingCaretX := X;
    GPendingCaretY := Y;
    if not GPendingCaretQueued then
    begin
      GPendingCaretQueued := True;
      TThread.ForceQueue(nil, TTulipSmoothCaretManager.FActiveInstance.DispatchPendingCaretMove);
    end;
  end;
end;

procedure PatchModuleIAT(AModule: HMODULE; ATargetProc, AHookProc: Pointer);
var
  BaseAddr: PByte;
  DosHeader: PImageDosHeader;
  NtHeaders: PImageNtHeaders;
  ImportDir: TImageDataDirectory;
  ImportDesc: PImageImportDescriptor;
  DllName: PAnsiChar;
  Thunk: PPointer;
  OldProtect: DWORD;
  Entry: TIATPatchEntry;
begin
  if (AModule = 0) or (ATargetProc = nil) or (AHookProc = nil) then
    Exit;

  BaseAddr := PByte(AModule);
  DosHeader := PImageDosHeader(BaseAddr);
  if DosHeader.e_magic <> IMAGE_DOS_SIGNATURE then
    Exit;

  NtHeaders := PImageNtHeaders(BaseAddr + DosHeader._lfanew);
  if NtHeaders.Signature <> IMAGE_NT_SIGNATURE then
    Exit;

  ImportDir := NtHeaders.OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_IMPORT];
  if (ImportDir.VirtualAddress = 0) or (ImportDir.Size = 0) then
    Exit;

  ImportDesc := PImageImportDescriptor(BaseAddr + ImportDir.VirtualAddress);
  while ImportDesc.Name <> 0 do
  begin
    DllName := PAnsiChar(BaseAddr + ImportDesc.Name);
    if SameText(string(DllName), 'user32.dll') then
    begin
      Thunk := PPointer(BaseAddr + ImportDesc.FirstThunk);
      while Thunk^ <> nil do
      begin
        if Thunk^ = ATargetProc then
        begin
          if VirtualProtect(Thunk, SizeOf(Pointer), PAGE_READWRITE, OldProtect) then
          try
            Entry.SlotAddr := Thunk;
            Entry.OriginalPtr := ATargetProc;
            GIATPatches.Add(Entry);
            Thunk^ := AHookProc;
          finally
            VirtualProtect(Thunk, SizeOf(Pointer), OldProtect, OldProtect);
          end;
        end;
        Inc(Thunk);
      end;
    end;
    Inc(ImportDesc);
  end;
end;

procedure InstallIATHooks;
var
  User32Mod: HMODULE;
  Modules: TArray<HMODULE>;
  BytesNeeded: DWORD;
  ModCount, I: Integer;
  ModNameBuf: array[0..MAX_PATH] of Char;
  ModFileName: string;
begin
  if GHooksInstalled then
    Exit;

  User32Mod := GetModuleHandle('user32.dll');
  if User32Mod = 0 then
    Exit;

  @GOrigShowCaret := GetProcAddress(User32Mod, 'ShowCaret');
  @GOrigSetCaretPos := GetProcAddress(User32Mod, 'SetCaretPos');
  if (@GOrigShowCaret = nil) or (@GOrigSetCaretPos = nil) then
    Exit;

  if not Assigned(GIATPatches) then
    GIATPatches := TList<TIATPatchEntry>.Create;

  SetLength(Modules, 1024);
  BytesNeeded := 0;
  if EnumProcessModules(GetCurrentProcess, @Modules[0],
       DWORD(Length(Modules) * SizeOf(HMODULE)), BytesNeeded) then
  begin
    if BytesNeeded > DWORD(Length(Modules) * SizeOf(HMODULE)) then
    begin
      SetLength(Modules, (BytesNeeded div SizeOf(HMODULE)) + 16);
      EnumProcessModules(GetCurrentProcess, @Modules[0],
        DWORD(Length(Modules) * SizeOf(HMODULE)), BytesNeeded);
    end;
    ModCount := Min(Integer(BytesNeeded div SizeOf(HMODULE)), Length(Modules));
    for I := 0 to ModCount - 1 do
    begin
      if GetModuleFileName(Modules[I], ModNameBuf, Length(ModNameBuf)) > 0 then
      begin
        ModFileName := LowerCase(ExtractFileName(ModNameBuf));
        if ModFileName.StartsWith('coreide') or ModFileName.StartsWith('vcl') then
        begin
          PatchModuleIAT(Modules[I], @GOrigShowCaret, @HookedShowCaret);
          PatchModuleIAT(Modules[I], @GOrigSetCaretPos, @HookedSetCaretPos);
        end;
      end;
    end;
  end;

  GHooksInstalled := True;
end;

procedure UninstallIATHooks;
var
  I: Integer;
  Entry: TIATPatchEntry;
  OldProtect, DummyProtect: DWORD;
  MemInfo: TMemoryBasicInformation;
begin
  if not GHooksInstalled then
    Exit;

  if Assigned(GIATPatches) then
  begin
    for I := GIATPatches.Count - 1 downto 0 do
    begin
      Entry := GIATPatches[I];
      if (VirtualQuery(Entry.SlotAddr, MemInfo, SizeOf(MemInfo)) = SizeOf(MemInfo)) and
         (MemInfo.State = MEM_COMMIT) and
         ((MemInfo.Protect and (PAGE_NOACCESS or PAGE_GUARD)) = 0) then
      begin
        if VirtualProtect(Entry.SlotAddr, SizeOf(Pointer), PAGE_READWRITE, OldProtect) then
        try
          Entry.SlotAddr^ := Entry.OriginalPtr;
        finally
          VirtualProtect(Entry.SlotAddr, SizeOf(Pointer), OldProtect, DummyProtect);
        end;
      end;
    end;
    FreeAndNil(GIATPatches);
  end;

  GHooksInstalled := False;
  GPendingCaretWnd := 0;
  GPendingCaretQueued := False;
end;

function ColorToSkAlphaColor(AColor: TColor; AAlpha: Byte): TAlphaColor;
var
  RGBColor: LongInt;
begin
  RGBColor := ColorToRGB(AColor);
  Result := TAlphaColorF.Create(
    GetRValue(RGBColor) / 255,
    GetGValue(RGBColor) / 255,
    GetBValue(RGBColor) / 255,
    AAlpha / 255
  ).ToAlphaColor;
end;

{ TTulipSmoothCaretControl }

constructor TTulipSmoothCaretControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Enabled := False;
  DrawCacheKind := TSkDrawCacheKind.Never;
  ControlStyle := ControlStyle - [csCaptureMouse, csClickEvents, csDoubleClicks];
  FCaretColor := clWhite;
  FCaretWidth := 2;
  FLineHeight := 18;
  FAlpha := 255;
  FSubPixelX := 0.0;
  FSubPixelY := 0.0;
  FVelX := 0.0;
  FVelY := 0.0;
  FPulseProgress := 1.0;
  FMotionGlow := True;
  FElasticLean := False;
  FMotionBlur := False;
  FLandingPulse := False;
  Width := (CARET_PAD_X * 2) + 4;
  Height := FLineHeight + (CARET_PAD_Y * 2) + 1;
  Visible := False;
end;

procedure TTulipSmoothCaretControl.CMHitTest(var Message: TCMHitTest);
begin
  Message.Result := HTNOWHERE;
end;

procedure TTulipSmoothCaretControl.SetAlpha(const Value: Byte);
begin
  if FAlpha <> Value then
  begin
    FAlpha := Value;
    Invalidate;
  end;
end;

procedure TTulipSmoothCaretControl.SetLineHeight(const Value: Integer);
begin
  if FLineHeight <> Value then
  begin
    FLineHeight := Max(10, Value);
    Height := FLineHeight + (CARET_PAD_Y * 2) + 1;
    Invalidate;
  end;
end;

procedure TTulipSmoothCaretControl.SetMotionState(const AX, AY, AVelX, AVelY, APulseProgress: Single);
var
  IntX, IntY: Integer;
  NewSubX, NewSubY: Single;
  BoundsChanged, StateChanged: Boolean;
begin
  IntX := Floor(AX);
  IntY := Floor(AY);
  NewSubX := AX - IntX;
  NewSubY := AY - IntY;

  BoundsChanged := (Left <> IntX) or (Top <> IntY);
  StateChanged := BoundsChanged or
    (Abs(FSubPixelX - NewSubX) > 0.01) or
    (Abs(FSubPixelY - NewSubY) > 0.01) or
    (Abs(FVelX - AVelX) > 1.0) or
    (Abs(FVelY - AVelY) > 1.0) or
    (Abs(FPulseProgress - APulseProgress) > 0.005);

  if StateChanged then
  begin
    FSubPixelX := NewSubX;
    FSubPixelY := NewSubY;
    FVelX := AVelX;
    FVelY := AVelY;
    FPulseProgress := APulseProgress;
    if BoundsChanged then
      SetBounds(IntX, IntY, Width, Height);
    Invalidate;
  end;
end;

procedure TTulipSmoothCaretControl.Draw(const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single);
var
  Speed, Intensity: Single;
  CoreX, CoreY, CoreW, CoreH, MidX, MidY: Single;
  CoreRect, GhostRect, PulseRect: TRectF;
  GlowPaint, BlurPaint, CorePaint, PulsePaint: ISkPaint;
  LeanDeg, SkewX, StretchW: Single;
  DirX, DirY, GhostStep: Single;
  I: Integer;
  GlowAlpha, BlurAlpha, PulseAlpha: Byte;
  PulseEase, ExpandX, ExpandY: Single;
begin
  if (FAlpha = 0) and (FPulseProgress >= 1.0) then
    Exit;

  Speed := Hypot(FVelX, FVelY);
  Intensity := EnsureRange(Speed / 650.0, 0.0, 1.0);

  CoreW := Max(FCaretWidth, Round(FCaretWidth * Max(1.0, FLineHeight / 22.0)));
  CoreH := FLineHeight;
  CoreX := ADest.Left + CARET_PAD_X + FSubPixelX;
  CoreY := ADest.Top + CARET_PAD_Y + FSubPixelY;
  MidX := CoreX + CoreW * 0.5;
  MidY := CoreY + CoreH * 0.5;

  // 1. Landing Pulse / Ripple on jumps
  if FLandingPulse and (FPulseProgress >= 0.0) and (FPulseProgress < 1.0) then
  begin
    PulseEase := 1.0 - Power(1.0 - FPulseProgress, 3);
    PulseAlpha := Round(175 * Power(1.0 - FPulseProgress, 2));
    if PulseAlpha > 2 then
    begin
      ExpandX := 2.0 + PulseEase * 12.0;
      ExpandY := 1.0 + PulseEase * 6.0;
      PulseRect := TRectF.Create(
        CoreX - ExpandX,
        CoreY - ExpandY,
        CoreX + CoreW + ExpandX,
        CoreY + CoreH + ExpandY
      );
      PulsePaint := TSkPaint.Create;
      PulsePaint.Style := TSkPaintStyle.Stroke;
      PulsePaint.StrokeWidth := 1.4;
      PulsePaint.AntiAlias := True;
      PulsePaint.Color := ColorToSkAlphaColor(FCaretColor, PulseAlpha);
      ACanvas.DrawRoundRect(PulseRect, 4.0 + PulseEase * 6.0, 4.0 + PulseEase * 6.0, PulsePaint);
    end;
  end;

  if FAlpha = 0 then
    Exit;

  // 2. Subtle Directional Motion Blur (afterimages along inverse velocity)
  if FMotionBlur and (Intensity > 0.08) and (Speed > 1.0) then
  begin
    DirX := -FVelX / Speed;
    DirY := -FVelY / Speed;
    BlurPaint := TSkPaint.Create;
    BlurPaint.Style := TSkPaintStyle.Fill;
    BlurPaint.AntiAlias := True;
    BlurPaint.MaskFilter := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 1.4);

    for I := 3 downto 1 do
    begin
      GhostStep := Min(CARET_PAD_X - 4, I * (2.5 + Intensity * 3.0));
      BlurAlpha := Round(FAlpha * Intensity * (0.42 - I * 0.10));
      if BlurAlpha > 4 then
      begin
        BlurPaint.Color := ColorToSkAlphaColor(FCaretColor, BlurAlpha);
        GhostRect := TRectF.Create(
          CoreX + DirX * GhostStep,
          CoreY + EnsureRange(DirY * GhostStep, -CARET_PAD_Y + 2, CARET_PAD_Y - 2),
          CoreX + CoreW + DirX * GhostStep,
          CoreY + CoreH + EnsureRange(DirY * GhostStep, -CARET_PAD_Y + 2, CARET_PAD_Y - 2)
        );
        ACanvas.DrawRoundRect(GhostRect, 0.9, 0.9, BlurPaint);
      end;
    end;
  end;

  // Apply Elastic Lean & Stretch transform if enabled
  ACanvas.Save;
  try
    StretchW := CoreW;
    if FElasticLean and (Abs(FVelX) > 12.0) then
    begin
      LeanDeg := EnsureRange(FVelX / 110.0, -14.0, 14.0);
      SkewX := Tan(DegToRad(-LeanDeg));
      StretchW := CoreW * (1.0 + EnsureRange(Abs(FVelX) / 950.0, 0.0, 0.65));
      ACanvas.Translate(MidX, MidY);
      ACanvas.Skew(SkewX, 0);
      ACanvas.Translate(-MidX, -MidY);
    end;

    CoreRect := TRectF.Create(
      MidX - StretchW * 0.5,
      CoreY,
      MidX + StretchW * 0.5,
      CoreY + CoreH
    );

    // 3. Dynamic Motion Glow (activates proportionally to velocity)
    if FMotionGlow and (Intensity > 0.03) then
    begin
      GlowAlpha := Round(FAlpha * (0.20 + 0.58 * Intensity));
      if GlowAlpha > 4 then
      begin
        GlowPaint := TSkPaint.Create;
        GlowPaint.Style := TSkPaintStyle.Fill;
        GlowPaint.AntiAlias := True;
        GlowPaint.Color := ColorToSkAlphaColor(FCaretColor, GlowAlpha);
        GlowPaint.MaskFilter := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 2.0 + Intensity * 3.5);
        ACanvas.DrawRoundRect(CoreRect, 1.2, 1.2, GlowPaint);
      end;
    end;

    // 4. Crisp Caret Core
    CorePaint := TSkPaint.Create;
    CorePaint.Style := TSkPaintStyle.Fill;
    CorePaint.AntiAlias := True;
    CorePaint.Color := ColorToSkAlphaColor(FCaretColor, FAlpha);
    ACanvas.DrawRoundRect(CoreRect, 0.9, 0.9, CorePaint);
  finally
    ACanvas.Restore;
  end;
end;

{ TTulipSpeedTailControl }

constructor TTulipSpeedTailControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Enabled := False;
  DrawCacheKind := TSkDrawCacheKind.Never;
  ControlStyle := ControlStyle - [csCaptureMouse, csClickEvents, csDoubleClicks];
  FTrailColor := clWhite;
  FLineHeight := 18;
  FVisibleAlpha := 0;
  FTailStyle := tsTaperedComet;
  FTailOpacity := 75;
  FTailBlur := 4;
  Visible := False;
end;

procedure TTulipSpeedTailControl.CMHitTest(var Message: TCMHitTest);
begin
  Message.Result := HTNOWHERE;
end;

procedure TTulipSpeedTailControl.HideTail;
begin
  if Visible then
    Visible := False;
  FVisibleAlpha := 0;
end;

procedure TTulipSpeedTailControl.UpdateTail(const ATailPt, AHeadPt: TPointF;
  const ALineHeight: Integer; const AColor: TColor; const AEnabled: Boolean);
var
  Dist, MaxAlpha: Single;
  Pad, MinX, MaxX, MinY, MaxY, NewW, NewH: Integer;
begin
  if not AEnabled then
  begin
    HideTail;
    Exit;
  end;

  Dist := Hypot(AHeadPt.X - ATailPt.X, AHeadPt.Y - ATailPt.Y);
  if Dist < 1.5 then
  begin
    HideTail;
    Exit;
  end;

  FTailPt := ATailPt;
  FHeadPt := AHeadPt;
  FLineHeight := Max(12, ALineHeight);
  FTrailColor := AColor;
  MaxAlpha := (EnsureRange(FTailOpacity, 10, 100) / 100.0) * 230.0;
  FVisibleAlpha := Round(EnsureRange(Dist / 18.0, 0.25, 1.0) * MaxAlpha);

  Pad := 6 + Round(FTailBlur * 1.4 * Max(1.0, FLineHeight / 18.0));
  MinX := Floor(Min(ATailPt.X, AHeadPt.X)) - Pad;
  MaxX := Ceil(Max(ATailPt.X, AHeadPt.X)) + Pad + 4;
  MinY := Floor(Min(ATailPt.Y, AHeadPt.Y)) - Pad;
  MaxY := Ceil(Max(ATailPt.Y, AHeadPt.Y)) + ALineHeight + Pad;
  NewW := Max(8, MaxX - MinX);
  NewH := Max(8, MaxY - MinY);

  if (Left <> MinX) or (Top <> MinY) or (Width <> NewW) or (Height <> NewH) then
    SetBounds(MinX, MinY, NewW, NewH);
  if not Visible then
    Visible := True;
  Invalidate;
end;

procedure TTulipSpeedTailControl.Draw(const ACanvas: ISkCanvas; const ADest: TRectF;
  const AOpacity: Single);
var
  TailX, TailY, HeadX, HeadY, TaperInset, BlurSigma: Single;
  TailCenter, HeadCenter: TPointF;
  PathBuilder: ISkPathBuilder;
  Path: ISkPath;
  ShadowPaint, CorePaint: ISkPaint;
  GlowAlpha: Byte;
begin
  if (FVisibleAlpha < 3) or (FLineHeight <= 0) then
    Exit;

  TailX := FTailPt.X - Left;
  TailY := FTailPt.Y - Top;
  HeadX := FHeadPt.X - Left;
  HeadY := FHeadPt.Y - Top;

  if Hypot(HeadX - TailX, HeadY - TailY) < 1.2 then
    Exit;

  case FTailStyle of
    tsTaperedComet: TaperInset := FLineHeight * 0.20;
    tsRibbon:       TaperInset := 0.0;
    tsSoftShadow:   TaperInset := FLineHeight * 0.10;
  else
    TaperInset := FLineHeight * 0.20;
  end;

  PathBuilder := TSkPathBuilder.Create;
  if Abs(HeadX - TailX) < 2.5 then
  begin
    PathBuilder.MoveTo(TailX, TailY + TaperInset);
    PathBuilder.LineTo(TailX + 2.0, TailY + TaperInset);
    PathBuilder.LineTo(HeadX + 2.0, HeadY + FLineHeight);
    PathBuilder.LineTo(HeadX, HeadY + FLineHeight);
    PathBuilder.Close;
  end
  else if HeadX > TailX then
  begin
    PathBuilder.MoveTo(TailX, TailY + TaperInset);
    PathBuilder.LineTo(HeadX + 1.5, HeadY);
    PathBuilder.LineTo(HeadX + 1.5, HeadY + FLineHeight);
    PathBuilder.LineTo(TailX, TailY + FLineHeight - TaperInset);
    PathBuilder.Close;
  end
  else
  begin
    PathBuilder.MoveTo(HeadX, HeadY);
    PathBuilder.LineTo(TailX + 1.5, TailY + TaperInset);
    PathBuilder.LineTo(TailX + 1.5, TailY + FLineHeight - TaperInset);
    PathBuilder.LineTo(HeadX, HeadY + FLineHeight);
    PathBuilder.Close;
  end;
  Path := PathBuilder.Detach;

  TailCenter := PointF(TailX, TailY + FLineHeight * 0.5);
  HeadCenter := PointF(HeadX, HeadY + FLineHeight * 0.5);
  BlurSigma := FTailBlur * 0.65 * Max(1.0, FLineHeight / 18.0);

  // Soft outer shadow/glow pass (always used for SoftShadow, or when Blur > 0)
  if (FTailStyle = tsSoftShadow) or (BlurSigma > 0.1) then
  begin
    if FTailStyle = tsSoftShadow then
    begin
      GlowAlpha := FVisibleAlpha;
      BlurSigma := Max(2.4, BlurSigma + 1.8);
    end
    else
      GlowAlpha := Round(FVisibleAlpha * 0.65);

    if GlowAlpha > 2 then
    begin
      ShadowPaint := TSkPaint.Create;
      ShadowPaint.Style := TSkPaintStyle.Fill;
      ShadowPaint.AntiAlias := True;
      ShadowPaint.MaskFilter := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, BlurSigma);
      ShadowPaint.Shader := TSkShader.MakeGradientLinear(
        TailCenter,
        HeadCenter,
        ColorToSkAlphaColor(FTrailColor, 0),
        ColorToSkAlphaColor(FTrailColor, GlowAlpha),
        TSkTileMode.Clamp
      );
      ACanvas.DrawPath(Path, ShadowPaint);
    end;
  end;

  // Crisp gradient body pass (omitted for SoftShadow so it stays purely misty/soft)
  if FTailStyle <> tsSoftShadow then
  begin
    CorePaint := TSkPaint.Create;
    CorePaint.Style := TSkPaintStyle.Fill;
    CorePaint.AntiAlias := True;
    CorePaint.Shader := TSkShader.MakeGradientLinear(
      TailCenter,
      HeadCenter,
      ColorToSkAlphaColor(FTrailColor, 0),
      ColorToSkAlphaColor(FTrailColor, FVisibleAlpha),
      TSkTileMode.Clamp
    );
    ACanvas.DrawPath(Path, CorePaint);
  end;
end;

{ TTulipSmoothCaretDriver }

constructor TTulipSmoothCaretDriver.Create(AControl: TTulipSmoothCaretControl;
  ATailControl: TTulipSpeedTailControl);
begin
  inherited Create(nil);
  FCaretControl := AControl;
  FTailControl := ATailControl;
  FVelX := 0.0;
  FVelY := 0.0;
  FTailVelX := 0.0;
  FTailVelY := 0.0;
  FSmoothTime := 0.056;
  FPhysicsPreset := cpSmooth;
  FSpeedTailEnabled := True;
  FTailLengthMultiplier := 2.1;
  FUseCustomTailColor := False;
  FTailColorOverride := $00FF9E44;
  FPulseProgress := 1.0;
  FPulseActive := False;
  FIsRunning := False;
  FIsPaused := False;
  FSpeed := 1.0;
end;

destructor TTulipSmoothCaretDriver.Destroy;
begin
  Stop;
  inherited Destroy;
end;

function TTulipSmoothCaretDriver.GetControl: TControl;
begin
  Result := FCaretControl;
end;

procedure TTulipSmoothCaretDriver.AddPhase(const APhase: IMotionPhase);
begin
  // Continuous physics driver; phases are not used
end;

procedure TTulipSmoothCaretDriver.ClearPhases;
begin
  Stop;
end;

procedure TTulipSmoothCaretDriver.Pause;
begin
  if FIsRunning then
    FIsPaused := True;
end;

procedure TTulipSmoothCaretDriver.Resume;
begin
  if FIsRunning then
    FIsPaused := False;
end;

function TTulipSmoothCaretDriver.IsRunning: Boolean;
begin
  Result := FIsRunning;
end;

function TTulipSmoothCaretDriver.IsPaused: Boolean;
begin
  Result := FIsPaused;
end;

procedure TTulipSmoothCaretDriver.SetRepeatCount(const ACount: Integer);
begin
  // Not applicable to continuous physics driver
end;

procedure TTulipSmoothCaretDriver.SetAutoreverse(const AEnabled: Boolean);
begin
  // Not applicable to continuous physics driver
end;

procedure TTulipSmoothCaretDriver.SetSpeed(const ASpeed: Single);
begin
  FSpeed := Max(0.05, ASpeed);
end;

function TTulipSmoothCaretDriver.GetSpeed: Single;
begin
  Result := FSpeed;
end;

procedure TTulipSmoothCaretDriver.Seek(const AProgress: Single);
begin
  // Not applicable to continuous physics driver
end;

procedure TTulipSmoothCaretDriver.SetGlideSpeedLevel(const ALevel: Integer);
var
  Clamped: Integer;
begin
  Clamped := EnsureRange(ALevel, 1, 10);
  // 1 = 0.085s (silky slow), 5 = 0.056s (continuous fluid), 10 = 0.020s (snappy)
  FSmoothTime := EnsureRange(0.092 - (Clamped * 0.0072), 0.018, 0.10);
end;

procedure TTulipSmoothCaretDriver.SetTailLengthLevel(const ALevel: Integer);
var
  Clamped: Integer;
begin
  Clamped := EnsureRange(ALevel, 1, 10);
  // 1 = 1.3x (short/subtle), 6 = 2.3x (balanced comet), 10 = 3.1x (long dramatic trail)
  FTailLengthMultiplier := 1.1 + (Clamped * 0.20);
end;

class procedure TTulipSmoothCaretDriver.SmoothDampAxis(var ACurrent, AVelocity: Single;
  const ATarget, ASmoothTime, ADt: Single);
var
  Omega, X, ExpFactor, Change, Temp: Single;
begin
  Omega := 2.0 / Max(0.005, ASmoothTime);
  X := Omega * ADt;
  ExpFactor := 1.0 / (1.0 + X + 0.48 * X * X + 0.235 * X * X * X);
  Change := ACurrent - ATarget;
  Temp := (AVelocity + Omega * Change) * ADt;
  AVelocity := (AVelocity - Omega * Temp) * ExpFactor;
  ACurrent := ATarget + (Change + Temp) * ExpFactor;
end;

class procedure TTulipSmoothCaretDriver.SpringAxis(var ACurrent, AVelocity: Single;
  const ATarget, ASmoothTime, ADampingRatio, ADt: Single);
var
  Omega, Stiffness, Damping, SubDt, Accel: Single;
  Step: Integer;
begin
  Omega := 2.2 / Max(0.010, ASmoothTime);
  Stiffness := Omega * Omega;
  Damping := 2.0 * ADampingRatio * Omega;
  SubDt := ADt * 0.5;
  for Step := 1 to 2 do
  begin
    Accel := (ATarget - ACurrent) * Stiffness - AVelocity * Damping;
    AVelocity := AVelocity + Accel * SubDt;
    ACurrent := ACurrent + AVelocity * SubDt;
  end;
end;

procedure TTulipSmoothCaretDriver.ApplyState;
var
  HeadPt, TailPt: TPointF;
  TailCol: TColor;
begin
  if Assigned(FCaretControl) then
  begin
    FCaretControl.SetMotionState(FCurrentX, FCurrentY, FVelX, FVelY, FPulseProgress);
    if Assigned(FTailControl) then
    begin
      HeadPt := PointF(FCurrentX + CARET_PAD_X, FCurrentY + CARET_PAD_Y);
      TailPt := PointF(FTailX + CARET_PAD_X, FTailY + CARET_PAD_Y);
      if FUseCustomTailColor then
        TailCol := FTailColorOverride
      else
        TailCol := FCaretControl.CaretColor;
      FTailControl.UpdateTail(TailPt, HeadPt, FCaretControl.LineHeight,
        TailCol, FSpeedTailEnabled);
    end;
  end;
end;

procedure TTulipSmoothCaretDriver.SetTarget(const AX, AY: Single; const AImmediate: Boolean;
  const ATriggerPulse: Boolean);
begin
  FTargetX := AX;
  FTargetY := AY;

  if ATriggerPulse then
  begin
    FPulseProgress := 0.0;
    FPulseActive := True;
  end;

  if AImmediate then
  begin
    FCurrentX := AX;
    FCurrentY := AY;
    FVelX := 0.0;
    FVelY := 0.0;
    FTailX := AX;
    FTailY := AY;
    FTailVelX := 0.0;
    FTailVelY := 0.0;
    ApplyState;
    if not FPulseActive then
      Stop
    else if not FIsRunning then
      Start;
    Exit;
  end;

  if not FIsRunning then
    Start;
end;

procedure TTulipSmoothCaretDriver.Start;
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
    FIsPaused := False;
    LEngine.RegisterDriver(LDriver);
  end;
end;

procedure TTulipSmoothCaretDriver.Stop;
var
  LDriver: IMotionDriver;
  LEngine: TFluentMotionEngine;
begin
  if not FIsRunning then
    Exit;

  FIsRunning := False;
  FIsPaused := False;
  LEngine := TFluentMotionEngine.Instance;
  if Assigned(LEngine) and Supports(Self, IMotionDriver, LDriver) then
    LEngine.UnregisterDriver(LDriver);
end;

procedure TTulipSmoothCaretDriver.Reset;
begin
  FPulseActive := False;
  FPulseProgress := 1.0;
  Stop;
end;

procedure TTulipSmoothCaretDriver.Tick(const ADeltaTimeSec: Single);
var
  Dt, TailSmoothTime: Single;
  PosSettled, TailSettled: Boolean;
begin
  if not FIsRunning or not Assigned(FCaretControl) then
    Exit;

  Dt := Min(Max(ADeltaTimeSec, 0.001), 0.05);

  case FPhysicsPreset of
    cpSmooth:
      begin
        SmoothDampAxis(FCurrentX, FVelX, FTargetX, FSmoothTime, Dt);
        SmoothDampAxis(FCurrentY, FVelY, FTargetY, FSmoothTime, Dt);
      end;
    cpSpringy:
      begin
        SpringAxis(FCurrentX, FVelX, FTargetX, FSmoothTime, 0.62, Dt);
        SpringAxis(FCurrentY, FVelY, FTargetY, FSmoothTime, 0.62, Dt);
      end;
    cpSnappy:
      begin
        SmoothDampAxis(FCurrentX, FVelX, FTargetX, FSmoothTime * 0.55, Dt);
        SmoothDampAxis(FCurrentY, FVelY, FTargetY, FSmoothTime * 0.55, Dt);
      end;
  end;

  if FSpeedTailEnabled then
  begin
    // Tail trails behind the gliding caret using configurable length multiplier
    TailSmoothTime := FSmoothTime * FTailLengthMultiplier;
    SmoothDampAxis(FTailX, FTailVelX, FCurrentX, TailSmoothTime, Dt);
    SmoothDampAxis(FTailY, FTailVelY, FCurrentY, TailSmoothTime, Dt);
  end
  else
  begin
    FTailX := FCurrentX;
    FTailY := FCurrentY;
    FTailVelX := 0.0;
    FTailVelY := 0.0;
  end;

  if FPulseActive then
  begin
    FPulseProgress := FPulseProgress + (Dt / 0.26);
    if FPulseProgress >= 1.0 then
    begin
      FPulseProgress := 1.0;
      FPulseActive := False;
    end;
  end;

  PosSettled := (Abs(FTargetX - FCurrentX) < 0.12) and (Abs(FTargetY - FCurrentY) < 0.12) and
    (Abs(FVelX) < 4.0) and (Abs(FVelY) < 4.0);

  if PosSettled then
  begin
    FCurrentX := FTargetX;
    FCurrentY := FTargetY;
    FVelX := 0.0;
    FVelY := 0.0;
  end;

  TailSettled := (not FSpeedTailEnabled) or
    ((Abs(FCurrentX - FTailX) < 0.5) and (Abs(FCurrentY - FTailY) < 0.5) and
     (Abs(FTailVelX) < 4.0) and (Abs(FTailVelY) < 4.0));

  if TailSettled then
  begin
    FTailX := FCurrentX;
    FTailY := FCurrentY;
    FTailVelX := 0.0;
    FTailVelY := 0.0;
  end;

  ApplyState;

  if PosSettled and TailSettled and not FPulseActive then
    Stop;
end;

{ TTulipSmoothCaretNotifier }

function TTulipSmoothCaretNotifier.AllowedEvents: TCodeEditorEvents;
begin
  Result := [cevWindowEvents, cevKeyboardEvents];
end;

{ TTulipSmoothCaretManager }

constructor TTulipSmoothCaretManager.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FEnabled := True;
  FBlinkEnabled := True;
  FPauseBlinkOnTyping := True;
  FExplicitModeOnly := True;
  FBlinkSpeed := 5;
  FGlideSpeed := 5;
  FPhysicsPreset := cpSmooth;
  FMotionGlow := True;
  FElasticLean := False;
  FMotionBlur := False;
  FLandingPulse := False;
  FSpeedTail := True;
  FTailStyle := tsTaperedComet;
  FTailLength := 6;
  FTailOpacity := 75;
  FTailBlur := 4;
  FUseCustomTailColor := False;
  FCustomTailColor := $00FF9E44;
  FUseCustomColor := False;
  FCustomColor := $00FF9E44;
  FIsTypingAction := False;
  FLastTypingTick := 0;
  FNotifierIndex := -1;
  FLastCaretPos := Point(-1, -1);
  FCachedLineHeight := 18;
  LoadSettings;
  if FUseCustomColor then
    FCachedCaretColor := FCustomColor
  else
    FCachedCaretColor := ResolveNativeCaretColor;

  FTail := TTulipSpeedTailControl.Create(Self);
  FTail.TailStyle := FTailStyle;
  FTail.TailOpacity := FTailOpacity;
  FTail.TailBlur := FTailBlur;

  FCaret := TTulipSmoothCaretControl.Create(Self);
  FCaret.CaretColor := FCachedCaretColor;
  ApplyEffectFlagsToCaret;

  FMotionDriver := TTulipSmoothCaretDriver.Create(FCaret, FTail);
  FMotionDriver.SetGlideSpeedLevel(FGlideSpeed);
  FMotionDriver.SetTailLengthLevel(FTailLength);
  FMotionDriver.PhysicsPreset := FPhysicsPreset;
  FMotionDriver.SpeedTailEnabled := FSpeedTail;
  FMotionDriver.UseCustomTailColor := FUseCustomTailColor;
  FMotionDriver.TailColorOverride := FCustomTailColor;

  FActiveInstance := Self;
  InstallIATHooks;
  RegisterEditorNotifier;

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 16; // Idle blink & focus loss check
  FTimer.OnTimer := OnTimerTick;
  FTimer.Enabled := True;
end;

destructor TTulipSmoothCaretManager.Destroy;
var
  PrevEditorHandle: HWND;
begin
  if FActiveInstance = Self then
    FActiveInstance := nil;

  if Assigned(FTimer) then
    FTimer.Enabled := False;

  PrevEditorHandle := 0;
  if Assigned(FLastEditor) and FLastEditor.HandleAllocated then
    PrevEditorHandle := FLastEditor.Handle;

  UnregisterEditorNotifier;
  UninstallIATHooks;
  TThread.RemoveQueuedEvents(nil, DispatchPendingCaretMove);

  DetachCaret;
  FreeAndNil(FMotionDriver);

  if (PrevEditorHandle <> 0) and IsWindow(PrevEditorHandle) and (GetFocus = PrevEditorHandle) then
    ShowCaret(PrevEditorHandle);

  inherited Destroy;
end;

procedure TTulipSmoothCaretManager.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FLastEditor) then
  begin
    FLastEditor := nil;
    DetachCaret;
  end;
end;

procedure TTulipSmoothCaretManager.ApplyEffectFlagsToCaret;
begin
  if Assigned(FCaret) then
  begin
    FCaret.MotionGlow := FMotionGlow;
    FCaret.ElasticLean := FElasticLean;
    FCaret.MotionBlur := FMotionBlur;
    FCaret.LandingPulse := FLandingPulse;
  end;
end;

procedure TTulipSmoothCaretManager.LoadSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly('Software\TulipAwesomeIDE\SmoothCaret') then
    begin
      FEnabled := SafeRegReadBool(Reg, 'Enabled', FEnabled);
      FBlinkEnabled := SafeRegReadBool(Reg, 'BlinkEnabled', FBlinkEnabled);
      FPauseBlinkOnTyping := SafeRegReadBool(Reg, 'PauseBlinkOnTyping', FPauseBlinkOnTyping);
      FExplicitModeOnly := SafeRegReadBool(Reg, 'ExplicitModeOnly', FExplicitModeOnly);
      FBlinkSpeed := SafeRegReadInt(Reg, 'BlinkSpeed', FBlinkSpeed, 1, 10);
      FGlideSpeed := SafeRegReadInt(Reg, 'GlideSpeed', FGlideSpeed, 1, 10);
      FMotionGlow := SafeRegReadBool(Reg, 'MotionGlow', FMotionGlow);
      FElasticLean := SafeRegReadBool(Reg, 'ElasticLean', FElasticLean);
      FSpeedTail := SafeRegReadBool(Reg, 'SpeedTail', FSpeedTail);
      FTailStyle := TTailStyle(SafeRegReadInt(Reg, 'TailStyle', Ord(FTailStyle), Ord(Low(TTailStyle)), Ord(High(TTailStyle))));
      FTailLength := SafeRegReadInt(Reg, 'TailLength', FTailLength, 1, 10);
      FTailOpacity := SafeRegReadInt(Reg, 'TailOpacity', FTailOpacity, 10, 100);
      FTailBlur := SafeRegReadInt(Reg, 'TailBlur', FTailBlur, 0, 10);
      FUseCustomTailColor := SafeRegReadBool(Reg, 'UseCustomTailColor', FUseCustomTailColor);
      FCustomTailColor := SafeRegReadColor(Reg, 'CustomTailColor', FCustomTailColor);
      FUseCustomColor := SafeRegReadBool(Reg, 'UseCustomColor', FUseCustomColor);
      FCustomColor := SafeRegReadColor(Reg, 'CustomColor', FCustomColor);
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipSmoothCaretManager.SaveSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_WRITE);
  try
    try
      Reg.RootKey := HKEY_CURRENT_USER;
      if Reg.OpenKey('Software\TulipAwesomeIDE\SmoothCaret', True) then
      begin
        Reg.WriteBool('Enabled', FEnabled);
        Reg.WriteBool('BlinkEnabled', FBlinkEnabled);
        Reg.WriteBool('PauseBlinkOnTyping', FPauseBlinkOnTyping);
        Reg.WriteBool('ExplicitModeOnly', FExplicitModeOnly);
        Reg.WriteInteger('BlinkSpeed', FBlinkSpeed);
        Reg.WriteInteger('GlideSpeed', FGlideSpeed);
        Reg.WriteInteger('PhysicsPreset', Ord(FPhysicsPreset));
        Reg.WriteBool('MotionGlow', FMotionGlow);
        Reg.WriteBool('ElasticLean', FElasticLean);
        Reg.WriteBool('MotionBlur', FMotionBlur);
        Reg.WriteBool('LandingPulse', FLandingPulse);
        Reg.WriteBool('SpeedTail', FSpeedTail);
        Reg.WriteInteger('TailStyle', Ord(FTailStyle));
        Reg.WriteInteger('TailLength', FTailLength);
        Reg.WriteInteger('TailOpacity', FTailOpacity);
        Reg.WriteInteger('TailBlur', FTailBlur);
        Reg.WriteBool('UseCustomTailColor', FUseCustomTailColor);
        Reg.WriteInteger('CustomTailColor', Integer(FCustomTailColor));
        Reg.WriteBool('UseCustomColor', FUseCustomColor);
        Reg.WriteInteger('CustomColor', Integer(FCustomColor));
      end;
    except
      on E: ERegistryException do
        OutputDebugString(PChar('TulipAwesomeIDE SmoothCaret.SaveSettings error: ' + E.Message));
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipSmoothCaretManager.SetEnabled(const Value: Boolean);
var
  PrevHandle: HWND;
begin
  if FEnabled = Value then
    Exit;

  FEnabled := Value;
  if not FEnabled then
  begin
    PrevHandle := 0;
    if Assigned(FLastEditor) and FLastEditor.HandleAllocated then
      PrevHandle := FLastEditor.Handle;
    DetachCaret;
    if (PrevHandle <> 0) and (GetFocus = PrevHandle) then
    begin
      if Assigned(GOrigShowCaret) then
        GOrigShowCaret(PrevHandle)
      else
        ShowCaret(PrevHandle);
    end;
  end;
end;

procedure TTulipSmoothCaretManager.SetBlinkEnabled(const Value: Boolean);
begin
  if FBlinkEnabled = Value then
    Exit;

  FBlinkEnabled := Value;
  if not FBlinkEnabled then
  begin
    FIdleTicks := 0;
    FBlinkPhase := 0;
    if Assigned(FCaret) then
      FCaret.Alpha := 255;
  end;
end;

procedure TTulipSmoothCaretManager.SetPauseBlinkOnTyping(const Value: Boolean);
begin
  FPauseBlinkOnTyping := Value;
end;

procedure TTulipSmoothCaretManager.SetExplicitModeOnly(const Value: Boolean);
begin
  FExplicitModeOnly := Value;
end;

procedure TTulipSmoothCaretManager.SetBlinkSpeed(const Value: Integer);
begin
  FBlinkSpeed := EnsureRange(Value, 1, 10);
end;

procedure TTulipSmoothCaretManager.SetGlideSpeed(const Value: Integer);
begin
  FGlideSpeed := EnsureRange(Value, 1, 10);
  if Assigned(FMotionDriver) then
    FMotionDriver.SetGlideSpeedLevel(FGlideSpeed);
end;

procedure TTulipSmoothCaretManager.SetPhysicsPreset(const Value: TCaretPhysicsPreset);
begin
  FPhysicsPreset := Value;
  if Assigned(FMotionDriver) then
    FMotionDriver.PhysicsPreset := FPhysicsPreset;
end;

procedure TTulipSmoothCaretManager.SetMotionGlow(const Value: Boolean);
begin
  FMotionGlow := Value;
  ApplyEffectFlagsToCaret;
end;

procedure TTulipSmoothCaretManager.SetElasticLean(const Value: Boolean);
begin
  FElasticLean := Value;
  ApplyEffectFlagsToCaret;
end;

procedure TTulipSmoothCaretManager.SetMotionBlur(const Value: Boolean);
begin
  FMotionBlur := Value;
  ApplyEffectFlagsToCaret;
end;

procedure TTulipSmoothCaretManager.SetLandingPulse(const Value: Boolean);
begin
  FLandingPulse := Value;
  ApplyEffectFlagsToCaret;
end;

procedure TTulipSmoothCaretManager.SetSpeedTail(const Value: Boolean);
begin
  FSpeedTail := Value;
  if Assigned(FMotionDriver) then
    FMotionDriver.SpeedTailEnabled := FSpeedTail;
  if (not FSpeedTail) and Assigned(FTail) then
    FTail.HideTail;
end;

procedure TTulipSmoothCaretManager.SetTailStyle(const Value: TTailStyle);
begin
  FTailStyle := Value;
  if Assigned(FTail) then
    FTail.TailStyle := FTailStyle;
end;

procedure TTulipSmoothCaretManager.SetTailLength(const Value: Integer);
begin
  FTailLength := EnsureRange(Value, 1, 10);
  if Assigned(FMotionDriver) then
    FMotionDriver.SetTailLengthLevel(FTailLength);
end;

procedure TTulipSmoothCaretManager.SetTailOpacity(const Value: Integer);
begin
  FTailOpacity := EnsureRange(Value, 10, 100);
  if Assigned(FTail) then
    FTail.TailOpacity := FTailOpacity;
end;

procedure TTulipSmoothCaretManager.SetTailBlur(const Value: Integer);
begin
  FTailBlur := EnsureRange(Value, 0, 10);
  if Assigned(FTail) then
    FTail.TailBlur := FTailBlur;
end;

procedure TTulipSmoothCaretManager.SetUseCustomTailColor(const Value: Boolean);
begin
  FUseCustomTailColor := Value;
  if Assigned(FMotionDriver) then
    FMotionDriver.UseCustomTailColor := FUseCustomTailColor;
end;

procedure TTulipSmoothCaretManager.SetCustomTailColor(const Value: TColor);
begin
  FCustomTailColor := Value;
  if Assigned(FMotionDriver) then
    FMotionDriver.TailColorOverride := FCustomTailColor;
end;

procedure TTulipSmoothCaretManager.RefreshCaretColor;
begin
  if FUseCustomColor then
    FCachedCaretColor := FCustomColor
  else
    FCachedCaretColor := ResolveNativeCaretColor;

  if Assigned(FCaret) then
  begin
    FCaret.CaretColor := FCachedCaretColor;
    FCaret.Invalidate;
  end;
end;

procedure TTulipSmoothCaretManager.SetUseCustomColor(const Value: Boolean);
begin
  if FUseCustomColor <> Value then
  begin
    FUseCustomColor := Value;
    RefreshCaretColor;
  end;
end;

procedure TTulipSmoothCaretManager.SetCustomColor(const Value: TColor);
begin
  if FCustomColor <> Value then
  begin
    FCustomColor := Value;
    RefreshCaretColor;
  end;
end;

procedure TTulipSmoothCaretManager.RegisterEditorNotifier;
var
  EditorServices: INTACodeEditorServices;
  Notifier: TTulipSmoothCaretNotifier;
begin
  if Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
  begin
    Notifier := TTulipSmoothCaretNotifier.Create;
    Notifier.OnEditorScrolled := HandleEditorScrolled;
    Notifier.OnEditorResized := HandleEditorResized;
    Notifier.OnEditorKeyDown := HandleEditorKeyDown;
    FNotifierIndex := EditorServices.AddEditorEventsNotifier(Notifier);
  end;
end;

procedure TTulipSmoothCaretManager.UnregisterEditorNotifier;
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

function TTulipSmoothCaretManager.ResolveNativeCaretColor: TColor;
var
  Reg: TRegistry;
  ColorStr: string;
  ParsedColor: LongInt;
  EditorServices: INTACodeEditorServices;
  BgColor: TColor;
begin
  Result := clWhite;

  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly('Software\Embarcadero\BDS\37.0\Editor\Options') then
    begin
      ColorStr := Trim(SafeRegReadString(Reg, 'InsCaretColor', ''));
      if (ColorStr <> '') and not SameText(ColorStr, 'clNone') then
      begin
        if IdentToColor(ColorStr, ParsedColor) then
          Exit(TColor(ParsedColor));
        if TryStrToInt(ColorStr, ParsedColor) then
          Exit(TColor(ParsedColor));
      end;
    end;
  finally
    Reg.Free;
  end;

  if Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) and
     Assigned(EditorServices.Options) then
  begin
    BgColor := EditorServices.Options.BackgroundColor[atWhiteSpace];
    Result := EditorServices.Options.FontColor[atIdentifier];
    if (Result = clNone) or (Result = clDefault) then
      Result := EditorServices.Options.FontColor[atWhiteSpace];
    if (Result = clNone) or (Result = clDefault) or (ColorToRGB(Result) = ColorToRGB(BgColor)) then
    begin
      if (GetRValue(ColorToRGB(BgColor)) + GetGValue(ColorToRGB(BgColor)) + GetBValue(ColorToRGB(BgColor))) < 384 then
        Result := clWhite
      else
        Result := clBlack;
    end;
  end;
end;

function TTulipSmoothCaretManager.GetEditorLineHeight(AEditor: TWinControl): Integer;
begin
  // Always delegate to shared ToolsAPI.Editor-aware helper (tracks Ctrl+Wheel zoom & DPI)
  Result := Tulip.AwesomeIDE.Common.GetEditorLineHeight(AEditor);
end;

procedure TTulipSmoothCaretManager.AttachEditor(AEditor: TWinControl; const AInitialPos: TPoint);
var
  TargetX, TargetY: Integer;
begin
  DetachCaret;
  if not Assigned(AEditor) or not AEditor.HandleAllocated then
    Exit;

  FLastEditor := AEditor;
  FLastEditor.FreeNotification(Self);
  FCachedLineHeight := GetEditorLineHeight(AEditor);
  if FUseCustomColor then
    FCachedCaretColor := FCustomColor
  else
    FCachedCaretColor := ResolveNativeCaretColor;
  HideCaret(AEditor.Handle);

  FTail.Parent := AEditor;
  FTail.HideTail;

  FCaret.CaretColor := FCachedCaretColor;
  FCaret.LineHeight := FCachedLineHeight;
  FCaret.Parent := AEditor;

  TargetX := AInitialPos.X - CARET_PAD_X;
  TargetY := AInitialPos.Y - CARET_PAD_Y;

  if Assigned(FMotionDriver) then
    FMotionDriver.SetTarget(TargetX, TargetY, True, False);

  FLastCaretPos := AInitialPos;
  FCaret.Alpha := 255;
  FCaret.Visible := True;
  FCaret.BringToFront;
  FIdleTicks := 0;
  FBlinkPhase := 0;
end;

procedure TTulipSmoothCaretManager.DetachCaret;
begin
  if Assigned(FLastEditor) then
  begin
    FLastEditor.RemoveFreeNotification(Self);
    FLastEditor := nil;
  end;
  if Assigned(FMotionDriver) then
    FMotionDriver.Reset;
  if Assigned(FTail) then
  begin
    FTail.HideTail;
    FTail.Parent := nil;
  end;
  if Assigned(FCaret) then
  begin
    FCaret.Visible := False;
    FCaret.Parent := nil;
  end;
  FLastCaretPos := Point(-1, -1);
end;

procedure TTulipSmoothCaretManager.DispatchPendingCaretMove;
var
  Wnd: HWND;
  X, Y: Integer;
  ActiveCtrl: TWinControl;
begin
  GPendingCaretQueued := False;
  if (csDestroying in ComponentState) or (not GHooksInstalled) then
    Exit;
  Wnd := GPendingCaretWnd;
  X := GPendingCaretX;
  Y := GPendingCaretY;
  if (Wnd = 0) or not IsWindow(Wnd) or not IsEditControlHandle(Wnd) then
    Exit;

  ActiveCtrl := FindControl(Wnd);
  if not Assigned(ActiveCtrl) then
    Exit;

  if FEnabled then
    NotifyCaretMoved(X, Y, False);

  // Zero-latency synchronized broadcast (same message tick / same VSync frame)
  // AFTER TEditControl finishes its WM_LBUTTONDOWN / mouse state handling.
  BroadcastCaretMoved(ActiveCtrl, X, Y);
end;

procedure TTulipSmoothCaretManager.NotifyCaretMoved(const AX, AY: Integer; const AImmediate: Boolean);
var
  FocusWnd: HWND;
  ActiveCtrl: TWinControl;
  TargetX, TargetY, DeltaX, DeltaY: Integer;
  ShouldSnap, TriggerPulse: Boolean;
begin
  if not FEnabled then
    Exit;

  FocusWnd := GetFocus;
  if FocusWnd = 0 then
    Exit;

  ActiveCtrl := FindControl(FocusWnd);
  if not Assigned(ActiveCtrl) or not SameText(ActiveCtrl.ClassName, 'TEditControl') then
    Exit;

  if FLastEditor <> ActiveCtrl then
  begin
    AttachEditor(ActiveCtrl, Point(AX, AY));
    Exit;
  end;

  // Keep caret & speed tail height locked to live font/zoom size
  TargetX := GetEditorLineHeight(ActiveCtrl);
  if TargetX <> FCachedLineHeight then
  begin
    FCachedLineHeight := TargetX;
    FCaret.LineHeight := FCachedLineHeight;
  end;

  if (not AImmediate) and (AX = FLastCaretPos.X) and (AY = FLastCaretPos.Y) then
    Exit;

  DeltaX := Abs(AX - FLastCaretPos.X);
  DeltaY := Abs(AY - FLastCaretPos.Y);
  FLastCaretPos := Point(AX, AY);

  if FPauseBlinkOnTyping or not FBlinkEnabled then
  begin
    FIdleTicks := 0;
    FBlinkPhase := 0;
    FCaret.Alpha := 255;
  end;
  if not FCaret.Visible then
    FCaret.Visible := True;

  TargetX := AX - CARET_PAD_X;
  TargetY := AY - CARET_PAD_Y;

  ShouldSnap := AImmediate or
    (FExplicitModeOnly and FIsTypingAction and
     ((GetKeyState(VK_LBUTTON) and $8000) = 0) and
     ((GetTickCount64 - FLastTypingTick) < 120));

  // Trigger landing pulse on noticeable jumps (line jumps or distant clicks/navigation)
  TriggerPulse := FLandingPulse and (not AImmediate) and (not ShouldSnap) and
    ((DeltaY >= FCachedLineHeight * 2) or (DeltaX >= 48));

  if Assigned(FMotionDriver) then
    FMotionDriver.SetTarget(TargetX, TargetY, ShouldSnap, TriggerPulse);
end;

procedure TTulipSmoothCaretManager.HandleEditorKeyDown(const Editor: TWinControl;
  Key: Word; Shift: TShiftState; var Handled: Boolean);
begin
  if not FEnabled then
    Exit;

  case Key of
    VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN,
    VK_HOME, VK_END, VK_PRIOR, VK_NEXT,
    VK_SHIFT, VK_CONTROL, VK_MENU, VK_ESCAPE:
      begin
        FIsTypingAction := False;
        Exit;
      end;
  end;

  if (ssCtrl in Shift) or (ssAlt in Shift) then
  begin
    FIsTypingAction := False;
    Exit;
  end;

  FIsTypingAction := True;
  FLastTypingTick := GetTickCount64;
end;

procedure TTulipSmoothCaretManager.HandleEditorScrolled(const Editor: TWinControl;
  const Direction: TCodeEditorScrollDirection);
var
  Pt: TPoint;
begin
  if FEnabled and Assigned(Editor) and (Editor = FLastEditor) and GetCaretPos(Pt) then
    NotifyCaretMoved(Pt.X, Pt.Y, True);
end;

procedure TTulipSmoothCaretManager.HandleEditorResized(const Editor: TWinControl);
var
  Pt: TPoint;
begin
  if FEnabled and Assigned(Editor) and (Editor = FLastEditor) then
  begin
    FCachedLineHeight := GetEditorLineHeight(Editor);
    FCaret.LineHeight := FCachedLineHeight;
    if GetCaretPos(Pt) then
      NotifyCaretMoved(Pt.X, Pt.Y, True);
  end;
end;

procedure TTulipSmoothCaretManager.OnTimerTick(Sender: TObject);
var
  FocusWnd: HWND;
  ActiveCtrl: TWinControl;
  Pt: TPoint;
  CurLineH: Integer;
  NewAlpha: Byte;
begin
  if not FEnabled then
  begin
    DetachCaret;
    Exit;
  end;

  FocusWnd := GetFocus;
  if (FocusWnd = 0) or not IsEditControlHandle(FocusWnd) then
  begin
    if Assigned(FLastEditor) then
      DetachCaret;
    Exit;
  end;

  ActiveCtrl := FindControl(FocusWnd);
  if not Assigned(ActiveCtrl) then
    Exit;

  if FLastEditor <> ActiveCtrl then
  begin
    if GetCaretPos(Pt) then
      AttachEditor(ActiveCtrl, Pt);
    Exit;
  end;

  // Live font/zoom size tracking even when caret is idle (e.g. Ctrl+Wheel zoom)
  CurLineH := GetEditorLineHeight(ActiveCtrl);
  if CurLineH <> FCachedLineHeight then
  begin
    FCachedLineHeight := CurLineH;
    FCaret.LineHeight := FCachedLineHeight;
    if GetCaretPos(Pt) then
      NotifyCaretMoved(Pt.X, Pt.Y, True);
  end;

  if not FBlinkEnabled then
  begin
    if FCaret.Alpha <> 255 then
      FCaret.Alpha := 255;
    Exit;
  end;

  Inc(FIdleTicks);
  if (not FPauseBlinkOnTyping) or (FIdleTicks > 30) then
  begin
    FBlinkPhase := FBlinkPhase + (0.025 + (FBlinkSpeed - 1) * 0.015);
    if FBlinkPhase >= 2.0 * Pi then
      FBlinkPhase := FBlinkPhase - 2.0 * Pi;
    NewAlpha := Round(128 + 127 * Cos(FBlinkPhase));
    FCaret.Alpha := NewAlpha;
  end;
end;

end.
