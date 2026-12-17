unit JVCSDialogs;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  {$IFDEF LCL}interfacebase,{$ENDIF} Winapi.Windows, Vcl.Dialogs, JvDSADialogs, ConfigStorage, Vcl.Forms;

resourcestring
  SDontShow = '&Don''t show this message again';

var
  DontShowMsgText: string = SDontShow;
  UseRegistry: Boolean = True;

function DSAIdentsMessageDlg(const Msg: string; AType: TMsgDlgType;
  AButtons: TMsgDlgButtons; HelpCtx: Longint; Filename, ID: string;
  DefaultResult: Word): Word;
function DSAIdentsGetState(Filename, ID: string): Boolean;
procedure DSAIdentsSetState(Filename, ID: string; Value: Boolean);
procedure DSAIdentsClear(Filename, ID: string);

procedure InfoMessageBox(const AMessage: string);
procedure ErrorMessageBox(const AMessage: string);
procedure WarnMessageBox(const AMessage: string);
function NoYesMessageBox(const AMessage: string): Boolean;
function NoYesWarnMessageBox(const AMessage: string): Boolean;
function YesNoMessageBox(const AMessage: string): Boolean;

implementation

uses
  VCSBase;

const
  ctkOwnDSAMsg = 99;

type
  TDSAJVCSConfigStorage = class(TDSAStorage)
  private
    FKey: string;
    function FixKey(AKey: string): string;
  protected
    function GetCheckMarkTextSuffix: string; override;
    procedure SetCheckMarkTextSuffix(const Value: string); override;
  public
    constructor Create(const AKey: string);
    function ReadBool(const DSAInfo: TDSARegItem; const Key: string): Boolean; override;
    function ReadBoolDef(const DSAInfo: TDSARegItem; const Key: string;
      const Default: Boolean): Boolean; override;
    function ReadFloat(const DSAInfo: TDSARegItem; const Key: string): Extended; override;
    function ReadFloatDef(const DSAInfo: TDSARegItem; const Key: string;
      const Default: Extended): Extended; override;
    function ReadInt64(const DSAInfo: TDSARegItem; const Key: string): Int64; override;
    function ReadInt64Def(const DSAInfo: TDSARegItem; const Key: string;
      const Default: Int64): Int64; override;
    function ReadInteger(const DSAInfo: TDSARegItem; const Key: string): Integer; override;
    function ReadIntegerDef(const DSAInfo: TDSARegItem; const Key: string;
      const Default: Integer): Integer; override;
    function ReadString(const DSAInfo: TDSARegItem; const Key: string): string; override;
    function ReadStringDef(const DSAInfo: TDSARegItem; const Key: string;
      const Default: string): string; override;
    procedure WriteBool(const DSAInfo: TDSARegItem; const Key: string;
      const Value: Boolean); override;
    procedure WriteFloat(const DSAInfo: TDSARegItem; const Key: string;
      const Value: Extended); override;
    procedure WriteInt64(const DSAInfo: TDSARegItem; const Key: string;
      const Value: Int64); override;
    procedure WriteInteger(const DSAInfo: TDSARegItem; const Key: string;
      const Value: Integer); override;
    procedure WriteString(const DSAInfo: TDSARegItem; const Key: string;
      const Value: string); override;
    property Key: string read FKey write FKey;
  end;

//change the Key to the same DFS.DSA... did use
//  this is a bit dirty because when "DSA_State" in JvDSADialogs
//  will be changed this doesn't work any more !!
function TDSAJVCSConfigStorage.FixKey(AKey: string): string;
begin
  Result := AKey;
  if Result = 'DSA_State' then
    Result := 'DontShow';
end;

function TDSAJVCSConfigStorage.GetCheckMarkTextSuffix: string;
begin
  Result := '';
end;

procedure TDSAJVCSConfigStorage.SetCheckMarkTextSuffix(const Value: string);
begin
end;

constructor TDSAJVCSConfigStorage.Create(const AKey: string);
begin
  inherited Create;
  FKey := AKey;
end;

