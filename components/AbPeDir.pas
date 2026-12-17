unit AbPeDir;

{ Modified by F. Libaud }
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I AbDefine.inc}

{$I AbDefine.inc}

interface

uses
  Winapi.Windows, QGraphics, QForms, QControls, QStdCtrls, QButtons, QExtCtrls,
  DesignIntf, DesignEditors, System.SysUtils, System.Classes;

type
  TAbDirectoryProperty = class( TStringProperty )
  public
    function GetAttributes: TPropertyAttributes;
             override;
    procedure Edit;
              override;
  end;

implementation

uses
  {$IFDEF UsingClx}    AbQDgDir;
{$ELSE}
  AbDlgDir;
{$ENDIF}


function TAbDirectoryProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog];
end;

{$IFDEF MSWINDOWS}
procedure TAbDirectoryProperty.Edit;
var
  D : TAbDirDlg;
begin
  D := TAbDirDlg.Create(Application);
  try
    D.Caption := 'Directory';
    D.AdditionalText := 'Select Directory';
    if D.Execute then
      Value := D.SelectedFolder;
  finally
    D.Free;
  end;
end;
{$ELSE}
procedure TAbDirectoryProperty.Edit;
var
  D : TDirDlg;
begin
  D := TDirDlg.Create(Application);
  try
{$IFDEF MSWINDOWS}
    D.DirectoryListBox1.Directory := Value;
{$ENDIF}
    D.ShowModal;
    if D.ModalResult = mrOK then
      Value := D.SelectedFolder;
  finally
    D.Free;
  end;
end;
{$ENDIF}

end.
