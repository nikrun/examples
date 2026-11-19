program github_example;

{$mode objfpc}{$H+}

uses
  SysUtils, greeter;

var
  Subject: string;
  Banner: TBuildBanner;
begin
  if ParamCount >= 1 then
    Subject := ParamStr(1)
  else
    Subject := 'World';

  Banner := TBuildBanner.CreateFor(Subject);
  WriteLn(Banner.Render);
end.
