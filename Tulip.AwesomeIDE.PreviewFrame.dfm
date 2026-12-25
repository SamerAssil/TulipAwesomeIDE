object TulipPreviewFrame: TTulipPreviewFrame
  Left = 0
  Top = 0
  Width = 480
  Height = 360
  TabOrder = 0
  object lblTitle: TLabel
    Left = 16
    Top = 12
    Width = 340
    Height = 20
    Caption = 'TulipAwesomeIDE - Interactive Motion Preview'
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
    Caption = 'Test live TulipFluentMotion-vcl animations right inside the RAD Studio Options dialog.'
  end
  object pnlStage: TPanel
    Left = 16
    Top = 66
    Width = 448
    Height = 140
    BevelOuter = bvNone
    Color = 2630690
    DoubleBuffered = True
    ParentBackground = False
    ParentDoubleBuffered = False
    StyleElements = []
    TabOrder = 0
    object pnlDemoBox: TPanel
      Left = 24
      Top = 44
      Width = 110
      Height = 48
      BevelOuter = bvNone
      Caption = 'Tulip Motion'
      Color = 16752196
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentBackground = False
      ParentFont = False
      StyleElements = []
      TabOrder = 0
    end
  end
  object btnGlide: TButton
    Left = 16
    Top = 222
    Width = 102
    Height = 28
    Caption = 'Spring Glide'
    TabOrder = 1
    OnClick = btnGlideClick
  end
  object btnShake: TButton
    Left = 130
    Top = 222
    Width = 102
    Height = 28
    Caption = 'Shake'
    TabOrder = 2
    OnClick = btnShakeClick
  end
  object btnBounce: TButton
    Left = 244
    Top = 222
    Width = 102
    Height = 28
    Caption = 'Bounce'
    TabOrder = 3
    OnClick = btnBounceClick
  end
  object btnColor: TButton
    Left = 358
    Top = 222
    Width = 106
    Height = 28
    Caption = 'Color Pulse'
    TabOrder = 4
    OnClick = btnColorClick
  end
  object lblPoweredBy: TLabel
    Left = 16
    Top = 278
    Width = 280
    Height = 15
    Cursor = crHandPoint
    Caption = 'Powered by TulipFluentMotion-vcl (Open on GitHub)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clHotLight
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsUnderline]
    ParentFont = False
    OnClick = lblPoweredByClick
  end
end
