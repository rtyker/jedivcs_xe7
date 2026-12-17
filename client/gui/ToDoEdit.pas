unit ToDoEdit;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.Menus, JvSpin, Vcl.Buttons, JvCombobox, JVCSForms,
  JvEdit, JVCSMruList, Vcl.Mask, JvMaskEdit, JvMemo;

type
  TVCSToDoEdit = class(TJVCSForm)
    pnlHead: TPanel;
    pnlButton: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    edDate: TEdit;
    Label4: TLabel;
    btnCancel: TButton;
    btnOK: TButton;
    PopupMenu1: TPopupMenu;
    Clearhistory1: TMenuItem;
    Label5: TLabel;
    dtpTarget: TDateTimePicker;
    spePriority: TJvSpinEdit;
    Label7: TLabel;
    cbxUser: TComboBox;
    cbxProject: TComboBox;
    Label8: TLabel;
    spBtnClrTarget: TSpeedButton;
    cbDone: TCheckBox;
    Help: TSpeedButton;
    btnToday: TSpeedButton;
    rcbxCategory: TJvComboBox;
    gbDescription: TGroupBox;
    meToDo: TJvMemo;
    procedure FormShow(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure spBtnClrTargetClick(Sender: TObject);
    procedure Clearhistory1Click(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure btnTodayClick(Sender: TObject);
  private
    { Private declarations }
    MruListCategory: TJVCSMruList;
  public
    { Public declarations }
    New: Boolean;
    Priority: Integer;
    Target,
    Done: Double;
    Created,
    Project,
    Responsible,
    Category,
    Description: string;
    UserList,
    ProjectList: TStringList;
  end;

var
  VCSToDoEdit: TVCSToDoEdit;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    ToDo, VCSBase,
  VCSProcBase, ConfigStorage, JVCSGUIClientResources;

{$R *.dfm}

procedure TVCSToDoEdit.FormCreate(Sender: TObject);
//thu 03.08.2003
{
var
  DlgTop, DlgLeft, DlgWidth, DlgHeight: integer;
 }
begin
  try
    Constraints.MinHeight := MulDiv(260, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(296, PixelsPerInch, 96);
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);
  //thu 03.08.2003
  { 
    if not jvcsReadWindowPosAndSize(sBaseRegistryKey + crbWindows, 'ToDoEditor',
      DlgTop, DlgLeft, DlgWidth, DlgHeight) then
    begin
      DlgTop := (Screen.Height - Height) div 2;
      DlgLeft := (Screen.Width - Width) div 2;
      DlgWidth := 295;
      DlgHeight := 260;
    end;
    Top := DlgTop;
    Left := DlgLeft;
    Width := DlgWidth;
    Height := DlgHeight;
     }

    UserList := TStringList.Create;
    ProjectList := TStringList.Create;

    MruListCategory := TJVCSMruList.CreateEx(sBaseRegistryKey + crbMRU + '14');
    rcbxCategory.Items.Assign(MruListCategory);

    Screen.Cursors[cPopUpMCursor] := LoadCursor(hInstance, PChar('CURSORRM'));
    rcbxCategory.Cursor := cPopUpMCursor;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSToDoEdit.FormShow(Sender: TObject);
var
  I: Integer;
begin
  //thu 03.08.2003
  jvcsLoadFormPosSize(Self);
  
  for I := 0 to UserList.Count - 1 do
    cbxUser.Items.Add(UserList.Strings[I]);
  for I := 0 to ProjectList.Count - 1 do
    cbxProject.Items.Add(ProjectList.Strings[I]);
  if New then 
  begin
    Caption := JVCSRES_Add_ToDo_item;
    edDate.Text := DateTimeToStr(Now);
    cbxUser.ItemIndex := cbxUser.Items.IndexOf(sCurrentUser);
    cbxProject.ItemIndex := cbxProject.Items.IndexOf(AnsiLowerCase(ExtractFileName(sProjectName)));
    dtpTarget.Date := 0;
  end 
  else 
  begin
    Caption := JVCSRES_Edit_ToDo_item;
    spePriority.Value := Priority;
    cbxUser.ItemIndex := cbxUser.Items.IndexOf(Responsible);
    cbxProject.ItemIndex := cbxProject.Items.IndexOf(Project);
    rcbxCategory.Text := Category;
    edDate.Text := Created;
    dtpTarget.Date := Target;
    cbDone.Checked := (Done > 0) and (Done <= Now);
    meToDo.Text := Description;
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSToDoEdit.btnOKClick(Sender: TObject);
begin
  if cbxProject.Text = '' then 
  begin
    MessageBox(WindowHandle, PChar(Format(JVCSRES_6037s6246_This_value_cannot_be_blank46,
      [JVCSRES_Project])), cMsgBoxCaption,
      MB_OK or MB_ICONWARNING);
    cbxProject.SetFocus;
    Exit;
  end;
  if meToDo.Text = '' then
  begin
    MessageBox(WindowHandle, PChar(Format(JVCSRES_6037s6246_This_value_cannot_be_blank46,
      [JVCSRES_ToDo_text])), cMsgBoxCaption,
      MB_OK or MB_ICONWARNING);
    meToDo.SetFocus;
    Exit;
  end;
  Priority := spePriority.AsInteger;
  Responsible := cbxUser.Text;
  Project := cbxProject.Text;
  Category := rcbxCategory.Text;
  Target := dtpTarget.Date;
  if cbDone.Checked then 
    Done := Now 
  else 
    Done := 0;
  Description := meToDo.Text;
  MruListCategory.AddString(rcbxCategory.Text);
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSToDoEdit.btnCancelClick(Sender: TObject);
begin
  Priority := 0;
  Responsible := '';
  Project := '';
  Category := '';
  Target := 0;
  Done := 0;
  Description := '';
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSToDoEdit.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    btnCancel.Click;
    Key := 0;
  end;
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_ToDo_list);
end;

//------------------------------------------------------------------------------

procedure TVCSToDoEdit.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  //thu 03.08.2003
  { 
  jvcsWriteWindowPosAndSize(sBaseRegistryKey + crbWindows, 'ToDoEditor',
    Top, Left, Width, Height);
   }
  jvcsSaveFormPosSize(Self);
end;

//------------------------------------------------------------------------------

procedure TVCSToDoEdit.FormDestroy(Sender: TObject);
begin
  UserList.Free;
  ProjectList.Free;
  MruListCategory.Free;
end;

//------------------------------------------------------------------------------

procedure TVCSToDoEdit.spBtnClrTargetClick(Sender: TObject);
begin
  dtpTarget.Date := 0;
end;

//------------------------------------------------------------------------------

procedure TVCSToDoEdit.Clearhistory1Click(Sender: TObject);
begin
  if MessageBox(WindowHandle, PChar(JVCSRES_Are_you_sure_you_want_to_remove_all_categories_from_the_history_list63 + #13#10 +
    JVCSRES_40This_will_not_affect_already_created_ToDo_items41 + #13#10 +
    JVCSRES_Warning33_This_process_is_not_reversible46), cMsgBoxCaption,
    MB_YESNOCANCEL or MB_ICONWARNING) <> idYes then 
    Exit;
  {  --hu
  rcbxCategory.ClearMRU;
  rcbxCategory.ClearReg;
   }
end;

//------------------------------------------------------------------------------

procedure TVCSToDoEdit.HelpClick(Sender: TObject);
var 
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

procedure TVCSToDoEdit.btnTodayClick(Sender: TObject);
begin
  dtpTarget.Date := Now;
end;

end.
