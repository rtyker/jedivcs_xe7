object RequestParamsEditForm: TRequestParamsEditForm
  Left = 194
  Top = 305
  Width = 418
  Height = 300
  Caption = 'Request Parameters Editor'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = True
  OnClose = FormClose
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object ParamsStringGrid: TStringGrid
    Left = 0
    Top = 0
    Width = 345
    Height = 266
    Align = alClient
    ColCount = 2
    DefaultRowHeight = 20
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goColSizing, goEditing, goTabs, goAlwaysShowEditor]
    TabOrder = 0
    OnClick = ParamsStringGridClick
    OnKeyDown = ParamsStringGridKeyDown
    OnKeyPress = ParamsStringGridKeyPress
    OnKeyUp = ParamsStringGridKeyUp
  end
  object TPanel
    Left = 345
    Top = 0
    Width = 65
    Height = 266
    Align = alRight
    TabOrder = 1
    object OkPanel: TPanel
      Left = 1
      Top = 207
      Width = 63
      Height = 58
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 2
      object OkButton: TButton
        Left = 8
        Top = 32
        Width = 49
        Height = 21
        Caption = '&OK'
        TabOrder = 0
        OnClick = OkButtonClick
      end
      object CancelButton: TButton
        Left = 8
        Top = 4
        Width = 49
        Height = 21
        Caption = '&Cancel'
        TabOrder = 1
        OnClick = CancelButtonClick
      end
    end
    object RowGroupBox: TGroupBox
      Left = 4
      Top = 4
      Width = 57
      Height = 73
      Caption = '&Row'
      TabOrder = 0
      object RowDownBitBtn: TBitBtn
        Left = 5
        Top = 44
        Width = 20
        Height = 21
        TabOrder = 1
        OnClick = RowDownBitBtnClick
        Glyph.Data = {
          C6000000424DC60000000000000076000000280000000A0000000A0000000100
          0400000000005000000000000000000000001000000000000000000000000000
          80000080000000808000800000008000800080800000C0C0C000808080000000
          FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFF0FFFF00
          0000FFFF000FFF000000FFF00000FF000000FF00F0F00F000000F00FF0FF0000
          0000F0FFF0FFF0000000FFFFF0FFFF000000FFFFF0FFFF000000FFFFF0FFFF00
          0000FFFFF0FFFF000000}
      end
      object RowUpBitBtn: TBitBtn
        Left = 5
        Top = 16
        Width = 20
        Height = 21
        TabOrder = 0
        OnClick = RowUpBitBtnClick
        Glyph.Data = {
          C6000000424DC60000000000000076000000280000000A0000000A0000000100
          0400000000005000000000000000000000001000000000000000000000000000
          80000080000000808000800000008000800080800000C0C0C000808080000000
          FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFF0FFFF00
          0000FFFFF0FFFF000000FFFFF0FFFF000000FFFFF0FFFF000000FFFFF0FFFF00
          0000F00FF0FF00000000FF00F0F00F000000FFF00000FF000000FFFF000FFF00
          0000FFFFF0FFFF000000}
      end
      object RowDelBitBtn: TBitBtn
        Left = 33
        Top = 16
        Width = 20
        Height = 21
        TabOrder = 2
        OnClick = RowDelBitBtnClick
        Glyph.Data = {
          C6000000424DC60000000000000076000000280000000A0000000A0000000100
          0400000000005000000000000000000000001000000000000000000000000000
          80000080000000808000800000008000800080800000C0C0C000808080000000
          FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFF00
          0000FFFFFFFFFF000000FFFFFFFFFF000000FFFFFFFFFF000000F00000000F00
          0000F00000000F000000FFFFFFFFFF000000FFFFFFFFFF000000FFFFFFFFFF00
          0000FFFFFFFFFF000000}
      end
      object RowAddBitBtn: TBitBtn
        Left = 33
        Top = 44
        Width = 20
        Height = 21
        TabOrder = 3
        OnClick = RowAddBitBtnClick
        Glyph.Data = {
          C6000000424DC60000000000000076000000280000000A0000000A0000000100
          0400000000005000000000000000000000001000000000000000000000000000
          80000080000000808000800000008000800080800000C0C0C000808080000000
          FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFF00
          0000FFFF00FFFF000000FFFF00FFFF000000FFFF00FFFF000000F00000000F00
          0000F00000000F000000FFFF00FFFF000000FFFF00FFFF000000FFFF00FFFF00
          0000FFFFFFFFFF000000}
      end
    end
    object ColGroupBox: TGroupBox
      Left = 4
      Top = 80
      Width = 57
      Height = 73
      Caption = '&Column'
      TabOrder = 1
      object ColAddBitBtn: TBitBtn
        Left = 5
        Top = 44
        Width = 20
        Height = 21
        TabOrder = 2
        OnClick = ColAddBitBtnClick
        Glyph.Data = {
          C6000000424DC60000000000000076000000280000000A0000000A0000000100
          0400000000005000000000000000000000001000000000000000000000000000
          80000080000000808000800000008000800080800000C0C0C000808080000000
          FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFF00
          0000FFFF00FFFF000000FFFF00FFFF000000FFFF00FFFF000000F00000000F00
          0000F00000000F000000FFFF00FFFF000000FFFF00FFFF000000FFFF00FFFF00
          0000FFFFFFFFFF000000}
      end
      object ColDelBitBtn: TBitBtn
        Left = 33
        Top = 44
        Width = 20
        Height = 21
        TabOrder = 3
        OnClick = ColDelBitBtnClick
        Glyph.Data = {
          C6000000424DC60000000000000076000000280000000A0000000A0000000100
          0400000000005000000000000000000000001000000000000000000000000000
          80000080000000808000800000008000800080800000C0C0C000808080000000
          FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFF00
          0000FFFFFFFFFF000000FFFFFFFFFF000000FFFFFFFFFF000000F00000000F00
          0000F00000000F000000FFFFFFFFFF000000FFFFFFFFFF000000FFFFFFFFFF00
          0000FFFFFFFFFF000000}
      end
      object ColRightBitBtn: TBitBtn
        Left = 33
        Top = 16
        Width = 20
        Height = 21
        TabOrder = 1
        OnClick = ColRightBitBtnClick
        Glyph.Data = {
          C6000000424DC60000000000000076000000280000000A0000000A0000000100
          0400000000005000000000000000000000001000000000000000000000000000
          80000080000000808000800000008000800080800000C0C0C000808080000000
          FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFF00FFFF00
          0000FFFFF00FFF000000FFFFFF00FF000000FFFFFFF00F000000000000000000
          00000000000000000000FFFFFFF00F000000FFFFFF00FF000000FFFFF00FFF00
          0000FFFF00FFFF000000}
      end
      object ColLeftBitBtn: TBitBtn
        Left = 5
        Top = 16
        Width = 20
        Height = 21
        TabOrder = 0
        OnClick = ColLeftBitBtnClick
        Glyph.Data = {
          C6000000424DC60000000000000076000000280000000A0000000A0000000100
          0400000000005000000000000000000000001000000000000000000000000000
          80000080000000808000800000008000800080800000C0C0C000808080000000
          FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFF00FFFF00
          0000FFF00FFFFF000000FF00FFFFFF000000F00FFFFFFF000000000000000000
          00000000000000000000F00FFFFFFF000000FF00FFFFFF000000FFF00FFFFF00
          0000FFFF00FFFF000000}
      end
    end
  end
  object MWBuffer: TMWBuffer
    DataBufferSize = 256
    HeaderSize = 0
    AutoExpand = 256
    Left = 48
    Top = 96
  end
end
