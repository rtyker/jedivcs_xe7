unit LOPropIm;

{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$B-}             { Enable partial boolean evaluation   }
{$T-}             { Untyped pointers                    }
{$X+}             { Enable extended syntax              }
{$H+}             { Use long strings                    }
{$J+}             { Allow typed constant to be modified }
{$I ICSDEFS.INC}
    {$WARN SYMBOL_PLATFORM   OFF}
    {$WARN SYMBOL_LIBRARY    OFF}
    {$WARN SYMBOL_DEPRECATED OFF}
{$IFDEF BCB3_UP}
    {$ObjExportAll On}
{$ENDIF}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  Vcl.Grids, Vcl.ExtCtrls, Data.DB, Data.SqlExpr, System.IniFiles;

const
  LOPropImVersion = 103;
  CopyRight : String = ' TRequestParams (c) 1998-2006 F. Piette V1.03 ';

type
  TImportForm = class(TForm)
    Table1: TSQLTable;
    Panel1: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    DatabaseEdit: TEdit;
    TableEdit: TEdit;
    FieldsStringGrid: TStringGrid;
    ImportButton: TButton;
    OkButton: TButton;
    CancelButton: TButton;
    Label3: TLabel;
    AllButton: TButton;
    ClearButton: TButton;
    procedure ImportButtonClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FieldsStringGridDblClick(Sender: TObject);
    procedure FieldsStringGridMouseMove(Sender: TObject;
      Shift: TShiftState; X, Y: Integer);
    procedure OkButtonClick(Sender: TObject);
    procedure CancelButtonClick(Sender: TObject);
{$IFDEF VER150}
    procedure FieldsStringGridKeyPress(Sender: TObject; var Key: AnsiChar);
{$ELSE}
    procedure FieldsStringGridKeyPress(Sender: TObject; var Key: Char);
{$ENDIF}
    procedure ClearButtonClick(Sender: TObject);
    procedure AllButtonClick(Sender: TObject);
  private
    FIniFileName : String;
    FMouseX      : Integer;
    FMouseY      : Integer;
    FCount       : Integer;
    function  GetNames(nIndex : Integer) : String;
    function  GetSizes(nIndex : Integer) : Integer;
    function  GetTypes(nIndex : Integer) : TFieldType;
    procedure SelectRow(ARow : Integer);
  public
    property IniFileName : String                 read  FIniFileName
                                                  write FIniFileName;
    property Count : Integer                      read  FCount;
    property Names[nIndex : Integer] : String     read  GetNames;
    property Sizes[nIndex : Integer] : Integer    read  GetSizes;
    property Types[nIndex : Integer] : TFieldType read  GetTypes;
  end;

var
  ImportForm: TImportForm;

implementation

uses
  MwDatSet, LOProp;

{$R *.DFM}
const
    SectionWindow       = 'WindowImport';
    KeyTop              = 'Top';
    KeyLeft             = 'Left';
    KeyWidth            = 'Width';
    KeyHeight           = 'Height';
    KeyDataBase         = 'DatabaseName';
    KeyTable            = 'TableName';


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.FormShow(Sender: TObject);
var
    IniFile : TIniFile;
begin
    if FIniFileName > '' then begin
        { Get screen position and size from inifile, center by default }
        IniFile := TIniFile.Create(FIniFileName);
        Top     := IniFile.ReadInteger(SectionWindow, KeyTop,
                                       (Screen.Height - Height) div 2);
        Left    := IniFile.ReadInteger(SectionWindow, KeyLeft,
                                       (Screen.Width - Width) div 2);
        Width   := IniFile.ReadInteger(SectionWindow, KeyWidth,  Width);
        Height  := IniFile.ReadInteger(SectionWindow, KeyHeight, Height);
        { Get last edit content }
        DatabaseEdit.Text := IniFile.ReadString(SectionWindow, KeyDatabase, '');
        TableEdit.Text    := IniFile.ReadString(SectionWindow, KeyTable,    '');
        IniFile.Free;
    end
    else begin
        { No inifile specified, center form on screen }
        Top  := (Screen.Height - Height) div 2;
        Left := (Screen.Width - Width) div 2;
    end;
    with FieldsStringGrid do begin
        Cells[1, 0] := 'NAME';
        Cells[2, 0] := 'TYPE';
        Cells[3, 0] := 'SIZE';
    end;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.FormClose(Sender: TObject; var Action: TCloseAction);
var
    IniFile : TIniFile;
begin
    if FIniFileName > '' then begin
        IniFile := TIniFile.Create(FIniFileName);
        IniFile.WriteInteger(SectionWindow, KeyTop,      Top);
        IniFile.WriteInteger(SectionWindow, KeyLeft,     Left);
        IniFile.WriteInteger(SectionWindow, KeyWidth,    Width);
        IniFile.WriteInteger(SectionWindow, KeyHeight,   Height);
        IniFile.WriteString(SectionWindow,  KeyDatabase, DatabaseEdit.Text);
        IniFile.WriteString(SectionWindow,  KeyTable,    TableEdit.Text);
        IniFile.Free;
    end;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.ImportButtonClick(Sender: TObject);
