unit JVCSForms;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Vcl.Forms, Vcl.Controls;

type
  TJVCSForm = class(TForm)
  private
    { Private declarations }
  protected
    { Protected declarations }
{$IFNDEF IDEDLL}
    procedure CreateParams(var Params: TCreateParams); override;
{$ENDIF ~IDEDLL}
  public
    { Public declarations }
  end;

implementation

{$IFNDEF IDEDLL}
procedure TJVCSForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  {$IFNDEF DELPHI2007_UP}
  if Owner is TWinControl then
  begin
    Params.WndParent := TWinControl(Owner).Handle;
  end else if Owner is TApplication then
  begin
    Params.WndParent := Application.Mainform.Handle;
  end;
  {$ENDIF ~DELPHI2007_UP}
end;
{$ENDIF ~IDEDLL}

end.
