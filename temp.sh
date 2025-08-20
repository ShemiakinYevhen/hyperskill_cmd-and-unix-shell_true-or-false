temp1=true
temp2=false
temp3=true

if [[ $temp1 = $temp2 ]]; then
	echo "equals"
else 
	echo "not equals"
fi

if [[ $temp1 = $temp3 ]]; then
	echo "equals"
else
	echo "not equals"
fi	
