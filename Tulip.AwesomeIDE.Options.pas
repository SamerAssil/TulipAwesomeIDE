{*******************************************************************************
  TulipAwesomeIDE - Tools -> Options Registration (INTAAddInOptions)

  Unit:      Tulip.AwesomeIDE.Options
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
*******************************************************************************}
unit Tulip.AwesomeIDE.Options;

interface

uses
  System.SysUtils,
  Vcl.Forms,
  ToolsAPI,
  Tulip.AwesomeIDE.SmoothCaret,
  Tulip.AwesomeIDE.OptionsFrame;

type
  TTulipAwesomeIDEOptions = class(TInterfacedObject, INTAAddInOptions)
  private
    FCaretManager: TTulipSmoothCaretManager;
    FFrame: TTulipAwesomeIDEOptionsFrame;
  public
    constructor Create(ACaretManager: TTulipSmoothCaretManager);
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

implementation

{ TTulipAwesomeIDEOptions }

constructor TTulipAwesomeIDEOptions.Create(ACaretManager: TTulipSmoothCaretManager);
begin
  inherited Create;
  FCaretManager := ACaretManager;
end;

procedure TTulipAwesomeIDEOptions.DetachManager;
begin
  FCaretManager := nil;
  FFrame := nil;
end;

function TTulipAwesomeIDEOptions.GetArea: string;
begin
  Result := ''; // Appears under "Third Party" in Tools -> Options
end;

function TTulipAwesomeIDEOptions.GetCaption: string;
begin
  Result := 'TulipAwesomeIDE (Beta).Smooth Caret';
end;

function TTulipAwesomeIDEOptions.GetFrameClass: TCustomFrameClass;
begin
  Result := TTulipAwesomeIDEOptionsFrame;
end;

procedure TTulipAwesomeIDEOptions.FrameCreated(AFrame: TCustomFrame);
begin
  if AFrame is TTulipAwesomeIDEOptionsFrame then
  begin
    FFrame := TTulipAwesomeIDEOptionsFrame(AFrame);
    if Assigned(FCaretManager) then
      FFrame.LoadFromManager(FCaretManager);
  end
  else
    FFrame := nil;
end;

procedure TTulipAwesomeIDEOptions.DialogClosed(Accepted: Boolean);
begin
  try
    if Accepted and Assigned(FFrame) and Assigned(FCaretManager) then
      FFrame.ApplyToManager(FCaretManager);
  finally
    FFrame := nil;
  end;
end;

function TTulipAwesomeIDEOptions.ValidateContents: Boolean;
begin
  Result := True;
end;

function TTulipAwesomeIDEOptions.GetHelpContext: Integer;
begin
  Result := 0;
end;

function TTulipAwesomeIDEOptions.IncludeInIDEInsight: Boolean;
begin
  Result := True;
end;

end.
