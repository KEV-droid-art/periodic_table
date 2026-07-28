#!/bin/bash
# element lookup script
#refactor

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi


ELEMENT=$($PSQL "SELECT atomic_number, symbol, name FROM elements WHERE atomic_number::TEXT='$1' OR symbol='$1' OR name='$1'")

if [[ -z $ELEMENT ]]
then
  echo "I could not find that element in the database."
  exit
fi


echo "$ELEMENT" | while IFS="|" read ATOMIC_NUMBER SYMBOL NAME
do

DATA=$($PSQL "
SELECT 
type,
atomic_mass,
melting_point_celsius,
boiling_point_celsius
FROM properties
JOIN types USING(type_id)
WHERE atomic_number=$ATOMIC_NUMBER
")

echo "$DATA" | while IFS="|" read TYPE MASS MELTING BOILING
do

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."

done

done
