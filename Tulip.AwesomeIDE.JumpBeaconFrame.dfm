object TulipJumpBeaconFrame: TTulipJumpBeaconFrame
  Left = 0
  Top = 0
  Width = 480
  Height = 320
  TabOrder = 0
  object lblTitle: TLabel
    Left = 16
    Top = 12
    Width = 220
    Height = 20
    Caption = 'TulipAwesomeIDE - Jump Beacon'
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
    Caption = 'Flashes a smooth fading highlight bar when jumping across lines (Go-to-Def, errors, search).'
  end
  object chkEnabled: TCheckBox
    Left = 16
    Top = 64
    Width = 240
    Height = 21
    Caption = 'Enable Jump Beacon'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    OnClick = chkEnabledClick
  end
  object lblMinLines: TLabel
    Left = 16
    Top = 104
    Width = 140
    Height = 15
    Caption = 'Minimum Jump Distance:'
  end
  object tbMinLines: TTrackBar
    Left = 168
    Top = 98
    Width = 210
    Height = 28
    Max = 30
    Min = 2
    Position = 5
    TabOrder = 1
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbMinLinesChange
  end
  object lblMinLinesVal: TLabel
    Left = 388
    Top = 104
    Width = 60
    Height = 15
    Caption = '5 lines'
  end
  object lblDuration: TLabel
    Left = 16
    Top = 144
    Width = 140
    Height = 15
    Caption = 'Fade Duration:'
  end
  object tbDuration: TTrackBar
    Left = 168
    Top = 138
    Width = 210
    Height = 28
    Max = 1200
    Min = 150
    Position = 450
    TabOrder = 2
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbDurationChange
  end
  object lblDurationVal: TLabel
    Left = 388
    Top = 144
    Width = 60
    Height = 15
    Caption = '450 ms'
  end
  object lblOpacity: TLabel
    Left = 16
    Top = 184
    Width = 140
    Height = 15
    Caption = 'Beacon Opacity:'
  end
  object tbOpacity: TTrackBar
    Left = 168
    Top = 178
    Width = 210
    Height = 28
    Max = 100
    Min = 10
    Position = 55
    TabOrder = 3
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbOpacityChange
  end
  object lblOpacityVal: TLabel
    Left = 388
    Top = 184
    Width = 60
    Height = 15
    Caption = '55%'
  end
  object lblColor: TLabel
    Left = 16
    Top = 226
    Width = 140
    Height = 15
    Caption = 'Beacon Color:'
  end
  object cbColor: TColorBox
    Left = 168
    Top = 222
    Width = 210
    Height = 22
    Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
    TabOrder = 4
  end
end
