object TulipGlidingLineFrame: TTulipGlidingLineFrame
  Left = 0
  Top = 0
  Width = 490
  Height = 350
  TabOrder = 0
  object lblTitle: TLabel
    Left = 16
    Top = 12
    Width = 260
    Height = 20
    Caption = 'TulipAwesomeIDE - Gliding Active Line'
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
    Width = 456
    Height = 15
    Caption = 'Smoothly glides the active line highlight without touching your Delphi Registry settings.'
  end
  object chkEnabled: TCheckBox
    Left = 16
    Top = 64
    Width = 260
    Height = 21
    Caption = 'Enable Gliding Active Line'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    OnClick = chkEnabledClick
  end
  object lblMode: TLabel
    Left = 16
    Top = 102
    Width = 140
    Height = 15
    Caption = 'Highlight Mode:'
  end
  object cbMode: TComboBox
    Left = 168
    Top = 98
    Width = 290
    Height = 23
    Style = csDropDownList
    ItemIndex = 0
    TabOrder = 1
    OnChange = cbModeChange
    Items.Strings = (
      'Full Line (Auto-replaces IDE Line Highlight)'
      'Accent Bar Only (Works over IDE Highlight)')
  end
  object lblSpeed: TLabel
    Left = 16
    Top = 138
    Width = 140
    Height = 15
    Caption = 'Glide Speed:'
  end
  object tbSpeed: TTrackBar
    Left = 168
    Top = 132
    Width = 210
    Height = 28
    Max = 10
    Min = 1
    Position = 6
    TabOrder = 2
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbSpeedChange
  end
  object lblSpeedVal: TLabel
    Left = 388
    Top = 138
    Width = 60
    Height = 15
    Caption = '6 / 10'
  end
  object lblOpacity: TLabel
    Left = 16
    Top = 176
    Width = 140
    Height = 15
    Caption = 'Highlight Opacity:'
  end
  object tbOpacity: TTrackBar
    Left = 168
    Top = 170
    Width = 210
    Height = 28
    Max = 80
    Min = 5
    Position = 18
    TabOrder = 3
    ThumbLength = 16
    TickStyle = tsManual
    OnChange = tbOpacityChange
  end
  object lblOpacityVal: TLabel
    Left = 388
    Top = 176
    Width = 60
    Height = 15
    Caption = '18%'
  end
  object chkUseThemeColor: TCheckBox
    Left = 16
    Top = 212
    Width = 280
    Height = 21
    Caption = 'Use IDE Line Highlight color automatically'
    Checked = True
    State = cbChecked
    TabOrder = 4
    OnClick = chkUseThemeColorClick
  end
  object lblColor: TLabel
    Left = 16
    Top = 246
    Width = 140
    Height = 15
    Caption = 'Custom Highlight Color:'
  end
  object cbColor: TColorBox
    Left = 168
    Top = 242
    Width = 210
    Height = 22
    Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
    TabOrder = 5
  end
  object chkAccentBar: TCheckBox
    Left = 168
    Top = 278
    Width = 240
    Height = 21
    Caption = 'Show Left Accent Stripe'
    Checked = True
    State = cbChecked
    TabOrder = 6
  end
end
