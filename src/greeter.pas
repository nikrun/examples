unit greeter;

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
    class function CreateFor(const ASubject: string): TBuildBanner; static;
    function Render: string;
  end;

implementation

uses
  SysUtils;

class function TBuildBanner.CreateFor(const ASubject: string): TBuildBanner;
begin
  Result := Default(TBuildBanner);
  if Trim(ASubject) <> '' then
    Result.Subject := Trim(ASubject)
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
