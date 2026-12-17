unit AddNewGroup;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Forms, Vcl.StdCtrls, Vcl.Controls, JvMemo,
  Vcl.Buttons, Vcl.ExtCtrls, JVCSForms;

type
  TVCSAddNewGroup = class(TJVCSForm)
    pnlButton: TPanel;
    Help: TSpeedButton;
    btnOK: TButton;
    btnCancel: TButton;
    gbDEscription: TGroupBox;
    meDescription: TJvMemo;
    pnlHead: TPanel;
    lblParent: TLabel;
    edParent: TEdit;
    Label1: TLabel;
    edName: TEdit;
    procedure FormCreate(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure edNameChange(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
  public
    { Public declarations }
    NewName,
    NewDescription: string;
    procedure SetupInfo(const DlgCaption, DlgLabel, DlgEdit: string);
    procedure SetupValues(const CurrentName, CurrentDescription: string);
  end;

var
  VCSAddNewGroup: TVCSAddNewGroup;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSProcBase, VCSBase,
  ConfigStorage;

{$R *.dfm}

procedure TVCSAddNewGroup.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := MulDiv(227, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(264, PixelsPerInch, 96);
    NewName := '';
    NewDescription := '';
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure TVCSAddNewGroup.SetupInfo(const DlgCaption, DlgLabel, DlgEdit: string);
begin
  Caption := DlgCaption;
  lblParent.Caption := DlgLabel;
  edParent.Text := DlgEdit;
end;

procedure TVCSAddNewGroup.SetupValues(const CurrentName,
  CurrentDescription: string);
begin
  edName.Text := CurrentName;
  meDescription.Text := CurrentDescription;
  edName.SelectAll;
end;

procedure TVCSAddNewGroup.btnOKClick(Sender: TObject);
begin
  NewName := edName.Text;
  NewDescription := meDescription.Text;
  Close;
end;

procedure TVCSAddNewGroup.btnCancelClick(Sender: TObject);
begin
  NewName := '';
  NewDescription := '';
  Close;
end;

procedure TVCSAddNewGroup.edNameChange(Sender: TObject);
begin
  btnOK.Enabled := (edName.Text <> '');
end;

procedure TVCSAddNewGroup.HelpClick(Sender: TObject);
var
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

procedure TVCSAddNewGroup.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_Project_Administration);
  if Key = VK_ESCAPE then
  begin
    btnCancelClick(Self);
    Key := 0;
  end;
end;

procedure TVCSAddNewGroup.FormShow(Sender: TObject);
begin
  jvcsLoadFormPosSize(Self);
end;

procedure TVCSAddNewGroup.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  jvcsSaveFormPosSize(Self);
end;

end.
