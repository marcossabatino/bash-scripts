#!/bin/bash
count=1
while [ $count -le 5 ]  # Condition: loop as long as count is less than or equal to 5
do
  echo "Count is $count"
  ((count++))           # Increment the counter
done
echo "Loop finished"

