unit AddNewLabel;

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
  TVCSAddLabel = class(TJVCSForm)
    pnlButton: TPanel;
    Help: TSpeedButton;
    btnOK: TButton;
    btnCancel: TButton;
    gbDescription: TGroupBox;
    meDescription: TMemo;
    pnlHead: TPanel;
    Label1: TLabel;
    edLabel: TEdit;
    procedure btnOKClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edLabelChange(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    LabelName,
    LabelDescr: string;
  end;

var
  VCSAddLabel: TVCSAddLabel;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSBase, VCSProcBase,
  ConfigStorage;

{$R *.dfm}

procedure TVCSAddLabel.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := MulDiv(220, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(270, PixelsPerInch, 96);
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);
    LabelName := '';
    LabelDescr := '';
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure TVCSAddLabel.btnOKClick(Sender: TObject);
begin
  LabelName := edLabel.Text;
  LabelDescr := meDescription.Text;
  Close;
end;

procedure TVCSAddLabel.btnCancelClick(Sender: TObject);
begin
  LabelName := '';
  LabelDescr := '';
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSAddLabel.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_Keywords);
  if Key = VK_ESCAPE then
  begin
    btnCancelClick(Self);
    Key := 0;
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSAddLabel.edLabelChange(Sender: TObject);
begin
  btnOK.Enabled := edLabel.Text <> '';
end;

//------------------------------------------------------------------------------

procedure TVCSAddLabel.HelpClick(Sender: TObject);
var 
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

procedure TVCSAddLabel.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  jvcsSaveFormPosSize(Self);
end;

procedure TVCSAddLabel.FormShow(Sender: TObject);
begin
  //thu 03.08.2003
  jvcsLoadFormPosSize(Self);
end;

end.
