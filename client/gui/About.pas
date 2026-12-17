unit About;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  JVCSBaseAboutDialog, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, JvRichEdit;

type
  TVCSAbout = class(TJVCSBaseAboutDlg)
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    { Private declarations }
  protected
    function GetVersionInformation(AwithFileDate: Boolean): string; override;
  public
    { Public declarations }
  end;

var
  VCSAbout: TVCSAbout;

implementation

uses
  VCSCommon, VCSBase, VCSProcBase, JVCSClientConsts, JclFileUtils, JvJVCLUtils,
  JVCSGUIClientResources  {$IFDEF LANGUAGE}, JvGnugettext  {$ENDIF LANGUAGE};

{$R *.dfm}

procedure TVCSAbout.FormCreate(Sender: TObject);
begin
  try
    {$IFDEF BETA}
    if cBetaDateTime >= Now then
    begin
      MsgOK ( WindowHandle
            , Format( JVCSRES_Beta_37s + #13+#10 +
                      JVCSRES_This_is_a_beta_version_for_test_and_debug_purposes33 + #13+#10 +
                      JVCSRES_Do_NOT_publish_or_distribute_this_version33 + #13+#10 +
                      JVCSRES_This_version_expires_after_37s33
                    , [cBetaVer, DateTimeToStr(cBetaDateTime)]
                    )
              , JVCSRES_JEDI_VCS_Beta_Version
              , MB_ICONWARNING
              );
    end; // if cBetaDateTime >= Now then begin
    {$ENDIF BETA}
    inherited;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure TVCSAbout.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  inherited;
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_Credits_Copyrights);
end;

function TVCSAbout.GetVersionInformation(AwithFileDate: Boolean): string;
var
  Msg: string;
  JclFileVersionInfo: TJclFileVersionInfo;
begin
  Msg := inherited GetVersionInformation(AwithFileDate);

  Msg := Msg + JVCSRES_Installed_versions58 + #13;

  // -- Version of crypt Dll
  if FileExists(sDLLDirectory + cCryptDLLName) then
  begin
    JclFileVersionInfo := TJclFileVersionInfo.Create(sDLLDirectory + cCryptDLLName);
    try
      Msg := Msg + cCryptDLLName + ' V ' + JclFileVersionInfo.ProductVersion + ' [' +
              JclFileVersionInfo.FileVersion + ']' + #13;
    finally
      JclFileVersionInfo.Free;
    end;
  end
  else
  begin
    Msg := Msg + cCryptDLLName + ' N/A' + #13;
  end;

  // -- Version of Diff Tool  
  if FileExists(sDLLDirectory + cVCSDiffName) then
  begin
    JclFileVersionInfo := TJclFileVersionInfo.Create(sDLLDirectory + cVCSDiffName);
    try
      Msg := Msg + cVCSDiffName + ' V ' + JclFileVersionInfo.ProductVersion + ' [' +
              JclFileVersionInfo.FileVersion + ']' + #13;
    finally
      JclFileVersionInfo.Free;
    end;
  end
  else
  begin
    Msg := Msg + cVCSDiffName + ' N/A' + #13;
  end;

  // -- Version of report-dll
  if FileExists(sDLLDirectory + cJVCSReportDll) then
  begin
    JclFileVersionInfo := TJclFileVersionInfo.Create(sDLLDirectory + cJVCSReportDll);
    try
      Msg := Msg + cJVCSReportDll + ' V ' + JclFileVersionInfo.ProductVersion + ' [' +
              JclFileVersionInfo.FileVersion + ']' + #13;
    finally
      JclFileVersionInfo.Free;
    end;
  end 
  else 
  begin
    Msg := Msg + cJVCSReportDll + ' N/A' + #13;
  end;

  // -- Version of DelZip Zip-dll
  if FileExists(sDLLDirectory + 'zipdll.dll') then 
  begin
    JclFileVersionInfo := TJclFileVersionInfo.Create(sDLLDirectory + 'zipdll.dll');
    try
      Msg := Msg + 'zipdll.dll' + ' V ' + JclFileVersionInfo.ProductVersion + ' [' +
              JclFileVersionInfo.FileVersion + ']' + #13;
    finally
      JclFileVersionInfo.Free;
    end;
  end
  else
  begin
    Msg := Msg + 'zipdll.dll' + ' N/A' + #13;
  end;

  // -- Version of DelZip Zip-dll
  if FileExists(sDLLDirectory + 'unzdll.dll') then
  begin
    JclFileVersionInfo := TJclFileVersionInfo.Create(sDLLDirectory + 'unzdll.dll');
    try
      Msg := Msg + 'unzdll.dll' + ' V ' + JclFileVersionInfo.ProductVersion + ' [' +
              JclFileVersionInfo.FileVersion + ']' + #13;
    finally
      JclFileVersionInfo.Free;
    end;
  end
  else
  begin
    Msg := Msg + 'unzdll.dll' + ' N/A' + #13;
  end;

  Msg := Msg + #13 + JVCSRES_Required_server47service_versions58 + #13 +
         GetSrvRequiredVersionString(svIdOraOci) + #13 +
         GetSrvRequiredVersionString(svIdUIB) + #13 +
         GetSrvRequiredVersionString(svIdMSSQL) + #13 +
         GetSrvRequiredVersionString(svIdMySQL);

  Result := Msg;
end;

end.
