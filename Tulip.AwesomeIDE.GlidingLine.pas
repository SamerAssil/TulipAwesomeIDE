{*******************************************************************************
  TulipAwesomeIDE - Gliding Active Line Highlight (Native PaintLine Background)

  Unit:      Tulip.AwesomeIDE.GlidingLine
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.GlidingLine;

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Math,
  System.Win.Registry,
  Vcl.Controls,
  Vcl.ExtCtrls,
  Vcl.Graphics,
  ToolsAPI,
  ToolsAPI.Editor,
  Tulip.FluentMotion.VCL.Interfaces,
  Tulip.FluentMotion.VCL.Engine,
  Tulip.AwesomeIDE.Common;

type
  TTulipGlidingLineMode = (glmFullLine, glmAccentBarOnly);

  TTulipGlidingLineNotifier = class(TNTACodeEditorNotifier)
  protected
    function AllowedEvents: TCodeEditorEvents; override;
    function AllowedLineStages: TPaintLineStages; override;
  end;

  TTulipGlidingLineManager = class(TComponent, IMotionDriver)
  private
    FTimer: TTimer;
    FNotifierIndex: Integer;
    FLastEditor: TWinControl;
    FCachedLineHeight: Integer;
    FCachedBgColor: TColor;
    FCachedThemeHighlightColor: TColor;
    FHasThemeHighlight: Boolean;
    FCurrentY: Single;
    FTargetY: Single;
    FVelY: Single;
    FIsRunning: Boolean;
    FEnabled: Boolean;
    FMode: TTulipGlidingLineMode;
    FGlideSpeed: Integer;
    FOpacity: Integer;
    FUseThemeColor: Boolean;
    FLineColor: TColor;
    FShowAccentBar: Boolean;
    procedure SetEnabled(const Value: Boolean);
    procedure SetMode(const Value: TTulipGlidingLineMode);
    procedure SetGlideSpeed(const Value: Integer);
    procedure SetUseThemeColor(const Value: Boolean);
    procedure SetLineColor(const Value: TColor);
    procedure SetOpacity(const Value: Integer);
    procedure SetShowAccentBar(const Value: Boolean);
    function ResolveEffectiveColor: TColor;
    procedure RefreshThemeColors;
    procedure RefreshEditorVisual;
    procedure RegisterNotifier;
    procedure UnregisterNotifier;
    procedure InvalidateBand(AEditor: TWinControl; const AOldY, ANewY: Single);
    procedure HandleEditorScrolled(const Editor: TWinControl; const Direction: TCodeEditorScrollDirection);
    procedure HandleEditorResized(const Editor: TWinControl);
    procedure HandleEditorPaintLine(const Rect: TRect; const Stage: TPaintLineStage;
      const BeforeEvent: Boolean; var AllowDefaultPainting: Boolean;
      const Context: INTACodeEditorPaintContext);
    procedure HandleEditorPaintText(const Rect: TRect; const ColNum: SmallInt;
      const Text: string; const SyntaxCode: TOTASyntaxCode;
      const Hilight, BeforeEvent: Boolean; var AllowDefaultPainting: Boolean;
      const Context: INTACodeEditorPaintContext);
    procedure HandleCaretMoved(AEditor: TWinControl; const AX, AY: Integer);
    procedure OnPollTimer(Sender: TObject);
    procedure AttachEditor(AEditor: TWinControl; const AY: Integer);
    procedure DetachEditor;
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
    property Mode: TTulipGlidingLineMode read FMode write SetMode;
    property GlideSpeed: Integer read FGlideSpeed write SetGlideSpeed;
    property Opacity: Integer read FOpacity write SetOpacity;
    property UseThemeColor: Boolean read FUseThemeColor write SetUseThemeColor;
    property LineColor: TColor read FLineColor write SetLineColor;
    property ShowAccentBar: Boolean read FShowAccentBar write SetShowAccentBar;
  end;

implementation

function BlendColors(const ABgColor, AFgColor: TColor; const AAlpha: Single): TColor;
var
  BgRGB, FgRGB: LongInt;
  A, InvA: Single;
  R, G, B: Byte;
begin
  A := EnsureRange(AAlpha, 0.0, 1.0);
  InvA := 1.0 - A;
  BgRGB := ColorToRGB(ABgColor);
  FgRGB := ColorToRGB(AFgColor);
  R := EnsureRange(Round(GetRValue(BgRGB) * InvA + GetRValue(FgRGB) * A), 0, 255);
  G := EnsureRange(Round(GetGValue(BgRGB) * InvA + GetGValue(FgRGB) * A), 0, 255);
  B := EnsureRange(Round(GetBValue(BgRGB) * InvA + GetBValue(FgRGB) * A), 0, 255);
  Result := RGB(R, G, B);
end;

{ TTulipGlidingLineNotifier }

function TTulipGlidingLineNotifier.AllowedEvents: TCodeEditorEvents;
begin
  Result := [cevWindowEvents, cevPaintLineEvents, cevPaintTextEvents];
end;

function TTulipGlidingLineNotifier.AllowedLineStages: TPaintLineStages;
begin
  Result := [plsBackground, plsEndPaint];
end;

{ TTulipGlidingLineManager }

constructor TTulipGlidingLineManager.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FNotifierIndex := -1;
  FEnabled := True;
  FMode := glmFullLine;
  FGlideSpeed := 6;
  FOpacity := 18;
  FUseThemeColor := True;
  FLineColor := $00FF9E44;
  FShowAccentBar := True;
  FCachedLineHeight := 18;
  FCachedBgColor := clNone;
  FCachedThemeHighlightColor := clNone;
  FHasThemeHighlight := False;
  FIsRunning := False;
  LoadSettings;
  RefreshThemeColors;

  RegisterNotifier;
  RegisterCaretMovedListener(HandleCaretMoved);

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 45;
  FTimer.OnTimer := OnPollTimer;
  FTimer.Enabled := True;
end;

destructor TTulipGlidingLineManager.Destroy;
begin
  if Assigned(FTimer) then
    FTimer.Enabled := False;
  UnregisterCaretMovedListener(HandleCaretMoved);
  UnregisterNotifier;
  Stop;
  DetachEditor;
  inherited Destroy;
end;

procedure TTulipGlidingLineManager.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FLastEditor) then
  begin
    FLastEditor := nil;
    Stop;
  end;
