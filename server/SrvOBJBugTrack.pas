unit SrvOBJBugTrack;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  System.SysUtils, SrvConst, SrvCustomSrvOBJ, SrvUDRec, SrvDBDef, SrvAccessDef;

type
  TServerObjectGET_BUGS = class(TFVCSServerObject)
  public
    procedure Execute; override;
  end;

  TServerObjectGET_BUGS_BY_PROJECT = class(TFVCSServerObject)
  public
    procedure Execute; override;
  end;

  TServerObjectGET_BUGS_BY_MODULE = class(TFVCSServerObject)
  public
    procedure Execute; override;
  end;

  TServerObjectGET_MOST_SEVERE_BUGS = class(TFVCSServerObject)
  public
    procedure Execute; override;
  end;

  TServerObjectADD_UPDATE_BUG = class(TFVCSServerObject)
  public
    procedure Execute; override;
  end;

  TServerObjectREMOVE_BUG = class(TFVCSServerObject)
  public
    procedure Execute; override;
  end;

  TServerObjectASSIGN_REMOVE_BUG = class(TFVCSServerObject)
  public
    procedure Execute; override;
  end;

  TServerObjectENABLE_MODULE_PROJECT_BUG = class(TFVCSServerObject)
  public
    procedure Execute; override;
  end;

  TServerObjectBUGS_USED_BY = class(TFVCSServerObject)
  public
    procedure Execute; override;
  end;

implementation

{==============================================================================
  Add or remove a bug to a project/module

        Record  Field
        ======  =====
  Request:  0: [0]Transaction number     - Integer
               [1]Access ID              - Integer

            1: [0]Project/Module ID      - Integer
               [1]Bug ID                 - Integer
               [2]Project related        - Boolean
               [3]add the bug            - Boolean

  Response: 0: [0]Bug added              - Boolean

  Expected Result Status: 200 = OK/ 400 = bad request/ 403 = forbidden
 ==============================================================================}
procedure TServerObjectASSIGN_REMOVE_BUG.Execute;
const
  RequestedRights = LevelRW;
var
  UData: PUserDataRecord;
  FQuery: TSrvQuery;
  TANr,
  AccessID,
  GrantedRights,
  ItemID,
  BugID: Integer;
  ProjectRelated,
  AddBug,
  AlreadyAssiged: Boolean;
begin
  {$IFDEF DEBUG}
  InitDebugMessage;
  {$ENDIF DEBUG}
  try
    FRequestBuffer.First;
    TANr := StrToInt(FRequestBuffer.Fields[0]);
    AccessID := StrToInt(FRequestBuffer.Fields[1]);
    UData := PUserDataRecord(FUserData);
    GrantedRights := GetProjectRelatedRight(UData.DBPath, AccessID, TANr,
                                         RequestedRights, UData.LogAccessFault);
    if GrantedRights < RequestedRights then
    begin
      FResultStatus := 403; // forbidden
      FResponseBuffer.Rewrite;
      if GrantedRights > -1 then
        FResponseBuffer.WriteFields(False,
         [Format(Levels, [AccLevel[RequestedRights], AccLevel[GrantedRights]])])
      else
        FResponseBuffer.WriteFields(False, [Unknown]);
      Finish;
      Exit;
    end;
    FRequestBuffer.Next;

    ItemID := StrToInt(FRequestBuffer.Fields[0]);
    BugID := StrToInt(FRequestBuffer.Fields[1]);
    ProjectRelated := (FRequestBuffer.Fields[2] = '1');
    AddBug := (FRequestBuffer.Fields[3] = '1');

    FResponseBuffer.Rewrite;
    AlreadyAssiged := False;
    FQuery := TSrvQuery.Create(Self);
    try
      FQuery.SQLConnection := DMMain.SQLConn;
      with FQuery do
      begin
        if AddBug then
        begin
          // add bug link
          // check if the bug is already assinged to the project
          SQL.Clear;
          if ProjectRelated then
          begin
            SQL.Add('SELECT projectid FROM pjbugs');
            SQL.Add('WHERE projectid = :itemid');
          end
          else
          begin
            SQL.Add('SELECT moduleid FROM mdbugs');
            SQL.Add('WHERE moduleid = :itemid');
          end;
          SQL.Add('AND bugid = :bugid');
          ParamByName('ITEMID').AsInteger := ItemID;
          ParamByName('BUGID').AsInteger := BugID;
          Open;
          AlreadyAssiged := not Eof;
          Close;
          if not AlreadyAssiged then
          begin
            // no, add it
            SQL.Clear;
            if ProjectRelated then
            begin
              {$IFNDEF MSSQLSRV}
              SQL.Add('INSERT INTO pjbugs (recordid, bugid, projectid)');
              {$ELSE}
              SQL.Add('INSERT INTO pjbugs (bugid, projectid)');
              {$ENDIF ~MSSQLSRV}
              SQL.Add(Format('VALUES (%s', [GetInsertKeyFieldValueStr('pjbugs')]));              
              SQL.Add(':bugid, :projectid)');
              ParamByName('PROJECTID').AsInteger := ItemID;
              ParamByName('BUGID').AsInteger := BugID;
            end // if ProjectRelated then
            else
            begin
              {$IFNDEF MSSQLSRV}
              SQL.Add('INSERT INTO mdbugs (recordid, bugid, moduleid) ');
              {$ELSE}
              SQL.Add('INSERT INTO mdbugs (bugid, moduleid) ');
              {$ENDIF ~MSSQLSRV}
              SQL.Add(Format('VALUES (%s', [GetInsertKeyFieldValueStr('mdbugs')]));
              SQL.Add(':bugid, :moduleid)');
              ParamByName('MODULEID').AsInteger := ItemID;
              ParamByName('BUGID').AsInteger := BugID;
            end; // else if ProjectRelated then
            ExecSQL;
          end; // if not AlreadyAssiged then
        end // if AddBug then begin
        else
        begin
          // remove the bug link
          SQL.Clear;
          if ProjectRelated then
          begin
            SQL.Add('DELETE FROM pjbugs');
            SQL.Add('WHERE projectid = :itemid');
          end // if ProjectRelated then
          else
          begin
            SQL.Add('DELETE FROM mdbugs');
            SQL.Add('WHERE moduleid = :itemid');
          end; // else if ProjectRelated then
          SQL.Add('AND bugid = :bugid');
          ParamByName('ITEMID').AsInteger := ItemID;
          ParamByName('BUGID').AsInteger := BugID;
          ExecSQL;
        end; // else if AddBug then begin
      end; // with FQuery do begin
    finally
      FQuery.Free;
    end;
    if AddBug then
      FResponseBuffer.WriteFields(True, [not AlreadyAssiged])
    else
      FResponseBuffer.WriteFields(True, [True]);
    FResultStatus := 200; // OK
    {$IFDEF DEBUG}
    ExitDebugMessage;
    {$ENDIF DEBUG}
  except
    on E:Exception do
    begin
      {$IFDEF LOGEXCEPTION}
      TriggerDisplay(' !! ' + Format(SrvException, [FFunctionCode, E.Message]));
      {$ENDIF LOGEXCEPTION}
      FResultStatus := 400; // bad request
      FResponseBuffer.Rewrite;
      FResponseBuffer.WriteFields(False,
                            [Format(SrvException, [FFunctionCode, E.Message])]);
    end;
  end;
  Finish;
