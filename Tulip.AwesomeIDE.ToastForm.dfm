object TulipToastForm: TTulipToastForm
  Left = 0
  Top = 0
  AlphaBlend = True
  AlphaBlendValue = 240
  BorderStyle = bsNone
  ClientHeight = 68
  ClientWidth = 340
  Color = 2368548
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWhite
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  FormStyle = fsStayOnTop
  Position = poDesigned
  ShowHint = False
  TextHeight = 15
  object pbBackground: TSkPaintBox
    Left = 0
    Top = 0
    Width = 340
    Height = 68
    Align = alClient
    OnDraw = pbBackgroundDraw
  end
  object tmrAutoHide: TTimer
    Enabled = False
    Interval = 2500
    OnTimer = tmrAutoHideTimer
    Left = 296
    Top = 16
  end
end