end;

procedure TTulipGlidingLineManager.SetGlideSpeed(const Value: Integer);
begin
  FGlideSpeed := EnsureRange(Value, 1, 10);
end;

procedure TTulipGlidingLineManager.RefreshThemeColors;
var
  EditorServices: INTACodeEditorServices;
  BgCol, HiCol: TColor;
begin
  FCachedBgColor := clNone;
  FCachedThemeHighlightColor := clNone;
  FHasThemeHighlight := False;

  if Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) and
     Assigned(EditorServices.Options) then
  begin
    BgCol := EditorServices.Options.BackgroundColor[atWhiteSpace];
    HiCol := EditorServices.Options.BackgroundColor[atLineHighlight];
    if (BgCol <> clNone) and (BgCol <> clDefault) then
      FCachedBgColor := ColorToRGB(BgCol);
    if (HiCol <> clNone) and (HiCol <> clDefault) and (ColorToRGB(HiCol) <> ColorToRGB(BgCol)) then
    begin
      FCachedThemeHighlightColor := ColorToRGB(HiCol);
      FHasThemeHighlight := True;
    end;
  end;
end;

function TTulipGlidingLineManager.ResolveEffectiveColor: TColor;
begin
  if FUseThemeColor and FHasThemeHighlight then
    Result := FCachedThemeHighlightColor
  else
    Result := FLineColor;
end;

procedure TTulipGlidingLineManager.RefreshEditorVisual;
var
  EditorServices: INTACodeEditorServices;
begin
  RefreshThemeColors;
  if Assigned(FLastEditor) then
  begin
    if Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
      EditorServices.InvalidateEditor(FLastEditor)
    else
      InvalidateBand(FLastEditor, FCurrentY, FTargetY);
  end;
