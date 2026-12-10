unit NotesServer;

{$mode objfpc}{$H+}

interface

uses
  SysUtils,
  nikmanifest,
  mormot.core.base,
  mormot.core.os,
  mormot.core.datetime,
  mormot.core.rtti,
  mormot.core.text,
  mormot.core.json,
  mormot.net.http,
  mormot.net.server,
  mormot.net.async;

type
  TNoteItem = packed record
    Id: Int64;
    Title: RawUtf8;
    Body: RawUtf8;
    CreatedAt: RawUtf8;
  end;

  TNoteItemArray = array of TNoteItem;

  TNoteInput = packed record
    Title: RawUtf8;
    Body: RawUtf8;
  end;

  { Thread-safe in-memory store for notes. }
  TNoteStore = class
  private
    FLock: TSynLocker;
    FNextId: Int64;
    FItems: TNoteItemArray;
  public
    constructor Create;
    destructor Destroy; override;
    procedure SeedDefaults;
    function Count: Integer;
    function ListAll: TNoteItemArray;
    function TryGet(Id: Int64; out Note: TNoteItem): Boolean;
    function Add(const Title, Body: RawUtf8; out Created: TNoteItem;
      out ErrorMsg: RawUtf8): Boolean;
    function Delete(Id: Int64): Boolean;
  end;

  { Lean HTTP and JSON API server powered by mORMot 2 THttpAsyncServer. }
  TNotesHttpServer = class
  private
    FStore: TNoteStore;
    FHttp: THttpAsyncServer;
    FPort: RawUtf8;
    function DoOnRequest(Ctxt: THttpServerRequestAbstract): Cardinal;
    function HandleHealth(Ctxt: THttpServerRequestAbstract): Cardinal;
    function HandleIndex(Ctxt: THttpServerRequestAbstract): Cardinal;
    function HandleNotesCollection(Ctxt: THttpServerRequestAbstract): Cardinal;
    function HandleNoteItem(Ctxt: THttpServerRequestAbstract; Id: Int64): Cardinal;
  public
    constructor Create(const Port: RawUtf8; SeedSamples: Boolean = True);
    destructor Destroy; override;
    property Port: RawUtf8 read FPort;
    property Store: TNoteStore read FStore;
  end;

implementation

function SetJsonResponse(Ctxt: THttpServerRequestAbstract;
  StatusCode: Cardinal; const JsonBody: RawUtf8): Cardinal;
begin
  Ctxt.OutContent := JsonBody;
  Ctxt.OutContentType := JSON_CONTENT_TYPE;
  Result := StatusCode;
end;

function TryParseNoteIdFromUrl(const Url: RawUtf8; out Id: Int64): Boolean;
const
  Prefix = '/api/notes/';
var
  Tail: string;
  QueryPos: SizeInt;
begin
  Result := False;
  Id := 0;
  if Copy(Url, 1, Length(Prefix)) <> Prefix then
    Exit;
  Tail := string(Copy(Url, Length(Prefix) + 1, MaxInt));
  QueryPos := Pos('?', Tail);
  if QueryPos > 0 then
    Tail := Copy(Tail, 1, QueryPos - 1);
  if Tail = '' then
    Exit;
  Result := TryStrToInt64(Tail, Id) and (Id > 0);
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

{ TNoteStore }

constructor TNoteStore.Create;
begin
  inherited Create;
  FLock.Init;
  FNextId := 1;
end;

destructor TNoteStore.Destroy;
begin
  FLock.Done;
  inherited Destroy;
end;

procedure TNoteStore.SeedDefaults;
var
  Dummy: TNoteItem;
  Err: RawUtf8;
begin
  Add('Welcome to mORMot 2', 'Served directly from THttpAsyncServer in Pure Pascal.', Dummy, Err);
  Add('Try the JSON API', 'Use POST /api/notes to add another note.', Dummy, Err);
end;

function TNoteStore.Count: Integer;
begin
  FLock.Lock;
  try
    Result := Length(FItems);
  finally
    FLock.UnLock;
  end;
end;

function TNoteStore.ListAll: TNoteItemArray;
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

function TNoteStore.TryGet(Id: Int64; out Note: TNoteItem): Boolean;
var
  I: Integer;