end;
{==============================================================================
  Mark a project/module specific bug as Done/not Done

        Record  Field
        ======  =====
  Request:  0: [0]Transaction number     - Integer
               [1]Access ID              - Integer

            1: [0]Project/Module ID      - Integer
               [1]Bug ID                 - Integer
               [2]Project related        - Boolean
               [3]Done                   - Boolean

  Response: 0: [0]Bug added              - Boolean

  Expected Result Status: 200 = OK/ 400 = bad request/ 403 = forbidden
 ==============================================================================}
procedure TServerObjectENABLE_MODULE_PROJECT_BUG.Execute;
const
  RequestedRights = LevelRW;
var
  UData: PUserDataRecord;
  FQuery: TSrvQuery;
  TANr,
  AccessID,
  GrantedRights,
  ItemID,
  BugID: Integer;
  ProjectBug,
  EnableBug: Boolean;
begin
  {$IFDEF DEBUG}
  InitDebugMessage;
  {$ENDIF DEBUG}
  try
    FRequestBuffer.First;
    TANr := StrToInt(FRequestBuffer.Fields[0]);
    AccessID := StrToInt(FRequestBuffer.Fields[1]);
    UData := PUserDataRecord(FUserData);
    GrantedRights := GetProjectRelatedRight(UData.DBPath, AccessID, TANr,
                                         RequestedRights, UData.LogAccessFault);
    if GrantedRights < RequestedRights then
    begin
      FResultStatus := 403; // forbidden
      FResponseBuffer.Rewrite;
      if GrantedRights > -1 then
        FResponseBuffer.WriteFields(False,
         [Format(Levels, [AccLevel[RequestedRights], AccLevel[GrantedRights]])])
      else
        FResponseBuffer.WriteFields(False, [Unknown]);
      Finish;
      Exit;
    end;
    FRequestBuffer.Next;

    ItemID := StrToInt(FRequestBuffer.Fields[0]);
    BugID := StrToInt(FRequestBuffer.Fields[1]);
    ProjectBug := (FRequestBuffer.Fields[2] = '1');
    EnableBug := (FRequestBuffer.Fields[3] = '0');

    FResponseBuffer.Rewrite;
    FQuery := TSrvQuery.Create(Self);
    try
      FQuery.SQLConnection := DMMain.SQLConn;
      with FQuery do
      begin
        SQL.Clear;
        if ProjectBug then
        begin
          SQL.Add('UPDATE pjbugs');
          SQL.Add('SET done = :done');
          SQL.Add('WHERE projectid = :itemid');
        end // if ProjectBug then
        else
        begin
          SQL.Add('UPDATE mdbugs');
          SQL.Add('SET done = :done');
          SQL.Add('WHERE moduleid = :itemid');
        end; // else if ProjectBug then
        SQL.Add('AND bugid = :bugid');
        ParamByName('ITEMID').AsInteger := ItemID;
        if EnableBug then
          ParamByName('DONE').AsString := '0'
        else
          ParamByName('DONE').AsString := '1';
        ParamByName('BUGID').AsInteger := BugID;
        ExecSQL;
      end; // with FQuery do begin
    finally
      FQuery.Free;
    end;
    FResultStatus := 200; // OK
    {$IFDEF DEBUG}
    ExitDebugMessage;
    {$ENDIF DEBUG}
  except
    on E:Exception do
    begin
      {$IFDEF LOGEXCEPTION}
      TriggerDisplay(' !! ' + Format(SrvException, [FFunctionCode, E.Message]));
      {$ENDIF LOGEXCEPTION}
      FResultStatus := 400; // bad request
      FResponseBuffer.Rewrite;
      FResponseBuffer.WriteFields(False,
                            [Format(SrvException, [FFunctionCode, E.Message])]);
    end;
  end;
  Finish;