end;

procedure TTulipGlidingLineManager.LoadSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly(TULIP_IDE_REG_ROOT + 'GlidingLine') then
    begin
      FEnabled := SafeRegReadBool(Reg, 'Enabled', FEnabled);
      FMode := TTulipGlidingLineMode(SafeRegReadInt(Reg, 'Mode', Ord(FMode),
        Ord(Low(TTulipGlidingLineMode)), Ord(High(TTulipGlidingLineMode))));
      FGlideSpeed := SafeRegReadInt(Reg, 'GlideSpeed', FGlideSpeed, 1, 10);
      FOpacity := SafeRegReadInt(Reg, 'Opacity', FOpacity, 5, 80);
      FUseThemeColor := SafeRegReadBool(Reg, 'UseThemeColor', FUseThemeColor);
      FLineColor := SafeRegReadColor(Reg, 'LineColor', FLineColor);
      FShowAccentBar := SafeRegReadBool(Reg, 'ShowAccentBar', FShowAccentBar);
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipGlidingLineManager.SaveSettings;
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create(KEY_WRITE);
  try
    try
      Reg.RootKey := HKEY_CURRENT_USER;
      if Reg.OpenKey(TULIP_IDE_REG_ROOT + 'GlidingLine', True) then
      begin
        Reg.WriteBool('Enabled', FEnabled);
        Reg.WriteInteger('Mode', Ord(FMode));
        Reg.WriteInteger('GlideSpeed', FGlideSpeed);
        Reg.WriteInteger('Opacity', FOpacity);
        Reg.WriteBool('UseThemeColor', FUseThemeColor);
        Reg.WriteInteger('LineColor', Integer(FLineColor));
        Reg.WriteBool('ShowAccentBar', FShowAccentBar);
      end;
    except
      on E: ERegistryException do
        OutputDebugString(PChar('TulipAwesomeIDE GlidingLine.SaveSettings error: ' + E.Message));
    end;
  finally
    Reg.Free;
  end;
end;

procedure TTulipGlidingLineManager.SetEnabled(const Value: Boolean);
var
  PrevEd: TWinControl;
  EditorServices: INTACodeEditorServices;
begin
  if FEnabled = Value then
    Exit;
  FEnabled := Value;
  PrevEd := FLastEditor;
  if not FEnabled then
  begin
    Stop;
    DetachEditor;
  end;
  if Assigned(PrevEd) and
     Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
    EditorServices.InvalidateEditor(PrevEd);
end;

procedure TTulipGlidingLineManager.SetMode(const Value: TTulipGlidingLineMode);
begin
  if FMode = Value then
    Exit;
  FMode := Value;
  RefreshEditorVisual;
end;

procedure TTulipGlidingLineManager.SetUseThemeColor(const Value: Boolean);
begin
  if FUseThemeColor = Value then
    Exit;
  FUseThemeColor := Value;
  RefreshEditorVisual;
end;

procedure TTulipGlidingLineManager.SetLineColor(const Value: TColor);
begin
  FLineColor := Value;
  RefreshEditorVisual;
end;

procedure TTulipGlidingLineManager.SetOpacity(const Value: Integer);
begin
  FOpacity := EnsureRange(Value, 5, 80);
  if Assigned(FLastEditor) then
    InvalidateBand(FLastEditor, FCurrentY, FCurrentY);
end;

procedure TTulipGlidingLineManager.SetShowAccentBar(const Value: Boolean);
begin
  FShowAccentBar := Value;
  if Assigned(FLastEditor) then
    InvalidateBand(FLastEditor, FCurrentY, FCurrentY);
end;

procedure TTulipGlidingLineManager.RegisterNotifier;
var
  EditorServices: INTACodeEditorServices;
  Notifier: TTulipGlidingLineNotifier;
