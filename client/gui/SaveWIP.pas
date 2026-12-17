unit SaveWIP;

interface

uses
  Winapi.Windows, System.Classes, System.SysUtils;

procedure DoSaveWIP;
procedure DoSaveWIPonclose;

implementation

uses
  VcsBase, JVCSClientObj, DBModule, JclSysInfo, VCSProcBase, Winapi.ShellAPI;

procedure DoSaveWIP;
var
  GetLockedModules: TJVCSGetLockedModules;
  I,J: Integer;
  S,ListFile,Command: string;
  Files,Addi: TStringList;
  SI: TStartupInfo;
  PI: TProcessInformation;
begin
  if sSaveWIPcommand <> '' then
  begin
    Files := TStringList.Create;
    Addi  := TStringList.Create;
    try
      GetLockedModules := TJVCSGetLockedModules.Create(nil);
      try
        GetLockedModules.UserID := ServerUserID;
        DataModule1.ClientObjectSendRequest(GetLockedModules);

        with GetLockedModules do
          for I := 0 to Pred(OutputItemCount) do
          begin
            S := OutputItems[I].ModulePath + OutputItems[I].ModuleName;
            Files.Add(S);
            Addi.Clear;
            GetAdditionalFilesFromFileFamily(S, Addi);
            for J := 0 to Pred(Addi.Count) do
              Files.Add(Addi[J]);
          end;
      finally
        GetLockedModules.Free;
      end;

      if Files.Count > 0 then
      begin
        S := GetAppdataFolder + '\JEDI\JVCS';
        if not DirectoryExists(S) then
          ForceDirectories(S);

        ListFile := S + '\SaveWIP.lst';

        Files.SaveToFile(ListFile);

        Command := sSaveWIPcommand;

        Command := StringReplace(Command, '#y#', FormatDateTime('yyyy', Now), [rfReplaceAll, rfIgnoreCase]);
        Command := StringReplace(Command, '#m#', FormatDateTime('mm', Now), [rfReplaceAll, rfIgnoreCase]);
        Command := StringReplace(Command, '#d#', FormatDateTime('dd', Now), [rfReplaceAll, rfIgnoreCase]);
        Command := StringReplace(Command, '#h#', FormatDateTime('hh', Now), [rfReplaceAll, rfIgnoreCase]);
        Command := StringReplace(Command, '#n#', FormatDateTime('nn', Now), [rfReplaceAll, rfIgnoreCase]);
        Command := StringReplace(Command, '#s#', FormatDateTime('ss', Now), [rfReplaceAll, rfIgnoreCase]);

        Command := StringReplace(Command, '#vcsusername#', sCurrentUser, [rfReplaceAll, rfIgnoreCase]);
        Command := StringReplace(Command, '#vcslistfile#', ListFile, [rfReplaceAll, rfIgnoreCase]);

        ExpandEnvironmentVar(Command);

        FillChar(SI, SizeOf(SI), #0);
        SI.cb := SizeOf(SI);
        SI.dwFlags := STARTF_USESHOWWINDOW;
        SI.wShowWindow := SW_SHOWMINNOACTIVE;
        CreateProcess(nil, PChar(Command), nil, nil, False, 0, nil, nil, SI, PI);
      end;
    finally
      Files.Free;
      Addi.Free;
    end;
  end;
end;

procedure DoSaveWIPonclose;
begin
  if bSaveWIPauto then DoSaveWIP;
end;

end.

