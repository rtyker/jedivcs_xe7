unit SrvConst;

{$I compopt.inc}

interface

uses
  VCSCommon;

const
  {  Application/Messagebox caption, program version (100 = 1.00)
     & highest archive version supported by this server (20 = 2.0)  }
  {  Don't change the constant 'Srv'. The FreeVCS clients will check this value
     to determine the required server version!  }

  {$IFDEF UIBSRV} //-- PrY
  cServerId = svIdUIB;
  ArchMaxVersion = 20;
  {$ENDIF UIBSRV}
  {$IFDEF ORACLESRV}
  cServerId = svIdOraOci;
  ArchMaxVersion = 20;
  {$ENDIF ORACLESRV}
  {$IFDEF MSSQLSRV}
  cServerId = svIdMSSQL;
  ArchMaxVersion = 20;
  SupportedDBServerVersion = 7;
  {$ENDIF MSSQLSRV}
  {$IFDEF MYSQLSRV}
  cServerId = svIdMySQL;
  ArchMaxVersion = 20;
  {$ENDIF MYSQLSRV}
  {$IFDEF ADOSRV} // -- PL
  cServerId = svIdADO;
  ArchMaxVersion = 20;
  {$ENDIF ADOSRV}

  // Server object exception message
  SrvException          = '[%s]:' + #10#13 + '%s';

  // Server Inifile sections/ value names
  // Settings
  SectionData                   = 'Data';
  ShowMsg                       = 'ShowMsg';
  WriteSrvLog                   = 'WriteSrvLog';
  MaxSrvLog                     = 'MaxSrvLog';
  WriteVCSLog                   = 'WriteVCSLog';
  LoginTimeOut                  = 'LoginTimeOut';
  LoginExpires                  = 'LoginExpires';
  CasuallyCheckin               = 'CasuallyCheckin';
  CheckIPAddr                   = 'CheckIPAddr';
  LocalLogin                    = 'LocalLogin';
  LogAccessFault                = 'LogAccessFault';
  DisableSQLDirekt              = 'DisableSQLDirekt';
  GlobalUserData                = 'GlobalUserData';
  ForceGlobalSettings           = 'ForceGlobalSettings';
  Dependency                    = 'Dependency';
  ServiceName                   = 'ServiceName';
  ServiceDisplayName            = 'ServiceDisplayName';
  DisableServerBanner           = 'DisableServerBanner';
  StartHidden                   = 'StartHidden';
  HideOnClose                   = 'HideOnClose';
  VerifyClientTimestamp         = 'VerifyClientTimestamp';
  FibUseEmbeded                 = 'FirebirdUseEmbeded';
  FibCharSet                    = 'FirebirdCharacterSet';
  FmssqlUseNTTrustedConnection  = 'UseTrustedNTConnection';
  ServerBanner                  = 'ServerBanner';
  UseRuleOptimizerMode          = 'UseRuleOptimizerMode';
  {$IFDEF DEBUG}
  ShowDebugMsg = 'ShowDebugMsg';
  {$ENDIF DEBUG} // {$IFDEF DEBUG}

var
// ----------------------------------------------------
// Common vars for Ntservice AND Standalone Application
// ----------------------------------------------------
  c_DlgCaption    : string;
  MainTitle       : string;
  KeyPort         : string;
  ClientTO        : string;
  ConnectTimeOut  : string;
  DBPath          : string;
  BackupPath      : string;
  LastLiveBackup  : string;
  ArchiveTStamp   : string;
  AutoBackupActive: string;
  AutoBackupTime  : string;
  LastBackup      : string;
// ----------------------------------------------
// Connection variables
// ----------------------------------------------
  DBUser        : string;
  DBPassword    : string;
  DBServer      : string;
  DBAutoLogon   : string;
  DBDatabase    : string;
// ----------------------------------------------------------
// Separation for vars only specific for one of both apptypes
// ----------------------------------------------------------
  {$IFDEF NTSERVICESRV}
  // here only vars for Ntservice
  Priority        : string;
  MaximumRetries  : string;
  {$ELSE}
  // here only vars for StandaloneApp
  SectionWindow   : string;
  KeyTop          : string;
  KeyLeft         : string;
  KeyWidth        : string;
  KeyHeight       : string;
  HideWindow      : string;
  {$ENDIF NTSERVICESRV}

implementation

var
  Srv: string;
  BaseStr: string;

initialization

  Srv := GetSrvPortFromId(cServerId);

  // first of all BaseStr needs to be defined...

  {$IFDEF NTSERVICESRV}
  //---------------------------
  BaseStr         := 'NTService';
  //---------------------------
  c_DlgCaption    := Srv + ' NT Service';
  // only related to Serviceapplication
  Priority        := BaseStr + 'ThreadPriority';
  MaximumRetries  := BaseStr + 'DBMaxRetries';
  {$ELSE}
  //---------------------------
  BaseStr         := Srv;
  //---------------------------
  c_DlgCaption    := Srv + ' Server';
  // -- Window position & size
  SectionWindow   := 'Window';
  KeyTop          := 'Top';
  KeyLeft         := 'Left';
  KeyWidth        := 'Width';
  KeyHeight       := 'Height';
  HideWindow      := 'HideWindow';
  {$ENDIF NTSERVICESRV}

  // ...now common vars can be set...
  MainTitle       := 'JEDI VCS ' + c_DlgCaption;
  KeyPort         := BaseStr + 'Port';
  ClientTO        := BaseStr + 'ClientTO';
  ConnectTimeOut  := BaseStr + 'ConnectTimeOut';
  DBPath          := BaseStr + 'DBPath';
  BackupPath      := BaseStr + 'BackupPath';
  LastLiveBackup  := BaseStr + 'LastLiveBackup';
  ArchiveTStamp   := BaseStr + 'ArchiveTStamp';
  AutoBackupActive:= BaseStr + 'AutoBackupActive';
  AutoBackupTime  := BaseStr + 'AutoBackupTime';
  LastBackup      := BaseStr + 'LastBackup';


  // connection parameters
  DBUser      := BaseStr + 'DBUser';
  DBPassword  := BaseStr + 'DBPassword';
  DBServer    := BaseStr + 'DBServer';
  DBAutoLogon := BaseStr + 'DBAutoLogin';
  case cServerId of
    svIdUIB:
      begin
        DBDatabase := BaseStr + 'DBDatabase';
      end;
    svIdOraOci:
      begin
      end;
    svIdMSSQL:
      begin
        DBDatabase := BaseStr + 'DBDatabase';
      end;
    svIdMySQL:
      begin
        DBDatabase := BaseStr + 'DBDatabase';
      end;
    svIdADO:
      begin
        DBDatabase := BaseStr + 'DBDatabase';
      end;
  end;

end.

