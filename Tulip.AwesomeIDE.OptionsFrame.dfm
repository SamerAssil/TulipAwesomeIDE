object TulipAwesomeIDEOptionsFrame: TTulipAwesomeIDEOptionsFrame
  Left = 0
  Top = 0
  Width = 468
  Height = 416
  TabOrder = 0
  object lblTitle: TLabel
    Left = 16
    Top = 12
    Width = 340
    Height = 21
    Caption = 'TulipAwesomeIDE v0.3.0-beta - Smooth Caret'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblDescription: TLabel
    Left = 16
    Top = 37
    Width = 436
    Height = 15
    Caption = 'Beta software - provided "AS IS" without warranty. Use at your own risk.'
  end
  object chkEnableSmoothCaret: TCheckBox
    Left = 16
    Top = 62
    Width = 300
    Height = 20
    Caption = 'Enable Smooth Caret'
    Checked = True
    State = cbChecked
    TabOrder = 0
    OnClick = chkEnableSmoothCaretClick
  end
  object pcOptions: TPageControl
    Left = 16
    Top = 90
    Width = 436
    Height = 310
    ActivePage = tsGeneral
    TabOrder = 1
    object tsGeneral: TTabSheet
      Caption = 'General && Motion'
      object lblAnimationMode: TLabel
        Left = 14
        Top = 18
        Width = 92
        Height = 15
        Caption = 'Animation mode:'
      end
      object cbAnimationMode: TComboBox
        Left = 126
        Top = 14
        Width = 276
        Height = 23
        Style = csDropDownList
        ItemIndex = 0
        TabOrder = 0
        Text = 'Explicit (Navigation & clicks only)'
        Items.Strings = (
          'Explicit (Navigation & clicks only)'
          'Always (Including while typing)')
      end
      object lblGlideSpeed: TLabel
        Left = 14
        Top = 54
        Width = 94
        Height = 15
        Caption = 'Movement speed:'
      end
      object tbGlideSpeed: TTrackBar
        Left = 122
        Top = 48
        Width = 200
        Height = 28
        Min = 1
        Max = 10
        Position = 5
        TabOrder = 1
        ThumbLength = 16
        OnChange = tbGlideSpeedChange
      end
      object lblGlideSpeedValue: TLabel
        Left = 330
        Top = 54
        Width = 45
        Height = 15
        Caption = '5 / 10'
      end
      object chkUseCustomColor: TCheckBox
        Left = 14
        Top = 88
        Width = 136
        Height = 20
        Caption = 'Custom caret color:'
        TabOrder = 2
        OnClick = chkEnableSmoothCaretClick
      end
      object cbCaretColor: TColorBox
        Left = 158
        Top = 86
        Width = 244
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor, cbPrettyNames]
        Selected = 16752196
        TabOrder = 3
      end
      object gbEffects: TGroupBox
        Left = 12
        Top = 120
        Width = 402
        Height = 56
        Caption = ' Caret Effects (Skia) '
        TabOrder = 4
        object chkMotionGlow: TCheckBox
          Left = 14
          Top = 22
          Width = 180
          Height = 20
          Caption = 'Dynamic motion glow'
          Checked = True
          State = cbChecked
          TabOrder = 0
        end
        object chkElasticLean: TCheckBox
          Left = 204
          Top = 22
          Width = 184
          Height = 20
          Caption = 'Elastic lean && stretch'
          TabOrder = 1
        end
      end
      object gbBlink: TGroupBox
        Left = 12
        Top = 184
        Width = 402
        Height = 90
        Caption = ' Smooth Blink '
        TabOrder = 5
        object chkEnableBlink: TCheckBox
          Left = 14
          Top = 20
          Width = 175
          Height = 20
          Caption = 'Enable Smooth Blink'
          Checked = True
          State = cbChecked
          TabOrder = 0
          OnClick = chkEnableSmoothCaretClick
        end
        object chkPauseBlinkOnTyping: TCheckBox
          Left = 204
          Top = 20
          Width = 186
          Height = 20
          Caption = 'Pause blink while typing'
          Checked = True
          State = cbChecked
          TabOrder = 1
        end
        object lblBlinkSpeed: TLabel
          Left = 14
          Top = 56
          Width = 68
          Height = 15
          Caption = 'Blink speed:'
        end
        object tbBlinkSpeed: TTrackBar
          Left = 108
          Top = 50
          Width = 200
          Height = 28
          Min = 1
          Max = 10
          Position = 5
          TabOrder = 2
          ThumbLength = 16
          OnChange = tbBlinkSpeedChange
        end
        object lblBlinkSpeedValue: TLabel
          Left = 316
          Top = 56
          Width = 45
          Height = 15
          Caption = '5 / 10'
        end
      end
    end
    object tsSpeedTail: TTabSheet
      Caption = 'Speed Tail'
      ImageIndex = 1
      object chkSpeedTail: TCheckBox
        Left = 14
        Top = 14
        Width = 380
        Height = 20
        Caption = 'Enable speed tail / acceleration shadow (scales with distance)'
        Checked = True
        State = cbChecked
        TabOrder = 0
        OnClick = chkEnableSmoothCaretClick
      end
      object lblTailPreset: TLabel
        Left = 14
        Top = 48
        Width = 76
        Height = 15
        Caption = 'Quick preset:'
      end
      object cbTailPreset: TComboBox
        Left = 126
        Top = 44
        Width = 276
        Height = 23
        Style = csDropDownList
        ItemIndex = 1
        TabOrder = 1
        Text = 'Neovide Comet (Balanced)'
        OnChange = cbTailPresetChange
        Items.Strings = (
          'Subtle Shadow (Calm)'
          'Neovide Comet (Balanced)'
          'Laser Ribbon (Bold)'
          'Custom')
      end
      object lblTailStyle: TLabel
        Left = 14
        Top = 82
        Width = 52
        Height = 15
        Caption = 'Tail style:'
      end
      object cbTailStyle: TComboBox
        Left = 126
        Top = 78
        Width = 276
        Height = 23
        Style = csDropDownList
        ItemIndex = 0
        TabOrder = 2
        Text = 'Tapered Comet'
        OnChange = TailManualControlChange
        Items.Strings = (
          'Tapered Comet'
          'Ribbon (Flat)'
          'Soft Shadow (Mist)')
      end
      object lblTailLength: TLabel
        Left = 14
        Top = 118
        Width = 60
        Height = 15
        Caption = 'Tail length:'
      end
      object tbTailLength: TTrackBar
        Left = 122
        Top = 112
        Width = 200
        Height = 28
        Min = 1
        Max = 10
        Position = 6
        TabOrder = 3
        ThumbLength = 16
        OnChange = tbTailLengthChange
      end
      object lblTailLengthValue: TLabel
        Left = 330
        Top = 118
        Width = 45
        Height = 15
        Caption = '6 / 10'
      end
      object lblTailOpacity: TLabel
        Left = 14
        Top = 154
        Width = 66
        Height = 15
        Caption = 'Tail opacity:'
      end
      object tbTailOpacity: TTrackBar
        Left = 122
        Top = 148
        Width = 200
        Height = 28
        Min = 10
        Max = 100
        Frequency = 10
        Position = 75
        TabOrder = 4
        ThumbLength = 16
        OnChange = tbTailOpacityChange
      end
      object lblTailOpacityValue: TLabel
        Left = 330
        Top = 154
        Width = 45
        Height = 15
        Caption = '75%'
      end
      object lblTailBlur: TLabel
        Left = 14
        Top = 190
        Width = 76
        Height = 15
        Caption = 'Tail softness:'
      end
      object tbTailBlur: TTrackBar
        Left = 122
        Top = 184
        Width = 200
        Height = 28
        Min = 0
        Max = 10
        Position = 4
        TabOrder = 5
        ThumbLength = 16
        OnChange = tbTailBlurChange
      end
      object lblTailBlurValue: TLabel
        Left = 330
        Top = 190
        Width = 45
        Height = 15
        Caption = '4 / 10'
      end
      object chkUseCustomTailColor: TCheckBox
        Left = 14
        Top = 228
        Width = 136
        Height = 20
        Caption = 'Custom tail color:'
        TabOrder = 6
        OnClick = chkEnableSmoothCaretClick
      end
      object cbTailColor: TColorBox
        Left = 158
        Top = 226
        Width = 244
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor, cbPrettyNames]
        Selected = 16752196
        TabOrder = 7
      end
    end
  end
end