end;
{==============================================================================
  Add or update a bug
  - if Bug ID (Request) = 0 add a new bug (check bug name before)
  - if Bug ID (Request) <> 0 change bug name, description... etc.

        Record  Field
        ======  =====
  Request:  0: [0]Transaction number     - Integer
               [1]Access ID              - Integer

            0: [0]Bug ID                 - Integer
               [1]Bug                    - String(250)
               [2]Severity               - Integer
               [3]Flags                  - Integer
               [4]Bug description        - String(2000)
               [5]Bug keywords           - String(250)
               [6]Reported by            - String(2000)
               [7]Workaround             - String(2000)
               [8]Status                 - Integer

  Response: 0: [0]new bug?               - Boolean
               [1]Bug ID                 - Integer
                  (if request bug = 0 but bug name is already in use,
                   return false and the old ID)
               [2]Error message          - String
                  (if request bug = 0 but bug name is already in use)

  Expected Result Status: 200 = OK/ 400 = bad request/ 403 = forbidden
 ==============================================================================}
procedure TServerObjectADD_UPDATE_BUG.Execute;
const
  RequestedRights = LevelRW;
var
  UData: PUserDataRecord;
  FQuery: TSrvQuery;
  TANr,
  AccessID,
  GrantedRights,
  BugID,
  Severity,
  Status,
  BugFlags: Integer;
  BugName,
  BugDescr,
  BugKeywords,
  ReportedBy,
  Workaround: string;
  IsNewBug: Boolean;
begin
  {$IFDEF DEBUG}
  InitDebugMessage;
  {$ENDIF DEBUG}
  try
    FRequestBuffer.First;
    TANr := StrToInt(FRequestBuffer.Fields[0]);
    AccessID := StrToInt(FRequestBuffer.Fields[1]);
    UData := PUserDataRecord(FUserData);
    GrantedRights := GetProjectRelatedRight(UData.DBPath, AccessID, TANr,
                                         RequestedRights, UData.LogAccessFault);
    if GrantedRights < RequestedRights then
    begin
      FResultStatus := 403; // forbidden
      FResponseBuffer.Rewrite;
      if GrantedRights > -1 then
        FResponseBuffer.WriteFields(False,
         [Format(Levels, [AccLevel[RequestedRights], AccLevel[GrantedRights]])])
      else
        FResponseBuffer.WriteFields(False, [Unknown]);
      Finish;
      Exit;
    end;
    FRequestBuffer.Next;

    BugID := StrToInt(FRequestBuffer.Fields[0]);
    BugName := FRequestBuffer.Fields[1];
    Severity := StrToInt(FRequestBuffer.Fields[2]);
    BugFlags := StrToInt(FRequestBuffer.Fields[3]);
    BugDescr := FRequestBuffer.Fields[4];
    BugKeywords := FRequestBuffer.Fields[5];
    ReportedBy := FRequestBuffer.Fields[6];
    Workaround := FRequestBuffer.Fields[7];
    Status := StrToInt(FRequestBuffer.Fields[8]);

    FResponseBuffer.Rewrite;
    FQuery := TSrvQuery.Create(Self);
    try
      FQuery.SQLConnection := DMMain.SQLConn;
      with FQuery do
      begin
        if BugID <> 0 then
        begin
          SQL.Clear;
          SQL.Add('UPDATE bugs');
          SQL.Add('SET bug = :bug, keywords = :keywords, severity = :severity,');
          SQL.Add('flags = :flags, description = :description,');
          SQL.Add('reportedby = :reportedby, workaround = :workaround,');
          SQL.Add('status = :status');
          SQL.Add('WHERE bugid = :bugid');
          ParamByName('BUG').AsString := BugName;
          ParamByName('KEYWORDS').AsString := BugKeywords;
          ParamByName('SEVERITY').AsInteger := Severity;
          ParamByName('FLAGS').AsInteger := BugFlags;
          ParamByName('DESCRIPTION').AsString := BugDescr;
          ParamByName('REPORTEDBY').AsString := ReportedBy;
          ParamByName('WORKAROUND').AsString := Workaround;
          ParamByName('STATUS').AsInteger := Status;
          ParamByName('BUGID').AsInteger := BugID;
          ExecSQL;
          // return false
          FResponseBuffer.WriteFields(True, [False]);
          // return the old ID
          FResponseBuffer.WriteFields(False, [BugID]);
          // return blank error message
          FResponseBuffer.WriteFields(False, ['']);
        end // if BugID <> 0 then begin
        else
        begin
          {  create a new bug, check if we have already this name.
             BUG1 and bug1 are equal for the client !  }
          SQL.Clear;
          SQL.Add('SELECT bugid');
          SQL.Add('FROM bugs');
          SQL.Add('WHERE bug = :bug');
          ParamByName('BUG').AsString := BugName;
          Open;
          IsNewBug := Eof;
          if not Eof then BugID := FQuery.FieldByName('BUGID').AsInteger;
          Close;
          if IsNewBug then
          begin
            // create the new bug
            SQL.Clear;
            SQL.Add('INSERT INTO bugs');
            SQL.Add(Format('VALUES (%s', [GetInsertKeyFieldValueStr('bugs')]));
            SQL.Add(':bug, :keywords, :severity, :created, :createdby,');
            SQL.Add(':flags, :description, :reportedby, :workaround, :status)');
            ParamByName('BUG').AsString := BugName;
            ParamByName('KEYWORDS').AsString := BugKeywords;
            ParamByName('SEVERITY').AsInteger := Severity;
            ParamByName('CREATED').AsDateTime := LocalDT2GMTDT(Now);
            ParamByName('CREATEDBY').AsInteger := AccessID;
            ParamByName('FLAGS').AsInteger := BugFlags;
            ParamByName('DESCRIPTION').AsString := BugDescr;
            ParamByName('REPORTEDBY').AsString := ReportedBy;
            ParamByName('WORKAROUND').AsString := Workaround;
            ParamByName('STATUS').AsInteger := Status;
            ExecSQL;
            // get the new created bug ID
            SQL.Clear;
            SQL.Add('SELECT bugid');
            SQL.Add('FROM bugs');
            SQL.Add('WHERE bug = :bug');
            ParamByName('BUG').AsString := BugName;
            Open;
            if not Eof then BugID := FQuery.FieldByName('BUGID').AsInteger;
            Close;
            // return true
            FResponseBuffer.WriteFields(True, [True]);
            // return the new ID
            FResponseBuffer.WriteFields(False, [BugID]);
            // return blank error message
            FResponseBuffer.WriteFields(False, ['']);
          end // if IsNewBug then begin
          else
          begin
            // return false
            FResponseBuffer.WriteFields(True, [False]);
            // return the old ID
            FResponseBuffer.WriteFields(False, [BugID]);
            // return error message
            FResponseBuffer.WriteFields(False,
                           ['A bug with this name is already in the archive.']);
          end; // else if IsNewBug then begin
        end; // else if BugID <> 0 then begin
      end; // with FQuery do begin
    finally
      FQuery.Free;
    end;
    // update archive time stamp
    UData.ArchiveTimeStamp := LocalDT2GMTDT(Now);
    FResultStatus := 200; // OK
    {$IFDEF DEBUG}
    ExitDebugMessage;
    {$ENDIF DEBUG}
  except
    on E:Exception do
    begin
      {$IFDEF LOGEXCEPTION}
      TriggerDisplay(' !! ' + Format(SrvException, [FFunctionCode, E.Message]));
      {$ENDIF LOGEXCEPTION}
      FResultStatus := 400; // bad request
      FResponseBuffer.Rewrite;
      FResponseBuffer.WriteFields(False,
                            [Format(SrvException, [FFunctionCode, E.Message])]);
    end;
  end;
  Finish;
