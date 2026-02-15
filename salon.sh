#! /bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -q -c"

MAIN() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi
  SERVICES=$($PSQL "SELECT service_id, name FROM services;")
  while read SERVICE_ID BAR SERVICE_NAME
  do
    echo -e "$SERVICE_ID) $SERVICE_NAME"
  done <<< "$SERVICES"
  read SERVICE_ID_SELECTED
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;")
  if [[ -z $SERVICE_NAME ]]
  then
    MAIN "Invalid option"
  else
    echo "Please provide a phone number"
    read CUSTOMER_PHONE
    CUSTOMER=$($PSQL "SELECT customer_id, name FROM customers WHERE phone = '$CUSTOMER_PHONE';")
    if [[ -z $CUSTOMER ]]
    then
      echo "This phone number is new. Could you provide us your name?"
      read CUSTOMER_NAME
      CUSTOMER_ID=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME') RETURNING customer_id;")
      echo "Your customer registration was successful"
    else
      read CUSTOMER_ID BAR CUSTOMER_NAME <<< "$CUSTOMER"
    fi
    echo "Please provide the time for your appointment"
    read SERVICE_TIME
    APPOINTMENT_ID=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME') RETURNING appointment_id;")
    echo -e "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
  fi
}

MAIN
