unit AddNewFamily;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Forms, Vcl.StdCtrls, Vcl.Buttons, Vcl.Controls,
  Vcl.ExtCtrls, JVCSForms;

type
  TVCSAddFamily = class(TJVCSForm)
    pnlButton: TPanel;
    Help: TSpeedButton;
    btnOK: TButton;
    btnCancel: TButton;
    gbDescription: TGroupBox;
    meDescription: TMemo;
    pnlHead: TPanel;
    Label1: TLabel;
    edFamily: TEdit;
    edParent: TEdit;
    Label3: TLabel;
    Label4: TLabel;
    edChild: TEdit;
    spBtnEditChild: TSpeedButton;
    procedure btnOKClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edFamilyChange(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure spBtnEditChildClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
  public
    { Public declarations }
    FamilyName,
    FamilyParent,
    FamilyChilds,
    FamilyDescr: string;
  end;

var
  VCSAddFamily: TVCSAddFamily;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSProcBase, VCSBase,
  ListEdit, ConfigStorage, JvJVCLUtils, JVCSGUIClientResources;

{$R *.dfm}

procedure TVCSAddFamily.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := MulDiv(210, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(360, PixelsPerInch, 96);
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);
    FamilyName := '';
    FamilyParent := '';
    FamilyChilds := '';
    FamilyDescr := '';
    // since jvcs 240 (db version 241) parentext is now 20 char
    if nServerVersion < 240 then
      edParent.MaxLength := 10
    else
      edParent.MaxLength := 20;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure TVCSAddFamily.btnOKClick(Sender: TObject);
var
  ParseStr, CurrentExt: string;

  procedure InvValue(EditField: TEdit);
  begin
    BeepIfSet;
    MsgOk ( Handle
          , JVCSRES_The_value_you_have_entered_is_invalid46 +#13+#10+
            JVCSRES_Required58_One_leading_dot44_different_child_extensions_seperated_with_semicolons46 +#13+#10+
            JVCSRES_Wildcards_not_allowed46 +#13+#10+
            JVCSRES_Select_the_dialog39s_help_button_for_more_information46
          , cMsgBoxCaption
          , MB_ICONWARNING
          );
    EditField.SetFocus;
    EditField.SelectAll;
  end;

  function CheckChars(Value: string): Boolean;
  var
    I: Integer;
  begin
    Result := True;
    for I := 1 to Length(Value) do
    begin
      if not (Value[I] in ['a'..'z', 'A'..'Z', '0'..'9', '-', '_']) then
      begin
        Result := False;
        Exit;
      end;
    end;
  end;
  
begin
  FamilyName := edFamily.Text;

  FamilyParent := edParent.Text;
  if (Length(FamilyParent) > 1) and
    (FamilyParent[Length(FamilyParent)] = ';') then
    Delete(FamilyParent, Length(FamilyParent), 1);
  edParent.Text := FamilyParent;

  FamilyChilds := edChild.Text;
  if (Length(FamilyChilds) > 1) and
    (FamilyChilds[Length(FamilyChilds)] = ';') then
    Delete(FamilyChilds, Length(FamilyChilds), 1);
  edChild.Text := FamilyChilds;

  // Name
  ParseStr := FamilyName;
  if ParseStr = '' then 
  begin
    InvValue(edFamily);
    Exit;
  end;
  // Parent
  ParseStr := FamilyParent;
  if ParseStr = '' then 
  begin
    InvValue(edParent);
    Exit;
  end;
  if ParseStr[1] <> '.' then 
  begin
    InvValue(edParent);
    Exit;
  end;
  Delete(ParseStr, 1, 1);
  if not CheckChars(ParseStr) then 
  begin
    InvValue(edParent);
    Exit;
  end;
  // Childs
  ParseStr := FamilyChilds;
  if ParseStr = '' then 
  begin
    InvValue(edChild);
    Exit;
  end;
  ParseStr := ParseStr + ';';
  while (Pos(string(';'), string(ParseStr)) > 0) and (Length(ParseStr) > 1) do 
  begin
    CurrentExt := Copy(ParseStr, 1, Pos(string(';'), string(ParseStr)) - 1);
    if CurrentExt[1] <> '.' then 
    begin
      InvValue(edChild);
      Exit;
    end;
    Delete(CurrentExt, 1, 1);
    if not CheckChars(CurrentExt) then 
    begin
      InvValue(edChild);
      Exit;
    end;
    Delete(ParseStr, 1, Pos(string(';'), string(ParseStr)));
  end; // while Pos(string(';'), string(ParseStr)) > 0 do begin


  FamilyDescr := meDescription.Text;
  Close;
end;


procedure TVCSAddFamily.btnCancelClick(Sender: TObject);
begin
  FamilyName := '';
  FamilyParent := '';
  FamilyChilds := '';
  FamilyDescr := '';
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSAddFamily.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then 
  begin
    btnCancel.Click;
    Key := 0;
  end;    
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_File_families);
end;

//------------------------------------------------------------------------------

procedure TVCSAddFamily.edFamilyChange(Sender: TObject);
begin
  btnOK.Enabled := (edFamily.Text <> '') and
    (edParent.Text <> '') and
    (edChild.Text <> '');
end;

//------------------------------------------------------------------------------

procedure TVCSAddFamily.HelpClick(Sender: TObject);
var 
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

//------------------------------------------------------------------------------

procedure TVCSAddFamily.spBtnEditChildClick(Sender: TObject);
var 
  DlgResult: Integer;
  EditString: string;
begin
  EditString := edChild.Text;
  VCSListEdit := TVCSListEdit.Create(Application);
  try
    VCSListEdit.Left := Left + 40;
    VCSListEdit.Top := Top + 40;
    VCSListEdit.SetHint(JVCSRES_Child_extensions);
    VCSListEdit.EnablePathButton(False);
    VCSListEdit.ListString := EditString;
    DlgResult := VCSListEdit.ShowModal;
    EditString := VCSListEdit.ListString;
  finally
    VCSListEdit.Free;
  end;
  if DlgResult = mrOk then
    edChild.Text := EditString;
end;

procedure TVCSAddFamily.FormShow(Sender: TObject);
begin
  jvcsLoadFormPosSize(Self);
end;

procedure TVCSAddFamily.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  jvcsSaveFormPosSize(Self);
end;

end.
