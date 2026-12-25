object TulipCopyFlashFrame: TTulipCopyFlashFrame
  Left = 0
  Top = 0
  Width = 480
  Height = 320
  TabOrder = 0
  object lblTitle: TLabel
    Left = 16
    Top = 12
    Width = 250
    Height = 20
    Caption = 'TulipAwesomeIDE - Copy / Paste Flash'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblDesc: TLabel
    Left = 16
    Top = 36
    Width = 440
    Height = 15
    Caption = 'Provides crisp visual flash feedback on Ctrl+C, Ctrl+X, and Ctrl+V inside the Code Editor.'
  end
  object chkEnabled: TCheckBox
    Left = 16
    Top = 64
    Width = 260
    Height = 21
    Caption = 'Enable Copy / Paste Flash'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    OnClick = chkEnabledClick
  end
  object lblDuration: TLabel
    Left = 16
    Top = 104
    Width = 140
    Height = 15
    Caption = 'Flash Duration:'
  end
  object tbDuration: TTrackBar
    Left = 168
    Top = 98
    Width = 210
    Height = 28
    Max = 900
    Min = 120
    Position = 320
    TabOrder = 1
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbDurationChange
  end
  object lblDurationVal: TLabel
    Left = 388
    Top = 104
    Width = 60
    Height = 15
    Caption = '320 ms'
  end
  object lblOpacity: TLabel
    Left = 16
    Top = 144
    Width = 140
    Height = 15
    Caption = 'Flash Opacity:'
  end
  object tbOpacity: TTrackBar
    Left = 168
    Top = 138
    Width = 210
    Height = 28
    Max = 100
    Min = 10
    Position = 50
    TabOrder = 2
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbOpacityChange
  end
  object lblOpacityVal: TLabel
    Left = 388
    Top = 144
    Width = 60
    Height = 15
    Caption = '50%'
  end
  object lblCopyColor: TLabel
    Left = 16
    Top = 186
    Width = 140
    Height = 15
    Caption = 'Copy Flash Color:'
  end
  object cbCopyColor: TColorBox
    Left = 168
    Top = 182
    Width = 210
    Height = 22
    Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
    TabOrder = 3
  end
  object lblPasteColor: TLabel
    Left = 16
    Top = 222
    Width = 140
    Height = 15
    Caption = 'Paste / Cut Flash Color:'
  end
  object cbPasteColor: TColorBox
    Left = 168
    Top = 218
    Width = 210
    Height = 22
    Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
    TabOrder = 4
  end
end