begin
  if Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
  begin
    Notifier := TTulipGlidingLineNotifier.Create;
    Notifier.OnEditorScrolled := HandleEditorScrolled;
    Notifier.OnEditorResized := HandleEditorResized;
    Notifier.OnEditorPaintLine := HandleEditorPaintLine;
    Notifier.OnEditorPaintText := HandleEditorPaintText;
    FNotifierIndex := EditorServices.AddEditorEventsNotifier(Notifier);
  end;
end;

procedure TTulipGlidingLineManager.UnregisterNotifier;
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

procedure TTulipGlidingLineManager.InvalidateBand(AEditor: TWinControl;
  const AOldY, ANewY: Single);
var
  DirtyRect: TRect;
  MinTop, MaxBottom, LineH: Integer;
begin
  if not Assigned(AEditor) or not AEditor.HandleAllocated then
    Exit;

  LineH := Max(10, FCachedLineHeight);
  MinTop := Floor(Min(AOldY, ANewY)) - 2;
  MaxBottom := Ceil(Max(AOldY, ANewY)) + LineH + 2;
  DirtyRect := TRect.Create(
    0,
    Max(0, MinTop),
    AEditor.ClientWidth,
    Min(AEditor.ClientHeight, MaxBottom));

  if (DirtyRect.Width > 0) and (DirtyRect.Height > 0) then
    InvalidateRect(AEditor.Handle, @DirtyRect, False);
end;

procedure TTulipGlidingLineManager.HandleEditorPaintLine(const Rect: TRect;
  const Stage: TPaintLineStage; const BeforeEvent: Boolean;
  var AllowDefaultPainting: Boolean; const Context: INTACodeEditorPaintContext);
var
  LineStates: TCodeEditorLineStates;
  CodeR, BarRect, OverlapRect, AccentRect: TRect;
  OffsetY, BarTop, BarBottom: Integer;
  HasOverlap: Boolean;
  BgCol, EffectiveCol, FillCol: TColor;
  OldStyle: TBrushStyle;
  OldColor: TColor;
  Alpha, AccentAlpha: Single;
begin
  if (not FEnabled) or (not (Stage in [plsBackground, plsEndPaint])) or
     (not Assigned(FLastEditor)) or (not Assigned(Context)) or
     (Context.EditControl <> FLastEditor) or
     (not Assigned(Context.Canvas)) or (not Assigned(Context.LineState)) then
    Exit;

  if FCachedBgColor = clNone then
    RefreshThemeColors;
  if FCachedBgColor <> clNone then
    BgCol := FCachedBgColor
  else
    BgCol := ColorToRGB(clWindow);

  CodeR := Context.LineState.CodeRect;
  if CodeR.Height > 0 then
    OffsetY := Rect.Top - CodeR.Top
  else
    OffsetY := 0;

  BarTop := Round(FCurrentY) + OffsetY;
  BarBottom := BarTop + Max(10, FCachedLineHeight);
  BarRect := TRect.Create(Rect.Left, BarTop, Rect.Right, BarBottom);
  HasOverlap := IntersectRect(OverlapRect, Rect, BarRect);

  EffectiveCol := ResolveEffectiveColor;
  Alpha := FOpacity / 100.0;
  AccentAlpha := Min(1.0, Max(0.55, Alpha * 3.0));

  LineStates := Context.LineState.State;

  if Stage = plsEndPaint then
  begin
    // Draw the 3px accent bar after text painting so leading whitespace tokens cannot erase it.
    if (not BeforeEvent) and HasOverlap and
       ((FMode = glmAccentBarOnly) or FShowAccentBar) and
       (not ((eleExecution in LineStates) or
             (eleBreakpoint in LineStates) or
             (eleErrorLine in LineStates))) then
    begin
      OldStyle := Context.Canvas.Brush.Style;
      OldColor := Context.Canvas.Brush.Color;
      try
        AccentRect := TRect.Create(OverlapRect.Left, OverlapRect.Top,
          Min(OverlapRect.Right, OverlapRect.Left + 3), OverlapRect.Bottom);
        Context.Canvas.Brush.Style := bsSolid;
        Context.Canvas.Brush.Color := BlendColors(BgCol, EffectiveCol, AccentAlpha);
        Context.Canvas.FillRect(AccentRect);
      finally
        Context.Canvas.Brush.Style := OldStyle;
        Context.Canvas.Brush.Color := OldColor;
      end;
    end;
    Exit;
  end;

  if FMode = glmAccentBarOnly then
    Exit;

  // glmFullLine: paint natively in plsBackground (BeforeEvent) behind text —
  // never clipped by caret invalidations and never erased by direct DC text draws.
  if not BeforeEvent then
    Exit;

  // Keep debugger execution lines, breakpoints, and error lines completely intact.
  if (eleExecution in LineStates) or
     (eleBreakpoint in LineStates) or
     (eleErrorLine in LineStates) then
    Exit;

  if (eleLineHighlight in LineStates) or HasOverlap then
  begin
    AllowDefaultPainting := False;
    OldStyle := Context.Canvas.Brush.Style;
    OldColor := Context.Canvas.Brush.Color;
    try
      Context.Canvas.Brush.Style := bsSolid;
      Context.Canvas.Brush.Color := BgCol;
      Context.Canvas.FillRect(Rect);

      if HasOverlap then
      begin
        FillCol := BlendColors(BgCol, EffectiveCol, Alpha);
        Context.Canvas.Brush.Color := FillCol;
        Context.Canvas.FillRect(OverlapRect);
      end;
    finally
      Context.Canvas.Brush.Style := OldStyle;
      Context.Canvas.Brush.Color := OldColor;
    end;
  end;
