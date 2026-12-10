unit NotesServer.Test;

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
  NotesServer;

type
  TNoteStoreTests = class(TTestCase)
  published
    procedure AddAndGetNote;
    procedure RejectsBlankTitle;
    procedure DeleteExistingAndMissingNote;
    procedure ListAllReturnsAllNotes;
  end;

  TNotesHttpServerTests = class(TTestCase)
  published
    procedure ServesIndexAndHealth;
    procedure FullNotesCrudCycleOverHttp;
    procedure RejectsBlankTitleWithBadRequest;
  end;

implementation

const
  TestHttpPort = '18081';

{ TNoteStoreTests }

procedure TNoteStoreTests.AddAndGetNote;
var
  Store: TNoteStore;
  Created, Loaded: TNoteItem;
  Err: RawUtf8;
begin
  Store := TNoteStore.Create;
  try
    AssertTrue(Store.Add('  First Note  ', '  Some details  ', Created, Err));
    AssertEquals('', string(Err));
    AssertEquals(Int64(1), Created.Id);
    AssertEquals('First Note', string(Created.Title));
    AssertEquals('Some details', string(Created.Body));
    AssertTrue(Created.CreatedAt <> '');

    AssertTrue(Store.TryGet(Created.Id, Loaded));
    AssertEquals(Created.Title, Loaded.Title);
    AssertEquals(Created.Body, Loaded.Body);
  finally
    Store.Free;
  end;
end;

procedure TNoteStoreTests.RejectsBlankTitle;
var
  Store: TNoteStore;
  Created: TNoteItem;
  Err: RawUtf8;
begin
  Store := TNoteStore.Create;
  try
    AssertFalse(Store.Add('   ', 'Body only', Created, Err));
    AssertTrue(Err <> '');
    AssertEquals(0, Store.Count);
  finally
    Store.Free;
  end;
end;

procedure TNoteStoreTests.DeleteExistingAndMissingNote;
var
  Store: TNoteStore;
  Created: TNoteItem;
  Err: RawUtf8;
begin
  Store := TNoteStore.Create;
  try
    AssertTrue(Store.Add('Temporary', 'Will be deleted', Created, Err));
    AssertTrue(Store.Delete(Created.Id));
    AssertFalse(Store.Delete(Created.Id));
    AssertEquals(0, Store.Count);
  finally
    Store.Free;
  end;
end;

procedure TNoteStoreTests.ListAllReturnsAllNotes;
var
  Store: TNoteStore;
  Created: TNoteItem;
  Err: RawUtf8;
  Items: TNoteItemArray;
begin
  Store := TNoteStore.Create;
  try
    AssertTrue(Store.Add('One', '1', Created, Err));
    AssertTrue(Store.Add('Two', '2', Created, Err));
    Items := Store.ListAll;
    AssertEquals(2, Length(Items));
    AssertEquals('One', string(Items[0].Title));
    AssertEquals('Two', string(Items[1].Title));
  finally
    Store.Free;
  end;
end;

{ TNotesHttpServerTests }

procedure TNotesHttpServerTests.ServesIndexAndHealth;
var
  Server: TNotesHttpServer;
  Client: THttpClientSocket;
  HttpStatus: Integer;
begin
  Server := TNotesHttpServer.Create(TestHttpPort, True);
  try
    Client := THttpClientSocket.Open('127.0.0.1', TestHttpPort);
    try
      HttpStatus := Client.Get('/');
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('mormot-httpserver', string(Client.Content)) > 0);

      HttpStatus := Client.Get('/api/health');
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('"status":"ok"', string(Client.Content)) > 0);
      AssertTrue(Pos('"notesCount":2', string(Client.Content)) > 0);
    finally
      Client.Free;
    end;
  finally
    Server.Free;
  end;
end;

procedure TNotesHttpServerTests.FullNotesCrudCycleOverHttp;
var
  Server: TNotesHttpServer;
  Client: THttpClientSocket;
  HttpStatus: Integer;
  Created: TNoteItem;
  ItemUrl: RawUtf8;
begin
  Server := TNotesHttpServer.Create(TestHttpPort, True);
  try
    Client := THttpClientSocket.Open('127.0.0.1', TestHttpPort);
    try
      HttpStatus := Client.Get('/api/notes');
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('Welcome to mORMot 2', string(Client.Content)) > 0);

      HttpStatus := Client.Post('/api/notes',
        '{"title":"Loopback test","body":"Created via THttpClientSocket"}',
        JSON_CONTENT_TYPE);
      AssertEquals(HTTP_CREATED, HttpStatus);
      Created := Default(TNoteItem);
      AssertTrue(RecordLoadJson(Created, Client.Content, TypeInfo(TNoteItem)));
      AssertEquals('Loopback test', string(Created.Title));

      ItemUrl := '/api/notes/' + IntToStr(Created.Id);
      HttpStatus := Client.Get(ItemUrl);
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('Created via THttpClientSocket', string(Client.Content)) > 0);

      HttpStatus := Client.Delete(ItemUrl);
      AssertEquals(HTTP_SUCCESS, HttpStatus);
      AssertTrue(Pos('"deleted":true', string(Client.Content)) > 0);

      HttpStatus := Client.Get(ItemUrl);
      AssertEquals(HTTP_NOTFOUND, HttpStatus);
    finally
      Client.Free;
    end;
  finally
    Server.Free;
  end;
end;

procedure TNotesHttpServerTests.RejectsBlankTitleWithBadRequest;
var
  Server: TNotesHttpServer;
  Client: THttpClientSocket;
  HttpStatus: Integer;
begin
  Server := TNotesHttpServer.Create(TestHttpPort, False);
  try
    Client := THttpClientSocket.Open('127.0.0.1', TestHttpPort);
    try
      HttpStatus := Client.Post('/api/notes', '{"title":"   ","body":"ignored"}',
        JSON_CONTENT_TYPE);
      AssertEquals(HTTP_BADREQUEST, HttpStatus);
      AssertTrue(Pos('"error":', string(Client.Content)) > 0);
    finally
      Client.Free;
    end;
  finally
    Server.Free;
  end;
end;

initialization
  RegisterTest(TNoteStoreTests);
  RegisterTest(TNotesHttpServerTests);

end.
