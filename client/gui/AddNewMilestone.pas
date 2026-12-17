unit AddNewMilestone;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Forms, Vcl.StdCtrls, Vcl.Buttons, Vcl.Controls,
  Vcl.ExtCtrls, JvMemo, JVCSForms;

type
  TVCSAddMilestone = class(TJVCSForm)
    pnlButton: TPanel;
    Help: TSpeedButton;
    btnOK: TButton;
    btnCancel: TButton;
    gbDescription: TGroupBox;
    pnlHead: TPanel;
    meDescription: TJvMemo;
    Label1: TLabel;
    edMilestone: TEdit;
    procedure btnOKClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edMilestoneChange(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
  public
    { Public declarations }
    MilestoneName,
    MilestoneDescr: string;
  end;

var
  VCSAddMilestone: TVCSAddMilestone;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSProcBase, VCSBase,
  ConfigStorage, JvJVCLUtils, JVCSGUIClientResources;

{$R *.dfm}

procedure TVCSAddMilestone.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := MulDiv(220, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(270, PixelsPerInch, 96);
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);
    MilestoneName := '';
    MilestoneDescr := '';
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSAddMilestone.btnOKClick(Sender: TObject);
begin
  MilestoneName := edMilestone.Text;
  MilestoneDescr := meDescription.Text;
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSAddMilestone.btnCancelClick(Sender: TObject);
begin
  MilestoneName := '';
  MilestoneDescr := '';
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSAddMilestone.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    btnCancel.Click;
    Key := 0;
  end;
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_Milestones);
end;

//------------------------------------------------------------------------------

procedure TVCSAddMilestone.edMilestoneChange(Sender: TObject);
begin
  btnOK.Enabled := edMilestone.Text <> '';
end;

//------------------------------------------------------------------------------

procedure TVCSAddMilestone.HelpClick(Sender: TObject);
var 
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

procedure TVCSAddMilestone.FormShow(Sender: TObject);
begin
  jvcsLoadFormPosSize(Self);
end;

procedure TVCSAddMilestone.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  jvcsSaveFormPosSize(Self);
end;

end.
