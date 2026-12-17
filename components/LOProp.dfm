object LayoutEditForm: TLayoutEditForm
  Left = 220
  Top = 363
  Width = 418
  Height = 300
  Caption = 'Field Layout Editor'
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
  object LayoutStringGrid: TStringGrid
    Left = 0
    Top = 0
    Width = 345
    Height = 266
    Align = alClient
    ColCount = 4
    DefaultRowHeight = 20
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goColSizing, goEditing, goTabs, goAlwaysShowEditor]
    TabOrder = 0
    OnClick = LayoutStringGridClick
    OnExit = LayoutStringGridExit
    OnKeyDown = LayoutStringGridKeyDown
    OnKeyPress = LayoutStringGridKeyPress
    OnKeyUp = LayoutStringGridKeyUp
    OnMouseUp = LayoutStringGridMouseUp
  end
  object TPanel
    Left = 345
    Top = 0
    Width = 65
    Height = 266
    Align = alRight
    TabOrder = 1
    object Label1: TLabel
      Left = 12
      Top = 84
      Width = 32
      Height = 13
      Caption = 'Label1'
    end
    object Label2: TLabel
      Left = 16
      Top = 108
      Width = 32
      Height = 13
      Caption = 'Label2'
    end
    object DelBitBtn: TBitBtn
      Left = 37
      Top = 8
      Width = 20
      Height = 21
      TabOrder = 0
      OnClick = DelBitBtnClick
      Glyph.Data = {
        C6000000424DC60000000000000076000000280000000A0000000A0000000100
        0400000000005000000000000000000000001000000000000000000000000000
        80000080000000808000800000008000800080800000C0C0C000808080000000
        FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFF00
        0000FFFFFFFFFF000000FFFFFFFFFF000000FFFFFFFFFF000000F00000000F00
        0000F00000000F000000FFFFFFFFFF000000FFFFFFFFFF000000FFFFFFFFFF00
        0000FFFFFFFFFF000000}
    end
    object AddBitBtn: TBitBtn
      Left = 37
      Top = 36
      Width = 20
      Height = 21
      TabOrder = 1
      OnClick = AddBitBtnClick
      Glyph.Data = {
        C6000000424DC60000000000000076000000280000000A0000000A0000000100
        0400000000005000000000000000000000001000000000000000000000000000
        80000080000000808000800000008000800080800000C0C0C000808080000000
        FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFF00
        0000FFFF00FFFF000000FFFF00FFFF000000FFFF00FFFF000000F00000000F00
        0000F00000000F000000FFFF00FFFF000000FFFF00FFFF000000FFFF00FFFF00
        0000FFFFFFFFFF000000}
    end
    object OkPanel: TPanel
      Left = 1
      Top = 173
      Width = 63
      Height = 92
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 2
      object OkButton: TButton
        Left = 8
        Top = 68
        Width = 49
        Height = 21
        Caption = '&Ok'
        TabOrder = 0
        OnClick = OkButtonClick
      end
      object CancelButton: TButton
        Left = 8
        Top = 40
        Width = 49
        Height = 21
        Caption = '&Cancel'
        TabOrder = 1
        OnClick = CancelButtonClick
      end
      object ImportButton: TButton
        Left = 8
        Top = 12
        Width = 49
        Height = 21
        Caption = '&Import'
        TabOrder = 2
        OnClick = ImportButtonClick
      end
    end
    object UpBitBtn: TBitBtn
      Left = 9
      Top = 8
      Width = 20
      Height = 21
      TabOrder = 3
      OnClick = UpBitBtnClick
      Glyph.Data = {
        C6000000424DC60000000000000076000000280000000A0000000A0000000100
        0400000000005000000000000000000000001000000000000000000000000000
        80000080000000808000800000008000800080800000C0C0C000808080000000
        FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFF0FFFF00
        0000FFFFF0FFFF000000FFFFF0FFFF000000FFFFF0FFFF000000FFFFF0FFFF00
        0000F00FF0FF00000000FF00F0F00F000000FFF00000FF000000FFFF000FFF00
        0000FFFFF0FFFF000000}
    end
    object DownBitBtn: TBitBtn
      Left = 9
      Top = 36
      Width = 20
      Height = 21
      TabOrder = 4
      OnClick = DownBitBtnClick
      Glyph.Data = {
        C6000000424DC60000000000000076000000280000000A0000000A0000000100
        0400000000005000000000000000000000001000000000000000000000000000
        80000080000000808000800000008000800080800000C0C0C000808080000000
        FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFF0FFFF00
        0000FFFF000FFF000000FFF00000FF000000FF00F0F00F000000F00FF0FF0000
        0000F0FFF0FFF0000000FFFFF0FFFF000000FFFFF0FFFF000000FFFFF0FFFF00
        0000FFFFF0FFFF000000}
    end
  end
  object PopupMenu1: TPopupMenu
    Left = 92
    Top = 84
    object PopupChar: TMenuItem
      Caption = '&Char'
      OnClick = PopupCharClick
    end
    object PopupInteger: TMenuItem
      Caption = '&Integer'
      OnClick = PopupIntegerClick
    end
    object PopupFloat: TMenuItem
      Caption = '&Float'
      OnClick = PopupFloatClick
    end
    object PopupBoolean: TMenuItem
      Caption = '&Boolean'
      OnClick = PopupBooleanClick
    end
    object Date1: TMenuItem
      Caption = '&Date'
      OnClick = Date1Click
    end
    object Time1: TMenuItem
      Caption = '&Time'
      OnClick = Time1Click
    end
    object PopupDatetime: TMenuItem
      Caption = 'D&atetime'
      OnClick = PopupDatetimeClick
    end
    object Currency1: TMenuItem
      Caption = 'C&urrency'
      OnClick = Currency1Click
    end
    object Memo1: TMenuItem
      Caption = '&Memo'
      OnClick = Memo1Click
    end
  end
end
