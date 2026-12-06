# Design

## Target

The creature is a pool shark that eats pool toys like beach balls, and it lives
in the pool. Playing this game should feel silly.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item          | Group   | Done when (in your words)                                                                                                        |
| ------------- | ------- | -------------------------------------------------------------------------------------------------------------------------------- |
| Powerups      | Systems | Three different types of powerups that also have a message for the player when activated so they know what the powerup is doing. |
| Sound as Code | Content | Sound plays when the player eats food, dies, or picks up a powerup.                                                              |

## Words we use

Each word your project uses, what it means, and where it lives in code. A few
are already here from the starter; keep them accurate as you change things.

| Word       | Meaning                                                                               | In code                                                                                                |
| ---------- | ------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| cell       | one square of the grid                                                                | `Vector2i`                                                                                             |
| session    | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd`                                                                         |
| tick       | one step of the rules; the dragon moves one cell                                      | `Session.tick()`, `Dragon.tick()`                                                                      |
| tile kind  | what a cell is made of, such as `floor` or `wall`                                     | `Board.TILES`, `TILES` in `tools/build_art.py`                                                         |
| piece      | one model in the kit: head, straight, turn, tail                                      | `Kit.Piece`, `PIECES` in `tools/build_art.py`                                                          |
| beach ball | food the pool shark eats to get bigger                                                | `build_food()` in `tools/build_art.py`                                                                 |
| sound      | all the sound assets in the game                                                      | `sounds/` folder holds all the assets `app/sound.gd` holds the code for loading and playing the sounds |

## Where things live

The rules of the game are implemented in `core/session.gd` specifically in the
tick function. That function checks each tick if there has been any food or
powerups consumed or blocks hit and applies any effects accordingly.
`core/main.gd` is what draws everything but session is what spawns food and
powerups. Events like the game ending are setup in the session file but because
main uses sessions as an object, main is the file that executes events.

## Adding a tile kind

To add a new type of tile first go to `core/board.gd`, find the TILES array and
add it's name and type of collision. Next go to `tools/build_art.py` and add the
materials you want to use in the make_materials function. Create a builder using
your materials and then find the TILES array in build_art.py. Add your tile kind
and link it to the builder function you just made. Lastly, remember to add your
draw function somewhere in session or main and run deno task art so your new
tile kind will show up in the game!

## Patterns, and what they bought us

| Pattern            | What it helped with                                                                                                                                                                                                                                 |
| ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Observers          | We used this pattern to send signals from `core/session.gd` to `core/main.gd` to play sounds when certain events happened.                                                                                                                          |
| Open/Closed        | This was used to make it so code did not have to be rewritten when adding new types of an object like tiles or powerups                                                                                                                             |
| Data Driven Design | This was used to create our powerups. Now, when a new powerup needs to be added you simply create a file extending the powerup class, give it it's unique characteristics, but everything else is already programmed in i.e spawning and collection |

## One idea we carried over

We used a form of data driven design to create the powerups and make adding more
easy.

- **The problem:** Without data driven design you tend to have a lot of
  duplicate code and refused bequests
- **The practice:** We made a class for powerups and each type of powerup can be
  unique and do different things.
- _**The mechanism:** Godot uses resources to make templates of types of
  objects. Then you can create different versions of that resource, they don't
  touch each other but they behave similarly with their own unique attributes.

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for
the versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends
on one.

| Claim                             | Source (link)                                                                                  | How we checked it                                                          |
| --------------------------------- | ---------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------- |
| You can send signals across files | [Godot Signals](https://docs.godotengine.org/en/4.7/getting_started/step_by_step/signals.html) | Signals emit from `core/session.gd` and are listened for by `core/main.gd` |
