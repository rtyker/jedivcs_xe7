unit JVCSDLLLineHistoryFrame;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Windows, System.SysUtils, Vcl.Controls, Vcl.ExtCtrls, Vcl.Forms;

procedure AddLineHistoryControl(AApplicationHandle, AParentHandle: THandle); stdcall;
procedure SetLineHistoryControlParentHandle(AHandle: THandle); stdcall;
procedure SetLineHistoryControlModuleAndExtension(AModule, AExtension: PChar); stdcall;

implementation

uses
  DBModule, JVCSLineHistoryDefaultProvider, JVCSLineHistoryFrame;

var
  TempForm: TForm = nil;
  Panel: TPanel = nil;
  FLineHistoryProvider: TJVCSConnectionLineHistoryProvider = nil;
  LineHistoryFrame: TJVCSLineHistoryFrm = nil;
  
procedure AddLineHistoryControl(AApplicationHandle, AParentHandle: THandle); stdcall;
var
  ParentRect: TRect;
begin
  Application.Handle := AApplicationHandle;
  TempForm := TForm.Create(nil);
  Panel := TPanel.Create(TempForm);
  Panel.Parent := TempForm;
  Panel.Align := alClient;
  Panel.BevelOuter := bvNone;

  FLineHistoryProvider := TJVCSConnectionLineHistoryProvider.Create(GetJvcsConnection);

  LineHistoryFrame := TJVCSLineHistoryFrm.Create(Panel);
  LineHistoryFrame.Provider := FLineHistoryProvider;
  LineHistoryFrame.Enable;
  LineHistoryFrame.Parent := Panel;
  LineHistoryFrame.Align := alClient;
  //LineHistoryFrame.ModuleName := AModuleName;
  //LineHistoryFrame.SelectedExtension := ModuleExtension;
  //LineHistoryFrame.OnSettingsChanged := LineHistorySettingsChanged;
  //LineHistoryFrame.Settings := FLineHistorySettings;

  {
  Panel.Parent := nil;
  Panel.ParentWindow := AHandle;
  Windows.GetClientRect(AHandle, ParentRect);
  Panel.SetBounds(0, 0, ParentRect.Right, ParentRect.Bottom);
  }
  TempForm.BorderStyle := bsNone;
  TempForm.Parent := nil;
  TempForm.ParentWindow := AParentHandle;
  TempForm.Show;
  Windows.GetClientRect(AParentHandle, ParentRect);
  TempForm.SetBounds(0, 0, ParentRect.Right, ParentRect.Bottom);
end;

procedure SetLineHistoryControlParentHandle(AHandle: THandle); stdcall;
var
  ParentRect: TRect;
begin
  {
  Panel.ParentWindow := AHandle;
  //Form1.Panel1.Update;
  Application.ProcessMessages;
  GetClientRect(AHandle, ParentRect);
  Panel.SetBounds(0, 0, ParentRect.Right, ParentRect.Bottom);
  }
  TempForm.ParentWindow := AHandle;
  //Form1.Panel1.Update;
  Application.ProcessMessages;
  GetClientRect(AHandle, ParentRect);
  TempForm.SetBounds(0, 0, ParentRect.Right, ParentRect.Bottom);
end;

procedure SetLineHistoryControlModuleAndExtension(AModule, AExtension: PChar); stdcall;
begin
  if Assigned(LineHistoryFrame) then
  begin
    LineHistoryFrame.ModuleName := StrPas(AModule);
    LineHistoryFrame.SelectedExtension := StrPas(AExtension);
  end;
end;

end.