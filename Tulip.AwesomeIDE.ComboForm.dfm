object TulipComboForm: TTulipComboForm
  Left = 0
  Top = 0
  AlphaBlend = True
  AlphaBlendValue = 235
  BorderStyle = bsNone
  ClientHeight = 56
  ClientWidth = 148
  Color = 2105376
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWhite
  Font.Height = -14
  Font.Name = 'Segoe UI'
  Font.Style = [fsBold]
  FormStyle = fsStayOnTop
  Position = poDesigned
  ShowHint = False
  TextHeight = 19
  object pbCombo: TSkPaintBox
    Left = 0
    Top = 0
    Width = 148
    Height = 56
    Align = alClient
    OnDraw = pbComboDraw
  end
  object tmrReset: TTimer
    Enabled = False
    Interval = 2500
    OnTimer = tmrResetTimer
    Left = 104
    Top = 12
  end
end