function TDSAJVCSConfigStorage.ReadBool(const DSAInfo: TDSARegItem; const Key: string): Boolean;
begin
//note - currently not used by JvDSADialogs
  Result := jvcsReadBool(Self.Key + '\' + DSAInfo.Name, Key, False);
end;

function TDSAJVCSConfigStorage.ReadBoolDef(const DSAInfo: TDSARegItem; const Key: string;
  const Default: Boolean): Boolean;
begin
  Result := jvcsReadBool(Self.Key + '\' + DSAInfo.Name, FixKey(Key), Default);
end;

function TDSAJVCSConfigStorage.ReadFloat(const DSAInfo: TDSARegItem; const Key: string): Extended;
begin
//note - currently not used by JvDSADialogs
  Result := jvcsReadFloat(Self.Key + '\' + DSAInfo.Name, Key, 0);
end;

function TDSAJVCSConfigStorage.ReadFloatDef(const DSAInfo: TDSARegItem; const Key: string;
  const Default: Extended): Extended;
begin
//note - currently not used by JvDSADialogs
  Result := jvcsReadFloat(Self.Key + '\' + DSAInfo.Name, Key, Default);
end;

function TDSAJVCSConfigStorage.ReadInt64(const DSAInfo: TDSARegItem; const Key: string): Int64;
begin
//note - currently not used by JvDSADialogs
  Result := 0;
end;

function TDSAJVCSConfigStorage.ReadInt64Def(const DSAInfo: TDSARegItem; const Key: string;
  const Default: Int64): Int64;
begin
//note - currently not used by JvDSADialogs
  Result := Default;
end;

function TDSAJVCSConfigStorage.ReadInteger(const DSAInfo: TDSARegItem; const Key: string): Integer;
begin
//note - currently not used by JvDSADialogs
  Result := jvcsReadInteger(Self.Key + '\' + DSAInfo.Name, Key, 0);
end;

function TDSAJVCSConfigStorage.ReadIntegerDef(const DSAInfo: TDSARegItem; const Key: string;
  const Default: Integer): Integer;
begin
  Result := jvcsReadInteger(Self.Key + '\' + DSAInfo.Name, Key, Default);
end;

function TDSAJVCSConfigStorage.ReadString(const DSAInfo: TDSARegItem; const Key: string): string;
begin
//note - currently not used by JvDSADialogs
  Result := jvcsReadString(Self.Key + '\' + DSAInfo.Name, Key, '');
end;

function TDSAJVCSConfigStorage.ReadStringDef(const DSAInfo: TDSARegItem; const Key: string;
  const Default: string): string;
begin
//note - currently not used by JvDSADialogs
  Result := jvcsReadString(Self.Key + '\' + DSAInfo.Name, Key, Default);
end;

procedure TDSAJVCSConfigStorage.WriteBool(const DSAInfo: TDSARegItem; const Key: string;
  const Value: Boolean);
begin
  jvcsWriteBool(Self.Key + '\' + DSAInfo.Name, FixKey(Key), Value);
end;

procedure TDSAJVCSConfigStorage.WriteFloat(const DSAInfo: TDSARegItem; const Key: string;
  const Value: Extended);
begin
//note - currently not used by JvDSADialogs
  jvcsWriteFloat(Self.Key + '\' + DSAInfo.Name, Key, Value);
end;

procedure TDSAJVCSConfigStorage.WriteInt64(const DSAInfo: TDSARegItem; const Key: string;
  const Value: Int64);
begin
//note - currently not used by JvDSADialogs
end;

procedure TDSAJVCSConfigStorage.WriteInteger(const DSAInfo: TDSARegItem; const Key: string;
  const Value: Integer);
begin
  jvcsWriteInteger(Self.Key + '\' + DSAInfo.Name, Key, Value);
end;

procedure TDSAJVCSConfigStorage.WriteString(const DSAInfo: TDSARegItem; const Key: string;
  const Value: string);
begin
//note - currently not used by JvDSADialogs
  jvcsWriteString(Self.Key + '\' + DSAInfo.Name, Key, Value);
end;

function DSAIdentsMessageDlg(const Msg: string; AType: TMsgDlgType;
  AButtons: TMsgDlgButtons; HelpCtx: Longint; Filename, ID: string;
  DefaultResult: Word): Word;
var
  CStorage: TDSAJVCSConfigStorage;
  LMsg: string;
begin
  CStorage := nil;
  try
    CStorage := TDSAJVCSConfigStorage.Create(Filename);

    LMsg := DontShowMsgText;
    if (Length(LMsg) > 0) and
      (LMsg[Length(LMsg)] = '.')
    then
      Delete(LMsg, Length(LMsg), 1);

    RegisterDSACheckMarkText(ctkOwnDSAMsg, LMsg);
    RegisterDSA(0, ID, '', CStorage, ctkOwnDSAMsg);
    SetDSAState(0, GetDSAState(0), DefaultResult);

    { TODO -oFL : A revoir : LCL/FPC implementation }
    //Result := DSAMessageDlg(0, Msg, AType, AButtons, HelpCtx);

  finally
    UnRegisterDSA(0);
    UnregisterDSACheckMarkText(ctkOwnDSAMsg);
    CStorage.Free;
  end;
end;

function DSAIdentsGetState(Filename, ID: string): Boolean;
var
  CStorage: TDSAJVCSConfigStorage;
begin
  CStorage := nil;
  try
    CStorage := TDSAJVCSConfigStorage.Create(Filename);
    RegisterDSA(0, ID, '', CStorage, ctkOwnDSAMsg);

    //why "not" ? - DFS.DSA... does the same and it seam to be the
    //same result
    Result := not GetDSAState(0);

  finally
    UnRegisterDSA(0);
    CStorage.Free;
  end;
end;

procedure DSAIdentsSetState(Filename, ID: string; Value: Boolean);
var
  CStorage: TDSAJVCSConfigStorage;
  DefaultResult: Integer;
begin
  CStorage := nil;
  try
    CStorage := TDSAJVCSConfigStorage.Create(Filename);
    RegisterDSA(0, ID, '', CStorage, ctkOwnDSAMsg);

    GetDSAState(0, DefaultResult);
    //why "not" ? - DFS.DSA... does the same and it seam to be the
    //same result
    SetDSAState(0, not Value, DefaultResult);

  finally
    UnRegisterDSA(0);
    CStorage.Free;
  end;
end;

procedure DSAIdentsClear(Filename, ID: string);
begin
  DSAIdentsSetState(Filename, ID, True);
end;

procedure InfoMessageBox(const AMessage: string);
begin
  // Modified by F. Libaud for LCL/FPC implementation
  MessageBox({$ifdef LCL}WidgetSet.AppHandle{$else}Application.Handle{$endif}, PChar(AMessage), cMsgBoxCaption, MB_OK or MB_ICONINFORMATION);
end;

procedure ErrorMessageBox(const AMessage: string);
begin
  // Modified by F. Libaud for LCL/FPC implementation
  MessageBox({$ifdef LCL}WidgetSet.AppHandle{$else}Application.Handle{$endif}, PChar(AMessage), cMsgBoxCaption, MB_OK or MB_ICONSTOP);
end;

procedure WarnMessageBox(const AMessage: string);
begin
  // Modified by F. Libaud for LCL/FPC implementation
  MessageBox({$ifdef LCL}WidgetSet.AppHandle{$else}Application.Handle{$endif}, PChar(AMessage), cMsgBoxCaption, MB_OK or MB_ICONWARNING);
end;

function NoYesMessageBox(const AMessage: string): Boolean;
begin
  // Modified by F. Libaud for LCL/FPC implementation
  Result := MessageBox({$ifdef LCL}WidgetSet.AppHandle{$else}Application.Handle{$endif}, PChar(AMessage), cMsgBoxCaption,
    MB_YESNO or MB_DEFBUTTON2 or MB_ICONQUESTION) = IDYES;
end;

function NoYesWarnMessageBox(const AMessage: string): Boolean;
begin
  // Modified by F. Libaud for LCL/FPC implementation
  Result := MessageBox({$ifdef LCL}WidgetSet.AppHandle{$else}Application.Handle{$endif}, PChar(AMessage), cMsgBoxCaption,
    MB_YESNO or MB_DEFBUTTON2 or MB_ICONWARNING) = IDYES;
end;

function YesNoMessageBox(const AMessage: string): Boolean;
begin
  // Modified by F. Libaud for LCL/FPC implementation
  Result := MessageBox({$ifdef LCL}WidgetSet.AppHandle{$else}Application.Handle{$endif}, PChar(AMessage), cMsgBoxCaption,
    MB_YESNO or MB_ICONQUESTION) = IDYES;
end;

end.
