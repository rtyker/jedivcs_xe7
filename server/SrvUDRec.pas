unit SrvUDRec;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  SrvDBDef;

type
  // Replacement for some global variables
  PUserDataRecord = ^TUserDataRecord;
  TUserDataRecord = record
    ServerLabel,                // server version/type information
    ServerIPNo,                 // server machines real IP number
    UpTimeStr: ShortString;     // server uptime
    DBPath: TJVCSArchive;       // current connection
    {$IFDEF ADOSRV} // PL
    DBDatabase,                 // current database name
    ServerName,                 // current server name
    {$ELSE}
      {$IFDEF MSSQLSRV}
      DBDatabase,               // current database name
      ServerName,               // current server name
      {$ELSE}
        {$IFDEF UIBSRV} //-- PrY
        ServerName,              // the Firebird server name if not local
                                   // needed for TServerObjectLIVE_BACKUP
        {$ELSE}
                  {$IFDEF MYSQLSRV}
                  DBDatabase,               // current database name
                  ServerName,               // current server name
                  {$ENDIF MYSQLSRV}
        {$ENDIF UIBSRV}          
      {$ENDIF MSSQLSRV}
    {$ENDIF ADOSRV}
    ServerPath,                 // server program path
    BackupPath: string;         // version archive backup path
    DisableSQLDirekt,           // enable the "EXEC_SQL" server object
    ShowServerMsg,              // show messages on the servers display
    WriteServerLog,             // write server log file (server.log)
    LogAccessFault,             // log client access faults (Access denied)
    WriteVCSLog,                // write version archive log (vcslog table)
    CheckIPAddr,                // login restricted to stored IP address
    CheckCliTimeStamp,          // login restricted to valid client dates
    LoginExpires,               // max. login time is restricted
    LocalLogin,                 // enable local login w/o password
    CasuallyCheckin,            // casually/restrictive check in
    SettingsChanged: Boolean;   // 'settings need to be saved' flag
    ArchiveTimeStamp,           // last version archive write access
    LoginTimeOut,               // max. login time
    LastLiveBackup,             // last version archive backup
    GMTDifference: Double;      // Difference between local time and GMT
    ConnectTimeOut,             // client connection idle time out
    // statistic information
    RequestCount,               // number of client requests
    UserCount,                  // number of users (sum)
    CheckinCount,               // number of checked in modules
    CheckoutCount,              // number of checked out modules
    GetCount,                   // number of modules got by a user
    NewFilesCount: Integer;     // number of new modules
    TransmittedBytes,           // number of transmitted bytes
    ReceivedBytes: Int64;       // number of received bytes
    {$IFNDEF NTSERVICESRV}
    //-- hdo
    DBAutoLogon: Boolean;     // if true, Server will logon automatically
                              // on start
    {$ENDIF ~NTSERVICESRV}
    {$IFDEF USELATESTREVISION}
    UseLatestRevisions: Boolean;
    {$ENDIF USELATESTREVISION}
  end;

implementation
end.

