BOAT

* Player Entity that moves around.
* It uses tools, like the hook and the bomb.
* It can collect collectables.
* It has a overheat system that modulates how much it can speed up and perform intense actions like towing heavy objects around.
* It can take damage. If it health goes to 0 it gets respawned.
* It is affected by the sea current.



UI

* Entity that does not exist in the world, but collects all the interfaces required to play the game
* It has a steering wheel to change the direction of the boat
* It has a crank to determine the velocity of the boat and preventing overheating
* It has a logbook that opens a window, in which collectables are listed, as well as a simplified map of the world.
* It has a health bar that displays the health of the boat.



COLLECTIBLES

* Entity that is present in the scene and can be added to the inventory.
* It is generally the representation in the world of things you can collect and use like: bombs, hook, coins, enemy trophies.



NPC

* Entity that the player can interact with through a dialogue.
* It can have different dialogue based on certain conditions (player has right item in their inventory, NPC is in the right location, etc..)



TOWABLE

* Entity that the player can drag around when using the hook.
* Divided in two types: heavy and light. Heavy requires the player to use their boost to be able to drag this entity around. Light doesn't.
* Heavy is not affected by the sea current, light is.



TOOL

* An entity that exists on the user interface and therefore can be actively used



DESTRUCTIBLE

* An entity that exists inside the world and can be damaged and destroyed (usually by bombs).
* It can be hurt by the player, but also by the enemies.
* It will has a chance (0 to 100%) to drop a collectible.



ENEMIES

* An entity that can move around, damage the player and be damaged.
* It will generally drop an collectable as a price for being defeated.
* It act through clearly telegraphed actions and patterns, so that the player can react accordingly



LOCK

* An entity that exists in the world and prevents the player to go through.
* It has two states: open and closed.
* If the right item "key", with a matching id number, is present in the vicinity, it will open.
* (?) The state can be reversed if the key is moved out of the trigger zone.



SETUP and GOAL



* There is a small world on your screen whose tranquil life has been disturbed by monsters. 
* Explore the world, defeat the sea monsters and bring the stranded people back home.
* A hub city that starts almost abandoned and the player contributes to building it back to former splendor
