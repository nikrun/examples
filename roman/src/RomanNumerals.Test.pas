unit RomanNumerals.Test;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, fpcunit, testregistry, RomanNumerals;

type
  TToRomanTests = class(TTestCase)
  published
    procedure KnownValues;
    procedure SubtractiveForms;
    procedure Boundaries;
    procedure ZeroIsRejected;
    procedure TooLargeIsRejected;
  end;

  TFromRomanTests = class(TTestCase)
  published
    procedure KnownValues;
    procedure IsCaseInsensitive;
    procedure NonCanonicalIsRejected;
    procedure GarbageIsRejected;
    procedure EmptyIsRejected;
    procedure RoundTripsEveryValue;
  end;

implementation

procedure CheckPair(Test: TTestCase; Value: Integer; const Numeral: string);
var
  Parsed: Integer;
begin
  Test.AssertEquals(Numeral, ToRoman(Value));
  Test.AssertTrue(Numeral + ' parses', TryFromRoman(Numeral, Parsed));
  Test.AssertEquals(Value, Parsed);
end;

procedure TToRomanTests.KnownValues;
begin
  CheckPair(Self, 1, 'I');
  CheckPair(Self, 3, 'III');
  CheckPair(Self, 8, 'VIII');
  CheckPair(Self, 42, 'XLII');
  CheckPair(Self, 1983, 'MCMLXXXIII');
  CheckPair(Self, 2026, 'MMXXVI');
end;

procedure TToRomanTests.SubtractiveForms;
begin
  CheckPair(Self, 4, 'IV');
  CheckPair(Self, 9, 'IX');
  CheckPair(Self, 40, 'XL');
  CheckPair(Self, 90, 'XC');
  CheckPair(Self, 400, 'CD');
  CheckPair(Self, 900, 'CM');
end;

procedure TToRomanTests.Boundaries;
begin
  CheckPair(Self, MinValue, 'I');
  CheckPair(Self, MaxValue, 'MMMCMXCIX');
end;

procedure TToRomanTests.ZeroIsRejected;
begin
  try
    ToRoman(0);
    Fail('expected ERangeError');
  except
    on ERangeError do ;
  end;
end;

procedure TToRomanTests.TooLargeIsRejected;
begin
  try
    ToRoman(MaxValue + 1);
    Fail('expected ERangeError');
  except
    on ERangeError do ;
  end;
end;

procedure TFromRomanTests.KnownValues;
var
  Value: Integer;
begin
  AssertTrue(TryFromRoman('MCMXCIV', Value));
  AssertEquals(1994, Value);
end;

procedure TFromRomanTests.IsCaseInsensitive;
var
  Value: Integer;
begin
  AssertTrue(TryFromRoman('  mmxxvi ', Value));
  AssertEquals(2026, Value);
end;

procedure TFromRomanTests.NonCanonicalIsRejected;
var
  Value: Integer;
  Text: string;
begin
  for Text in ['IIII', 'VX', 'IC', 'IL', 'XM', 'VV', 'MMMM', 'IIV', 'CMC'] do
    AssertFalse(Text + ' must be rejected', TryFromRoman(Text, Value));
end;

procedure TFromRomanTests.GarbageIsRejected;
var
  Value: Integer;
begin
  AssertFalse(TryFromRoman('ABC', Value));
  AssertFalse(TryFromRoman('X1', Value));
  AssertEquals(0, Value);
end;

procedure TFromRomanTests.EmptyIsRejected;
var
  Value: Integer;
begin
  AssertFalse(TryFromRoman('', Value));
  AssertFalse(TryFromRoman('   ', Value));
end;

procedure TFromRomanTests.RoundTripsEveryValue;
var
  I, Parsed: Integer;
begin
  for I := MinValue to MaxValue do
  begin
    AssertTrue(IntToStr(I), TryFromRoman(ToRoman(I), Parsed));
    AssertEquals(I, Parsed);
  end;
end;

initialization
  RegisterTest(TToRomanTests);
  RegisterTest(TFromRomanTests);

end.
