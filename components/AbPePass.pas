unit AbPePass;

{ Modified by F. Libaud }
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I AbDefine.inc}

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
  TAbPasswordProperty = class( TStringProperty )
  public
    function GetAttributes: TPropertyAttributes;
             override;
    procedure Edit;
              override;
  end;

implementation

uses
  {$IFDEF UsingClx}    AbQDgPwd;
{$ELSE}
  AbDlgPwd;
{$ENDIF}

function TAbPasswordProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog];
end;

procedure TAbPasswordProperty.Edit;
var
  D : TPasswordDlg;
begin
  D := TPasswordDlg.Create( Application );
  try
    D.Edit1.Text := Value;
    D.ShowModal;
    if D.ModalResult = mrOK then
      Value := D.Edit1.Text;
  finally
    D.Free;
  end;
end;

end.
