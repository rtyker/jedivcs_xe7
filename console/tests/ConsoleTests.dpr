program ConsoleTests;
{ Tests of the console client that need no server. Build and run: testa.ps1 }

{$APPTYPE CONSOLE}
{$I jedi.inc}
{$I compopt.inc}

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.Math,
  AbArcTyp, AbZipTyp, AbUtils, JclFileUtils, JclStrings, ConsoleText, Checksum, JVCSTypes, JVCSClientFunctions, JVCSClientObjBase, TZHandling;

var
  Failures: Integer = 0;
  Checks: Integer = 0;

procedure Check(ACondition: Boolean; const AName: string);
begin
  Inc(Checks);
  if not ACondition then
  begin
    Inc(Failures);
    Writeln('FALHOU: ', AName);
  end;
end;

// the implementations that were in jvcs.dpr before the fix
function OldStrAlign(const S: string; Width: Integer; PadChar: Char = ' '): string;
begin
  Result := StringOfChar(PadChar, Width);
  StrLCopy(PChar(Result), PChar(S), Width);
  if Length(S) > Width then
    StrCopy(@Result[Width - 2], '...');
end;

function OldTrimLines(const Text: string; Chars: Integer): string;
var
  TrimPos: Integer;
begin
  Result := '';
  if Text = '' then
    Exit;
  TrimPos := Pos(sLineBreak, Text);
  if (TrimPos = 0) or (TrimPos > Chars) then
    TrimPos := Chars;
  Result := Copy(Text, 1, TrimPos);
  if TrimPos < Length(Text) then
    StrCopy(@Result[Length(Result) - 2], '...');
end;

// StringReplace does not cope with #0
function NulToSpace(const S: string): string;
var
  I: Integer;
begin
  Result := S;
  for I := 1 to Length(Result) do
    if Result[I] = #0 then
      Result[I] := ' ';
end;

procedure TestStrAlign;
var
  W, L: Integer;
  S: string;
