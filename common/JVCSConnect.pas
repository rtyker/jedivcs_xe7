unit JVCSConnect;

{$I jedi.inc}
{$I compopt.inc}

{$DEFINE USECLIENTDISPATCHER}
{$DEFINE INTERNALOBJECTEXECUTION}

interface

uses
  System.Classes, System.SysUtils, ApsCli, CBroker, JVCSTypes,
  JVCSClientObjBase    {$IFDEF USECLIENTDISPATCHER},
  JVCSClientDispatcher    {$ENDIF USECLIENTDISPATCHER};

type
  TJVCSConnection = class(TComponent)
  private
    FAppSrvClient: TAppSrvClient;
    FBytesReceived: Int64;
    FBytesSent: Int64;
    FLoginMessage: string;
    FLoginTime: TDateTime;
    {$IFDEF USECLIENTDISPATCHER}
    FClientDispatcher: TJVCSClientDispatcher;
    {$ENDIF USECLIENTDISPATCHER}
    FRequestCount: Int64;
//THu    FServerTimeZone: TDateTime;
    FServerType: string;
    FStreamedActive: Boolean;
    FUserData: TUserData;
    FUserName: string;
    FUserPassword: string;

    FOnRequestStart: TNotifyEvent;
    FOnRequestEnd: TNotifyEvent;

    FSupportedFunctions: TStringList;
    FSupportedFunctionsReaded: Boolean;

    function GetServer: string;
    function GetStatistics(Index: Integer): Int64;
    function GetPort: string;
    function GetUserData(Index: Integer): Integer;
    procedure InternalClientObjCreate(Sender: TObject; ClientObject: TClientObject);
    {$IFDEF USECLIENTDISPATCHER}
    procedure InternalClientObjDestroy(Sender: TObject; ClientObject: TClientObject);
    {$ENDIF USECLIENTDISPATCHER}
    procedure InternalExecuteObject(ClientObject: TClientObject);
    procedure InternalRequestDone(Sender: TObject; Error: Integer);
    procedure InternalSendRequest(const FunctionCode: string);
    procedure ReadSupportedFunctions;
    procedure SetServer(const Value: string);
    procedure SetPort(const Value: string);
    procedure SetUserName(const Value: string);
    procedure SetUserPassword(const Value: string);
  protected
    FServerVersion: Integer;
    procedure ClearLoginInfo; virtual;
    function GetActive: Boolean;
    procedure SetActive(Value: Boolean); virtual;
    procedure SetTransactionID(const Value: Integer);
    procedure SetUserID(const Value: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure Loaded; override;
    procedure SendRequest(AnInstance: TJVCSClientObject);
    function SupportsFunction(const AClass: TClientObjectClass): Boolean;
    function SupportsFunctionCode(const AFunctionCode: string): Boolean;

    property TransactionID: Integer index 1 read GetUserData;
    property UserID: Integer index 0 read GetUserData;
  published
    property Active: Boolean read GetActive write SetActive;
    property BytesSent: Int64 index 0 read GetStatistics;
    property BytesReceived: Int64 index 1 read GetStatistics;
    property LoginMessage: string read FLoginMessage;
    property LoginTime: TDateTime read FLoginTime;
    property Server: string read GetServer write SetServer;
//THu    property ServerTimeZone: TDateTime read FServerTimeZone;
    property ServerType: string read FServerType;
    property ServerVersion: Integer read FServerVersion;
    property Port: string read GetPort write SetPort;
    property RequestCount: Int64 index 2 read GetStatistics;
    property UserName: string read FUserName write SetUserName;
    property UserPassword: string read FUserPassword write SetUserPassword;

    property OnRequestEnd: TNotifyEvent read FOnRequestEnd write FOnRequestEnd;
    property OnRequestStart: TNotifyEvent read FOnRequestStart write FOnRequestStart;
  end;

implementation

uses
  Winapi.Windows, {$IFDEF OVERBYTEV6_UP}    OverbyteIcsWSocket, {$ELSE}    WSocket,
  {$ENDIF OVERBYTEV6_UP}    TZHandling, JVCSClientConsts, JVCSCrypt,
  JVCSClientFunctions, JVCSFunctions, JVCSClientObj, JVCSNewClientObj;

type
  THackClientObject = class(TClientObject);

{ TJVCSConnection private }

procedure TJVCSConnection.ClearLoginInfo;
begin
  FUserData.UserID := -1;
  FUserData.TransactionID := -1;
  FLoginTime := 0;
  FLoginMessage := '';
//THu  FServerTimeZone := 0;
  FServerType := '';
  FServerVersion := -1;

  FBytesReceived := 0;
  FBytesSent := 0;
  FRequestCount := 0;
  FSupportedFunctionsReaded := False;
  {$IFDEF USECLIENTDISPATCHER}
  FClientDispatcher.KillUnusedClients;
  {$ENDIF USECLIENTDISPATCHER}
end;

function TJVCSConnection.GetActive: Boolean;
begin
  with FUserData do
    Result := (UserID <> -1) and (TransactionID <> -1);
end;

function TJVCSConnection.GetServer: string;
begin
  Result := FAppSrvClient.Server;
end;

function TJVCSConnection.GetStatistics(Index: Integer): Int64;
begin
  case Index of
    0:
      Result := FBytesSent;
    1:
      Result := FBytesReceived;
    2:
      Result := FRequestCount;
    else
      Result := 0;
  end;
end;

function TJVCSConnection.GetPort: string;
begin
  Result := FAppSrvClient.Port;
end;

function TJVCSConnection.GetUserData(Index: Integer): Integer;
begin
  case Index of
    0:
      Result := FUserData.UserID;
    1:
      Result := FUserData.TransactionID;
    else
      Result := -1;
  end;
end;

procedure TJVCSConnection.InternalClientObjCreate(Sender: TObject; ClientObject: TClientObject);
{$IFDEF USECLIENTDISPATCHER}
var
  NewAppSrvClient: TJVCSAppSrvClient;
  HackedClientObject: THackClientObject;
{$ENDIF USECLIENTDISPATCHER}  
begin
  if ClientObject is TJVCSLogin then
    with TJVCSLogin(ClientObject) do
    begin
      UserName := FUserName;
      UserPassword := FUserPassword;
      ClientVersion := 239;
      //THu ClientTimestamp := FLoginTime;
      (*
         Use (local) servertime from GET_SERVER_TIME for Login.
      *)
      ServerTimestamp := FLoginTime;
    end
  else
  if ClientObject is TJVCSLogout then
    with TJVCSLogout(ClientObject) do
      UserID := FUserData.UserID;
  {$IFDEF USECLIENTDISPATCHER}
  if Assigned(ClientObject) then
  begin
    HackedClientObject := THackClientObject(ClientObject);
    NewAppSrvClient := FClientDispatcher.GetJVCSAppSrvClient;
    NewAppSrvClient.FunctionCode:= HackedClientObject.FFunctionCode;
    NewAppSrvClient.Answer:= HackedClientObject.FResponseBuffer;
    NewAppSrvClient.OnRequestDone:= HackedClientObject.RequestDone;
    NewAppSrvClient.OnSocksError:= HackedClientObject.SocksError;
    HackedClientObject.FAppSrvClient.Free;
    HackedClientObject.FAppSrvClient := NewAppSrvClient;
  end;
  if ClientObject is TJVCSLogin then
    Sleep(1);
  {$ENDIF USECLIENTDISPATCHER}
end;

{$IFDEF USECLIENTDISPATCHER}
procedure TJVCSConnection.InternalClientObjDestroy(Sender: TObject; ClientObject: TClientObject);
begin
  if Assigned(ClientObject) and Assigned(ClientObject.AppSrvClient) and
    (ClientObject.AppSrvClient is TJVCSAppSrvClient) then
  begin
    TJVCSAppSrvClient(ClientObject.AppSrvClient).Busy := False;
    THackClientObject(ClientObject).FAppSrvClient := nil;
  end;
end;
{$ENDIF USECLIENTDISPATCHER}

procedure TJVCSConnection.InternalRequestDone(Sender: TObject; Error: Integer);
var
  ClientObject: TClientObject;
begin
  Inc(FRequestCount);
  with (Sender as TClientObject), AppSrvClient do
  begin
    Inc(FBytesSent, RequestHeaderLen + RequestBodyLen);
    if Assigned(Answer) then
      Inc(FBytesReceived, Answer.HeaderSize + Answer.DataBufferSize);
  end;

  ClientObject := Sender as TClientObject;
  THackClientObject(ClientObject).FAnswerArrived := True;
  ClientObject.ProcessRequest(Sender, Error);

  if Sender is TJVCSGetServerTime then
    with TJVCSGetServerTime(Sender) do
    begin
      // used for password encryption in login !
      FLoginTime := ServerTime;
//THu      FServerTimeZone := LocalGMTDiff;
    end
  else
  if Sender is TJVCSLogin then
    with TJVCSLogin(Sender) do
    begin
      if Accepted then
      begin
        FUserData.UserID := UserID;
        FUserData.TransactionID := TransactionID;
        FServerType := ServerType;
        FServerVersion := ServerVersion;
        FLoginMessage := LoginMessage;
      end
      else
      begin
        ClearLoginInfo;
        raise EJVCSClient.Create(LoginMessage);
      end;
    end
  else
  if Sender is TJVCSLogout then
    ClearLoginInfo
  else
  if Sender is TJVCSGetProjectId then
    with TJVCSGetProjectId(Sender) do
      FUserData.TransactionID := TransactionID;
  if Assigned(FOnRequestEnd) then
    FOnRequestEnd(Self);
end;

procedure TJVCSConnection.InternalSendRequest(const FunctionCode: string);
var
  GetServerTime: TJVCSGetServerTime;
  Login: TJVCSLogin;
  Logout: TJVCSLogout;
begin
  if FunctionCode = 'GET_SERVER_TIME' then
  begin
    GetServerTime := TJVCSGetServerTime.Create(nil);
    try
      InternalExecuteObject(GetServerTime);
    finally
      FreeAndNil(GetServerTime);
    end;
  end
  else
  if FunctionCode = 'LOGIN' then
  begin
    Login := TJVCSLogin.Create(nil);
    try
      InternalExecuteObject(Login);
    finally
      FreeAndNil(Login);
    end;
  end
  else
  if FunctionCode = 'LOGOUT' then
  begin
    Logout := TJVCSLogout.Create(nil);
    try
      InternalExecuteObject(Logout);
    finally
      FreeAndNil(Logout);
    end;
  end;
end;

procedure TJVCSConnection.ReadSupportedFunctions;
var
  GetSupportedFunctions: TJVCSGetSupportedFunctions;
  I: Integer;
begin
  if not FSupportedFunctionsReaded then
  begin
    FSupportedFunctions.Clear;
    FSupportedFunctionsReaded := True;
    if ServerVersion >= 250 then
    begin
      GetSupportedFunctions := TJVCSGetSupportedFunctions.Create(nil);
      try
        try
          SendRequest(GetSupportedFunctions);
          for I := 0 to Pred(GetSupportedFunctions.OutputItemCount) do
            FSupportedFunctions.Add(GetSupportedFunctions.OutputItems[I].FunctionName);
        except
        //todo check exception
        end;
      finally
        FreeAndNil(GetSupportedFunctions);
      end;
    end;
  end;
end;

procedure TJVCSConnection.SetActive(Value: Boolean);
begin
  if Value <> GetActive then
  begin
    if Value then
    begin
      if csLoading in ComponentState then
        FStreamedActive := True
      else
      begin
        ClearLoginInfo;
        InternalSendRequest('GET_SERVER_TIME');
        InternalSendRequest('LOGIN');
      end;
    end
    else
      InternalSendRequest('LOGOUT');
  end;
end;

procedure TJVCSConnection.SetServer(const Value: string);
begin
  if AnsiCompareText(Value, GetServer) <> 0 then
  begin
    SetActive(False);
    FAppSrvClient.Server := Value;
  end;
end;

procedure TJVCSConnection.SetPort(const Value: string);
begin
  if AnsiCompareText(Value, GetPort) <> 0 then
  begin
    SetActive(False);
    FAppSrvClient.Port := Value;
  end;
end;

procedure TJVCSConnection.SetUserName(const Value: string);
begin
  if Value <> FUserName then
  begin
    SetActive(False);
    FUserName := Value;
  end;
end;

procedure TJVCSConnection.SetUserPassword(const Value: string);
begin
  if Value <> FUserPassword then
  begin
    SetActive(False);
    FUserPassword := Value;
  end;
end;

{ TJVCSConnection protected }

procedure TJVCSConnection.SetTransactionID(const Value: Integer);
begin
  FUserData.TransactionID := Value;
end;

procedure TJVCSConnection.SetUserID(const Value: Integer);
begin
  FUserData.UserID := Value;
end;

{ TJVCSConnection public }

constructor TJVCSConnection.Create(AOwner: TComponent);
var
  sCryptDLLFileName: string;
begin
  inherited Create(AOwner);
  FStreamedActive := False;
  {$IFDEF USECLIENTDISPATCHER}
  //USc 09.01.2004 should be created before ClearLoginInfo is called because it's used there
  FClientDispatcher := TJVCSClientDispatcher.Create;
  {$ENDIF USECLIENTDISPATCHER}
  //USc 09.01.2004 should be done before raising the dll-exception otherwise an exception
  //  will be raised in .Destroy/SetActive and the user won't get the dll-exception
  ClearLoginInfo;
  //try to load the crypt-DLL
  sCryptDLLFileName := GetSelfFileLocation + cCryptDLLName;
  if not LoadFVCSCrypt(sCryptDLLFileName) then
    raise EJVCSClient.CreateFmt(SDLLError, [sCryptDLLFileName]);
  FAppSrvClient := TAppSrvClient.Create(nil);
  FAppSrvClient.SocksAuthentication := socksNoAuthentication;
  FSupportedFunctions := TStringList.Create;
  FSupportedFunctions.Sorted := True;
  FSupportedFunctionsReaded := False;
end;

destructor TJVCSConnection.Destroy;
begin
  FreeAndNil(FSupportedFunctions);
  SetActive(False);
  {$IFDEF USECLIENTDISPATCHER}
  FreeAndNil(FClientDispatcher);
  {$ENDIF USECLIENTDISPATCHER}
  FreeAndNil(FAppSrvClient);
  inherited Destroy;
end;

procedure TJVCSConnection.Loaded;
begin
  inherited Loaded;
  SetActive(FStreamedActive);
end;

procedure TJVCSConnection.InternalExecuteObject(ClientObject: TClientObject);
var
  HackClientObject: THackClientObject;
begin
  HackClientObject := THackClientObject(ClientObject);
  HackClientObject.FUserData := Integer(@FUserData);
  if Assigned(FOnRequestStart) then
    FOnRequestStart(Self);
  InternalClientObjCreate(Self, HackClientObject);
  try
    HackClientObject.FOnDisplay := nil; //InternalDisplay;
    HackClientObject.FFuncRequestDone:= nil; //FuncRequestDone;
    HackClientObject.FOnRequestDone:= InternalRequestDone; //ClientObjectRequestDone;
    HackClientObject.FResponseBroker:= nil;
    HackClientObject.FUserData := Integer(@FUserData);
    HackClientObject.FIniFileName:= ''; //FIniFileName;
    if Assigned(HackClientObject.FAppSrvClient) then
    begin
      HackClientObject.FAppSrvClient.Port:= FAppSrvClient.Port;
      HackClientObject.FAppSrvClient.Server:= FAppSrvClient.Server;
      HackClientObject.FAppSrvClient.SocksServer:= FAppSrvClient.SocksServer;
      HackClientObject.FAppSrvClient.SocksPort:= FAppSrvClient.SocksPort;
      HackClientObject.FAppSrvClient.SocksUsercode:= FAppSrvClient.SocksUsercode;
      HackClientObject.FAppSrvClient.SocksPassword:= FAppSrvClient.SocksPassword;
      HackClientObject.FAppSrvClient.SocksAuthentication:= FAppSrvClient.SocksAuthentication;
    end;
    HackClientObject.Initialize;

    HackClientObject.FAnswerArrived:= False;
    HackClientObject.Execute;
  finally
    {$IFDEF USECLIENTDISPATCHER}
    InternalClientObjDestroy(Self, HackClientObject);
    {$ENDIF USECLIENTDISPATCHER}
  end;
end;

procedure TJVCSConnection.SendRequest(AnInstance: TJVCSClientObject);
begin
  SetActive(True);
  InternalExecuteObject(AnInstance);
end;

function TJVCSConnection.SupportsFunction(const AClass: TClientObjectClass): Boolean;
var
  S: string;
begin
  ReadSupportedFunctions;
  if Assigned(AClass) and (FSupportedFunctions.Count > 0) then
  begin
    S := GetFunctionCode(AClass);
    Result := FSupportedFunctions.IndexOf(S) <> -1;
  end
  else
    Result := False;
end;

function TJVCSConnection.SupportsFunctionCode(const AFunctionCode: string): Boolean;
begin
  Result := FSupportedFunctions.IndexOf(AFunctionCode) <> -1;
end;

end.
