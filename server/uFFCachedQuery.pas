unit uFFCachedQuery;



interface

uses
  WinTypes, WinProcs, DBIErrs, DBITypes, DBIProcs, System.SysUtils, System.Classes, Data.DB,
  FFLLBase, FFLLDict, FFClIntf, FFLLProt, FFDB;

const
  ffc_MaxCache :LongInt = 65536;  // default maximum cache buffer size

type
  TffCacheMode = (
    cmNone,
    cmRead,
    cmWrite
  );


	TffCachedQuery = class(TffQuery)
	protected                             {private}
		ctCacheMode: TffCacheMode;
		ctUpTo: LongInt;
		ctFullBuffer: PffByteArray;
		ctRecordBuffer: PffByteArray;
		ctErrors: PffLongIntArray;
		ctOneRec: PChar;
		ctNumRecs: LongInt;
		ctEndOfBatch: Boolean;
		ctMaxMsgSize: LongInt;

		procedure ctSetCaching(aValue   : TffCacheMode;
													 aHowMany : Integer;
													 aOptimum : Boolean);
	protected
		procedure InternalOpen; override;

		procedure InternalCancel; override;
		procedure InternalEdit; override;
		procedure InternalInsert; override;
		procedure InternalRefresh; override;
		procedure InternalDelete; override;
		procedure InternalFirst; override;
		procedure InternalPost; override;
  public
    procedure Next;

    procedure CacheOn(aCacheMode : TffCacheMode;
                      aHowMany   : Integer);
    procedure CacheOnOptimum(aCacheMode : TffCacheMode);
    procedure CacheOff;

    procedure BatchAppend;
    procedure BatchPost;
    procedure BatchFinalPost;

    property CacheMode: TffCacheMode read
      ctCacheMode;
  end;


implementation

uses
  FFConst, FFDBBase;


procedure TffCachedQuery.BatchAppend;
begin
  {if caching is deactivated, normal behaviour}
  if ctCacheMode = cmNone then
    Append
  else begin
    Assert(ctCacheMode = cmWrite, 'BatchAppend can only be called in cmWrite CacheMode');
    if not (State = dsInsert) then begin
      if ctUpTo = 0 then
        ctRecordBuffer := ctFullBuffer;
      DoBeforeInsert;
      DoBeforeScroll;
      InitRecord(ctOneRec);
      SetBookmarkFlag(ctOneRec, bfEOF);
      Move(ctOneRec^, ActiveBuffer^, dsRecBufSize);
      SetState(dsInsert);
      try
        DoOnNewRecord;
      except
        SetState(dsBrowse);
        raise;
      end;
      DataEvent(deDataSetChange, 0);
      DoAfterInsert;
      DoAfterScroll;
    end;
  end;
end;

procedure TffCachedQuery.BatchFinalPost;
begin
  if ctCacheMode <> cmNone then begin
    Assert(ctCacheMode = cmWrite, 'BatchFinalPost can only be called in cmWrite CacheMode');
    if ctUpTo > 0 then
      Check(InsertRecordBatch(ctUpTo, ctFullBuffer, ctErrors));
    ctUpTo := 0;
  end;
end;

procedure TffCachedQuery.BatchPost;
begin
  {if caching is deactivated, normal behaviour}
  if ctCacheMode = cmNone then
    Post
  else begin
    Assert(ctCacheMode = cmWrite, 'BatchPost can only be called in cmWrite CacheMode');
    if State = dsInsert then begin
      DoBeforePost;
      Move(ActiveBuffer^, ctRecordBuffer^, dsPhyRecSize);
      Inc(ctUpTo);
      Inc(PChar(ctRecordBuffer), dsPhyRecSize); {This moves the pointer along}
      SetState(dsBrowse);
      DoAfterPost;
      if ctUpTo = ctNumRecs then
        BatchFinalPost;
    end;
  end;
end;

procedure TffCachedQuery.CacheOff;
begin
  ctSetCaching(cmNone, 1, False);
end;

procedure TffCachedQuery.CacheOn(aCacheMode : TffCacheMode; aHowMany   : 
    Integer);
begin
  ctSetCaching(aCacheMode, aHowMany, False);
end;

procedure TffCachedQuery.CacheOnOptimum(aCacheMode : TffCacheMode);
begin
  ctSetCaching(aCacheMode, 1, True);
end;

procedure TffCachedQuery.ctSetCaching(aValue   : TffCacheMode; aHowMany : 
    Integer; aOptimum : Boolean);
