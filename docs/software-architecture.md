# Treasure Cove Software Architecture

Treasure Cove brings an underwater world to life with animated sea creatures, colorful scenery and a continuous musical soundtrack. Its developers combined Z80 assembly language with the graphics and sound services built into the Astrocade operating system.

The operating system includes two interpreters. An interpreter reads a sequence of commands and carries out the requested operations. The UPI (User Program Interface) interpreter gives the game access to drawing and system services. The music interpreter plays musical scores and sound effects.

<p align="center">
  <img src="../images/treasure-execution.svg" alt="Treasure Cove game control uses the Astrocade UPI and music interpreters" width="760">
  <br><sub><i>Treasure Cove Software Architecture</i></sub>
</p>

## Drawing the Underwater World

<p align="center">
  <img src="../images/Treasure%20Cove%20%28Level%202%29.gif" alt="Treasure Cove underwater gameplay, level two">
  <br><sub><i>Treasure Cove — Level 2</i></sub>
</p>

The game builds its screens from text, rectangles and graphic patterns. The Astrocade provides routines for these operations, allowing the developers to describe the scene as a sequence of drawing commands.

The following excerpt from the title-screen initialization shows how the developers use the UPI interpreter. Each drawing command is followed by its parameters, such as position, dimensions or a reference to a string.

```asm
        SYSTEM  INTPC           ; Begin interpreting commands

        DO      COLSET          ; Set the initial palette
        DW      $3131

        DO      SETOUT          ; Configure the display
        DB      190,26,0

        DO      RECTAN          ; Draw a rectangle
        DB      0,87,160,8,$55

        DO      STRDIS          ; Display TREASURE
        DB      38,1,$4C
        DW      TREAS

        DO      STRDIS          ; Display COVE
        DB      92,16,$4C
        DW      COVE

        DO      BMUSIC          ; Begin background music
        DW      MSTACK
        DB      $FC
        DW      MSCORE

        DONT    XINTC           ; Return to game code
```

The interpreter processes each operation in turn. For example, RECTAN draws a rectangle 160 pixels wide and eight pixels high at position (0,87). STRDIS displays the two words of the title at their specified screen positions.

The cartridge then draws the scenery using a pattern table. Each record describes where to place a graphic and which pattern to draw. The game's NEXPAT routine reads these records and calls the operating system's pattern-writing service. This gives the developers a compact way to arrange a complicated scene from reusable artwork.

## Bringing the Game to Life

The diver, boat, octopus and fish each have their own update routines. Treasure Cove uses interrupts — signals from the hardware at scheduled display positions — to schedule these updates during play.

<p align="center">
  <img src="../images/treasure-object-updates.svg" alt="Timed updates for diver, boat, octopus and fish use BIOS drawing and movement services" width="760">
  <br><sub><i>Treasure Cove Object Updates</i></sub>
</p>

The scheduler selects one routine at a time from a table of addresses. Two tables share the diver, boat and octopus routines and alternate between groups of three fish. As the octopus is updated, it exchanges the active and alternate tables.

The operating system's vector services help move and draw the objects. A vector record holds an object's position, movement and other state. The game also swaps between alternate graphic patterns to animate the fish as they swim.

This arrangement distributes the work across successive interrupts and gives each object a dedicated routine for its behavior.

## Music and Sound Effects

The musical score continues during play. Collecting a pearl, reaching the boat and losing a diver trigger their own sound effects.

The Astrocade music interpreter reads commands describing notes, duration, volume, rests and musical control flow. Treasure Cove's developers use its ability to call and return from musical sequences to insert sound effects into the active score.

<p align="center">
  <img src="../images/treasure-music-resume.svg" alt="A sound effect temporarily interrupts the background score, restores audio parameters and resumes the score" width="760">
  <br><sub><i>Sound Effect Insertion and Music Resumption</i></sub>
</p>

The cartridge's DOBEEP routine saves the position of the background score on the music interpreter's own stack. It also saves the voice selection and volume settings. It then directs the interpreter to the requested effect.

At the end of the effect, the interpreter executes a tiny program that the game has constructed in RAM:

```text
Set the saved voice selection
Set the saved volumes
Return to the background score
```

This six-byte program, named MUZRET, is an example of runtime-generated interpreted code. Its return instruction resumes the saved musical continuation. The sound effect and the interpreter's timer govern note timing and the remaining audio state.

The released music also makes use of alternate instruction encodings supported by the BIOS decoder. The notes, loops, calls and effects are preserved in the annotated cartridge source.

## Exploring the Source

The [annotated Z80 source](../src/treasure.asm) contains the drawing sequences, object update tables, music scores and sound effects discussed here. The [Astrocade BIOS source](https://github.com/lizard43/astrocade-bios) provides the corresponding graphics and music interpreter implementations.

For the history of the surviving developer listing and the reconstructed cartridge, see [Source History](source-history.md).
