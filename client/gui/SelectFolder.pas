unit SelectFolder;

// Added by F. Libaud
// Folder tree rewritten on TVirtualStringTree (Virtual-TreeView 7.6.x) for Delphi XE7 / Windows.

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, VirtualTrees, Vcl.ExtCtrls, Vcl.Menus,
  Vcl.Buttons, JvCombobox, JvSearchFiles, JVCSMruList, JVCSForms;

type
  // Each folder node keeps its own name in a heap-allocated string;
  // the node data slot stores a pointer to it.
  PFolderName = ^string;

  TVCSSelectFolder = class(TJVCSForm)
    Panel1: TPanel;
    Panel2: TPanel;
    lblStatus: TLabel;
    btnOK: TButton;
    btnCancel: TButton;
    btnNew: TButton;
    PopupMenu1: TPopupMenu;
    Newfolder1: TMenuItem;
    Rename1: TMenuItem;
    N1: TMenuItem;
    Mapnetworkdir1: TMenuItem;
    Help: TSpeedButton;
    DisconnectNetworkDrive1: TMenuItem;
    Panel3: TPanel;
    SystemTree: TVirtualStringTree;
    PanelRecursive: TPanel;
    cbRecursive: TCheckBox;
    cbExclude: TCheckBox;
    edExclude: TEdit;
    cbxFilters: TComboBox;
    spBtnSetFilter: TSpeedButton;
    spBtnExclude: TSpeedButton;
    cbProjectFolders: TCheckBox;
    Label1: TLabel;
    rcbxRecent: TJvComboBox;
    procedure FormCreate(Sender: TObject);
    procedure btnNewClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure Rename1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Mapnetworkdir1Click(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure DisconnectNetworkDrive1Click(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure rcbxRecentChange(Sender: TObject);
    procedure spBtnSetFilterClick(Sender: TObject);
    procedure cbxFiltersChange(Sender: TObject);
    procedure spBtnExcludeClick(Sender: TObject);
    procedure cbExcludeClick(Sender: TObject);
    procedure cbProjectFoldersClick(Sender: TObject);
  private
    { Private declarations }
    Asked,
    RecursiveSelect: Boolean;
    RecursiveSize: Integer;
    Filters: TStringList;
    CurrentFilter: string;
    MruListRecent: TJVCSMruList;
    FDrives: TStringList;
    { this is the notification function for the directory scan }
    function LogFiles(const Path: string; const SRec: TSearchRec): Boolean;
    procedure GetFileFilters;
    // folder tree support
    procedure LoadRoots;
    function NodeName(Node: PVirtualNode): string;
    function NodePath(Node: PVirtualNode): string;
    function ListSubDirs(const APath: string): TStringList;
    function GetTreeSelection: string;
    procedure SetTreeSelection(const APath: string);
    function AddNewFolder(Parent: PVirtualNode; const NewName: string): Boolean;
    procedure SystemTreeInitNode(Sender: TBaseVirtualTree; ParentNode, Node: PVirtualNode;
      var InitialStates: TVirtualNodeInitStates);
    procedure SystemTreeInitChildren(Sender: TBaseVirtualTree; Node: PVirtualNode;
      var ChildCount: Cardinal);
    procedure SystemTreeFreeNode(Sender: TBaseVirtualTree; Node: PVirtualNode);
    procedure SystemTreeGetText(Sender: TBaseVirtualTree; Node: PVirtualNode;
      Column: TColumnIndex; TextType: TVSTTextType; var CellText: string);
    procedure SystemTreeNewText(Sender: TBaseVirtualTree; Node: PVirtualNode;
      Column: TColumnIndex; NewText: string);
    procedure SystemTreeChange(Sender: TBaseVirtualTree; Node: PVirtualNode);
  public
    { Public declarations }
    Selection: string;
    HelpContextID: Integer;
    RecursiveList,
    PJFiles: TStringList;
    procedure SetDlgCaption(Value: string);
    procedure SetInitialDir(Value: string);
    procedure SetStatusText(Value: string);
    procedure EnableNewFolder(Value: Boolean);
    procedure EnableRenameFolder(Value: Boolean);
    procedure EnableRecursive(Value: Boolean);
  end;

var
  VCSSelectFolder: TVCSSelectFolder;

implementation

uses
      {$IFDEF LANGUAGE}    JvGnugettext,
  {$ENDIF LANGUAGE}    VCSProcBase, VCSBase, JVCSClientConsts, Options, ListEdit,
  DirWatch, RekScan, JVCSDialogs, ConfigStorage, JVCSGUIClientResources,
  JVCSClientFunctions;

{$R *.dfm}

procedure TVCSSelectFolder.FormCreate(Sender: TObject);
var
  DlgWidth,
  DlgHeight: Integer;
begin
  try
    Constraints.MinHeight := MulDiv(300, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(300, PixelsPerInch, 96);
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);

    if not jvcsReadWindowSize(sBaseRegistryKey + crbWindows, 'SelectFolder',
      DlgWidth, DlgHeight) then
    begin
      DlgWidth := MulDiv(300, PixelsPerInch, 96);
      DlgHeight := MulDiv(300, PixelsPerInch, 96);
    end;
    Width := DlgWidth;
    Height := DlgHeight;

    cbExclude.Checked :=
      jvcsReadBool(sBaseRegistryKey + crbWindows, 'SelectFolder_Exclude', False);
    edExclude.Enabled := cbExclude.Checked;
    spBtnExclude.Enabled := cbExclude.Checked;

    edExclude.Text :=
      jvcsReadString(sBaseRegistryKey + crbFilters, 'Exclude files', dfFolderExclude);

    // folder tree setup
    FDrives := TStringList.Create;
    SystemTree.NodeDataSize := SizeOf(Pointer);
    SystemTree.OnInitNode := SystemTreeInitNode;
    SystemTree.OnInitChildren := SystemTreeInitChildren;
    SystemTree.OnFreeNode := SystemTreeFreeNode;
    SystemTree.OnGetText := SystemTreeGetText;
    SystemTree.OnNewText := SystemTreeNewText;
    SystemTree.OnChange := SystemTreeChange;
    SystemTree.Header.Options := [];
    SystemTree.TreeOptions.SelectionOptions := [toRightClickSelect];
    SystemTree.TreeOptions.MiscOptions := [toEditable];
    LoadRoots;

    Selection := '';
    lblStatus.Caption := '';
    btnNew.Visible := True;
    Newfolder1.Enabled := True;
    Screen.Cursor := crHourGlass;
    RecursiveList := TStringList.Create;
    PJFiles := TStringList.Create;
    Filters := TStringList.Create;
    GetFileFilters;

    MruListRecent := TJVCSMruList.CreateEx(sBaseRegistryKey + crbMRU + '23');
    rcbxRecent.Items.Assign(MruListRecent);
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.FormShow(Sender: TObject);
begin
  Screen.Cursor := crDefault;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.SetDlgCaption(Value: string);
begin
  Caption := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.SetInitialDir(Value: string);
var
  ActDir: string;
begin
  if not DirectoryExists(Value) then
  begin
    GetDir(0, ActDir);
    SetTreeSelection(ActDir);
  end
  else
    SetTreeSelection(Value);
  rcbxRecent.Text := AnsiLowerCase(GetTreeSelection);
  btnOK.Enabled := (rcbxRecent.Text <> '');
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.SetStatusText(Value: string);
begin
  lblStatus.Caption := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.EnableNewFolder(Value: Boolean);
begin
  btnNew.Visible := Value;
  Newfolder1.Enabled := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.EnableRenameFolder(Value: Boolean);
begin
  if not Value then
    EnableNewFolder(False);
  if Value then
    SystemTree.TreeOptions.MiscOptions := SystemTree.TreeOptions.MiscOptions + [toEditable]
  else
    SystemTree.TreeOptions.MiscOptions := SystemTree.TreeOptions.MiscOptions - [toEditable];
  Rename1.Enabled := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.btnNewClick(Sender: TObject);
var
  NewFolder: string;
begin
  if GetTreeSelection = '' then
    Exit;
  NewFolder := JVCSRES_New_Folder;
  if not InputQuery(JVCSRES_Create_new_folder, Format(JVCSRES_Root58_37s, [
    AnsiLowerCase(CutPathStr(GetTreeSelection, 35))]), NewFolder) then
    Exit;
  SystemTree.SetFocus;
  if not AddNewFolder(SystemTree.FocusedNode, NewFolder) then
  begin
    BeepIfSet;
    MessageBox(WindowHandle, PChar(Format(JVCSRES_JEDI_VCS_cannot_create_the_directory + #13#10 +
      '<%s>.' + #13#10 +
      JVCSRES_Perhaps_there_is_already_a_folder_with_this_name_or_you + #13#10 +
      JVCSRES_do_not_have_the_requested_rights_for_this46, [NewFolder])),
      cMsgBoxCaption, MB_OK or MB_ICONWARNING);
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.btnCancelClick(Sender: TObject);
begin
  Selection := '';
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.btnOKClick(Sender: TObject);
var
  DlgMsg, RecSearch: string;
  I, SRes: Integer;
  SRec: TSearchRec;
  SearchPaths: TStringList;

  procedure ShowSearchResult;
  var
    K: Integer;
    ShowResult: Integer;
  begin
    if RecursiveList.Count > 0 then
    begin
      VCSDirWatch := TVCSDirWatch.Create(Application);
      try
        for K := 0 to PJFiles.Count - 1 do
          VCSDirWatch.OldFiles.Add(PJFiles[K]);
        for K := 0 to RecursiveList.Count - 1 do
          VCSDirWatch.NewFiles.Add(RecursiveList[K]);
        ShowResult := VCSDirWatch.ShowModal;
        RecursiveList.Clear;
        if ShowResult = mrOk then
          for K := 0 to VCSDirWatch.NewFiles.Count - 1 do
            RecursiveList.Add(VCSDirWatch.NewFiles[K]);
      finally
        VCSDirWatch.Free;
      end;

      if RecursiveList.Count > 0 then
      begin
        if cbRecursive.Checked then
          RecSearch := JVCSRES_91recursive93
        else
          RecSearch := '';
        if cbProjectFolders.Checked then
          DlgMsg := Format(JVCSRES_Searching_in_6037s62_37s, [JVCSRES_Project_folders, ''])
        else
          DlgMsg := Format(JVCSRES_Searching_in_6037s62_37s, [AnsiLowerCase(rcbxRecent.Text), RecSearch]);
        DlgMsg := DlgMsg + #13#10 + Format(JVCSRES_Your_search_criteria_6037s62_will_include_37d_files46 + #13#10 +
          JVCSRES_Are_you_sure_you_want_to_add_all_files_at_once63, [CurrentFilter, RecursiveList.Count]);

        if RecursiveList.Count > 50 then
        begin
          DlgMsg := DlgMsg + #10#13 +
            JVCSRES_Remember_that_this_may_take_some_time_and_cannot_be_canceld33;
        end;
        UseRegistry := True;
        DontShowMsgText := JVCSRES_38Don39t_show_this_message_again46;
        case DSAIdentsMessageDlg(DlgMsg
          , mtConfirmation
          , [mbYes, mbNo, mbCancel]
          , 0
          , sBaseRegistryKey + crbMRU + 'Dlgs'
          , 'AddByFolder'
          , idYes
          ) of
          id_Yes:
            begin
              Selection := 'OK';
              Close;
            end;
          id_No:
            Exit;
          id_Cancel:
            begin
              Selection := '';
              Close;
            end;
        end; // case MessageBox....
      end; // if RecursiveList.Count > 0 then begin
    end // if RecursiveList.Count > 0 then begin
    else
    begin
      if cbProjectFolders.Checked then
        DlgMsg := Format(JVCSRES_Searching_in_6037s62_37s, [JVCSRES_Project_folders, ''])
      else
        DlgMsg := Format(JVCSRES_Searching_in_6037s62_37s, [AnsiLowerCase(rcbxRecent.Text), RecSearch]);
      DlgMsg := DlgMsg + #13#10 + Format(JVCSRES_There_were_no_37s_located_that_match_the_search_criteria46,
        [JVCSRES_files]);
      MessageBox(Handle, PChar(DlgMsg), cMsgBoxCaption, MB_OK or MB_ICONINFORMATION);
      Exit;
    end;
  end;
