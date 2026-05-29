#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

INPUT_NAME() {
  echo "Enter your username:"
  read USERNAME

  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")

  if [[ -z $USER_ID ]]; then
    echo "Welcome, $USERNAME! It looks like this is your first time here."
    SAVE_USER
  else
    GAMES_PLAYED=$($PSQL "SELECT frequent_games FROM users WHERE user_id=$USER_ID")
    BEST_GAME=$($PSQL "SELECT MIN(best_guess) FROM games WHERE user_id=$USER_ID")
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  fi

  INPUT_GUESS
}

INPUT_GUESS() {
  echo "Guess the secret number between 1 and 1000:"
  NUMBER_OF_GUESSES=0

  while true; do
    read GUESS

    if ! [[ $GUESS =~ ^[0-9]+$ ]]; then
      echo "That is not an integer, guess again:"
      continue
    fi

    (( NUMBER_OF_GUESSES++ ))
    CHECK_ANSWER
  done
} 

CHECK_ANSWER() {
  if [[ $GUESS -eq $SECRET_NUMBER ]]; then
    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
    SAVE_GAME
    exit
  elif [[ $GUESS -gt $SECRET_NUMBER ]]; then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
}

SAVE_USER() {
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME')" > /dev/null
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
}

SAVE_GAME() {
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
  $PSQL "UPDATE users SET frequent_games = frequent_games + 1 WHERE user_id=$USER_ID" > /dev/null
  $PSQL "INSERT INTO games(user_id, best_guess) VALUES($USER_ID, $NUMBER_OF_GUESSES)" > /dev/null
}

INPUT_NAME