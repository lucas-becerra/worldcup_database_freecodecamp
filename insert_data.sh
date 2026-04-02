#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

TRUNCATE_TABLE=$($PSQL "TRUNCATE teams, games RESTART IDENTITY")

cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ $YEAR != "year" ]] # omit the header
  then
    WINNER_TEAM=$($PSQL "SELECT name FROM teams WHERE name='$WINNER'")
    OPPONENT_TEAM=$($PSQL "SELECT name FROM teams WHERE name='$OPPONENT'")

    # check if the winner team is added
    if [[ -z $WINNER_TEAM ]]
    then
      INSERT_WINNER_IN_TEAMS=$($PSQL "INSERT INTO teams (name) VALUES ('$WINNER')")
    fi

    # check if the opponent team is added
    if [[ -z $OPPONENT_TEAM ]]
    then 
      INSERT_OPPONENT_IN_TEAMS=$($PSQL "INSERT INTO teams (name) VALUES ('$OPPONENT')")
    fi

    # obtain teams IDs
    WINNER_TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    OPPONENT_TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")

    INSERT_GAME_IN_GAMES=$($PSQL "INSERT INTO games (year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES ($YEAR, '$ROUND', $WINNER_TEAM_ID, $OPPONENT_TEAM_ID, $WINNER_GOALS, $OPPONENT_GOALS)")
  fi
done