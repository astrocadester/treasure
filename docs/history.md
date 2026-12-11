# treasure
Treasure Cove Astrocade cartridge

Treasure Cove is a 1983 Bally Astrocade cartridge developed by Brett Bilbrey for Spectre Systems and published by Esoterica under the Spectrecade label. It was one of the earliest third-party cartridges for the system and stands out for its continuous three-voice music, multi-colored animated sprites, and autostart behavior.

• Gameplay & Audio: You play as a diver collecting sunken treasure from a shipwreck while avoiding hazardous marine life across stages, backed by a continuous three-voice soundtrack.


• Developer & Publisher: Created by Brett Bilbrey (Spectre Systems) and released through Spectrecade (Esoterica) in 1983, with music arranged by George Moses.

The game was designed by Bilbrey, Marion Nalepa and Michael Toth.


• Autostart Behavior: Unlike most Bally Astrocade cartridges that take you to the standard system menu first, Treasure Cove uses an autostart jump ($C3 at $2000) to boot straight into its title mural when powered on or reset. 

The disassembly establishes six 18-byte vector records, original boat/octopus/diver drawing code and substantial use of BIOS graphics services.

Treasure Cove takes the other audio approach: it explicitly uses the resident BIOS BMUSIC interpreter.
Two original music programs
$2C54	Background music, with notes, volume changes, calls and loops
$327A	Silence score, repeatedly resting until music changes

The native code uses the keyboard's MR/MS controls to choose which score the BIOS plays.


adams review:

Treasure Cove

by Spectrecade, $32.95 U.S.

This unique sea adventure takes you to El Bayo del Matta Fisha, or the bay of deadly fish. You are a scuba diver, searching for treasure from a lost Spanish galleon. You must swim down from your ship, toward the bottom of the bay, all the while avoiding many different sea creatures that try to stop you, and being careful not to exhaust your limited air supply. You may swim at one of two speeds (the trigger makes you swim faster) but swimming faster, although it is handy, exhausts air more quickly. The treasure must be collected one bit at a time (no pun intended), and once all treasure is collected from one part of the bay, you will be transported to another part, where more, different, and more deadly fish await you.

Treasure Cove (Level 2)
This game is a great display of the super animation that your Astrocade is capable of, as every character on the screen is multi-colored, and animated. I have seen over seven characters on the screen at a time with no blinking! Special features of the game are a constantly playing three-voice musical score, with two pirate hits, and the lack of a normal menu before game play. Instead of the menu, as soon as you plug in the cart and press reset, you will see a beautifully detailed graphic mural of the sunken pirate ship, fish, a rainbow-colored title, and your diver. In all, this game is a super buy, and will keep you entertained for some time to come. There are 20 levels, and I have never even heard of anyone making it past level 8! A variety of fish and thrills await you in Treasure Cove.