end;
{==============================================================================
  Get a list of all bugs

        Record  Field
        ======  =====
  Request:  0: [0]Transaction number     - Integer
               [1]Access ID              - Integer

            1: [0]incl. description      - Boolean

  Response: 0: [0]Bug ID                 - Integer
               [1]Bug                    - String(250)
               [2]Bug keywords           - String(250)
               [3]Severity               - Integer
               [4]Created                - Double (TDateTime)
               [5]Createdby              - String(50)
               [6]Flags                  - Integer
               [7]Status                 - Integer
               [8]Bug description        - String(2000)
                  (if incl. description = true, otherwise return a blank)
               [9]Reported by            - String(2000)
                  (if incl. description = true, otherwise return a blank)
              [10]Workaround             - String(2000)
                  (if incl. description = true, otherwise return a blank)

            1: [next bug...]
               [...]

  Expected Result Status: 200 = OK/ 400 = bad request/ 403 = forbidden
  String(xx) -> do not return longer string values!
 ==============================================================================}
procedure TServerObjectGET_BUGS.Execute;
const
  RequestedRights = LevelRO;
var
  UData: PUserDataRecord;
  FQuery: TSrvQuery;
  TANr,
  AccessID,
  GrantedRights,
  Fld: Integer;
  DT: Double;
  InclDescr: Boolean;
