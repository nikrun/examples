program MormotHttpServer;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils,
  nikmanifest,
  mormot.core.base,
  NotesServer;

procedure PrintUsage;
begin
  WriteLn('Usage: mormot-httpserver [port] | --help');
  WriteLn('  port    TCP port to listen on (default: 8080)');
end;

var
  Port: RawUtf8;
  Arg: string;
  Server: TNotesHttpServer;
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

  Server := TNotesHttpServer.Create(Port, True);
  try
    WriteLn(Format('%s %s listening on http://localhost:%s',
      [ProjectName, ProjectVersion, string(Port)]));
    WriteLn(Format('  Target   : %s | Free Pascal %s | Profile: %s',
      [BuildTarget, BuildFpcVersion, BuildProfile]));
    WriteLn('  Endpoints: GET / | GET /api/health | GET/POST /api/notes | GET/DELETE /api/notes/<id>');
    WriteLn('Press [Enter] to stop the server.');
    ReadLn;
  finally
    Server.Free;
  end;
end.
