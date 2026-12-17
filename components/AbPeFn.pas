unit AbPeFn;

{ Modified by F. Libaud }
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I AbDefine.inc}

{$I AbDefine.inc}

interface

uses
  {$IFDEF UsingClx }    QDialogs, QForms, {$ELSE}    Vcl.Dialogs, Vcl.Forms,
  {$ENDIF}    DesignIntf, DesignEditors, System.SysUtils;


type
  TAbFileNameProperty = class(TStringProperty)
  public
    function GetAttributes: TPropertyAttributes;
      override;
    procedure Edit;
      override;
  end;

  TAbExeNameProperty = class(TStringProperty)
  public
    function GetAttributes: TPropertyAttributes;
      override;
    procedure Edit;
      override;
  end;

  TAbCabNameProperty = class( TStringProperty )
  public
    function GetAttributes: TPropertyAttributes;
      override;
    procedure Edit;
      override;
  end;

  TAbLogNameProperty = class( TStringProperty )
  public
    function GetAttributes: TPropertyAttributes;
      override;
    procedure Edit;
      override;
  end;

implementation

uses
  AbResString, AbArcTyp;

{ -------------------------------------------------------------------------- }
procedure AbGetFilename(const Ext : string;
                        const Filter : string;
                        const Title : string;
                          var aFilename : string);
var
  D : TOpenDialog;
begin
  D := TOpenDialog.Create( Application );
  try
    D.DefaultExt := Ext;
    D.Filter := Filter;
    D.FilterIndex := 0;
    D.Options := [];
    D.Title := Title;
    D.FileName := aFilename;
    if D.Execute then
      aFilename := D.FileName;
  finally
    D.Free;
  end;
end;

{ == for zip files ========================================================= }
function TAbFileNameProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog];
end;
{ -------------------------------------------------------------------------- }
procedure TAbFileNameProperty.Edit;
var
  FN : string;
begin
  FN := Value;
  AbGetFilename(AbDefaultExtS, AbFilterS, AbFileNameTitleS, FN);
  Value := FN;
end;

{ == for exe files ========================================================= }
function TAbExeNameProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog];
end;
{ -------------------------------------------------------------------------- }
procedure TAbExeNameProperty.Edit;
var
  FN : string;
begin
  FN := Value;
  AbGetFilename(AbExeExtS, AbExeFilterS, AbFileNameTitleS, FN);
  Value := FN;
end;

{ == for cab files ========================================================= }
function TAbCabNameProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog];
end;
{ -------------------------------------------------------------------------- }
procedure TAbCabNameProperty.Edit;
var
  FN : string;
begin
  FN := Value;
  AbGetFilename(AbCabExtS, AbCabFilterS, AbFileNameTitleS, FN);
  Value := FN;
end;

{ == for log files ========================================================= }
function TAbLogNameProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog];
end;
{ -------------------------------------------------------------------------- }
procedure TAbLogNameProperty.Edit;
var
  FN : string;
begin
  FN := Value;
  AbGetFilename(AbLogExtS, AbLogFilterS, AbFileNameTitleS, FN);
  Value := FN;
end;
{ -------------------------------------------------------------------------- }

end.