begin
  {$IFDEF DEBUG}
  InitDebugMessage;
  {$ENDIF DEBUG}
  try
    FRequestBuffer.First;
    TANr := StrToInt(FRequestBuffer.Fields[0]);
    AccessID := StrToInt(FRequestBuffer.Fields[1]);
    UData := PUserDataRecord(FUserData);
    GrantedRights := GetProjectRelatedRight(UData.DBPath, AccessID, TANr,
                                         RequestedRights, UData.LogAccessFault);
    if GrantedRights < RequestedRights then
    begin
      FResultStatus := 403; // forbidden
      FResponseBuffer.Rewrite;
      if GrantedRights > -1 then
        FResponseBuffer.WriteFields(False,
         [Format(Levels, [AccLevel[RequestedRights], AccLevel[GrantedRights]])])
      else
        FResponseBuffer.WriteFields(False, [Unknown]);
      Finish;
      Exit;
    end;
    FRequestBuffer.Next;

    InclDescr := (FRequestBuffer.Fields[0] = '1');

    FResponseBuffer.Rewrite;
    FQuery := TSrvQuery.Create(Self);
    try
      FQuery.SQLConnection := DMMain.SQLConn;
      with FQuery do
      begin
        Close;
        SQL.Clear;
        if InclDescr then
          SQL.Add('SELECT bugid, bug, keywords, severity, created, ' +
            'createdby, flags, status, description, reportedby, workaround')
        else
          SQL.Add('SELECT bugid, bug, keywords, severity, created, ' +
            'createdby, flags, status');
        SQL.Add('FROM bugs');
        SQL.Add('ORDER BY bug');
        Open;
        while not Eof do
        begin
          // Copy all fields from the record to the response
          for Fld := 0 to FQuery.FieldCount - 1 do
          begin
            case Fld of
              // MWBuffer workaround for DateTime fields
              4: begin
                   DT := FQuery.FieldByName('CREATED').AsDateTime;
                   FResponseBuffer.WriteFields(False, [DT]);
                 end;
              else FResponseBuffer.WriteFields(Fld = 0, [FQuery.Fields[Fld].AsString]);
            end; // case Fld of
          end; // for Fld := 0 to FQuery.FieldCount - 1 do begin
          // return blanks instead of the description
          if not InclDescr then
          begin
            FResponseBuffer.WriteFields(False, ['']);
            FResponseBuffer.WriteFields(False, ['']);
            FResponseBuffer.WriteFields(False, ['']);
          end;
          Next;
        end; // while not EoF do begin
        Close;
      end; // with FQuery do begin
    finally
      FQuery.Free;
    end;
    FResultStatus := 200; // OK
    {$IFDEF DEBUG}
    ExitDebugMessage;
    {$ENDIF DEBUG}
  except
    on E:Exception do
    begin
      {$IFDEF LOGEXCEPTION}
      TriggerDisplay(' !! ' + Format(SrvException, [FFunctionCode, E.Message]));
      {$ENDIF LOGEXCEPTION}
      FResultStatus := 400; // bad request
      FResponseBuffer.Rewrite;
      FResponseBuffer.WriteFields(False,
                            [Format(SrvException, [FFunctionCode, E.Message])]);
    end;
  end;
  Finish;
end;
{==============================================================================
  Get a list of all bugs from one project

        Record  Field
        ======  =====
  Request:  0: [0]Transaction number     - Integer
               [1]Access ID              - Integer

            1: [0]Project ID             - Integer

  Response: 0: [0]Bug ID                 - Integer
               [1]Bug name               - String(250)
               [2]Bug description        - String(2000)
               [3]Severity               - Integer
               [4]Done                   - Boolean

            1: [next record...]

  Expected Result Status: 200 = OK/ 400 = bad request/ 403 = forbidden
 ==============================================================================}
procedure TServerObjectGET_BUGS_BY_PROJECT.Execute;
const
  RequestedRights = LevelRO;
var
  UData: PUserDataRecord;
  FQuery: TSrvQuery;
  TANr,
  AccessID,
  GrantedRights,
  Fld,
  ProjectID: Integer;
begin
  {$IFDEF DEBUG}
  InitDebugMessage;
  {$ENDIF DEBUG}
  try
    FRequestBuffer.First;
    TANr := StrToInt(FRequestBuffer.Fields[0]);
    AccessID := StrToInt(FRequestBuffer.Fields[1]);
    UData := PUserDataRecord(FUserData);
    GrantedRights := GetProjectRelatedRight(UData.DBPath, AccessID, TANr,
                                         RequestedRights, UData.LogAccessFault);
    if GrantedRights < RequestedRights then
    begin
      FResultStatus := 403; // forbidden
      FResponseBuffer.Rewrite;
      if GrantedRights > -1 then
        FResponseBuffer.WriteFields(False,
         [Format(Levels, [AccLevel[RequestedRights], AccLevel[GrantedRights]])])
      else
        FResponseBuffer.WriteFields(False, [Unknown]);
      Finish;
      Exit;
    end;
    FRequestBuffer.Next;

    ProjectID := StrToInt(FRequestBuffer.Fields[0]);

    FResponseBuffer.Rewrite;
    FQuery := TSrvQuery.Create(Self);
    try
      FQuery.SQLConnection := DMMain.SQLConn;
      with FQuery do
      begin
        Close;
        SQL.Clear;
        SQL.Add('SELECT pjbugs.bugid, bugs.bug,');
        SQL.Add('bugs.description, bugs.severity, pjbugs.done');
        SQL.Add('FROM bugs, pjbugs');
        SQL.Add('WHERE pjbugs.projectid = :projectid');
        SQL.Add('AND bugs.bugid = pjbugs.bugid');
        SQL.Add('ORDER BY pjbugs.bugid');
        ParamByName('PROJECTID').AsInteger := ProjectID;
        Open;
        while not Eof do
        begin
          // Copy the record to the response
          for Fld := 0 to FieldCount - 1 do
            FResponseBuffer.WriteFields(Fld = 0, [Fields[Fld].AsString]);
          Next;
        end; // while not EoF do begin
        Close;
      end; // with FQuery do begin
    finally
      FQuery.Free;
    end;
    FResultStatus := 200; // OK
    {$IFDEF DEBUG}
    ExitDebugMessage;
    {$ENDIF DEBUG}
  except
    on E:Exception do
    begin
      {$IFDEF LOGEXCEPTION}
      TriggerDisplay(' !! ' + Format(SrvException, [FFunctionCode, E.Message]));
      {$ENDIF LOGEXCEPTION}
      FResultStatus := 400; // bad request
      FResponseBuffer.Rewrite;
      FResponseBuffer.WriteFields(False,
                            [Format(SrvException, [FFunctionCode, E.Message])]);
    end;
  end;
  Finish;
