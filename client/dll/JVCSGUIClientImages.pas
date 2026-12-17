unit JVCSGUIClientImages;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  System.SysUtils, System.Classes, Vcl.Forms, Vcl.ImgList, Vcl.Controls;

type
  TJVCSGUIClientImagesDataModule = class(TDataModule)
    ToolImageList: TImageList;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  JVCSGUIClientImagesDataModule: TJVCSGUIClientImagesDataModule;

function GetToolImageList: TImageList;
function ShowMenuBitmaps: Boolean;

implementation

uses
  ConfigStorage, VCSBase;

{$R *.dfm}

function GetToolImageList: TImageList;
begin
  if not Assigned(JVCSGUIClientImagesDataModule) then
    Application.CreateForm(TJVCSGUIClientImagesDataModule, JVCSGUIClientImagesDataModule);
  Result := JVCSGUIClientImagesDataModule.ToolImageList;
end;

function ShowMenuBitmaps: Boolean;
begin
  Result := jvcsReadBool(sBaseRegistryKey + crbWindows, 'ProjMan_ShowMenuBitmaps', True);
end;

end.
