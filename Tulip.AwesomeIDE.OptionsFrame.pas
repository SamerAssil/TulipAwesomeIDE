{*******************************************************************************
  TulipAwesomeIDE - IDE Options Frame

  Unit:      Tulip.AwesomeIDE.OptionsFrame
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
*******************************************************************************}
unit Tulip.AwesomeIDE.OptionsFrame;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ComCtrls,
  Vcl.ExtCtrls,
  Tulip.AwesomeIDE.SmoothCaret;

type
  TTulipAwesomeIDEOptionsFrame = class(TFrame)
    lblTitle: TLabel;
    lblDescription: TLabel;
    chkEnableSmoothCaret: TCheckBox;
    pcOptions: TPageControl;
    tsGeneral: TTabSheet;
    lblAnimationMode: TLabel;
    cbAnimationMode: TComboBox;
    lblGlideSpeed: TLabel;
    tbGlideSpeed: TTrackBar;
    lblGlideSpeedValue: TLabel;
    chkUseCustomColor: TCheckBox;
    cbCaretColor: TColorBox;
    gbEffects: TGroupBox;
    chkMotionGlow: TCheckBox;
    chkElasticLean: TCheckBox;
    gbBlink: TGroupBox;
    chkEnableBlink: TCheckBox;
    chkPauseBlinkOnTyping: TCheckBox;
    lblBlinkSpeed: TLabel;
    tbBlinkSpeed: TTrackBar;
    lblBlinkSpeedValue: TLabel;
    tsSpeedTail: TTabSheet;
    chkSpeedTail: TCheckBox;
    lblTailPreset: TLabel;
    cbTailPreset: TComboBox;
    lblTailStyle: TLabel;
    cbTailStyle: TComboBox;
    lblTailLength: TLabel;
    tbTailLength: TTrackBar;
    lblTailLengthValue: TLabel;
    lblTailOpacity: TLabel;
    tbTailOpacity: TTrackBar;
    lblTailOpacityValue: TLabel;
    lblTailBlur: TLabel;
    tbTailBlur: TTrackBar;
    lblTailBlurValue: TLabel;
    chkUseCustomTailColor: TCheckBox;
    cbTailColor: TColorBox;
    procedure chkEnableSmoothCaretClick(Sender: TObject);
    procedure tbGlideSpeedChange(Sender: TObject);
    procedure tbBlinkSpeedChange(Sender: TObject);
    procedure cbTailPresetChange(Sender: TObject);
    procedure TailManualControlChange(Sender: TObject);
    procedure tbTailLengthChange(Sender: TObject);
    procedure tbTailOpacityChange(Sender: TObject);
    procedure tbTailBlurChange(Sender: TObject);
  private
    FUpdatingPreset: Boolean;
    procedure UpdateControlsState;
    procedure SyncTailPresetSelection;
  public
    procedure LoadFromManager(AManager: TTulipSmoothCaretManager);
    procedure ApplyToManager(AManager: TTulipSmoothCaretManager);
  end;

implementation

{$R *.dfm}

procedure TTulipAwesomeIDEOptionsFrame.UpdateControlsState;
var
  CaretActive, BlinkActive, TailActive: Boolean;
begin
  CaretActive := chkEnableSmoothCaret.Checked;
  pcOptions.Enabled := CaretActive;

  lblAnimationMode.Enabled := CaretActive;
  cbAnimationMode.Enabled := CaretActive;
  lblGlideSpeed.Enabled := CaretActive;
  tbGlideSpeed.Enabled := CaretActive;
  lblGlideSpeedValue.Enabled := CaretActive;
  chkUseCustomColor.Enabled := CaretActive;
  cbCaretColor.Enabled := CaretActive and chkUseCustomColor.Checked;

  gbEffects.Enabled := CaretActive;
  chkMotionGlow.Enabled := CaretActive;
  chkElasticLean.Enabled := CaretActive;

  gbBlink.Enabled := CaretActive;
  chkEnableBlink.Enabled := CaretActive;
  BlinkActive := CaretActive and chkEnableBlink.Checked;
  chkPauseBlinkOnTyping.Enabled := BlinkActive;
  lblBlinkSpeed.Enabled := BlinkActive;
  tbBlinkSpeed.Enabled := BlinkActive;
  lblBlinkSpeedValue.Enabled := BlinkActive;

  chkSpeedTail.Enabled := CaretActive;
  TailActive := CaretActive and chkSpeedTail.Checked;
  lblTailPreset.Enabled := TailActive;
  cbTailPreset.Enabled := TailActive;
  lblTailStyle.Enabled := TailActive;
  cbTailStyle.Enabled := TailActive;
  lblTailLength.Enabled := TailActive;
  tbTailLength.Enabled := TailActive;
  lblTailLengthValue.Enabled := TailActive;
  lblTailOpacity.Enabled := TailActive;
  tbTailOpacity.Enabled := TailActive;
  lblTailOpacityValue.Enabled := TailActive;
  lblTailBlur.Enabled := TailActive;
  tbTailBlur.Enabled := TailActive;
  lblTailBlurValue.Enabled := TailActive;
  chkUseCustomTailColor.Enabled := TailActive;
  cbTailColor.Enabled := TailActive and chkUseCustomTailColor.Checked;
