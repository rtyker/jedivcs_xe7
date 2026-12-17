unit ExtBugtracker;

interface

uses
  Winapi.Windows, System.SysUtils, Vcl.Menus, Vcl.ComCtrls;

procedure CheckCommentForExternalBugtrackerReference(AListItem: TListItem; AMenuItem, ASeparator: TMenuItem);
procedure OpenExternalBugtracker;

implementation

uses
  JclPCRE, Vcl.Dialogs, VcsBase, Winapi.ShellAPI;

var
  LastBugReference: string = '';

procedure CheckCommentForExternalBugtrackerReference(AListItem: TListItem; AMenuItem, ASeparator: TMenuItem);
var
  R: TJclRegEx;
  S: string;
begin
  LastBugReference := '';
  if (sBugtrackerURL <> '') and (sBugtrackerRegEx <> '') and Assigned(AListItem) and (AListItem.SubItems.Count > 4) then
  begin
    S := AListItem.SubItems[4];
    if S <> '' then
    begin
      R := TJclRegEx.Create;
      try
        R.Compile(sBugtrackerRegEx, False, False);
        if R.Match(S) then
          LastBugReference := R.NamedCaptures['bug'];
      finally
        R.Free;
      end;
    end;
  end;

  if LastBugReference <> '' then
  begin
    AMenuItem.Caption := Format('Open Bug "%s" in external bugtracker', [LastBugReference]);
  end;
  AMenuItem.Visible  := LastBugReference <> '';
  ASeparator.Visible := AMenuItem.Visible;
end;

procedure OpenExternalBugtracker;
begin
  ShellExecute(0, 'open', PChar(StringReplace(sBugtrackerURL, '{bug}', LastBugReference, [])), nil, nil, sw_ShowNormal);
end;

end.
