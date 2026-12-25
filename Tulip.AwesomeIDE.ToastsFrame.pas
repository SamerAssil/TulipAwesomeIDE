{*******************************************************************************
  TulipAwesomeIDE - Build & Save Toasts Options Frame

  Unit:      Tulip.AwesomeIDE.ToastsFrame
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.ToastsFrame;

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ComCtrls,
  Tulip.AwesomeIDE.Common,
  Tulip.AwesomeIDE.ToastForm,
  Tulip.AwesomeIDE.Toasts;

type
  TTulipToastsFrame = class(TFrame, ITulipOptionsFrame)
    lblTitle: TLabel;
    lblDesc: TLabel;
    chkEnabled: TCheckBox;
    chkBuildToasts: TCheckBox;
    chkSaveToasts: TCheckBox;
    chkShakeOnError: TCheckBox;
    lblPosition: TLabel;
    cbPosition: TComboBox;
    lblDuration: TLabel;
    tbDuration: TTrackBar;
    lblDurationVal: TLabel;
    btnTest: TButton;
    procedure chkEnabledClick(Sender: TObject);
    procedure tbDurationChange(Sender: TObject);
    procedure btnTestClick(Sender: TObject);
  private
    FManager: TTulipToastsManager;
    procedure UpdateStates;
  public
    procedure LoadFromManager(AManager: TObject);
    procedure ApplyToManager(AManager: TObject);
  end;

implementation

{$R *.dfm}

procedure TTulipToastsFrame.UpdateStates;
var
  Active: Boolean;
begin
  Active := chkEnabled.Checked;
  chkBuildToasts.Enabled := Active;
  chkSaveToasts.Enabled := Active;
  chkShakeOnError.Enabled := Active;
  lblPosition.Enabled := Active;
  cbPosition.Enabled := Active;
  lblDuration.Enabled := Active;
  tbDuration.Enabled := Active;
  lblDurationVal.Enabled := Active;
  btnTest.Enabled := Active;
end;

procedure TTulipToastsFrame.chkEnabledClick(Sender: TObject);
begin
  UpdateStates;
end;

procedure TTulipToastsFrame.tbDurationChange(Sender: TObject);
begin
  lblDurationVal.Caption := Format('%d ms', [tbDuration.Position]);
end;

procedure TTulipToastsFrame.btnTestClick(Sender: TObject);
var
  PreviewPos: TTulipToastPosition;
begin
  if not Assigned(FManager) then
    Exit;

  if (cbPosition.ItemIndex >= Ord(Low(TTulipToastPosition))) and
     (cbPosition.ItemIndex <= Ord(High(TTulipToastPosition))) then
    PreviewPos := TTulipToastPosition(cbPosition.ItemIndex)
  else
    PreviewPos := FManager.Position;

  FManager.TestToastPreview(PreviewPos, tbDuration.Position, chkShakeOnError.Checked);
end;

procedure TTulipToastsFrame.LoadFromManager(AManager: TObject);
begin
  if not (AManager is TTulipToastsManager) then
    Exit;
  FManager := TTulipToastsManager(AManager);
  chkEnabled.Checked := FManager.Enabled;
  chkBuildToasts.Checked := FManager.ShowBuildToasts;
  chkSaveToasts.Checked := FManager.ShowSaveToasts;
  chkShakeOnError.Checked := FManager.ShakeOnError;
  cbPosition.ItemIndex := Ord(FManager.Position);
  tbDuration.Position := FManager.DurationMs;
  tbDurationChange(nil);
  UpdateStates;
end;

procedure TTulipToastsFrame.ApplyToManager(AManager: TObject);
var
  Mgr: TTulipToastsManager;
begin
  if not (AManager is TTulipToastsManager) then
    Exit;
  Mgr := TTulipToastsManager(AManager);
  Mgr.Enabled := chkEnabled.Checked;
  Mgr.ShowBuildToasts := chkBuildToasts.Checked;
  Mgr.ShowSaveToasts := chkSaveToasts.Checked;
  Mgr.ShakeOnError := chkShakeOnError.Checked;
  if (cbPosition.ItemIndex >= Ord(Low(TTulipToastPosition))) and
     (cbPosition.ItemIndex <= Ord(High(TTulipToastPosition))) then
    Mgr.Position := TTulipToastPosition(cbPosition.ItemIndex);
  Mgr.DurationMs := tbDuration.Position;
  Mgr.SaveSettings;
end;

end.
