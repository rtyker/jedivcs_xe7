unit EnumServices;

{$I COND_DEF.INC}

interface

uses
  System.Classes, Winapi.Windows, WinSvc;

type

  TEnumServiceStatus2 = record
    ServiceName: string;
    DisplayName: string;
    ServiceStatus: TServiceStatus;
  end;

  TServiceStatusArray = array of TEnumServiceStatus2;

  TServiceState = (ssActive, ssInactive, ssAll);

function KeyToServiceState(const Key: string): TServiceState;
procedure FillServiceStateStrings(Strings: TStrings);
function GetServices(ServiceState: TServiceState): TServiceStatusArray;

implementation

uses
  System.SysUtils;

const
  ServiceState_Key: array[TServiceState] of string[3] = ('A', 'I', 'ALL');
  ServiceState_Name: array[TServiceState] of string = ('Active', 'Inactive', 'All');

function KeyToServiceState(const Key: string): TServiceState;
begin
  for Result := Low(Result) to High(Result) do
    if CompareText(Key, ServiceState_Key[Result]) = 0 then exit;
  Result := ssActive;
end;

procedure FillServiceStateStrings(Strings: TStrings);
var
  i: TServiceState;
begin
  Strings.Clear;
  for i := Low(i) to High(i) do
    Strings.AddObject(ServiceState_Name[i], TObject(i));
end;

function GetServices(ServiceState: TServiceState): TServiceStatusArray;
type
  TEnumServiceStatusArray = array[0..0] of TEnumServiceStatus;
  PEnumServiceStatusArray = ^TEnumServiceStatusArray;
var
  lbRetVal: Boolean;
  SvcMgr, i, liLength, liServiceState: Integer;
  lwBytesNeeded, lwResumeHandle, lwServicesReturned: DWord;
  MyServiceStatus: PEnumServiceStatusArray;
begin
  SetLength(Result, 0);

  case ServiceState of
    ssActive: liServiceState := SERVICE_ACTIVE;
    ssInactive: liServiceState := SERVICE_INACTIVE;
    ssAll: liServiceState := SERVICE_ACTIVE or SERVICE_INACTIVE;
    else
      liServiceState := 0;
  end;

  //-- Get a handle to the Service Control Manager
  SvcMgr := OpenSCManager(nil, nil, SC_MANAGER_ENUMERATE_SERVICE);
  {$IFDEF D6_UP}
  if SvcMgr = 0 then RaiseLastOSError;
  {$ELSE}
  if SvcMgr = 0 then RaiseLastWin32Error;
  {$ENDIF}

  try
    //-- Initialize variables
    lwBytesNeeded := 0;
    lwResumeHandle := 0;
    lwServicesReturned := 0;

    //-- Get some memory for the Enum-Results
    GetMem(MyServiceStatus, 256);

    try
      repeat
        FillChar(PChar(MyServiceStatus)^, 256, 0);

        //-- enummerate all active services
        lbRetVal := EnumServicesStatus(SvcMgr, SERVICE_WIN32, liServiceState,
          PEnumServiceStatus(MyServiceStatus)^, 256, lwBytesNeeded,
          lwServicesReturned, lwResumeHandle);

        //-- if call fails and last error isn't ERROR_MORE_DATE,
        //-- we have a "real" error!
        if not lbRetVal then
        begin
          {$IFDEF D6_UP}
          if GetLastError <> ERROR_MORE_DATA then RaiseLastOSError;
          {$ELSE}
          if GetLastError <> ERROR_MORE_DATA then RaiseLastWin32Error;
          {$ENDIF}
        end;

        //-- build result Copy
        liLength := Length(Result);
        SetLength(Result, liLength + Integer(lwServicesReturned));
        for i := 0 to lwServicesReturned - 1 do
        begin
          Result[liLength + i].ServiceStatus := MyServiceStatus^[i].ServiceStatus;
          Result[liLength + i].DisplayName := MyServiceStatus^[i].lpDisplayName;
          Result[liLength + i].ServiceName := MyServiceStatus^[i].lpServiceName;
        end;

        //-- if we don't have a ResumeHandle, we're done
      until lwResumeHandle = 0;
    finally
      //-- free memory for Enum-Results
      FreeMem(MyServiceStatus);
    end;

  finally
    //-- release Service Control Manager handle
    CloseServiceHandle(SvcMgr);
  end;
end;


end.

