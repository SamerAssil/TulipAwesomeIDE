{*******************************************************************************
  TulipAwesomeIDE - Typing Combo / Pulse Floating Badge Form

  Unit:      Tulip.AwesomeIDE.ComboForm
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.ComboForm;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Math,
  System.Skia,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.ExtCtrls,
  Vcl.Skia,
  Tulip.FluentMotion.VCL.Interfaces,
  Tulip.FluentMotion.VCL.Engine,
  Tulip.FluentMotion.VCL.FormDriver,
  Tulip.FluentMotion.VCL.Helper,
  Tulip.AwesomeIDE.Common;

type
  TTulipComboForm = class(TForm, IMotionDriver)
    pbCombo: TSkPaintBox;
    tmrReset: TTimer;
    procedure pbComboDraw(ASender: TObject; const ACanvas: ISkCanvas;
      const ADest: TRectF; const AOpacity: Single);
    procedure tmrResetTimer(Sender: TObject);
  private
    FComboCount: Integer;
    FPulseProgress: Single;
    FPulseRunning: Boolean;
    FShowPulse: Boolean;
    FAnimGen: Cardinal;
    FDestroying: Boolean;
    FOnComboExpired: TNotifyEvent;
    procedure ApplyRoundedRegion;
    function GetTierColor: TColor;
    procedure StartPulse;
    procedure StopPulse;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMMouseActivate(var Message: TWMMouseActivate); message WM_MOUSEACTIVATE;
  public
    destructor Destroy; override;
    procedure ShowCombo(const ACount: Integer; const AResetTimeoutMs: Cardinal;
      const AShowPulse: Boolean);
    procedure HideSmoothly;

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

    property OnComboExpired: TNotifyEvent read FOnComboExpired write FOnComboExpired;
  end;

implementation

{$R *.dfm}

destructor TTulipComboForm.Destroy;
begin
  FDestroying := True;
  Inc(FAnimGen);
  if Assigned(tmrReset) then
    tmrReset.Enabled := False;
  StopPulse;
  inherited Destroy;
end;

procedure TTulipComboForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.ExStyle := Params.ExStyle or WS_EX_NOACTIVATE or WS_EX_TOOLWINDOW or WS_EX_TRANSPARENT;
end;

procedure TTulipComboForm.WMMouseActivate(var Message: TWMMouseActivate);
begin
  Message.Result := MA_NOACTIVATE;
end;

procedure TTulipComboForm.ApplyRoundedRegion;
var
  Rgn: HRGN;
begin
  if HandleAllocated then
  begin
    Rgn := CreateRoundRectRgn(0, 0, Width + 1, Height + 1, 16, 16);
    if (Rgn <> 0) and (SetWindowRgn(Handle, Rgn, True) = 0) then
      DeleteObject(Rgn);
  end;
end;

function TTulipComboForm.GetTierColor: TColor;
begin
  if FComboCount >= 100 then
    Result := $00456BFF // Fiery orange-red
  else if FComboCount >= 50 then
    Result := $0022C4FF // Gold
  else if FComboCount >= 20 then
    Result := $00FF66B2 // Vivid violet
  else
    Result := $00FFD43B; // Electric cyan
end;

procedure TTulipComboForm.StartPulse;
var
  LDriver: IMotionDriver;
  LEngine: TFluentMotionEngine;
begin
  FPulseProgress := 0.0;
  if FPulseRunning or FDestroying then
    Exit;
  LEngine := TFluentMotionEngine.Instance;
  if Assigned(LEngine) and Supports(Self, IMotionDriver, LDriver) then
  begin
    FPulseRunning := True;
    LEngine.RegisterDriver(LDriver);
  end;
end;

procedure TTulipComboForm.StopPulse;
var
  LDriver: IMotionDriver;
  LEngine: TFluentMotionEngine;
begin
  if not FPulseRunning then
    Exit;
  FPulseRunning := False;
  LEngine := TFluentMotionEngine.Instance;
  if Assigned(LEngine) and Supports(Self, IMotionDriver, LDriver) then
    LEngine.UnregisterDriver(LDriver);
end;

procedure TTulipComboForm.ShowCombo(const ACount: Integer;
  const AResetTimeoutMs: Cardinal; const AShowPulse: Boolean);
var
  HostRect, TargetRect: TRect;
  TargetX, TargetY: Integer;
begin
  if FDestroying then
    Exit;

  Inc(FAnimGen);
  FComboCount := ACount;
  FShowPulse := AShowPulse;
  tmrReset.Enabled := False;
  tmrReset.Interval := Max(Cardinal(800), AResetTimeoutMs);

  HostRect := GetIDEMainRect;
  TargetX := HostRect.Right - Width - 28;
  TargetY := HostRect.Top + 124;
  TargetRect := ClampRectToMonitor(
    TRect.Create(TargetX, TargetY, TargetX + Width, TargetY + Height), HostRect);

  SetBounds(TargetRect.Left, TargetRect.Top, Width, Height);
  ApplyRoundedRegion;

  if not Visible then
  begin
    AlphaBlend := True;
    AlphaBlendValue := 0;
    ShowWindow(Handle, SW_SHOWNOACTIVATE);
    Visible := True;
    FormFadeIn(150);
  end
  else
    AlphaBlendValue := 235;

  if FShowPulse then
    StartPulse
  else
    pbCombo.Redraw;

  tmrReset.Enabled := True;
end;

procedure TTulipComboForm.HideSmoothly;
var
  Gen: Cardinal;
begin
  tmrReset.Enabled := False;
  StopPulse;
  if FDestroying or (not Visible) then
    Exit;

  Inc(FAnimGen);
  Gen := FAnimGen;
  FormFadeOut(250,
    procedure
    begin
      if FDestroying or (FAnimGen <> Gen) then
        Exit;
      if HandleAllocated then
        ShowWindow(Handle, SW_HIDE);
      Visible := False;
    end);
end;

procedure TTulipComboForm.tmrResetTimer(Sender: TObject);
begin
  HideSmoothly;
  if Assigned(FOnComboExpired) then
    FOnComboExpired(Self);
end;

procedure TTulipComboForm.pbComboDraw(ASender: TObject; const ACanvas: ISkCanvas;
  const ADest: TRectF; const AOpacity: Single);
var
  BgPaint, BorderPaint, GlowPaint, CountPaint, LabelPaint: ISkPaint;
  CountFont, LabelFont: ISkFont;
  Typeface: ISkTypeface;
  TierCol: TColor;
  CardRect: TRectF;
  PulseStrength: Single;
  CountText: string;
begin
  TierCol := GetTierColor;
  PulseStrength := 0.0;
  if FShowPulse and FPulseRunning then
    PulseStrength := Max(0.0, 1.0 - FPulseProgress);

  CardRect := TRectF.Create(ADest.Left + 1, ADest.Top + 1, ADest.Right - 1, ADest.Bottom - 1);

  BgPaint := TSkPaint.Create;
  BgPaint.Style := TSkPaintStyle.Fill;
  BgPaint.AntiAlias := True;
  BgPaint.Color := ColorToSkAlphaColor($00201C1A, 240);
  ACanvas.DrawRoundRect(CardRect, 14, 14, BgPaint);

  if PulseStrength > 0.02 then
  begin
    GlowPaint := TSkPaint.Create;
    GlowPaint.Style := TSkPaintStyle.Stroke;
    GlowPaint.StrokeWidth := 2.5 + PulseStrength * 3.0;
    GlowPaint.AntiAlias := True;
    GlowPaint.Color := ColorToSkAlphaColor(TierCol, Round(190 * PulseStrength));
    GlowPaint.MaskFilter := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 3.0);
    ACanvas.DrawRoundRect(CardRect, 14, 14, GlowPaint);
  end;

  BorderPaint := TSkPaint.Create;
  BorderPaint.Style := TSkPaintStyle.Stroke;
  BorderPaint.StrokeWidth := 1.4;
  BorderPaint.AntiAlias := True;
  BorderPaint.Color := ColorToSkAlphaColor(TierCol, 200);
  ACanvas.DrawRoundRect(CardRect, 14, 14, BorderPaint);

  CountText := Format('%dx', [FComboCount]);
  Typeface := TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Bold);
  CountFont := TSkFont.Create(Typeface, 22 + PulseStrength * 3.5);
  CountPaint := TSkPaint.Create;
  CountPaint.AntiAlias := True;
  CountPaint.Color := ColorToSkAlphaColor(TierCol, 255);
  ACanvas.DrawSimpleText(CountText, ADest.Left + 16, ADest.Top + 36, CountFont, CountPaint);

  Typeface := TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Normal);
  LabelFont := TSkFont.Create(Typeface, 11);
  LabelPaint := TSkPaint.Create;
  LabelPaint.AntiAlias := True;
  LabelPaint.Color := ColorToSkAlphaColor($00D8D8D8, 220);
  ACanvas.DrawSimpleText('COMBO', ADest.Right - 54, ADest.Top + 34, LabelFont, LabelPaint);
