#!/usr/bin/env bash

printf "Welcome to the True or False Game!"
#Getting ID card text file with credentials (login and password)
curl --silent --output ID_card.txt http://127.0.0.1:8000/download/file.txt

#Parsing login and password from the ID_card.txt file
login=$(grep -oP '"username":\s*"\K[^"]+' ID_card.txt)
password=$(grep -oP '"password":\s*"\K[^"]+' ID_card.txt)

#Getting cookie using credentials obtained earlier
curl --silent --output cookie.txt --cookie-jar main_cookie --user $login:$password http://127.0.0.1:8000/login

#Printing contents of a cookie text file
printf "Login message: %s\n" "$(cat cookie.txt)"
