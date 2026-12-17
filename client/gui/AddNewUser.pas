unit AddNewUser;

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
  TVCSAddUser = class(TJVCSForm)
    pnlButton: TPanel;
    gbDescription: TGroupBox;
    pnlHead: TPanel;
    Help: TSpeedButton;
    btnOK: TButton;
    btnCancel: TButton;
    meDescription: TMemo;
    Label1: TLabel;
    edUser: TEdit;
    cbLevel: TComboBox;
    Label4: TLabel;
    edPW: TEdit;
    Label3: TLabel;
    Label5: TLabel;
    edPW2: TEdit;
    Label6: TLabel;
    edIP: TEdit;
    spBtnEditIP: TSpeedButton;
    procedure btnOKClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edUserChange(Sender: TObject);
    procedure spBtnEditIPClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    UserName,
    UserPW,
    UserIP, 
    UserDescr: string;
    UserLevel: Integer;
  end;

var
  VCSAddUser: TVCSAddUser;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSProcBase, VCSBase,
  EditIP, ConfigStorage, JvJVCLUtils, JVCSGUIClientResources;

{$R *.dfm}

procedure TVCSAddUser.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := MulDiv(261, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(274, PixelsPerInch, 96);
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);
    UserName := '';
    UserPW := '';
    UserIP := '';
    UserDescr := '';
    UserLevel := 1;
    edIP.Text := '0';
    cbLevel.ItemIndex := 0;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSAddUser.btnOKClick(Sender: TObject);
begin
  if Length(edUser.Text) < 2 then
  begin
    MsgWarn ( WindowHandle
            , JVCSRES_User_names_must_be_at_least_2_characters46 + #13+#10 +
              JVCSRES_Please_enter_a_valid_user_name46
            , cMsgBoxCaption
            );
    edUser.SetFocus;
    edUser.SelectAll;
    Exit;
  end;
  if Length(edPW.Text) < 5 then
  begin
    MsgWarn ( WindowHandle
            , JVCSRES_Passwords_must_be_at_least_5_characters46 + #13+#10+
              JVCSRES_Please_re45enter_the_password46
            , cMsgBoxCaption
            );
    edPW.Text := '';
    edPW2.Text := '';
    edPW.SetFocus;
    Exit;
  end;
  if edPW.Text <> edPW2.Text then
  begin
    MsgWarn ( WindowHandle
            , JVCSRES_Password_does_not_match_confirmation46 +#13+#10+
              JVCSRES_Please_re45enter_the_password46
            , cMsgBoxCaption
            );
    edPW.Text := '';
    edPW2.Text := '';
    edPW.SetFocus;
    Exit;
  end;
  UserName := edUser.Text;
  UserPW := edPW.Text;
  UserIP := edIP.Text;
  UserDescr := meDescription.Text;
  UserLevel := cbLevel.ItemIndex;
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSAddUser.btnCancelClick(Sender: TObject);
begin
  UserName := '';
  UserPW := '';
  UserIP := '';
  UserDescr := '';
  UserLevel := 1;
  cbLevel.ItemIndex := 0;
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSAddUser.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_VC_Administrator);
  if Key = VK_ESCAPE then 
  begin
    btnCancelClick(Self);
    Key := 0;
  end;    
end;

procedure TVCSAddUser.edUserChange(Sender: TObject);
begin
  btnOK.Enabled := (edUser.Text <> '') and
    (edPW.Text <> '') and
    (edPW2.Text <> '');
end;

//------------------------------------------------------------------------------

procedure TVCSAddUser.spBtnEditIPClick(Sender: TObject);
begin
  VCSEditIP := TVCSEditIP.Create(Application);
  try
    VCSEditIP.Left := Left + 40;
    VCSEditIP.Top := Top + 40;
    VCSEditIP.IPAddress := edIP.Text;
    if VCSEditIP.ShowModal = mrOk then
      edIP.Text := VCSEditIP.IPAddress;
  finally
    VCSEditIP.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSAddUser.HelpClick(Sender: TObject);
var 
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

procedure TVCSAddUser.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  jvcsSaveFormPosSize(Self);
end;

procedure TVCSAddUser.FormShow(Sender: TObject);
begin
  jvcsLoadFormPosSize(Self);
end;

end.
