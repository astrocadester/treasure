# Interpreter Architecture

Treasure Cove combines native Z80 application control with the resident Astrocade UPI and music interpreters. The released cartridge additionally implements an indexed interrupt dispatcher and a pattern-record processor.

## UPI

The release source contains 46 SYSTEM and 36 SYSSUK sites, six DO tokens and one DONT token (static source count, not execution frequency). SYSTEM emits RST $38 and an even service token; SYSSUK emits RST $38 and token+1 for inline argument retrieval. The startup stream uses INTPC, COLSET, SETOUT, RECTAN, STRDIS twice, BMUSIC and XINTC. The implementation of the service decoder resides in BIOS, not in the cartridge.

## Native Dispatch

INT2 increments COUNT modulo six, reads the active table pointer SUBV1 ($4F6D), indexes a little-endian routine address by COUNT*2, pushes MAGIC1 as a native return address and JP (HL). SUBTAB contains DVRRTN, BOMOV, OCT, FISH1, FISH2, FISH3; SUBTB2 contains DVRRTN, BOMOV, OCT, FISH4, FISH5, FISH6. LIMIT initializes SUBV1 and SUBV2 ($4F6F). OCT exchanges the pointers on each invocation. MAGIC1 restores IX/IY and alternate register context, schedules INT1 and returns. INSTAT guards object drawing. This is indexed native scheduling, rather than a sequential threaded instruction stream.

NEXPAT traverses four-byte X/Y/pattern-pointer records from BC, dispatches BIOS WRITP using OR drawing and terminates on X=$FF. PATTAB and GPTAB supply screen composition records.

## Music Interpreter

Background score entry $2C54 (MSCORE in preliminary transcription); additional entry $2D5F; silence loop $327A; sound effects HOMER, MDEAD and DING near ROM end. These are music bytecode, including NOTE3, MASTER, VOLUME, REST, LEGSTA, DSJNZ, music CALL/JUMP/RET. Z80-looking mnemonics within these streams represent interpreted commands.

DOBEEP (native routine) disables interrupts, saves voice mask from $4FD4 into MUZRET+1 and volumes from $4FD2 into $4F5B, pushes current music PC ($4FCE) onto music stack ($4FD0), installs the effect PC and updates music SP, then enables interrupts. LIMIT initializes RAM stream at $4F58 with opcode $90, mask, $B0, two volume bytes, $C9. Effects jump to MUZRET, which restores audio parameters and performs an interpreted return to the interrupted score. This is runtime-generated music bytecode and direct application manipulation of interpreter state.

The BIOS decoder confirms $91 and $C1 are valid aliases: MO1 handles exactly $90 as VOICEM, MO2 handles $91–$AF as push low nibble+1; MO41/MO43 handles $C1–$C3 as absolute jumps. Preserve these release bytes.

## Residual Data Candidates

Source annotations identify $2D5C (QUIET), $2D5D–$2D5E (00 55), $2FFC–$2FFF (00 4D 4A 4E), $381B area and $3F20–$3F6F (80-byte DEFS). These are candidates for ownership review, not established development remnants. The subsequent complete byte scan below verifies the listed regions; no execution trace was performed. The released source contains one explicit indirect JP (HL), in INT2; no separate cartridge-resident TERSE decoder was identified by this source inspection. This is a bounded source-level result, not an exhaustive binary proof.

Evidence: [released reconstruction](../src/treasdis.asm), [BIOS equates and macros](../src/HVGLIB.H), [preliminary transcription](../src/TreasPRE.asm). Original source and ROM archives remain unchanged.

## Released ROM Scan and BIOS Cross-reference

The original treasure.zip member was decompressed and all 8192 bytes scanned. Computed CRC32 $1447F854 matches the ZIP header and reference. Scan criteria: maximal printable ASCII runs of at least five bytes, repeated identical bytes of at least eight, consecutive little-endian cartridge address words of at least six on both alignments. Pointer candidates are not necessarily executable cells. The longest meaningful sequences at $2A92 and $2B60 are fish descriptors and adjacent object dispatch/diver pattern tables; $2BEC and $2C18 fall in screen pattern records. Other candidates overlap strings, graphics, music or mixed records. No recognizable TERSE source screen or development dictionary identified by these tests; this is not an exhaustive reachability proof.

SUBTAB = $2B62: $26C7 DVRRTN, $277F BOMOV, $27B5 OCT, $2871 FISH1, $2877 FISH2, $287D FISH3. SUBTB2 = $2B6E: first three identical, then $2883 FISH4, $2889 FISH5, $288F FISH6. DPTAB follows at $2B7A. These are native code pointers followed by graphics pointers, not an instruction thread.

Confirmed raw bytes: $2D5C–$2D5E F0 00 55; $2FFC–$2FFF 00 4D 4A 4E (ASCII MJN, meaning unknown); $381B–$3824 45 00 15 40 15 90 41 40 05 00 (possible graphics fragment, ownership unproven); $3F20–$3F6F all zero (80 bytes). The preceding $3F1F is also zero. Preserve all.

### BIOS Music Decoder

Reference: https://github.com/lizard43/astrocade-bios/blob/main/src/BIOS.asm#L1313-L1489 and src/BIOS.H in that repository. MO1 selects exactly $90 for voice mask. MO2 pushes (opcode AND $0F)+1 for $91–$AF. Thus $91 and $A1 push 2. MO4 handles $C0 decrement-and-branch; MO41 handles $C9 return; MO43 reads absolute target and branches for low nibble <4, otherwise pushes continuation through MO44. Thus $C1 and $C3 are valid jumps; $CD is a call. These are decoder-supported aliases, not broken instructions. Whether alias selection was deliberate is unknown. No runtime test across BIOS variants was performed.

### DOBEEP Context Injection

BIOS.H verifies MUZPC=$4FCE, MUZSP=$4FD0, PVOLAB=$4FD2, PVOLMC=$4FD3, VOICES=$4FD4, DURAT=$4FEA, PRIOR=$4FF9. MUZCPU loads HL from MUZPC and IX from MUZSP; MUZ999 writes both back. DOBEEP saves VOICES and the two preset volume bytes, pushes the previous music PC high then low on the downward music stack, substitutes effect PC and stores the new SP. MUZRET at $4F58 is generated bytecode: 90 mask B0 volAB volMC C9. Effect stream jumps into this RAM sequence; interpreted return pops the saved continuation low then high. TIMEZ invokes MUZCPU when a nonzero duration counts down to zero. DOBEEP does not explicitly save DURAT, PRIOR, oscillator or tone registers, so this is a partial context injection, not full context switching; immediate effect processing is not guaranteed. Nested effects could overwrite the shared restore operands and need dynamic qualification. No runtime trace has been performed.

Preliminary reconstruction deferred; release interpreter and BIOS behavior prioritized.
