unit Greeter.Test;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, fpcunit, testregistry, Greeter;

type
  TGreeterTests = class(TTestCase)
  published
    procedure UsesGivenName;
    procedure TrimsName;
    procedure BlankNameFallsBackToWorld;
    procedure RenderListsAllFields;
  end;

implementation

procedure TGreeterTests.UsesGivenName;
begin
  AssertEquals('Nikrun', TBuildBanner.CreateFor('Nikrun').Subject);
end;

procedure TGreeterTests.TrimsName;
begin
  AssertEquals('Nikrun', TBuildBanner.CreateFor('  Nikrun  ').Subject);
end;

procedure TGreeterTests.BlankNameFallsBackToWorld;
begin
  AssertEquals('World', TBuildBanner.CreateFor('   ').Subject);
end;

procedure TGreeterTests.RenderListsAllFields;
var
  Banner: TBuildBanner;
begin
  Banner := Default(TBuildBanner);
  Banner.Subject := 'Nikrun';
  Banner.TargetCpu := 'x86_64';
  Banner.TargetOs := 'linux';
  Banner.HostFamily := 'unix';
  Banner.FpcVersion := '3.2.2';
  Banner.BuildProfile := 'debug';
  AssertEquals(
    'Hello, Nikrun! Greetings from Nikrun.' + LineEnding +
    '  Target  : x86_64-linux (unix)' + LineEnding +
    '  Compiler: Free Pascal 3.2.2' + LineEnding +
    '  Profile : debug',
    Banner.Render);
end;

initialization
  RegisterTest(TGreeterTests);

end.