end;

{ IMotionDriver }

function TTulipComboForm.GetControl: TControl;
begin
  Result := Self;
end;

procedure TTulipComboForm.AddPhase(const APhase: IMotionPhase);
begin
end;

procedure TTulipComboForm.ClearPhases;
begin
  StopPulse;
end;

procedure TTulipComboForm.Start;
begin
  StartPulse;
end;

procedure TTulipComboForm.Stop;
begin
  StopPulse;
end;

procedure TTulipComboForm.Reset;
begin
  StopPulse;
  FPulseProgress := 1.0;
end;

procedure TTulipComboForm.Pause;
begin
end;

procedure TTulipComboForm.Resume;
begin
end;

function TTulipComboForm.IsRunning: Boolean;
begin
  Result := FPulseRunning;
end;

function TTulipComboForm.IsPaused: Boolean;
begin
  Result := False;
end;

procedure TTulipComboForm.Tick(const ADeltaTimeSec: Single);
var
  Dt: Single;
begin
  if not FPulseRunning or FDestroying then
    Exit;

  Dt := EnsureRange(ADeltaTimeSec, 0.001, 0.05);
  FPulseProgress := FPulseProgress + (Dt / 0.22);
  if FPulseProgress >= 1.0 then
  begin
    FPulseProgress := 1.0;
    StopPulse;
  end;
  if Assigned(pbCombo) then
    pbCombo.Redraw;
end;

procedure TTulipComboForm.SetRepeatCount(const ACount: Integer);
begin
end;

procedure TTulipComboForm.SetAutoreverse(const AEnabled: Boolean);
begin
end;

procedure TTulipComboForm.SetSpeed(const ASpeed: Single);
begin
end;

function TTulipComboForm.GetSpeed: Single;
begin
  Result := 1.0;
end;

procedure TTulipComboForm.Seek(const AProgress: Single);
begin
end;

end.
