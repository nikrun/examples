unit SnakeGame.Test;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, fpcunit, testregistry, SnakeGame;

type
  TMovementTests = class(TTestCase)
  published
    procedure StartsInTheMiddleWithThreeCells;
    procedure MovesOneCellPerStep;
    procedure TurnChangesDirection;
    procedure ReversingOntoTheNeckIsIgnored;
    procedure HittingTheWallEndsTheGame;
    procedure FinishedGameDoesNotMove;
  end;

  TCollisionTests = class(TTestCase)
  published
    procedure BitingTheBodyEndsTheGame;
    procedure FollowingTheTailIsAllowed;
  end;

  TFoodTests = class(TTestCase)
  published
    procedure EatingGrowsAndScores;
    procedure FoodNeverAppearsOnTheSnake;
    procedure SameSeedGivesSameFood;
    procedure FillingTheFieldWins;
  end;

implementation

function NewGame: TGame;
begin
  Result := TGame.Create(10, 10, 1);
end;

procedure TMovementTests.StartsInTheMiddleWithThreeCells;
var
  Game: TGame;
begin
  Game := NewGame;
  try
    AssertEquals(3, Game.Length);
    AssertEquals(5, Game.Body[0].X);
    AssertEquals(5, Game.Body[0].Y);
    AssertTrue(Game.Direction = dRight);
    AssertTrue(Game.State = gsPlaying);
    AssertEquals(0, Game.Score);
  finally
    Game.Free;
  end;
end;

procedure TMovementTests.MovesOneCellPerStep;
var
  Game: TGame;
begin
  Game := NewGame;
  try
    Game.Setup([Cell(5, 5), Cell(4, 5), Cell(3, 5)], dRight, Cell(0, 0));
    Game.Step;
    AssertEquals(6, Game.Body[0].X);
    AssertEquals(5, Game.Body[0].Y);
    AssertEquals(3, Game.Length);
    AssertEquals(4, Game.Body[2].X);
  finally
    Game.Free;
  end;
end;

procedure TMovementTests.TurnChangesDirection;
var
  Game: TGame;
begin
  Game := NewGame;
  try
    Game.Setup([Cell(5, 5), Cell(4, 5), Cell(3, 5)], dRight, Cell(0, 0));
    Game.Turn(dUp);
    Game.Step;
    AssertEquals(5, Game.Body[0].X);
    AssertEquals(4, Game.Body[0].Y);
  finally
    Game.Free;
  end;
end;

procedure TMovementTests.ReversingOntoTheNeckIsIgnored;
var
  Game: TGame;
begin
  Game := NewGame;
  try
    Game.Setup([Cell(5, 5), Cell(4, 5), Cell(3, 5)], dRight, Cell(0, 0));
    Game.Turn(dLeft);
    Game.Step;
    AssertTrue(Game.State = gsPlaying);
    AssertEquals(6, Game.Body[0].X);
  finally
    Game.Free;
  end;
end;

procedure TMovementTests.HittingTheWallEndsTheGame;
var
  Game: TGame;
begin
  Game := NewGame;
  try
    Game.Setup([Cell(9, 5), Cell(8, 5), Cell(7, 5)], dRight, Cell(0, 0));
    Game.Step;
    AssertTrue(Game.State = gsDead);
  finally
    Game.Free;
  end;
end;

procedure TMovementTests.FinishedGameDoesNotMove;
var
  Game: TGame;
begin
  Game := NewGame;
  try
    Game.Setup([Cell(9, 5), Cell(8, 5), Cell(7, 5)], dRight, Cell(0, 0));
    Game.Step;
    Game.Step;
    AssertEquals(9, Game.Body[0].X);
    AssertTrue(Game.State = gsDead);
  finally
    Game.Free;
  end;
end;

procedure TCollisionTests.BitingTheBodyEndsTheGame;
var
  Game: TGame;
begin
  Game := NewGame;
  try
    Game.Setup([Cell(2, 2), Cell(1, 2), Cell(1, 3), Cell(2, 3), Cell(3, 3), Cell(3, 2)],
      dRight, Cell(9, 9));
    Game.Turn(dDown);
    Game.Step;
    AssertTrue(Game.State = gsDead);
  finally
    Game.Free;
  end;
end;

procedure TCollisionTests.FollowingTheTailIsAllowed;
var
  Game: TGame;
begin
  Game := NewGame;
  try
    { (3,2) is the tail; it moves away in the same step. }
    Game.Setup([Cell(2, 2), Cell(1, 2), Cell(1, 3), Cell(2, 3), Cell(3, 3), Cell(3, 2)],
      dRight, Cell(9, 9));
    Game.Step;
    AssertTrue(Game.State = gsPlaying);
    AssertEquals(3, Game.Body[0].X);
    AssertEquals(2, Game.Body[0].Y);
  finally
    Game.Free;
  end;
end;

procedure TFoodTests.EatingGrowsAndScores;
var
  Game: TGame;
  I: Integer;
begin
  Game := NewGame;
  try
    Game.Setup([Cell(5, 5), Cell(4, 5), Cell(3, 5)], dRight, Cell(6, 5));
    Game.Step;
    AssertEquals(4, Game.Length);
    AssertEquals(1, Game.Score);
    AssertEquals(6, Game.Body[0].X);
    for I := 0 to Game.Length - 1 do
      AssertFalse('food on the snake',
        (Game.Body[I].X = Game.Food.X) and (Game.Body[I].Y = Game.Food.Y));
  finally
    Game.Free;
  end;
end;

procedure TFoodTests.FoodNeverAppearsOnTheSnake;
var
  Game: TGame;
  Seed, I, Steps: Integer;
begin
  for Seed := 1 to 20 do
  begin
    Game := TGame.Create(8, 6, Seed);
    try
      for Steps := 1 to 60 do
      begin
        { A simple zig-zag keeps the snake alive for a while and eats along the way. }
        if Game.State <> gsPlaying then
          Break;
        if Game.Food.X > Game.Body[0].X then
          Game.Turn(dRight)
        else if Game.Food.X < Game.Body[0].X then
          Game.Turn(dLeft)
        else if Game.Food.Y > Game.Body[0].Y then
          Game.Turn(dDown)
        else
          Game.Turn(dUp);
        Game.Step;
        if Game.State = gsPlaying then
          for I := 0 to Game.Length - 1 do
            AssertFalse('food on the snake',
              (Game.Body[I].X = Game.Food.X) and (Game.Body[I].Y = Game.Food.Y));
      end;
    finally
      Game.Free;
    end;
  end;
end;

procedure TFoodTests.SameSeedGivesSameFood;
var
  First, Second: TGame;
begin
  First := TGame.Create(20, 10, 42);
  Second := TGame.Create(20, 10, 42);
  try
    AssertEquals(First.Food.X, Second.Food.X);
    AssertEquals(First.Food.Y, Second.Food.Y);
  finally
    First.Free;
    Second.Free;
  end;
end;

procedure TFoodTests.FillingTheFieldWins;
var
  Game: TGame;
begin
  { 2x2 field: a snake of three cells leaves exactly one free cell, which holds the food. }
  Game := TGame.Create(2, 2, 1);
  try
    Game.Setup([Cell(0, 0), Cell(0, 1), Cell(1, 1)], dRight, Cell(1, 0));
    Game.Step;
    AssertEquals(4, Game.Length);
    AssertTrue(Game.State = gsWon);
  finally
    Game.Free;
  end;
end;

initialization
  RegisterTest(TMovementTests);
  RegisterTest(TCollisionTests);
  RegisterTest(TFoodTests);

end.