begin
  Check(StrAlign('abc', 8) = 'abc     ', 'StrAlign pads with spaces');
  Check(Pos(#0, StrAlign('abc', 8)) = 0, 'StrAlign leaves no #0 (old code left one)');
  Check(StrAlign('abc', 8, '=') = 'abc=====', 'StrAlign pad char');
  Check(StrAlign('abcdefghij', 8) = 'abcde...', 'StrAlign cuts with ...');
  Check(StrAlign('abc', 3) = 'abc', 'StrAlign exact width');
  Check(StrAlign('', 4) = '    ', 'StrAlign empty');
  Check(StrAlign('abcdef', 3) = '...', 'StrAlign width 3');
  Check(StrAlign('abc', 0) = '', 'StrAlign width 0');
  // same result as the old code wherever the old code was not wrong (except its #0)
  for W := 3 to 60 do
    for L := 0 to 70 do
    begin
      S := StringOfChar('x', L);
      Check(NulToSpace(OldStrAlign(S, W)) = StrAlign(S, W),
        Format('StrAlign equals old for width %d len %d', [W, L]));
      Check(Length(StrAlign(S, W)) = W, Format('StrAlign length width %d len %d', [W, L]));
    end;
end;

procedure TestTrimLines;
var
  Chars, L: Integer;
  S: string;
begin
  Check(TrimLines('', 50) = '', 'TrimLines empty');
  Check(TrimLines('short', 50) = 'short', 'TrimLines short');
  Check(TrimLines('first' + sLineBreak + 'second', 50) = 'fir...', 'TrimLines first line only (same cut as before)');
  Check(TrimLines(StringOfChar('a', 80), 10) = StringOfChar('a', 7) + '...', 'TrimLines long');
  // text starting with a line break: the old code wrote at index -1
  Check(TrimLines(sLineBreak + 'text', 50) = '...', 'TrimLines starting with line break');
  Check(TrimLines(#13, 50) = #13, 'TrimLines single char');
  for Chars := 4 to 40 do
    for L := 1 to 60 do
    begin
      S := StringOfChar('y', L);
      Check(OldTrimLines(S, Chars) = TrimLines(S, Chars), Format('TrimLines equals old chars %d len %d', [Chars, L]));
    end;
end;

procedure TestLineParams;
begin
  Check(LineParamCount('a b c') = 3, 'LineParamCount');
  Check(LineParamCount('') = 0, 'LineParamCount empty');
  Check(LineParamStr('checkin "my file.pas" "a comment"', 2) = 'my file.pas', 'LineParamStr quoted');
  Check(LineParamStr('checkin x', 3) = '', 'LineParamStr past end');
  // item 1.13: the command is found after the preceding parameters, in any letter case
  Check(RawCommandLineFrom('jvcs.exe srv:2106 -user u -password listprojects -ListProjects',
    6) = '-ListProjects' , 'RawCommandLineFrom does not match the password');
  Check(RawCommandLineFrom('"C:\Program Files\jvcs.exe" srv -SyncProject 7 noprompt', 2) = '-SyncProject 7 noprompt',
    'RawCommandLineFrom keeps the rest of the line');
  Check(RawCommandLineFrom('jvcs.exe', 1) = '', 'RawCommandLineFrom past end');
end;

procedure TestCRC;
var
  Dir, F, Err: string;
  SL: TStringList;
  CRC, CRC2: Integer;
begin
  Dir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) + 'jvcs_tests_' + IntToStr(GetCurrentProcessId) + '\';
  ForceDirectories(Dir);
  try
    F := Dir + 'a.txt';
    SL := TStringList.Create;
    try
      SL.Text := 'hello' + sLineBreak + 'world';
      SL.SaveToFile(F);
    finally
      FreeAndNil(SL);
    end;
    CRC := CRCInt(F, Err);
    Check(Err = '', 'CRCInt no error');
    Check(CRC <> 0, 'CRCInt not zero');
    Check(not IsFileDirtyCRC(F, CRC), 'IsFileDirtyCRC equal');
    Check(IsFileDirtyCRC(F, CRC + 1), 'IsFileDirtyCRC different');
    Check(IsFileDirtyCRC(F, CRC, CRC2) = False, 'IsFileDirtyCRC overload');
    Check(CRC2 = CRC, 'IsFileDirtyCRC returns the CRC');
    // item 1.5: unreadable file with reference CRC 0 must not be "equal"
    Check(IsFileDirtyCRC(Dir + 'missing.txt', 0), 'IsFileDirtyCRC missing file with reference 0 is dirty');
    Check(IsFileDirtyCRC(Dir + 'missing.txt', 12345), 'IsFileDirtyCRC missing file is dirty');
    CRCInt(Dir + 'missing.txt', Err);
    Check(Err <> '', 'CRCInt reports an error for a missing file');
    Check(StrToInt(CRCString(F)) = CRC, 'CRCString equals CRCInt');
  finally
    DeleteFile(PChar(F));
    RemoveDirectory(PChar(Dir));
  end;
end;

// item 3.8: the CRC is stored in the database, so the new implementation must
// return exactly the same value as the old one (Abbrevia).
function OldCRCInt(const FileName: string; var ErrorMsg: string): Integer;
var
  Stream: TFileStream;
  Buffer: array[0..65535] of Byte;
  BytesRead: Integer;
  CRC: LongInt;
begin
  ErrorMsg := '';
  CRC := LongInt($FFFFFFFF);
  try
    Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      repeat
        BytesRead := Stream.Read(Buffer, SizeOf(Buffer));
        if BytesRead > 0 then
          AbUpdateCRC(CRC, Buffer, BytesRead);
      until BytesRead < SizeOf(Buffer);
    finally
      FreeAndNil(Stream);
    end;
  except
    on E: Exception do
      ErrorMsg := E.Message;
  end;
  Result := LongInt(not DWORD(CRC));
end;

procedure FillFile(const FileName: string; Size: Integer);
var
  Stream: TFileStream;
  Data: TBytes;
  I: Integer;
begin
  SetLength(Data, Size);
  for I := 0 to Size - 1 do
    Data[I] := Byte((I * 37 + 11) xor (I shr 8));
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    if Size > 0 then
      Stream.WriteBuffer(Data[0], Size);
  finally
    FreeAndNil(Stream);
  end;
end;

procedure TestCRCEquivalence;
const
  Sizes: array[0..6] of Integer = (0, 1, 2, 255, 65535, 65536, 65537);
var
  Dir, F, ErrNew, ErrOld: string;
  I, J: Integer;
  NewCRC, OldCRC: Integer;
  TNew, TOld, Start: Cardinal;
begin
  Dir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) + 'jvcs_tests_c' + IntToStr(GetCurrentProcessId) + '\';
  ForceDirectories(Dir);
  try
    for I := Low(Sizes) to High(Sizes) do
    begin
      F := Dir + 'crc' + IntToStr(Sizes[I]) + '.bin';
      FillFile(F, Sizes[I]);
      try
        NewCRC := CRCInt(F, ErrNew);
        OldCRC := OldCRCInt(F, ErrOld);
        Check((ErrNew = '') and (ErrOld = ''), Format('CRC no error for %d bytes', [Sizes[I]]));
        Check(NewCRC = OldCRC, Format('CRC equals old value for %d bytes', [Sizes[I]]));
      finally
        DeleteFile(PChar(F));
      end;
    end;
    F := Dir + 'crc_speed.bin';
    FillFile(F, 8 * 1024 * 1024);
    try
      Start := GetTickCount;
      for J := 1 to 10 do
        CRCInt(F, ErrNew);
      TNew := GetTickCount - Start;
      Start := GetTickCount;
      for J := 1 to 10 do
        OldCRCInt(F, ErrOld);
      TOld := GetTickCount - Start;
      Writeln(Format('CRC speed, 8 MB x 10: new=%d ms, old=%d ms', [TNew, TOld]));
    finally
      DeleteFile(PChar(F));
    end;
  finally
    RemoveDirectory(PChar(Dir));
  end;
end;

// item 3.7: the native replacements must keep the JCL behavior.
procedure TestNativeReplacements;
const
  Paths: array[0..9] of string = (
    '', '\', 'C:', 'C:\', 'C:\x', 'C:\x\', '\\srv\share', '\\srv\share\', 'x/y', '.');
var
  I: Integer;
begin
  for I := Low(Paths) to High(Paths) do
    Check(IncludeTrailingPathDelimiter(Paths[I]) = PathAddSeparator(Paths[I]),
      Format('PathAddSeparator equivalent for "%s"', [Paths[I]]));
end;

procedure TestSplitTokens;
const
  Samples: array[0..11] of string = (
    '', 'a', 'a;b', ';', 'a;', ';a', 'a;;b;', 'a b;c', ';;', 'a;b;c', ' a ; b ', 'a;a;b');
var
  I, J: Integer;
  OldList, NewList: TStringList;
begin
  for I := Low(Samples) to High(Samples) do
  begin
    OldList := TStringList.Create;
    NewList := TStringList.Create;
    try
      OldList.Duplicates := dupIgnore;
      NewList.Duplicates := dupIgnore;
      StrTokenToStrings(Samples[I], ';', OldList);
      SplitTokens(Samples[I], ';', NewList);
      Check(OldList.Count = NewList.Count, Format('SplitTokens count for "%s"', [Samples[I]]));
      for J := 0 to Min(OldList.Count, NewList.Count) - 1 do
        Check(OldList[J] = NewList[J], Format('SplitTokens item %d for "%s"', [J, Samples[I]]));
    finally
      FreeAndNil(OldList);
      FreeAndNil(NewList);
    end;
  end;
end;

procedure TestExtractBlob;
var
  Dir, Src, Zip, Dest: string;
  SL: TStringList;
  Obj: TJVCSClientObject;
  ZS: TFileStream;
  MS: TMemoryStream;
  Raised: Boolean;
  Stamp, ItemStamp: TDateTime;
  Arc: TAbZipArchive;
begin
  Dir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) + 'jvcs_tests_x' + IntToStr(GetCurrentProcessId) + '\';
  ForceDirectories(Dir);
  Src := Dir + 'src.pas';
  Dest := Dir + 'dest.pas';
  Zip := '';
  Obj := TJVCSClientObject.Create(nil);
  try
    SL := TStringList.Create;
    try
      SL.Text := 'unit X;' + sLineBreak + 'end.';
      SL.SaveToFile(Src);
    finally
      FreeAndNil(SL);
    end;
    Check(JVCSCompressFile(Src, Zip), 'JVCSCompressFile');

    // new file
    ZS := TFileStream.Create(Zip, fmOpenRead or fmShareDenyNone);
    try
      Obj.ExtractBlobToFile(Dest, ZS);
    finally
      FreeAndNil(ZS);
    end;
    Check(FileExists(Dest) or FileExists(Dir + 'src.pas'), 'extracted file exists');
    // the entry inside the zip is named src.pas, so the file name of the zip item wins when it matches
    // the requested name; otherwise the requested name is used
    Check(FileExists(Dest), 'extracted to the requested name');
    Check(not FileExists(Dest + '.jvcstmp'), 'no temporary file left');
    Check(FileGetUTCDateTime(Dest) <> -1, 'extracted file has a time stamp');
    Stamp := FileDateToDateTime(FileAge(Dest));
    // the extracted file must carry the time stored inside the archive
    ZS := TFileStream.Create(Zip, fmOpenRead or fmShareDenyNone);
    try
      Arc := TAbZipArchive.CreateFromStream(ZS, 'AbArchive');
      try
        Arc.Load;
        ItemStamp := Arc.Items[0].LastModTimeAsDateTime;
      finally
        FreeAndNil(Arc);
      end;
    finally
      FreeAndNil(ZS);
    end;
    Check(Abs(Stamp - ItemStamp) < 3 / 86400, 'extracted file keeps the archived time');
    Check((FileGetAttr(Dest) and faReadOnly) <> 0, 'extracted file is read-only, as before');

    // replace an existing read-only file
    ZS := TFileStream.Create(Zip, fmOpenRead or fmShareDenyNone);
    try
      Obj.ExtractBlobToFile(Dest, ZS);
    finally
      FreeAndNil(ZS);
    end;
    Check(FileExists(Dest) and not FileExists(Dest + '.jvcstmp'), 'replaces an existing read-only file');

    // item 1.3: data that is not a zip must be reported, not ignored
    MS := TMemoryStream.Create;
    try
      MS.WriteBuffer(PAnsiChar('this is not a zip archive at all')^, 32);
      MS.Position := 0;
      Raised := False;
      try
        Obj.ExtractBlobToFile(Dir + 'other.pas', MS);
      except
        on EJVCSClient do
          Raised := True;
      end;
      Check(Raised, 'non-zip blob raises');
      Check(not FileExists(Dir + 'other.pas'), 'non-zip blob creates nothing');
    finally
      FreeAndNil(MS);
    end;
  finally
    FreeAndNil(Obj);
    FileSetAttr(Dest, 0);
    DeleteFile(PChar(Dest));
    DeleteFile(PChar(Src));
    if Zip <> '' then
      DeleteFile(PChar(Zip));
    RemoveDirectory(PChar(Dir));
  end;
end;

procedure TestTime;
var
  D: TDateTime;
begin
  D := EncodeDate(2025, 6, 1) + EncodeTime(12, 0, 0, 0);
  Check(Abs(GMTDT2LocalDT(LocalDT2GMTDT(D)) - D) < 1 / 86400, 'time zone round trip');
end;

begin
  try
    TestStrAlign;
    TestTrimLines;
    TestLineParams;
    TestCRC;
    TestCRCEquivalence;
    TestNativeReplacements;
    TestSplitTokens;
    TestExtractBlob;
    TestTime;
  except
    on E: Exception do
    begin
      Inc(Failures);
      Writeln('EXCECAO: ', E.ClassName, ': ', E.Message);
    end;
  end;
  Writeln(Checks, ' verificacoes, ', Failures, ' falhas');
  if Failures > 0 then
    Halt(1);
end.