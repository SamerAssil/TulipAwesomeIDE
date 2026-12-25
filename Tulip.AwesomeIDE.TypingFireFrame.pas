{*******************************************************************************
  TulipAwesomeIDE - Typing Fire Options Frame (Live Skia Preview)

  Unit:      Tulip.AwesomeIDE.TypingFireFrame
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.TypingFireFrame;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Skia,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ComCtrls,
  Vcl.ExtCtrls,
  Vcl.Skia,
  Tulip.AwesomeIDE.Common,
  Tulip.AwesomeIDE.TypingFire;

type
  TTulipTypingFireFrame = class(TFrame, ITulipOptionsFrame)
    lblTitle: TLabel;
    lblDesc: TLabel;
    chkEnabled: TCheckBox;
    chkBurstOnEnter: TCheckBox;
    lblIgnitionCPS: TLabel;
    tbIgnitionCPS: TTrackBar;
    lblIgnitionCPSVal: TLabel;
    lblMinStreak: TLabel;
    tbMinStreak: TTrackBar;
    lblMinStreakVal: TLabel;
    lblBurstThreshold: TLabel;
    tbBurstThreshold: TTrackBar;
    lblBurstThresholdVal: TLabel;
    lblFlameSize: TLabel;
    tbFlameSize: TTrackBar;
    lblFlameSizeVal: TLabel;
    pnlPreview: TPanel;
    pbPreview: TSkPaintBox;
    btnTestBurst: TButton;
    tmrPreview: TTimer;
    procedure chkEnabledClick(Sender: TObject);
    procedure tbIgnitionCPSChange(Sender: TObject);
    procedure tbMinStreakChange(Sender: TObject);
    procedure tbBurstThresholdChange(Sender: TObject);
    procedure tbFlameSizeChange(Sender: TObject);
    procedure btnTestBurstClick(Sender: TObject);
    procedure pbPreviewDraw(ASender: TObject; const ACanvas: ISkCanvas;
      const ADest: TRectF; const AOpacity: Single);
    procedure tmrPreviewTimer(Sender: TObject);
  private
    FPreviewTime: Single;
    FPreviewBurstProg: Single;
    FPreviewParticles: TArray<TTulipFireParticle>;
    FPreviewBurstParticles: TArray<TTulipFireParticle>;
    procedure UpdateStates;
  public
    destructor Destroy; override;
    procedure LoadFromManager(AManager: TObject);
    procedure ApplyToManager(AManager: TObject);
  end;

implementation

{$R *.dfm}

destructor TTulipTypingFireFrame.Destroy;
begin
  if Assigned(tmrPreview) then
    tmrPreview.Enabled := False;
  inherited Destroy;
end;

procedure TTulipTypingFireFrame.UpdateStates;
var
  Active: Boolean;
begin
  Active := chkEnabled.Checked;
  chkBurstOnEnter.Enabled := Active;
  lblIgnitionCPS.Enabled := Active;
  tbIgnitionCPS.Enabled := Active;
  lblIgnitionCPSVal.Enabled := Active;
  lblMinStreak.Enabled := Active;
  tbMinStreak.Enabled := Active;
  lblMinStreakVal.Enabled := Active;
  lblBurstThreshold.Enabled := Active;
  tbBurstThreshold.Enabled := Active;
  lblBurstThresholdVal.Enabled := Active;
  lblFlameSize.Enabled := Active;
  tbFlameSize.Enabled := Active;
  lblFlameSizeVal.Enabled := Active;
  btnTestBurst.Enabled := Active;
  if Assigned(tmrPreview) then
    tmrPreview.Enabled := Active;
  if not Active then
  begin
    FPreviewBurstProg := 1.0;
    if Assigned(pbPreview) then
      pbPreview.Redraw;
  end;
end;

procedure TTulipTypingFireFrame.chkEnabledClick(Sender: TObject);
begin
  UpdateStates;
end;

procedure TTulipTypingFireFrame.tbIgnitionCPSChange(Sender: TObject);
begin
  lblIgnitionCPSVal.Caption := Format('%d ch/s (~%d WPM)', [tbIgnitionCPS.Position, tbIgnitionCPS.Position * 12]);
end;

procedure TTulipTypingFireFrame.tbMinStreakChange(Sender: TObject);
begin
  lblMinStreakVal.Caption := Format('%d chars / 2.5s', [tbMinStreak.Position]);
end;

procedure TTulipTypingFireFrame.tbBurstThresholdChange(Sender: TObject);
begin
  lblBurstThresholdVal.Caption := Format('%d%%', [tbBurstThreshold.Position]);
end;

procedure TTulipTypingFireFrame.tbFlameSizeChange(Sender: TObject);
begin
  lblFlameSizeVal.Caption := Format('%d / 10', [tbFlameSize.Position]);
  pbPreview.Redraw;
end;

procedure TTulipTypingFireFrame.btnTestBurstClick(Sender: TObject);
var
  I: Integer;
  Dir: Single;
begin
  FPreviewBurstProg := 0.0;
  SetLength(FPreviewBurstParticles, 32);
  for I := 0 to High(FPreviewBurstParticles) do
  begin
    if (I mod 2) = 0 then
      Dir := 1.0
    else
      Dir := -1.0;
    FPreviewBurstParticles[I].X := 0;
    FPreviewBurstParticles[I].Y := (Random - 0.5) * 20.0;
    FPreviewBurstParticles[I].VX := Dir * (120.0 + Random * 460.0);
    FPreviewBurstParticles[I].VY := (Random - 0.5) * 70.0;
    FPreviewBurstParticles[I].Size := 1.6 + Random * 2.8;
    FPreviewBurstParticles[I].MaxLife := 0.30 + Random * 0.25;
    FPreviewBurstParticles[I].Life := FPreviewBurstParticles[I].MaxLife;
    FPreviewBurstParticles[I].Hue := Random * 0.7;
  end;
  tmrPreview.Enabled := True;
end;

procedure TTulipTypingFireFrame.tmrPreviewTimer(Sender: TObject);
var
  I: Integer;
begin
  FPreviewTime := FPreviewTime + 0.016;
  if FPreviewTime > 1000.0 then
    FPreviewTime := FPreviewTime - 1000.0;
  if FPreviewBurstProg < 1.0 then
  begin
    FPreviewBurstProg := FPreviewBurstProg + (0.016 / 0.48);
    for I := 0 to High(FPreviewBurstParticles) do
      if FPreviewBurstParticles[I].Life > 0 then
      begin
        FPreviewBurstParticles[I].Life := FPreviewBurstParticles[I].Life - 0.016;
        FPreviewBurstParticles[I].X := FPreviewBurstParticles[I].X + FPreviewBurstParticles[I].VX * 0.016;
        FPreviewBurstParticles[I].Y := FPreviewBurstParticles[I].Y + FPreviewBurstParticles[I].VY * 0.016;
      end;
  end;
  pbPreview.Redraw;
end;

procedure TTulipTypingFireFrame.pbPreviewDraw(ASender: TObject;
  const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single);
var
  Typeface: ISkTypeface;
  Font: ISkFont;
  TextPaint: ISkPaint;
  LineR: TRectF;
  SampleText: string;
begin
  SampleText := 'Writeln(''TulipAwesomeIDE Typing Fire!'');';
  Typeface := TSkTypeface.MakeFromName('Consolas', TSkFontStyle.Normal);
  Font := TSkFont.Create(Typeface, 14);
  TextPaint := TSkPaint.Create;
  TextPaint.AntiAlias := True;
  TextPaint.Color := ColorToSkAlphaColor($00E6E6E6, 255);

  LineR := TRectF.Create(16, 48, ADest.Right - 16, 70);
  if FPreviewBurstProg < 1.0 then
    TTulipFireRenderer.DrawBurst(ACanvas, LineR, LineR.Left + 220, FPreviewBurstProg, FPreviewBurstParticles);

  ACanvas.DrawSimpleText(SampleText, LineR.Left + 4, LineR.Top + 16, Font, TextPaint);
  TTulipFireRenderer.DrawFlame(ACanvas, LineR.Left + 362, LineR.Bottom - 1,
    20, 0.90, FPreviewTime, tbFlameSize.Position, FPreviewParticles);
end;

procedure TTulipTypingFireFrame.LoadFromManager(AManager: TObject);
var
  Mgr: TTulipTypingFireManager;
begin
  if not (AManager is TTulipTypingFireManager) then
    Exit;
  Mgr := TTulipTypingFireManager(AManager);
  chkEnabled.Checked := Mgr.Enabled;
  chkBurstOnEnter.Checked := Mgr.BurstOnEnter;
  tbIgnitionCPS.Position := Mgr.IgnitionCPS;
  tbMinStreak.Position := Mgr.MinBurstChars;
  tbBurstThreshold.Position := Mgr.BurstThreshold;
  tbFlameSize.Position := Mgr.FlameSize;
  tbIgnitionCPSChange(nil);
  tbMinStreakChange(nil);
  tbBurstThresholdChange(nil);
  tbFlameSizeChange(nil);
  FPreviewBurstProg := 1.0;
  tmrPreview.Enabled := True;
  UpdateStates;
end;

procedure TTulipTypingFireFrame.ApplyToManager(AManager: TObject);
var
  Mgr: TTulipTypingFireManager;
begin
  if not (AManager is TTulipTypingFireManager) then
    Exit;
  Mgr := TTulipTypingFireManager(AManager);
  Mgr.Enabled := chkEnabled.Checked;
  Mgr.BurstOnEnter := chkBurstOnEnter.Checked;
  Mgr.IgnitionCPS := tbIgnitionCPS.Position;
  Mgr.MinBurstChars := tbMinStreak.Position;
  Mgr.BurstThreshold := tbBurstThreshold.Position;
  Mgr.FlameSize := tbFlameSize.Position;
  Mgr.SaveSettings;
end;

end.
