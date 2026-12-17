unit AbDlgPwd;

{$R *.dfm}

{ Modified by F. Libaud }
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I AbDefine.inc}

{$I AbDefine.inc}

interface

uses
  System.SysUtils, Winapi.Windows, Libc, QGraphics, QForms, QControls, QStdCtrls, QButtons,
  QExtCtrls, System.Classes;

type
  TPassWordDlg = class(TForm)
    OKBtn: TButton;
    CancelBtn: TButton;
    Bevel1: TBevel;
    Edit1: TEdit;
{$IFDEF MSWINDOWS}
    Edit2: TEdit;
{$ENDIF}
    Label1: TLabel;
{$IFDEF MSWINDOWS}
    Label2: TLabel;
{$ENDIF}
    procedure Edit1Change(Sender: TObject);
    procedure Edit2Change(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  PassWordDlg: TPassWordDlg;

implementation

uses
  AbResString;

procedure TPassWordDlg.Edit1Change(Sender: TObject);
begin
{$IFDEF MSWINDOWS}
  Edit2.Text := '';
  OKBtn.Enabled := ( CompareStr( Edit1.Text, Edit2.Text ) = 0);
{$ELSE}
  OKBtn.Enabled := true;
{$ENDIF}
end;

procedure TPassWordDlg.Edit2Change(Sender: TObject);
begin
{$IFDEF MSWINDOWS}
  OKBtn.Enabled := ( CompareStr( Edit1.Text, Edit2.Text ) = 0);
{$ELSE}
  OKBtn.Enabled := true;
{$ENDIF}
end;

procedure TPassWordDlg.FormActivate(Sender: TObject);
begin
{$IFDEF MSWINDOWS}
  OKBtn.Enabled := ( CompareStr( Edit1.Text, Edit2.Text ) = 0);
{$ELSE}
  OKBtn.Enabled := true;
{$ENDIF}
end;

procedure TPassWordDlg.FormCreate(Sender: TObject);
begin
  Caption := AbEnterPasswordS;
  OKBtn.Caption := AbOKS;
  CancelBtn.Caption := AbCancelS;
  Label1.Caption := AbPasswordS;
{$IFDEF MSWINDOWS}
  Label2.Caption := AbVerifyS;
{$ENDIF}
end;

end.
