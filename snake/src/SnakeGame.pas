unit SnakeGame;

{$mode objfpc}{$H+}

{ Pure game logic of Snake: no screen, no keyboard, no clock.
  The playing field is Columns x Rows cells, (0,0) is the top left corner. }

interface

type
  TDirection = (dUp, dRight, dDown, dLeft);

  TGameState = (gsPlaying, gsDead, gsWon);

  TCell = record
    X, Y: Integer;
  end;

  TCellArray = array of TCell;

  TGame = class
  private
    FColumns: Integer;
    FRows: Integer;
    FBody: TCellArray;   { index 0 is the head }
    FDirection: TDirection;
    FPending: TDirection;
    FFood: TCell;
    FScore: Integer;
    FState: TGameState;
    FSeed: Int64;
    function NextRandom(Limit: Integer): Integer;
    procedure PlaceFood;
    function IsSnake(Position: TCell): Boolean;
    function GetBody(Index: Integer): TCell;
    function GetLength: Integer;
  public
    constructor Create(ColumnCount, RowCount: Integer; Seed: Integer);
    { Replaces the current situation. Body[0] is the head. Used for tests and fixed levels. }
    procedure Setup(const Cells: array of TCell; Heading: TDirection; FoodCell: TCell);
    { Requests a direction for the next step. Turning back onto the neck is ignored. }
    procedure Turn(Heading: TDirection);
    { Advances the game by one cell. Does nothing unless the game is being played. }
    procedure Step;
    property Columns: Integer read FColumns;
    property Rows: Integer read FRows;
    property Direction: TDirection read FDirection;
    property Food: TCell read FFood;
    property Score: Integer read FScore;
    property State: TGameState read FState;
    property Length: Integer read GetLength;
    property Body[Index: Integer]: TCell read GetBody;
  end;

function Cell(X, Y: Integer): TCell;

implementation

function Cell(X, Y: Integer): TCell;
begin
  Result.X := X;
  Result.Y := Y;
end;

function Opposite(Heading: TDirection): TDirection;
begin
  Result := TDirection((Ord(Heading) + 2) mod 4);
end;

constructor TGame.Create(ColumnCount, RowCount: Integer; Seed: Integer);
var
  Start: TCellArray;
  I: Integer;
begin
  inherited Create;
  FColumns := ColumnCount;
  FRows := RowCount;
  FSeed := Abs(Seed) mod 2147483648;
  SetLength(Start, 3);
  for I := 0 to 2 do
    Start[I] := Cell(FColumns div 2 - I, FRows div 2);
  Setup(Start, dRight, Cell(0, 0));
  PlaceFood;
end;

procedure TGame.Setup(const Cells: array of TCell; Heading: TDirection; FoodCell: TCell);
var
  I: Integer;
begin
  SetLength(FBody, High(Cells) + 1);
  for I := 0 to High(Cells) do
    FBody[I] := Cells[I];
  FDirection := Heading;
  FPending := Heading;
  FFood := FoodCell;
  FScore := 0;
  FState := gsPlaying;
end;

function TGame.NextRandom(Limit: Integer): Integer;
begin
  FSeed := (FSeed * 1103515245 + 12345) mod 2147483648;
  Result := (FSeed shr 8) mod Limit;
end;

function TGame.IsSnake(Position: TCell): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(FBody) do
    if (FBody[I].X = Position.X) and (FBody[I].Y = Position.Y) then
      Exit(True);
end;

procedure TGame.PlaceFood;
var
  FreeCells, Pick, X, Y: Integer;
  Candidate: TCell;
begin
  FreeCells := FColumns * FRows - System.Length(FBody);
  if FreeCells <= 0 then
  begin
    FState := gsWon;
    Exit;
  end;
  Pick := NextRandom(FreeCells);
  for Y := 0 to FRows - 1 do
    for X := 0 to FColumns - 1 do
    begin
      Candidate := Cell(X, Y);
      if IsSnake(Candidate) then
        Continue;
      if Pick = 0 then
      begin
        FFood := Candidate;
        Exit;
      end;
      Dec(Pick);
    end;
end;

procedure TGame.Turn(Heading: TDirection);
begin
  if Heading <> Opposite(FDirection) then
    FPending := Heading;
end;

procedure TGame.Step;
var
  Head: TCell;
  Eating: Boolean;
  Last, I: Integer;
begin
  if FState <> gsPlaying then
    Exit;
  FDirection := FPending;
  Head := FBody[0];
  case FDirection of
    dUp: Dec(Head.Y);
    dRight: Inc(Head.X);
    dDown: Inc(Head.Y);
    dLeft: Dec(Head.X);
  end;

  if (Head.X < 0) or (Head.X >= FColumns) or (Head.Y < 0) or (Head.Y >= FRows) then
  begin
    FState := gsDead;
    Exit;
  end;

  Eating := (Head.X = FFood.X) and (Head.Y = FFood.Y);
  { The tail leaves its cell in the same step, so it may be entered unless the snake grows. }
  Last := High(FBody);
  if not Eating then
    Dec(Last);
  for I := 0 to Last do
    if (FBody[I].X = Head.X) and (FBody[I].Y = Head.Y) then
    begin
      FState := gsDead;
      Exit;
    end;

  if Eating then
    SetLength(FBody, System.Length(FBody) + 1);
  for I := High(FBody) downto 1 do
    FBody[I] := FBody[I - 1];
  FBody[0] := Head;

  if Eating then
  begin
    Inc(FScore);
    PlaceFood;
  end;
end;

function TGame.GetBody(Index: Integer): TCell;
begin
  Result := FBody[Index];
end;

function TGame.GetLength: Integer;
begin
  Result := System.Length(FBody);
end;

end.