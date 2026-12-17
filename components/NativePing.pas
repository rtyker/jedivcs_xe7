unit NativePing;

// ICMP echo (ping) using the Windows IP Helper API (iphlpapi.dll) directly.
// Replaces the ICS TPing/Icmp components. Only RTL types (Winapi.IpExport, Winapi.WinSock)
// are used; IcmpCreateFile/IcmpSendEcho/IcmpCloseHandle are not declared in the XE7 RTL,
// so they are imported here.

interface

type
  TNativePingResult = record
    Success: Boolean;
    Status: Cardinal;       // IP_STATUS (IP_SUCCESS = 0 when the echo was answered)
    RoundTripMs: Cardinal;  // round trip time in milliseconds
    DataSize: Cardinal;     // bytes returned in the reply
    Ttl: Byte;              // TTL of the reply
    ErrorText: string;      // localized Windows message when not successful
  end;

// Sends one ICMP echo request to Host (name or dotted IPv4) and waits up to TimeoutMs.
function PingHost(const Host: string; TimeoutMs: Cardinal; PayloadSize: Word;
  out Outcome: TNativePingResult): Boolean;

implementation

uses
  Winapi.Windows, Winapi.WinSock, Winapi.IpExport, System.SysUtils;

function IcmpCreateFile: THandle; stdcall; external 'iphlpapi.dll';
function IcmpCloseHandle(IcmpHandle: THandle): BOOL; stdcall; external 'iphlpapi.dll';
function IcmpSendEcho(IcmpHandle: THandle; DestinationAddress: IPAddr; RequestData: Pointer;
  RequestSize: Word; RequestOptions: PIpOptionInformation; ReplyBuffer: Pointer;
  ReplySize: DWORD; Timeout: DWORD): DWORD; stdcall; external 'iphlpapi.dll';

const
  WSA_HOST_NOT_FOUND = 11001;   // WSAHOST_NOT_FOUND

var
  WSAData: TWSAData;
  WSAStarted: Boolean = False;

// Resolves Host to an IPv4 address in network byte order.
function ResolveIPv4(const Host: string; out Addr: IPAddr): Boolean;
var
  HostEnt: PHostEnt;
  AnsiHost: AnsiString;
  Parsed: u_long;
begin
  Result := False;
  AnsiHost := AnsiString(Host);

  Parsed := inet_addr(PAnsiChar(AnsiHost));
  if Parsed <> $FFFFFFFF then   // INADDR_NONE: not a dotted-quad address
  begin
    Addr := Parsed;
    Result := True;
    Exit;
  end;

  if not WSAStarted then
    Exit;
  HostEnt := gethostbyname(PAnsiChar(AnsiHost));
  if (HostEnt = nil) or (HostEnt^.h_addr_list = nil) or (HostEnt^.h_addr_list^ = nil) then
    Exit;
  Addr := PCardinal(HostEnt^.h_addr_list^)^;
  Result := True;
end;

function PingHost(const Host: string; TimeoutMs: Cardinal; PayloadSize: Word;
  out Outcome: TNativePingResult): Boolean;
var
  Handle: THandle;
  Addr: IPAddr;
  Payload: TArray<Byte>;
  ReplyBuf: TArray<Byte>;
  ReplyCount: DWORD;
  Reply: PICMP_ECHO_REPLY;
  I: Integer;
begin
  Outcome.Success := False;
  Outcome.Status := 0;
  Outcome.RoundTripMs := 0;
  Outcome.DataSize := 0;
  Outcome.Ttl := 0;
  Outcome.ErrorText := '';
  Result := False;

  if not ResolveIPv4(Host, Addr) then
  begin
    Outcome.ErrorText := SysErrorMessage(WSA_HOST_NOT_FOUND);
    Exit;
  end;

  Handle := IcmpCreateFile;
  if Handle = INVALID_HANDLE_VALUE then
  begin
    Outcome.ErrorText := SysErrorMessage(GetLastError);
    Exit;
  end;
  try
    SetLength(Payload, PayloadSize);
    for I := 0 to High(Payload) do
      Payload[I] := Byte(Ord('a') + (I mod 23));

    // reply structure + echoed payload + 8 bytes ICMP error header, as recommended by the API
    SetLength(ReplyBuf, SizeOf(ICMP_ECHO_REPLY) + PayloadSize + 8);
    ReplyCount := IcmpSendEcho(Handle, Addr, Pointer(Payload), PayloadSize, nil,
      @ReplyBuf[0], Length(ReplyBuf), TimeoutMs);
    if ReplyCount = 0 then
    begin
      // no reply: timeout or network error (GetLastError holds the IP_STATUS)
      Outcome.ErrorText := SysErrorMessage(GetLastError);
      Exit;
    end;

    Reply := PICMP_ECHO_REPLY(@ReplyBuf[0]);
    Outcome.Status := Reply^.Status;
    Outcome.RoundTripMs := Reply^.RoundTripTime;
    Outcome.DataSize := Reply^.DataSize;
    Outcome.Ttl := Reply^.Options.Ttl;
    Outcome.Success := (Reply^.Status = IP_SUCCESS);
    if not Outcome.Success then
      Outcome.ErrorText := SysErrorMessage(Reply^.Status);
    Result := Outcome.Success;
  finally
    IcmpCloseHandle(Handle);
  end;
end;

initialization
  WSAStarted := WSAStartup($0202, WSAData) = 0;

finalization
  if WSAStarted then
    WSACleanup;

end.