begin
  if cbProjectFolders.Checked then
  begin
    RecursiveList.Clear;
    RecursiveSize := 0;
    Screen.Cursor := crHourGlass;
    SearchPaths := TStringList.Create;
    try
      SearchPaths.Sorted := True;
      SearchPaths.Duplicates := dupIgnore;
      for I := 0 to PJFiles.Count - 1 do
        SearchPaths.Add(ExtractFilePath(PJFiles[I]));
      CurrentFilter := Filters.Values[cbxFilters.Text];

      for I := 0 to SearchPaths.Count - 1 do
      begin
        SRes := FindFirst(SearchPaths.Strings[I] + '*.*',
          faAnyFile and (not faDirectory), SRec);
        try
          while SRes = 0 do
          begin
            if (SRec.Name <> '.') and (SRec.Name <> '..') then
            begin
              if MatchWithFilter(SRec.Name, CurrentFilter) then
              begin
                if (not cbExclude.Checked) or (not MatchWithFilter(SRec.Name,
                  edExclude.Text)) then
                begin
                  RecursiveList.Add(SearchPaths.Strings[I] + SRec.Name);
                  RecursiveSize := RecursiveSize + SRec.Size;
                end;
              end; // if MatchWithFilter(SRec.Name, edMask: String) then begin
            end; // if (SRec.Name <> '.') and (SRec.Name <> '..') then begin
            SRes := FindNext(SRec);
          end; // while SRes = 0 do begin
        finally
          FindClose(SRec);
        end;
      end; // for I := 0 to SearchPaths.Count - 1 do begin
    finally
      SearchPaths.Free;
    end;
    Screen.Cursor := crDefault;
    ShowSearchResult;
  end // if cbProjectFolders.Checked then begin
  else
  begin
    SetBackSlash(rcbxRecent.Text);
    if RecursiveSelect then
    begin
      CurrentFilter := Filters.Values[cbxFilters.Text];
      RecursiveList.Clear;
      RecursiveSize := 0;
      Screen.Cursor := crHourGlass;
      Asked := False;
      FindRecursive(rcbxRecent.Text, '*.*'{rcbxMaskStr.Text}, LogFiles);
      Screen.Cursor := crDefault;
      ShowSearchResult;
    end
    else
    begin
      Selection := rcbxRecent.Text;
      Close;
    end;
  end; // else if cbProjectFolders.Checked then begin
  MruListRecent.AddString(rcbxRecent.Text);
  rcbxRecent.Items.Insert(0, rcbxRecent.Text);
