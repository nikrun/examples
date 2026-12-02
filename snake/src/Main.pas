program snake;

{$mode objfpc}{$H+}

uses
  SysUtils, Math, Crt, SnakeGame;

const
  Columns = 30;
  Rows = 15;
  Usage =
    'Snake for the terminal' + LineEnding +
    '  Arrow keys or W A S D  steer the snake' + LineEnding +
    '  P                      pause' + LineEnding +
    '  Q or Esc               quit';

procedure DrawFrame;
var
  Y: Integer;
begin
  ClrScr;
  GotoXY(1, 1);
  Write('+', StringOfChar('-', Columns), '+');
  for Y := 1 to Rows do
  begin
    GotoXY(1, Y + 1);
    Write('|');
    GotoXY(Columns + 2, Y + 1);
    Write('|');
  end;
  GotoXY(1, Rows + 2);
  Write('+', StringOfChar('-', Columns), '+');
end;

procedure DrawCell(Position: TCell; Symbol: Char; Color: Byte);
begin
  GotoXY(Position.X + 2, Position.Y + 2);
  TextColor(Color);
  Write(Symbol);
end;

procedure Draw(Game: TGame; Previous: TCell; HadPrevious: Boolean);
var
  I: Integer;
begin
  if HadPrevious then
  begin
    GotoXY(Previous.X + 2, Previous.Y + 2);
    Write(' ');
  end;
  DrawCell(Game.Food, '*', LightRed);
  for I := Game.Length - 1 downto 1 do
    DrawCell(Game.Body[I], 'o', Green);
  DrawCell(Game.Body[0], 'O', LightGreen);
  TextColor(LightGray);
  GotoXY(1, Rows + 3);
  Write(Format('Score: %d   Length: %d   ', [Game.Score, Game.Length]));
end;

{ Returns a direction for the key, or False if the key is not a steering key. }
function SteeringKey(Key: Char; out Heading: TDirection): Boolean;
begin
  Result := True;
  case UpCase(Key) of
    'W': Heading := dUp;
    'D': Heading := dRight;
    'S': Heading := dDown;
    'A': Heading := dLeft;
  else
    Result := False;
  end;
end;

function ArrowKey(Code: Char; out Heading: TDirection): Boolean;
begin
  Result := True;
  case Code of
    #72: Heading := dUp;
    #77: Heading := dRight;
    #80: Heading := dDown;
    #75: Heading := dLeft;
  else
    Result := False;
  end;
end;

{ Plays one game; returns False if the player wants to quit. }
function Play: Boolean;
var
  Game: TGame;
  Key: Char;
  Heading: TDirection;
  Tail: TCell;
  Quit: Boolean;
begin
  Game := TGame.Create(Columns, Rows, Trunc(Frac(Now) * 86400000));
  try
    Quit := False;
    DrawFrame;
    Draw(Game, Cell(0, 0), False);
    while (Game.State = gsPlaying) and not Quit do
    begin
      while KeyPressed and not Quit do
      begin
        Key := ReadKey;
        if Key = #0 then
        begin
          if ArrowKey(ReadKey, Heading) then
            Game.Turn(Heading);
        end
        else if SteeringKey(Key, Heading) then
          Game.Turn(Heading)
        else if UpCase(Key) in ['Q', #27] then
          Quit := True
        else if UpCase(Key) = 'P' then
        begin
          GotoXY(1, Rows + 4);
          Write('Paused - press any key');
          ReadKey;
          GotoXY(1, Rows + 4);
          ClrEol;
        end;
      end;
      if Quit then
        Break;
      Tail := Game.Body[Game.Length - 1];
      Game.Step;
      Draw(Game, Tail, True);
      Delay(Max(60, 150 - Game.Score * 4));
    end;

    if not Quit then
    begin
      GotoXY(1, Rows + 4);
      if Game.State = gsWon then
        Write('You filled the whole field!')
      else
        Write('Game over!');
      Write(' Score: ', Game.Score, '. Press R to play again, any other key to quit.');
      Key := ReadKey;
      if Key = #0 then
        ReadKey;
      Quit := UpCase(Key) <> 'R';
    end;
    Result := not Quit;
  finally
    Game.Free;
  end;
end;

begin
  if (ParamCount >= 1) and ((ParamStr(1) = '--help') or (ParamStr(1) = '-h')) then
  begin
    WriteLn(Usage);
    Halt(0);
  end;

  CursorOff;
  try
    while Play do ;
  finally
    CursorOn;
    TextColor(LightGray);
    GotoXY(1, Rows + 6);
    WriteLn;
  end;
end.