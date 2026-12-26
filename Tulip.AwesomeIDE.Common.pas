{*******************************************************************************
  TulipAwesomeIDE - Shared Helpers & Generic IDE Options Registration

  Unit:      Tulip.AwesomeIDE.Common
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.Common;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Math,
  System.Win.Registry,
  System.Skia,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Graphics,
  Vcl.Skia,
  ToolsAPI,
  ToolsAPI.Editor;

const
  TULIP_IDE_VERSION  = '0.3.0-beta';
  TULIP_IDE_REG_ROOT = 'Software\TulipAwesomeIDE\';

type
  ITulipOptionsFrame = interface
    ['{A9B8C7D6-E5F4-4321-8765-43210FEDCBA9}']
    procedure LoadFromManager(AManager: TObject);
    procedure ApplyToManager(AManager: TObject);
  end;

  TTulipFeatureOptions = class(TInterfacedObject, INTAAddInOptions)
  private
    FCaption: string;
    FFrameClass: TCustomFrameClass;
    FManager: TObject;
    FFrame: TCustomFrame;
  public
    constructor Create(const ACaption: string; AFrameClass: TCustomFrameClass; AManager: TObject);
    procedure DetachManager;

    { INTAAddInOptions }
    function GetArea: string;
    function GetCaption: string;
    function GetFrameClass: TCustomFrameClass;
    procedure FrameCreated(AFrame: TCustomFrame);
    procedure DialogClosed(Accepted: Boolean);
    function ValidateContents: Boolean;
    function GetHelpContext: Integer;
    function IncludeInIDEInsight: Boolean;
  end;

  { Click-through Skia paint box base for editor overlays }
  TTulipTransparentSkPaintBox = class(TSkPaintBox)
  private
    procedure CMHitTest(var Message: TCMHitTest); message CM_HITTEST;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  { Synchronous zero-latency caret move broadcast across all TulipAwesomeIDE modules }
  TTulipCaretMovedEvent = procedure(AEditor: TWinControl; const AX, AY: Integer) of object;

  procedure RegisterCaretMovedListener(const AHandler: TTulipCaretMovedEvent);
  procedure UnregisterCaretMovedListener(const AHandler: TTulipCaretMovedEvent);
  procedure BroadcastCaretMoved(AEditor: TWinControl; const AX, AY: Integer);

  function IsEditControlHandle(AHandle: HWND): Boolean;
  function GetActiveEditControl: TWinControl;
  function GetEditorLineHeight(AEditor: TWinControl): Integer;
  function GetEditorLineMetrics(AEditor: TWinControl; const ACaretY: Integer;
    out ALineTop, ALineHeight, ALineEndX, ACodeLeft, ACodeRight: Integer;
    out ALogicalLine: Integer): Boolean;
  function ColorToSkAlphaColor(AColor: TColor; AAlpha: Byte): TAlphaColor;
  function GetIDEMainForm: TCustomForm;
  function GetIDEMainRect: TRect;
  function ClampRectToMonitor(const ATargetRect, AHostRect: TRect): TRect;
  function SafeRegReadBool(AReg: TRegistry; const AName: string; const ADefault: Boolean): Boolean;
  function SafeRegReadInt(AReg: TRegistry; const AName: string; const ADefault, AMin, AMax: Integer): Integer;
  function SafeRegReadColor(AReg: TRegistry; const AName: string; const ADefault: TColor): TColor;
  function SafeRegReadString(AReg: TRegistry; const AName, ADefault: string): string;

implementation

{ TTulipFeatureOptions }

constructor TTulipFeatureOptions.Create(const ACaption: string;
  AFrameClass: TCustomFrameClass; AManager: TObject);
begin
  inherited Create;
  FCaption := ACaption;
  FFrameClass := AFrameClass;
  FManager := AManager;
end;

procedure TTulipFeatureOptions.DetachManager;
begin
  FManager := nil;
  FFrame := nil;
end;

function TTulipFeatureOptions.GetArea: string;
begin
  Result := ''; // Appears under "Third Party" in Tools -> Options
end;

function TTulipFeatureOptions.GetCaption: string;
begin
  Result := FCaption;
end;

function TTulipFeatureOptions.GetFrameClass: TCustomFrameClass;
begin
  Result := FFrameClass;
end;

procedure TTulipFeatureOptions.FrameCreated(AFrame: TCustomFrame);
var
  OptFrame: ITulipOptionsFrame;
begin
  FFrame := AFrame;
  if Assigned(FFrame) and Assigned(FManager) and
     Supports(FFrame, ITulipOptionsFrame, OptFrame) then
    OptFrame.LoadFromManager(FManager);
end;

procedure TTulipFeatureOptions.DialogClosed(Accepted: Boolean);
var
  OptFrame: ITulipOptionsFrame;
begin
  try
    if Accepted and Assigned(FFrame) and Assigned(FManager) and
       Supports(FFrame, ITulipOptionsFrame, OptFrame) then
      OptFrame.ApplyToManager(FManager);
  finally
    FFrame := nil;
  end;
end;

function TTulipFeatureOptions.ValidateContents: Boolean;
begin
  Result := True;
end;

function TTulipFeatureOptions.GetHelpContext: Integer;
begin
  Result := 0;
end;

function TTulipFeatureOptions.IncludeInIDEInsight: Boolean;
begin
  Result := True;
end;

{ TTulipTransparentSkPaintBox }

constructor TTulipTransparentSkPaintBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Enabled := False;
  DrawCacheKind := TSkDrawCacheKind.Never;
  ControlStyle := ControlStyle - [csCaptureMouse, csClickEvents, csDoubleClicks];
end;

procedure TTulipTransparentSkPaintBox.CMHitTest(var Message: TCMHitTest);
begin
  Message.Result := HTNOWHERE;
end;

{ Utility Functions }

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

function GetActiveEditControl: TWinControl;
var
  FocusWnd: HWND;
  Ctrl: TWinControl;
begin
  Result := nil;
  FocusWnd := GetFocus;
  if not IsEditControlHandle(FocusWnd) then
    Exit;
  Ctrl := FindControl(FocusWnd);
  if Assigned(Ctrl) and SameText(Ctrl.ClassName, 'TEditControl') then
    Result := Ctrl;
end;

function GetEditorLineHeight(AEditor: TWinControl): Integer;
var
  EditorServices: INTACodeEditorServices;
  State: INTACodeEditorState;
  DC: HDC;
  TM: TTextMetric;
  FontHandle, OldFont: HFONT;
begin
  Result := 18;
  if not Assigned(AEditor) or not AEditor.HandleAllocated then
    Exit;

  // Prefer live ToolsAPI.Editor metrics (tracks Ctrl+Wheel zoom and DPI accurately)
  if Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
  begin
    State := EditorServices.GetEditorState(AEditor);
    if Assigned(State) and (State.CharHeight > 0) then
      Exit(Max(10, State.CharHeight));
  end;

  DC := GetDC(AEditor.Handle);
  if DC <> 0 then
  try
    FontHandle := HFONT(SendMessage(AEditor.Handle, WM_GETFONT, 0, 0));
    if FontHandle <> 0 then
    begin
      OldFont := SelectObject(DC, FontHandle);
      try
        if GetTextMetrics(DC, TM) then
          Result := Max(12, TM.tmHeight);
      finally
        if OldFont <> 0 then
          SelectObject(DC, OldFont);
      end;
    end
    else if GetTextMetrics(DC, TM) then
      Result := Max(12, TM.tmHeight);
  finally
    ReleaseDC(AEditor.Handle, DC);
  end;
end;

function GetEditorLineMetrics(AEditor: TWinControl; const ACaretY: Integer;
  out ALineTop, ALineHeight, ALineEndX, ACodeLeft, ACodeRight: Integer;
  out ALogicalLine: Integer): Boolean;
var
  EditorServices: INTACodeEditorServices;
  State: INTACodeEditorState;
  LineState: INTACodeEditorLineState;
  VisLine: Integer;
  SampleY: Int64;
  CodeR, TextR: TRect;
begin
  Result := False;
  ALineTop := ACaretY;
  ALineHeight := 18;
  ALineEndX := 0;
  ACodeLeft := 0;
  ACodeRight := 0;
  ALogicalLine := -1;

  if not Assigned(AEditor) or not AEditor.HandleAllocated then
    Exit;

  ACodeRight := AEditor.ClientWidth;
  ALineHeight := GetEditorLineHeight(AEditor);

  if Supports(BorlandIDEServices, INTACodeEditorServices, EditorServices) then
  begin
    State := EditorServices.GetEditorState(AEditor);
    if Assigned(State) then
    begin
      if State.CharHeight > 0 then
        ALineHeight := Max(10, State.CharHeight);
      ACodeLeft := Max(0, State.CodeLeftEdge);
      SampleY := Int64(ACaretY) + (ALineHeight div 2);
      if (SampleY < Low(SmallInt)) or (SampleY > High(SmallInt)) then
        Exit;
      VisLine := State.LineFromY(SmallInt(SampleY), True);
      ALogicalLine := State.LineFromY(SmallInt(SampleY), False);
      if VisLine >= 0 then
      begin
        LineState := State.LineState[VisLine];
        if Assigned(LineState) then
        begin
          CodeR := LineState.CodeRect;
          TextR := LineState.VisibleTextRect;
          if CodeR.Height > 0 then
          begin
            ALineTop := CodeR.Top;
            ALineHeight := Max(10, CodeR.Height);
            ACodeLeft := CodeR.Left;
            ACodeRight := CodeR.Right;
          end;
          if (TextR.Right > ACodeLeft) and (Trim(LineState.VisibleText) <> '') then
            ALineEndX := TextR.Right
          else
            ALineEndX := ACodeLeft;
          if LineState.LogicalLineNum > 0 then
            ALogicalLine := LineState.LogicalLineNum;
          Result := True;
          Exit;
        end;
      end;
    end;
  end;

  Result := True;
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

function GetIDEMainForm: TCustomForm;
begin
  Result := Application.MainForm;
end;

function GetIDEMainRect: TRect;
var
  MainForm: TCustomForm;
begin
  MainForm := GetIDEMainForm;
  if Assigned(MainForm) and MainForm.HandleAllocated and
     MainForm.Visible and (not IsIconic(MainForm.Handle)) and
     GetWindowRect(MainForm.Handle, Result) and
     (Result.Width > 0) and (Result.Height > 0) then
    Exit;

  Result := Screen.WorkAreaRect;
end;

function ClampRectToMonitor(const ATargetRect, AHostRect: TRect): TRect;
var
  Mon: TMonitor;
  WorkR: TRect;
  W, H: Integer;
begin
  Result := ATargetRect;
  Mon := Screen.MonitorFromRect(AHostRect, mdNearest);
  if Assigned(Mon) then
    WorkR := Mon.WorkAreaRect
  else
    WorkR := Screen.WorkAreaRect;

  W := Result.Width;
  H := Result.Height;
  Result.Left := EnsureRange(Result.Left, WorkR.Left + 8, Max(WorkR.Left + 8, WorkR.Right - W - 8));
  Result.Top := EnsureRange(Result.Top, WorkR.Top + 8, Max(WorkR.Top + 8, WorkR.Bottom - H - 8));
  Result.Right := Result.Left + W;
  Result.Bottom := Result.Top + H;
end;

function SafeRegReadBool(AReg: TRegistry; const AName: string; const ADefault: Boolean): Boolean;
begin
  Result := ADefault;
  try
    if AReg.ValueExists(AName) and (AReg.GetDataType(AName) = rdInteger) then
      Result := AReg.ReadBool(AName);
  except
    on ERegistryException do
      Result := ADefault;
  end;
end;

function SafeRegReadInt(AReg: TRegistry; const AName: string; const ADefault, AMin, AMax: Integer): Integer;
begin
  Result := ADefault;
  try
    if AReg.ValueExists(AName) and (AReg.GetDataType(AName) = rdInteger) then
      Result := EnsureRange(AReg.ReadInteger(AName), AMin, AMax);
  except
    on ERegistryException do
      Result := ADefault;
  end;
end;

function SafeRegReadColor(AReg: TRegistry; const AName: string; const ADefault: TColor): TColor;
begin
  Result := ADefault;
  try
    if AReg.ValueExists(AName) and (AReg.GetDataType(AName) = rdInteger) then
      Result := TColor(AReg.ReadInteger(AName));
  except
    on ERegistryException do
      Result := ADefault;
  end;
end;

function SafeRegReadString(AReg: TRegistry; const AName, ADefault: string): string;
begin
  Result := ADefault;
  try
    if AReg.ValueExists(AName) and (AReg.GetDataType(AName) in [rdString, rdExpandString]) then
      Result := AReg.ReadString(AName);
  except
    on ERegistryException do
      Result := ADefault;
  end;
end;

{ Synchronous Caret Moved Broadcast }

var
  GCaretListeners: array of TTulipCaretMovedEvent;

procedure RegisterCaretMovedListener(const AHandler: TTulipCaretMovedEvent);
var
  I, Len: Integer;
begin
  if not Assigned(AHandler) then
    Exit;
  for I := 0 to High(GCaretListeners) do
    if (TMethod(GCaretListeners[I]).Code = TMethod(AHandler).Code) and
       (TMethod(GCaretListeners[I]).Data = TMethod(AHandler).Data) then
      Exit;
  Len := Length(GCaretListeners);
  SetLength(GCaretListeners, Len + 1);
  GCaretListeners[Len] := AHandler;
end;

procedure UnregisterCaretMovedListener(const AHandler: TTulipCaretMovedEvent);
var
  I, LastIdx: Integer;
begin
  LastIdx := High(GCaretListeners);
  for I := LastIdx downto 0 do
  begin
    if (TMethod(GCaretListeners[I]).Code = TMethod(AHandler).Code) and
       (TMethod(GCaretListeners[I]).Data = TMethod(AHandler).Data) then
    begin
      if I < LastIdx then
        GCaretListeners[I] := GCaretListeners[LastIdx];
      SetLength(GCaretListeners, LastIdx);
      Dec(LastIdx);
    end;
  end;
end;

procedure BroadcastCaretMoved(AEditor: TWinControl; const AX, AY: Integer);
var
  Snapshot: TArray<TTulipCaretMovedEvent>;
  I: Integer;
begin
  if (Length(GCaretListeners) = 0) or not Assigned(AEditor) or not AEditor.HandleAllocated then
    Exit;
  Snapshot := Copy(GCaretListeners, 0, Length(GCaretListeners));
  for I := 0 to High(Snapshot) do
  begin
    if Assigned(Snapshot[I]) then
    try
      Snapshot[I](AEditor, AX, AY);
    except
      on E: Exception do
        OutputDebugString(PChar('TulipAwesomeIDE BroadcastCaretMoved error: ' + E.Message));
    end;
  end;
end;

initialization

finalization
  GCaretListeners := nil;

end.
