unit HtmlHlp;

interface

uses
  Winapi.Windows;

const
  HH_DISPLAY_TOPIC = $0000;
  HH_HELP_CONTEXT = $000F;
  HH_CLOSE_ALL = $0012;

function HtmlHelp(hwndCaller: HWND; pszFile: PChar; uCommand: UINT;
  dwData: DWORD): HWND; stdcall;

implementation

{$IFDEF UNICODE}
function HtmlHelp; external 'hhctrl.ocx' name 'HtmlHelpW';
{$ELSE}
function HtmlHelp; external 'hhctrl.ocx' name 'HtmlHelpA';
{$ENDIF}

end.
