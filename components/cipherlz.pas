unit CipherLz;

{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

interface

uses
  Lzh, System.SysUtils;

procedure Encrypt(
    Src1        : PAnsiChar;
    Src1Len     : Integer;
    Src2        : PAnsiChar;
    Src2Len     : Integer;
    var aDst    : PAnsiChar;
    var aDstLen : Integer;
    Offset      : Integer);

procedure Decrypt(
    CmdBuf      : PAnsiChar;
    CmdLen      : Integer;
    var aDst    : PAnsiChar;
    var aDstLen : Integer);

implementation

type
    TLZObject = class(TObject)
    private
        FSrc1    : PAnsiChar;
        FSrc1Len : Integer;
        FSrc2    : PAnsiChar;
        FSrc2Len : Integer;
        FDst     : PAnsiChar;
        FDstLen  : Integer;
        FRdPtr   : Integer;
        FWrPtr   : Integer;
        procedure EncryptGetBytes(var DTA; NBytes : WORD; var Bytes_Got : Longword);
        procedure EncryptPutBytes(var DTA; NBytes : WORD; var Bytes_Got : Longword);
        procedure DecryptGetBytes(var DTA; NBytes : WORD; var Bytes_Got : Longword);
        procedure DecryptPutBytes(var DTA; NBytes : WORD; var Bytes_Got : Longword);
    end;

{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TLZObject.EncryptGetBytes(var DTA; NBytes : WORD; var Bytes_Got : Longword);
var
    P : PAnsiChar;
begin
    // Data is split into two buffers, we must get data from the first
    // buffer and when exhausted, from the second buffer.
    // Buffers may be empty or not assigned
    if (FRdPtr < FSrc1Len) and (FSrc1Len > 0) and (FSrc1 <> nil) then begin
        P         := FSrc1 + FrdPtr;
        Bytes_Got := FSrc1Len - FRdPtr;
        if Bytes_Got > NBytes then
            Bytes_Got := NBytes;
    end
    else begin
        if (FSrc2 = nil) or (FSrc2Len = 0) then begin
            P         := nil;
            Bytes_Got := 0
        end
        else begin
            P         := FSrc2 + FRdPtr - FSrc1Len;
            Bytes_Got := FSrc2Len - (FRdPtr - FSrc1Len);
        end;
        if Bytes_Got > NBytes then
            Bytes_Got := NBytes;
    end;
    if Bytes_Got > 0 then
        Move(P^, DTA, Bytes_Got);
    Inc(FRdPtr, Bytes_Got);
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TLZObject.EncryptPutBytes(var DTA; NBytes : WORD; var Bytes_Got : Longword);
var
    Src : PAnsiChar;
    Dst : PAnsiChar;
    I   : Integer;
begin
    if NBytes <= 0 then
        Exit;
    Bytes_Got := NBytes;
    Src       := @DTA;
    Dst       := FDst + FWrPtr;
    for I := 0 to NBytes - 1 do begin
        Dst^ := Src^;
        Inc(Src);
        { We must escape some characters because they are used as }
        { delimiters in MidWare protocol                          }
        case Dst^ of
        #0:  begin
                 Dst^ := #4;
                 Inc(Dst);
                 Inc(FWrPtr);
                 Dst^ := #7;
             end;
        #4:  begin
                 Dst^ := #4;
                 Inc(Dst);
                 Inc(FWrPtr);
                 Dst^ := #4;
             end;
        #10: begin
                 Dst^ := #4;
                 Inc(Dst);
                 Inc(FWrPtr);
                 Dst^ := #6;
             end;
        #13: begin
                 Dst^ := #4;
                 Inc(Dst);
                 Inc(FWrPtr);
                 Dst^ := #5;
             end;
        end;
        Inc(Dst);
        Inc(FWrPtr);
        if FWrPtr > (FDstLen - 3) then begin
            // We need to enlarge the buffer. Add 1KB
            Inc(FDstLen, 1024);
            ReallocMem(FDst, FDstLen);
            Dst := FDst + FWrPtr;
        end;
    end;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure Encrypt(
    Src1        : PAnsiChar;
    Src1Len     : Integer;
    Src2        : PAnsiChar;
    Src2Len     : Integer;
    var aDst    : PAnsiChar;
    var aDstLen : Integer;
    Offset      : Integer);
var
    Lzh           : TLZH;
    LzObject      : TLZObject;
    Bytes_Written : LongInt;
    Buf           : AnsiString;
begin
    Lzh := TLzh.Create;
    try
        LzObject := TLZObject.Create;
        try
            LzObject.FSrc1    := Src1;
            LzObject.FSrc1Len := Src1Len;
            LzObject.FSrc2    := Src2;
            LzObject.FSrc2Len := Src2Len;
            // Create an output buffer
            LzObject.FDstLen := (((Src1Len + Src2Len) div 1024) + 1) * 1024;
            GetMem(LzObject.FDst, LzObject.FDstLen);
            // Reset pointers
            LzObject.FRdPtr := 0;
            LzObject.FWrPtr := Offset + 8;
            // Save length in destination
            Buf := IntToHex(Src1Len + Src2Len, 8);
            Move(Buf[1], LzObject.FDst[Offset], 8);
            Bytes_Written   := 0;
            Lzh.LZHPack(Bytes_Written,
                        LzObject.EncryptGetBytes,
                        LzObject.EncryptPutBytes);
            aDst    := LzObject.FDst;
            aDstLen := LzObject.FWrPtr;
            // Adjust buffer size
            ReallocMem(aDst, aDstLen);
        finally
            LzObject.Destroy;
        end;
    finally
        Lzh.Destroy;
    end;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TLzObject.DecryptGetBytes(var DTA; NBytes : WORD; var Bytes_Got : Longword);
var
    Src : PAnsiChar;
    Dst : PAnsiChar;
begin
    Bytes_Got := 0;
    Dst       := @DTA;
    Src       := FSrc1 + FRdPtr;
    while Bytes_Got < NBytes do begin
        if FRdPtr >= FSrc1Len then   // No more data
            break;
        if Src^ <> #4 then
            Dst^ := Src^
        else begin
            Inc(Src);
            Inc(FRdPtr);
            case Src^ of
            #4 : Dst^ := #4;
            #5 : Dst^ := #13;
            #6 : Dst^ := #10;
            #7 : Dst^ := #0;
            end;
        end;
        Inc(Dst);
        Inc(Src);
        Inc(FRdPtr);
        Inc(Bytes_Got);
    end;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure TLzObject.DecryptPutBytes(var DTA; NBytes : WORD; var Bytes_Got : Longword);
begin
    Bytes_Got := NBytes;
    if NBytes <= 0 then
        Exit;
    Move(DTA, FDst[FWrPtr], NBytes);
    Inc(FWrPtr, NBytes);
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}
procedure Decrypt(
    CmdBuf      : PAnsiChar;
    CmdLen      : Integer;
    var aDst    : PAnsiChar;
    var aDstLen : Integer);
var
    Lzh           : TLZH;
    LzObject      : TLZObject;
    I             : Integer;
    Len           : Integer;
begin
    Lzh := TLzh.Create;
    try
        LzObject := TLZObject.Create;
        try
            // First 8 bytes are original data size in ascii-hex
            Len := 0;
            for I := 0 to 7 do begin
                if CmdBuf[I] in ['0'..'9'] then
                    Len := (Len * 16) + Ord(Cmdbuf[I]) - Ord('0')
                else
                    Len := (Len * 16) + (Ord(Cmdbuf[I]) and 15) + 9;
            end;
            LzObject.FSrc1    := CmdBuf + 8;
            LzObject.FSrc1Len := CmdLen - 8;
            LzObject.FDstLen  := Len;
            LzObject.FRdPtr   := 0;
            LzObject.FWrPtr   := 0;
            GetMem(LzObject.FDst, LzObject.FDstLen);
            Lzh.LZHUnpack(LzObject.FDstLen,
                          LzObject.DecryptGetBytes,
                          LzObject.DecryptPutBytes);
            aDst    := LzObject.FDst;
            aDstLen := LzObject.FDstLen;
        finally
            LzObject.Destroy;
        end;
    finally
        Lzh.Destroy;
    end;
end;


{* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *}

end.

