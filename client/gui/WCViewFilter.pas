unit WCViewFilter;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.Buttons, JvCombobox, JVCSMruList, JVCSForms;

type
  TVCSWCViewFilter = class(TJVCSForm)
    PageControl1: TPageControl;
    SheetWC: TTabSheet;
    SheetStatus: TTabSheet;
    btnClose: TButton;
    btnApply: TButton;
    Label1: TLabel;
    btnClear: TButton;
    Label3: TLabel;
    cbBugFilter: TComboBox;
    rbUseCustom: TRadioButton;
    rbUseDefined: TRadioButton;
    cbxFileFilters: TComboBox;
    spBtnSetFilter: TSpeedButton;
    Label2: TLabel;
    rcbxWildcards: TJvComboBox;
    procedure btnApplyClick(Sender: TObject);
    procedure btnCloseClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnClearClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormDestroy(Sender: TObject);
    procedure cbxFileFiltersChange(Sender: TObject);
    procedure spBtnSetFilterClick(Sender: TObject);
    procedure rbUseCustomClick(Sender: TObject);
  private
    { Private declarations }
    Filters: TStringList;
    MruListWildcards: TJVCSMruList;
    procedure GetFileFilters;
  public
    { Public declarations }
    WildCards: string;
    BugSeverity: Integer;
  end;

var
  VCSWCViewFilter: TVCSWCViewFilter;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSBase, VCSProcBase,
  JVCSClientConsts, Options, ConfigStorage, JVCSGUIClientResources;

{$R *.dfm}

procedure TVCSWCViewFilter.FormCreate(Sender: TObject);
begin
  try
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);

    WildCards := '';
    MruListWildcards := TJVCSMruList.CreateEx(sBaseRegistryKey + crbMRU + '12');
    rcbxWildcards.Items.Assign(MruListWildcards);

    PageControl1.ActivePage := SheetWC;
    Filters := TStringList.Create;
    GetFileFilters;
    rbUseCustomClick(Self);
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSWCViewFilter.FormActivate(Sender: TObject);
begin
  rcbxWildcards.SetFocus;
  if WildCards <> '' then
  begin
    if rcbxWildcards.Items.IndexOf(WildCards) <> -1 then
      rcbxWildcards.ItemIndex := rcbxWildcards.Items.IndexOf(WildCards);
  end;
  if BugSeverity > -1 then
    cbBugFilter.ItemIndex := BugSeverity + 1
  else
    cbBugFilter.ItemIndex := 0;
end;

//------------------------------------------------------------------------------

procedure TVCSWCViewFilter.FormDestroy(Sender: TObject);
begin
  Filters.Free;
  MruListWildcards.Free;
end;

//------------------------------------------------------------------------------

procedure TVCSWCViewFilter.btnApplyClick(Sender: TObject);
begin
  if rbUseCustom.Checked then
  begin
    WildCards := AnsiLowerCase(rcbxWildcards.Text);
    {  --hu
    rcbxWildcards.AddMRUString(rcbxWildcards.Text);
    rcbxWildcards.MRUSaveToReg;
     }
    MruListWildcards.AddString(rcbxWildcards.Text);
  end
  else
    WildCards := Filters.Values[cbxFileFilters.Text];

  if cbBugFilter.ItemIndex > 0 then
    BugSeverity := cbBugFilter.ItemIndex - 1
  else
    BugSeverity := -1;
  ModalResult := mrOk;
end;

//------------------------------------------------------------------------------

procedure TVCSWCViewFilter.btnCloseClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

//------------------------------------------------------------------------------

procedure TVCSWCViewFilter.btnClearClick(Sender: TObject);
begin
  WildCards := '';
  BugSeverity := -1;
  ModalResult := mrOk;
end;

//------------------------------------------------------------------------------

procedure TVCSWCViewFilter.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_Wildcard_view_filter);
  if Key = VK_ESCAPE then
  begin
    btnClose.Click;
    Key := 0;
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSWCViewFilter.GetFileFilters;
var
  Filter1, Filter2, CustomFilter, CurrentFilterName: string;
  I: Integer;
begin
  Filters.Clear;
  cbxFileFilters.Items.Clear;

  Filter1 :=
    jvcsReadString(sBaseRegistryKey + crbFilters, 'Delphi files', dfDelphiMod);
  Filter2 :=
    jvcsReadString(sBaseRegistryKey + crbFilters, 'AddProjectFiles', dfAddMod);

  CurrentFilterName := Format(JVCSRES_37s_source_files_4037s41, [sIDEName, Filter1]);
  cbxFileFilters.Items.Add(CurrentFilterName);
  Filters.Add(CurrentFilterName + '=' + Filter1);
  CurrentFilterName := Format(JVCSRES_Other_source_files_4037s41, [Filter2]); 
  cbxFileFilters.Items.Add(CurrentFilterName);
  Filters.Add(CurrentFilterName + '=' + Filter2);
  I := 0;
  repeat
    Inc(I);
    CustomFilter :=
      jvcsReadString(sBaseRegistryKey + crbFilters + '\Custom',
      'Custom' + IntToStr(I), '');
    if (CustomFilter <> '') then
    begin
      CurrentFilterName := Copy(CustomFilter, 1, Pos(string('|'), string(CustomFilter)) - 1);
      System.Delete(CustomFilter, 1, Pos(string('|'), string(CustomFilter)));
      cbxFileFilters.Items.Add(CurrentFilterName + ' (' + CustomFilter + ')');
      Filters.Add(CurrentFilterName + ' (' + CustomFilter + ')=' + CustomFilter);
    end;
  until (CustomFilter = '');
  cbxFileFilters.ItemIndex := 0;
  cbxFileFilters.Hint := cbxFileFilters.Text;
end;

//------------------------------------------------------------------------------

procedure TVCSWCViewFilter.cbxFileFiltersChange(Sender: TObject);
begin
  cbxFileFilters.Hint := cbxFileFilters.Text;
end;

//------------------------------------------------------------------------------

procedure TVCSWCViewFilter.spBtnSetFilterClick(Sender: TObject);
begin
  VCSOptions := TVCSOptions.Create(Application);
  try
    VCSOptions.DefaultSheet := cspFilter;
    VCSOptions.ShowModal;
  finally
    VCSOptions.Free;
  end;
  GetFileFilters;
end;

//------------------------------------------------------------------------------

procedure TVCSWCViewFilter.rbUseCustomClick(Sender: TObject);
begin
  rcbxWildcards.Enabled := rbUseCustom.Checked;
  cbxFileFilters.Enabled := not rcbxWildcards.Enabled;
  spBtnSetFilter.Enabled := not rcbxWildcards.Enabled;
end;

end.
