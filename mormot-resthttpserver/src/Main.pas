program MormotRestHttpServer;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils,
  nikmanifest,
  mormot.core.base,
  TaskService;

procedure PrintUsage;
begin
  WriteLn('Usage: mormot-resthttpserver [port] [--data <file.json>] | --help');
  WriteLn('  port           TCP port to listen on (default: 8080)');
  WriteLn('  --data <file>  Optional JSON file for persistent storage');
end;

var
  I: Integer;
  Arg: string;
  Port: RawUtf8;
  DataFile: TFileName;
  Host: TTaskServerHost;
begin
  Port := '8080';
  DataFile := '';
  I := 1;
  while I <= ParamCount do
  begin
    Arg := ParamStr(I);
    if (Arg = '--help') or (Arg = '-h') then
    begin
      PrintUsage;
      Halt(0);
    end
    else if (Arg = '--data') and (I < ParamCount) then
    begin
      Inc(I);
      DataFile := ParamStr(I);
    end
    else
      Port := RawUtf8(Arg);
    Inc(I);
  end;

  Host := TTaskServerHost.Create(Port, DataFile, True);
  try
    WriteLn(Format('%s %s listening on http://localhost:%s',
      [ProjectName, ProjectVersion, string(Port)]));
    WriteLn(Format('  Target : %s | Free Pascal %s | Profile: %s',
      [BuildTarget, BuildFpcVersion, BuildProfile]));
    if DataFile <> '' then
      WriteLn(Format('  Storage: %s', [DataFile]))
    else
      WriteLn('  Storage: in-memory (TRestServerFullMemory)');
    WriteLn('  ORM    : GET http://localhost:' + string(Port) + '/api/Task?select=ID,Title,Priority,Done');
    WriteLn('  SOA    : GET http://localhost:' + string(Port) + '/api/TaskService.GetSummary');
    WriteLn('           POST http://localhost:' + string(Port) + '/api/TaskService.AddTask  ["New task", 1]');
    WriteLn('  Info   : GET http://localhost:' + string(Port) + '/api/Info');
    WriteLn('Press [Enter] to stop the server.');
    ReadLn;
  finally
    Host.Free;
  end;
end.