end;

//------------------------------------------------------------------------------
// Callback for FindRecursive

function TVCSSelectFolder.LogFiles(const Path: string; const SRec: TSearchRec): Boolean;
begin
  if not cbRecursive.Checked then
  begin
    if AnsiLowerCase(SetBackSlash(rcbxRecent.Text)) <>
      AnsiLowerCase(Path) then
    begin
      Result := False;   // proceeded with recursion
      Exit;
    end;
  end;

  if cbExclude.Checked and MatchWithFilter(SRec.Name, edExclude.Text) then
  begin
    Result := True;
    Exit;
  end;

  if MatchWithFilter(SRec.Name, CurrentFilter) then
  begin
    RecursiveList.Add(AnsiLowerCase(Path + SRec.Name));
    RecursiveSize := RecursiveSize + SRec.Size;
  end;
  if (not Asked) and (RecursiveList.Count > 500) then
  begin
    if MessageBox(Handle, PChar(JVCSRES_Your_search_matches_more_than_500_files46 +
      #10#13 + JVCSRES_Continue_anyway63), cMsgBoxCaption, MB_YESNOCANCEL or
      MB_DEFBUTTON2 or MB_ICONWARNING) <> id_Yes then
      Result := False
    else
    begin
      Asked := True;
      Result := True;
    end;
  end // if RecursiveList.Count > 500 then begin
  else
    Result := True;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    btnCancel.Click;
    Key := 0;
  end;
  if Key = VK_F1 then
    PerformHelpCommand(Application, HelpContextID);
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.Rename1Click(Sender: TObject);
begin
  if (SystemTree.FocusedNode <> nil) and (SystemTree.FocusedNode <> SystemTree.RootNode) then
    SystemTree.EditNode(SystemTree.FocusedNode, 0);
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.Mapnetworkdir1Click(Sender: TObject);
var
  ProcResult: Integer;
  ErrMess: string;
begin
  ProcResult := WNetConnectionDialog(WindowHandle, RESOURCETYPE_DISK);
  if ProcResult = NO_ERROR then
  begin
    LoadRoots;
  end // if ProcResult = NO_ERROR then begin
  else
  begin
    ErrMess := '';
    case GetLastError of
      ERROR_NO_NETWORK :
        ErrMess := JVCSRES_No_network_is_present46;
      ERROR_EXTENDED_ERROR :
        ErrMess := JVCSRES_A_network45specific_error_occurred46;
      ERROR_INVALID_PASSWORD :
        ErrMess := JVCSRES_The_specified_password_is_invalid46;
      ERROR_NOT_ENOUGH_MEMORY :
        ErrMess := JVCSRES_There_is_insufficient_memory_to_start_the_dialog_box46;
    end; // case GetLastError of
    if ErrMess <> '' then
    begin
      BeepIfSet;
      MessageBox(WindowHandle, PChar(ErrMess), cMsgBoxCaption, MB_OK or MB_ICONWARNING);
    end; // if ErrMess = '' then begin
  end; // else if ProcResult = NO_ERROR then begin
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.DisconnectNetworkDrive1Click(Sender: TObject);
begin
  if WNetDisconnectDialog(WindowHandle, RESOURCETYPE_DISK) = NO_ERROR then
    LoadRoots;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.HelpClick(Sender: TObject);
var
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.EnableRecursive(Value: Boolean);
begin
  PanelRecursive.Visible := Value;
  RecursiveSelect := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  jvcsWriteWindowSize(sBaseRegistryKey + crbWindows, 'SelectFolder',
    Width, Height);

  jvcsWriteBool(sBaseRegistryKey + crbWindows, 'SelectFolder_Exclude',
    cbExclude.Checked);
  jvcsWriteString(sBaseRegistryKey + crbFilters, 'Exclude files',
    edExclude.Text);
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.FormDestroy(Sender: TObject);
begin
  RecursiveList.Free;
  PJFiles.Free;
  Filters.Free;
  MruListRecent.Free;
  FDrives.Free;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.rcbxRecentChange(Sender: TObject);
begin
  SetTreeSelection(rcbxRecent.Text);
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.GetFileFilters;
var
  Filter1, Filter2, CustomFilter, CurrentFilterName: string;
  I: Integer;
begin
  Filters.Clear;
  cbxFilters.Items.Clear;

  Filter1 :=
    jvcsReadString(sBaseRegistryKey + crbFilters, 'Delphi files', dfDelphiMod);
  Filter2 :=
    jvcsReadString(sBaseRegistryKey + crbFilters, 'AddProjectFiles', dfAddMod);

  CurrentFilterName := JVCSRES_All_files_4042464241;
  cbxFilters.Items.Add(CurrentFilterName);
  Filters.Add(CurrentFilterName + '=*.*');
  CurrentFilterName := Format(JVCSRES_37s_source_files_4037s41, [sIDEName, Filter1]);
  cbxFilters.Items.Add(CurrentFilterName);
  Filters.Add(CurrentFilterName + '=' + Filter1);
  CurrentFilterName := Format(JVCSRES_Other_source_files_4037s41, [Filter2]);
  cbxFilters.Items.Add(CurrentFilterName);
  Filters.Add(CurrentFilterName + '=' + Filter2);
  I := 0;
  repeat
    Inc(I);
    CustomFilter :=
      jvcsReadString(sBaseRegistryKey + crbFilters + '\Custom', 'Custom' + IntToStr(I), '');
    if (CustomFilter <> '') then
    begin
      CurrentFilterName := Copy(CustomFilter, 1, Pos('|', CustomFilter) - 1);
      System.Delete(CustomFilter, 1, Pos('|', CustomFilter));
      cbxFilters.Items.Add(CurrentFilterName + ' (' + CustomFilter + ')');
      Filters.Add(CurrentFilterName + ' (' + CustomFilter + ')=' + CustomFilter);
    end;
  until (CustomFilter = '');
  cbxFilters.ItemIndex := 0;
  cbxFilters.Hint := cbxFilters.Text;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.spBtnSetFilterClick(Sender: TObject);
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

procedure TVCSSelectFolder.cbxFiltersChange(Sender: TObject);
begin
  cbxFilters.Hint := cbxFilters.Text;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.spBtnExcludeClick(Sender: TObject);
var
  DlgResult: Integer;
  EditString: string;
begin
  EditString := edExclude.Text;
  VCSListEdit := TVCSListEdit.Create(Application);
  try
    VCSListEdit.Left := Left + 40;
    VCSListEdit.Top := Top + 40;
    VCSListEdit.SetHint(JVCSRES_Add_by_folder_45_exclude_files);
    VCSListEdit.EnablePathButton(False);
    VCSListEdit.ListString := EditString;
    DlgResult := VCSListEdit.ShowModal;
    EditString := VCSListEdit.ListString;
  finally
    VCSListEdit.Free;
  end;
  if DlgResult = mrOk then
    edExclude.Text := EditString;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.cbExcludeClick(Sender: TObject);
begin
  edExclude.Enabled := cbExclude.Checked;
  spBtnExclude.Enabled := cbExclude.Checked;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectFolder.cbProjectFoldersClick(Sender: TObject);
begin
  if cbProjectFolders.Checked and (PJFiles.Count = 0) then
  begin
    MessageBox(WindowHandle, PChar(Format(JVCSRES_There_are_currently_no_known_project_folders_for_6037s6246 + #13#10 +
      JVCSRES_Probably_the_project_is_still_empty46, [sProjectName])),
      cMsgBoxCaption, MB_OK or MB_ICONINFORMATION);
    cbProjectFolders.Checked := False;
  end;
  rcbxRecent.Enabled := not cbProjectFolders.Checked;
  if rcbxRecent.Enabled then
    rcbxRecent.Color := clWindow
  else
    rcbxRecent.Color := clBtnFace;
  cbRecursive.Enabled := not cbProjectFolders.Checked;
  SystemTree.Enabled := not cbProjectFolders.Checked;
  if SystemTree.Enabled then
    SystemTree.Color := clWindow
  else
    SystemTree.Color := clBtnFace;
  btnOK.Enabled := cbProjectFolders.Checked;
end;

//------------------------------------------------------------------------------
// Folder tree (TVirtualStringTree)
//------------------------------------------------------------------------------

// Fills the root level with the available drives.
procedure TVCSSelectFolder.LoadRoots;
var
  Mask: DWORD;
  L: Integer;
  Drive: string;
begin
  SystemTree.BeginUpdate;
  try
    SystemTree.Clear;
    FDrives.Clear;
    Mask := GetLogicalDrives;
    for L := 0 to 25 do
      if (Mask and (DWORD(1) shl L)) <> 0 then
      begin
        Drive := Char(Ord('A') + L) + ':\';
        if GetDriveType(PChar(Drive)) <> DRIVE_NO_ROOT_DIR then
          FDrives.Add(Drive);
      end;
    SystemTree.RootNodeCount := Cardinal(FDrives.Count);
  finally
    SystemTree.EndUpdate;
  end;
end;

// Name of the folder represented by a node (drive root keeps its trailing '\').
function TVCSSelectFolder.NodeName(Node: PVirtualNode): string;
var
  P: PFolderName;
begin
  Result := '';
  if (Node = nil) or (Node = SystemTree.RootNode) then
    Exit;
  P := PFolderName(PPointer(SystemTree.GetNodeData(Node))^);
  if P <> nil then
    Result := P^;
end;

// Full path of a node, built from the names of its ancestors.
function TVCSSelectFolder.NodePath(Node: PVirtualNode): string;
begin
  if (Node = nil) or (Node = SystemTree.RootNode) then
    Result := ''
  else if Node.Parent = SystemTree.RootNode then
    Result := NodeName(Node)
  else
    Result := IncludeTrailingPathDelimiter(NodePath(Node.Parent)) + NodeName(Node);
end;

// Sorted list of the subfolders of APath (caller frees it).
function TVCSSelectFolder.ListSubDirs(const APath: string): TStringList;
var
  SRec: TSearchRec;
  R: Integer;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  Result.CaseSensitive := False;
  if APath = '' then
    Exit;
  R := FindFirst(IncludeTrailingPathDelimiter(APath) + '*', faDirectory, SRec);
  try
    while R = 0 do
    begin
      if ((SRec.Attr and faDirectory) <> 0) and (SRec.Name <> '.') and (SRec.Name <> '..') then
        Result.Add(SRec.Name);
      R := FindNext(SRec);
    end;
  finally
    FindClose(SRec);
  end;
end;

// Path of the focused folder, without trailing '\' (except for drive roots).
function TVCSSelectFolder.GetTreeSelection: string;
begin
  Result := '';
  if SystemTree.FocusedNode <> nil then
  begin
    Result := NodePath(SystemTree.FocusedNode);
    if Length(Result) > 3 then
      Result := ExcludeTrailingPathDelimiter(Result);
  end;
end;

// Expands the tree down to APath and focuses/selects that folder.
procedure TVCSSelectFolder.SetTreeSelection(const APath: string);
var
  Cur, Child: PVirtualNode;
  Rest, Part, Target: string;
  P: Integer;
  Found: Boolean;
begin
  if APath = '' then
    Exit;
  Target := IncludeTrailingPathDelimiter(APath);

  // find the drive root
  Cur := nil;
  Child := SystemTree.GetFirstChild(SystemTree.RootNode);
  while Child <> nil do
  begin
    if AnsiSameText(NodeName(Child), Copy(Target, 1, Length(NodeName(Child)))) then
    begin
      Cur := Child;
      Break;
    end;
    Child := SystemTree.GetNextSibling(Child);
  end;
  if Cur = nil then
    Exit;

  // walk the remaining path components
  Rest := Copy(Target, Length(NodeName(Cur)) + 1, MaxInt);
  while Rest <> '' do
  begin
    P := Pos('\', Rest);
    if P = 0 then
    begin
      Part := Rest;
      Rest := '';
    end
    else
    begin
      Part := Copy(Rest, 1, P - 1);
      Rest := Copy(Rest, P + 1, MaxInt);
    end;
    if Part = '' then
      Continue;
    SystemTree.Expanded[Cur] := True;
    Found := False;
    Child := SystemTree.GetFirstChild(Cur);
    while Child <> nil do
    begin
      if AnsiSameText(NodeName(Child), Part) then
      begin
        Found := True;
        Break;
      end;
      Child := SystemTree.GetNextSibling(Child);
    end;
    if not Found then
      Break;
    Cur := Child;
  end;

  SystemTree.ClearSelection;
  SystemTree.FocusedNode := Cur;
  SystemTree.Selected[Cur] := True;
  SystemTree.ScrollIntoView(Cur, False);
end;

// Creates NewName inside Parent and selects it. Returns False if the folder could not be created.
function TVCSSelectFolder.AddNewFolder(Parent: PVirtualNode; const NewName: string): Boolean;
var
  NewPath: string;
begin
  Result := False;
  if (Parent = nil) or (Parent = SystemTree.RootNode) then
    Exit;
  NewPath := IncludeTrailingPathDelimiter(NodePath(Parent)) + NewName;
  if not CreateDirectory(PChar(NewPath), nil) then
    Exit;
  SystemTree.ReinitChildren(Parent, False);
  SystemTree.Expanded[Parent] := True;
  SetTreeSelection(NewPath);
  Result := True;
end;

procedure TVCSSelectFolder.SystemTreeInitNode(Sender: TBaseVirtualTree; ParentNode, Node: PVirtualNode;
  var InitialStates: TVirtualNodeInitStates);
var
  Name: string;
  Subs: TStringList;
  P: PFolderName;
begin
  if ParentNode = SystemTree.RootNode then
  begin
    if Integer(Node.Index) < FDrives.Count then
      Name := FDrives[Integer(Node.Index)]
    else
      Name := '';
  end
  else
  begin
    Subs := ListSubDirs(NodePath(ParentNode));
    try
      if Integer(Node.Index) < Subs.Count then
        Name := Subs[Integer(Node.Index)]
      else
        Name := '';
    finally
      Subs.Free;
    end;
  end;

  New(P);
  P^ := Name;
  PPointer(SystemTree.GetNodeData(Node))^ := P;

  Subs := ListSubDirs(NodePath(Node));
  try
    if Subs.Count > 0 then
      Include(InitialStates, ivsHasChildren);
  finally
    Subs.Free;
  end;
end;

procedure TVCSSelectFolder.SystemTreeInitChildren(Sender: TBaseVirtualTree; Node: PVirtualNode;
  var ChildCount: Cardinal);
var
  Subs: TStringList;
begin
  Subs := ListSubDirs(NodePath(Node));
  try
    ChildCount := Cardinal(Subs.Count);
  finally
    Subs.Free;
  end;
end;

procedure TVCSSelectFolder.SystemTreeFreeNode(Sender: TBaseVirtualTree; Node: PVirtualNode);
var
  P: PFolderName;
begin
  P := PFolderName(PPointer(Sender.GetNodeData(Node))^);
  if P <> nil then
    Dispose(P);
  PPointer(Sender.GetNodeData(Node))^ := nil;
end;

procedure TVCSSelectFolder.SystemTreeGetText(Sender: TBaseVirtualTree; Node: PVirtualNode;
  Column: TColumnIndex; TextType: TVSTTextType; var CellText: string);
begin
  CellText := NodeName(Node);
end;

// Rename of a folder done in place in the tree.
procedure TVCSSelectFolder.SystemTreeNewText(Sender: TBaseVirtualTree; Node: PVirtualNode;
  Column: TColumnIndex; NewText: string);
var
  OldPath, NewPath: string;
  P: PFolderName;
begin
  if (Node = nil) or (Node.Parent = SystemTree.RootNode) or (NewText = '') or
    (NewText = NodeName(Node)) then
    Exit;
  OldPath := NodePath(Node);
  NewPath := IncludeTrailingPathDelimiter(NodePath(Node.Parent)) + NewText;
  if DirectoryExists(NewPath) then
  begin
    BeepIfSet;
    MessageBox(WindowHandle, PChar(SysErrorMessage(ERROR_ALREADY_EXISTS)), cMsgBoxCaption,
      MB_OK or MB_ICONWARNING);
    Exit;
  end;
  if not MoveFile(PChar(OldPath), PChar(NewPath)) then
  begin
    BeepIfSet;
    MessageBox(WindowHandle, PChar(SysErrorMessage(GetLastError)), cMsgBoxCaption,
      MB_OK or MB_ICONWARNING);
    Exit;
  end;
  P := PFolderName(PPointer(SystemTree.GetNodeData(Node))^);
  if P <> nil then
    P^ := NewText;
end;

procedure TVCSSelectFolder.SystemTreeChange(Sender: TBaseVirtualTree; Node: PVirtualNode);
begin
  rcbxRecent.Text := AnsiLowerCase(GetTreeSelection);
  btnOK.Enabled := (rcbxRecent.Text <> '');
end;

end.
