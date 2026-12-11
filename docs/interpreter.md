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

Existing source annotations identify $91 as a repeat-count opcode (conventional $A1) and $C1 as a music jump (conventional $C3). Preserve these release bytes; BIOS decoder alias semantics require independent confirmation.

## Residual Data Candidates

Source annotations identify $2D5C (QUIET), $2D5D–$2D5E (00 55), $2FFC–$2FFF (00 4D 4A 4E), $381B area and $3F20–$3F6F (80-byte DEFS). These are candidates for ownership review, not established development remnants. No independent ROM byte scan or execution trace was performed in this pass. The released source contains one explicit indirect JP (HL), in INT2; no separate cartridge-resident TERSE decoder was identified by this source inspection. This is a bounded source-level result, not an exhaustive binary proof.

Evidence: [released reconstruction](../src/treasdis.asm), [BIOS equates and macros](../src/HVGLIB.H), [preliminary transcription](../src/TreasPRE.asm). Original source and ROM archives remain unchanged.
