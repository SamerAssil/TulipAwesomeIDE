object TulipTypingFireFrame: TTulipTypingFireFrame
  Left = 0
  Top = 0
  Width = 490
  Height = 400
  TabOrder = 0
  object lblTitle: TLabel
    Left = 16
    Top = 12
    Width = 280
    Height = 20
    Caption = 'TulipAwesomeIDE - Typing Fire'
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
    Width = 458
    Height = 15
    Caption = 'Ignites only during sustained fast typing and erupts across the line on Enter.'
  end
  object chkEnabled: TCheckBox
    Left = 16
    Top = 62
    Width = 240
    Height = 21
    Caption = 'Enable Typing Fire'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    OnClick = chkEnabledClick
  end
  object chkBurstOnEnter: TCheckBox
    Left = 220
    Top = 62
    Width = 250
    Height = 21
    Caption = 'Fiery Line Burst on Enter'
    TabOrder = 1
  end
  object lblIgnitionCPS: TLabel
    Left = 16
    Top = 98
    Width = 150
    Height = 15
    Caption = 'Ignition Speed:'
  end
  object tbIgnitionCPS: TTrackBar
    Left = 176
    Top = 92
    Width = 185
    Height = 28
    Max = 12
    Min = 3
    Position = 6
    TabOrder = 2
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbIgnitionCPSChange
  end
  object lblIgnitionCPSVal: TLabel
    Left = 368
    Top = 98
    Width = 108
    Height = 15
    Caption = '6 ch/s (~72 WPM)'
  end
  object lblMinStreak: TLabel
    Left = 16
    Top = 132
    Width = 150
    Height = 15
    Caption = 'Min Fast Streak:'
  end
  object tbMinStreak: TTrackBar
    Left = 176
    Top = 126
    Width = 185
    Height = 28
    Max = 45
    Min = 8
    Position = 20
    TabOrder = 3
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbMinStreakChange
  end
  object lblMinStreakVal: TLabel
    Left = 368
    Top = 132
    Width = 108
    Height = 15
    Caption = '20 chars / 2.5s'
  end
  object lblBurstThreshold: TLabel
    Left = 16
    Top = 166
    Width = 150
    Height = 15
    Caption = 'Enter Burst Threshold:'
  end
  object tbBurstThreshold: TTrackBar
    Left = 176
    Top = 160
    Width = 185
    Height = 28
    Max = 100
    Min = 20
    Position = 50
    TabOrder = 4
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbBurstThresholdChange
  end
  object lblBurstThresholdVal: TLabel
    Left = 368
    Top = 166
    Width = 70
    Height = 15
    Caption = '50%'
  end
  object lblFlameSize: TLabel
    Left = 16
    Top = 200
    Width = 150
    Height = 15
    Caption = 'Max Flame Size:'
  end
  object tbFlameSize: TTrackBar
    Left = 176
    Top = 194
    Width = 185
    Height = 28
    Max = 10
    Min = 1
    Position = 8
    TabOrder = 5
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbFlameSizeChange
  end
  object lblFlameSizeVal: TLabel
    Left = 368
    Top = 200
    Width = 70
    Height = 15
    Caption = '8 / 10'
  end
  object pnlPreview: TPanel
    Left = 16
    Top = 236
    Width = 454
    Height = 96
    BevelOuter = bvNone
    Color = 2103834
    DoubleBuffered = True
    ParentBackground = False
    ParentDoubleBuffered = False
    StyleElements = []
    TabOrder = 6
    object pbPreview: TSkPaintBox
      Left = 0
      Top = 0
      Width = 454
      Height = 96
      Align = alClient
      OnDraw = pbPreviewDraw
    end
  end
  object btnTestBurst: TButton
    Left = 16
    Top = 344
    Width = 170
    Height = 28
    Caption = 'Preview Flame & Burst'
    TabOrder = 7
    OnClick = btnTestBurstClick
  end
  object tmrPreview: TTimer
    Enabled = False
    Interval = 16
    OnTimer = tmrPreviewTimer
    Left = 420
    Top = 344
  end
end