end;

procedure TTulipGlidingLineManager.HandleEditorPaintText(const Rect: TRect;
  const ColNum: SmallInt; const Text: string; const SyntaxCode: TOTASyntaxCode;
  const Hilight, BeforeEvent: Boolean; var AllowDefaultPainting: Boolean;
  const Context: INTACodeEditorPaintContext);
var
  LineStates: TCodeEditorLineStates;
  CodeR, BarRect, OverlapRect: TRect;
  OffsetY, BarTop, BarBottom: Integer;
  BgCol, TokenBg, FillCol: TColor;
  Alpha: Single;
begin
  if (not FEnabled) or (FMode <> glmFullLine) or (not BeforeEvent) or Hilight or
     (not Assigned(FLastEditor)) or (not Assigned(Context)) or
     (Context.EditControl <> FLastEditor) or
     (not Assigned(Context.Canvas)) or (not Assigned(Context.LineState)) then
    Exit;

  LineStates := Context.LineState.State;
  if (eleExecution in LineStates) or
     (eleBreakpoint in LineStates) or
     (eleErrorLine in LineStates) then
    Exit;

  if FCachedBgColor = clNone then
    RefreshThemeColors;
  if FCachedBgColor <> clNone then
    BgCol := FCachedBgColor
  else
    BgCol := ColorToRGB(clWindow);

  // Preserve custom token backgrounds (e.g., search matches, sync-edit, marked blocks).
  TokenBg := ColorToRGB(Context.Canvas.Brush.Color);
  if (Context.Canvas.Brush.Color <> clNone) and
     (Context.Canvas.Brush.Color <> clDefault) and
     (TokenBg <> BgCol) and
     ((not FHasThemeHighlight) or (TokenBg <> FCachedThemeHighlightColor)) then
    Exit;

  CodeR := Context.LineState.CodeRect;
  if CodeR.Height > 0 then
    OffsetY := Rect.Top - CodeR.Top
  else
    OffsetY := 0;

  BarTop := Round(FCurrentY) + OffsetY;
  BarBottom := BarTop + Max(10, FCachedLineHeight);
  BarRect := TRect.Create(Rect.Left, BarTop, Rect.Right, BarBottom);

  if IntersectRect(OverlapRect, Rect, BarRect) then
  begin
    Alpha := FOpacity / 100.0;
    FillCol := BlendColors(BgCol, ResolveEffectiveColor, Alpha);
    if (OverlapRect.Height * 2) >= Rect.Height then
      Context.Canvas.Brush.Color := FillCol
    else
      Context.Canvas.Brush.Color := BgCol;
    Context.Canvas.Brush.Style := bsClear;
  end
  else if eleLineHighlight in LineStates then
  begin
    // While the gliding bar is away from the IDE's current line, keep token bg clean.
    Context.Canvas.Brush.Color := BgCol;
    Context.Canvas.Brush.Style := bsClear;
  end;
