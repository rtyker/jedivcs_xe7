unit Libc;

{ Libc replacement for Delphi XE7 - provides C library functions using Windows API and SysUtils }

interface

uses
  Winapi.Windows, System.SysUtils;

function system(const Command: string): Integer;
function strlen(const Str: PAnsiChar): Integer;
function strcpy(Dest: PAnsiChar; const Source: PAnsiChar): PAnsiChar;
function strcat(Dest: PAnsiChar; const Source: PAnsiChar): PAnsiChar;
function strcmp(const Str1, Str2: PAnsiChar): Integer;
function strncmp(const Str1, Str2: PAnsiChar; MaxLen: Integer): Integer;
function memcpy(Dest: Pointer; const Source: Pointer; Count: Integer): Pointer;
function memset(Dest: Pointer; Value: Byte; Count: Integer): Pointer;
function malloc(Size: Integer): Pointer;
function free(P: Pointer): Integer;
function realloc(P: Pointer; Size: Integer): Pointer;
function calloc(Count, Size: Integer): Pointer;
function getenv(const Name: string): string;
function libc_exit(ExitCode: Integer): Integer;
function libc_abort: Integer;
function atexit(Proc: Pointer): Integer;
function strerror(ErrNum: Integer): PAnsiChar;
function errno: Integer;

implementation

function system(const Command: string): Integer;
var
  StartupInfo: TStartupInfo;
  ProcessInfo: TProcessInformation;
  CmdLine: string;
begin
  FillChar(StartupInfo, SizeOf(StartupInfo), 0);
  StartupInfo.cb := SizeOf(StartupInfo);
  StartupInfo.dwFlags := STARTF_USESHOWWINDOW;
  StartupInfo.wShowWindow := SW_HIDE;
  
  CmdLine := 'cmd.exe /c ' + Command;
  if CreateProcess(nil, PChar(CmdLine), nil, nil, False, 
    CREATE_NO_WINDOW, nil, nil, StartupInfo, ProcessInfo) then
  begin
    WaitForSingleObject(ProcessInfo.hProcess, INFINITE);
    GetExitCodeProcess(ProcessInfo.hProcess, Cardinal(Result));
    CloseHandle(ProcessInfo.hProcess);
    CloseHandle(ProcessInfo.hThread);
  end
  else
    Result := -1;
end;

function strlen(const Str: PAnsiChar): Integer;
var
  Len: Integer;
begin
  Len := 0;
  while Str[Len] <> #0 do
    Inc(Len);
  Result := Len;
end;

function strcpy(Dest: PAnsiChar; const Source: PAnsiChar): PAnsiChar;
var
  I: Integer;
begin
  I := 0;
  while Source[I] <> #0 do
  begin
    Dest[I] := Source[I];
    Inc(I);
  end;
  Dest[I] := #0;
  Result := Dest;
end;

function strcat(Dest: PAnsiChar; const Source: PAnsiChar): PAnsiChar;
var
  DestLen: Integer;
begin
  DestLen := strlen(Dest);
  strcpy(@Dest[DestLen], Source);
  Result := Dest;
end;

function strcmp(const Str1, Str2: PAnsiChar): Integer;
var
  I: Integer;
  C1, C2: AnsiChar;
  Diff: Integer;
begin
  I := 0;
  Diff := 0;
  while True do
  begin
    C1 := Str1[I];
    C2 := Str2[I];
    if (C1 = #0) or (C2 = #0) then
    begin
      Diff := Ord(C1) - Ord(C2);
      Break;
    end;
    if C1 <> C2 then
    begin
      Diff := Ord(C1) - Ord(C2);
      Break;
    end;
    Inc(I);
  end;
  Result := Diff;
end;

function strncmp(const Str1, Str2: PAnsiChar; MaxLen: Integer): Integer;
var
  I: Integer;
  Diff: Integer;
begin
  Diff := 0;
  for I := 0 to MaxLen - 1 do
  begin
    if (Str1[I] = #0) or (Str2[I] = #0) then
    begin
      Diff := Ord(Str1[I]) - Ord(Str2[I]);
      Break;
    end;
    if Str1[I] <> Str2[I] then
    begin
      Diff := Ord(Str1[I]) - Ord(Str2[I]);
      Break;
    end;
  end;
  Result := Diff;
end;

function memcpy(Dest: Pointer; const Source: Pointer; Count: Integer): Pointer;
begin
  Move(Source^, Dest^, Count);
  Result := Dest;
end;

function memset(Dest: Pointer; Value: Byte; Count: Integer): Pointer;
begin
  FillChar(Dest^, Count, Value);
  Result := Dest;
end;

function malloc(Size: Integer): Pointer;
begin
  Result := HeapAlloc(GetProcessHeap, 0, NativeUInt(Size));
end;

function free(P: Pointer): Integer;
begin
  if HeapFree(GetProcessHeap, 0, P) then
    Result := 0
  else
    Result := -1;
end;

function realloc(P: Pointer; Size: Integer): Pointer;
begin
  Result := HeapReAlloc(GetProcessHeap, 0, P, NativeUInt(Size));
end;

function calloc(Count, Size: Integer): Pointer;
begin
  Result := HeapAlloc(GetProcessHeap, HEAP_ZERO_MEMORY, NativeUInt(Count * Size));
end;

function getenv(const Name: string): string;
var
  Buffer: array[0..32767] of Char;
  Len: Cardinal;
begin
  Len := GetEnvironmentVariable(PChar(Name), Buffer, SizeOf(Buffer));
  if Len > 0 then
    Result := string(Buffer)
  else
    Result := '';
end;

function libc_exit(ExitCode: Integer): Integer;
begin
  Halt(ExitCode);
  Result := ExitCode;
end;

function libc_abort: Integer;
begin
  RunError(255);
  Result := 0;
end;

function atexit(Proc: Pointer): Integer;
begin
  Result := 0; // Not implemented
end;

function strerror(ErrNum: Integer): PAnsiChar;
begin
  Result := PAnsiChar(AnsiString(SysErrorMessage(ErrNum)));
end;

function errno: Integer;
begin
  Result := GetLastError;
end;

end.