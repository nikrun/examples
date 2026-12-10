unit BoardServer;

{$mode objfpc}{$H+}

interface

uses
  SysUtils,
  nikmanifest,
  mormot.core.base,
  mormot.core.os,
  mormot.core.rtti,
  mormot.core.json,
  mormot.net.http,
  mormot.net.server,
  mormot.net.async,
  WebAssets;

type
  TBoardCard = packed record
    Id: Int64;
    Title: RawUtf8;
    Tag: RawUtf8;
    Column: RawUtf8;
  end;

  TBoardCardArray = array of TBoardCard;

  TBoardCardInput = packed record
    Title: RawUtf8;
    Tag: RawUtf8;
    Column: RawUtf8;
  end;

  { Thread-safe in-memory store for Kanban cards. }
  TBoardStore = class
  private
    FLock: TSynLocker;
    FNextId: Int64;
    FItems: TBoardCardArray;
  public
    constructor Create;
    destructor Destroy; override;
    procedure SeedDefaults;
    function Count: Integer;
    function ListAll: TBoardCardArray;
    function Add(const Title, Tag, Column: RawUtf8; out Created: TBoardCard;
      out ErrorMsg: RawUtf8): Boolean;
    function Update(Id: Int64; const Input: TBoardCardInput;
      out Updated: TBoardCard; out ErrorMsg: RawUtf8): Integer;
    function Delete(Id: Int64): Boolean;
  end;

  { Self-contained Kanban mini web app backed by mORMot 2 THttpAsyncServer. }
  TBoardWebServer = class
  private
    FStore: TBoardStore;
    FHttp: THttpAsyncServer;
    FPort: RawUtf8;
    function DoOnRequest(Ctxt: THttpServerRequestAbstract): Cardinal;
    function HandleCardsCollection(Ctxt: THttpServerRequestAbstract): Cardinal;
    function HandleCardItem(Ctxt: THttpServerRequestAbstract; Id: Int64): Cardinal;
  public
    constructor Create(const Port: RawUtf8; SeedSamples: Boolean = True);
    destructor Destroy; override;
    property Port: RawUtf8 read FPort;
    property Store: TBoardStore read FStore;
  end;

function IsValidColumn(const Column: RawUtf8): Boolean;

implementation

function IsValidColumn(const Column: RawUtf8): Boolean;
begin
  Result := (Column = 'todo') or (Column = 'doing') or (Column = 'done');
end;

function SetJsonResponse(Ctxt: THttpServerRequestAbstract;
  StatusCode: Cardinal; const JsonBody: RawUtf8): Cardinal;
begin
  Ctxt.OutContent := JsonBody;
  Ctxt.OutContentType := JSON_CONTENT_TYPE;
  Result := StatusCode;
end;

function StripQuery(const Url: RawUtf8): RawUtf8;
var
  QueryPos: SizeInt;
begin
  QueryPos := Pos('?', string(Url));
  if QueryPos > 0 then
    Result := Copy(Url, 1, QueryPos - 1)
  else
    Result := Url;
end;

function TryParseCardIdFromUrl(const Url: RawUtf8; out Id: Int64): Boolean;
const
  Prefix = '/api/cards/';
var
  CleanUrl, Tail: string;
begin
  Result := False;
  Id := 0;
  CleanUrl := string(StripQuery(Url));
  if Copy(CleanUrl, 1, Length(Prefix)) <> Prefix then
    Exit;
  Tail := Copy(CleanUrl, Length(Prefix) + 1, MaxInt);
  if Tail = '' then
    Exit;
  Result := TryStrToInt64(Tail, Id) and (Id > 0);
end;

{ TBoardStore }

constructor TBoardStore.Create;
begin
  inherited Create;
  FLock.Init;
  FNextId := 1;
end;

destructor TBoardStore.Destroy;
begin
  FLock.Done;
  inherited Destroy;
end;

procedure TBoardStore.SeedDefaults;
var
  Dummy: TBoardCard;
  Err: RawUtf8;
begin
  FLock.Lock;
  try
    FItems := nil;
    FNextId := 1;
  finally
    FLock.UnLock;
  end;
  Add('Try nik run on this repo', 'cli', 'done', Dummy, Err);
  Add('Serve embedded SPA from mORMot 2', 'http', 'doing', Dummy, Err);
  Add('Move cards across columns', 'ui', 'todo', Dummy, Err);
  Add('Run nik test to verify loopback API', 'test', 'todo', Dummy, Err);
end;

function TBoardStore.Count: Integer;
begin
  FLock.Lock;
  try
    Result := Length(FItems);
  finally
    FLock.UnLock;
  end;