begin
  Result := False;
  Note := Default(TNoteItem);
  FLock.Lock;
  try
    for I := 0 to High(FItems) do
      if FItems[I].Id = Id then
      begin
        Note := FItems[I];
        Exit(True);
      end;
  finally
    FLock.UnLock;
  end;
end;

function TNoteStore.Add(const Title, Body: RawUtf8; out Created: TNoteItem;
  out ErrorMsg: RawUtf8): Boolean;
var
  CleanTitle, CleanBody: RawUtf8;
  Idx: Integer;
begin
  Created := Default(TNoteItem);
  ErrorMsg := '';
  CleanTitle := RawUtf8(Trim(string(Title)));
  CleanBody := RawUtf8(Trim(string(Body)));
  if CleanTitle = '' then
  begin
    ErrorMsg := 'title must not be empty';
    Exit(False);
  end;

  FLock.Lock;
  try
    Created.Id := FNextId;
    Inc(FNextId);
    Created.Title := CleanTitle;
    Created.Body := CleanBody;
    Created.CreatedAt := NowUtcToString(True, 'T') + 'Z';
    Idx := Length(FItems);
    SetLength(FItems, Idx + 1);
    FItems[Idx] := Created;
    Result := True;
  finally
    FLock.UnLock;
  end;
end;

function TNoteStore.Delete(Id: Int64): Boolean;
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

{ TNotesHttpServer }

constructor TNotesHttpServer.Create(const Port: RawUtf8; SeedSamples: Boolean);
begin
  inherited Create;
  FPort := Port;
  FStore := TNoteStore.Create;
  if SeedSamples then
    FStore.SeedDefaults;
  FHttp := THttpAsyncServer.Create(
    FPort,
    nil,
    nil,
    'mormot-httpserver',
    2,
    30000,
    [hsoNoXPoweredHeader]
  );
  FHttp.OnRequest := @DoOnRequest;
  FHttp.WaitStarted;
end;

destructor TNotesHttpServer.Destroy;
begin
  FreeAndNil(FHttp);
  FreeAndNil(FStore);
  inherited Destroy;
end;

function TNotesHttpServer.HandleIndex(Ctxt: THttpServerRequestAbstract): Cardinal;
var
  Html: RawUtf8;
begin
  Html := FormatUtf8(
    '<!doctype html><html lang="en"><head><meta charset="utf-8">' +
    '<title>% - mORMot 2 HTTP Server</title>' +
    '<style>body{font-family:system-ui,sans-serif;max-width:740px;margin:2.5rem auto;padding:0 1rem;line-height:1.5}' +
    'code,pre{background:#f4f4f6;padding:.15rem .35rem;border-radius:4px}pre{padding:.9rem;overflow:auto}</style>' +
    '</head><body>' +
    '<h1>%</h1>' +
    '<p>Version <strong>%</strong> &middot; Target <code>%</code> &middot; Compiler <code>Free Pascal %</code> &middot; Profile <code>%</code></p>' +
    '<h2>Endpoints</h2>' +
    '<ul>' +
    '<li><code>GET /api/health</code> &mdash; server &amp; build status JSON</li>' +
    '<li><code>GET /api/notes</code> &mdash; list all notes (% stored)</li>' +
    '<li><code>GET /api/notes/&lt;id&gt;</code> &mdash; fetch a single note</li>' +
    '<li><code>POST /api/notes</code> &mdash; create a note (<code>{"title":"...","body":"..."}</code>)</li>' +
    '<li><code>DELETE /api/notes/&lt;id&gt;</code> &mdash; delete a note</li>' +
    '</ul>' +
    '<h2>Quick test with curl</h2>' +
    '<pre>curl http://localhost:%/api/notes'#10 +
    'curl -X POST http://localhost:%/api/notes -H "Content-Type: application/json" -d "{\"title\":\"Hello\",\"body\":\"From curl\"}"</pre>' +
    '</body></html>',
    [ProjectName, ProjectName, ProjectVersion, BuildTarget, BuildFpcVersion,
     BuildProfile, FStore.Count, FPort, FPort]
  );
  Ctxt.OutContent := Html;
  Ctxt.OutContentType := HTML_CONTENT_TYPE;
  Result := HTTP_SUCCESS;
