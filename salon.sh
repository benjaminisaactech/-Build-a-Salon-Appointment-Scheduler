#! /bin/bash

# Variable para facilitar las consultas a psql
PSQL="psql --username=freecodecamp --dbname=salon -tA -c"

echo -e "\n~~~~~ MY SALON ~~~~~"

MAIN_MENU() {
  # Si se pasa un argumento (mensaje de error), mostrarlo
  if [[ $1 ]]
  then
    echo -e "\n$1"
  else
    # Mensaje de bienvenida la primera vez
    echo -e "\nWelcome to My Salon, how can I help you?\n"
  fi

  # Obtener y mostrar la lista de servicios
  AVAILABLE_SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")
  
  echo "$AVAILABLE_SERVICES" | while IFS="|" read SERVICE_ID NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # Leer la selección del servicio
  read SERVICE_ID_SELECTED

  # Verificar si el servicio existe
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  # Si el servicio no existe
  if [[ -z $SERVICE_NAME ]]
  then
    # Volver al menú principal con un mensaje de error
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    # El servicio existe, continuar con el proceso
    
    # 1. Obtener el número de teléfono del cliente
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE

    # 2. Verificar si el cliente existe
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

    # 3. Si el cliente no existe
    if [[ -z $CUSTOMER_NAME ]]
    then
      # Obtener el nombre del nuevo cliente
      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME

      # Insertar nuevo cliente en la base de datos
      INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
    fi

    # 4. Obtener el customer_id (ya sea existente o recién creado)
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

    # Limpiar los nombres para una mejor visualización (eliminar espacios en blanco)
    CUSTOMER_NAME_FORMATTED=$(echo $CUSTOMER_NAME | sed -r 's/^ *| *$//g')
    SERVICE_NAME_FORMATTED=$(echo $SERVICE_NAME | sed -r 's/^ *| *$//g')

    # 5. Obtener la hora de la cita
    echo -e "\nWhat time would you like your $SERVICE_NAME_FORMATTED, $CUSTOMER_NAME_FORMATTED?"
    read SERVICE_TIME

    # 6. Insertar la cita en la base de datos
    INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

    # 7. Mostrar mensaje de confirmación
    echo -e "\nI have put you down for a $SERVICE_NAME_FORMATTED at $SERVICE_TIME, $CUSTOMER_NAME_FORMATTED."
  fi
}

# Llamar a la función principal para iniciar el script
MAIN_MENU