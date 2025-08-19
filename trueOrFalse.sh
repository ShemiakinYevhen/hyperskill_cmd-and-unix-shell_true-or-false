#!/usr/bin/env bash
#This scrupt will not work on local, because it requires some kind of local sever to send calls to

printf "Welcome to the True or False Game!\n"

#Getting ID card text file with credentials (login and password)
curl --silent --output ID_card.txt http://127.0.0.1:8000/download/file.txt

#Parsing login and password from the ID_card.txt file
login=$(grep -oP '"username":\s*"\K[^"]+' ID_card.txt)
password=$(grep -oP '"password":\s*"\K[^"]+' ID_card.txt)

#Getting cookie using credentials obtained earlier
curl --silent --output cookie.txt --cookie-jar main_cookie --user $login:$password http://127.0.0.1:8000/login

#Printing contents of a cookie text file
printf "Login message: %s\n" "$(cat cookie.txt)"

#Getting question and answer data from the API
curl --silent --output questionAndAnswer.txt --cookie 'main_cookie' http://127.0.0.1:8000/game
printf "Response: %s\n" "$(cat questionAndAnswer.txt)"
