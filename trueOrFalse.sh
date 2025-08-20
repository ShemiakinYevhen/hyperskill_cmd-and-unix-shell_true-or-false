#!/usr/bin/env bash
#This scrupt will not work on local, because it requires some kind of local sever to send calls to

#Constants definition

MAIN_MENU_TEXT='0. Exit
1. Play a game
2. Display scores
3. Reset scores
Enter an option:'
PLAYER_SUCCESS_PHRASES=("Perfect!" "Awesome!" "You are a genius!" "Wow!" "Wonderful!")
FILE_NOT_FOUND_MESSAGE='File not found or no scores in it!'

#Functions definition

#This function prints main menu, reads input from the user and redirects to other logic (functions) based on what user has selected
function main_menu {
	printf "Welcome to the True or False Game!\n"
	
	while true
	do
		printf "%s\n" "$MAIN_MENU_TEXT"
		read -r user_input

		case $user_input in
			1)
				game_logic
				;;
			2)
				print_scores
				;;
			3)
				reset_scores
				;;
			0)
				printf "See you later!\n"
				exit 0
				;;
			*)
				printf "Invalid option!\n\n"

		esac
	done	
}

#This function reads user name, fetches game data from the API (question and correct answer), prints question
#asks user for an answer, reads answer, compares it with the correct answer. If answer is correct, function adds
#10 points to the score and game continues. If answer is incorrect, function prints user statistics, saves results
#to a text file and exits
function game_logic {
	printf "What is your name?\n"
	read -r username

	#Getting ID card text file with credentials (login and password)
	curl --silent --output ID_card.txt http://127.0.0.1:8000/download/file.txt

	#Parsing login and password from the ID_card.txt file
	login=$(grep -oP '"username":\s*"\K[^"]+' ID_card.txt)
	password=$(grep -oP '"password":\s*"\K[^"]+' ID_card.txt)

	#Getting cookie using credentials obtained earlier
	curl --silent --output cookie.txt --cookie-jar main_cookie --user $login:$password http://127.0.0.1:8000/login

	score=0
	winning=true

	#Goint into game cycle, right answer = game continues
	while [[ $winning = true ]]
	do
		#Getting question and answer data from the API
		curl --silent --output questionAndAnswer.txt --cookie 'main_cookie' http://127.0.0.1:8000/game
		
		#Parsing question and answer from the API response
		question=$(grep -oP '"question":\s*"\K[^"]+' questionAndAnswer.txt)
		answer=$(grep -oP '"answer":\s*"\K[^"]+' questionAndAnswer.txt)
		
		#Printing question to a user
		printf "\n%s\nTrue or False?\n" "$question"
		
		#Fetching answer from the user
		read -r user_answer

		#Comparing user's answer with the correct answer from the API
		if [[ $user_answer = $answer ]]; then
			score=$(( score + 10 ))
			
			#Using built in RANDOM logic to get random index of a praise message from constant array
			random_message_index=$(( RANDOM % ${#PLAYER_SUCCESS_PHRASES[@]} ))
			printf "%s\n" "${PLAYER_SUCCESS_PHRASES[$random_message_index]}"
		else
			printf "User: %s, Score: %d, Date: %s\n" "$username" "$score" "$(date +'%Y-%m-%d')" >> scores.txt
			printf "Wrong answer, sorry!\n%s you have %s correct answer(s).\nYour score is %d points.\n\n" "$username" "$(( $score / 10 ))" "$score"
			winning=false
		fi	
	done
}

#This function reads players scores and prints it to the user. If scores.txt file does not exist, error message is printed
function print_scores {
	if [[ -f "scores.txt" ]]; then
		printf "Player scores\n"
		cat scores.txt
		printf "\n\n"
	else
		printf "%s\n" "$FILE_NOT_FOUND_MESSAGE"
	fi
}

#This function deletes scores.txt file if it exists. If scores.txt file does not exist, error message is printed
function reset_scores {
	if [[ -f "scores.txt" ]]; then
		rm -f scores.txt
		exit_code=$?
		if [[ $exit_code -ne 0 ]]; then
			printf "Something went wrong with removing scores file!\n"
			exit 1
		else
			printf "%s\n" "$FILE_NOT_FOUND_MESSAGE"
		fi
	else
		printf "File not found or no scores in it!\n"
	fi	
}

main_menu

