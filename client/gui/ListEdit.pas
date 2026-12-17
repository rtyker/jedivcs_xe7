unit ListEdit;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Buttons, Vcl.ExtCtrls, JvListBox, JVCSForms;

type
  TVCSListEdit = class(TJVCSForm)
    lbStrings: TJvListBox;
    Panel1: TPanel;
    edStrings: TEdit;
    btnReplace: TButton;
    btnAdd: TButton;
    btnOK: TButton;
    btnCancel: TButton;
    btnDelete: TButton;
    spBtnAddPath: TSpeedButton;
    Panel2: TPanel;
    spBtnUp: TSpeedButton;
    spBtnDown: TSpeedButton;
    spBtnCheckBinary: TSpeedButton;
    OpenDialog1: TOpenDialog;
    procedure FormShow(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure lbStringsClick(Sender: TObject);
    procedure edStringsChange(Sender: TObject);
    procedure btnReplaceClick(Sender: TObject);
    procedure btnAddClick(Sender: TObject);
    procedure btnDeleteClick(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure spBtnAddPathClick(Sender: TObject);
    procedure spBtnUpClick(Sender: TObject);
    procedure spBtnDownClick(Sender: TObject);
    procedure spBtnCheckBinaryClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    ListString: string;
    procedure SetHint(Value: string);
    procedure EnablePathButton(Value: Boolean);
    procedure EnableCheckBinaryButton(Value: Boolean);
  end;

var
  VCSListEdit: TVCSListEdit;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    SelectFolder, VCSBase,
  VCSProcBase, ConfigStorage, JVCSGUIClientResources, JVCSClientFunctions;

{$R *.dfm}

procedure TVCSListEdit.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := MulDiv(240, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(305, PixelsPerInch, 96);
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);
    ListString := '';
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.SetHint(Value: string);
begin
  Caption := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.EnablePathButton(Value: Boolean);
begin
  spBtnAddPath.Enabled := Value;
  spBtnAddPath.Visible := spBtnAddPath.Enabled;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.EnableCheckBinaryButton(Value: Boolean);
begin
  spBtnCheckBinary.Enabled := Value;
  spBtnCheckBinary.Visible := spBtnCheckBinary.Enabled;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.FormShow(Sender: TObject);
var 
  Marker: Integer;
begin
  if (Length(ListString) > 0) and
    (ListString[Length(ListString)] <> ';') then
    ListString := ListString + ';';
  while Pos(string(';'), string(ListString)) <> 0 do
  begin
    Marker := Pos(string(';'), string(ListString));
    lbStrings.Items.Add(Copy(ListString, 1, Marker - 1));
    Delete(ListString, 1, Marker);
  end; // while Pos(string(';'), string(Entrys)) <> 0 do begin
  if lbStrings.Items.Count > 0 then
    lbStrings.ItemIndex := 0;
  lbStringsClick(Self);
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.lbStringsClick(Sender: TObject);
begin
  if lbStrings.ItemIndex <> -1 then
    edStrings.Text := lbStrings.Items[lbStrings.ItemIndex];
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.edStringsChange(Sender: TObject);
begin
  btnReplace.Enabled := edStrings.Text <> '';
  btnAdd.Enabled := btnReplace.Enabled;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.btnReplaceClick(Sender: TObject);
begin
  if lbStrings.ItemIndex = -1 then 
    Exit;
  if spBtnAddPath.Enabled then
    lbStrings.Items[lbStrings.ItemIndex] := SetBackSlash(edStrings.Text)
  else
    lbStrings.Items[lbStrings.ItemIndex] := edStrings.Text;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.btnAddClick(Sender: TObject);
begin
  if spBtnAddPath.Enabled then
  begin
    if lbStrings.Items.IndexOf(SetBackSlash(edStrings.Text)) > -1 then
      Exit;
    lbStrings.Items.Add(SetBackSlash(edStrings.Text))
  end 
  else 
  begin
    if lbStrings.Items.IndexOf(edStrings.Text) > -1 then
      Exit;
    lbStrings.Items.Add(edStrings.Text);
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.btnDeleteClick(Sender: TObject);
begin
  lbStrings.Items.Delete(lbStrings.ItemIndex);
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.btnOKClick(Sender: TObject);
var 
  I: Integer;
begin
  ListString := '';
  for I := 0 to lbStrings.Items.Count - 1 do
    ListString := ListString + lbStrings.Items[I] + ';';
  ModalResult := mrOk;
  //  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.btnCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
  //  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.spBtnAddPathClick(Sender: TObject);
var
  NewDir: string;
begin
  VCSSelectFolder := TVCSSelectFolder.Create(Application);
  try
    VCSSelectFolder.SetStatusText(JVCSRES_38Add_as_new_search_path58);
    VCSSelectFolder.EnableRecursive(False);
    VCSSelectFolder.HelpContextID := IDH_Used_Units;
    VCSSelectFolder.EnableNewFolder(False);
    VCSSelectFolder.SetInitialDir(GetCurrentDir);
    VCSSelectFolder.ShowModal;
    if VCSSelectFolder.Selection <> '' then 
    begin
      NewDir := SetBackSlash(AnsiLowerCase(VCSSelectFolder.Selection));
      edStrings.Text := NewDir;
    end; // if VCSSelectFolder.Selection <> '' then begin
  finally
    VCSSelectFolder.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.spBtnUpClick(Sender: TObject);
var 
  CurrentItem: string;
  CurrentIndex: Integer;
begin
  if lbStrings.ItemIndex < 1 then 
    Exit;
  CurrentIndex := lbStrings.ItemIndex;
  CurrentItem := lbStrings.Items[CurrentIndex];
  lbStrings.Items.Delete(CurrentIndex);
  lbStrings.Items.Insert(CurrentIndex - 1, CurrentItem);
  lbStrings.ItemIndex := CurrentIndex - 1;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.spBtnDownClick(Sender: TObject);
var 
  CurrentItem: string;
  CurrentIndex: Integer;
begin
  if (lbStrings.ItemIndex = -1) or
    (lbStrings.ItemIndex >= (lbStrings.Items.Count - 1)) then 
    Exit;
  CurrentIndex := lbStrings.ItemIndex;
  CurrentItem := lbStrings.Items[CurrentIndex];
  lbStrings.Items.Delete(CurrentIndex);
  lbStrings.Items.Insert(CurrentIndex + 1, CurrentItem);
  lbStrings.ItemIndex := CurrentIndex + 1;
end;

//------------------------------------------------------------------------------

procedure TVCSListEdit.spBtnCheckBinaryClick(Sender: TObject);
var 
  CurrExt: string;
begin
  CurrExt := ExtractFileExt(edStrings.Text);
  if CurrExt <> '' then
    OpenDialog1.Filter := Format(JVCSRES_37s45files_404237s411244237s124All_files_4042464241124424642,
      [CurrExt, CurrExt, CurrExt])
  else
    OpenDialog1.Filter := JVCSRES_All_files_4042464241124424642;
  if OpenDialog1.Execute then
  begin
    if IsBinaryFile(OpenDialog1.FileName) then
      MessageBox(WindowHandle, PChar(Format('<%s>' + #13#10 +
        JVCSRES_37s_a_binary_file_type46_You_37s_use_files_of_this_type_with_JEDIVCSDiff46exe46,
       [OpenDialog1.FileName, JVCSRES_is, JVCSRES_cannot])), cMsgBoxCaption, MB_OK or MB_ICONWARNING)
    else
      MessageBox(WindowHandle, PChar(Format('<%s>' + #13#10 +
        JVCSRES_37s_a_binary_file_type46_You_37s_use_files_of_this_type_with_JEDIVCSDiff46exe46,
        [OpenDialog1.FileName, JVCSRES_is_not, JVCSRES_can])), cMsgBoxCaption, MB_OK or MB_ICONINFORMATION);
  end;
end;

end.
