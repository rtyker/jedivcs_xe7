unit StrUtilsD5;

{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

interface

uses
  System.SysUtils, System.StrUtils;

// UTF8-Routinen aus JvGnugetTextD5.pas Project-JEDI

type
  UTF8String = AnsiString;

// These functions are now in System.StrUtils/System.SysUtils in modern Delphi
// Kept for compatibility with old code

function LeftStr(const Text: String; const Len: Integer): String;
function RightStr(const Text: String; const Len: Integer): String;
function MidStr(const Text: String; const Start, Len: Integer): String;
function DupeString(const Text: string; Len: Integer): string;
function IfThen(Value: Boolean; const TrueStr: String; const FalseStr: String = ''): String; overload;
function Utf8Decode(const S: UTF8String): WideString;
function Utf8Encode(const WS: WideString): UTF8String;

implementation

uses
  Winapi.Windows;

function Utf8Decode(const S: UTF8String): WideString;
var
  N: Integer;
begin
  Result := '';
  if Length(S) = 0 then
    Exit;
  N := MultiByteToWideChar(CP_UTF8, 0, PAnsiChar(S), Length(S), nil, 0);
  SetLength(Result, N);
  if N > 0 then
    MultiByteToWideChar(CP_UTF8, 0, PAnsiChar(S), Length(S), PWideChar(Result), N);
end;

function Utf8Encode(const WS: WideString): UTF8String;
var
  N: Integer;
begin
  Result := '';
  if Length(WS) = 0 then
    Exit;
  N := WideCharToMultiByte(CP_UTF8, 0, PWideChar(WS), Length(WS), nil, 0, nil, nil);
  SetLength(Result, N);
  if N > 0 then
    WideCharToMultiByte(CP_UTF8, 0, PWideChar(WS), Length(WS), PAnsiChar(Result), N, nil, nil);
end;

function IfThen(Value: Boolean; const TrueStr: String; const FalseStr: String = ''): String; overload;
begin
  if Value then
    Result := TrueStr
  else
    Result := FalseStr;
end;

function LeftStr(const Text: String; const Len: Integer): String;
begin
  Result := System.StrUtils.LeftStr(Text, Len);
end;

function RightStr(const Text: String; const Len: Integer): String;
begin
  Result := System.StrUtils.RightStr(Text, Len);
end;

function MidStr(const Text: String; const Start, Len: Integer): String;
begin
  Result := System.StrUtils.MidStr(Text, Start, Len);
end;

function DupeString(const Text: string; Len: Integer): string;
begin
  Result := System.StrUtils.DupeString(Text, Len);
end;

end.