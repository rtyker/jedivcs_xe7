unit JVCSSelectBranchDialog;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, JVCSBranchTreeViewFrame, JVCSGUIClientResources;

type
  TBranchSelectMode = (bsmOpen, bsmRemove);

  TJVCSSelectBranchForm = class(TForm)
    vtBranchFrame: TJVCSBranchTreeViewFrm;
    Panel1: TPanel;
    btnOK: TButton;
    btnCancel: TButton;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
    FMode: TBranchSelectMode;
    function GetSelectedBranchID: Integer;
    procedure HandleFocusChange(ASender: TObject);
    procedure SetMode(const Value: TBranchSelectMode);
    function GetSelectedBranchName: string;
  public
    { Public declarations }
    property Mode: TBranchSelectMode read FMode write SetMode;
    property SelectedBranchID: Integer read GetSelectedBranchID;
    property SelectedBranchName: string read GetSelectedBranchName;
  end;

var
  JVCSSelectBranchForm: TJVCSSelectBranchForm;

function SelectBranch(AMode: TBranchSelectMode; var ABranchName: string): Integer;

implementation

{$R *.dfm}

function SelectBranch(AMode: TBranchSelectMode; var ABranchName: string): Integer;
begin
  Result := -1;
  with TJVCSSelectBranchForm.Create(Application) do
  try
    Mode := AMode;
    if ShowModal = mrOk then
    begin
      Result := SelectedBranchID;
      ABranchName := SelectedBranchName;
    end;
  finally
    Free;
  end;
end;

function TJVCSSelectBranchForm.GetSelectedBranchID: Integer;
begin
  Result := vtBranchFrame.SelectedBranchID;
end;

function TJVCSSelectBranchForm.GetSelectedBranchName: string;
begin
  Result := vtBranchFrame.SelectedBranchName;
end;

procedure TJVCSSelectBranchForm.HandleFocusChange(ASender: TObject);
begin
  if FMode = bsmOpen then
    btnOK.Enabled := SelectedBranchID > 0
  else
  if FMode = bsmRemove then
    btnOK.Enabled := vtBranchFrame.SelectedBranchIsRemovable;
end;

procedure TJVCSSelectBranchForm.SetMode(const Value: TBranchSelectMode);
begin
  FMode := Value;
  if FMode = bsmOpen then
    Caption := JVCSRES_Select_a_Branch_40Open41
  else
  if FMode = bsmRemove then
    Caption := JVCSRES_Select_a_Branch_40Remove41;  
end;

procedure TJVCSSelectBranchForm.FormCreate(Sender: TObject);
begin
  Constraints.MinHeight := MulDiv(240, PixelsPerInch, 96);
  Constraints.MinWidth := MulDiv(330, PixelsPerInch, 96);
  FMode := bsmOpen;
  vtBranchFrame.Init;
  vtBranchFrame.OnSelection := HandleFocusChange;
end;

end.
