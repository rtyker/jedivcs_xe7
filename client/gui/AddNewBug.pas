unit AddNewBug;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Forms, Vcl.StdCtrls, Vcl.Buttons, Vcl.Controls,
  JvMemo, Vcl.ExtCtrls, JVCSForms;

type
  TVCSAddBug = class(TJVCSForm)
    gbWorkaround: TGroupBox;
    pnlButtons: TPanel;
    Help: TSpeedButton;
    btnOK: TButton;
    btnCancel: TButton;
    meWorkaround: TJvMemo;
    gbDesription: TGroupBox;
    meDescription: TJvMemo;
    pnlBugHead: TPanel;
    Label1: TLabel;
    edBug: TEdit;
    Label4: TLabel;
    cbLevel: TComboBox;
    cbxStatus: TComboBox;
    Label7: TLabel;
    edKeywords: TEdit;
    Label3: TLabel;
    Label5: TLabel;
    edReported: TEdit;
    procedure btnOKClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edBugChange(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
  public
    { Public declarations }
    BugName,
    BugKeywords,
    BugDescr,
    ReportedBy,
    Workaround: string;
    Severity,
    Status: Integer;
  end;

var
  VCSAddBug: TVCSAddBug;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSProcBase, VCSBase,
  ConfigStorage;

{$R *.dfm}

procedure TVCSAddBug.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := MulDiv(380, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(290, PixelsPerInch, 96);
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);
    BugName := '';
    BugKeywords := '';
    ReportedBy := '';
    Workaround := '';
    Status := 0;
    Severity := 0;
    cbLevel.ItemIndex := 0;
    cbxStatus.ItemIndex := 0;
    edReported.Text := sCurrentUser;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSAddBug.btnOKClick(Sender: TObject);
begin
  BugName := edBug.Text;
  BugKeywords := edKeywords.Text;
  BugDescr := meDescription.Text;
  Severity := cbLevel.ItemIndex;
  ReportedBy := edReported.Text;
  Workaround := meWorkaround.Text;
  Status := cbxStatus.ItemIndex;
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSAddBug.btnCancelClick(Sender: TObject);
begin
  BugName := '';
  BugKeywords := '';
  BugDescr := '';
  ReportedBy := '';
  Workaround := '';
  Status := 0;
  Severity := 0;
  cbLevel.ItemIndex := 0;
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSAddBug.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_Bug_tracking);
  if Key = VK_ESCAPE then
  begin
    btnCancelClick(Self);
    Key := 0;
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSAddBug.edBugChange(Sender: TObject);
begin
  btnOK.Enabled := (edBug.Text <> '');
end;

//------------------------------------------------------------------------------

procedure TVCSAddBug.HelpClick(Sender: TObject);
var
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

procedure TVCSAddBug.FormShow(Sender: TObject);
begin
  jvcsLoadFormPosSize(Self);
end;

procedure TVCSAddBug.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  jvcsSaveFormPosSize(Self);
end;

end.