end;

procedure TTulipAwesomeIDEOptionsFrame.SyncTailPresetSelection;
begin
  if FUpdatingPreset then
    Exit;

  FUpdatingPreset := True;
  try
    if (cbTailStyle.ItemIndex = Ord(tsSoftShadow)) and
       (tbTailLength.Position = 3) and
       (tbTailOpacity.Position = 45) and
       (tbTailBlur.Position = 6) then
      cbTailPreset.ItemIndex := 0 // Subtle Shadow
    else if (cbTailStyle.ItemIndex = Ord(tsTaperedComet)) and
       (tbTailLength.Position = 6) and
       (tbTailOpacity.Position = 75) and
       (tbTailBlur.Position = 4) then
      cbTailPreset.ItemIndex := 1 // Neovide Comet
    else if (cbTailStyle.ItemIndex = Ord(tsRibbon)) and
       (tbTailLength.Position = 8) and
       (tbTailOpacity.Position = 90) and
       (tbTailBlur.Position = 2) then
      cbTailPreset.ItemIndex := 2 // Laser Ribbon
    else
      cbTailPreset.ItemIndex := 3; // Custom
  finally
    FUpdatingPreset := False;
  end;
end;

procedure TTulipAwesomeIDEOptionsFrame.cbTailPresetChange(Sender: TObject);
begin
  if FUpdatingPreset then
    Exit;

  FUpdatingPreset := True;
  try
    case cbTailPreset.ItemIndex of
      0: // Subtle Shadow (Calm)
        begin
          cbTailStyle.ItemIndex := Ord(tsSoftShadow);
          tbTailLength.Position := 3;
          tbTailOpacity.Position := 45;
          tbTailBlur.Position := 6;
        end;
      1: // Neovide Comet (Balanced)
        begin
          cbTailStyle.ItemIndex := Ord(tsTaperedComet);
          tbTailLength.Position := 6;
          tbTailOpacity.Position := 75;
          tbTailBlur.Position := 4;
        end;
      2: // Laser Ribbon (Bold)
        begin
          cbTailStyle.ItemIndex := Ord(tsRibbon);
          tbTailLength.Position := 8;
          tbTailOpacity.Position := 90;
          tbTailBlur.Position := 2;
        end;
    end;
    lblTailLengthValue.Caption := Format('%d / 10', [tbTailLength.Position]);
    lblTailOpacityValue.Caption := Format('%d%%', [tbTailOpacity.Position]);
    lblTailBlurValue.Caption := Format('%d / 10', [tbTailBlur.Position]);
  finally
    FUpdatingPreset := False;
  end;
end;

procedure TTulipAwesomeIDEOptionsFrame.TailManualControlChange(Sender: TObject);
begin
  SyncTailPresetSelection;
end;

procedure TTulipAwesomeIDEOptionsFrame.chkEnableSmoothCaretClick(Sender: TObject);
begin
  UpdateControlsState;
end;

procedure TTulipAwesomeIDEOptionsFrame.tbGlideSpeedChange(Sender: TObject);
begin
  lblGlideSpeedValue.Caption := Format('%d / 10', [tbGlideSpeed.Position]);
end;

procedure TTulipAwesomeIDEOptionsFrame.tbBlinkSpeedChange(Sender: TObject);
begin
  lblBlinkSpeedValue.Caption := Format('%d / 10', [tbBlinkSpeed.Position]);
end;