end;
{==============================================================================
  Get a list of all bugs assigned to a single module

        Record  Field
        ======  =====
  Request:  0: [0]Transaction number     - Integer
               [1]Access ID              - Integer

            1: [0]Module ID              - Integer

  Response: 0: [0]Bug ID                 - Integer
               [1]Bug name               - String(250)
               [2]Bug description        - String(2000)
               [3]Severity               - Integer
               [4]Done                   - Boolean

            1: [next record...]

  Expected Result Status: 200 = OK/ 400 = bad request/ 403 = forbidden
  String(xx) -> do not return longer string values!
 ==============================================================================}
procedure TServerObjectGET_BUGS_BY_MODULE.Execute;
const
  RequestedRights = LevelRO;
var
  UData: PUserDataRecord;
  FQuery: TSrvQuery;
  TANr,
  AccessID,
  GrantedRights,
  Fld,
  ModuleID: Integer;
begin
  {$IFDEF DEBUG}
  InitDebugMessage;
  {$ENDIF DEBUG}
  try
    FRequestBuffer.First;
    TANr := StrToInt(FRequestBuffer.Fields[0]);
    AccessID := StrToInt(FRequestBuffer.Fields[1]);
    UData := PUserDataRecord(FUserData);
    GrantedRights := GetProjectRelatedRight(UData.DBPath, AccessID, TANr,
                                         RequestedRights, UData.LogAccessFault);
    if GrantedRights < RequestedRights then
    begin
      FResultStatus := 403; // forbidden
      FResponseBuffer.Rewrite;
      if GrantedRights > -1 then
        FResponseBuffer.WriteFields(False,
         [Format(Levels, [AccLevel[RequestedRights], AccLevel[GrantedRights]])])
      else
        FResponseBuffer.WriteFields(False, [Unknown]);
      Finish;
      Exit;
    end;
    FRequestBuffer.Next;

    ModuleID := StrToInt(FRequestBuffer.Fields[0]);

    FResponseBuffer.Rewrite;
    FQuery := TSrvQuery.Create(Self);
    try
      FQuery.SQLConnection := DMMain.SQLConn;
      with FQuery do
      begin
        Close;
        SQL.Clear;
        SQL.Add('SELECT mdbugs.bugid, bugs.bug,');
        SQL.Add('bugs.description, bugs.severity, mdbugs.done');
        SQL.Add('FROM bugs, mdbugs');
        SQL.Add('WHERE mdbugs.moduleid = :moduleid');
        SQL.Add('AND bugs.bugid = mdbugs.bugid');
        SQL.Add('ORDER BY mdbugs.bugid');
        ParamByName('MODULEID').AsInteger := ModuleID;
        Open;
        while not Eof do
        begin // yes
          // Copy the record to the response
          for Fld := 0 to FieldCount - 1 do
            FResponseBuffer.WriteFields(Fld = 0, [Fields[Fld].AsString]);
          Next;
        end; // while not EoF do begin
        Close;
      end; // with FQuery do begin
    finally
      FQuery.Free;
    end;
    FResultStatus := 200; // OK
    {$IFDEF DEBUG}
    ExitDebugMessage;
    {$ENDIF DEBUG}
  except
    on E:Exception do
    begin
      {$IFDEF LOGEXCEPTION}
      TriggerDisplay(' !! ' + Format(SrvException, [FFunctionCode, E.Message]));
      {$ENDIF LOGEXCEPTION}
      FResultStatus := 400; // bad request
      FResponseBuffer.Rewrite;
      FResponseBuffer.WriteFields(False,
                            [Format(SrvException, [FFunctionCode, E.Message])]);
    end;
  end;
  Finish;
end;
{==============================================================================
  Get a list of the bug with the highest severity for all modules or projects

        Record  Field
        ======  =====
  Request:  0: [0]Transaction number     - Integer
               [1]Access ID              - Integer

            1: [0]ModuleBased            - Boolean

  Response: 0: [0]Module/Project ID      - Integer
               [1]Bug ID                 - Integer
               [2]Bug severity           - Integer

            1: [next record...]

  Expected Result Status: 200 = OK/ 400 = bad request/ 403 = forbidden
  String(xx) -> do not return longer string values!
 ==============================================================================}
procedure TServerObjectGET_MOST_SEVERE_BUGS.Execute;
const
  RequestedRights = LevelNone;
var
  UData: PUserDataRecord;
  FQuery: TSrvQuery;
  TANr,
  AccessID,
  GrantedRights,
  CurrItemID,
  CurrBugID,
  MaxSeverity: Integer;
  ModuleBased: Boolean;
