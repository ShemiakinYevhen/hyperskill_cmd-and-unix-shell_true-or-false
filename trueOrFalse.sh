#!/usr/bin/env bash
#This scrupt will not work on local, because it requires some kind of local sever to send calls to

#Constants definition

MAIN_MENU_TEXT='0. Exit
1. Play a game
2. Display scores
3. Reset scores
Enter an option:'

PLAYER_SUCCESS_PHRASES=("Perfect!" "Awesome!" "You are a genius!" "Wow!" "Wonderful!")

#Functions definition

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

				printf "Displaying scores\n\n"
				;;
			3)
				printf "Resetting scores\n\n"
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

	while [[ $winning = true ]]
	do
		#Getting question and answer data from the API
		curl --silent --output questionAndAnswer.txt --cookie 'main_cookie' http://127.0.0.1:8000/game
		
		#Parsing question and answer from the API response
		question=$(grep -oP '"question":\s*"\K[^"]+' questionAndAnswer.txt)
		answer=$(grep -oP '"answer":\s*"\K[^"]+' questionAndAnswer.txt)

		printf "\n%s\nTrue or False?\n" "$question"
		read -r user_answer

		if [[ $user_answer = $answer ]]; then
			score=$(( score + 10 ))
			random_message_index=$(( RANDOM % ${#PLAYER_SUCCESS_PHRASES[@]} ))
			printf "%s\n" "${PLAYER_SUCCESS_PHRASES[$random_message_index]}"
		else
			printf "Wrong answer, sorry!\n%s you have %s correct answer(s).\nYour score is %d points.\n\n" "$username" "$(( $score / 10 ))" "$score"
			winning=false
		fi	
	done
}

main_menu
