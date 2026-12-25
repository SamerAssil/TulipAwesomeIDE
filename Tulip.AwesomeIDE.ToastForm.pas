{*******************************************************************************
  TulipAwesomeIDE - Floating Toast Form (DFM-First + Skia + TulipFluentMotion)

  Unit:      Tulip.AwesomeIDE.ToastForm
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.ToastForm;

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
  Tulip.FluentMotion.VCL.FormDriver,
  Tulip.FluentMotion.VCL.Helper,
  Tulip.AwesomeIDE.Common;

type
  TTulipToastKind = (tkInfo, tkSuccess, tkWarning, tkError);
  TTulipToastPosition = (tpBottomRight, tpTopRight, tpBottomLeft, tpTopLeft);

  TTulipToastForm = class(TForm)
    pbBackground: TSkPaintBox;
    tmrAutoHide: TTimer;
    procedure pbBackgroundDraw(ASender: TObject; const ACanvas: ISkCanvas;
      const ADest: TRectF; const AOpacity: Single);
    procedure tmrAutoHideTimer(Sender: TObject);
  private
    FTitle: string;
    FSubtitle: string;
    FKind: TTulipToastKind;
    FAnimGen: Cardinal;
    FDestroying: Boolean;
    procedure ApplyRoundedRegion;
    function GetAccentColor: TColor;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMMouseActivate(var Message: TWMMouseActivate); message WM_MOUSEACTIVATE;
  public
    destructor Destroy; override;
    procedure ShowToast(const ATitle, ASubtitle: string; const AKind: TTulipToastKind;
      const APosition: TTulipToastPosition; const ADurationMs: Cardinal;
      const AShakeOnError: Boolean);
    procedure HideSmoothly;
  end;

implementation

{$R *.dfm}

destructor TTulipToastForm.Destroy;
begin
  FDestroying := True;
  Inc(FAnimGen);
  if Assigned(tmrAutoHide) then
    tmrAutoHide.Enabled := False;
  inherited Destroy;
end;

procedure TTulipToastForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.ExStyle := Params.ExStyle or WS_EX_NOACTIVATE or WS_EX_TOOLWINDOW;
end;

procedure TTulipToastForm.WMMouseActivate(var Message: TWMMouseActivate);
begin
  Message.Result := MA_NOACTIVATE;
end;

procedure TTulipToastForm.ApplyRoundedRegion;
var
  Rgn: HRGN;
begin
  if HandleAllocated then
  begin
    Rgn := CreateRoundRectRgn(0, 0, Width + 1, Height + 1, 14, 14);
    if (Rgn <> 0) and (SetWindowRgn(Handle, Rgn, True) = 0) then
      DeleteObject(Rgn);
  end;
end;

function TTulipToastForm.GetAccentColor: TColor;
begin
  case FKind of
    tkSuccess: Result := $0066D12E; // Fresh emerald green
    tkWarning: Result := $0022B5FF; // Warm amber
    tkError:   Result := $005555FF; // Crisp coral red
  else
    Result := $00FF9E44;            // Vibrant sky blue
  end;
end;

procedure TTulipToastForm.ShowToast(const ATitle, ASubtitle: string;
  const AKind: TTulipToastKind; const APosition: TTulipToastPosition;
  const ADurationMs: Cardinal; const AShakeOnError: Boolean);
var
  HostRect, TargetRect: TRect;
  TargetX, TargetY: Integer;
  Margin: Integer;
  Gen: Cardinal;
begin
  if FDestroying then
    Exit;

  Inc(FAnimGen);
  Gen := FAnimGen;

  FTitle := ATitle;
  FSubtitle := ASubtitle;
  FKind := AKind;

  tmrAutoHide.Enabled := False;
  tmrAutoHide.Interval := Max(Cardinal(500), ADurationMs);

  HostRect := GetIDEMainRect;
  Margin := 24;
  case APosition of
    tpBottomRight:
      begin
        TargetX := HostRect.Right - Width - Margin;
        TargetY := HostRect.Bottom - Height - Margin - 24;
      end;
    tpTopRight:
      begin
        TargetX := HostRect.Right - Width - Margin;
        TargetY := HostRect.Top + Margin + 44;
      end;
    tpBottomLeft:
      begin
        TargetX := HostRect.Left + Margin;
        TargetY := HostRect.Bottom - Height - Margin - 24;
      end;
    tpTopLeft:
      begin
        TargetX := HostRect.Left + Margin;
        TargetY := HostRect.Top + Margin + 44;
      end;
  else
    TargetX := HostRect.Right - Width - Margin;
    TargetY := HostRect.Bottom - Height - Margin - 24;
  end;

  TargetRect := ClampRectToMonitor(
    TRect.Create(TargetX, TargetY, TargetX + Width, TargetY + Height), HostRect);
  SetBounds(TargetRect.Left, TargetRect.Top, Width, Height);
  ApplyRoundedRegion;
  pbBackground.Redraw;

  AlphaBlend := True;
  AlphaBlendValue := 0;
  ShowWindow(Handle, SW_SHOWNOACTIVATE);
  Visible := True;

  if (AKind = tkError) and AShakeOnError then
  begin
    FormFadeIn(160,
      procedure
      begin
        if (not FDestroying) and (FAnimGen = Gen) and Visible then
          FormShake(9, 320);
      end);
  end
  else
    FormFadeIn(200);

  tmrAutoHide.Enabled := True;
end;

procedure TTulipToastForm.HideSmoothly;
var
  Gen: Cardinal;
begin
  tmrAutoHide.Enabled := False;
  if FDestroying or (not Visible) then
    Exit;

  Inc(FAnimGen);
  Gen := FAnimGen;
  FormFadeOut(220,
    procedure
    begin
      if FDestroying or (FAnimGen <> Gen) then
        Exit;
      if HandleAllocated then
        ShowWindow(Handle, SW_HIDE);
      Visible := False;
    end);
end;

procedure TTulipToastForm.tmrAutoHideTimer(Sender: TObject);
begin
  HideSmoothly;
end;

procedure TTulipToastForm.pbBackgroundDraw(ASender: TObject;
  const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single);
var
  BgPaint, BorderPaint, AccentPaint, TextPaint, SubPaint: ISkPaint;
  TitleFont, SubFont: ISkFont;
  Typeface: ISkTypeface;
  AccentCol: TColor;
  CardRect, AccentRect: TRectF;
begin
  AccentCol := GetAccentColor;
  CardRect := TRectF.Create(ADest.Left + 0.5, ADest.Top + 0.5, ADest.Right - 0.5, ADest.Bottom - 0.5);

  BgPaint := TSkPaint.Create;
  BgPaint.Style := TSkPaintStyle.Fill;
  BgPaint.AntiAlias := True;
  BgPaint.Color := ColorToSkAlphaColor($00262220, 245);
  ACanvas.DrawRoundRect(CardRect, 12, 12, BgPaint);

  BorderPaint := TSkPaint.Create;
  BorderPaint.Style := TSkPaintStyle.Stroke;
  BorderPaint.StrokeWidth := 1.2;
  BorderPaint.AntiAlias := True;
  BorderPaint.Color := ColorToSkAlphaColor(AccentCol, 140);
  ACanvas.DrawRoundRect(CardRect, 12, 12, BorderPaint);

  AccentRect := TRectF.Create(ADest.Left + 10, ADest.Top + 14, ADest.Left + 15, ADest.Bottom - 14);
  AccentPaint := TSkPaint.Create;
  AccentPaint.Style := TSkPaintStyle.Fill;
  AccentPaint.AntiAlias := True;
  AccentPaint.Color := ColorToSkAlphaColor(AccentCol, 255);
  ACanvas.DrawRoundRect(AccentRect, 3, 3, AccentPaint);

  Typeface := TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Bold);
  TitleFont := TSkFont.Create(Typeface, 14);
  TextPaint := TSkPaint.Create;
  TextPaint.AntiAlias := True;
  TextPaint.Color := ColorToSkAlphaColor(clWhite, 255);
  ACanvas.DrawSimpleText(FTitle, ADest.Left + 26, ADest.Top + 28, TitleFont, TextPaint);

  if FSubtitle <> '' then
  begin
    Typeface := TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Normal);
    SubFont := TSkFont.Create(Typeface, 12);
    SubPaint := TSkPaint.Create;
    SubPaint.AntiAlias := True;
    SubPaint.Color := ColorToSkAlphaColor($00CCCCCC, 230);
    ACanvas.DrawSimpleText(FSubtitle, ADest.Left + 26, ADest.Top + 48, SubFont, SubPaint);
  end;
end;

end.
