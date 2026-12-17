unit LoadModule;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  {$IFDEF DEBUG}    JclDebug, {$ENDIF DEBUG}    Winapi.Windows, Winapi.Messages, System.SysUtils,
  System.Classes, Vcl.Forms, Vcl.Dialogs;


function ViewTheModule(const WH: HWND; const CurrentModule: string;
  var Msg: string): Boolean;

implementation

uses
  Winapi.ShellAPI, JVCSClientConsts, VCSProcBase, VCSBase, Options,
  ConfigStorage, JVCSGUIClientResources, JVCSClientFunctions;

function ViewTheModule(const WH: HWND; const CurrentModule: string;
  var Msg: string): Boolean;
var
  RWSPath, BMPPath, TXTPath, UserEditorPath, ShortModulName: string;
  Loaded: Boolean;
  ExecResult, SMSize: Integer;

  procedure ShowEditorOptions;
  begin
    VCSOptions := TVCSOptions.Create(Application); // unit Options
    try
      VCSOptions.DefaultSheet := cspEditors;
      VCSOptions.ShowModal;
    finally
      VCSOptions.Free;
    end;
    MessageBox(WH, PChar(JVCSRES_Select_the_module_again_and_retry_if_you_have_defined_an_editor_now46),
      cMsgBoxCaption, MB_OK or MB_ICONINFORMATION);
  end;
