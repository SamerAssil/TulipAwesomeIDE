{*******************************************************************************
  TulipAwesomeIDE - Jump Beacon Options Frame

  Unit:      Tulip.AwesomeIDE.JumpBeaconFrame
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.JumpBeaconFrame;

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
  Tulip.AwesomeIDE.JumpBeacon;

type
  TTulipJumpBeaconFrame = class(TFrame, ITulipOptionsFrame)
    lblTitle: TLabel;
    lblDesc: TLabel;
    chkEnabled: TCheckBox;
    lblMinLines: TLabel;
    tbMinLines: TTrackBar;
    lblMinLinesVal: TLabel;
    lblDuration: TLabel;
    tbDuration: TTrackBar;
    lblDurationVal: TLabel;
    lblOpacity: TLabel;
    tbOpacity: TTrackBar;
    lblOpacityVal: TLabel;
    lblColor: TLabel;
    cbColor: TColorBox;
    procedure chkEnabledClick(Sender: TObject);
    procedure tbMinLinesChange(Sender: TObject);
    procedure tbDurationChange(Sender: TObject);
    procedure tbOpacityChange(Sender: TObject);
  private
    procedure UpdateStates;
  public
    procedure LoadFromManager(AManager: TObject);
    procedure ApplyToManager(AManager: TObject);
  end;

implementation

{$R *.dfm}

procedure TTulipJumpBeaconFrame.UpdateStates;
var
  Active: Boolean;
begin
  Active := chkEnabled.Checked;
  lblMinLines.Enabled := Active;
  tbMinLines.Enabled := Active;
  lblMinLinesVal.Enabled := Active;
  lblDuration.Enabled := Active;
  tbDuration.Enabled := Active;
  lblDurationVal.Enabled := Active;
  lblOpacity.Enabled := Active;
  tbOpacity.Enabled := Active;
  lblOpacityVal.Enabled := Active;
  lblColor.Enabled := Active;
  cbColor.Enabled := Active;
end;

procedure TTulipJumpBeaconFrame.chkEnabledClick(Sender: TObject);
begin
  UpdateStates;
end;

procedure TTulipJumpBeaconFrame.tbMinLinesChange(Sender: TObject);
begin
  lblMinLinesVal.Caption := Format('%d lines', [tbMinLines.Position]);
end;

procedure TTulipJumpBeaconFrame.tbDurationChange(Sender: TObject);
begin
  lblDurationVal.Caption := Format('%d ms', [tbDuration.Position]);
end;

procedure TTulipJumpBeaconFrame.tbOpacityChange(Sender: TObject);
begin
  lblOpacityVal.Caption := Format('%d%%', [tbOpacity.Position]);
end;

procedure TTulipJumpBeaconFrame.LoadFromManager(AManager: TObject);
var
  Mgr: TTulipJumpBeaconManager;
begin
  if not (AManager is TTulipJumpBeaconManager) then
    Exit;
  Mgr := TTulipJumpBeaconManager(AManager);
  chkEnabled.Checked := Mgr.Enabled;
  tbMinLines.Position := Mgr.MinJumpLines;
  tbDuration.Position := Mgr.DurationMs;
  tbOpacity.Position := Mgr.Opacity;
  cbColor.Selected := Mgr.BeaconColor;
  tbMinLinesChange(nil);
  tbDurationChange(nil);
  tbOpacityChange(nil);
  UpdateStates;
end;

procedure TTulipJumpBeaconFrame.ApplyToManager(AManager: TObject);
var
  Mgr: TTulipJumpBeaconManager;
begin
  if not (AManager is TTulipJumpBeaconManager) then
    Exit;
  Mgr := TTulipJumpBeaconManager(AManager);
  Mgr.Enabled := chkEnabled.Checked;
  Mgr.MinJumpLines := tbMinLines.Position;
  Mgr.DurationMs := tbDuration.Position;
  Mgr.Opacity := tbOpacity.Position;
  Mgr.BeaconColor := cbColor.Selected;
  Mgr.SaveSettings;
end;

end.
