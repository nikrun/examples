unit RomanNumerals;

{$mode objfpc}{$H+}

interface

const
  MinValue = 1;
  MaxValue = 3999;

{ Returns the Roman numeral for Value (1..3999). Raises ERangeError otherwise. }
function ToRoman(Value: Integer): string;

{ Parses a Roman numeral (case-insensitive, canonical form only, e.g. IIII is rejected). }
function TryFromRoman(const Text: string; out Value: Integer): Boolean;

implementation

uses
  SysUtils;

const
  Values: array[0..12] of Integer = (1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1);
  Symbols: array[0..12] of string = ('M', 'CM', 'D', 'CD', 'C', 'XC', 'L', 'XL', 'X', 'IX', 'V', 'IV', 'I');

function ToRoman(Value: Integer): string;
var
  I: Integer;
begin
  if (Value < MinValue) or (Value > MaxValue) then
    raise ERangeError.CreateFmt('%d is outside %d..%d', [Value, MinValue, MaxValue]);
  Result := '';
  for I := Low(Values) to High(Values) do
    while Value >= Values[I] do
    begin
      Result := Result + Symbols[I];
      Dec(Value, Values[I]);
    end;
end;

function TryFromRoman(const Text: string; out Value: Integer): Boolean;
var
  Upper: string;
  I, Pos: Integer;
begin
  Value := 0;
  Upper := UpperCase(Trim(Text));
  if Upper = '' then
    Exit(False);
  Pos := 1;
  for I := Low(Values) to High(Values) do
    while Copy(Upper, Pos, Length(Symbols[I])) = Symbols[I] do
    begin
      Inc(Value, Values[I]);
      Inc(Pos, Length(Symbols[I]));
      if Value > MaxValue then
        Exit(False);
    end;
  { Greedy parsing consumes everything only for canonical numerals. }
  Result := (Pos > Length(Upper)) and (ToRoman(Value) = Upper);
  if not Result then
    Value := 0;
end;

end.
