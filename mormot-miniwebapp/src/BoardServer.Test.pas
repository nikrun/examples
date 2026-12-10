unit BoardServer.Test;

{$mode objfpc}{$H+}

interface

uses
  SysUtils,
  fpcunit,
  testregistry,
  mormot.core.base,
  mormot.core.os,
  mormot.core.json,
  mormot.net.client,
  BoardServer;

type
  TBoardStoreTests = class(TTestCase)
  published
    procedure AddCardDefaultsToTodo;
    procedure RejectsInvalidColumnAndBlankTitle;
    procedure UpdateMovesColumn;
    procedure DeleteAndReset;
  end;

  TBoardWebServerTests = class(TTestCase)
  published
    procedure ServesEmbeddedHtmlAndInfo;
    procedure FullBoardLifecycleOverHttp;
  end;

implementation

const
  TestWebPort = '18083';

{ TBoardStoreTests }

procedure TBoardStoreTests.AddCardDefaultsToTodo;
var
  Store: TBoardStore;
  Created: TBoardCard;
  Err: RawUtf8;
begin
  Store := TBoardStore.Create;
  try
    AssertTrue(Store.Add('  Ship release  ', 'ops', '', Created, Err));
    AssertEquals('', string(Err));
    AssertEquals('Ship release', string(Created.Title));
    AssertEquals('ops', string(Created.Tag));
    AssertEquals('todo', string(Created.Column));
  finally
    Store.Free;
  end;
end;

procedure TBoardStoreTests.RejectsInvalidColumnAndBlankTitle;
var
  Store: TBoardStore;
  Created: TBoardCard;
  Err: RawUtf8;
begin
  Store := TBoardStore.Create;
  try
    AssertFalse(Store.Add('   ', 'tag', 'todo', Created, Err));
    AssertTrue(Err <> '');
    AssertFalse(Store.Add('Valid title', 'tag', 'backlog', Created, Err));
    AssertTrue(Err <> '');
    AssertEquals(0, Store.Count);
  finally
    Store.Free;
  end;
end;

procedure TBoardStoreTests.UpdateMovesColumn;
var
  Store: TBoardStore;
  Created, Updated: TBoardCard;
  Input: TBoardCardInput;
  Err: RawUtf8;
begin
  Store := TBoardStore.Create;
  try
    AssertTrue(Store.Add('Build Kanban', 'ui', 'todo', Created, Err));
    Input := Default(TBoardCardInput);
    Input.Column := 'done';
    AssertEquals(HTTP_SUCCESS, Store.Update(Created.Id, Input, Updated, Err));
    AssertEquals('Build Kanban', string(Updated.Title));
    AssertEquals('done', string(Updated.Column));

    Input.Column := 'unknown';
    AssertEquals(HTTP_BADREQUEST, Store.Update(Created.Id, Input, Updated, Err));
    Input.Column := 'doing';
    AssertEquals(HTTP_NOTFOUND, Store.Update(999, Input, Updated, Err));
  finally
    Store.Free;
  end;
end;

procedure TBoardStoreTests.DeleteAndReset;
var
  Store: TBoardStore;
  Created: TBoardCard;
  Err: RawUtf8;
begin
  Store := TBoardStore.Create;
  try
    AssertTrue(Store.Add('Temp card', 'tmp', 'todo', Created, Err));
    AssertTrue(Store.Delete(Created.Id));
    AssertFalse(Store.Delete(Created.Id));
    AssertEquals(0, Store.Count);

    Store.SeedDefaults;
    AssertEquals(4, Store.Count);
  finally
    Store.Free;
  end;
end;

{ TBoardWebServerTests }

procedure TBoardWebServerTests.ServesEmbeddedHtmlAndInfo;
var
  Server: TBoardWebServer;
  Client: THttpClientSocket;
  HttpStatus: Integer;
begin
  Server := TBoardWebServer.Create(TestWebPort, True);
  try
    Client := THttpClientSocket.Open('127.0.0.1', TestWebPort);
    try
      HttpStatus := Client.Get('/');
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('<title>Nikrun Kanban', string(Client.Content)) > 0);
      AssertTrue(Pos('/api/cards', string(Client.Content)) > 0);

      HttpStatus := Client.Get('/api/info');
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('"service":"mormot-miniwebapp"', string(Client.Content)) > 0);
      AssertTrue(Pos('"cardCount":4', string(Client.Content)) > 0);
    finally
      Client.Free;
    end;
  finally
    Server.Free;
  end;
end;

procedure TBoardWebServerTests.FullBoardLifecycleOverHttp;
var
  Server: TBoardWebServer;
  Client: THttpClientSocket;
  HttpStatus: Integer;
  Card: TBoardCard;
  ItemUrl: RawUtf8;
begin
  Server := TBoardWebServer.Create(TestWebPort, True);
  try
    Client := THttpClientSocket.Open('127.0.0.1', TestWebPort);
    try
      HttpStatus := Client.Post('/api/cards',
        '{"title":"Verify web app","tag":"qa","column":"todo"}',
        JSON_CONTENT_TYPE);
      AssertEquals(HTTP_CREATED, HttpStatus);
      Card := Default(TBoardCard);
      AssertTrue(RecordLoadJson(Card, Client.Content, TypeInfo(TBoardCard)));
      AssertEquals('Verify web app', string(Card.Title));

      HttpStatus := Client.Get('/api/cards');
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('Verify web app', string(Client.Content)) > 0);

      ItemUrl := '/api/cards/' + IntToStr(Card.Id);
      HttpStatus := Client.Put(ItemUrl, '{"column":"done"}', JSON_CONTENT_TYPE);
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('"column":"done"', string(Client.Content)) > 0);

      HttpStatus := Client.Delete(ItemUrl);
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('"deleted":true', string(Client.Content)) > 0);

      HttpStatus := Client.Post('/api/reset', '', JSON_CONTENT_TYPE);
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertEquals(4, Server.Store.Count);
    finally
      Client.Free;
    end;
  finally
    Server.Free;
  end;
end;

initialization
  RegisterTest(TBoardStoreTests);
  RegisterTest(TBoardWebServerTests);

end.
