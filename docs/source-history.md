# Treasure Cove Source History

Treasure Cove's surviving source material connects the original 1983 development work with the complete cartridge reconstruction published in 2011. Together, the developer listing, its transcription and the released cartridge provide a view of how the game was built.

<p align="center">
  <img src="../images/treasure-cart.webp" alt="Treasure Cove cartridge" width="280">
  <br><sub><i>Treasure Cove Cartridge</i></sub>
</p>

## From Development to Preservation

| Year | Milestone |
| --- | --- |
| 1983 | Treasure Cove is released under the Spectrecade label, designed by Brett Bilbrey, Marion Nalepa and Michael Toth. |
| 2009 | Brett Bilbrey supplies a 27-page preliminary assembly listing. |
| 2010 | Adam Trionfo transcribes the printed source into an assembly file. |
| 2011 | Adam Trionfo and Richard C. Degler complete the released cartridge reconstruction. |
| 2026 | The source project gains a reproducible build, original ROM verification illustrated architectural documentation and a maintained assembly with inline graphics. |

The original listing preserves the developers' names for the game's routines, graphics, music and working memory. The 2010 transcription makes that vocabulary available as searchable assembly source.

## Inside the Original Source

The developers used descriptive routine names that still help explain the game today:

| Original name | Purpose |
| --- | --- |
| NEXPAT | Draw the next pattern from a screen composition table |
| AFISH | Process an active fish |
| ANIM | Animate a fish by exchanging its graphic patterns |
| INTSET | Install an interrupt handler |
| MUSIC | Process the music controls |
| MSCORE | Background music score |

The 2011 reconstruction carries much of this original vocabulary into the released program.

The two source generations also show how the software evolved. The released title screen adds a drawing operation and a designer credits display. Its trigger-polling routine continues processing fish while waiting for the player's input. These changes provide a glimpse of the development work leading to the finished cartridge.

## Rebuilding the Released Cartridge

The maintained [treasure.asm](../src/treasure.asm) builds on the complete 8 KB reconstruction, preserving original developer vocabulary and adding consistent comments, graphics rows and interpreter annotations. The project includes Linux and Windows build scripts that assemble the source and compare the generated cartridge byte for byte with the original ROM image.

The preliminary listing, transcription and preliminary ROM are retained as historical references alongside the released program.

## Source Materials

- [Original preliminary developer listing](Treasure_Cove_Source_Code_%28Preliminary_Version%29.pdf) — supplied by Brett Bilbrey in 2009.
- [Preliminary assembly transcription](../src/original/TreasPRE.asm) — Adam Trionfo, 2010.
- [Released cartridge reconstruction](../src/original/treasdis.asm) — Adam Trionfo and Richard C. Degler, 2011.
- [Bally Alley source archive](https://ballyalley.com/ml/ml_source/ml_source.html).
- [Software Architecture](software-architecture.md) — illustrated explanation of the game's execution architecture.
