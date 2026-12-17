unit ChangeUserPW;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Buttons, JvEdit, JVCSForms;

type
  TVCSChangeUserPW = class(TJVCSForm)
    Label1 : TLabel;
    btnOK : TButton;
    btnCancel : TButton;
    Label3 : TLabel;
    Label5 : TLabel;
    lblUser : TLabel;
    Help : TSpeedButton;
    pwedOldPW : TJvEdit;
    pwedPW : TJvEdit;
    pwedPW2 : TJvEdit;
    procedure btnOKClick(Sender : TObject);
    procedure FormCreate(Sender : TObject);
    procedure btnCancelClick(Sender : TObject);
    procedure FormShow(Sender : TObject);
    procedure edOldPWChange(Sender : TObject);
    procedure HelpClick(Sender : TObject);
    procedure FormKeyDown(Sender : TObject; var Key : word;
      Shift : TShiftState);
  private
    { Private declarations }
  public
    { Public declarations }
    OldPassword,
    NewPassword,
    User : string;
  end;

var
  VCSChangeUserPW : TVCSChangeUserPW;

implementation

uses
  VCSProcBase, VCSBase, ConfigStorage, JvJVCLUtils,
  JVCSGUIClientResources  {$IFDEF LANGUAGE}, JvGnugettext  {$ENDIF LANGUAGE};

{$R *.DFM}


procedure TVCSChangeUserPW.FormCreate(Sender : TObject);
begin
  try
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', true);
    OldPassword := '';
    NewPassword := '';
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(self);
    {$ENDIF LANGUAGE}
  end;
end;
(******************************************************************************

 ******************************************************************************)

procedure TVCSChangeUserPW.FormShow(Sender : TObject);
begin
  lblUser.Caption := Format(JVCSRES_User58_37s, [User]);
end;
(******************************************************************************

 ******************************************************************************)

procedure TVCSChangeUserPW.btnOKClick(Sender : TObject);
begin
  if Length(pwedPW.Text) < 5 then
  begin
    MsgWarn ( WindowHandle
            , JVCSRES_Passwords_must_be_at_least_5_characters46 +#13+#10+
              JVCSRES_Please_re45enter_the_password46
            , cMsgBoxCaption
            );
    pwedPW.Text := '';
    pwedPW2.Text := '';
    pwedPW.SetFocus;
    Exit;
  end;
  if pwedPW.Text <> pwedPW2.Text then
  begin
    MsgWarn ( WindowHandle
            , JVCSRES_Password_does_not_match_confirmation46
            , cMsgBoxCaption
            );
    pwedPW.Text := '';
    pwedPW2.Text := '';
    pwedPW.SetFocus;
    Exit;
  end;
  OldPassword := pwedOldPW.Text;
  NewPassword := pwedPW.Text;
  Close;
end;
(******************************************************************************

 ******************************************************************************)

procedure TVCSChangeUserPW.btnCancelClick(Sender : TObject);
begin
  OldPassword := '';
  NewPassword := '';
  Close;
end;
(******************************************************************************

 ******************************************************************************)

procedure TVCSChangeUserPW.edOldPWChange(Sender : TObject);
begin
  btnOK.Enabled := (pwedOldPW.Text <> '') and
    (pwedPW.Text <> '') and (pwedPW2.Text <> '');
end;
(******************************************************************************

 ******************************************************************************)

procedure TVCSChangeUserPW.HelpClick(Sender : TObject);
var 
  HelpKey : word;
begin
  HelpKey := vk_F1;
  FormKeyDown(self, HelpKey, []);
end;
(******************************************************************************

 ******************************************************************************)

procedure TVCSChangeUserPW.FormKeyDown(Sender : TObject; var Key : word;
  Shift : TShiftState);
begin
  if Key = vk_F1 then
    PerformHelpCommand(Application, IDH_VC_Administrator);
end;

end.
