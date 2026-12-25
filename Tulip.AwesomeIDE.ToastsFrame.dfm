object TulipToastsFrame: TTulipToastsFrame
  Left = 0
  Top = 0
  Width = 480
  Height = 340
  TabOrder = 0
  object lblTitle: TLabel
    Left = 16
    Top = 12
    Width = 300
    Height = 20
    Caption = 'TulipAwesomeIDE - Build & Save Toasts'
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
    Caption = 'Displays modern animated floating toasts for Compile/Build results and Save actions.'
  end
  object chkEnabled: TCheckBox
    Left = 16
    Top = 64
    Width = 260
    Height = 21
    Caption = 'Enable Floating Toasts'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    OnClick = chkEnabledClick
  end
  object chkBuildToasts: TCheckBox
    Left = 32
    Top = 94
    Width = 300
    Height = 21
    Caption = 'Show Compile / Build Result Toasts'
    TabOrder = 1
  end
  object chkSaveToasts: TCheckBox
    Left = 32
    Top = 120
    Width = 300
    Height = 21
    Caption = 'Show Save / Save All Confirmation Toasts'
    TabOrder = 2
  end
  object chkShakeOnError: TCheckBox
    Left = 32
    Top = 146
    Width = 300
    Height = 21
    Caption = 'Shake Toast on Build Error (TulipFluentMotion)'
    TabOrder = 3
  end
  object lblPosition: TLabel
    Left = 16
    Top = 186
    Width = 140
    Height = 15
    Caption = 'Toast Position:'
  end
  object cbPosition: TComboBox
    Left = 168
    Top = 182
    Width = 210
    Height = 23
    Style = csDropDownList
    TabOrder = 4
    Items.Strings = (
      'Bottom Right'
      'Top Right'
      'Bottom Left'
      'Top Left')
  end
  object lblDuration: TLabel
    Left = 16
    Top = 224
    Width = 140
    Height = 15
    Caption = 'Display Duration:'
  end
  object tbDuration: TTrackBar
    Left = 168
    Top = 218
    Width = 210
    Height = 28
    Max = 6000
    Min = 1000
    Position = 2600
    TabOrder = 5
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbDurationChange
  end
  object lblDurationVal: TLabel
    Left = 388
    Top = 224
    Width = 65
    Height = 15
    Caption = '2600 ms'
  end
  object btnTest: TButton
    Left = 168
    Top = 266
    Width = 140
    Height = 28
    Caption = 'Preview Toast'
    TabOrder = 6
    OnClick = btnTestClick
  end
end
