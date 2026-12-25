{*******************************************************************************
  TulipAwesomeIDE - Interactive Motion Preview Frame (Powered by TulipFluentMotion-vcl)

  Unit:      Tulip.AwesomeIDE.PreviewFrame
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0
*******************************************************************************}
unit Tulip.AwesomeIDE.PreviewFrame;

interface

uses
  Winapi.Windows,
  Winapi.ShellAPI,
  System.SysUtils,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Tulip.FluentMotion.VCL,
  Tulip.AwesomeIDE.Common;

type
  TTulipPreviewFrame = class(TFrame, ITulipOptionsFrame)
    lblTitle: TLabel;
    lblDesc: TLabel;
    pnlStage: TPanel;
    pnlDemoBox: TPanel;
    btnGlide: TButton;
    btnShake: TButton;
    btnBounce: TButton;
    btnColor: TButton;
    lblPoweredBy: TLabel;
    procedure btnGlideClick(Sender: TObject);
    procedure btnShakeClick(Sender: TObject);
    procedure btnBounceClick(Sender: TObject);
    procedure btnColorClick(Sender: TObject);
    procedure lblPoweredByClick(Sender: TObject);
  private
    FOnRight: Boolean;
    FAltColor: Boolean;
  public
    destructor Destroy; override;
    procedure LoadFromManager(AManager: TObject);
    procedure ApplyToManager(AManager: TObject);
  end;

implementation

{$R *.dfm}

destructor TTulipPreviewFrame.Destroy;
begin
  if Assigned(pnlDemoBox) then
    pnlDemoBox.Motion.Stop;
  inherited Destroy;
end;

procedure TTulipPreviewFrame.LoadFromManager(AManager: TObject);
begin
  FOnRight := False;
  FAltColor := False;
end;

procedure TTulipPreviewFrame.ApplyToManager(AManager: TObject);
begin
  // Preview frame has no persisted settings
end;

procedure TTulipPreviewFrame.btnGlideClick(Sender: TObject);
var
  TargetX: Integer;
begin
  FOnRight := not FOnRight;
  if FOnRight then
    TargetX := pnlStage.ClientWidth - pnlDemoBox.Width - 24
  else
    TargetX := 24;

  pnlDemoBox.Motion
    .MoveTo(TargetX, pnlDemoBox.Top, 420)
    .WithSpring(TFluentSpring.Bouncy)
    .Start;
end;

procedure TTulipPreviewFrame.btnShakeClick(Sender: TObject);
begin
  pnlDemoBox.Shake(10, 320);
end;

procedure TTulipPreviewFrame.btnBounceClick(Sender: TObject);
begin
  pnlDemoBox.Bounce(18, 380);
end;

procedure TTulipPreviewFrame.btnColorClick(Sender: TObject);
begin
  FAltColor := not FAltColor;
  pnlDemoBox.StyleElements := [];
  pnlDemoBox.ParentBackground := False;
  if FAltColor then
    pnlDemoBox.Motion.ColorTo($0066D12E, 350).Start
  else
    pnlDemoBox.Motion.ColorTo($00FF9E44, 350).Start;
end;

procedure TTulipPreviewFrame.lblPoweredByClick(Sender: TObject);
begin
  ShellExecute(0, 'open', 'https://github.com/SamerAssil/TulipFluentMotion-vcl', nil, nil, SW_SHOWNORMAL);
end;

end.