begin
  Loaded := False;
  Result := False;
  if not FileExists(CurrentModule) then
  begin
    MessageBox(WH, PChar(Format(JVCSRES_Module_6037s62_is_not_available_on_the_local_disk46 + #13#10 +
      JVCSRES_You_must_Get_the_module_first_or_select_34View_latest_Archive_Version3446,
      [ExtractFileName(CurrentModule)])), cMsgBoxCaption, MB_OK or MB_ICONWARNING);
    Exit;
  end;
  {$IFDEF IDEDLL}
  if IsIDEProject(CurrentModule, sProjectName) or
    IsIDEPackage(CurrentModule) then
  begin
    MessageBox(WH, PChar(JVCSRES_Project_files_should_not_be_loaded_from_here46 + #13#10 +
      JVCSRES_Select_39Recent_Projects39_or_39File124Open_Project39_to_open_a_new_project46),
      cMsgBoxCaption, MB_OK or MB_ICONINFORMATION);
    Exit;
  end;
  {$ENDIF IDEDLL}

  // keine langen Dateinamen als Parameter?
  if jvcsReadBool(sBaseRegistryKey + crbOptions, 'UseShortFilenames', True) then
  begin
    SetLength(ShortModulName, MAX_PATH);
    SMSize := GetShortPathName(PChar(CurrentModule), PChar(ShortModulName), MAX_PATH);
    SetLength(ShortModulName, SMSize);
  end
  else
    ShortModulName := CurrentModule;

  // Nur Shell Extension?
  if not jvcsReadBool(sBaseRegistryKey + crbOptions, 'UseOnlyShellExt', True) then
  begin
    //nein
    // User Editor definiert?
    UserEditorPath :=
      jvcsReadString(sBaseRegistryKey + crbOptions, 'UserDefinedEditor', '');
    if UserEditorPath <> '' then
    begin
      if MatchWithFilter(ExtractFileName(CurrentModule),
        jvcsReadString(sBaseRegistryKey + crbFilters, 'User files', '')) then
      begin
        Loaded := True;
        ExecResult := ShellExecute(Application.Handle, 'open',
          PChar(UserEditorPath),
          PChar(ShortModulName),
          PChar(ExtractFileDir(ShortModulName)),
          sw_ShowNormal);
        if ExecResult < 32 then
        begin
          BeepIfSet;
          MessageBox(WH, PChar(Format(JVCSRES_ShellExecute_Error_6037s62,
            [ExtractFileName(UserEditorPath)]) + #10#13 +
            DecodeShellErr(ExecResult)),
            cMsgBoxCaption, MB_OK or MB_ICONWARNING);
        end // if ExecResult < 32 then begin
        else
        begin
          // Message Window
          Msg := Format(JVCSRES_Load_module58_37s_37s_45_Success, [UserEditorPath, ShortModulName]);
          Result := True;
        end;
      end; // if MatchWithFilter(Ext, UserEditorFilter) then begin
    end; // if UserEditorPath <> '' then begin
    if Loaded then
      Exit;
  end; // if not RegReadBool(HKCU, RegBaseKey, 'UseOnlyShellExt', false) then begin

  // IDE-Files
  {$IFDEF IDEDLL}
  if MatchWithFilter(ExtractFileName(CurrentModule),
    jvcsReadString(sBaseRegistryKey + crbFilters, 'IDE files', dfIDEEdit)) then
  begin
    Loaded := True;
    if not IDEInterface.OpenFile(GetOriginalFileName(CurrentModule)) then
    begin
      BeepIfSet;
      MessageBox(WH, PChar(Format(JVCSRES_JEDI_VCS_cannot_open_the_file46_40Invalid_path_or_access_denied4158 + #13#10 +
        '<%s>.' + #13#10 +
        JVCSRES_Make_sure_that_the_file_exists44_that_it_is_not_opened_by_another_application + #13#10 +
        JVCSRES_and_that_you_have_the_required_access_rights46, [CurrentModule])),
        cMsgBoxCaption, MB_OK or MB_ICONWARNING);
    end
    else
    begin
      // Message Window
      Msg := Format(JVCSRES_Load_module_40IDE4158_37s_45_Success, [CurrentModule]);
      Result := True;
    end;
  end; // if (Ext =.....
  if Loaded then
    Exit;
  {$ENDIF IDEDLL}

  // Nur Shell Extension?
  if not jvcsReadBool(sBaseRegistryKey + crbOptions, 'UseOnlyShellExt', True) then
  begin
    // Bitmapdateien mit Bitmapeditor starten
    if MatchWithFilter(ExtractFileName(CurrentModule),
      jvcsReadString(sBaseRegistryKey + crbFilters, 'Image files', dfBMPEdit)) then
    begin
      Loaded := True;
      BMPPath := jvcsReadString(sBaseRegistryKey + crbOptions, 'ImageEditor', '');
      if (BMPPath <> '') then
      begin
        ExecResult := ShellExecute(Application.Handle, 'open',
          PChar(BMPPath),
          PChar(ShortModulName),
          PChar(ExtractFileDir(ShortModulName)),
          sw_ShowNormal);
        if ExecResult < 32 then
        begin
          BeepIfSet;
          MessageBox(WH, PChar(Format(JVCSRES_ShellExecute_Error_6037s62,
            [ExtractFileName(BMPPath)]) + #10#13 +
            DecodeShellErr(ExecResult)),
            cMsgBoxCaption, MB_OK or MB_ICONWARNING);
        end // if ExecResult < 32 then begin
        else
        begin
          // Message Window
          Msg := Format(JVCSRES_Load_module58_37s_37s_45_Success, [BMPPath, ShortModulName]);
          Result := True;
        end;
      end // if (BMPPath <> '') then begin
      else
      begin
        case MessageBox(WH, PChar(Format(JVCSRES_You_do_not_have_a_JEDI_VCS_37s_editor_defined46 + #13#10 +
          JVCSRES_Would_you_like_to_do_this_now63, [JVCSRES_bitmap])),
          cMsgBoxCaption, MB_YESNOCANCEL or MB_ICONQUESTION) of
          id_Yes:
            ShowEditorOptions;
          id_No:
            Loaded := False;
          id_Cancel:
            Exit;
          else
            Exit;
        end;
      end; // else if (BMPPath <> '') then begin
    end; // if (Ext = '.bmp') then begin
    if Loaded then
      Exit;

    // Textdateien mit Texteditor starten
    if MatchWithFilter(ExtractFileName(CurrentModule),
       jvcsReadString(sBaseRegistryKey + crbFilters, 'Text files', dfTXTEdit)) then
    begin
      Loaded := True;
      TXTPath := jvcsReadString(sBaseRegistryKey + crbOptions, 'TextEditor', '');
      if (TXTPath <> '') then
      begin
        ExecResult := ShellExecute(Application.Handle, 'open',
          PChar(TXTPath),
          PChar(ShortModulName),
          PChar(ExtractFileDir(ShortModulName)),
          sw_ShowNormal);
        if ExecResult < 32 then
        begin
          BeepIfSet;
          MessageBox(WH, PChar(Format(JVCSRES_ShellExecute_Error_6037s62,
            [ExtractFileName(TXTPath)]) + #10#13 +
            DecodeShellErr(ExecResult)),
            cMsgBoxCaption, MB_OK or MB_ICONWARNING);
        end // if ExecResult < 32 then begin
        else
        begin
          // Message Window
          Msg := Format(JVCSRES_Load_module58_37s_37s_45_Success, [TXTPath, ShortModulName]);
          Result := True;
        end;
      end // if (TXTPath <> '') then begin
      else
      begin
        case MessageBox(WH, PChar(Format(JVCSRES_You_do_not_have_a_JEDI_VCS_37s_editor_defined46 + #13#10 +
          JVCSRES_Would_you_like_to_do_this_now63, [JVCSRES_text])),
          cMsgBoxCaption, MB_YESNOCANCEL or MB_ICONQUESTION) of
          id_Yes:
            ShowEditorOptions;
          id_No:
            Loaded := False;
          id_Cancel:
            Exit;
          else
            Exit;
        end;
      end; // if (TXTPath <> '') then begin
    end; // if (Ext = '.txt') then begin
    if Loaded then
      Exit;

    // Resourcendateien mit RWS starten
    if MatchWithFilter(ExtractFileName(CurrentModule),
      jvcsReadString(sBaseRegistryKey + crbFilters, 'Resource files', dfRWSEdit)) then
    begin
      Loaded := True;
      RWSPath := jvcsReadString(sBaseRegistryKey + crbOptions, 'ResourceEditor', '');
      if (RWSPath <> '') then
      begin
        // RWS verträgt keine langen Dateinamen als Parameter
        ExecResult := ShellExecute(Application.Handle, 'open',
          PChar(RWSPath),
          PChar(ShortModulName),
          PChar(ExtractFileDir(ShortModulName)),
          sw_ShowNormal);
        if ExecResult < 32 then
        begin
          BeepIfSet;
          MessageBox(WH, PChar(Format(JVCSRES_ShellExecute_Error_6037s62,
            [ExtractFileName(RWSPath)]) + #10#13 +
            DecodeShellErr(ExecResult)),
            cMsgBoxCaption, MB_OK or MB_ICONWARNING);
        end // if ExecResult < 32 then begin
        else 
        begin
          // Message Window
          Msg := Format(JVCSRES_Load_module58_37s_37s_45_Success, [RWSPath, ShortModulName]);
          Result := True;
        end;
      end // if (RWSPath <> '') then begin
      else 
      begin
        case MessageBox(WH, PChar(Format(JVCSRES_You_do_not_have_a_JEDI_VCS_37s_editor_defined46 + #13#10 +
          JVCSRES_Would_you_like_to_do_this_now63, [JVCSRES_resource])),
          cMsgBoxCaption, MB_YESNOCANCEL or MB_ICONQUESTION) of
          id_Yes:
            ShowEditorOptions;
          id_No:
            Loaded := False;
          id_Cancel: 
            Exit;
          else 
            Exit;
        end;
      end; // if (RWSPath <> '') then begin
    end; // if (Ext = '.res') then begin
    if Loaded then 
      Exit;
  end; // if not RegReadBool(HKCU, RegBaseKey, 'UseOnlyShellExt', false) then begin

  // Versuche, die Datei direkt zu starten
  if not Loaded then 
  begin
    ExecResult := ShellExecute(Application.Handle, 'open',
      PChar(ShortModulName),
      PChar(''),
      PChar(ExtractFileDir(ShortModulName)),
      sw_ShowNormal);
    if ExecResult < 32 then 
    begin
      if ExecResult <> SE_ERR_NOASSOC then 
      begin
        BeepIfSet;
        MessageBox(WH, PChar(Format(JVCSRES_ShellExecute_Error_6037s62,
          [ExtractFileName(ShortModulName)]) + #10#13 +
          DecodeShellErr(ExecResult)),
          cMsgBoxCaption, MB_OK or MB_ICONWARNING);
      end
      else 
      begin
        if MessageBox(WH, PChar(Format(JVCSRES_There_is_no_application_associated_with_the_given_file_extension_4037s4146 + #13#10 +
          JVCSRES_Would_you_like_to_select_an_application_now63, [ExtractFileExt(CurrentModule)])),
          cMsgBoxCaption, MB_YESNOCANCEL or MB_ICONQUESTION) <> idYes then 
          Exit;
        ShellExecute(WH, 'openas', PChar(ShortModulName), nil, nil, SW_SHOWNORMAL); // 'Abrir com...' do Windows
      end;
    end // if ExecResult < 32 then begin
    else 
    begin
      // Message Window
      Msg := Format(JVCSRES_Load_module_40ShellExecute4158_37s_45_Success, [ShortModulName]);
      Result := True;
    end;
  end; // if not Loaded then begin
end;

end.
