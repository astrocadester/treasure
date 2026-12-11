# Original Source Reconciliation

## Evidence and Provenance

- Original developer listing: [27-page preliminary printout](Treasure_Cove_Source_Code_(Preliminary_Version).pdf), supplied by Brett Bilbrey in April 2009. Public archival copy: https://ballyalley.com/ml/ml_source/Treasure_Cove_Source_Code_(Preliminary_Version).pdf
- Preliminary transcription: https://ballyalley.com/ml/ml_source/TreasPRE.asm (archival URL; local transcription now preserved in [src/TreasPRE.asm](../src/TreasPRE.asm)).
- Archive index: https://ballyalley.com/ml/ml_source/ml_source.html
- Released reconstruction: [treasdis.asm](../src/treasdis.asm), revision .13, August 25, 2011. Header records .02 as the preliminary transcription and .10 as the first release-exact reconstruction.
- Both ROM ZIP members were decompressed and compared in this pass; sizes 4096 and 8192 bytes. Official hashes are recorded in README.
- Maintainer reports release build and MAME run passed December 11, 2026.

The preliminary ROM is a modern assembly of incomplete historical source, not an independently recovered period EPROM. The final developer source is not known to survive in the cited archive. The reconstruction combines original source material and later reverse engineering.

## Listing Boundaries

Direct visual inspection of printed pages 1–3 and 27 establishes the following:
- Page 1: original UPI system call equates and six fish vector base addresses $4E88 through $4EE2; GSTACK is $4F54.
- Page 2: boat, octopus and diver records; MSCORE=$2C54; CLEAN=$0F13; fixed references to graphics and sound beyond the surviving listing.
- Page 3: ORG $2000, autostart, RAM clearing, interrupt mode 2, stack initialization, UPI title drawing and music initialization. Printed opcodes match sampled preliminary binary bytes.
- Page 27: final pattern table terminator $FF at $2C30, PEND=$2C31, then END (source line 17640). The actual listing covers $2000–$2C30 (3121 bytes), not the entire 4096-byte container. The reconstruction header's approximate $2C52 boundary must not be treated as the original listing address.

## Relocation Comparison

182/4096 bytes match at identical offsets (4.44%). Selected exact contiguous runs (not instruction-boundary proof):

| Preliminary | Release | Bytes | Displacement |
| --- | --- | ---: | ---: |
| $207F | $2086 | 97 | +7 |
| $223B | $2272 | 192 | +55 |
| $24B5 | $24EE | 128 | +57 |
| $25F7 | $2630 | 115 | +57 |
| $26D3 | $270C | 98 | +57 |
| $27FF | $2835 | 95 | +54 |
| $294D | $29A8 | 75 | +91 |
| $2B57 | $2B79 | 218 | +34 |

The matches use exact byte sequences across both images, not a relocation-aware instruction decoder. Repeated zero-filled areas are excluded from the table; matching padding does not establish source lineage. Displacement changes identify candidate edit boundaries for subsequent instruction and data analysis.

## Confirmed Startup Changes

| Field | Preliminary | Release | Evidence |
| --- | --- | --- | --- |
| Autostart | JP $2003 | JP $2003 | ROM $2000, listing p3 |
| Stack | $4F54 | $4F53 | ROM $2011 LD SP, listing p1/p3 |
| Initial palette pointer | $29AD | $3131 | ROM $2017, listing p3 ZERO |
| TREAS string pointer | $2A8F | $32F7 | ROM $2027, listing p3 |
| COVE string pointer | $2A98 | $3A67 | ROM $202D, listing p3 |
| Music stack | $4FB8 | $4FB8 | ROM $2030 |
| Music score | $2C54 | $2C54 | ROM $2033, listing p2/p3 |
| CLEAR length equate | $0F13 | $0EF3 | listing p2 vs reconstructed ASM |

The fixed music pointer is particularly informative: $2C54 lies beyond PEND in the preliminary listing, but is populated by a music program in the release. This is an incomplete source archive rather than evidence that the original game lacked music.

The release changes after the common startup at $203B: preliminary begins LD BC,$2B6C / CALL $27CB; release begins a UPI call (FF 1D...). The specific behavior needs instruction-level correlation.

## Next Pass

Retrieve the preliminary transcription, verify its generated ROM against treasurep.zip, retain its provenance separately, and compare original labels and source statements against the released reconstruction. Inspect remaining listing pages, then qualify relocation boundaries using labeled code and data. Investigate startup pattern rendering changes, RAM clear length and stack adjustment, and the missing graphics/music region. No source edits were made during this pass.

## Pass 2 — Released Runtime Correlation

The released startup uses SYSTEM INTPC, DO COLSET/SETOUT/RECTAN/STRDIS/BMUSIC and DONT XINTC. It then sets $4FEC to $FF, draws another rectangle (23,86,138,2,$55), and calls NEXPAT with PATTAB. NEXPAT reads X, Y and a little-endian pattern pointer from BC, terminates on X=$FF, and calls SYSTEM WRITP with A=$10 (OR write).

