unit JVCSInterfaces;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  System.Classes, Winapi.Windows, System.SysUtils;

const
  IID_IJVCSRefresh: TGUID = '{06E01BC8-9022-482F-A466-323D606F7B61}';
  IID_IJVCSProjectManager: TGUID = '{745805C2-7138-40B5-9A60-644A2BA9F262}';

type
  TJVCSRefreshType = (rtConnected, rtDisconnected, rtRefresh,
    rtSelectedProjectChanged, rtSelectedModuleChanged, rtProjectClosing);

  IJVCSRefresh = interface
  ['{06E01BC8-9022-482F-A466-323D606F7B61}']
    procedure SimpleRefresh(ARefreshType: TJVCSRefreshType);
  end;

  TRefreshDispatcher = class(TObject)
  private
    FClientList: TThreadList;
  public
    constructor Create;
    destructor Destroy; override;

    procedure AddClient(AClient: TObject);
    procedure RemoveClient(AClient: TObject);

    procedure DispatchSimpleRefresh(ARefreshType: TJVCSRefreshType);
  end;

  IJVCSProjectManager = interface
  ['{745805C2-7138-40B5-9A60-644A2BA9F262}']
    procedure OpenProject(SelectedProjectID: Integer; SelectedProjectName: string);
    function GetSelectedModuleID: Integer;
    function GetSelectedModuleName: string;
    procedure ExecuteBugManager;
    procedure ExecuteProjectBugManager;
    procedure ExecuteModuleBugManager;
    procedure RefreshSingleModule(AModuleID: Integer);
    procedure ShowLineHistory(const AModuleName: string; const AModuleMember: string = '');
  end;

var
  RefreshDispatcher: TRefreshDispatcher;

implementation

constructor TRefreshDispatcher.Create;
begin
  inherited;
  FClientList := TThreadList.Create;
end;

destructor TRefreshDispatcher.Destroy;
begin
  FClientList.Free;
  inherited;
end;

procedure TRefreshDispatcher.AddClient(AClient: TObject);
var
  Unknown: IUnknown;
  LList: TList;
begin
  if AClient.GetInterface(IID_IJVCSRefresh, Unknown) then
  begin
    LList := FClientList.LockList;
    try
      if LList.IndexOf(AClient) = -1 then
        LList.Add(AClient);
    finally
      FClientList.UnlockList;
    end;
  end;
end;

procedure TRefreshDispatcher.RemoveClient(AClient: TObject);
var
  Index: Integer;
  LList: TList;
begin
  LList := FClientList.LockList;
  try
    Index := LList.IndexOf(AClient);
    if Index <> -1 then
      LList.Delete(Index);
  finally
    FClientList.UnlockList;
  end;
end;

procedure TRefreshDispatcher.DispatchSimpleRefresh(ARefreshType: TJVCSRefreshType);
var
  I: Integer;
  JVCSRefresh: IJVCSRefresh;
  RefreshList, LList: TList;
  ClientToRefresh: TObject;
  ObjectIsStillInList: Boolean;
begin
  RefreshList := TList.Create;
  try
    LList := FClientList.LockList;
    try
      for I := 0 to Pred(LList.Count) do
        RefreshList.Add(LList[I]);
    finally
      FClientList.UnlockList;
    end;

    for I := 0 to Pred(RefreshList.Count) do
    begin
      ClientToRefresh := TObject(RefreshList[I]);
      LList := FClientList.LockList;
      try
        ObjectIsStillInList := LList.IndexOf(ClientToRefresh) <> -1;
      finally
        FClientList.UnlockList;
      end;
      if ObjectIsStillInList and
        (ClientToRefresh.GetInterface(IID_IJVCSRefresh, JVCSRefresh)) then
        JVCSRefresh.SimpleRefresh(ARefreshType);
    end;
  finally
    RefreshList.Free;
  end;
end;

initialization
  RefreshDispatcher := TRefreshDispatcher.Create;
  
finalization
  FreeAndNil(RefreshDispatcher);

end.
