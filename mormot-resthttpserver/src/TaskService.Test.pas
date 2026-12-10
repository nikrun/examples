unit TaskService.Test;

{$mode objfpc}{$H+}

interface

uses
  SysUtils,
  fpcunit,
  testregistry,
  mormot.core.base,
  mormot.core.os,
  mormot.core.interfaces,
  mormot.orm.base,
  mormot.orm.core,
  mormot.soa.core,
  mormot.soa.client,
  mormot.net.client,
  mormot.rest.http.client,
  TaskModel,
  TaskService;

type
  TTaskServiceDirectTests = class(TTestCase)
  published
    procedure ValidatesTitleAndPriority;
    procedure AddCompleteAndSummaryInMemory;
  end;

  TTaskServerRemoteTests = class(TTestCase)
  published
    procedure ResolvesSoaProxyAndOrmOverHttp;
    procedure ServesMethodInfoEndpoint;
  end;

implementation

const
  TestRestPort = '18082';

{ TTaskServiceDirectTests }

procedure TTaskServiceDirectTests.ValidatesTitleAndPriority;
var
  Model: TOrmModel;
  RestServer: TTaskRestServer;
  Service: ITaskService;
begin
  Model := CreateTaskModel;
  RestServer := TTaskRestServer.Create(Model, '', False, False);
  Model.Owner := RestServer;
  try
    RestServer.ServiceDefine(TTaskService.Create(RestServer), [ITaskService]);
    AssertTrue(RestServer.Services.Resolve(ITaskService, Service));
    AssertEquals(TID(0), Service.AddTask('   ', 1));
    AssertEquals(TID(0), Service.AddTask('Bad priority low', 0));
    AssertEquals(TID(0), Service.AddTask('Bad priority high', 4));
    AssertFalse(Service.CompleteTask(999));
    Service := nil;
  finally
    RestServer.Free;
  end;
end;

procedure TTaskServiceDirectTests.AddCompleteAndSummaryInMemory;
var
  Model: TOrmModel;
  RestServer: TTaskRestServer;
  Service: ITaskService;
  Id1, Id2: TID;
  Counts: TTaskSummary;
begin
  Model := CreateTaskModel;
  RestServer := TTaskRestServer.Create(Model, '', False, False);
  Model.Owner := RestServer;
  try
    RestServer.ServiceDefine(TTaskService.Create(RestServer), [ITaskService]);
    AssertTrue(RestServer.Services.Resolve(ITaskService, Service));

    Id1 := Service.AddTask('Write mORMot example', 1);
    Id2 := Service.AddTask('Run nik test', 2);
    AssertTrue(Id1 > 0);
    AssertTrue(Id2 > Id1);
    AssertTrue(Service.CompleteTask(Id1));

    Service.GetSummary(Counts);
    AssertEquals(2, Counts.TotalCount);
    AssertEquals(1, Counts.OpenCount);
    AssertEquals(1, Counts.DoneCount);
    Service := nil;
  finally
    RestServer.Free;
  end;
end;

{ TTaskServerRemoteTests }

procedure TTaskServerRemoteTests.ResolvesSoaProxyAndOrmOverHttp;
var
  Host: TTaskServerHost;
  ClientModel: TOrmModel;
  Client: TRestHttpClientSocket;
  Service: ITaskService;
  TaskId: TID;
  Counts: TTaskSummary;
  LoadedTask: TOrmTask;
begin
  Host := TTaskServerHost.Create(TestRestPort, '', False);
  try
    ClientModel := CreateTaskModel;
    Client := TRestHttpClientSocket.Create('127.0.0.1', TestRestPort, ClientModel);
    ClientModel.Owner := Client;
    try
      Client.ServiceDefine([ITaskService], sicShared);
      AssertTrue(Client.Services.Resolve(TypeInfo(ITaskService), Service));

      TaskId := Service.AddTask('Remote SOA task', 1);
      AssertTrue(TaskId > 0);
      AssertTrue(Service.CompleteTask(TaskId));

      Service.GetSummary(Counts);
      AssertEquals(1, Counts.TotalCount);
      AssertEquals(0, Counts.OpenCount);
      AssertEquals(1, Counts.DoneCount);

      LoadedTask := TOrmTask.Create;
      try
        AssertTrue(Client.Orm.Retrieve(TaskId, LoadedTask));
        AssertEquals('Remote SOA task', string(LoadedTask.Title));
        AssertEquals(1, LoadedTask.Priority);
        AssertTrue(LoadedTask.Done);
      finally
        LoadedTask.Free;
      end;

      Service := nil;
    finally
      Client.Free;
    end;
  finally
    Host.Free;
  end;
end;

procedure TTaskServerRemoteTests.ServesMethodInfoEndpoint;
var
  Host: TTaskServerHost;
  HttpClient: THttpClientSocket;
  HttpStatus: Integer;
begin
  Host := TTaskServerHost.Create(TestRestPort, '', True);
  try
    HttpClient := THttpClientSocket.Open('127.0.0.1', TestRestPort);
    try
      HttpStatus := HttpClient.Get('/api/Info');
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('mormot-resthttpserver', string(HttpClient.Content)) > 0);
      AssertTrue(Pos('"taskCount":3', string(HttpClient.Content)) > 0);
    finally
      HttpClient.Free;
    end;
  finally
    Host.Free;
  end;
end;

initialization
  RegisterTest(TTaskServiceDirectTests);
  RegisterTest(TTaskServerRemoteTests);

end.
