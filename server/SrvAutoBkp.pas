unit SrvAutoBkp;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls;

type
  TSrvAutoBackup = class(TForm)
    dtpBkpTime: TDateTimePicker;
    cbAutoBkpActive: TCheckBox;
    Label1: TLabel;
    btnOK: TButton;
    btnCancel: TButton;
    procedure FormShow(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    BackupActive: Boolean;
    BackupTime: TDateTime;
    {$IFDEF MYSQLSRV}
    BackupPath: string;
    {$ENDIF MYSQLSRV}
  end;

var
  SrvAutoBackup: TSrvAutoBackup;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    SrvConst,
  JVCSSrvResources;

{$R *.dfm}

{$IFDEF MYSQLSRV}
const
  cAddHeight = 60;
var
  LblArchPath: TLabel;
  EdtArchPath: TEdit;
{$ENDIF MYSQLSRV}

//------------------------------------------------------------------------------

procedure TSrvAutoBackup.FormShow(Sender: TObject);
begin
  cbAutoBkpActive.Checked := BackupActive;
  dtpBkpTime.Time := BackupTime;
  {$IFDEF MYSQLSRV}
// as we have the possibility to run the appserver on a different machine from
// the one running MySQL we can't assume the archive directory is on the local
// machine. Selectdirectory won't work, prompt for path here.
  if not Assigned(LblArchPath) then
  begin
    Height := Height + cAddHeight;
    LblArchPath := TLabel.Create(Self);
    LblArchPath.Parent := SrvAutoBackup;
    LblArchPath.Top := btnOK.Top;
    LblArchPath.Left := 8;
    LblArchPath.WordWrap := True;
    LblArchPath.Width := Width - 16;
    LblArchPath.Caption := JVCSRES_Archive_path_40path_needs_to_exist_on_the_Database_Server334158;
    btnOK.Top := btnOK.Top + cAddHeight;
    btnCancel.Top := btnCancel.Top + cAddHeight;
    EdtArchPath := TEdit.Create(Self);
    EdtArchPath.Parent := SrvAutoBackup;
    EdtArchPath.Top := btnOK.Top - 30;
    EdtArchPath.Left := 8;
    EdtArchPath.Width := Width - 16;
    EdtArchPath.Text := BackupPath;
  end;
  {$ENDIF MYSQLSRV}
end;

//------------------------------------------------------------------------------

procedure TSrvAutoBackup.btnOKClick(Sender: TObject);
begin
  BackupActive := cbAutoBkpActive.Checked;
  BackupTime := dtpBkpTime.Time - Int(dtpBkpTime.Time);
  {$IFDEF MYSQLSRV}
  BackupPath := EdtArchPath.Text;
  {$ENDIF MYSQLSRV}
  if BackupActive and (BackupTime = 0) then
  begin
    MessageBox(WindowHandle, PChar(JVCSRES_You_cannot_set_the_backup_time_to_00580046 +
      #10#13 + JVCSRES_Select_any_time_different_from_005800_40005801_to_2358594146),
      PChar(c_DlgCaption), MB_OK or MB_ICONWARNING);
    Exit;
  end;
  ModalResult := mrOK;
end;

procedure TSrvAutoBackup.FormCreate(Sender: TObject);
begin
  try
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

end.