end;

function TNotesHttpServer.HandleHealth(Ctxt: THttpServerRequestAbstract): Cardinal;
begin
  Result := Ctxt.SetOutJson(JsonEncode([
    'status', 'ok',
    'service', ProjectName,
    'version', ProjectVersion,
    'target', BuildTarget,
    'fpc', BuildFpcVersion,
    'profile', BuildProfile,
    'notesCount', FStore.Count
  ]));
end;

function TNotesHttpServer.HandleNotesCollection(Ctxt: THttpServerRequestAbstract): Cardinal;
var
  Items: TNoteItemArray;
  Input: TNoteInput;
  Created: TNoteItem;
  Err: RawUtf8;
begin
  if IsGet(Ctxt.Method) then
  begin
    Items := FStore.ListAll;
    Result := Ctxt.SetOutJson(DynArraySaveJson(Items, TypeInfo(TNoteItemArray)));
    Exit;
  end;

  if IsPost(Ctxt.Method) then
  begin
    Input := Default(TNoteInput);
    if not RecordLoadJson(Input, Ctxt.InContent, TypeInfo(TNoteInput)) then
      Exit(SetJsonResponse(Ctxt, HTTP_BADREQUEST, '{"error":"invalid JSON payload"}'));
    if not FStore.Add(Input.Title, Input.Body, Created, Err) then
      Exit(SetJsonResponse(Ctxt, HTTP_BADREQUEST, JsonEncode(['error', Err])));
    Exit(SetJsonResponse(Ctxt, HTTP_CREATED,
      RecordSaveJson(Created, TypeInfo(TNoteItem))));
  end;

  Result := SetJsonResponse(Ctxt, HTTP_NOTALLOWED, '{"error":"method not allowed"}');
end;

function TNotesHttpServer.HandleNoteItem(Ctxt: THttpServerRequestAbstract;
  Id: Int64): Cardinal;
var
  Note: TNoteItem;
begin
  if IsGet(Ctxt.Method) then
  begin
    if not FStore.TryGet(Id, Note) then
      Exit(SetJsonResponse(Ctxt, HTTP_NOTFOUND, '{"error":"note not found"}'));
    Exit(Ctxt.SetOutJson(RecordSaveJson(Note, TypeInfo(TNoteItem))));
  end;

  if IsDelete(Ctxt.Method) then
  begin
    if not FStore.Delete(Id) then
      Exit(SetJsonResponse(Ctxt, HTTP_NOTFOUND, '{"error":"note not found"}'));
    Exit(Ctxt.SetOutJson('{"deleted":true,"id":%}', [Id]));
  end;

  Result := SetJsonResponse(Ctxt, HTTP_NOTALLOWED, '{"error":"method not allowed"}');
end;

function TNotesHttpServer.DoOnRequest(Ctxt: THttpServerRequestAbstract): Cardinal;
var
  Path: RawUtf8;
  NoteId: Int64;
begin
  if Ctxt.Method = '' then
    Exit(SetJsonResponse(Ctxt, HTTP_BADREQUEST, '{"error":"missing HTTP method"}'));

  Path := StripQuery(Ctxt.Url);

  if (Path = '/') and IsGet(Ctxt.Method) then
    Exit(HandleIndex(Ctxt));

  if (Path = '/api/health') and IsGet(Ctxt.Method) then
    Exit(HandleHealth(Ctxt));

  if Path = '/api/notes' then
    Exit(HandleNotesCollection(Ctxt));

  if TryParseNoteIdFromUrl(Ctxt.Url, NoteId) then
    Exit(HandleNoteItem(Ctxt, NoteId));

  Result := SetJsonResponse(Ctxt, HTTP_NOTFOUND, '{"error":"not found"}');
end;

initialization
  Rtti.RegisterFromText(TypeInfo(TNoteItem),
    'id:Int64 title:RawUtf8 body:RawUtf8 createdAt:RawUtf8');
  Rtti.RegisterFromText(TypeInfo(TNoteInput),
    'title:RawUtf8 body:RawUtf8');

end.
