unit TaskModel;

{$mode objfpc}{$H+}

interface

uses
  mormot.core.base,
  mormot.core.rtti,
  mormot.core.interfaces,
  mormot.orm.base,
  mormot.orm.core;

type
  { ORM entity exposed automatically at /api/Task. }
  TOrmTask = class(TOrm)
  private
    FTitle: RawUtf8;
    FPriority: Integer;
    FDone: Boolean;
    FCreatedAt: TCreateTime;
  published
    property Title: RawUtf8 read FTitle write FTitle;
    property Priority: Integer read FPriority write FPriority;
    property Done: Boolean read FDone write FDone;
    property CreatedAt: TCreateTime read FCreatedAt write FCreatedAt;
  end;

  TOrmTaskObjArray = array of TOrmTask;

  { Data transfer record returned by ITaskService.Summary. }
  TTaskSummary = packed record
    TotalCount: Integer;
    OpenCount: Integer;
    DoneCount: Integer;
  end;

  { Interface-based SOA contract exposed at /api/TaskService.<Method>. }
  ITaskService = interface(IInvokable)
    ['{D7E2A491-4B83-4F2C-9E15-6A8C31B24D09}']
    function AddTask(const Title: RawUtf8; Priority: Integer): TID;
    function CompleteTask(TaskId: TID): Boolean;
    procedure GetSummary(out Counts: TTaskSummary);
  end;

function CreateTaskModel: TOrmModel;

implementation

function CreateTaskModel: TOrmModel;
begin
  Result := TOrmModel.Create([TOrmTask], 'api');
end;

initialization
  Rtti.RegisterFromText(TypeInfo(TTaskSummary),
    'totalCount:Integer openCount:Integer doneCount:Integer');
  TInterfaceFactory.RegisterInterfaces([TypeInfo(ITaskService)]);

end.
