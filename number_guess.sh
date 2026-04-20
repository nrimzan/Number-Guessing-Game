#!/bin/bash  
PSQL="psql -X --username=freecodecamp --dbname=number_guess --no-align --tuples-only -c"  
GUESS_NUMBER=$(($RANDOM%1000+1))

USERNAME(){

echo -e "Enter your username:\n"
read USERNAME

USERNAME_RESULT=$($PSQL "SELECT username FROM users WHERE username='$USERNAME'") #change table

# new username
if [[ -z $USERNAME_RESULT ]]
then
  echo -e "\nWelcome, "$(echo $USERNAME | sed -r 's/^ *| *$//g')"! It looks like this is your first time here."
  INSERT_NEW_USER=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 0, 0)") #change table
elif [[ -n $USERNAME_RESULT ]]
then
  # existing username
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username='$USERNAME'")
  BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")
  echo -e "\nWelcome back, "$(echo $USERNAME_RESULT | sed -r 's/^ *| *$//g')"! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi
}

GUESSING_NUMBER(){

echo -e "\nGuess the secret number between 1 and 1000: " 
read INPUT_NUMBER
NUMBER_OF_GUESSES=1

while [[ $INPUT_NUMBER -ne $GUESS_NUMBER ]]
do
	if [[ ! $INPUT_NUMBER =~ ^[0-9]+$ ]]
	then 
		echo -e "\nThat is not an integer, guess again: \n" 
		read INPUT_NUMBER
	elif [[ $INPUT_NUMBER -lt 1001 && $INPUT_NUMBER -gt $GUESS_NUMBER ]]
	then
		echo -e "\nIt's lower than that, guess again: \n" 
		read INPUT_NUMBER
	elif [[ $INPUT_NUMBER -lt 1001 && $INPUT_NUMBER -lt $GUESS_NUMBER ]]
	then 
		echo -e "\nIt's higher than that, guess again: \n" 
		read INPUT_NUMBER
  elif [[ $INPUT_NUMBER -gt 1000 ]]
  then
    echo -e "\nIt's between 1 and 1000, guess again: \n" 
		read INPUT_NUMBER
	fi

	NUMBER_OF_GUESSES=$(( $NUMBER_OF_GUESSES + 1 ))

done
	
	echo -e "\nYou guessed it in $NUMBER_OF_GUESSES tries. The secret number was $GUESS_NUMBER. Nice job!"

return $NUMBER_OF_GUESSES
}

UPDATE_DATA(){
  
UPDATE_STATS=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username='$USERNAME'")

READ_BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'") 
	if [[ $NUMBER_OF_GUESSES < $READ_BEST_GAME || $READ_BEST_GAME == 0 ]]
	then
		INSERT_NEW_BEST_GAME=$($PSQL "UPDATE users SET best_game = $NUMBER_OF_GUESSES WHERE username='$USERNAME'")
	fi

}

USERNAME
GUESSING_NUMBER
UPDATE_DATA