begin
  if aValue <> ctCacheMode then begin
    {if caching should be activated}
    if aValue <> cmNone then begin
      {initialize the internal parameters}
      ctUpTo := 0;

      if aOptimum then begin            {determine optimum number of records }
        if dsPhyRecSize <= (ctMaxMsgSize - 4) then
          ctNumRecs := ((ctMaxMsgSize - 4) div dsPhyRecSize)
        else if dsPhyRecSize <= ffc_MaxCache then
          ctNumRecs := (ffc_MaxCache div dsPhyRecSize)
        else
          ctNumRecs := 1;
      end else begin
        if (aHowMany * dsPhyRecSize) > ffc_MaxCache then
          ctNumRecs := ffc_MaxCache div dsPhyRecSize
        else
          ctNumRecs := aHowMany;
      end;

      if ctNumRecs <= 1 then begin
        ctSetCaching(cmNone, 1, False);
        Exit;
      end;

      {get a Buffer for the readcache}
      FFGetZeroMem(ctFullBuffer, ctNumRecs * dsPhyRecSize);
      ctOneRec := AllocRecordBuffer;
      FFGetZeroMem(ctErrors, ctNumRecs * dsPhyRecSize);
      ctEndOfBatch := False;
      // ensure Eof / Bof is not set...
      ActivateBuffers;
      if aValue = cmRead then begin
        // position on the first record
        Check(ServerEngine.CursorSetToBegin(CursorID));
        Next;
      end;
    end else begin
      if ctCacheMode = cmWrite then
        BatchFinalPost;
      {if caching should not be activated, free the buffer}
      FreeMem(ctFullBuffer, ctNumRecs * dsPhyRecSize);
      FreeRecordBuffer(ctOneRec);
      FreeMem(ctErrors, ctNumRecs * dsPhyRecSize);
      ctEndOfBatch := False;
    end;
    ctCacheMode := aValue;
  end;
end;

procedure TffCachedQuery.InternalCancel;
begin
  Assert(ctCacheMode = cmNone,'InternalCancel not allowed in caching mode');
  inherited;
end;

procedure TffCachedQuery.InternalDelete;
begin
  Assert(ctCacheMode = cmNone,'InternalDelete not allowed in caching mode');
  inherited;
end;

procedure TffCachedQuery.InternalEdit;
begin
  Assert(ctCacheMode = cmNone,'InternalEdit not allowed in caching mode');
  inherited;
end;

procedure TffCachedQuery.InternalFirst;
begin
  Assert(ctCacheMode = cmNone,'InternalFirst not allowed in caching mode');
  inherited;
end;

procedure TffCachedQuery.InternalInsert;
begin
  Assert(ctCacheMode = cmNone,'InternalInsert not allowed in caching mode');
  inherited;
end;

procedure TffCachedQuery.InternalOpen;
begin
  inherited;
   ctMaxMsgSize := ffc_MaxWinsockMsgSize;     //TCP/IP or IPX
//   ctMaxMsgSize := ffc_MaxSingleUserMsgSize;  //SingleUser
end;

procedure TffCachedQuery.InternalPost;
begin
  Assert(ctCacheMode = cmNone,'InternalPost not allowed in caching mode');
  inherited;
end;

procedure TffCachedQuery.InternalRefresh;
begin
  Assert(ctCacheMode = cmNone,'InternalRefresh not allowed in caching mode');
  inherited;
end;

procedure TffCachedQuery.Next;
var
  Error                       : TffResult;
  GNError                     : TffResult;
  Cancel                      : Boolean;
begin
  {if caching is deactivated, normal behaviour}
  if ctCacheMode = cmNone then
    inherited
  else begin
    Assert(ctCacheMode = cmRead, 'Next can only be called in cmRead CacheMode');
    {if there are records in the cache}
    if ctUpTo <> 0 then begin
      {increment the record in the buffer}
      Inc(PChar(ctRecordBuffer), dsPhyRecSize);
    end
    else begin
      {no records in cache, fill it and return the first one}
      {copy n records from the server and store them in the buffer}
      if not ctEndOfBatch then begin
        Cancel := false;
        repeat
          Error := GetRecordBatchEx(ctNumRecs, ctUpTo, ctFullBuffer, GNError);
          if Error = DBIERR_FF_FilterTimeout then begin
            if dsCancelServerFilter then
              break;
          end else
            break;
        until false;
        if GNError <> DBIERR_FF_FilterTimeout then {ccw}
          ctEndOfBatch := GNError <> DBIERR_NONE;
        if (Error <> DBIERR_NONE) or (ctUpTo = 0) then begin
          ClearBuffers; // this sets eof!
          ctEndOfBatch := False;
          Exit;
        end;
        {return the first record}
        ctRecordBuffer := ctFullBuffer;
      end
      else begin
        Last;
        ctEndOfBatch := False;
        Exit;
      end;
    end;
    {move the Values of the next record to the activebuffer of the table}
    Move(ctRecordBuffer^, ActiveBuffer^, dsPhyRecSize);
    {there is one record less in the buffer}
    Dec(ctUpTo);
  end;
end;

{===Initialization routine===========================================}
initialization
	RegisterClass(TffCachedQuery);
end.
