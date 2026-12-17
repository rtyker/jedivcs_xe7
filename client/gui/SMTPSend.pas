unit SMTPSend;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

interface

function PrepareSMTP(const Source, Machine, Target, Subject, Project : string;
  Msg : string; const MsgType : word) : boolean;

function CountSMTPRecords(var Size : integer) : word;

implementation

uses
  VCSBase, VCSProcBase, System.IniFiles, System.SysUtils, TZHandling;

function PrepareSMTP(const Source, Machine, Target, Subject, Project : string;
  Msg : string; const MsgType : word) : boolean;
var 
  TargetFile, TargetPath, Num : string;
  i : integer;
begin
  Result := False;
  TargetPath := sDLLDirectory + 'SMTP\';
  TargetFile := 'fvcsmail_000.mail';
  i := 1;
  //get a filename
  while FileExists(TargetPath + TargetFile) do 
  begin
    Num := IntToStr(i);
    while Length(Num) < 3 do 
      Num := '0' + Num;
    TargetFile := 'fvcsmail_' + Num + '.mail';
    Inc(i);
    if i > 998 then
      Exit;
  end; // while FileExists(TargetPath + TargetFile) do begin
  if (Pos(string(#10), string(Msg)) > 0) or (Pos(string(#13), string(Msg)) > 0) then
    for i := 1 to Length(Msg) do
      if (Msg[i] = #10) or (Msg[i] = #13) then 
      begin
        Delete(Msg, i, 1);
        Insert(' ', Msg, i);
      end;

  with TIniFile.Create(TargetPath + TargetFile) do 
  begin
    try
      WriteInteger('FVCSMail', 'Type', MsgType);
      WriteFloat('FVCSMail', 'Timestamp', Now);
      WriteFloat('FVCSMail', 'GMTDiff', GetClientGMTDiff);
      WriteString('FVCSMail', 'To', Target);
      WriteString('FVCSMail', 'From', Source);
      WriteString('FVCSMail', 'Location', Machine);
      WriteString('FVCSMail', 'Subject', Subject);
      WriteString('FVCSMail', 'Project', Project);
      WriteString('FVCSMail', 'Message', Msg);
    finally
      Free;
    end;
  end;
  Result := True;
end;

function CountSMTPRecords(var Size : integer) : word;
var 
  Srec : TSearchrec;
  i : integer;
begin
  Result := 0;
  Size := 0;
  i := FindFirst(sDLLDirectory + 'SMTP\*_???.mail',
    faAnyFile and (not faDirectory), Srec);
  try
    while i = 0 do 
    begin
      if (SRec.Name <> '.') and (SRec.Name <> '..') then 
      begin
        Inc(Result);
        Size := Size + Srec.Size;
      end;
      i := FindNext(SRec);
    end;
  finally
    FindClose(SRec);
  end;
end;

end.
