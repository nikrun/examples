program roman;

{$mode objfpc}{$H+}

uses
  SysUtils, DateUtils, RomanNumerals;

const
  Usage =
    'Usage: roman <number|numeral>... | --year | --help' + LineEnding +
    '  roman 1983     -> MCMLXXXIII' + LineEnding +
    '  roman XLII     -> 42' + LineEnding +
    '  roman --year   -> current year as numeral';

{ Converts one argument; returns False and sets Output to an error message on failure. }
function Convert(const Arg: string; out Output: string): Boolean;
var
  Number: Integer;
begin
  Result := True;
  if TryStrToInt(Arg, Number) then
  begin
    if (Number < MinValue) or (Number > MaxValue) then
    begin
      Output := Format('%s: out of range (%d..%d)', [Arg, MinValue, MaxValue]);
      Exit(False);
    end;
    Output := ToRoman(Number);
  end
  else if TryFromRoman(Arg, Number) then
    Output := IntToStr(Number)
  else
  begin
    Output := Format('%s: not a valid number or Roman numeral', [Arg]);
    Result := False;
  end;
end;

var
  I: Integer;
  Text: string;
begin
  if (ParamCount = 0) or (ParamStr(1) = '--help') or (ParamStr(1) = '-h') then
  begin
    WriteLn(Usage);
    if ParamCount = 0 then
      Halt(1);
    Halt(0);
  end;

  ExitCode := 0;
  for I := 1 to ParamCount do
  begin
    if ParamStr(I) = '--year' then
      Text := ToRoman(YearOf(Date))
    else if not Convert(ParamStr(I), Text) then
    begin
      WriteLn(StdErr, Text);
      ExitCode := 1;
      Continue;
    end;
    WriteLn(Text);
  end;
end.