end;

procedure TTulipGlidingLineManager.HandleEditorScrolled(const Editor: TWinControl;
  const Direction: TCodeEditorScrollDirection);
var
  Pt: TPoint;
  PrevY: Single;
  LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine: Integer;
begin
  if FEnabled and Assigned(Editor) and (Editor = FLastEditor) and
     Editor.HandleAllocated and (GetFocus = Editor.Handle) and GetCaretPos(Pt) then
  begin
    PrevY := FCurrentY;
    GetEditorLineMetrics(Editor, Pt.Y, LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine);
    FCachedLineHeight := LineH;
    FCurrentY := LineTop;
    FTargetY := LineTop;
    FVelY := 0;
    Stop;
    InvalidateBand(Editor, PrevY, FCurrentY);
  end;
end;

procedure TTulipGlidingLineManager.HandleEditorResized(const Editor: TWinControl);
var
  Pt: TPoint;
  PrevY: Single;
  LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine: Integer;
begin
  if FEnabled and Assigned(Editor) and (Editor = FLastEditor) and Editor.HandleAllocated then
  begin
    PrevY := FCurrentY;
    if (GetFocus = Editor.Handle) and GetCaretPos(Pt) then
    begin
      GetEditorLineMetrics(Editor, Pt.Y, LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine);
      FCachedLineHeight := LineH;
      FCurrentY := LineTop;
      FTargetY := LineTop;
      FVelY := 0;
      Stop;
    end
    else
      FCachedLineHeight := GetEditorLineHeight(Editor);
    InvalidateBand(Editor, PrevY, FCurrentY);
  end;
end;

procedure TTulipGlidingLineManager.AttachEditor(AEditor: TWinControl; const AY: Integer);
var
  PrevEd: TWinControl;
  PrevY: Single;
  LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine: Integer;
begin
  Stop;
  PrevEd := FLastEditor;
  PrevY := FCurrentY;
  if Assigned(FLastEditor) then
    FLastEditor.RemoveFreeNotification(Self);

  RefreshThemeColors;
  FLastEditor := AEditor;
  if Assigned(FLastEditor) then
    FLastEditor.FreeNotification(Self);

  if Assigned(PrevEd) and (PrevEd <> AEditor) then
    InvalidateBand(PrevEd, PrevY, PrevY);

  if not GetEditorLineMetrics(AEditor, AY, LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine) then
    Exit;
  FCachedLineHeight := LineH;
  FCurrentY := LineTop;
  FTargetY := LineTop;
  FVelY := 0;
  InvalidateBand(AEditor, FCurrentY, FCurrentY);
end;

procedure TTulipGlidingLineManager.DetachEditor;
var
  PrevEd: TWinControl;
  PrevY: Single;
begin
  PrevEd := FLastEditor;
  PrevY := FCurrentY;
  if Assigned(FLastEditor) then
  begin
    FLastEditor.RemoveFreeNotification(Self);
    FLastEditor := nil;
  end;
  if Assigned(PrevEd) then
    InvalidateBand(PrevEd, PrevY, PrevY);
end;

procedure TTulipGlidingLineManager.HandleCaretMoved(AEditor: TWinControl;
  const AX, AY: Integer);
var
  PrevY: Single;
  LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine: Integer;