begin
  {$IFDEF DEBUG}
  InitDebugMessage;
  {$ENDIF DEBUG}
  try
    FRequestBuffer.First;
    TANr := StrToInt(FRequestBuffer.Fields[0]);
    AccessID := StrToInt(FRequestBuffer.Fields[1]);
    UData := PUserDataRecord(FUserData);
    GrantedRights := GetProjectRelatedRight(UData.DBPath, AccessID, TANr,
                                         RequestedRights, UData.LogAccessFault);
    if GrantedRights < RequestedRights then
    begin
      FResultStatus := 403; // forbidden
      FResponseBuffer.Rewrite;
      if GrantedRights > -1 then
        FResponseBuffer.WriteFields(False,
         [Format(Levels, [AccLevel[RequestedRights], AccLevel[GrantedRights]])])
      else
        FResponseBuffer.WriteFields(False, [Unknown]);
      Finish;
      Exit;
    end;
    FRequestBuffer.Next;

    ModuleBased := (FRequestBuffer.Fields[0] = '1');

    FResponseBuffer.Rewrite;
    FQuery := TSrvQuery.Create(Self);
    try
      FQuery.SQLConnection := DMMain.SQLConn;
      with FQuery do
      begin
        Close;
        SQL.Clear;
        if ModuleBased then
        begin
          // related to modules
          SQL.Add('SELECT mdbugs.moduleid AS itemid,');
          SQL.Add('bugs.bugid, bugs.severity');
          SQL.Add('FROM bugs, mdbugs');
          SQL.Add('WHERE bugs.bugid = mdbugs.bugid');
          SQL.Add('AND mdbugs.done <> ''1''');
          SQL.Add('ORDER BY mdbugs.moduleid, bugs.bugid');
        end // if ModuleBased then
        else
        begin
          // related to projects
          SQL.Add('SELECT pjbugs.projectid AS itemid,');
          SQL.Add('bugs.bugid, bugs.severity');
          SQL.Add('FROM bugs, pjbugs');
          SQL.Add('WHERE bugs.bugid = pjbugs.bugid');
          SQL.Add('AND pjbugs.done <> ''1''');
          SQL.Add('ORDER BY pjbugs.projectid, bugs.bugid');
        end; // else if ModuleBased then
        Open;
        while not Eof do
        begin
          MaxSeverity := -1;
          CurrBugID := 0;
          CurrItemID := FQuery.FieldByName('ITEMID').AsInteger;
          // search for the bug with highest severity
          while (not Eof) and
                (CurrItemID = FQuery.FieldByName('ITEMID').AsInteger) do
          begin
            if FQuery.FieldByName('SEVERITY').AsInteger > MaxSeverity then
            begin
              MaxSeverity := FQuery.FieldByName('SEVERITY').AsInteger;
              CurrBugID := FQuery.FieldByName('BUGID').AsInteger;
            end;
            Next;
          end; // while (not EoF) and...
          // return information
          FResponseBuffer.WriteFields(True, [CurrItemID]);
          FResponseBuffer.WriteFields(False, [CurrBugID]);
          FResponseBuffer.WriteFields(False, [MaxSeverity]);
        end; // while not EoF do begin
        Close;
      end; // with FQuery do begin
    finally
      FQuery.Free;
    end;
    FResultStatus := 200; // OK
    {$IFDEF DEBUG}
    ExitDebugMessage;
    {$ENDIF DEBUG}
  except
    on E:Exception do
    begin
      {$IFDEF LOGEXCEPTION}
      TriggerDisplay(' !! ' + Format(SrvException, [FFunctionCode, E.Message]));
      {$ENDIF LOGEXCEPTION}
      FResultStatus := 400; // bad request
      FResponseBuffer.Rewrite;
      FResponseBuffer.WriteFields(False,
                            [Format(SrvException, [FFunctionCode, E.Message])]);
    end;
  end;
  Finish;
end;
{==============================================================================
  Get a list of all modules/projects assigned to a single bug

        Record  Field
        ======  =====
  Request:  0: [0]Transaction number     - Integer
               [1]Access ID              - Integer

            1: [0]Bug ID                 - Integer


  Response: 0: [0]Type of use            - String(1)
                  ('m' = module, 'p' = project)
               [1]Module/Project ID      - Integer
               [2]Module/Project name    - String(250)

            1: [next record...]

  Expected Result Status: 200 = OK/ 400 = bad request/ 403 = forbidden
 ==============================================================================}
procedure TServerObjectBUGS_USED_BY.Execute;
const
  RequestedRights = LevelRO;
var
  UData: PUserDataRecord;
  FQuery: TSrvQuery;
  TANr,
  AccessID,
  GrantedRights,
  Fld,
  BugID: Integer;
begin
  {$IFDEF DEBUG}
  InitDebugMessage;
  {$ENDIF DEBUG}
  try
    FRequestBuffer.First;
    TANr := StrToInt(FRequestBuffer.Fields[0]);
    AccessID := StrToInt(FRequestBuffer.Fields[1]);
    UData := PUserDataRecord(FUserData);
    GrantedRights := GetProjectRelatedRight(UData.DBPath, AccessID, TANr,
                                         RequestedRights, UData.LogAccessFault);
    if GrantedRights < RequestedRights then
    begin
      FResultStatus := 403; // forbidden
      FResponseBuffer.Rewrite;
      if GrantedRights > -1 then
        FResponseBuffer.WriteFields(False,
         [Format(Levels, [AccLevel[RequestedRights], AccLevel[GrantedRights]])])
      else
        FResponseBuffer.WriteFields(False, [Unknown]);
      Finish;
      Exit;
    end;
    FRequestBuffer.Next;

    BugID := StrToInt(FRequestBuffer.Fields[0]);

    FResponseBuffer.Rewrite;
    FQuery := TSrvQuery.Create(Self);
    try
      FQuery.SQLConnection := DMMain.SQLConn;
      with FQuery do
      begin
        // Step 1 : Get information about projects
        Close;
        SQL.Clear;
        SQL.Add('SELECT projects.projectid, projects.name');
        SQL.Add('FROM pjbugs, projects');
        SQL.Add('WHERE pjbugs.bugid = :bugid');
        SQL.Add('AND pjbugs.projectid = projects.projectid');
        ParamByName('BUGID').AsInteger := BugID;
        Open;
        while not Eof do
        begin
          // insert 'p' (projects)
          FResponseBuffer.WriteFields(True, ['p']);
          // copy record to response
          for Fld := 0 to FQuery.FieldCount - 1 do
            FResponseBuffer.WriteFields(False, [FQuery.Fields[Fld].AsString]);
          Next;
        end; // while not EoF do begin
        Close;
        // Step 2 : Get information about modules
        SQL.Clear;
        SQL.Add('SELECT modules.moduleid, modules.name');
        SQL.Add('FROM mdbugs, modules');
        SQL.Add('WHERE mdbugs.bugid = :bugid');
        SQL.Add('AND mdbugs.moduleid = modules.moduleid');
        ParamByName('BUGID').AsInteger := BugID;
        Open;
        while not Eof do
        begin
          // insert 'm' (modules)
          FResponseBuffer.WriteFields(True, ['m']);
          // copy record to response
          for Fld := 0 to FQuery.FieldCount - 1 do
            FResponseBuffer.WriteFields(False, [FQuery.Fields[Fld].AsString]);
          Next;
        end; // while not EoF do begin
        Close;
      end; // with FQuery do begin
    finally
      FQuery.Free;
    end;
    FResultStatus := 200; // OK
    {$IFDEF DEBUG}
    ExitDebugMessage;
    {$ENDIF DEBUG}
  except
    on E:Exception do
    begin
      {$IFDEF LOGEXCEPTION}
      TriggerDisplay(' !! ' + Format(SrvException, [FFunctionCode, E.Message]));
      {$ENDIF LOGEXCEPTION}
      FResultStatus := 400; // bad request
      FResponseBuffer.Rewrite;
      FResponseBuffer.WriteFields(False,
                            [Format(SrvException, [FFunctionCode, E.Message])]);
    end;
  end;
  Finish;
