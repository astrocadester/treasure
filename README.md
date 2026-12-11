# Treasure Cove

This project reconstructs the Z80 cartridge source for **Treasure Cove**, released in 1983 by Esoterica under the Spectrecade label. The game was designed by Brett Bilbrey, Marion Nalepa and Michael Toth, with music arranged by George Moses.

![Treasure Cove gameplay](images/Treasure%20Cove%20(Level%202).gif)

The player explores a sunken galleon, collecting treasure while avoiding marine life and managing a limited air supply. Treasure Cove uses animated multicolor graphics, continuous three-voice music and an autostart cartridge entry.

The maintained source builds on the 2011 reconstruction by Adam Trionfo and Richard C. Degler and the preliminary developer listing supplied by Brett Bilbrey. Both historical assembly files are preserved in `src/original/`.

## Project Layout

| Path | Contents |
| --- | --- |
| `src/treasure.asm` | Maintained Z80 source with inline graphics and music annotations |
| `src/original/treasdis.asm` | 2011 released cartridge reconstruction |
| `src/original/TreasPRE.asm` | 2010 transcription of the preliminary developer listing |
| `src/HVGLIB.H` | Astrocade BIOS equates and macros |
| `tools/` | Bundled Linux and Windows zmac assemblers |
| `docs/` | Preliminary original source, instructions and memory definitions |
| `images/` | Cartridge artwork, gameplay and memory map |
| `roms/original/` | Released and preliminary cartridge references |
| `build/` | Generated intermediate files |
| `roms/treasure.zip` | Verified generated cartridge |

## Build

Linux: `./build.sh`

Windows: `build.bat`

The scripts use zmac 1.3, assemble the source into `build/treasure.bin`, verify its 8192-byte size, SHA-1 and exact content against the original archive, then package the verified image. Linux requires zip, unzip and standard coreutils; Windows uses PowerShell. Set ZMAC to an absolute assembler path to override the bundled executable.

The historical reconstruction passed the release build and MAME execution in the maintainer environment on December 11, 2026.

## Run in MAME

With the Astrocade system BIOS available in the configured ROM path:

```sh
mame astrocde -cart build/treasure.bin -window -skip_gameinfo
```

## ROM Organization

| Set | Member | Address | Size | CRC32 |
| --- | --- | --- | ---: | --- |
| treasure | treasure.bin | $2000–$3FFF | 8192 | 1447f854 |
| treasurep | treasurp.bin | $2000–$2FFF | 4096 | 5379aabf |

Released SHA-1: `3c2a01b0b73664be5b332db2a0d7a91bdee2fdab`.

Preliminary SHA-1: `640c4a70ebaa937f8d9c532f6cd9cb67f34be037`.

The preliminary set is an assembly derived from a preliminary source printout, according to the [MAME software list](https://github.com/mamedev/mame/blob/e5a5a102889d6c62f12e39a4db3e950e4f5d6822/hash/astrocde.xml). It is preserved separately; the current build targets the release.

## Memory Map

![Treasure Cove Z80 memory map](images/treasure-memory-map.svg)

## Source History

[Source History](docs/source-history.md) traces the original developer listing, its transcription and the byte-exact reconstruction of the released cartridge.

## Runtime Architecture

The cartridge begins with an autostart jump at $2000. Native Z80 code uses the resident BIOS UPI interpreter, graphics services and vector records. Six 18-byte fish vector records begin at $4E88. The resident music interpreter plays the background score at $2C54 or the silence score at $327A, selected through the keyboard MR/MS controls. The cartridge schedules object updates through indexed interrupt dispatch tables and injects sound effects into the active music stream through a RAM-generated restoration program.

See [Treasure Cove Software Architecture](docs/software-architecture.md) for the UPI services, object dispatcher, pattern processor and music interpreter integration.

## References

- [Preliminary source printout](docs/Treasure_Cove_Source_Code_(Preliminary_Version).pdf)
- [MAME Astrocade software list](https://github.com/mamedev/mame/blob/e5a5a102889d6c62f12e39a4db3e950e4f5d6822/hash/astrocde.xml)
- [Bally Alley](https://ballyalley.com/)