var
    Fld : Integer;
begin
    Table1.SQLConnection := DMMain.SQLConn;
    Table1.TableName    := TableEdit.text;
    Table1.Open;
    OkButton.Enabled    := FALSE;
    FCount              := 0;
    if Table1.FieldCount <= 0 then begin
        FieldsStringGrid.RowCount      := 2;
        FieldsStringGrid.Cells[0, 1] := '';
        FieldsStringGrid.Cells[1, 1] := '';
        FieldsStringGrid.Cells[2, 1] := '';
        FieldsStringGrid.Cells[3, 1] := '';
        Exit;
    end;
    FieldsStringGrid.RowCount := 1 + Table1.FieldCount;
    for Fld := 1 to Table1.FieldCount do begin
        FieldsStringGrid.Cells[0, Fld] := '';
        FieldsStringGrid.Cells[1, Fld] := Table1.FieldDefs.Items[Fld - 1].Name;
        FieldsStringGrid.Cells[2, Fld] := FieldTypeToString(Table1.FieldDefs.Items[Fld - 1].DataType);
        FieldsStringGrid.Cells[3, Fld] := IntToStr(Table1.FieldDefs.Items[Fld - 1].Size);
    end;
    Table1.Close;
    AllButton.Enabled   := TRUE;
    ClearButton.Enabled := TRUE;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.FormResize(Sender: TObject);
begin
    with FieldsStringGrid do begin
        ColWidths[0] := 16;
        ColWidths[2] := 32;
        ColWidths[3] := 48;
        ColWidths[1] := Width - ColWidths[0] - ColWidths[2] - ColWidths[3] - 8;
    end;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.SelectRow(ARow : Integer);
begin
    if FieldsStringGrid.Cells[0, ARow] = 'X' then begin
        FieldsStringGrid.Cells[0, ARow] := '';
        Dec(FCount);
    end
    else begin
        FieldsStringGrid.Cells[0, ARow] := 'X';
        Inc(FCount);
    end;
    OkButton.Enabled := (FCount > 0);
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.FieldsStringGridDblClick(Sender: TObject);
var
    ACol, ARow : LongInt;
begin
    FieldsStringGrid.MouseToCell(FMouseX, FMouseY, ACol, ARow);
    if ARow < 1 then
        Exit;
    SelectRow(ARow);
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.FieldsStringGridKeyPress(
    Sender: TObject;
  {$IFDEF VER150}
    var Key: AnsiChar);
  {$ELSE}
    var Key: Char);
  {$ENDIF}
begin
    if Key <> ' ' then
        Exit;
    SelectRow(FieldsStringGrid.Row);
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.FieldsStringGridMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
    FMouseX := X;
    FMouseY := Y;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
function TImportForm.GetNames(nIndex : Integer) : String;
var
    nRow : Integer;
begin
    if (nIndex < 0) or (nIndex >= FieldsStringGrid.RowCount) then
        raise Exception.Create('GetNames: Invalid index');
        
    nRow := 0;
    while nIndex >= 0 do begin
        inc(nRow);
        if  FieldsStringGrid.Cells[0, nRow] = 'X' then
             Dec(nIndex);
    end;

    Result := FieldsStringGrid.Cells[1, nRow];
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
function TImportForm.GetSizes(nIndex : Integer) : Integer;
begin
    if (nIndex < 0) or (nIndex >= FieldsStringGrid.RowCount) then
        raise Exception.Create('GetSizes: Invalid index');
    Result := StrToInt(FieldsStringGrid.Cells[3, nIndex + 1]);
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
function TImportForm.GetTypes(nIndex : Integer) : TFieldType;
begin
    if (nIndex < 0) or (nIndex >= FieldsStringGrid.RowCount) then
        raise Exception.Create('GetTypes: Invalid index');
    Result := StringToFieldType(FieldsStringGrid.Cells[2, nIndex + 1]);
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.OkButtonClick(Sender: TObject);
begin
    ModalResult := mrOk;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.CancelButtonClick(Sender: TObject);
begin
    ModalResult := mrCancel;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.ClearButtonClick(Sender: TObject);
var
    nRow : Integer;
begin
    FCount := 0;
    for nRow := 1 to FieldsStringGrid.RowCount - 1 do
        FieldsStringGrid.Cells[0, nRow] := '';
    OkButton.Enabled := FALSE;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TImportForm.AllButtonClick(Sender: TObject);
var
    nRow : Integer;
begin
    FCount := 0;
    for nRow := 1 to FieldsStringGrid.RowCount - 1 do begin
        FieldsStringGrid.Cells[0, nRow] := 'X';
        Inc(FCount);
    end;
    OkButton.Enabled := TRUE;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}

end.


