unit SrvLogon;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Mask, JvToolEdit;

type
  TFormLogon = class(TForm)
    LabelUser: TLabel;
    LabelPassword: TLabel;
    LabelServer: TLabel;
    EditUser: TEdit;
    EditPassword: TEdit;
    EditServer: TEdit;
    ButtonOK: TButton;
    ButtonCancel: TButton;
    CheckBoxAutoLogon: TCheckBox;
    DatabaseLabel: TLabel;
    EditDatabase: TJvFilenameEdit;
    FFServerLabel: TLabel;
    cbFFServerMode: TComboBox;
    cbUseFirebirdEmbeded: TCheckBox;
    cbUseTrustedNTConnection: TCheckBox;
    cbFIBCharSet: TComboBox;
    lbFIBCharSet: TLabel;
    procedure FormShow(Sender: TObject);
    procedure cbUseFirebirdEmbededClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure cbUseTrustedNTConnectionClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormLogon: TFormLogon;

implementation

{$R *.dfm}

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSCommon, SrvConst,
  JVCSSrvResources;

resourcestring
  RsProviderName = 'P&rovider :';
  RsDataSource   = '&Datasource:';

procedure TFormLogon.FormCreate(Sender: TObject);
begin
  try
    {$IFDEF UIBSRV}
    lbFIBCharSet.Visible := True;
    lbFIBCharSet.Top := EditDatabase.Top + EditDatabase.Height + 3;
    cbFIBCharSet.Visible := True;
    cbFIBCharSet.Top := lbFIBCharSet.Top;
    cbUseFirebirdEmbeded.Visible := True;
    cbUseFirebirdEmbeded.Top := cbFIBCharSet.Top + cbFIBCharSet.Height + 8;
    {$ENDIF UIBSRV}
    {$IFDEF MSSQLSRV}
    with cbUseTrustedNTConnection do
    begin
      Top := cbUseFirebirdEmbeded.Top;
      Visible := True;
    end;
    cbUseTrustedNTConnectionClick(cbUseTrustedNTConnection);
    {$ENDIF MSSQLSRV}
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure TFormLogon.FormShow(Sender: TObject);
begin
  if EditPassword.Visible then
  begin
    if (EditPassword.Text = '') and (EditUser.Text <> '') then
    begin
      EditPassword.SetFocus;
    end;
  end;

  Caption := Format(JVCSRES_Logon_to_37s, [GetSrvPortFromId(cServerId)]);

  {$IFDEF MYSQLSRV}
  DatabaseLabel.Enabled := True;
  EditDatabase.Enabled := DatabaseLabel.Enabled;
  EditDatabase.Color := clWindow;
  {$ENDIF MYSQLSRV}

  {$IFDEF MSSQLSRV} // (-- LB)
  DatabaseLabel.Enabled := True;
  EditDatabase.Enabled := DatabaseLabel.Enabled;
  EditDatabase.Color := clWindow;
  {$ENDIF MSSQLSRV}

  {$IFDEF UIBSRV} //-- THu
  DatabaseLabel.Enabled := True;
  EditDatabase.Enabled := DatabaseLabel.Enabled;
  EditDatabase.Color := clWindow;
  cbUseFirebirdEmbededClick(cbUseFirebirdEmbeded);
  // No charset was default in FreeVCS and early JVCS 2.40 RC's
  if cbFIBCharSet.Text = '' then
    cbFIBCharSet.ItemIndex := cbFIBCharSet.Items.IndexOf('NONE');
  {$ENDIF UIBSRV}

  {$IFDEF ORACLESRV}
  {$ENDIF ORACLESRV}

  {$IFDEF MSSQLSRV}
  {$ENDIF MSSQLSRV}

  {$IFDEF ADOSRV} // -- PL
  LabelServer.Caption := RsProviderName;
  DatabaseLabel.Caption :=RsDataSource;
  DatabaseLabel.Enabled := True;
  EditDatabase.Enabled := DatabaseLabel.Enabled;
  EditDatabase.Color := clWindow;
  {$ENDIF ADOSRV}
end;

procedure TFormLogon.cbUseFirebirdEmbededClick(Sender: TObject);
begin
  {$IFDEF UIBSRV}
  if cbUseFirebirdEmbeded.Checked then
  begin
    LabelUser.Visible := False;
    EditUser.Visible := False;
    LabelPassword.Visible := False;
    EditPassword.Visible := False;
    LabelServer.Visible := False;
    EditServer.Visible := False;
    EditUser.Text := 'SYSDBA';
  end
  else
  begin
    LabelUser.Visible := True;
    EditUser.Visible := True;
    LabelPassword.Visible := True;
    EditPassword.Visible := True;
    LabelServer.Visible := True;
    EditServer.Visible := True;
  end;
  {$ENDIF UIBSRV}
end;

procedure TFormLogon.cbUseTrustedNTConnectionClick(Sender: TObject);
begin
  {$IFDEF MSSQLSRV}
  //if checked authentication is done over windows user instead of DBMS
  //user management. So we need no user, and no password
  if cbUseTrustedNTConnection.Checked then
  begin
    LabelUser.Visible := False;
    EditUser.Visible := False;
    LabelPassword.Visible := False;
    EditPassword.Visible := False;
  end
  else
  begin
    LabelUser.Visible := True;
    EditUser.Visible := True;
    LabelPassword.Visible := True;
    EditPassword.Visible := True;
  end;
  {$ENDIF MSSQLSRV}
end;
end.

