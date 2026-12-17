unit AddNewCompareTool;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Forms, Vcl.Dialogs, Vcl.Buttons, Vcl.StdCtrls,
  Vcl.Controls, Vcl.Mask, JvToolEdit, JVCSForms;

type
  TVCSAddCompareTool = class(TJVCSForm)
    Label2: TLabel;
    Label6: TLabel;
    edPath: TJvFilenameEdit;
    Label1: TLabel;
    edName: TEdit;
    edParam: TEdit;
    btnCancel: TButton;
    btnOK: TButton;
    Help: TSpeedButton;
    procedure edNameChange(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    ToolName,
    ToolPath,
    ToolParam: string;
  end;

var
  VCSAddCompareTool: TVCSAddCompareTool;

implementation

{$R *.dfm}

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSBase, VCSProcBase,
  ConfigStorage, JvJVCLUtils, JVCSGUIClientResources;

procedure TVCSAddCompareTool.FormShow(Sender: TObject);
begin
  edName.Text := ToolName;
  edPath.Text := ToolPath;
  edParam.Text := ToolParam;
end;

procedure TVCSAddCompareTool.btnOKClick(Sender: TObject);
begin
  ToolName := edName.Text;
  ToolPath := edPath.Text;
  ToolParam := edParam.Text;
  Close;
end;

procedure TVCSAddCompareTool.btnCancelClick(Sender: TObject);
begin
  ToolName := '';
  ToolPath := '';
  ToolParam := '';
  Close;
end;

procedure TVCSAddCompareTool.edNameChange(Sender: TObject);
begin
  btnOK.Enabled := (edName.Text <> '') and
    (edPath.Text <> '') and
    (edParam.Text <> '');
end;

procedure TVCSAddCompareTool.HelpClick(Sender: TObject);
begin
  PerformHelpCommand(Application, IDH_External_compare);
end;

procedure TVCSAddCompareTool.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_External_compare);
end;

procedure TVCSAddCompareTool.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := Height;
    Constraints.MaxHeight := Height;
    Constraints.MinWidth := Width;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

end.
