# Treasure Cove

**Treasure Cove**, developed by Spectre Systems and released in 1983 by Esoterica under the Spectrecade label, was designed by Brett Bilbrey, Marion Nalepa and Michael Toth, with music arranged by George Moses.

![Treasure Cove gameplay](images/Treasure%20Cove%20%28Level%202%29.gif)

The player explores a sunken galleon, collecting treasure while avoiding marine life and managing a limited air supply. Treasure Cove uses animated multicolor graphics, continuous three-voice music and an autostart cartridge entry.

This disassembled source builds on the 2011 reconstruction by Adam Trionfo and Richard C. Degler and the preliminary developer listing supplied by Brett Bilbrey. Both historical assembly files are preserved in `src/original/`.

See [Treasure Cove Software Architecture](docs/software-architecture.md) for the UPI services, object dispatcher, pattern processor and music interpreter integration.


## Project Layout

| Path | Contents |
| --- | --- |
| `src/treasure.asm` |  Z80 source |
| `src/original/treasdis.asm` | 2011 released cartridge reconstruction |
| `src/original/TreasPRE.asm` | 2010 transcription of the preliminary developer listing |
| `tools/` | Linux and Windows zmac assemblers |
| `docs/` | original source, manual |
| `images/` | artwork, gameplay, memory map |
| `roms/original/` | Released and preliminary ROM sets |

## Build

Linux:

```sh
./build.sh
```

Windows:

```bat
build.bat
```

## Run in MAME

```sh
mame astrocde -cart build/treasure.bin -window -skip_gameinfo
```

## Memory Map

![Treasure Cove Z80 memory map](images/treasure-memory-map.svg)

## Source History

[Source History](docs/source-history.md) traces the original developer listing, its transcription and the byte-exact reconstruction of the released cartridge.
