unit GetGlobalSettings;

{$I COMPOPT.INC}

interface

uses
  Winapi.Windows, System.Classes, Vcl.Forms;

procedure GetGlobalUserSettings(App : TApplication; WHandle : HWND);

implementation

uses
  System.SysUtils, VCSBase, VCSProcBase, DBModule, ConfigStorage;

procedure GetGlobalUserSettings;
var
  i : integer;
begin
  with DataModule1 do
  begin
    AppSrvClient1.Request.Rewrite;
    AppSrvClient1.FunctionCode := 'READ_CONFIG_DATA';
    AppSrvClient1.Request.WriteFields(True, [TransactionNr]);
    AppSrvClient1.Request.WriteFields(False, [ServerUserID]);
    for i := 1 to 18 do
      AppSrvClient1.Request.WriteFields(True, ['Option' + IntToStr(i)]);
    SetupTimeoutCounter;
    AppSrvClient1.Send;

    while WaitForAppSrvClient do
      App.ProcessMessages;
    if (AppSrvClientErr = -99) then
    begin
      ShowServerTimeOut(WHandle);
      Exit;
    end;
    if (AppSrvClientErr <> 0) or
      (AppSrvClient1.AnswerStatus <> '200') then
    begin
      ShowServerError(WHandle, AppSrvClient1.Answer.Fields[0],
        AppSrvClient1.AnswerStatus);
      Exit;
    end;

    AppSrvClient1.Answer.First;
    while not AppSrvClient1.Answer.EOF do
    begin
      if (AppSrvClient1.Answer.Fields[1] <> '???') then
        jvcsWriteString(sBaseRegistryKey + crbOptions + '\CCS',
          AppSrvClient1.Answer.Fields[0], AppSrvClient1.Answer.Fields[1]);
      AppSrvClient1.Answer.Next;
    end;
  end; // with DataModule1 do begin
end;

end.
