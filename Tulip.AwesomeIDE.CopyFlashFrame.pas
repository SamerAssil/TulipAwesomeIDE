{*******************************************************************************
  TulipAwesomeIDE - Copy / Paste Flash Options Frame

  Unit:      Tulip.AwesomeIDE.CopyFlashFrame
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.CopyFlashFrame;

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
  Tulip.AwesomeIDE.CopyFlash;

type
  TTulipCopyFlashFrame = class(TFrame, ITulipOptionsFrame)
    lblTitle: TLabel;
    lblDesc: TLabel;
    chkEnabled: TCheckBox;
    lblDuration: TLabel;
    tbDuration: TTrackBar;
    lblDurationVal: TLabel;
    lblOpacity: TLabel;
    tbOpacity: TTrackBar;
    lblOpacityVal: TLabel;
    lblCopyColor: TLabel;
    cbCopyColor: TColorBox;
    lblPasteColor: TLabel;
    cbPasteColor: TColorBox;
    procedure chkEnabledClick(Sender: TObject);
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

procedure TTulipCopyFlashFrame.UpdateStates;
var
  Active: Boolean;
begin
  Active := chkEnabled.Checked;
  lblDuration.Enabled := Active;
  tbDuration.Enabled := Active;
  lblDurationVal.Enabled := Active;
  lblOpacity.Enabled := Active;
  tbOpacity.Enabled := Active;
  lblOpacityVal.Enabled := Active;
  lblCopyColor.Enabled := Active;
  cbCopyColor.Enabled := Active;
  lblPasteColor.Enabled := Active;
  cbPasteColor.Enabled := Active;
end;

procedure TTulipCopyFlashFrame.chkEnabledClick(Sender: TObject);
begin
  UpdateStates;
end;

procedure TTulipCopyFlashFrame.tbDurationChange(Sender: TObject);
begin
  lblDurationVal.Caption := Format('%d ms', [tbDuration.Position]);
end;

procedure TTulipCopyFlashFrame.tbOpacityChange(Sender: TObject);
begin
  lblOpacityVal.Caption := Format('%d%%', [tbOpacity.Position]);
end;

procedure TTulipCopyFlashFrame.LoadFromManager(AManager: TObject);
var
  Mgr: TTulipCopyFlashManager;
begin
  if not (AManager is TTulipCopyFlashManager) then
    Exit;
  Mgr := TTulipCopyFlashManager(AManager);
  chkEnabled.Checked := Mgr.Enabled;
  tbDuration.Position := Mgr.DurationMs;
  tbOpacity.Position := Mgr.Opacity;
  cbCopyColor.Selected := Mgr.CopyColor;
  cbPasteColor.Selected := Mgr.PasteColor;
  tbDurationChange(nil);
  tbOpacityChange(nil);
  UpdateStates;
end;

procedure TTulipCopyFlashFrame.ApplyToManager(AManager: TObject);
var
  Mgr: TTulipCopyFlashManager;
begin
  if not (AManager is TTulipCopyFlashManager) then
    Exit;
  Mgr := TTulipCopyFlashManager(AManager);
  Mgr.Enabled := chkEnabled.Checked;
  Mgr.DurationMs := tbDuration.Position;
  Mgr.Opacity := tbOpacity.Position;
  Mgr.CopyColor := cbCopyColor.Selected;
  Mgr.PasteColor := cbPasteColor.Selected;
  Mgr.SaveSettings;
end;

end.