begin
  if not FEnabled or not Assigned(AEditor) then
    Exit;

  if AEditor <> FLastEditor then
  begin
    AttachEditor(AEditor, AY);
    Exit;
  end;

  if not GetEditorLineMetrics(AEditor, AY, LineTop, LineH, LineEndX, CodeLeft, CodeRight, LogicalLine) then
    Exit;

  if LineH <> FCachedLineHeight then
  begin
    PrevY := FCurrentY;
    FCachedLineHeight := LineH;
    FCurrentY := LineTop;
    FTargetY := LineTop;
    FVelY := 0;
    Stop;
    InvalidateBand(AEditor, PrevY, FCurrentY);
    Exit;
  end;

  if Abs(FTargetY - LineTop) > 0.5 then
  begin
    FTargetY := LineTop;
    Start;
  end;
end;

procedure TTulipGlidingLineManager.OnPollTimer(Sender: TObject);
var
  Editor: TWinControl;
  Pt: TPoint;
begin
  if not FEnabled then
  begin
    if Assigned(FLastEditor) then
      DetachEditor;
    Exit;
  end;

  Editor := GetActiveEditControl;
  if not Assigned(Editor) then
  begin
    if Assigned(FLastEditor) then
      DetachEditor;
    Exit;
  end;

  if Editor.HandleAllocated and (GetFocus = Editor.Handle) and GetCaretPos(Pt) then
    HandleCaretMoved(Editor, Pt.X, Pt.Y);
end;

{ IMotionDriver }

function TTulipGlidingLineManager.GetControl: TControl;
begin
  Result := FLastEditor;
end;

procedure TTulipGlidingLineManager.AddPhase(const APhase: IMotionPhase);
begin
end;

procedure TTulipGlidingLineManager.ClearPhases;
begin
  Stop;
end;

procedure TTulipGlidingLineManager.Start;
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

procedure TTulipGlidingLineManager.Stop;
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

procedure TTulipGlidingLineManager.Reset;
begin
  Stop;
  FVelY := 0;
end;

procedure TTulipGlidingLineManager.Pause;
begin
end;

procedure TTulipGlidingLineManager.Resume;
begin
end;

function TTulipGlidingLineManager.IsRunning: Boolean;
begin
  Result := FIsRunning;
end;

function TTulipGlidingLineManager.IsPaused: Boolean;
begin
  Result := False;
end;

procedure TTulipGlidingLineManager.Tick(const ADeltaTimeSec: Single);
var
  Dt, SmoothTime, Omega, X, ExpFactor, Change, Temp, PrevY: Single;
begin
  if not FIsRunning or not Assigned(FLastEditor) or not FLastEditor.HandleAllocated then
  begin
    Stop;
    Exit;
  end;

  PrevY := FCurrentY;
  Dt := EnsureRange(ADeltaTimeSec, 0.001, 0.05);
  SmoothTime := EnsureRange(0.095 - (EnsureRange(FGlideSpeed, 1, 10) * 0.0075), 0.018, 0.10);
  Omega := 2.0 / SmoothTime;
  X := Omega * Dt;
  ExpFactor := 1.0 / (1.0 + X + 0.48 * X * X + 0.235 * X * X * X);
  Change := FCurrentY - FTargetY;
  Temp := (FVelY + Omega * Change) * Dt;
  FVelY := (FVelY - Omega * Temp) * ExpFactor;
  FCurrentY := FTargetY + (Change + Temp) * ExpFactor;

  if (Abs(FTargetY - FCurrentY) < 0.25) and (Abs(FVelY) < 3.0) then
  begin
    FCurrentY := FTargetY;
    FVelY := 0;
    InvalidateBand(FLastEditor, PrevY, FCurrentY);
    Stop;
    Exit;
  end;

  if Round(FCurrentY) <> Round(PrevY) then
    InvalidateBand(FLastEditor, PrevY, FCurrentY);
end;

procedure TTulipGlidingLineManager.SetRepeatCount(const ACount: Integer);
begin
end;

procedure TTulipGlidingLineManager.SetAutoreverse(const AEnabled: Boolean);
begin
end;

procedure TTulipGlidingLineManager.SetSpeed(const ASpeed: Single);
begin
end;

function TTulipGlidingLineManager.GetSpeed: Single;
begin
  Result := 1.0;
end;

procedure TTulipGlidingLineManager.Seek(const AProgress: Single);
begin
end;

end.
