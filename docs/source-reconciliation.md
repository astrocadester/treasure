# Original Source Reconciliation

## Evidence and Provenance

- Original developer listing: [27-page preliminary printout](Treasure_Cove_Source_Code_(Preliminary_Version).pdf), supplied by Brett Bilbrey in April 2009. Public archival copy: https://ballyalley.com/ml/ml_source/Treasure_Cove_Source_Code_(Preliminary_Version).pdf
- Preliminary transcription: https://ballyalley.com/ml/ml_source/TreasPRE.asm (archival URL; local transcription now preserved in [src/TreasPRE.asm](../src/TreasPRE.asm)).
- Archive index: https://ballyalley.com/ml/ml_source/ml_source.html
- Released reconstruction: [treasdis.asm](../src/treasdis.asm), revision .13, August 25, 2011. Header records .02 as the preliminary transcription and .10 as the first release-exact reconstruction.
- Both ROM ZIP members were decompressed and compared in this pass; sizes 4096 and 8192 bytes. Official hashes are recorded in README.
- Maintainer reports release build and MAME run passed December 11, 2026.

The preliminary ROM was assembled from the surviving historical source listing. The archival collection contains the preliminary developer listing, its 2010 transcription and the 2011 release reconstruction, which combines original source material with reverse engineering.

## Listing Boundaries

Direct visual inspection of printed pages 1–3 and 27 establishes the following:
- Page 1: original UPI system call equates and six fish vector base addresses $4E88 through $4EE2; GSTACK is $4F54.
- Page 2: boat, octopus and diver records; MSCORE=$2C54; CLEAN=$0F13; fixed references to graphics and sound beyond the surviving listing.
- Page 3: ORG $2000, autostart, RAM clearing, interrupt mode 2, stack initialization, UPI title drawing and music initialization. Printed opcodes match sampled preliminary binary bytes.
- Page 27: final pattern table terminator $FF at $2C30, PEND=$2C31, then END (source line 17640). The printed listing covers $2000–$2C30 (3121 bytes). The preliminary ROM container holds 4096 bytes. The 2011 reconstruction header records an approximate boundary of $2C52.

## Relocation Comparison

182/4096 bytes match at identical offsets (4.44%). Selected exact contiguous byte runs:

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

The comparison identifies matching non-padding byte sequences across both images. Displacement changes locate candidate instruction and data edit boundaries.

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

The fixed music pointer $2C54 refers to the background score. The preliminary listing ends at PEND=$2C31; the released cartridge contains the complete music program at the referenced address.

The release changes after the common startup at $203B: preliminary begins LD BC,$2B6C / CALL $27CB; release begins a UPI call (FF 1D...). The specific behavior needs instruction-level correlation.

## Released Runtime Correlation

The released startup uses SYSTEM INTPC, DO COLSET/SETOUT/RECTAN/STRDIS/BMUSIC and DONT XINTC. It then sets $4FEC to $FF, draws another rectangle (23,86,138,2,$55), and calls NEXPAT with PATTAB. NEXPAT reads X, Y and a little-endian pattern pointer from BC, terminates on X=$FF, and calls SYSTEM WRITP with A=$10 (OR write).

AFISH tests VBSACT in the IX vector record, calls VWRITR with its current pattern, sets VBTIMB=1 and invokes VECT with FISLIM. A latched X boundary deactivates the fish. Otherwise ANIM decrements IX+17, reloads it to 2 when zero, swaps VBOAL/VBOAH with IX+15/16, and calls VWRITR again. FISH1–FISH6 supply separate vector bases to the shared routine. The preliminary transcription supplies original developer symbols for these routines.

ERASE loads BC=CLEAN and UERASE writes zero at $4000 before LDIR from $4000 to $4001. Released CLEAN=$0EF3 clears $4000–$4EF3 inclusive (3828 bytes), exactly through the sixth 18-byte fish record. Preliminary CLEAN=$0F13 clears through $4F13 (3860 bytes). Both versions use the same clearing instructions, yielding a 32-byte difference.

INTSET writes VECTOR, sets I from its high byte and outputs the low byte to INFBK. MUSIC selects BMUSIC silence stream $327A or background $2C54 using MR/MS keyboard bits. These routines provide independent application examples for BIOS graphics, vector and music services.

Both source versions establish the FPULL polling change: the release repeats FISHW on each polling iteration; the preliminary version calls FISHW before entering the PULLED loop.

Bally Alley's contemporary update archive (https://ballyalley.com/whats_new_%28archive%29.html) corroborates the 2010 report of a hang in WRITP after the call at $27DE and Degler's stack-overwrite hypothesis. Degler proposed stack overwrite as the explanation for the reported behavior.

## Original Developer Vocabulary

The maintainer supplied src/TreasPRE.asm (Git blob 44f7998da2d2159489d99df0d83ee91fb2bc39c3). Its appended history identifies revision .02, March 3, 2010, and records that handwritten changes were excluded and HALT/POP labels were changed to HALT1/POP1. The transcription preserves the developer vocabulary alongside the recorded transcription edits.

| Preliminary | Released reconstruction | Interpretation |
| --- | --- | --- |
| SCROLL ($4F56) | SCROL | Same RAM cell |
| VBMR ($4FA3) | VBMREG | Diver vector base |
| VBXCK / VBYCK | VBMREG+VBXCHK / VBMREG+VBYCHK | Absolute field vs base plus offset |
| EXIT ($02) | XINTC | Same UPI token |
| MSCORE ($2C54) | L2C54 | Original music score name survives in preliminary source |
| NULL | L327A | Silence stream entry |
| DO | DO_1 | Idle loop label |
| B2 | B_2 | Label spelling |
| MAGIC | MAGIC1 | Label spelling |

AFISH, ANIM, NOSWAP, FISH1–FISH6, PHONE, NEXPAT, ERASE, UERASE, INTSET, FPULL, PULLED, SCODIS, MUSIC and STARTM all occur in the preliminary source. AFISH uses raw IX offsets 1,2,7,13,14,15,16,17; released source introduces HVGLIB field equates for the standard vector portion, retaining the animation extension. RST $38 / DB VWRITR or VECT becomes SYSTEM VWRITR or VECT. The active bit (7), boundary latch bit (3), timer value (1), pattern swap and six vector bases are preserved. INTSET and NEXPAT likewise retain their instruction sequence apart from symbolic port/UPI notation.

Confirmed changes:
- ERASE uses identical instructions in both files; CLEAN changes from $0F13 to $0EF3, reducing the clear range by 32 bytes and ending at $4EF3 in release.
- FPULL/PULLED: preliminary JR NZ,PULLED becomes JR NZ,FPULL, repeating FISHW while polling.
- GSTART: preliminary begins CALL ERASE; release begins POP HL, LD HL,MUINT, CALL INTSET, then adds a C-key credits display path before common initialization. POP HL removes the outstanding return address on the title-interrupt path.
- Startup: preliminary proceeds directly from setting $4FEC to loading PATTAB and calling NEXPAT. Release inserts an additional RECTAN call at X=23,Y=86,W=138,H=2,color=$55.
- MUSIC and STARTM retain keyboard bit tests; preliminary NULL is an inline silence stream ($E1,1,JP NULL), while release points to $327A. MSCORE remains at $2C54.
- Preliminary vector fields use absolute DEFL expressions (VBMR+offset). HVGLIB.H defines relative offsets, which the released source combines with vector base addresses.

The preliminary transcription ends with PEND DEFL $ and END, followed by its historical revision notes. The release build and MAME execution passed on December 11, 2026; the preliminary ROM is preserved as an archival reference.
