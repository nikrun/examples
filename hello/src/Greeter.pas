unit Greeter;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

type
  TBuildBanner = record
    Subject: string;
    TargetCpu: string;
    TargetOs: string;
    HostFamily: string;
    FpcVersion: string;
    BuildProfile: string;
    { Creates a build banner with target, compiler, and profile metadata.
      - Falls back to `'World'` when `Name` is blank.
      - Reflects the active `nik.yaml` **profile** (`debug` or `release`). }
    class function CreateFor(const Name: string): TBuildBanner; static;
    { Formats the banner as a multi-line greeting ready for `WriteLn`.
      Includes **target**, **compiler**, and active **profile**. }
    function Render: string;
  end;

implementation

uses
  SysUtils;

class function TBuildBanner.CreateFor(const Name: string): TBuildBanner;
begin
  Result := Default(TBuildBanner);
  if Trim(Name) <> '' then
    Result.Subject := Trim(Name)
  else
    Result.Subject := 'World';

  Result.TargetCpu := LowerCase({$I %FPCTARGETCPU%});
  Result.TargetOs := LowerCase({$I %FPCTARGETOS%});
  Result.FpcVersion := {$I %FPCVERSION%};

  {$IFDEF HOST_FAMILY_WINDOWS}
  Result.HostFamily := 'windows';
  {$ELSE}
    {$IFDEF HOST_FAMILY_UNIX}
    Result.HostFamily := 'unix';
    {$ELSE}
    Result.HostFamily := 'other';
    {$ENDIF}
  {$ENDIF}

  {$IFDEF RELEASE}
  Result.BuildProfile := 'release';
  {$ELSE}
  Result.BuildProfile := 'debug';
  {$ENDIF}
end;

function TBuildBanner.Render: string;
begin
  Result :=
    Format('Hello, %s! Greetings from Nikrun.', [Subject]) + LineEnding +
    Format('  Target  : %s-%s (%s)', [TargetCpu, TargetOs, HostFamily]) + LineEnding +
    Format('  Compiler: Free Pascal %s', [FpcVersion]) + LineEnding +
    Format('  Profile : %s', [BuildProfile]);
end;

end.