end;

function TBoardStore.ListAll: TBoardCardArray;
var
  I: Integer;
begin
  Result := nil;
  FLock.Lock;
  try
    SetLength(Result, Length(FItems));
    for I := 0 to High(FItems) do
      Result[I] := FItems[I];
  finally
    FLock.UnLock;
  end;
end;

function TBoardStore.Add(const Title, Tag, Column: RawUtf8;
  out Created: TBoardCard; out ErrorMsg: RawUtf8): Boolean;
var
  CleanTitle, CleanTag, CleanColumn: RawUtf8;
  Idx: Integer;
begin
  Created := Default(TBoardCard);
  ErrorMsg := '';
  CleanTitle := RawUtf8(Trim(string(Title)));
  CleanTag := RawUtf8(Trim(string(Tag)));
  CleanColumn := RawUtf8(LowerCase(Trim(string(Column))));
  if CleanColumn = '' then
    CleanColumn := 'todo';

  if CleanTitle = '' then
  begin
    ErrorMsg := 'title must not be empty';
    Exit(False);
  end;
  if not IsValidColumn(CleanColumn) then
  begin
    ErrorMsg := 'column must be todo, doing, or done';
    Exit(False);
  end;

  FLock.Lock;
  try
    Created.Id := FNextId;
    Inc(FNextId);
    Created.Title := CleanTitle;
    Created.Tag := CleanTag;
    Created.Column := CleanColumn;
    Idx := Length(FItems);
    SetLength(FItems, Idx + 1);
    FItems[Idx] := Created;
    Result := True;
  finally
    FLock.UnLock;
  end;
end;

function TBoardStore.Update(Id: Int64; const Input: TBoardCardInput;
  out Updated: TBoardCard; out ErrorMsg: RawUtf8): Integer;
var
  I: Integer;
  CleanTitle, CleanTag, CleanColumn: RawUtf8;
begin
  Updated := Default(TBoardCard);
  ErrorMsg := '';
  CleanTitle := RawUtf8(Trim(string(Input.Title)));
  CleanTag := RawUtf8(Trim(string(Input.Tag)));
  CleanColumn := RawUtf8(LowerCase(Trim(string(Input.Column))));

  if (CleanColumn <> '') and (not IsValidColumn(CleanColumn)) then
  begin
    ErrorMsg := 'column must be todo, doing, or done';
    Exit(HTTP_BADREQUEST);
  end;

  FLock.Lock;
  try
    for I := 0 to High(FItems) do
      if FItems[I].Id = Id then
      begin
        if CleanTitle <> '' then
          FItems[I].Title := CleanTitle;
        if CleanTag <> '' then
          FItems[I].Tag := CleanTag;
        if CleanColumn <> '' then
          FItems[I].Column := CleanColumn;
        Updated := FItems[I];
        Exit(HTTP_SUCCESS);
      end;
  finally
    FLock.UnLock;
  end;

  ErrorMsg := 'card not found';
  Result := HTTP_NOTFOUND;
end;

function TBoardStore.Delete(Id: Int64): Boolean;
var
  I, J: Integer;
begin
  Result := False;
  FLock.Lock;
  try
    for I := 0 to High(FItems) do
      if FItems[I].Id = Id then
      begin
        for J := I to High(FItems) - 1 do
          FItems[J] := FItems[J + 1];
        SetLength(FItems, Length(FItems) - 1);
        Exit(True);
      end;
  finally
    FLock.UnLock;
  end;
end;

{ TBoardWebServer }

constructor TBoardWebServer.Create(const Port: RawUtf8; SeedSamples: Boolean);
begin
  inherited Create;
  FPort := Port;
  FStore := TBoardStore.Create;
  if SeedSamples then
    FStore.SeedDefaults;
  FHttp := THttpAsyncServer.Create(
    FPort,
    nil,
    nil,
    'mormot-miniwebapp',
    2,
    30000,
    [hsoNoXPoweredHeader]
  );
  FHttp.OnRequest := @DoOnRequest;
  FHttp.WaitStarted;
end;

destructor TBoardWebServer.Destroy;
begin
  FreeAndNil(FHttp);
  FreeAndNil(FStore);
  inherited Destroy;
end;

function TBoardWebServer.HandleCardsCollection(Ctxt: THttpServerRequestAbstract): Cardinal;
var
  Cards: TBoardCardArray;
  Input: TBoardCardInput;
  Created: TBoardCard;
  Err: RawUtf8;