AFISH tests VBSACT in the IX vector record, calls VWRITR with its current pattern, sets VBTIMB=1 and invokes VECT with FISLIM. A latched X boundary deactivates the fish. Otherwise ANIM decrements IX+17, reloads it to 2 when zero, swaps VBOAL/VBOAH with IX+15/16, and calls VWRITR again. FISH1–FISH6 supply separate vector bases to the shared routine. Individual symbol provenance requires the preliminary transcription.

ERASE loads BC=CLEAN and UERASE writes zero at $4000 before LDIR from $4000 to $4001. Released CLEAN=$0EF3 clears $4000–$4EF3 inclusive (3828 bytes), exactly through the sixth 18-byte fish record. Preliminary CLEAN=$0F13 would clear through $4F13 (3860 bytes) if the implementation is unchanged. The difference is 32 bytes; the motivation remains unverified.

INTSET writes VECTOR, sets I from its high byte and outputs the low byte to INFBK. MUSIC selects BMUSIC silence stream $327A or background $2C54 using MR/MS keyboard bits. These routines provide independent application examples for BIOS graphics, vector and music services.

The release source notes FPULL calls FISHW before polling the trigger; its final JR NZ targets FPULL whereas the preliminary source targeted PULLED. This is an annotator-reported behavioral change, not independently verified against the transcription.

Bally Alley's contemporary update archive (https://ballyalley.com/whats_new_%28archive%29.html) corroborates the 2010 report of a hang in WRITP after the call at $27DE and Degler's stack-overwrite hypothesis. This is not a proven root cause.

The transcription link was confirmed again from https://www.ballyalley.com/ml/ml_source/ml_source.html; direct retrieval with both host variants and following the archive link failed. No preliminary assembly, byte-exact rebuild or full symbol-aware comparison was performed in this pass. Released source and both ROM archives remain unchanged. The README memory map now uses the Coloring Book visual format and selective ROM landmarks.

## Pass 3 — Preliminary Transcription Comparison

The maintainer supplied src/TreasPRE.asm (Git blob 44f7998da2d2159489d99df0d83ee91fb2bc39c3). Its appended history identifies revision .02, March 3, 2010, and records that handwritten changes were excluded and HALT/POP labels were changed to HALT1/POP1. Preserve the file unchanged. Original-name attribution below means attested in this transcription, subject to those qualifications.

| Preliminary | Released reconstruction | Interpretation |
| --- | --- | --- |
| SCROLL ($4F56) | SCROL | Same RAM cell |
| VBMR ($4FA3) | VBMREG | Diver vector base |
| VBXCK / VBYCK | VBMREG+VBXCHK / VBMREG+VBYCHK | Absolute field vs base plus offset |
| EXIT ($02) | XINTC | Same UPI token |
| MSCORE ($2C54) | L2C54 | Original music score name survives in preliminary source |
| NULL | L327A | Silence stream moved; byte equivalence not established |
| DO | DO_1 | Idle loop label |
| B2 | B_2 | Label spelling |
| MAGIC | MAGIC1 | Label spelling |

AFISH, ANIM, NOSWAP, FISH1–FISH6, PHONE, NEXPAT, ERASE, UERASE, INTSET, FPULL, PULLED, SCODIS, MUSIC and STARTM all occur in the preliminary source. AFISH uses raw IX offsets 1,2,7,13,14,15,16,17; released source introduces HVGLIB field equates for the standard vector portion, retaining the animation extension. RST $38 / DB VWRITR or VECT becomes SYSTEM VWRITR or VECT. The active bit (7), boundary latch bit (3), timer value (1), pattern swap and six vector bases are preserved. INTSET and NEXPAT likewise retain their instruction sequence apart from symbolic port/UPI notation.

Confirmed changes:
- ERASE uses identical instructions in both files; CLEAN reduction from $0F13 to $0EF3 unconditionally reduces the clear range by 32 bytes, ending at $4EF3 in release.
- FPULL/PULLED: preliminary JR NZ,PULLED becomes JR NZ,FPULL, repeating FISHW while polling.
- GSTART: preliminary begins CALL ERASE; release begins POP HL, LD HL,MUINT, CALL INTSET, then adds a C-key credits display path before common initialization. POP HL discards the outstanding return address on the title-interrupt path; verify stack behavior dynamically.
- Startup: preliminary proceeds directly from setting $4FEC to loading PATTAB and calling NEXPAT. Release inserts an additional RECTAN call at X=23,Y=86,W=138,H=2,color=$55.
- MUSIC and STARTM retain keyboard bit tests; preliminary NULL is an inline silence stream ($E1,1,JP NULL), while release points to $327A. MSCORE remains at $2C54.
- Preliminary vector fields use absolute DEFL expressions (VBMR+offset). HVGLIB.H defines relative offsets; do not substitute these globally without preserving addressing mode.

The preliminary text ends with PEND DEFL $ and END, followed by non-assembly historical prose. A separate verification build must isolate the input through END if required by the assembler, without modifying the archival file. The historical build claim is not a fresh verification against treasurep.zip. No assembler or MAME execution was performed in this connector pass. Next: assemble preliminary input with bundled zmac, establish actual emitted end and padding, compare 4096-byte reference and correlate listing addresses. No release source or ROM modifications.