procedure TTulipAwesomeIDEOptionsFrame.tbTailLengthChange(Sender: TObject);
begin
  lblTailLengthValue.Caption := Format('%d / 10', [tbTailLength.Position]);
  SyncTailPresetSelection;
end;

procedure TTulipAwesomeIDEOptionsFrame.tbTailOpacityChange(Sender: TObject);
begin
  lblTailOpacityValue.Caption := Format('%d%%', [tbTailOpacity.Position]);
  SyncTailPresetSelection;
end;

procedure TTulipAwesomeIDEOptionsFrame.tbTailBlurChange(Sender: TObject);
begin
  lblTailBlurValue.Caption := Format('%d / 10', [tbTailBlur.Position]);
  SyncTailPresetSelection;
end;

procedure TTulipAwesomeIDEOptionsFrame.LoadFromManager(AManager: TTulipSmoothCaretManager);
begin
  if not Assigned(AManager) then
    Exit;

  FUpdatingPreset := True;
  try
    chkEnableSmoothCaret.Checked := AManager.Enabled;
    if AManager.ExplicitModeOnly then
      cbAnimationMode.ItemIndex := 0
    else
      cbAnimationMode.ItemIndex := 1;
    tbGlideSpeed.Position := AManager.GlideSpeed;
    tbGlideSpeedChange(nil);
    chkUseCustomColor.Checked := AManager.UseCustomColor;
    cbCaretColor.Selected := AManager.CustomColor;

    chkMotionGlow.Checked := AManager.MotionGlow;
    chkElasticLean.Checked := AManager.ElasticLean;

    chkEnableBlink.Checked := AManager.BlinkEnabled;
    chkPauseBlinkOnTyping.Checked := AManager.PauseBlinkOnTyping;
    tbBlinkSpeed.Position := AManager.BlinkSpeed;
    tbBlinkSpeedChange(nil);

    chkSpeedTail.Checked := AManager.SpeedTail;
    cbTailStyle.ItemIndex := Ord(AManager.TailStyle);
    tbTailLength.Position := AManager.TailLength;
    tbTailOpacity.Position := AManager.TailOpacity;
    tbTailBlur.Position := AManager.TailBlur;
    lblTailLengthValue.Caption := Format('%d / 10', [tbTailLength.Position]);
    lblTailOpacityValue.Caption := Format('%d%%', [tbTailOpacity.Position]);
    lblTailBlurValue.Caption := Format('%d / 10', [tbTailBlur.Position]);
    chkUseCustomTailColor.Checked := AManager.UseCustomTailColor;
    cbTailColor.Selected := AManager.CustomTailColor;
  finally
    FUpdatingPreset := False;
  end;

  SyncTailPresetSelection;
  UpdateControlsState;
end;

procedure TTulipAwesomeIDEOptionsFrame.ApplyToManager(AManager: TTulipSmoothCaretManager);
begin
  if not Assigned(AManager) then
    Exit;

  AManager.Enabled := chkEnableSmoothCaret.Checked;
  AManager.ExplicitModeOnly := cbAnimationMode.ItemIndex = 0;
  AManager.PhysicsPreset := cpSmooth;
  AManager.GlideSpeed := tbGlideSpeed.Position;
  AManager.UseCustomColor := chkUseCustomColor.Checked;
  AManager.CustomColor := cbCaretColor.Selected;

  AManager.MotionGlow := chkMotionGlow.Checked;
  AManager.ElasticLean := chkElasticLean.Checked;
  AManager.MotionBlur := False;
  AManager.LandingPulse := False;

  AManager.BlinkEnabled := chkEnableBlink.Checked;
  AManager.PauseBlinkOnTyping := chkPauseBlinkOnTyping.Checked;
  AManager.BlinkSpeed := tbBlinkSpeed.Position;

  AManager.SpeedTail := chkSpeedTail.Checked;
  if (cbTailStyle.ItemIndex >= Ord(Low(TTailStyle))) and
     (cbTailStyle.ItemIndex <= Ord(High(TTailStyle))) then
    AManager.TailStyle := TTailStyle(cbTailStyle.ItemIndex);
  AManager.TailLength := tbTailLength.Position;
  AManager.TailOpacity := tbTailOpacity.Position;
  AManager.TailBlur := tbTailBlur.Position;
  AManager.UseCustomTailColor := chkUseCustomTailColor.Checked;
  AManager.CustomTailColor := cbTailColor.Selected;

  AManager.SaveSettings;
end;

end.
