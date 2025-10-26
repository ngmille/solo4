# To-Do List

## Storage
This app stores a to-do list, which for each entry has text as well as a boolean of whether the task is completed or not. It is stored using SharedPreferences. This is a key-value pair and stored as a JSON in SharedPreferences.

## How to run
Clone the repository and then do "flutter run main.dart". Enter a few tasks. Close and reopen the program. You will see that the tasks you entered the first time are still there.

## Edge case
If the JSON obtained from SharedPreferences cannot be decoded for some reason, and error is raised and all of the tasks are deleted (as they are assumed corrupted).