#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only -c "

SHOW_SERVICE() {
  echo "Here is our servies."
  echo "$service_list" | while IFS="|" read S_ID S_NAME
  do
    echo "$S_ID) $S_NAME"
  done
}

### Showing service list

service_list=$($PSQL "SELECT service_id, name FROM services")
#echo -e "$(echo "$service_list" | sed 's/|/) /g')\n"

SHOW_SERVICE

### User picking service
read SERVICE_ID_SELECTED
RESULT_PICK=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED") 

## If invalid picking 
if [[ -z $RESULT_PICK ]]
then
  # Showing service list again
  SHOW_SERVICE "Service dones't exist."
else
  ## Ask phone number, time (If valid picking)
  echo "Please enter your <phone number> and <time> you want to book."
  read CUSTOMER_PHONE SERVICE_TIME

  ## Query customer_id (ใช้เบอร์ไปค้น id)
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  
  ## If phone doesn't exist
  if [[ -z $CUSTOMER_ID ]]
  then 
    # Ask name
    echo "What's your name ?"
    read CUSTOMER_NAME
    # Add new customer info to database
    INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
    # Query customer_id
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  fi
  
  ## If user doesn't pick time
  if [[ -z $SERVICE_TIME ]]
  then
    # Ask time
    echo "Please enter time you want to book."
    read SERVICE_TIME
  fi  
  ######### Already have customer_id , serivce_id, time ########

  ## Insert customer_id, service_id, time to Appointments table
  INSERT_APPOINT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME') ")
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id=$CUSTOMER_ID")
  ## Print I have put you down for a <service> at <time>, <name>.
  echo "I have put you down for a $RESULT_PICK at $SERVICE_TIME, $CUSTOMER_NAME."
fi




