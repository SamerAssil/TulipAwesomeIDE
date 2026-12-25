{*******************************************************************************
  TulipAwesomeIDE - Gliding Active Line Options Frame

  Unit:      Tulip.AwesomeIDE.GlidingLineFrame
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.GlidingLineFrame;

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ComCtrls,
  Vcl.ExtCtrls,
  Tulip.AwesomeIDE.Common,
  Tulip.AwesomeIDE.GlidingLine;

type
  TTulipGlidingLineFrame = class(TFrame, ITulipOptionsFrame)
    lblTitle: TLabel;
    lblDesc: TLabel;
    chkEnabled: TCheckBox;
    lblMode: TLabel;
    cbMode: TComboBox;
    lblSpeed: TLabel;
    tbSpeed: TTrackBar;
    lblSpeedVal: TLabel;
    lblOpacity: TLabel;
    tbOpacity: TTrackBar;
    lblOpacityVal: TLabel;
    chkUseThemeColor: TCheckBox;
    lblColor: TLabel;
    cbColor: TColorBox;
    chkAccentBar: TCheckBox;
    procedure chkEnabledClick(Sender: TObject);
    procedure cbModeChange(Sender: TObject);
    procedure chkUseThemeColorClick(Sender: TObject);
    procedure tbSpeedChange(Sender: TObject);
    procedure tbOpacityChange(Sender: TObject);
  private
    procedure UpdateStates;
  public
    procedure LoadFromManager(AManager: TObject);
    procedure ApplyToManager(AManager: TObject);
  end;

implementation

{$R *.dfm}

procedure TTulipGlidingLineFrame.UpdateStates;
var
  Active, FullLine, CustomColor: Boolean;
begin
  Active := chkEnabled.Checked;
  FullLine := Active and (cbMode.ItemIndex = Ord(glmFullLine));
  CustomColor := Active and (not chkUseThemeColor.Checked);

  lblMode.Enabled := Active;
  cbMode.Enabled := Active;
  lblSpeed.Enabled := Active;
  tbSpeed.Enabled := Active;
  lblSpeedVal.Enabled := Active;
  lblOpacity.Enabled := FullLine;
  tbOpacity.Enabled := FullLine;
  lblOpacityVal.Enabled := FullLine;
  chkUseThemeColor.Enabled := Active;
  lblColor.Enabled := CustomColor;
  cbColor.Enabled := CustomColor;
  chkAccentBar.Enabled := FullLine;
end;

procedure TTulipGlidingLineFrame.chkEnabledClick(Sender: TObject);
begin
  UpdateStates;
end;

procedure TTulipGlidingLineFrame.cbModeChange(Sender: TObject);
begin
  UpdateStates;
end;

procedure TTulipGlidingLineFrame.chkUseThemeColorClick(Sender: TObject);
begin
  UpdateStates;
end;

procedure TTulipGlidingLineFrame.tbSpeedChange(Sender: TObject);
begin
  lblSpeedVal.Caption := Format('%d / 10', [tbSpeed.Position]);
end;

procedure TTulipGlidingLineFrame.tbOpacityChange(Sender: TObject);
begin
  lblOpacityVal.Caption := Format('%d%%', [tbOpacity.Position]);
end;

procedure TTulipGlidingLineFrame.LoadFromManager(AManager: TObject);
var
  Mgr: TTulipGlidingLineManager;
begin
  if not (AManager is TTulipGlidingLineManager) then
    Exit;
  Mgr := TTulipGlidingLineManager(AManager);
  chkEnabled.Checked := Mgr.Enabled;
  cbMode.ItemIndex := Ord(Mgr.Mode);
  tbSpeed.Position := Mgr.GlideSpeed;
  tbOpacity.Position := Mgr.Opacity;
  chkUseThemeColor.Checked := Mgr.UseThemeColor;
  cbColor.Selected := Mgr.LineColor;
  chkAccentBar.Checked := Mgr.ShowAccentBar;
  tbSpeedChange(nil);
  tbOpacityChange(nil);
  UpdateStates;
end;

procedure TTulipGlidingLineFrame.ApplyToManager(AManager: TObject);
var
  Mgr: TTulipGlidingLineManager;
begin
  if not (AManager is TTulipGlidingLineManager) then
    Exit;
  Mgr := TTulipGlidingLineManager(AManager);
  Mgr.Enabled := chkEnabled.Checked;
  if (cbMode.ItemIndex >= Ord(Low(TTulipGlidingLineMode))) and
     (cbMode.ItemIndex <= Ord(High(TTulipGlidingLineMode))) then
    Mgr.Mode := TTulipGlidingLineMode(cbMode.ItemIndex);
  Mgr.GlideSpeed := tbSpeed.Position;
  Mgr.Opacity := tbOpacity.Position;
  Mgr.UseThemeColor := chkUseThemeColor.Checked;
  Mgr.LineColor := cbColor.Selected;
  Mgr.ShowAccentBar := chkAccentBar.Checked;
  Mgr.SaveSettings;
end;

end.
