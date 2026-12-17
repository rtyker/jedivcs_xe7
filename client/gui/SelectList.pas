unit SelectList;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Buttons, Vcl.Menus, JvTextListBox, JVCSForms;

type
  TVCSSelectList = class(TJVCSForm)
    Panel1: TPanel;
    btnOK: TButton;
    btnCancel: TButton;
    Help: TSpeedButton;
    Panel2: TPanel;
    Label1: TLabel;
    edFind: TEdit;
    exlbItems: TJvTextListBox;
    PopupMenu1: TPopupMenu;
    ColouredRows1: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edFindChange(Sender: TObject);
    procedure exlbItemsClick(Sender: TObject);
    procedure ColouredRows1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure exlbItemsDblClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    DefaultString,
    ResultString: string;
    HelpContextID: Integer;
    MultiSelect: Boolean;
    procedure SetCaption(Value: string);
    procedure AddListItem(Value: string);
  end;

var
  VCSSelectList: TVCSSelectList;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSBase, VCSProcBase,
  ConfigStorage;

{$R *.dfm}

procedure TVCSSelectList.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := MulDiv(200, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(300, PixelsPerInch, 96);
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);

    ColouredRows1.Checked :=
      jvcsReadBool(sBaseRegistryKey + crbWindows, 'SelectList_ColouredRows', True);

    Screen.Cursors[cPopUpMCursor] := LoadCursor(hInstance, PChar('CURSORRM'));
    exlbItems.Cursor := cPopUpMCursor;
    MultiSelect := False;
    ResultString := '';
    DefaultString := '';
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectList.FormShow(Sender: TObject);
var 
  I: Integer;
begin
  exlbItems.MultiSelect := MultiSelect;
  if DefaultString <> '' then 
  begin
    for I := 0 to exlbItems.Items.Count - 1 do 
    begin
      if Pos(LowerCase(DefaultString), exlbItems.Items[I]) > 0 then
      begin
        exlbItems.Selected[I] := True;
        Break;
      end;
    end; // for I := 0 to exlbItems.Items.Count - 1 do begin
  end; // if DefaultString <> '' then begin
end;

//------------------------------------------------------------------------------

procedure TVCSSelectList.SetCaption(Value: string);
begin
  Caption := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectList.AddListItem(Value: string);
begin
  exlbItems.Items.Add(Value);
end;

//------------------------------------------------------------------------------

procedure TVCSSelectList.btnOKClick(Sender: TObject);
var 
  I: Integer;
begin
  if MultiSelect then 
  begin
    ResultString := '';
    for I := 0 to exlbItems.Items.Count - 1 do
      if exlbItems.Selected[I] then
        ResultString := ResultString + exlbItems.Items[I] + ';';
  end 
  else 
  begin
    if exlbItems.ItemIndex <> -1 then
      ResultString := exlbItems.Items[exlbItems.ItemIndex];
  end;
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectList.btnCancelClick(Sender: TObject);
begin
  ResultString := '';
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectList.HelpClick(Sender: TObject);
var
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

//------------------------------------------------------------------------------

procedure TVCSSelectList.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F1 then
    PerformHelpCommand(Application, HelpContextID);
end;

//------------------------------------------------------------------------------

procedure TVCSSelectList.edFindChange(Sender: TObject);
var 
  I: Integer;
begin
  with exlbItems do 
  begin
    for I := 0 to Items.Count - 1 do 
    begin
      if AnsiLowerCase(edFind.Text) =
        AnsiLowerCase(Copy(Items[I], 1, Length(edFind.Text))) then 
      begin
        TopIndex := I;
        Break;
      end;
    end; // for I := 0 to Items.Count - 1 do begin
  end; // with exlbItems do begin
end;

//------------------------------------------------------------------------------

procedure TVCSSelectList.exlbItemsClick(Sender: TObject);
begin
  btnOK.Enabled := (exlbItems.ItemIndex <> -1);
end;

//------------------------------------------------------------------------------

procedure TVCSSelectList.ColouredRows1Click(Sender: TObject);
begin
  ColouredRows1.Checked := not ColouredRows1.Checked;
  jvcsReadBool(sBaseRegistryKey + crbWindows, 'SelectList_ColouredRows',
    ColouredRows1.Checked);
  exlbItems.Repaint;
end;


procedure TVCSSelectList.FormActivate(Sender: TObject);
begin
  jvcsLoadFormPosSize(Self);
end;

procedure TVCSSelectList.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  jvcsSaveFormPosSize(Self);
end;

procedure TVCSSelectList.exlbItemsDblClick(Sender: TObject);
begin
  btnOK.Click;
end;

end.
