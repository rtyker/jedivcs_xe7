unit BFCrypt;

// Replacement for the BFCrypt unit used by the JVCS GUI. The original source is not
// part of the mirror. The GUI only needs the Base64 helpers (values stored in the registry),
// so they are implemented here on top of System.NetEncoding (XE7 RTL).
// Bytes are taken with TEncoding.ANSI, the same byte-for-byte behaviour as the D7 AnsiString code.

interface

uses
  System.Classes;

function Base64Encode(const Value: string): string;
function Base64Decode(const Value: string): string;

// Blowfish file encryption of the module data (EncryptModuleData option).
// STUB: the original BFCrypt implementation is not available. These return False, so the
// encrypted check-in/check-out paths report an error instead of writing unencrypted data.
function BlowFishEncode(Owner: TComponent; const Key, SrcFile, DstFile: string): Boolean;
function BlowFishDecode(Owner: TComponent; const Key, SrcFile, DstFile: string): Boolean;

implementation

uses
  System.SysUtils, System.NetEncoding;

function BlowFishEncode(Owner: TComponent; const Key, SrcFile, DstFile: string): Boolean;
begin
  Result := False;
end;

function BlowFishDecode(Owner: TComponent; const Key, SrcFile, DstFile: string): Boolean;
begin
  Result := False;
end;

function Base64Encode(const Value: string): string;
begin
  Result := TNetEncoding.Base64.EncodeBytesToString(TEncoding.ANSI.GetBytes(Value));
end;

function Base64Decode(const Value: string): string;
begin
  Result := TEncoding.ANSI.GetString(TNetEncoding.Base64.DecodeStringToBytes(Value));
end;

end.