end;
{==============================================================================
  Remove a bug from 'Bugs'
  - if the bug is assigned to any revision or project, return false & do nothing

        Record  Field
        ======  =====
  Request:  0: [0]Transaction number     - Integer
               [1]Access ID              - Integer

            1: [0]Bug ID                 - Integer

  Response: 0: [0]bug removed?           - Boolean

  Expected Result Status: 200 = OK/ 400 = bad request/ 403 = forbidden
 ==============================================================================}
procedure TServerObjectREMOVE_BUG.Execute;
const
  RequestedRights = LevelRW;
var
  UData: PUserDataRecord;
  FQuery: TSrvQuery;
  TANr,
  AccessID,
  GrantedRights,
  BugID: Integer;
  CanRemove: Boolean;
begin
  {$IFDEF DEBUG}
  InitDebugMessage;
  {$ENDIF DEBUG}
  try
    FRequestBuffer.First;
    TANr := StrToInt(FRequestBuffer.Fields[0]);
    AccessID := StrToInt(FRequestBuffer.Fields[1]);
    UData := PUserDataRecord(FUserData);
    GrantedRights := GetProjectRelatedRight(UData.DBPath, AccessID, TANr,
                                         RequestedRights, UData.LogAccessFault);
    if GrantedRights < RequestedRights then
    begin
      FResultStatus := 403; // forbidden
      FResponseBuffer.Rewrite;
      if GrantedRights > -1 then
        FResponseBuffer.WriteFields(False,
         [Format(Levels, [AccLevel[RequestedRights], AccLevel[GrantedRights]])])
      else
        FResponseBuffer.WriteFields(False, [Unknown]);
      Finish;
      Exit;
    end;
    FRequestBuffer.Next;

    BugID := StrToInt(FRequestBuffer.Fields[0]);

    FResponseBuffer.Rewrite;
    FQuery := TSrvQuery.Create(Self);
    try
      FQuery.SQLConnection := DMMain.SQLConn;
      with FQuery do
      begin
        // check if the bug is used in any project
        Close;
        SQL.Clear;
        SQL.Add('SELECT * FROM pjbugs');
        SQL.Add('WHERE bugid = :bugid');
        ParamByName('BUGID').AsInteger := BugID;
        Open;
        CanRemove := Eof;
        Close;
        if CanRemove then
        begin
          // not used, check if the bug is used in any module
          SQL.Clear;
          SQL.Add('SELECT bugid FROM mdbugs');
          SQL.Add('WHERE bugid = :bugid');
          ParamByName('BUGID').AsInteger := BugID;
          Open;
          CanRemove := Eof;
          Close;
        end; // if CanRemove then begin
        if CanRemove then
        begin
          SQL.Clear;
          SQL.Add('DELETE FROM bugs');
          SQL.Add('WHERE bugid = :bugid');
          ParamByName('BUGID').AsInteger := BugID;
          ExecSQL;
          // return true
          FResponseBuffer.WriteFields(True, [True]);
        end // if CanRemove then begin
        else
        begin
          // return false
          FResponseBuffer.WriteFields(True, [False]);
        end; // else if CanRemove then begin
      end; // with FQuery do begin
    finally
      FQuery.Free;
    end;
    FResultStatus := 200; // OK
    {$IFDEF DEBUG}
    ExitDebugMessage;
    {$ENDIF DEBUG}
  except
    on E:Exception do
    begin
      {$IFDEF LOGEXCEPTION}
      TriggerDisplay(' !! ' + Format(SrvException, [FFunctionCode, E.Message]));
      {$ENDIF LOGEXCEPTION}
      FResultStatus := 400; // bad request
      FResponseBuffer.Rewrite;
      FResponseBuffer.WriteFields(False,
                            [Format(SrvException, [FFunctionCode, E.Message])]);
    end;
  end;
  Finish;
end;

end.

