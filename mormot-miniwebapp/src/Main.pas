program MormotMiniWebApp;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils,
  nikmanifest,
  mormot.core.base,
  BoardServer;

procedure PrintUsage;
begin
  WriteLn('Usage: mormot-miniwebapp [port] | --help');
  WriteLn('  port    TCP port to listen on (default: 8080)');
end;

var
  Port: RawUtf8;
  Arg: string;
  Server: TBoardWebServer;
begin
  Port := '8080';
  if ParamCount >= 1 then
  begin
    Arg := ParamStr(1);
    if (Arg = '--help') or (Arg = '-h') then
    begin
      PrintUsage;
      Halt(0);
    end;
    Port := RawUtf8(Arg);
  end;

  Server := TBoardWebServer.Create(Port, True);
  try
    WriteLn(Format('%s %s running!', [ProjectName, ProjectVersion]));
    WriteLn(Format('  Open http://localhost:%s in your browser', [string(Port)]));
    WriteLn(Format('  Target: %s | Free Pascal %s | Profile: %s',
      [BuildTarget, BuildFpcVersion, BuildProfile]));
    WriteLn('Press [Enter] to stop the server.');
    ReadLn;
  finally
    Server.Free;
  end;
end.
