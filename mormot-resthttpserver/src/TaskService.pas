unit TaskService;

{$mode objfpc}{$H+}

interface

uses
  SysUtils,
  nikmanifest,
  mormot.core.base,
  mormot.core.os,
  mormot.core.text,
  mormot.core.interfaces,
  mormot.orm.base,
  mormot.orm.core,
  mormot.rest.core,
  mormot.rest.server,
  mormot.rest.memserver,
  mormot.soa.core,
  mormot.soa.server,
  mormot.rest.http.server,
  TaskModel;

type
  { Server-side implementation of ITaskService backed by TRestServerFullMemory. }
  TTaskService = class(TInterfacedObject, ITaskService)
  private
    FRest: TRestServerFullMemory;
  public
    constructor Create(RestServer: TRestServerFullMemory);
    function AddTask(const Title: RawUtf8; Priority: Integer): TID;
    function CompleteTask(TaskId: TID): Boolean;
    procedure GetSummary(out Counts: TTaskSummary);
  end;

  { In-memory REST server publishing TOrmTask CRUD, ITaskService SOA, and /api/Info. }
  TTaskRestServer = class(TRestServerFullMemory)
  public
    procedure SeedSampleTasks;
  published
    procedure Info(Ctxt: TRestServerUriContext);
  end;

  { Composition root wiring TTaskRestServer to TRestHttpServer (useHttpAsync). }
  TTaskServerHost = class
  private
    FRest: TTaskRestServer;
    FHttp: TRestHttpServer;
    FPort: RawUtf8;
  public
    constructor Create(const Port: RawUtf8; const DataFile: TFileName = '';
      SeedSamples: Boolean = True);
    destructor Destroy; override;
    property Port: RawUtf8 read FPort;
    property Rest: TTaskRestServer read FRest;
  end;

implementation

{ TTaskService }

constructor TTaskService.Create(RestServer: TRestServerFullMemory);
begin
  inherited Create;
  FRest := RestServer;
end;

function TTaskService.AddTask(const Title: RawUtf8; Priority: Integer): TID;
var
  CleanTitle: RawUtf8;
  Task: TOrmTask;
begin
  Result := 0;
  CleanTitle := RawUtf8(Trim(string(Title)));
  if (CleanTitle = '') or (Priority < 1) or (Priority > 3) then
    Exit;

  Task := TOrmTask.Create;
  try
    Task.Title := CleanTitle;
    Task.Priority := Priority;
    Task.Done := False;
    Result := FRest.Orm.Add(Task, True);
  finally
    Task.Free;
  end;
end;

function TTaskService.CompleteTask(TaskId: TID): Boolean;
var
  Task: TOrmTask;
begin
  Result := False;
  if TaskId <= 0 then
    Exit;

  Task := TOrmTask.Create;
  try
    if not FRest.Orm.Retrieve(TaskId, Task) then
      Exit;
    Task.Done := True;
    Result := FRest.Orm.Update(Task);
  finally
    Task.Free;
  end;
end;

procedure TTaskService.GetSummary(out Counts: TTaskSummary);
var
  Tasks: TOrmTaskObjArray;
  I: Integer;
begin
  Counts := Default(TTaskSummary);
  Tasks := nil;
  if not FRest.Orm.RetrieveListObjArray(Tasks, TOrmTask, '', []) then
    Exit;
  try
    Counts.TotalCount := Length(Tasks);
    for I := 0 to High(Tasks) do
      if Tasks[I].Done then
        Inc(Counts.DoneCount)
      else
        Inc(Counts.OpenCount);
  finally
    for I := 0 to High(Tasks) do
      Tasks[I].Free;
  end;
end;

{ TTaskRestServer }

procedure TTaskRestServer.SeedSampleTasks;
var
  Task: TOrmTask;
begin
  if Orm.TableRowCount(TOrmTask) > 0 then
    Exit;

  Task := TOrmTask.Create;
  try
    Task.Title := 'Explore mORMot 2 ORM routes';
    Task.Priority := 1;
    Task.Done := True;
    Orm.Add(Task, True);

    Task.Title := 'Call ITaskService over HTTP';
    Task.Priority := 2;
    Task.Done := False;
    Orm.Add(Task, True);

    Task.Title := 'Inspect nik.yaml dependency setup';
    Task.Priority := 3;
    Task.Done := False;
    Orm.Add(Task, True);
  finally
    Task.Free;
  end;
end;

procedure TTaskRestServer.Info(Ctxt: TRestServerUriContext);
begin
  Ctxt.Returns([
    'service', ProjectName,
    'version', ProjectVersion,
    'target', BuildTarget,
    'fpc', BuildFpcVersion,
    'profile', BuildProfile,
    'taskCount', Orm.TableRowCount(TOrmTask)
  ]);
end;

{ TTaskServerHost }

constructor TTaskServerHost.Create(const Port: RawUtf8;
  const DataFile: TFileName; SeedSamples: Boolean);
var
  Model: TOrmModel;
begin
  inherited Create;
  FPort := Port;
  Model := CreateTaskModel;
  FRest := TTaskRestServer.Create(Model, DataFile, False, False);
  Model.Owner := FRest;
  FRest.ServiceDefine(TTaskService.Create(FRest), [ITaskService]);
  if SeedSamples then
    FRest.SeedSampleTasks;
  FHttp := TRestHttpServer.Create(FPort, [FRest], '+', useHttpAsync);
end;

destructor TTaskServerHost.Destroy;
begin
  FreeAndNil(FHttp);
  FreeAndNil(FRest);
  inherited Destroy;
end;

end.