begin
  if IsGet(Ctxt.Method) then
  begin
    Cards := FStore.ListAll;
    Exit(Ctxt.SetOutJson(DynArraySaveJson(Cards, TypeInfo(TBoardCardArray))));
  end;

  if IsPost(Ctxt.Method) then
  begin
    Input := Default(TBoardCardInput);
    if not RecordLoadJson(Input, Ctxt.InContent, TypeInfo(TBoardCardInput)) then
      Exit(SetJsonResponse(Ctxt, HTTP_BADREQUEST, '{"error":"invalid JSON payload"}'));
    if not FStore.Add(Input.Title, Input.Tag, Input.Column, Created, Err) then
      Exit(SetJsonResponse(Ctxt, HTTP_BADREQUEST, JsonEncode(['error', Err])));
    Exit(SetJsonResponse(Ctxt, HTTP_CREATED,
      RecordSaveJson(Created, TypeInfo(TBoardCard))));
  end;

  Result := SetJsonResponse(Ctxt, HTTP_NOTALLOWED, '{"error":"method not allowed"}');
end;

function TBoardWebServer.HandleCardItem(Ctxt: THttpServerRequestAbstract;
  Id: Int64): Cardinal;
var
  Input: TBoardCardInput;
  Updated: TBoardCard;
  Err: RawUtf8;
  HttpStatus: Integer;
begin
  if IsPut(Ctxt.Method) or (Ctxt.Method = 'PATCH') then
  begin
    Input := Default(TBoardCardInput);
    if not RecordLoadJson(Input, Ctxt.InContent, TypeInfo(TBoardCardInput)) then
      Exit(SetJsonResponse(Ctxt, HTTP_BADREQUEST, '{"error":"invalid JSON payload"}'));
    HttpStatus := FStore.Update(Id, Input, Updated, Err);
    if HttpStatus <> HTTP_SUCCESS then
      Exit(SetJsonResponse(Ctxt, Cardinal(HttpStatus), JsonEncode(['error', Err])));
    Exit(Ctxt.SetOutJson(RecordSaveJson(Updated, TypeInfo(TBoardCard))));
  end;

  if IsDelete(Ctxt.Method) then
  begin
    if not FStore.Delete(Id) then
      Exit(SetJsonResponse(Ctxt, HTTP_NOTFOUND, '{"error":"card not found"}'));
    Exit(Ctxt.SetOutJson(JsonEncode(['deleted', True, 'id', Id])));
  end;

  Result := SetJsonResponse(Ctxt, HTTP_NOTALLOWED, '{"error":"method not allowed"}');
end;

function TBoardWebServer.DoOnRequest(Ctxt: THttpServerRequestAbstract): Cardinal;
var
  Path: RawUtf8;
  CardId: Int64;
  Cards: TBoardCardArray;
begin
  if Ctxt.Method = '' then
    Exit(SetJsonResponse(Ctxt, HTTP_BADREQUEST, '{"error":"missing HTTP method"}'));

  Path := StripQuery(Ctxt.Url);

  if (Path = '/') and IsGet(Ctxt.Method) then
  begin
    Ctxt.OutContent := GetIndexHtml;
    Ctxt.OutContentType := HTML_CONTENT_TYPE;
    Exit(HTTP_SUCCESS);
  end;

  if (Path = '/api/info') and IsGet(Ctxt.Method) then
    Exit(Ctxt.SetOutJson(JsonEncode([
      'service', ProjectName,
      'version', ProjectVersion,
      'target', BuildTarget,
      'fpc', BuildFpcVersion,
      'profile', BuildProfile,
      'cardCount', FStore.Count
    ])));

  if Path = '/api/cards' then
    Exit(HandleCardsCollection(Ctxt));

  if (Path = '/api/reset') and IsPost(Ctxt.Method) then
  begin
    FStore.SeedDefaults;
    Cards := FStore.ListAll;
    Exit(Ctxt.SetOutJson(DynArraySaveJson(Cards, TypeInfo(TBoardCardArray))));
  end;

  if TryParseCardIdFromUrl(Ctxt.Url, CardId) then
    Exit(HandleCardItem(Ctxt, CardId));

  Result := SetJsonResponse(Ctxt, HTTP_NOTFOUND, '{"error":"not found"}');
end;

initialization
  Rtti.RegisterFromText(TypeInfo(TBoardCard),
    'id:Int64 title:RawUtf8 tag:RawUtf8 column:RawUtf8');
  Rtti.RegisterFromText(TypeInfo(TBoardCardInput),
    'title:RawUtf8 tag:RawUtf8 column:RawUtf8');

end.
