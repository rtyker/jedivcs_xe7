unit Password;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, JVCSForms;

type
  TVCSPassword = class(TJVCSForm)
    btnOK: TButton;
    btnCancel: TButton;
    GroupBox1: TGroupBox;
    Label1: TLabel;
    edPW: TEdit;
    Label2: TLabel;
    edVerify: TEdit;
    procedure btnOKClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
    GetPassword: Boolean;
    DlgCaption,
    Password: string;
  end;

var
  VCSPassword: TVCSPassword;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSBase,
  JVCSGUIClientResources;

{$R *.dfm}

procedure TVCSPassword.FormCreate(Sender: TObject);
begin
  try
    Password := '';
    GetPassword := False;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure TVCSPassword.FormActivate(Sender: TObject);
begin
  Caption := DlgCaption;
  if GetPassword then 
  begin
    Label2.Enabled := False;
    edVerify.Enabled := False;
    edVerify.Color := clBtnFace;
  end;
end;

procedure TVCSPassword.btnOKClick(Sender: TObject);
begin
  if GetPassword then
  begin
    Password := edPW.Text;
    ModalResult := mrOk;
  end
  else
  begin
    if edPW.Text <> edVerify.Text then
    begin
      MessageBeep(0);
      MessageBox(WindowHandle, PChar(JVCSRES_Password_does_not_match_confirmation46 + #13#10 +
        JVCSRES_Please_re45enter_the_password46), cMsgBoxCaption,
        MB_OK or MB_ICONWARNING);
      edPW.Text := '';
      edVerify.Text := '';
      edPW.SetFocus;
    end
    else
    begin
      Password := edPW.Text;
      ModalResult := mrOk;
    end;
  end; // else if GetPassword then begin
end;

end.
