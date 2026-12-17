unit DiffHelp;

{$IFDEF DELPHI6_UP}
  {$WARN UNIT_PLATFORM OFF}
  {$WARN SYMBOL_PLATFORM OFF}
{$ENDIF}

interface

uses
  JclDebug, Winapi.Windows, Vcl.Forms, System.SysUtils;

// include help context definitions
{$I jedivcsdiff.inc}


procedure ShowHelpContext(App: TApplication; Ctx: Integer);

implementation

uses
  HtmlHlp;

//------------------------------------------------------------------------------

procedure ShowHelpContext(App: TApplication; Ctx: Integer);
begin
  App.Helpfile := ChangeFileExt(App.ExeName,'.chm');
  HtmlHelp(0, PChar(App.HelpFile), HH_HELP_CONTEXT, Ctx);
end;


end.

