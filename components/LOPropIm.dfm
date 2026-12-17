object ImportForm: TImportForm
  Left = 240
  Top = 309
  Width = 347
  Height = 269
  Caption = 'Import fields from table'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = True
  OnClose = FormClose
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 339
    Height = 101
    Align = alTop
    TabOrder = 0
    object Label1: TLabel
      Left = 16
      Top = 8
      Width = 77
      Height = 13
      Caption = 'Database Name'
    end
    object Label2: TLabel
      Left = 36
      Top = 32
      Width = 58
      Height = 13
      Caption = 'Table Name'
    end
    object Label3: TLabel
      Left = 8
      Top = 80
      Width = 254
      Height = 13
      Caption = 'Use double click or space key to select an item below'
    end
    object DatabaseEdit: TEdit
      Left = 100
      Top = 4
      Width = 225
      Height = 21
      TabOrder = 0
      Text = 'DatabaseEdit'
    end
    object TableEdit: TEdit
      Left = 100
      Top = 28
      Width = 137
      Height = 21
      TabOrder = 1
      Text = 'TableEdit'
    end
    object ImportButton: TButton
      Left = 248
      Top = 28
      Width = 75
      Height = 21
      Caption = '&Import'
      TabOrder = 2
      OnClick = ImportButtonClick
    end
    object OkButton: TButton
      Left = 168
      Top = 52
      Width = 75
      Height = 21
      Caption = '&OK'
      Enabled = False
      TabOrder = 3
      OnClick = OkButtonClick
    end
    object CancelButton: TButton
      Left = 248
      Top = 52
      Width = 75
      Height = 21
      Caption = '&Cancel'
      TabOrder = 4
      OnClick = CancelButtonClick
    end
    object AllButton: TButton
      Left = 8
      Top = 52
      Width = 75
      Height = 21
      Caption = 'Select &All'
      Enabled = False
      TabOrder = 5
      OnClick = AllButtonClick
    end
    object ClearButton: TButton
      Left = 88
      Top = 52
      Width = 75
      Height = 21
      Caption = 'C&lear'
      Enabled = False
      TabOrder = 6
      OnClick = ClearButtonClick
    end
  end
  object FieldsStringGrid: TStringGrid
    Left = 0
    Top = 101
    Width = 339
    Height = 134
    Align = alClient
    ColCount = 4
    DefaultRowHeight = 20
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goColSizing, goRowSelect]
    TabOrder = 1
    OnDblClick = FieldsStringGridDblClick
    OnKeyPress = FieldsStringGridKeyPress
    OnMouseMove = FieldsStringGridMouseMove
  end
  object Table1: TSQLTable
    Left = 260
    Top = 152
  end
end
