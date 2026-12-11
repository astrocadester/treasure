;*******************************************************************************
; TREASURE COVE (1983)
;*******************************************************************************
; Underwater treasure exploration game for the Bally Astrocade.
;
; Developer : Spectre Systems
; Designers : Brett Bilbrey, Marion Nalepa, Michael Toth
; Publisher : Esoterica / Spectrecade
; Music     : George Moses (arrangement)
; CPU       : Zilog Z80
; Software  : Native Z80, Astrocade UPI and music interpreters
;
; Based on the 2011 reconstruction by Adam Trionfo and Richard C. Degler
; and the surviving original developer listing and 2010 transcription.
; Historical sources are preserved in src/original/.
;*******************************************************************************

        INCLUDE "HVGLIB.H"               ; Home Video Game Library

; OTHER EQUATES (BYTE VALUES)
NUMFIS       EQU   26                    ; Number of fish descriptors
DMAX         EQU   10                    ; Maximum diver animation frame index/count
SNDCLR       EQU   $74                   ; Sand color
GREEN        EQU   $CC                   ; Green palette value
BLUE         EQU   $F8                   ; Blue palette value
BLACK        EQU   $00                   ; Black palette value
OYSPD        EQU   10                    ; Octopus vertical speed
BDELT        EQU   $45                   ; Boat movement delta
CLEAN        EQU   $0EF3                 ; LDIR count; clear $4000–$4EF3 inclusive
FLOAT        EQU   $0015                 ; Diver buoyancy factor

; RAM STORAGE EQUATES

; for FISH 1 to 6
; Fish records extend the BIOS vector with an alternate pattern at +15/+16 and animation countdown at +17.
VECT1        EQU   $4E88                 ; First of six 18-byte fish vector records
VECT2        EQU   $4E9A
VECT3        EQU   $4EAC
VECT4        EQU   $4EBE
VECT5        EQU   $4ED0
VECT6        EQU   $4EE2
GSTACK       EQU   $4F53                 ; Game stack
CONVRT       EQU   $4F55                 ; BCD conversion workspace
SCROL        EQU   $4F56                 ; Title color cycling value
MUZRET       EQU   $4F58                 ; Generated six-byte music restoration program
INSTAT       EQU   $4F5E                 ; Object drawing guard
BONTOT       EQU   $4F5F                 ; Three-byte bonus total
LEVSCO       EQU   $4F62                 ; Three-byte level score
IYSAVE       EQU   $4F65                 ; Saved player record pointer
ANISPD       EQU   $4F67                 ; Diver animation speed
OXSTAT       EQU   $4F68                 ; Oxygen timer status
TIMER        EQU   $4F69                 ; Oxygen countdown; reload 20
OXCONT       EQU   $4F6A                 ; Remaining oxygen, 100 to 0
OCT3         EQU   $4F6B                 ; Octopus animation pattern pointer
SUBV1        EQU   $4F6D                 ; Active object dispatch table pointer
SUBV2        EQU   $4F6F                 ; Alternate object dispatch table pointer
OCTPAT       EQU   $4F71                 ; Current octopus pattern pointer
OCT2         EQU   $4F73                 ; Octopus animation pattern pointer
OCTANI       EQU   $4F75                 ; Octopus animation countdown
CMF          EQU   $4F76                 ; Fish selection state
TCOUNT       EQU   $4F77                 ; Treasure count
SAVEBC       EQU   $4F78                 ; Saved BC
TTAB         EQU   $4F7A                 ; Four temporary words
ANIMAT       EQU   $4F82                 ; Diver animation counter
VECLIM       EQU   $4F83                 ; Vector limit table pointer
DELTA        EQU   $4F85                 ; Diver movement delta
DIVER        EQU   $4F87                 ; Current diver pattern pointer
BOMAG        EQU   $4F89                 ; Boat vector block
BOSTAT       EQU   BOMAG+VBSTAT
BOTIME       EQU   BOMAG+VBTIMB
BODXL        EQU   BOMAG+VBDXL
BODXH        EQU   BOMAG+VBDXH
BOXL         EQU   BOMAG+VBXL
BOXH         EQU   BOMAG+VBXH
BOXCK        EQU   BOMAG+VBXCHK
BODYL        EQU   BOMAG+VBDYL
BODYH        EQU   BOMAG+VBDYH
BOYL         EQU   BOMAG+VBYL
BOYH         EQU   BOMAG+VBYH
BOYCK        EQU   BOMAG+VBYCHK
OMAG         EQU   $4F96                 ; Octopus vector block
OSTAT        EQU   OMAG+VBSTAT
OTIME        EQU   OMAG+VBTIMB
ODXL         EQU   OMAG+VBDXL
OXH          EQU   OMAG+VBXH
OXCK         EQU   OMAG+VBXCHK
ODYL         EQU   OMAG+VBDYL
OYH          EQU   OMAG+VBYH
OYCK         EQU   OMAG+VBYCHK
VBMREG       EQU   $4FA3                 ; Diver vector block
MSTACK       EQU   $4FB8                 ; Music stack
PBLOCK       EQU   $4FBA                 ; Four five-byte player records
PLAY1        EQU   PBLOCK                ; Player 1 record
PLAY2        EQU   $4FBF
PLAY3        EQU   $4FC4
PLAY4        EQU   $4FC9

NUMPLA       EQU   NUMPLY                ; Player count
NUMDIV       EQU   ENDSCR                ; Diver count
SWAP         EQU   NUMDIV
CPP          EQU   $4FF5                 ; Current Player Port ($10 to $13)
PIN          EQU   $4FF6
COUNT        EQU   $4FFB
DINDEX       EQU   $4FFC
VECTOR       EQU   $4FFD

        ORG FIRSTC                       ; FIRST address in Cartridge

        JP CARTRIDGE_START               ; Autostart "Treasure Cove"

; First Byte of "Treasure Cove" Program
; Initialize $4000-$4FFF to all zeros

; Clear cartridge RAM, initialize interrupts and construct the title screen.
CARTRIDGE_START:
        LD HL,$4000                      ; Source for LDIR
        LD DE,$4001                      ; Destination for LDIR
        LD BC,$0FFF                      ; Counter for LDIR
        LD (HL),L                        ; Load L ($00) into 16384
        LDIR

        IM 2                             ; Set Interrupt Mode 2 Condition
        LD SP,GSTACK

        SYSTEM INTPC                     ; UPI INTerPret with Context create

        DO COLSET                        ; UPI COLors SET
        DW $3131                         ; ... Address of Color Table

        DO SETOUT                        ; UPI SET some OUTput ports
        DB 95*2                          ; ... Set VERBL (Port $0A) VERtical Blanking Line
        DB 26                            ; ... Set HORCB (Port $09) HORizontal Color Boundary
        DB 0                             ; ... Set INMOD (Port $0E) INterrupt MODe

        DO RECTAN                        ; UPI paint a RECTANgle
        DB 0                             ; ... X Coordinate
        DB 87                            ; ... Y Coordinate
        DB 160                           ; ... X Size (Width)
        DB 8                             ; ... Y Size (Height)
        DB $55                           ; ... Color Mask to Write Rectangle with

        DO STRDIS                        ; UPI STRing DISplay
        DB 38                            ; ... X Coordinate
        DB 1                             ; ... Y Coordinate
        DB 01001100B                     ; ... Options (2x2 Pixels, Color=3 on Color=0)
        DW TREAS                         ; ... String "TREASURE"

        DO STRDIS                        ; UPI STRing DISplay
        DB 92                            ; ... X Coordinate
        DB 16                            ; ... Y Coordinate
        DB 01001100B                     ; ... Options (2x2 Pixels, Color=3 on Color=0)
        DW COVE                          ; ... String "COVE"

        DO BMUSIC                        ; UPI Begin playing MUSIC
        DW MSTACK                        ; ... Music Stack Pointer
        DB $FC                           ; ... Setup Voices, Use Tone A, B and C
        DW MSCORE                        ; ... Score Address for BACKGROUND music

        DONT XINTC                       ; UPI eXit INTerpreter with Context

        LD A,$FF
        LD ($4FEC),A
        SYSSUK RECTAN                    ; UPI paint a RECTANgle
        DB 23                            ; ... X
        DB 86                            ; ... Y
        DB 138                           ; ... Width
        DB 2                             ; ... Height
        DB $55                           ; ... Color

        LD BC,PATTAB                     ; Table of Patterns
        CALL NEXPAT                      ; do Draw ALL PATterns [not First Diver Pat !!]
        LD DE,L286E
        LD HL,$3000                      ; First Diver Pattern
        LD (DIVER),HL
        LD A,10
        LD (ANISPD),A
        CALL STADIV                      ; Start the Diver
        SYSSUK COLSET                    ; UPI COLors SET
        DW TITCOL                        ; ... Table Address

        LD HL,$0020                      ; Setup Diver Vector
        LD (DELTA),HL
        LD A,9
        LD (PIN),A
        LD HL,TITLIM
        LD (VECLIM),HL
        LD A,170                         ; Interrupt Line Number
        OUT (INLIN),A                    ; Port $F, write INterrupt LINe
        LD A,3
        LD (SCROL),A                     ; init SCROlling colors to GRAY
        LD HL,TITIES
        LD (SWAP),HL
        LD A,8
        OUT (INMOD),A                    ; Port $E, write INterrupt MODe
        LD HL,TIT1
        CALL INTSET
DO_1:
        JR DO_1                          ; loop "FOREVER"

; Cycle the title palette and schedule the diver update.
TIT1:
        LD A,(SCROL)
        ADD A,8
        LD (SCROL),A
        LD B,57
CYCLE:
        ADD A,$8
        OUT (COL3R),A                    ; Port $3, COLor 3 Right
        OUT (COL3L),A                    ; Port $7, COLor 3 Left
        OUT (COL3R),A                    ; Port $3, COLor 3 Right
        OUT (COL3L),A                    ; Port $7, COLor 3 Left
        OUT (COL3R),A                    ; Port $3, COLor 3 Right
        OUT (COL3L),A                    ; Port $7, COLor 3 Left
        OUT (COL3R),A                    ; Port $3, COLor 3 Right
        OUT (COL3L),A                    ; Port $7, COLor 3 Left
        DJNZ CYCLE
        LD A,BLACK
        OUT (COL3R),A                    ; Port $3, COLor 3 Right
        OUT (COL3L),A                    ; Port $7, COLor 3 Left
        CALL STIMER                      ; Seconds and music TIMER
        LD A,(VBMREG+VBXCHK)
        BIT VBCLAT,A
        JR Z,YCHEK
        LD A,1
        LD (VBMREG+VBXCHK),A
        LD A,(PIN)
        XOR 12
        LD (PIN),A
        LD HL,(SWAP)
        LD DE,(VECLIM)
        LD (SWAP),DE
        LD (VECLIM),HL
YCHEK:
        LD A,(VBMREG+VBYCHK)
        BIT VBCLAT,A
        JR Z,SET2
        LD A,$01
        LD (VBMREG+VBYCHK),A
        LD A,(PIN)
        XOR 3
        LD (PIN),A
SET2:
        LD HL,TIT2
        LD (VECTOR),HL
        LD A,80
        OUT (INLIN),A                    ; Port $F, write INterrupt LINe
        EI
        RET

; Update the title-screen diver and schedule the input check.
TIT2:
        CALL DVRRTN
        LD HL,TIT3
        LD (VECTOR),HL
        LD A,186
        OUT (INLIN),A                    ; Port $F, write INterrupt LINe
        EI
        RET

; Update title colors, music controls and start input.
TIT3:
        LD A,SNDCLR
        OUT (COL0R),A                    ; Port $0, Set COLor 0 Right
        OUT (COL0L),A                    ; Port $4, Set COLor 0 Left
        CALL MUSIC                       ; do Check MR/MS for Off/On
        IN A,(SW0)                       ; read SWitch bank 0 for player 1 hand control
        AND A
        JR NZ,GSTART
        IN A,(KEY0)                      ; KEYboard column 0 (right side)
        AND A
        JR NZ,GSTART
        IN A,(KEY1)                      ; KEYboard column 1 (center right)
        AND A
        JR NZ,GSTART
        IN A,(KEY2)                      ; KEYboard column 2 (center left)
        CP $03                           ; [is none, 'MS' or 'UpArrow' pressed?]
        JP M,W1
        AND A                            ; [is any-other in that column pressed?]
        JR NZ,GSTART
W1:
        IN A,(KEY3)                      ; KEYboard column 3 (left side)
        CP $01                           ; [is 'C' pressed?]
        JP Z,GSTART
        CP $03                           ; [is none, 'MR' or 'C' pressed?]
        JP M,W2
        AND A                            ; [is any-other in that column pressed?]
        JR NZ,GSTART
W2:
        LD HL,TIT1
        LD (VECTOR),HL
        LD A,$00
        OUT (INLIN),A                    ; Port $F, write INterrupt LINe
        LD B,$FF
WAITER:
        NOP
        DJNZ WAITER
        LD A,GREEN
        OUT (COL0R),A                    ; Port $0, Set COLor 0 Right
        OUT (COL0L),A                    ; Port $4, Set COLor 0 Left
        EI
        RET

; Enter player setup; display designer credits when requested.
GSTART:
        POP HL
        LD HL,MUINT
        CALL INTSET
        IN A,(KEY3)                      ; KEYboard column 3 (left side)
        CP $01                           ; [is 'C' key NOT pressed?]
        JR NZ,START_PLAYER_SETUP
        CALL ERASE
        SYSSUK STRDIS                    ; UPI STRing DISplay
        DB 25                            ; ... X = 25
        DB 20                            ; ... Y = 20
        DB $0C                           ; ... Options
        DW DESIGN                        ; ... String Address of "DESIGNED BY:"

WAIT_CREDITS_KEY:
        IN A,(KEY3)                      ; KEYboard column 3 (left side)
        AND A
        JR Z,WAIT_CREDITS_KEY            ; [loop until any key in that column pressed]
START_PLAYER_SETUP:
        CALL ERASE
        SYSSUK COLSET                    ; UPI COLors SET
        DW PSCOL                         ; ... Table Address

        SYSSUK SETOUT                    ; UPI SET some OUTput ports
        DB 183                           ; ... VERBL*2 = 183
        DB 41                            ; ... HORCB/4 = 41
        DB 8                             ; ... INMOD = 8
        LD A,$FF
        LD ($4FEC),A
        SYSTEM ACTINT                    ; UPI ACTivate sub timer

        LD DE,LOGO
NOGOOD:
        SYSSUK GETPAR                    ; UPI GET game PARameter from user
        DW PROMPT                        ; ... Prompt Address
        DB 1                             ; ... Digits
        DW NUMPLA                        ; ... Parameter Address

        LD A,(NUMPLA)
        AND A
        JR Z,NOGOOD
        CP 5
        JP P,NOGOOD
        LD DE,LOGO2
        SYSSUK GETPAR                    ; UPI GET game PARameter from user
        DW DPRMPT                        ; ... Prompt Address
        DB 1                             ; ... Digits
        DW NUMDIV                        ; ... Parameter Address

        LD A,(NUMDIV)
        AND A
        JR NZ,OK
        LD A,4
        LD ($4F57),A
OK:
        LD (NUMDIV),A
        CALL ERASE
        LD A,186                         ; [show 93 pixel-lines]
        OUT (VERBL),A
        LD A,$EC                         ; [HORizontal=44 bytes, Border Color=3]
        OUT (HORCB),A
        LD DE,$0004
        LD A,(NUMPLA)
        LD B,A
        LD A,(NUMDIV)
        LD HL,PBLOCK+3
INIT:
        LD (HL),A
        INC HL
        LD (HL),1
        ADD HL,DE
        DJNZ INIT
ONE:
        LD BC,$100
TWO:
        SYSSUK COLSET                    ; UPI COLors SET
        DW BANDW                         ; ... Table Address

        LD A,B
        LD HL,PLATAB-2
        SYSTEM INDEXW                    ; UPI INDEX Word by A

        NOP
        PUSH DE
        POP IY
        LD (IYSAVE),DE
        LD A,15
        ADD A,B
        LD (CPP),A
        LD HL,MUINT
        CALL INTSET
        LD A,(IY+3)
        AND A
        JR NZ,LIVING
        INC C
        LD A,4
        CP C
        JP Z,GAMEND
        JR SKIPLA

LIVING:
        LD (SAVEBC),BC
        LD A,44                          ; [HORiz. split=44, Color of Border=0]
        OUT (HORCB),A
        SYSSUK STRDIS                    ; UPI STRing DISplay
        DB $20                           ; ... X
        DB 20                            ; ... Y
        DB 4                             ; ... Options
        DW PLAYUP                        ; ... String Address

        LD A,$30
        OR B
        LD C,4
        LD DE,$1459
        SYSTEM CHRDIS                    ; UPI CHaRacter DISplay

        CALL ADDERL
        CALL SCODIS
        XOR A
        LD ($4F76),A
        CALL FPULL                       ; In the preliminary source this CALLed PULLED
        LD HL,DUMMY
        CALL INTSET
WAIT:
        JR WAIT

CONTNU:
        DI
        POP HL                           ; Throw Away Dummy Return Value
        CALL ERASE
        SYSSUK COLSET                    ; UPI COLors SET
        DW TOPCOL                        ; ... Address of Color Table

        JR PLOOP

RETURN:
        CALL FPULL
DRET:
        LD B,180
HALT1:
        HALT
        DJNZ HALT1
        LD HL,MUINT
        CALL INTSET
        CALL ERASE
        LD BC,(SAVEBC)
SKIPLA:
        INC B
        LD A,5
        CP B
        JP Z,ONE
        JP TWO

PLOOP:
        LD A,1
        LD (INSTAT),A
        LD HL,INT1
        CALL INTSET
        SYSSUK RECTAN                    ; UPI paint a RECTANgle
        DB 0                             ; ... X
        DB 0                             ; ... Y
        DB 160                           ; ... Width
        DB 10                            ; ... Height
        DB $FF                           ; ... Color

        SYSSUK RECTAN                    ; UPI paint a RECTANgle
        DB $00                           ; ... X
        DB $58                           ; ... Y
        DB $A0                           ; ... Width
        DB $06                           ; ... Height
        DB $55                           ; ... Color

        LD BC,GPTAB
        CALL NEXPAT                      ; do Draw ALL PATterns
        SYSSUK RECTAN                    ; UPI paint a RECTANgle
        DB 23                            ; ... X
        DB 86                            ; ... Y
        DB 138                           ; ... Width
        DB 2                             ; ... Height
        DB $55                           ; ... Color

        SYSSUK WRITP                     ; UPI WRITe with Pattern size
        DB 24                            ; ... X
        DB 87                            ; ... Y
        DB $10                           ; ... Magic
        DW OXYGEN_LABEL_PATTERN          ; ... "OXY" Patten Address

        LD B,4
        PUSH HL
        PUSH AF
POP1:
        POP AF
        POP HL
REPEAT:
        SYSSUK RANGED                    ; UPI RANGED random number
        DB 26                            ; ... Cutoff = 26

        LD E,A
        LD D,0
        LD HL,$4C86
        ADD HL,DE
        PUSH HL
        LD E,$50
        ADD HL,DE
        PUSH AF
        LD A,(HL)
        AND 60
        CP 60
        JR Z,POP1
        POP AF
        SLA A
        SLA A
        ADD A,24
        LD E,A
        LD D,82
        LD HL,TREASURE_PATTERN           ; Treasure Pattern
        LD A,$10
        SYSTEM WRITP                     ; UPI WRITe with Pattern size

        LD HL,TTAB-2
        LD A,B
        SYSTEM INDEXW                    ; UPI INDEX Word by A

        POP DE
        LD (HL),E
        INC HL
        LD (HL),D
        DJNZ REPEAT
        LD A,$20
        LD (OMAG),A
        LD (BOMAG),A
        LD A,$80
        LD (OSTAT),A
        LD (BOSTAT),A
        LD A,1
        LD (BOXCK),A
        LD A,3
        LD (OXCK),A
        LD (OYCK),A
        LD HL,BDELT
        LD (BODXL),HL
        SYSSUK RANGED                    ; UPI RANGED random number
        DB 100                           ; ... Cutoff = 100

        ADD A,30
        LD (BOXH),A
        SYSSUK VWRITR                    ; UPI Vector WRITe Relative
        DW BOMAG                         ; ... Vector Block
        DW BOAT_PATTERN                  ; ... Address of Boat Pattern

        XOR A
        LD (OMAG+4),A
        LD (OMAG+5),A
        LD (OMAG+9),A
        LD (OMAG+10),A
        LD (VBMREG+VBSTAT),A
        LD (TCOUNT),A
        SYSTEM RANGED                    ; UPI RANGED random number

        LD (ODXL),A
        LD A,OYSPD
        LD (ODYL),A
        SYSSUK RANGED                    ; UPI RANGED random number
        DB 60                            ; ... Cutoff = 60

        ADD A,40
        LD (OXH),A
        LD A,66
        LD (OYH),A
        SYSSUK VWRITR                    ; UPI Vector WRITe Relative
        DW OMAG                          ; ... Vector Block = 20374
        DW OCTOPUS_ALT                   ; ... Address of Octopus Pattern

        LD HL,OCTOPUS_ALT
        LD (OCTPAT),HL
        LD HL,$3999
        LD (OCT2),HL
        LD HL,OCTP3
        LD (OCT3),HL
        LD A,5
        LD (OCTANI),A
        LD A,(IY+4)
        INC A
        INC A
        CP 7
        JP M,LIMIT
        LD A,6

; Initialize the sound-effect return stream and object dispatch tables.
LIMIT:
        LD (CMF),A
        LD A,$90                         ; SETUP BEEP
        LD (MUZRET),A
        LD A,$B0
        LD (MUZRET+2),A
        LD A,$C9
        LD (MUZRET+5),A
        LD HL,SUBTAB
        LD (SUBV1),HL
        LD HL,SUBTB2
        LD (SUBV2),HL
        LD DE,BONTOT
        CALL DESET
        XOR A
        LD (INSTAT),A
HOME:
        CALL FIS
HEREIS:
        LD A,100
        LD (OXCONT),A
        LD A,1
        LD (INSTAT),A
        SYSSUK RECTAN                    ; UPI paint a RECTANgle
        DB 37                            ; ... X
        DB 88                            ; ... Y
        DB 102                           ; ... Width
        DB 3                             ; ... Height
        DB $FF                           ; ... Color

        SYSSUK RECTAN                    ; UPI paint a RECTANgle
        DB 38                            ; ... X
        DB 89                            ; ... Y
        DB 100                           ; ... Width
        DB 1                             ; ... Height
        DB 0                             ; ... Color

        XOR A
        LD (INSTAT),A
        CALL FPULL
HITIS:
        CALL FISHW
        XOR A
        LD (OXSTAT),A
        LD A,(CPP)                       ; GET CURRENT PLAYER PORT
        LD C,A
        IN A,(C)
        BIT CHTRIG,A                     ; IS TRIGGER PULLED?
        JR Z,HITIS                       ; NOPE, WAIT
        LD A,(BOMAG)
        LD E,A
        LD A,(BOXH)
        BIT 6,E
        JR Z,LOAD
        LD E,A
        LD A,138
        SUB E
LOAD:
        LD E,A
        LD D,10                          ; Y START POSITION
        LD HL,GAMLIM
        LD (VECLIM),HL                   ; SET VECTOR LIMIT TABLE
        LD HL,$3000
        LD (DIVER),HL
        XOR A
        LD (ANIMAT),A
        CALL STADIV                      ; START DIVER
TWATCH:
        CALL MOVDIV
        LD A,(VBMREG+VBSTAT)
        CP 1
        JP Z,DRET
        LD B,4
DITTO:
        LD A,B
        LD HL,TTAB-2
        SYSTEM INDEXW                    ; UPI INDEX Word by A

        XOR A
        SUB E
        JR Z,GONE
        LD A,(DE)
        AND A
        JR NZ,GOTIT
GONE:
        DJNZ DITTO
        JR TWATCH

GOTIT:
        XOR A
        LD (HL),A
        LD A,E
        SLA A
        SLA A
        LD E,A
        LD D,82
        LD HL,TREASURE_PATTERN
        LD A,1
        LD (INSTAT),A
        LD A,$20
        SYSTEM WRITP                     ; UPI WRITe with Pattern size

        LD DE,DING
        CALL DOBEEP
        XOR A
        LD (INSTAT),A
BWATCH:
        CALL MOVDIV
        LD A,(VBMREG+VBSTAT)
        CP $FF
        JP Z,BWATCH
        CP 1
        JP Z,DRET
        LD A,(BOMAG)
        BIT 6,A
        LD A,(BOXH)
        JR Z,NBFLOP
        LD L,A
        LD A,128
        SUB L
NBFLOP:
        SRL A
        SRL A
        LD L,A
        LD H,0
        LD DE,$4190
        ADD HL,DE
        LD B,8
NOHOME:
        LD A,(HL)
        AND A
        JR NZ,BACK
        INC HL
        DJNZ NOHOME
        JR BWATCH

BACK:
        XOR A
        LD (OXSTAT),A
        LD (VBMREG+VBSTAT),A
        LD HL,(DIVER)
        LD A,(VBMREG+VBYH)
        LD D,A
        LD A,(VBMREG+VBXH)
        LD E,A
        LD A,1
        LD (INSTAT),A
        LD A,(VBMREG)
        SYSTEM WRITR                     ; UPI WRITe RELATIVE

        XOR A
        LD (INSTAT),A
        LD DE,HOMER
        CALL DOBEEP
        LD HL,LEVSCO                     ; ADD TREASURE
        PUSH IY
        POP DE
        LD B,3
        SYSTEM BCDADD                    ; UPI BCD ADDition

        CALL ADDERO
        LD A,(TCOUNT)
        INC A
        LD (TCOUNT),A
        CP 4
        JR Z,EOB
        LD B,120
HALT2:
        HALT
        PUSH BC
        CALL FISHW
        POP BC
        DJNZ HALT2
        JP HEREIS

EOB:
        INC (IY+4)
        CALL ENDADD
        JP RETURN                        ; ADD SCORES, BONUS,...

; Read the current player's controls and update diver movement.
MOVDIV:
        LD A,(CPP)
        LD C,A
        LD A,2
        LD (ANISPD),A
        IN A,(C)
        LD HL,$0100
        LD (DELTA),HL
        BIT 4,A
        JR Z,CONT
        LD HL,(DELTA)
        ADD HL,HL
        LD (DELTA),HL
        PUSH AF
        LD A,1
        LD (ANISPD),A
        POP AF
CONT:
        AND $F                           ; MASK OFF TRIGGER
        LD (PIN),A                       ; SAVE PLAYER INPUT

; Process the fish activity and spawn/update decisions.
FISHW:
        LD A,(CMF)
        AND A
        RET Z
        LD B,A
FISHER:
        LD A,B
        DEC A
        LD HL,FISHVT
        SYSTEM INDEXW                    ; UPI INDEX Word by A

        PUSH DE
        POP IX
        BIT VBSACT,(IX+VBSTAT)
        CALL Z,SAFISH
        DJNZ FISHER
        RET

FIS:
        LD A,(CMF)
        LD B,A
X1:
        LD A,B
        DEC A
        LD HL,FISHVT
        SYSTEM INDEXW                    ; UPI INDEX Word by A

        PUSH DE
        POP IX
        SYSSUK RANGED                    ; UPI RANGED random number
        DB 80                            ; ... Cutoff = 80

        LD (IX+VBXH),A
        CALL FIRST
        DJNZ X1
        RET

SAFISH:
        LD (IX+VBXH),0
FIRST:
        LD A,4                           ; DETERMINE # OF FISH PATS
        ADD A,(IY+VBDXH)
        CP NUMFIS
        JP M,NOLOAD
        LD A,NUMFIS
NOLOAD:
        SYSTEM RANGED                    ; UPI RANGED random number

        LD HL,FISHIN
        SYSTEM INDEXW                    ; UPI INDEX Word by A

        LD A,(DE)
        LD (IX+VBOAL),A
        INC DE
        LD A,(DE)
        LD (IX+VBOAH),A
        INC DE
        LD A,(DE)
        LD (IX+15),A
        INC DE
        LD A,(DE)
        LD (IX+16),A
        INC DE
        LD A,(DE)
        LD (IX+VBDXH),A
        XOR A
        SYSTEM RANGED                    ; UPI RANGED random number

        BIT 7,A
        JR Z,NOMAGF
        LD (IX+VBMR),$60
        JR MAGF

NOMAGF:
        LD (IX+VBMR),$20
MAGF:
        LD (IX+VBXL),0
        LD (IX+VBDYH),0
        LD (IX+VBYL),0
        LD A,225
        SYSTEM RANGED                    ; UPI RANGED random number

        ADD A,30
        LD (IX+VBDXL),A
        LD A,225
        SYSTEM RANGED                    ; UPI RANGED random number

        ADD A,30
        LD (IX+VBDYL),A
        LD A,30
        SYSTEM RANGED                    ; UPI RANGED random number

        ADD A,25
        LD (IX+VBYH),A
        LD (IX+VBXCHK),1
        LD (IX+VBYCHK),3
        LD (IX+17),2
        LD A,1
        LD (INSTAT),A
        LD H,(IX+VBOAH)
        LD L,(IX+VBOAL)
        SYSTEM VWRITR                    ; UPI Vector WRITe Relative

        LD (IX+VBSTAT),$80
        XOR A
        LD (INSTAT),A
        RET

; Service the game and music timers and update the oxygen gauge.
INT1:
        EX AF,AF'
        OUT (HORCB),A
        EXX
        CALL STIMER                      ; Seconds and music TIMER
        LD A,140
        OUT (INLIN),A                    ; write INterrupt LINe
        LD HL,INT2
        LD (VECTOR),HL
        LD A,(OXSTAT)
        AND A
        JR Z,TTSKIP
        LD A,(CPP)
        LD C,A
        IN A,(C)
        LD B,A
        BIT CHTRIG,B
        JR Z,B_2
        LD B,3
        JR TREPT

B_2:
        LD B,1
TREPT:
        LD A,(TIMER)
        DEC A
        LD (TIMER),A
        JR NZ,TSKIP
        LD A,20                          ; OXYGEN TIMER
        LD (TIMER),A
        LD A,(OXCONT)
        DEC A
        LD (OXCONT),A
        JR NZ,TSKIP
        XOR A
        LD (OXSTAT),A
        LD DE,MDEAD
        CALL DOBEEP
        LD A,$FF
        LD (VBMREG+VBSTAT),A
        JR TTSKIP

TSKIP:
        DJNZ TREPT
TTSKIP:
        LD DE,$598A
        LD A,(INSTAT)
        AND A
        JR NZ,PSAFE
        LD A,(OXCONT)
        LD C,A
        LD A,100
        SUB C
        LD C,A
        LD B,A
        LD A,E
        SUB B
        LD E,A
        LD A,$AA
        LD B,1
        SYSTEM RECTAN                    ; UPI paint a RECTANgle

PSAFE:
        EXX
        LD A,$C0
        EX AF,AF'
        EI
        RET

DUMMY:
        EXX
        EX AF,AF'
        CALL STIMER                      ; Seconds and music TIMER
        CALL MUSIC                       ; do Check MR/MS for Off/On
        LD A,(CPP)
        LD C,A
        IN A,(C)
        BIT CHTRIG,A
        JP NZ,CONTNU
        EX AF,AF'
        EXX
        EI
        RET

MUINT:
        EXX
        EX AF,AF'
        CALL STIMER                      ; Seconds and music TIMER
        CALL MUSIC                       ; do Check MR/MS for Off/On
        EX AF,AF'
        EXX
        EI
        RET

; Dispatch one of six object routines from the active address table.
INT2:
        EX AF,AF'
        OUT (HORCB),A
        EXX
        PUSH IX
        PUSH IY
        LD A,(INSTAT)
        AND A
        JR NZ,MAGIC1
        LD IY,(IYSAVE)
; [read SUBroutine TABle (or TaB 2) for JumP address]
        LD A,(COUNT)
        INC A
        CP 6
        JR NZ,STORE
        XOR A
STORE:
        LD (COUNT),A
        LD HL,(SUBV1)
        LD E,A
        LD D,0
        SLA E                            ; [plus COUNT as a word x 2]
        RL D
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        LD HL,MAGIC1
        PUSH HL
        EX DE,HL
        JP (HL)

; Restore interrupt context and schedule the next timer interrupt.
MAGIC1:
        LD A,19
        OUT (INLIN),A                    ; write INterrupt LINe
        LD HL,INT1
        LD (VECTOR),HL
        POP IY
        POP IX
        EXX
        XOR A
        EX AF,AF'
        EI
        RET

; Initialize the diver vector position and movement checks.
STADIV:
        LD A,E
        LD (VBMREG+VBXH),A
        LD A,D
        LD (VBMREG+VBYH),A
        XOR A
        LD (VBMREG+VBXL),A
        LD (VBMREG+VBYL),A
        INC A
        LD (VBMREG+VBXCHK),A
        LD (VBMREG+VBYCHK),A
        LD A,$80
        LD (VBMREG+VBSTAT),A
        LD A,1
        LD (INSTAT),A
        LD A,$20
        LD (VBMREG),A
        LD HL,(DIVER)
        SYSTEM WRITR                     ; UPI WRITe RELATIVE

        XOR A
        LD (INSTAT),A
        LD A,1
        LD (OXSTAT),A
        LD A,25
        LD (TIMER),A
        LD A,(ANISPD)
        CP 10
        RET Z
        LD A,1
        LD (INSTAT),A
        SYSSUK RECTAN                    ; UPI paint a RECTANgle
        DB 37                            ; ... X = 37
        DB 88                            ; ... Y = 88
        DB 102                           ; ... Width = 102
        DB 3                             ; ... Height = 3
        DB 255                           ; ... Color = 255

        SYSSUK RECTAN                    ; UPI paint a RECTANgle
        DB 38                            ; ... X = 38
        DB 89                            ; ... Y = 89
        DB 100                           ; ... Width = 100
        DB 1                             ; ... Height = 1
        DB 0                             ; ... Color = 0

        XOR A
        LD (INSTAT),A
        RET

ATTOP:
        LD A,1
        LD (VBMREG+VBSTAT),A
        DEC (IY+3)
        RET

DDRTN:
        LD HL,DEADPT                     ; Address of Dead Diver Pattern
        LD (DIVER),HL                    ; Current Diver is Dead Diver
        LD HL,GAMLIM                     ; Limit Table Address for VECT
        LD DE,$0000
        LD (VBMREG+VBDXL),DE
        LD DE,$FF00
        LD (VBMREG+VBDYL),DE
        LD A,1
        LD (VBMREG+VBTIMB),A
        SYSTEM VECT                      ; UPI VECTor move coordinate

        LD HL,(DIVER)                    ; Pattern Address of Diver
        SYSTEM VWRITR                    ; UPI Vector WRITe Relative

        LD A,(VBMREG+VBYCHK)
        BIT VBCLAT,A
        JR NZ,ATTOP
        RET

; Move and redraw the diver using the BIOS vector services.
DVRRTN:
        LD A,(VBMREG+VBSTAT)
        CP 1
        RET Z
        BIT VBSACT,A
        RET Z
        LD HL,(DIVER)                    ; Diver Pattern Address
        LD IX,VBMREG                     ; Diver Vector Address
        SYSTEM VWRITR                    ; UPI Vector WRITe Relative

        LD A,(VBMREG+VBSTAT)
        CP $FF
        JR Z,DDRTN                       ; If Diver is dead, then Jump
        LD A,(PIN)
        AND A
        JP Z,MOVED
        LD A,(ANISPD)
        LD B,A
        LD A,(ANIMAT)
        INC A
        CP B
        LD (ANIMAT),A
        JP M,MOVED
        XOR A
        LD (ANIMAT),A
        LD A,(DINDEX)
        INC A
        CP DMAX
        LD (DINDEX),A
        JP M,NDPATT
        XOR A
        LD (DINDEX),A
NDPATT:
        LD HL,DPTAB
        SYSTEM INDEXW                    ; UPI INDEX Word by A

        LD (DIVER),DE
MOVED:
        LD A,(PIN)
        LD B,A
        LD A,(VBMREG)
        BIT 2,B
        JR NZ,LEFT
        BIT 3,B
        JR NZ,RIGHT
        JR SKIP

LEFT:
        BIT 6,A
        JR NZ,SKIP
        LD A,$60
        JR FLIP

RIGHT:
        BIT 6,A
        JR Z,SKIP
        LD A,$20
FLIP:
        LD (VBMREG),A
        LD A,(VBMREG+VBXH)
        LD E,A
        LD A,$87
        SUB E
        LD ($4FA9),A
SKIP:
        LD A,(VBMREG)
        LD C,A
        LD HL,(DELTA)
        LD DE,(DELTA)
        SYSTEM MSKTD                     ; UPI MaSK joystick in B To Deltas

        LD (VBMREG+VBDXL),DE
        LD DE,FLOAT
        CCF
        SBC HL,DE
        LD (VBMREG+VBDYL),HL
        LD A,$01
        LD (VBMREG+VBTIMB),A
        LD HL,(VECLIM)
        SYSTEM VECT                      ; UPI VECTor move coordinate

        IN A,(INTST)                     ; Port $8, Clear INTercept STatus
        LD HL,(DIVER)
        SYSTEM VWRITR                    ; UPI Vector WRITe Relative

        IN A,(INTST)                     ; Port $8, Check INTercept STatus
        AND A
        JR Z,NDEAD
        LD DE,$3F75
        CALL DOBEEP
        LD A,$FF
        LD (VBMREG+VBSTAT),A
        XOR A
        LD (OXSTAT),A
NDEAD:
        RET

; Move and redraw the boat.
BOMOV:
        SYSSUK VWRITR                    ; UPI Vector WRITe Relative
        DW BOMAG
        DW BOAT_PATTERN                  ; BOAT PATTERN

        LD A,(BOXCK)
        BIT VBCLAT,A
        JR Z,MBO
        LD A,1
        LD (BOXCK),A
        LD A,(BOMAG)
        XOR $40
        LD (BOMAG),A
        LD A,(BOXH)
        LD E,A
        LD A,124
        SUB E
        LD (BOXH),A
MBO:
        LD A,1
        LD (BOTIME),A
        SYSSUK VECT                      ; UPI VECTor move coordinate
        DW BOMAG
        DW BOLIM

        SYSSUK VWRITR                    ; UPI Vector WRITe Relative
        DW BOMAG
        DW BOAT_PATTERN                  ; BOAT PATTERN

        RET

; Update the octopus and alternate the object dispatch tables.
OCT:
        LD IX,OMAG
        LD HL,(OCTPAT)
        SYSTEM VWRITR                    ; UPI Vector WRITe Relative

        XOR A
        SYSTEM RANGED                    ; UPI RANGED random number

        LD (ODXL),A
        LD A,1
        LD (OTIME),A
        SYSSUK VECT                      ; UPI VECTor move coordinate
        DW OMAG
        DW OLIM

        LD HL,OCTANI
        DEC (HL)
        JR NZ,OCTSKP
        LD (HL),3
        LD HL,(OCT3)
        LD DE,(OCT2)
        LD (OCT3),DE
        LD DE,(OCTPAT)
        LD (OCT2),DE
        LD (OCTPAT),HL
OCTSKP:
        LD HL,(OCTPAT)
        SYSTEM VWRITR                    ; UPI Vector WRITe Relative

        LD HL,(SUBV1)
        LD DE,(SUBV2)
        LD (SUBV1),DE
        LD (SUBV2),HL
        RET

; [Draws ALL patterns in the table] routine

; Draw X/Y/pattern-pointer records from BC until X=$FF.
NEXPAT:
        LD A,(BC)
        LD E,A
        INC BC
        LD A,(BC)
        LD D,A
        INC BC
        LD A,(BC)
        LD L,A
        INC BC
        LD A,(BC)
        LD H,A
        INC BC
        LD A,$FF
        CP E                             ; [End of Table?]
        JR Z,OUT1
        LD A,$10                         ; [MR for OR write]
        SYSTEM WRITP                     ; UPI WRITe with Pattern size lookup

        JR NEXPAT

OUT1:
        RET

; Clear screen and fish-vector storage through $4EF3.
ERASE:
        LD BC,CLEAN
UERASE:
        LD HL,$4000
        LD DE,$4001
        LD (HL),L
        LDIR
        RET

; Move an active fish and exchange animation patterns when its countdown expires.
AFISH:
        BIT VBSACT,(IX+VBSTAT)
        RET Z
        LD H,(IX+VBOAH)
        LD L,(IX+VBOAL)
        SYSTEM VWRITR                    ; UPI Vector WRITe Relative

        LD HL,FISLIM
        LD (IX+VBTIMB),1
        SYSTEM VECT                      ; UPI VECTor move coordinate pair

        BIT VBCLAT,(IX+VBXCHK)
        JR Z,ANIM
        LD (IX+VBSTAT),0
        RET

ANIM:
        DEC (IX+17)
        JR NZ,NOSWAP
        LD (IX+17),2
        LD E,(IX+VBOAL)
        LD D,(IX+VBOAH)
        LD L,(IX+15)
        LD H,(IX+16)
        LD (IX+VBOAL),L
        LD (IX+VBOAH),H
        LD (IX+15),E
        LD (IX+16),D
NOSWAP:
        LD H,(IX+VBOAH)
        LD L,(IX+VBOAL)
L286E:
        SYSTEM VWRITR                    ; UPI Vector WRITe Relative

        RET

FISH1:
        LD IX,VECT1
        JR PHONE

FISH2:
        LD IX,VECT2
        JR PHONE

FISH3:
        LD IX,VECT3
        JR PHONE

FISH4:
        LD IX,VECT4
        JR PHONE

FISH5:
        LD IX,VECT5
        JR PHONE

FISH6:
        LD IX,VECT6
PHONE:
        CALL AFISH
        EI
        RET

; Install an IM 2 handler. HL points to the handler.
INTSET:
        DI
        LD (VECTOR),HL
        LD HL,VECTOR
        LD A,H
        LD I,A                           ; High byte of Interrupt Vector
        LD A,L
        OUT (INFBK),A                    ; Port $D, write INterrupt FeedBacK
        EI
        RET

GAMEND:
        LD HL,MUINT
        CALL INTSET
        LD A,$2C
        OUT (HORCB),A                    ; HORizontal Color Boundary = 44 bytes
        DI
        SYSSUK STRDIS                    ; UPI STRing DISplay
        DB 32                            ; ... X
        DB 25                            ; ... Y = 25
        DB $04                           ; ... Options = 4
        DW GAMOVR                        ; ... String Address of "FAREWELL"

        LD L,0
        LD (IYSAVE),HL
        CALL SCODIS
        EI
RESET:
        IN A,(SW0)                       ; read SWitch bank 0 for player 1 hand control
        BIT 4,A
        JR Z,RESET
        RST $00                          ; System ReSeT

; Process fish while polling the current player's trigger.
FPULL:
        CALL FISHW
PULLED:
        LD A,(CPP)
        LD C,A
        IN A,(C)
        BIT CHTRIG,A
        JR NZ,FPULL                      ; In the preliminary source this jumped to PULLED
        RET

; Draw the score display and player information.
SCODIS:
        LD A,($4F57)
        CP $04
        JR NZ,DISPLAY_SCORE_LABEL
        SYSSUK RECTAN                    ; UPI paint a RECTANgle
        DB 0                             ; ... X
        DB 5                             ; ... Y
        DB 160                           ; ... Width = 160
        DB 11                            ; ... Height
        DB $FF                           ; ... Color

        SYSSUK RECTAN                    ; UPI paint a RECTANgle
        DB 1                             ; ... X
        DB 6                             ; ... Y
        DB 158                           ; ... Width
        DB 9                             ; ... Height
        DB $00                           ; ... Color

        SYSSUK STRDIS                    ; UPI STRing DISplay
        DB 5                             ; ... X
        DB 7                             ; ... Y
        DB $0C                           ; ... Options
        DW TOURNAMENT_TEXT               ; ... String Address of "*TOURNAMENT LEVEL*"

DISPLAY_SCORE_LABEL:
        SYSSUK STRDIS                    ; UPI STRing DISplay
        DB 32                            ; ... X
        DB 39                            ; ... Y
        DB $0C                           ; ... Options
        DW SCODIV                        ; ... String Address of "SCORE"

        SYSSUK WRITR                     ; UPI WRITe RELATIVE
        DB 86                            ; ... X
        DB 39                            ; ... Y
        DB $20                           ; ... Magic Register
        DW $3000                         ; ... Pattern Address of Diver

        LD A,(IYSAVE)
        AND A
        JR NZ,NOEND
        LD HL,$3D76                      ; [pattern-2 for 0,0 displacement ]
        JR CHEST

NOEND:
        LD A,(IY+$04)
        DEC A
        CP $1F
        JP M,LIMIT_FISH_INDEX
        LD A,$19
        JR MAXED

LIMIT_FISH_INDEX:
        CP $10
        JP M,MAXED
        SUB $05
MAXED:
        LD HL,FISHIN
        SYSTEM INDEXW                    ; UPI INDEX Word by A

        LD A,(DE)
        LD L,A
        INC DE
        LD A,(DE)
        LD H,A
CHEST:
        LD A,$20                         ; [X-OR write]
        LD DE,$207E                      ; [X=126, Y=32 ]
        SYSTEM WRITR                     ; UPI WRITe RELATIVE

        XOR A
NEXNUM:
        LD HL,PLATAB
        SYSTEM INDEXW                    ; UPI INDEX Word by A

        EX DE,HL
        PUSH AF
        LD D,A
        SLA D
        SLA D
        SLA D
        LD A,48
        ADD A,D
        LD D,A
        POP AF
        LD E,$20
        LD BC,$8608
        SYSTEM DISNUM                    ; UPI DISplay NUMber

        LD E,$63
        LD B,$01
        INC HL
        INC HL
        INC HL
        SYSTEM DISNUM                    ; UPI DISplay NUMber

        LD E,126
        INC HL
        PUSH AF
        LD A,(HL)
        AND $F0
        LD B,A
        LD A,(HL)
        DEC A
        AND $F0
        CP B
        JR Z,SAME
        LD A,(HL)
        ADD A,6
        LD (HL),A
SAME:
        LD A,(HL)
        LD HL,CONVRT
        ADD A,0
        DAA
        LD (HL),A
        POP AF
        LD B,$82
        SYSTEM DISNUM                    ; UPI DISplay NUMber

        LD C,12
        PUSH AF
        LD E,20
        ADD A,$31
        SYSTEM CHRDIS                    ; UPI CHaRacter DISplay

        LD A,(NUMPLA)
        LD B,A
        POP AF
        INC A
        CP B
        JP NZ,NEXNUM
        RET

ADDERL:
        LD B,(IY+$04)
        LD DE,LEVSCO
        CALL DESET
        LD HL,HUND
ADD1:
        PUSH BC
        LD B,$03
        SYSTEM BCDADD                    ; UPI BCD ADDition

        POP BC
        DJNZ ADD1
        RET

ADDERO:
        LD A,(OXCONT)
        LD B,A
        LD DE,BONTOT
        LD HL,ONEP
ADD2:
        PUSH BC
        LD B,$03
        SYSTEM BCDADD                    ; UPI BCD ADDition

        POP BC
        DJNZ ADD2
        RET

ENDADD:
        PUSH IY
        POP DE
        LD HL,BONTOT
        LD B,$03
        SYSTEM BCDADD                    ; UPI BCD ADDition

        RET

DESET:
        XOR A
        LD (DE),A
        INC DE
        LD (DE),A
        INC DE
        LD (DE),A
        DEC DE
        DEC DE
        RET

; Insert a sound effect into the active music score. DE = effect address.
; Save VOICES and preset volumes in MUZRET; push MUZPC on MUZSP.
; The effect jumps to MUZRET to restore audio parameters and return.
DOBEEP:
        DI
        PUSH DE
        LD A,(VOICES)                    ; Voices
        LD (MUZRET+1),A
        LD HL,(PVOLAB)                   ; Volumes
        LD (MUZRET+3),HL
        LD DE,(MUZPC)                    ; MUZPC
        LD HL,(MUZSP)                    ; MUZSP
        DEC HL
        LD (HL),D
        DEC HL
        LD (HL),E
        POP DE
        LD (MUZPC),DE                    ; MUZPC
        LD (MUZSP),HL                    ; MUZSP
        EI
        RET

; scan keypad MR to Stop, or MS to Start MUSIC

; Read the MR/MS keys and select the silence or background score.
MUSIC:
        IN A,(KEY3)                      ; KEYboard column 3 (left side)
        BIT 1,A                          ; Test MR key
        JR Z,STARTM
        SYSSUK BMUSIC                    ; UPI Begin playing MUSIC
        DW MSTACK                        ; ... Music Stack
        DB $FC                           ; ... Setup Voices, Use Tone A, B and C
        DW NULL                          ; ... Music Score Address for SILENCE

        RET

; START background Music [if desired]
STARTM:
        IN A,(KEY2)                      ; KEYboard column 2 (center left)
        BIT 1,A                          ; Test MS key
        RET Z
        SYSSUK BMUSIC                    ; UPI Begin playing MUSIC
        DW MSTACK                        ; ... Music Stack
        DB $FC                           ; ... Setup Voices, Use Tone A, B and C
        DW MSCORE                        ; ... Music Score Address for BACKGROUND

        RET

DESIGN:
        DB "DESIGNED BY:                              "
        DB "BRETT BILBREY       MARION NALEPA       MICHAEL TOTH",0

TOPCOL:
        DB $F8
        DB $F7
        DB $77
        DB GREEN
        DB $F8
        DB $77
        DB $F7
        DB GREEN

; Four-byte palette data.
L2A6A:
        DB $00
        DB $96
        DB $74
        DB $CC

; Color Table
TITCOL:
        DB 248
        DB 154
        DB 116
        DB 163
        DB 248
        DB 119
        DB 116
        DB 163

PSCOL:
        DB 248
        DB 0
        DB 247
        DB 163

BANDW:
        DB $77                           ; Color Table for COLSET
        DB $00
        DB $07
        DB $F2

PLATAB:
        DW PLAY1
        DW PLAY2
        DW PLAY3
        DW PLAY4

FISHVT:
        DW VECT1
        DW VECT2
        DW VECT3
        DW VECT4
        DW VECT5
        DW VECT6

FISHIN:
        DW L2AC6                         ; F1
        DW L2ACB                         ; F2
        DW L2AD0                         ; F3
        DW L2AD5                         ; F4
        DW L2ADA                         ; F5
        DW L2ADF                         ; F6
        DW L2AE4                         ; F7
        DW L2AE9                         ; F8
        DW L2AEE                         ; F9
        DW L2AF3                         ; F10
        DW L2AF8                         ; F11
        DW L2AFD                         ; F12
        DW L2B02                         ; F13
        DW L2B07                         ; F14
        DW L2B0C                         ; F15
        DW L2B11                         ; F16
        DW L2B16                         ; F17
        DW L2B1B                         ; F18
        DW L2B20                         ; F19
        DW L2B25                         ; F20
        DW L2B2A                         ; F21
        DW L2B2F                         ; F22
        DW L2B34                         ; F23
        DW L2B39                         ; F24
        DW L2B3E                         ; F25
        DW L2B43                         ; F26

L2AC6:
        DW BLACK_FISH_PATTERN            ; Black Fishie Pattern
        DW BLACK_FISH_ALT                ; Black Fishie Pattern, Alt
        DB $03

L2ACB:
        DW NOSEFISH_PATTERN              ; Nosefish Pattern
        DW NOSEFISH_ALT                  ; Nosefish Pattern, Alt
        DB $02

L2AD0:
        DW TURTLE_PATTERN                ; Turtle Pattern
        DW $3E74                         ; Turtle Pattern, Alt
        DB 1

L2AD5:
        DW SNARK_PATTERN                 ; Snark Pattern
        DW SNARK_ALT                     ; Snark Pattern, Alt
        DB 3

L2ADA:
        DW YELLOW_FISH_PATTERN           ; Yellow Anim
        DW YELLOW_FISH_ALT               ; Yellow Anim, Alt
        DB 2

L2ADF:
        DW SEAHORSE_PATTERN              ; Seahorse Pattern
        DW SEAHORSE_ALT                  ; Seahorse Pattern, Alt
        DB 3

L2AE4:
        DW GENERIC_FISH_1                ; Generic Fish 1
        DW GENERIC_FISH_1_ALT            ; Generic Fish 1, Alt
        DB 2

L2AE9:
        DW SPIDERFISH_PATTERN            ; Spiderfish Pattern
        DW SPIDERFISH_ALT                ; Spiderfish Pattern, Alt
        DB 2

L2AEE:
        DW SHARK_PATTERN                 ; Shark Pattern
        DW SHARK_ALT                     ; Shark Pattern, Alt
        DB 2

L2AF3:
        DW SWORDFISH_PATTERN             ; Swordfish Pattern
        DW SWORDFISH_ALT                 ; Swordfish Pattern, Alt
        DB 2

L2AF8:
        DW GOLDFISH_PATTERN              ; Goldfish Pattern
        DW GOLDFISH_ALT                  ; Goldfish Pattern, Alt
        DB 2

L2AFD:
        DW EEL_PATTERN                   ; Eel Pattern
        DW EEL_ALT                       ; Eel Pattern, Alt
        DB 3

L2B02:
        DW CLAM_PATTERN                  ; Clam Pattern
        DW CLAM_ALT                      ; Clam Pattern, Alt
        DB 2

L2B07:
        DW SUB_PATTERN                   ; Party Sub
        DW SUB_ALT                       ; Party Sub Pattern, Alt
        DB 1

L2B0C:
        DW SAILFISH_PATTERN              ; Sailfish
        DW SAILFISH_ALT                  ; Sailfish, Alt
        DB 2

L2B11:
        DW SQUID_PATTERN                 ; Squid Pattern
        DW SQUID_ALT                     ; Squid Pattern, Alt
        DB 2

L2B16:
        DW GENERIC_FISH_2                ; Generic Fish Pattern 2
        DW GENERIC_FISH_2_ALT            ; Generic Fish Pattern 2, Alt
        DB 4

L2B1B:
        DW YELLOW_FISH_ALT               ; Yellow Anim, Alt
        DW YELLOW_FISH_PATTERN           ; Yellow Anim
        DB 3

L2B20:
        DW CRAB_PATTERN                  ; Crab Pattern
        DW CRAB_ALT                      ; Crab Pattern, Alt
        DB 3

L2B25:
        DW SEAHORSE_ALT                  ; Seahorse Pattern, Alt
        DW SEAHORSE_PATTERN              ; Seahorse Pattern
        DB 5

L2B2A:
        DW SUB_ALT                       ; Party Sub Pattern, Alt
        DW SUB_PATTERN                   ; Party Sub
        DB 5

L2B2F:
        DW SQUID_ALT                     ; Squid Pattern, Alt
        DW SQUID_PATTERN                 ; Squid Pattern
        DB 5

L2B34:
        DW SWORDFISH_ALT                 ; Swordfish Pattern, Alt
        DW SWORDFISH_PATTERN             ; Swordfish Pattern
        DB 5

L2B39:
        DW SAILFISH_ALT                  ; Sailfish, Alt
        DW SAILFISH_PATTERN              ; Sailfish
        DB 6

L2B3E:
        DW SHARK_ALT                     ; Shark Pattern, Alt
        DW SHARK_PATTERN                 ; Shark Pattern
        DB 6

L2B43:
        DW OCTOPUS_PATTERN               ; Octopus Pattern
        DW OCTOPUS_ALT                   ; Octopus Pattern, Alt
        DB 5

HUND:
        DB 0
ONEP:
        DB 1
        DB 0
        DB 0

TITLIM:
        DB 100
        DB 130
        DB 30
        DB 45

GAMLIM:
        DB 0
        DB 130
        DB 10
        DB 74

BOLIM:
        DB 0
        DB 124
TITIES:
        DB 0
        DB 30
        DB 30
        DB 45

OLIM:
        DB 20
        DB 120
        DB 64
        DB 66

FISLIM:
        DB 0
        DB 125
        DB 12
        DB 55

SUBTAB:
        DW DVRRTN
        DW BOMOV
        DW OCT
        DW FISH1
        DW FISH2
        DW FISH3

SUBTB2:
        DW DVRRTN
        DW BOMOV
        DW OCT
        DW FISH4
        DW FISH5
        DW FISH6

DPTAB:
        DW DIVER_FRAME_01                ; Diver Pattern (Animation Frame 1)
        DW DIVER_FRAME_02                ; Diver Pattern (Animation Frame 2)
        DW DIVER_FRAME_03                ; Diver Pattern (Animation Frame 3)
        DW DIVER_FRAME_04                ; Diver Pattern (Animation Frame 4)
        DW DIVER_FRAME_05                ; Diver Pattern (Animation Frame 5)
        DW DIVER_FRAME_06                ; Diver Pattern (Animation Frame 6)
        DW DIVER_FRAME_07                ; Diver Pattern (Animation Frame 7)
        DW DIVER_FRAME_08                ; Diver Pattern (Animation Frame 8)
        DW DIVER_FRAME_09                ; Diver Pattern (Animation Frame 9)
        DW DIVER_FRAME_10                ; Diver Pattern (Animation Frame 10)

; PATern TABle [list of X, Y, and Pattern Addresses to Draw with NEXPAT]
PATTAB:
        DB 17                            ; X=
        DB 30                            ; Y=
        DW SHARK_ALT_BITMAP              ; Shark Pattern
        DB 72
        DB 84
        DW ANCHOR_PATTERN                ; Anchor Pattern
        DB 105
        DB 74
        DW CHEST_PATTERN                 ; Chest Pattern
        DB 0
        DB 70
        DW YELLOW_FISH_BITMAP            ; Fish Pattern
        DB 10
        DB 10
        DW YELLOW_FISH_BITMAP            ; Fish Pattern
        DB 121
        DB 70
        DW YELLOW_FISH_BITMAP            ; Fish Pattern
        DB 111
        DB 66
        DW BLACK_FISH_BITMAP             ; Fish Pattern (Black )
        DB 77
        DB 64
        DW YELLOW_FISH_BITMAP            ; Fish Pattern
        DB 154
        DB 47
        DW YELLOW_FISH_BITMAP            ; Fish Pattern
        DB 67
        DB 55
        DW $3202                         ; Fish Pattern (Black )
        DB 87
        DB 36
        DW YELLOW_FISH_BITMAP            ; Fish Pattern
        DB 25
        DB 15
        DW YELLOW_FISH_BITMAP            ; Fish Pattern
        DB 60
        DB 40
        DW SUB_BITMAP                    ; Sub Pattern
        DB 100
        DB 90
        DW TREASURE_PATTERN              ; Treasure Pattern
        DB 33
        DB 89
        DW TREASURE_PATTERN              ; Treasure Pattern
        DB 44
        DB 87
        DW TREASURE_PATTERN              ; Treasure Pattern
        DB 0
        DB 43
        DW L3300                         ; Start of Ship
        DB 4
        DB 79
        DW L332A                         ; Pattern
        DB 8
        DB 38
        DW L3330                         ; Pattern
        DB 16
        DB 40
        DW L3396                         ; Pattern
        DB 51
        DB 23
        DW L3428                         ; Pattern
        DB 55
        DB 27
        DW L342F                         ; Pattern
        DB 59
        DB 31
        DW L3436                         ; Pattern
        DB 63
        DB 23
        DW L3441                         ; Pattern
        DB 68
        DB 40
        DW L3465                         ; Pattern
        DB 60
        DB 40
        DW L346C                         ; Pattern
        DB 72
        DB 44
        DW L3480                         ; Pattern
        DB 76
        DB 48
        DW L3487                         ; Pattern
        DB 80
        DB 52
        DW L348E                         ; Pattern
        DB 48
        DB 56
        DW L3495                         ; Pattern
        DB 60
        DB 59
        DW L349A                         ; Pattern
        DB 68
        DB 64
        DW L34D2                         ; Pattern
        DB 76
        DB 69
        DW L3500                         ; Pattern
        DB 84
        DB 72
        DW L351C                         ; Pattern
        DB 92
        DB 64
        DW L3538                         ; Pattern
        DB 96
        DB 59
        DW L354F                         ; Pattern
        DB 100
        DB 61
        DW L3560                         ; Pattern
        DB 28
        DB 43
        DW L3567                         ; Pattern
        DB 36
        DB 45
        DW L35B9                         ; Pattern
        DB 52
        DB 40
        DW L360D                         ; Pattern
        DB 44
        DB 47
        DW L3669                         ; Pattern
        DB 133
        DB 69
        DW OCTOPUS_ALT_BITMAP            ; Octopus Pattern

; in-Game Patern TABle [continues list of X, Y, and Pattern Addresses]
GPTAB:
        DB 0
        DB 81
        DW L3825                         ; Start of Ground
        DB 15
        DB 86
        DW L383C                         ; Pattern (Ground, 2x2)
        DB 25
        DB 81
        DW L3886                         ; Pattern (Ground, 5x5)
        DB 49
        DB 84
        DW L38A1                         ; Pattern (Ground, 3x2)
        DB 70
        DB 81
        DW L38A9                         ; Pattern (Ground, 11x5)
        DB 121
        DB 82
        DW L38E2                         ; Pattern (Ground, 5x4)
        DB 147
        DB 81
        DW L38F8                         ; Pattern (Ground, 4x5)
        DB $FF                           ; End of Pattern Table

        DB $46                           ; Preserved data byte

; BACKGROUND Music Score [called with Voices = $FC]
; -----------------------------------------------------------------------------

; Background music bytecode interpreted by the Astrocade BIOS.
MSCORE:
        MASTER OA3                       ; Set master oscillator
        DB $91                           ; Push music loop count 2 (BIOS alias of $A1)
MUSIC_THEME_REPEAT:
; [repeat twice]
        CALL MUSIC_THEME_PHRASE
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
; Duration= TC= TB= TA=
        NOTE3 $0E, G8, G8, F1
        NOTE3 $0E, G8, G8, E1
        NOTE3 $0E, G8, G8, F1
        VOLUME $56,$03                   ; VA = 6, VB = 5, VC= 3
        NOTE3 $1C, B0, D1, G1
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
        NOTE3 $0E, G8, G8, F1
        VOLUME $56,$03                   ; VA = 6, VB = 5, VC= 3
        NOTE3 $1C, G0, C1, E1
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
        NOTE3 $0E, G8, G8, G1
        VOLUME $56,$05                   ; VA = 6, VB = 5, VC= 5
        NOTE3 $1C, E1, G1, C2
        NOTE3 $0E, E1, G1, C2
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
        NOTE3 $0E, G8, G8, B1
        NOTE3 $0E, G8, G8, A1
        NOTE3 $0E, G8, G8, B1
        VOLUME $56,$05                   ; VA = 6, VB = 5, VC= 5
        NOTE3 $1C, D1,FS1, C2
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
        NOTE3 $0E, G8, G8, A1
        LEGSTA                           ; Toggle to LEGato
        VOLUME $67,$06                   ; VA = 7, VB = 6, VC= 6
        NOTE3 $2B, G1, B1, D2
        LEGSTA                           ; Toggle to STAccato
        VOLUME $66,$06                   ; VA = 6, VB = 6, VC= 6
        NOTE3 $1C, G1, B1, D2
        REST $18
        DSJNZ MUSIC_THEME_REPEAT

        CALL MUSIC_THEME_PHRASE
        VOLUME $56,$05                   ; VA = 6, VB = 5, VC= 5
        NOTE3 $0E, C1, F1, A1
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
        NOTE3 $0E, G8, G8,GS1
        VOLUME $56,$05                   ; VA = 6, VB = 5, VC= 5
        NOTE3 $0E, C1, F1, A1
        NOTE3 $1C, D1, G1, B1
        NOTE3 $0E, D1, G1, B1
        NOTE3 $1C, E1, G1, C2
        NOTE3 $0E, E1, G1, C2
        NOTE3 $1F, F1, B1, D2
        NOTE3 $0F, F1, B1, D2
        NOTE3 $21, G1, C2, E2
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
        NOTE3 $10, G8, G8, C2
        VOLUME $56,$05                   ; VA = 6, VB = 5, VC= 5
        NOTE3 $26, F1, B1, D2
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
        NOTE3 $13, G8, G8, B1
        VOLUME $56,$05                   ; VA = 6, VB = 5, VC= 5
        NOTE3 $5B, E1, G1, C2
        REST $60
        DB $C1,$5F,$2D                   ; Music jump to MUSIC_SECOND_SECTION (BIOS alias of $C3)

MUSIC_THEME_PHRASE:
        VOLUME $56,$05                   ; VA = 6, VB = 5, VC= 5
        NOTE3 $2B, C1, E1, G1
        NOTE3 $2B, E1, G1, C2
        NOTE3 $2B, E1, G1, C2
        NOTE3 $2B, C1, E1, G1
        NOTE3 $0E, C1, F1, A1
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
        NOTE3 $0E, G8, G8,GS1
        VOLUME $56,$05                   ; VA = 6, VB = 5, VC= 5
        NOTE3 $0E, C1, F1, A1
        NOTE3 $1C, F1, A1, C2
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
        NOTE3 $0E, G8, G8, A1
        LEGSTA                           ; Toggle to LEGato
        VOLUME $56,$05                   ; VA = 6, VB = 5, VC= 5
        NOTE3 $2B, C1, E1, G1
        LEGSTA                           ; Toggle to STAccato
        NOTE3 $1C, C1, E1, G1
        VOLUME $05,$00                   ; VA = 5, VB = 0, VC= 0
        NOTE3 $0E, G8, G8, G1
        RET

; Music stop opcode at $2D5C.
        QUIET

; Two adjacent data bytes at $2D5D.
        DB $00
        DB $55

; Second background music section (voice mask $FC).
; -----------------------------------------------------------------------------
MUSIC_SECOND_SECTION:
        MASTER OA3                       ; set TONMO to $23
        DB $91                           ; Push music loop count 2 (BIOS alias of $A1)
MUSIC_SECOND_REPEAT:
; [repeat twice]
        CALL MUSIC_SECOND_PHRASE
        NOTE3 $0F, A0, E1, C2
        NOTE3 $0F, A0, E1, A1
        NOTE3 $1E, A0, F1, D2
        NOTE3 $1E, A0, E1, A1
        REST $18
        DSJNZ MUSIC_SECOND_REPEAT

        DB $91                           ; Push music loop count 2 (BIOS alias of $A1)
MUSIC_SECOND_LOOP:
; [repeat twice]
        NOTE3 $2D, C2, E2, C3
        NOTE3 $0F, C2, E2, C3
        LEGSTA                           ; Toggle to LEGato
        NOTE3 $0F, C2, E2, C3
        NOTE3 $0F, C2, E2,AS2
        NOTE3 $0F, C2, E2, A2
        NOTE3 $0F, C2, E2, G2
        NOTE3 $1E, F1, A1, F2
        NOTE3 $1E, C2, E2, C3
        LEGSTA                           ; Toggle to STAccato
        NOTE3 $3C, F1, C2, A2
        DSJNZ MUSIC_SECOND_LOOP

        NOTE3 $1E, F2, A2, D3
        NOTE3 $0F, F2, A2, D3
        NOTE3 $0F, F2, A2, D3
        NOTE3 $1E, C2, E2, A2
        NOTE3 $1E, C2, E2, A2
        NOTE3 $1E, A2, D3, F3
        NOTE3 $0F, F2, A2, E3
        NOTE3 $0F, F2, A2, D3
        NOTE3 $1E, E2, A2, C3
        NOTE3 $1E, C2, E2, A2
        NOTE3 $1E, F2, A2, D3
        NOTE3 $1E, F2, A2, F3
        NOTE3 $0F, A2, C2, E3
        NOTE3 $07, A2, C2, F3
        NOTE3 $07, A2, C2, E3
        NOTE3 $1E, E2,GS2, D3
        NOTE3 $0F, A1, E2, C3
        NOTE3 $0F, A1, E2, A2
        NOTE3 $1E, A1, F2, D3
        NOTE3 $3C, A1, E2, A2
        CALL MUSIC_SECOND_PHRASE
        NOTE3 $0F, A0, E1, C2
        NOTE3 $0F, A0, E1, A1
        NOTE3 $1E, A0, F1, D2
        NOTE3 $3C, A1, E2, A2
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $0F, A1, E2, C3
        NOTE3 $0F, A1, E2, A2
        NOTE3 $1E, A1, F2, D3
        NOTE3 $3C, A2, E3, A3
        VOLUME $44,$04                   ; VA = 4, VB = 4, VC= 4
        NOTE3 $0F, A0, E1, C2
        NOTE3 $0F, A0, E1, A1
        NOTE3 $1E, A0, F1, D2
        NOTE3 $3C, A1, E2, A2
        NOTE3 $3C, A1, E2, A2
        VOLUME $33,$03                   ; VA = 3, VB = 3, VC= 3
        NOTE3 $3C, D2, F2, A2
        NOTE3 $78, A1, E2, A2
        REST $60
        DB $C1,$76,$2E                   ; Music jump to MUSIC_THIRD_SECTION (BIOS alias of $C3)

MUSIC_SECOND_PHRASE:
        DB $91                           ; Push music loop count 2 (BIOS alias of $A1)
MUSIC_PHRASE_REPEAT:
; [repeat twice]
        VOLUME $56,$05                   ; VA = 6, VB = 5, VC= 5
        NOTE3 $0F, A0, E1, C2
        NOTE3 $0F, A0, E1, A1
        NOTE3 $1E, A0, F1, D2
        NOTE3 $1E, A0, E1, A1
        REST $18
        DSJNZ MUSIC_PHRASE_REPEAT

        NOTE3 $1E, A0, E1, C2            ; [finish sub-routine]
        NOTE3 $1E, D1, A1, F2
        NOTE3 $0F, C1, A1, E2
        NOTE3 $07, C1, A1, F2
        NOTE3 $07, C1, A1, E2
        NOTE3 $1E, E1,GS1, D2
        RET

L2E73:
; Music stop opcode.
        QUIET

; Data at $2E74.
        DB $00
        DB $05

; Music section entered by interpreted jump.

MUSIC_THIRD_SECTION:
        MASTER OA3                       ; set TONMO to $23
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, G2, E2, C2
        NOTE3 $12, G2, E2, C2
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $12,FS2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, G2, E2, C2
        NOTE3 $12, E2, C2, G1
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $12, C2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, E2, C2, G1
        NOTE3 $12, G2, E2, C2
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $12,FS2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, G2, E2, C2
        NOTE3 $24, E2, C2, G1
        NOTE3 $09, E2, C2, G1
        NOTE3 $09, E2, C2, G1
        NOTE3 $36, G2, E2, C2
        NOTE3 $36, A2, E2, C2
        NOTE3 $1B, F2, D2, B1
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $09, E2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, F2, D2, B1
        NOTE3 $24, D2, B1, F1
        NOTE3 $12, A2, F2, D2
        NOTE3 $1B, A2, F2, D2
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $09, D2, G8, G8
        NOTE3 $12, D2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, F2, D2, B1
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $12, E2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, D2, B1, F1
        NOTE3 $24, F2, D2, B1
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $12, D2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $36, A2, F2, C2
        NOTE3 $09, G2, E2, C2
        NOTE3 $1B, G2, E2, C2
        NOTE3 $12, G2, E2, C2
        NOTE3 $24, G2, D2, B1
        NOTE3 $12, F2, D2, B1
        NOTE3 $1B, E2, B1, G1
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $09, D2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, E2, B1, G1
        NOTE3 $24, C2, G1, E1
        NOTE3 $12, G2, E2, C2
        NOTE3 $12, G2, E2, C2
        NOTE3 $12, A2, E2, C2
        NOTE3 $12, G2, E2, C2
        NOTE3 $12, E2, C2, G1
        NOTE3 $12, C2, G1, E1
        NOTE3 $12, E2, C2, G1
        NOTE3 $12, G2, E2, C2
        NOTE3 $12,FS2, E2, C2
        NOTE3 $12, G2, E2, C2
        NOTE3 $24, E2, C2, G1
        NOTE3 $09, E2, C2, G1
        NOTE3 $09, E2, C2, G1
        NOTE3 $36, G2, E2, C2
        NOTE3 $36, A2, E2, C2
        NOTE3 $1B, F2, D2, B1
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $09, E2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, F2, D2, B1
        NOTE3 $24, D2, B1, F1
        NOTE3 $12, A2, F2, D2
        NOTE3 $12, A2, F2, D2
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $12, D2, G8, G8
        NOTE3 $12, E2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, F2, D2, B1
        NOTE3 $12, E2, C2, G1
        NOTE3 $12, D2, A1, F1
        NOTE3 $12, F2, D2, B1
        NOTE3 $12, E2, C2, G1
        NOTE3 $12, D2, B2, F2
        NOTE3 $36, A2, F2, D2
        NOTE3 $09, G2, E2, C2
        NOTE3 $1B, G2, E2, C2
        NOTE3 $12, G2, E2, C2
        NOTE3 $24, G2, D2, B1
        NOTE3 $12, F2, D2, B1
        NOTE3 $1B, E2, C2, G1
        VOLUME $00,$05                   ; VA = 0, VB = 0, VC= 5
        NOTE3 $09, D2, G8, G8
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $12, E2, C2, G1
        NOTE3 $24, C2, G1, E1
        REST $30
        REST $30
        REST $30
        REST $30
        DB $C1,$54,$2C                   ; Music jump to MSCORE (BIOS alias of $C3)

; Four data bytes at $2FFC; origin undetermined.
        DB $00
        DB $4D
        DB $4A
        DB $4E

; Diver Pattern, Animation Frame 1 (24 Pixels Wide x 7 Pixels High)
; -----------------------------------------------------------------------------

; . . . . . 3 2 2 . . . . . 1 1 1 1 1 1 . . . 2 .
; . . . . 3 . . . 2 2 . . . 1 1 1 1 1 1 3 1 1 1 1
; . . . 3 . . . . . . 2 2 2 2 2 1 2 2 2 2 3 2 2 1
; . . . . 3 3 2 2 2 2 2 2 2 2 2 1 2 2 2 2 2 3 3 .
; . . . 3 . . . . . . . . . . . . . . . 2 . . . .
; . . . . . . . . . . . . . . . . . . . . 2 2 2 1
; . . . . . . . . . . . . . . . . . . . . . . . .

; Pixel rows: each byte contains four 2-bit pixels, MSB first.
; . = color 0; 1, 2, 3 = palette indices. Spaces separate ROM bytes.
DIVER_FRAME_01:
        DB $0,0                          ; X/Y displacement
        DB $6,7                          ; Width in bytes, height in rows
        DB $00,$3A,$00,$15,$54,$08       ; .... .322 .... .111 111. ..2.
        DB $00,$C0,$A0,$15,$57,$55       ; .... 3... 22.. .111 1113 1111
        DB $03,$00,$0A,$A9,$AA,$E9       ; ...3 .... ..22 2221 2222 3221
        DB $00,$FA,$AA,$A9,$AA,$BC       ; .... 3322 2222 2221 2222 233.
        DB $03,$00,$00,$00,$02,$00       ; ...3 .... .... .... ...2 ....
        DB $00,$00,$00,$00,$00,$A9       ; .... .... .... .... .... 2221
        DB $00,$00,$00,$00,$00,$00       ; .... .... .... .... .... ....

; Diver Pattern, Animation Frame 2 (24 Pixels Wide x 7 Pixels High)
; -----------------------------------------------------------------------------

DIVER_FRAME_02:
        DB $0,0                          ; X/Y displacement
        DB $6,7                          ; Width in bytes, height in rows
        DB $03,$FA,$00,$15,$54,$08       ; ...3 3322 .... .111 111. ..2.
        DB $00,$00,$A0,$15,$57,$55       ; .... .... 22.. .111 1113 1111
        DB $00,$00,$0A,$A9,$AA,$E9       ; .... .... ..22 2221 2222 3221
        DB $00,$3A,$80,$A9,$AA,$BC       ; .... .322 2... 2221 2222 233.
        DB $00,$C0,$2A,$00,$02,$00       ; .... 3... .222 .... ...2 ....
        DB $03,$00,$00,$00,$00,$80       ; ...3 .... .... .... .... 2...
        DB $00,$00,$00,$00,$00,$29       ; .... .... .... .... .... .221

; Diver Pattern, Animation Frame 3 (24 Pixels Wide x 7 Pixels High)
; -----------------------------------------------------------------------------

DIVER_FRAME_03:
        DB $0,0                          ; X/Y displacement
        DB $6,7                          ; Width in bytes, height in rows
        DB $00,$00,$00,$15,$54,$08       ; .... .... .... .111 111. ..2.
        DB $03,$FA,$80,$15,$57,$55       ; ...3 3322 2... .111 1113 1111
        DB $00,$3A,$AA,$A9,$AA,$E9       ; .... .322 2222 2221 2222 3221
        DB $00,$C0,$2A,$A9,$AA,$BC       ; .... 3... .222 2221 2222 233.
        DB $03,$00,$00,$00,$02,$00       ; ...3 .... .... .... ...2 ....
        DB $00,$00,$00,$00,$02,$00       ; .... .... .... .... ...2 ....
        DB $00,$00,$00,$00,$00,$90       ; .... .... .... .... .... 21..

; Diver Pattern, Animation Frame 4 (24 Pixels Wide x 7 Pixels High)
; -----------------------------------------------------------------------------

DIVER_FRAME_04:
        DB $0,0                          ; X/Y displacement
        DB $6,7                          ; Width in bytes, height in rows
        DB $00,$00,$00,$15,$54,$08       ; .... .... .... .111 111. ..2.
        DB $00,$3A,$00,$15,$57,$55       ; .... .322 .... .111 1113 1111
        DB $00,$C0,$AA,$A9,$AA,$E9       ; .... 3... 2222 2221 2222 3221
        DB $03,$FA,$82,$A9,$AA,$BC       ; ...3 3322 2..2 2221 2222 233.
        DB $00,$00,$00,$00,$02,$00       ; .... .... .... .... ...2 ....
        DB $00,$00,$00,$00,$02,$00       ; .... .... .... .... ...2 ....
        DB $00,$00,$00,$00,$01,$00       ; .... .... .... .... ...1 ....

; Diver Pattern, Animation Frame 5 (24 Pixels Wide x 7 Pixels High)
; -----------------------------------------------------------------------------

DIVER_FRAME_05:
        DB $0,0                          ; X/Y displacement
        DB $6,7                          ; Width in bytes, height in rows
        DB $00,$3A,$00,$15,$54,$08       ; .... .322 .... .111 111. ..2.
        DB $00,$C0,$A0,$15,$57,$55       ; .... 3... 22.. .111 1113 1111
        DB $03,$00,$0A,$A9,$AA,$E9       ; ...3 .... ..22 2221 2222 3221
        DB $00,$FA,$AA,$A9,$AA,$BC       ; .... 3322 2222 2221 2222 233.
        DB $03,$00,$00,$00,$02,$00       ; ...3 .... .... .... ...2 ....
        DB $00,$00,$00,$00,$08,$00       ; .... .... .... .... ..2. ....
        DB $00,$00,$00,$00,$60,$00       ; .... .... .... .... 12.. ....

; Diver Pattern, Animation Frame 6 (24 Pixels Wide x 6 Pixels High)
; -----------------------------------------------------------------------------

DIVER_FRAME_06:
        DB $0,0                          ; X/Y displacement
        DB $6,6                          ; Width in bytes, height in rows
        DB $00,$3A,$00,$15,$54,$08       ; .... .322 .... .111 111. ..2.
        DB $00,$C0,$A0,$15,$57,$55       ; .... 3... 22.. .111 1113 1111
        DB $03,$00,$0A,$A9,$AA,$E9       ; ...3 .... ..22 2221 2222 3221
        DB $00,$FA,$AA,$A9,$AA,$BC       ; .... 3322 2222 2221 2222 233.
        DB $03,$00,$00,$00,$02,$00       ; ...3 .... .... .... ...2 ....
        DB $00,$00,$00,$01,$A8,$00       ; .... .... .... ...1 222. ....

; Diver Pattern, Animation Frame 7 (24 Pixels Wide x 7 Pixels High)
; -----------------------------------------------------------------------------
; This pattern ALSO contains a Color Table starting at $3131.
; The color table is using all zeros to fill the eight
; color registers.

DIVER_FRAME_07:
        DB $0,0                          ; X/Y displacement
        DB $6,7                          ; Width in bytes, height in rows
        DB $03,$FA,$00,$15,$54,$08       ; ...3 3322 .... .111 111. ..2.
        DB $00,$00,$A0,$15,$57,$55       ; .... .... 22.. .111 1113 1111
        DB $00,$00,$0A,$A9,$AA,$E9       ; .... .... ..22 2221 2222 3221
        DB $00,$3A,$80,$A9,$AA,$BC       ; .... .322 2... 2221 2222 233.
        DB $00,$C0,$2A,$00,$1A,$00       ; .... 3... .222 .... .122 ....
        DB $03,$00,$00,$00,$00,$00       ; ...3 .... .... .... .... ....
        DB $00,$00,$00,$00,$00,$00       ; .... .... .... .... .... ....

; Diver Pattern, Animation Frame 8 (24 Pixels Wide x 6 Pixels High)
; -----------------------------------------------------------------------------

DIVER_FRAME_08:
        DB 0,0                           ; X/Y displacement
        DB 6,6                           ; Width in bytes, height in rows
        DB $00,$00,$00,$15,$54,$08       ; .... .... .... .111 111. ..2.
        DB $03,$FA,$80,$15,$57,$55       ; ...3 3322 2... .111 1113 1111
        DB $00,$3A,$AA,$A9,$AA,$E9       ; .... .322 2222 2221 2222 3221
        DB $00,$C0,$2A,$A9,$AA,$BC       ; .... 3... .222 2221 2222 233.
        DB $03,$00,$00,$00,$01,$00       ; ...3 .... .... .... ...1 ....
        DB $00,$00,$00,$00,$00,$00       ; .... .... .... .... .... ....

; Diver Pattern, Animation Frame 9 (24 Pixels Wide x 7 Pixels High)
; -----------------------------------------------------------------------------
DIVER_FRAME_09:
        DB 0,0                           ; X/Y displacement
        DB 6,7                           ; Width in bytes, height in rows
        DB $00,$00,$00,$15,$54,$08       ; .... .... .... .111 111. ..2.
        DB $00,$3A,$00,$15,$57,$55       ; .... .322 .... .111 1113 1111
        DB $00,$C0,$AA,$A9,$AA,$E9       ; .... 3... 2222 2221 2222 3221
        DB $03,$FA,$82,$A9,$AA,$BC       ; ...3 3322 2..2 2221 2222 233.
        DB $00,$00,$00,$00,$02,$90       ; .... .... .... .... ...2 21..
        DB $00,$00,$00,$00,$00,$00       ; .... .... .... .... .... ....
        DB $00,$00,$00,$00,$00,$00       ; .... .... .... .... .... ....

; Diver Pattern, Animation Frame 10 (24 Pixels Wide x 6 Pixels High)
; -----------------------------------------------------------------------------

DIVER_FRAME_10:
        DB 0,0                           ; X/Y displacement
        DB 6,7                           ; Width in bytes, height in rows
        DB $00,$3A,$00,$15,$54,$08       ; .... .322 .... .111 111. ..2.
        DB $00,$C0,$A0,$15,$57,$55       ; .... 3... 22.. .111 1113 1111
        DB $03,$00,$0A,$A9,$AA,$E9       ; ...3 .... ..22 2221 2222 3221
        DB $00,$FA,$AA,$A9,$AA,$BC       ; .... 3322 2222 2221 2222 233.
        DB $03,$00,$00,$00,$02,$A9       ; ...3 .... .... .... ...2 2221
        DB $00,$00,$00,$00,$00,$00       ; .... .... .... .... .... ....
        DB $00,$00,$00,$00,$00,$00       ; .... .... .... .... .... ....

        DB $00
        DB $00
        DB $00
        DB $00

; Generic Fish 1 Pattern, Alt (8 Pixels Wide x 6 Pixels High)
; -----------------------------------------------------------------------------
GENERIC_FISH_1_ALT:
        DB 13,0                          ; X/Y displacement
        DB 2,6                           ; Width in bytes, height in rows
        DB $14,$00                       ; .11. ....
        DB $05,$00                       ; ..11 ....
        DB $55,$40                       ; 1111 1...
        DB $15,$D0                       ; .111 31..
        DB $41,$40                       ; 1..1 1...
        DB $01,$00                       ; ...1 ....

; Black Fishie, Alt (8 Pixels Wide x 6 Pixels High)
; -----------------------------------------------------------------------------
BLACK_FISH_ALT:
        DB 13,0                          ; X/Y displacement
        DB 2,6                           ; Width in bytes, height in rows
        DB $3C,$00                       ; .33. ....
        DB $0F,$00                       ; ..33 ....
        DB $FF,$C0                       ; 3333 3...
        DB $3F,$30                       ; .333 .3..
        DB $C3,$C0                       ; 3..3 3...
        DB $03,$00                       ; ...3 ....

; Goldfish Pattern (8 Pixels Wide x 5 Pixels High)
; -----------------------------------------------------------------------------
GOLDFISH_PATTERN:
        DB 13,0                          ; X/Y displacement
        DB 2,5                           ; Width in bytes, height in rows
        DB $04,$00                       ; ..1. ....
        DB $45,$00                       ; 1.11 ....
        DB $17,$40                       ; .113 1...
        DB $45,$00                       ; 1.11 ....
        DB $04,$00                       ; ..1. ....

; Goldfish Pattern, Alt (8 Pixels Wide x 5 Pixels High)
; -----------------------------------------------------------------------------
GOLDFISH_ALT:
        DB 13,0                          ; X/Y displacement
        DB 2,5                           ; Width in bytes, height in rows
        DB $44,$00                       ; 1.1. ....
        DB $25,$00                       ; .211 ....
        DB $17,$40                       ; .113 1...
        DB $25,$00                       ; .211 ....
        DB $44,$00                       ; 1.1. ....

; Black Fishie (8 Pixels Wide x 6 Pixels High)
; -----------------------------------------------------------------------------
BLACK_FISH_PATTERN:
        DB 13,0                          ; X/Y displacement
BLACK_FISH_BITMAP:
        DB 2,6                           ; Width in bytes, height in rows
        DB $0C,$00                       ; ..3. ....
        DB $CF,$00                       ; 3.33 ....
        DB $3F,$C0                       ; .333 3...
        DB $3F,$30                       ; .333 .3..
        DB $C3,$C0                       ; 3..3 3...
        DB $0F,$00                       ; ..33 ....

; Yellow Anim Pattern (8 Pixels Wide x 6 Pixels High)
; -----------------------------------------------------------------------------
YELLOW_FISH_PATTERN:
        DB 13,0                          ; X/Y displacement
YELLOW_FISH_BITMAP:
        DB 2,6                           ; Width in bytes, height in rows
        DB $08,$00                       ; ..2. ....
        DB $8A,$00                       ; 2.22 ....
        DB $2A,$80                       ; .222 2...
        DB $2A,$20                       ; .222 .2..
        DB $82,$80                       ; 2..2 2...
        DB $0A,$00                       ; ..22 ....

; Generic Fish 1 Pattern (8 Pixels Wide x 6 Pixels High)
; -----------------------------------------------------------------------------
GENERIC_FISH_1:
        DB 13,0                          ; X/Y displacement
        DB 2,6                           ; Width in bytes, height in rows
        DB $04,$00                       ; ..1. ....
        DB $45,$00                       ; 1.11 ....
        DB $15,$40                       ; .111 1...
        DB $15,$10                       ; .111 .1..
        DB $41,$40                       ; 1..1 1...
        DB $05,$00                       ; ..11 ....

; Spiderfish Pattern (12 Pixels Wide x 11 Pixels High)
; -----------------------------------------------------------------------------
SPIDERFISH_PATTERN:
        DB 11,0                          ; X/Y displacement
        DB 3,11                          ; Width in bytes, height in rows
        DB $00,$C0,$0F                   ; .... 3... ..33
        DB $0C,$20,$B0                   ; ..3. .2.. 23..
        DB $32,$22,$0F                   ; .3.2 .2.2 ..33
        DB $00,$A8,$00                   ; .... 222. ....
        DB $02,$AA,$30                   ; ...2 2222 .3..
        DB $02,$AA,$80                   ; ...2 2222 2...
        DB $02,$AA,$30                   ; ...2 2222 .3..
        DB $00,$A8,$00                   ; .... 222. ....
        DB $32,$22,$00                   ; .3.2 .2.2 ....
        DB $0C,$20,$BF                   ; ..3. .2.. 2333
        DB $00,$C0,$00                   ; .... 3... ....

; Spiderfish Pattern, Alt (12 Pixels Wide x 11 Pixels High)
; -----------------------------------------------------------------------------
SPIDERFISH_ALT:
        DB 11,0                          ; X/Y displacement
        DB 3,11                          ; Width in bytes, height in rows
        DB $00,$C0,$00                   ; .... 3... ....
        DB $0C,$20,$BF                   ; ..3. .2.. 2333
        DB $32,$22,$00                   ; .3.2 .2.2 ....
        DB $00,$A8,$00                   ; .... 222. ....
        DB $02,$AA,$30                   ; ...2 2222 .3..
        DB $02,$AA,$80                   ; ...2 2222 2...
        DB $02,$AA,$30                   ; ...2 2222 .3..
        DB $00,$A8,$00                   ; .... 222. ....
        DB $32,$22,$0F                   ; .3.2 .2.2 ..33
        DB $0C,$20,$B0                   ; ..3. .2.. 23..
        DB $00,$C0,$0F                   ; .... 3... ..33

; SILENCE Music Score [called with Voices = $FC]
; -----------------------------------------------------------------------------

; Repeated music rest; BMUSIC selects the next score.
NULL:
        REST $01                         ; Rest one tick
        JP NULL                          ; muzJumP to loop [until a BMUSIC]

        DB $00

; Squid Pattern, Alt (28 Pixels Wide x 14 Pixels High)
; -----------------------------------------------------------------------------

SQUID_ALT:
        DB 0,0                           ; X/Y displacement
        DB 7,14                          ; Width in bytes, height in rows
        DB $00,$C0,$00,$00,$00,$00,$00   ; .... 3... .... .... .... .... ....
        DB $00,$FC,$00,$00,$00,$00,$00   ; .... 333. .... .... .... .... ....
        DB $0C,$03,$00,$00,$00,$00,$00   ; ..3. ...3 .... .... .... .... ....
        DB $0F,$CF,$C0,$00,$00,$00,$00   ; ..33 3.33 3... .... .... .... ....
        DB $00,$30,$FF,$C0,$00,$3F,$00   ; .... .3.. 3333 3... .... .333 ....
        DB $00,$C3,$FB,$FF,$FF,$FF,$F0   ; .... 3..3 3323 3333 3333 3333 33..
        DB $00,$3F,$FF,$FF,$FF,$FF,$FF   ; .... .333 3333 3333 3333 3333 3333
        DB $00,$CF,$FF,$FF,$FF,$FF,$F0   ; .... 3.33 3333 3333 3333 3333 33..
        DB $00,$00,$FF,$C0,$00,$3F,$00   ; .... .... 3333 3... .... .333 ....
        DB $03,$FF,$C0,$00,$00,$00,$00   ; ...3 3333 3... .... .... .... ....
        DB $0F,$C3,$00,$00,$00,$00,$00   ; ..33 3..3 .... .... .... .... ....
        DB $00,$0C,$00,$00,$00,$00,$00   ; .... ..3. .... .... .... .... ....
        DB $00,$30,$00,$00,$00,$00,$00   ; .... .3.. .... .... .... .... ....
        DB $00,$F0,$00,$00,$00,$00,$00   ; .... 33.. .... .... .... .... ....

; "OXY" Pattern (12 Pixels Wide x 5 Pixels High) "OXY"
OXYGEN_LABEL_PATTERN:
        DB 3,5                           ; Width in bytes, height in rows
        DB $FC,$CC,$CC                   ; 333. 3.3. 3.3.
        DB $CC,$CC,$CC                   ; 3.3. 3.3. 3.3.
        DB $CC,$30,$30                   ; 3.3. .3.. .3..
        DB $CC,$CC,$30                   ; 3.3. 3.3. .3..
        DB $FC,$CC,$30                   ; 333. 3.3. .3..

TREAS:
        DB "TREASURE",0

; Start of Ship Pattern (8 Pixels Wide x 20 Pixels High)
L3300:
        DB 2,20                          ; Width in bytes, height in rows
        DB $00,$02                       ; .... ...2
        DB $00,$2B                       ; .... .223
        DB $2A,$BF                       ; .222 2333
        DB $BF,$FA                       ; 2333 3322
        DB $BF,$FB                       ; 2333 3323
        DB $BF,$FB                       ; 2333 3323
        DB $BF,$FA                       ; 2333 3322
        DB $BF,$FB                       ; 2333 3323
        DB $2F,$FB                       ; .233 3323
        DB $0B,$FA                       ; ..23 3322
        DB $02,$FF                       ; ...2 3333
        DB $02,$FF                       ; ...2 3333
        DB $00,$AA                       ; .... 2222
        DB $00,$BF                       ; .... 2333
        DB $00,$BF                       ; .... 2333
        DB $00,$2F                       ; .... .233
        DB $00,$2F                       ; .... .233
        DB $00,$2F                       ; .... .233
        DB $00,$0B                       ; .... ..23
        DB $00,$0A                       ; .... ..22

; Pattern (4 Pixels Wide x 4 Pixels High)
L332A:
        DB 1,4                           ; Width in bytes, height in rows
        DB $02                           ; ...2
        DB $02                           ; ...2
        DB $0B                           ; ..23
        DB $0F                           ; ..33

; Pattern (8 Pixels Wide x 50 Pixels High)
L3330:
        DB 2,50                          ; Width in bytes, height in rows
        DB $AA,$00                       ; 2222 ....
        DB $BF,$AA                       ; 2333 2222
        DB $BF,$FF                       ; 2333 3333
        DB $BF,$FF                       ; 2333 3333
        DB $BF,$FF                       ; 2333 3333
        DB $BF,$FF                       ; 2333 3333
        DB $EB,$FF                       ; 3223 3333
        DB $FE,$AA                       ; 3332 2222
        DB $FF,$FF                       ; 3333 3333
        DB $AB,$FF                       ; 2223 3333
        DB $EE,$BA                       ; 3232 2322
        DB $EF,$BB                       ; 3233 2323
        DB $AB,$BB                       ; 2223 2323
        DB $EE,$BA                       ; 3232 2322
        DB $EF,$BB                       ; 3233 2323
        DB $AB,$BB                       ; 2223 2323
        DB $FE,$BA                       ; 3332 2322
        DB $FF,$FF                       ; 3333 3333
        DB $AA,$FF                       ; 2222 3333
        DB $FF,$AA                       ; 3333 2222
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $AA,$FF                       ; 2222 3333
        DB $2F,$AA                       ; .233 2222
        DB $2F,$FF                       ; .233 3333
        DB $0B,$FF                       ; ..23 3333
        DB $0B,$FF                       ; ..23 3333
        DB $02,$FF                       ; ...2 3333
        DB $02,$FF                       ; ...2 3333
        DB $00,$BF                       ; .... 2333
        DB $00,$BA                       ; .... 2322
        DB $00,$2F                       ; .... .233
        DB $00,$BF                       ; .... 2333
        DB $02,$FF                       ; ...2 3333
        DB $0B,$FF                       ; ..23 3333
        DB $0B,$FF                       ; ..23 3333
        DB $2F,$FF                       ; .233 3333
        DB $BF,$FF                       ; 2333 3333
        DB $FF,$FE                       ; 3333 3332
        DB $FF,$FE                       ; 3333 3332
        DB $FF,$FB                       ; 3333 3323
        DB $FF,$FB                       ; 3333 3323
        DB $FF,$EF                       ; 3333 3233
        DB $3F,$EF                       ; .333 3233
        DB $0F,$BF                       ; ..33 2333
        DB $03,$BF                       ; ...3 2333
        DB $00,$FF                       ; .... 3333

; Pattern (12 Pixels Wide x 48 Pixels High)
L3396:
        DB 3,48                          ; Width in bytes, height in rows
        DB $AA,$00,$00                   ; 2222 .... ....
        DB $FF,$AA,$00                   ; 3333 2222 ....
        DB $FF,$FF,$AA                   ; 3333 3333 2222
        DB $FF,$FF,$FF                   ; 3333 3333 3333
        DB $FA,$AF,$FF                   ; 3322 2233 3333
        DB $AF,$FA,$BF                   ; 2233 3322 2333
        DB $FF,$FF,$EF                   ; 3333 3333 3233
        DB $FF,$FF,$FA                   ; 3333 3333 3322
        DB $FF,$FF,$FF                   ; 3333 3333 3333
        DB $AB,$FF,$FF                   ; 2223 3333 3333
        DB $EE,$BA,$FF                   ; 3232 2322 3333
        DB $EF,$BB,$AB                   ; 3233 2323 2223
        DB $AB,$BB,$EE                   ; 2223 2323 3232
        DB $EE,$BA,$EF                   ; 3232 2322 3233
        DB $EF,$BB,$AB                   ; 3233 2323 2223
        DB $AB,$BB,$EE                   ; 2223 2323 3232
        DB $FE,$BA,$EF                   ; 3332 2322 3233
        DB $FF,$FF,$AB                   ; 3333 3333 2223
        DB $AA,$FF,$FE                   ; 2222 3333 3332
        DB $FF,$AA,$FF                   ; 3333 2222 3333
        DB $FF,$FF,$AA                   ; 3333 3333 2222
        DB $FF,$FF,$FF                   ; 3333 3333 3333
        DB $FF,$FF,$FF                   ; 3333 3333 3333
        DB $FF,$FA,$FF                   ; 3333 3322 3333
        DB $FF,$FA,$FF                   ; 3333 3322 3333
        DB $AA,$EB,$FF                   ; 2222 3223 3333
        DB $FF,$BA,$FF                   ; 3333 2322 3333
        DB $FE,$EF,$AA                   ; 3332 3233 2222
        DB $FE,$EF,$FF                   ; 3332 3233 3333
        DB $FB,$BF,$FF                   ; 3323 2333 3333
        DB $AF,$BF,$FF                   ; 2233 2333 3333
        DB $FE,$FF,$FF                   ; 3332 3333 3333
        DB $FE,$FF,$FF                   ; 3332 3333 3333
        DB $FB,$FF,$FF                   ; 3323 3333 3333
        DB $FB,$FF,$FF                   ; 3323 3333 3333
        DB $EA,$FF,$FF                   ; 3222 3333 3333
        DB $EF,$AA,$AA                   ; 3233 2222 2222
        DB $BF,$FF,$FF                   ; 2333 3333 3333
        DB $BF,$FF,$FF                   ; 2333 3333 3333
        DB $FF,$FF,$FF                   ; 3333 3333 3333
        DB $FF,$FF,$FF                   ; 3333 3333 3333
        DB $FF,$FF,$FF                   ; 3333 3333 3333
        DB $FF,$FF,$FF                   ; 3333 3333 3333
        DB $FF,$FF,$FC                   ; 3333 3333 333.
        DB $FF,$FF,$F0                   ; 3333 3333 33..
        DB $FF,$FF,$C0                   ; 3333 3333 3...
        DB $FF,$FC,$00                   ; 3333 333. ....
        DB $C0,$00,$00                   ; 3... .... ....

; Pattern (4 Pixels Wide x 5 Pixels High)
L3428:
        DB 1,5                           ; Width in bytes, height in rows
        DB $80                           ; 2...
        DB $A0                           ; 22..
        DB $28                           ; .22.
        DB $0A                           ; ..22
        DB $02                           ; ...2

; Pattern (4 Pixels Wide x 5 Pixels High)
L342F:
        DB $1,5                          ; Width in bytes, height in rows
        DB $80                           ; 2...
        DB $A0                           ; 22..
        DB $28                           ; .22.
        DB $0A                           ; ..22
        DB $02                           ; ...2

; Pattern (8 Pixels Wide x 9 Pixels High)
L3436:
        DB 1,9                           ; Width in bytes, height in rows
        DB $80                           ; 2...
        DB $A0                           ; 22..
        DB $28                           ; .22.
        DB $0A                           ; ..22
        DB $02                           ; ...2
        DB $0B                           ; ..23
        DB $0B                           ; ..23
        DB $2F                           ; .233
        DB $2F                           ; .233

; Pattern (8 Pixels Wide x 17 Pixels High)
L3441:
        DB 2,17                          ; Width in bytes, height in rows
        DB $00,$20                       ; .... .2..
        DB $00,$A0                       ; .... 22..
        DB $00,$A0                       ; .... 22..
        DB $02,$A0                       ; ...2 22..
        DB $02,$A2                       ; ...2 22.2
        DB $0A,$A2                       ; ..22 22.2
        DB $0A,$A8                       ; ..22 222.
        DB $2E,$A8                       ; .232 222.
        DB $2E,$A0                       ; .232 22..
        DB $BF,$E0                       ; 2333 32..
        DB $BF,$80                       ; 2333 2...
        DB $FF,$80                       ; 3333 2...
        DB $BE,$00                       ; 2332 ....
        DB $AE,$00                       ; 2232 ....
        DB $E8,$00                       ; 322. ....
        DB $FA,$00                       ; 3322 ....
        DB $E2,$80                       ; 32.2 2...

; Pattern (8 Pixels Wide x 5 Pixels High)
L3465:
        DB 1,5                           ; Width in bytes, height in rows
        DB $80                           ; 2...
        DB $A0                           ; 22..
        DB $28                           ; .22.
        DB $0A                           ; ..22
        DB $02                           ; ...2

; Pattern (8 Pixels Wide x 9 Pixels High)
L346C:
        DB 2,9                           ; Width in bytes, height in rows
        DB $FF,$82                       ; 3333 2..2
        DB $FE,$00                       ; 3332 ....
        DB $FE,$00                       ; 3332 ....
        DB $F8,$00                       ; 332. ....
        DB $F8,$00                       ; 332. ....
        DB $E0,$00                       ; 32.. ....
        DB $E0,$00                       ; 32.. ....
        DB $80,$00                       ; 2... ....
        DB $80,$00                       ; 2... ....

; Pattern (4 Pixels x 5 Pixels High)
L3480:
        DB 1,5                           ; Width in bytes, height in rows
        DB $80                           ; 2...
        DB $A0                           ; 22..
        DB $28                           ; .22.
        DB $0A                           ; ..22
        DB $02                           ; ...2

; Pattern (4 Pixels x 5 Pixels High)
L3487:
        DB 1,5                           ; Width in bytes, height in rows
        DB $80                           ; 2...
        DB $A0                           ; 22..
        DB $28                           ; .22.
        DB $0A                           ; ..22
        DB $02                           ; ...2

; Pattern (4 Pixels x 5 Pixels High)
L348E:
        DB 1,5                           ; Width in bytes, height in rows
        DB $80                           ; 2...
        DB $A0                           ; 22..
        DB $28                           ; .22.
        DB $0A                           ; ..22
        DB $02                           ; ...2

; Pattern (4 Pixels x 3 Pixels High)
L3495:
        DB 1,3                           ; Width in bytes, height in rows
        DB $80                           ; 2...
        DB $A0                           ; 22..
        DB $28                           ; .22.

; Pattern (8 Pixels x 27 Pixels High)
L349A:
        DB 2,27                          ; Width in bytes, height in rows
        DB $80,$00                       ; 2... ....
        DB $A8,$00                       ; 222. ....
        DB $BE,$80                       ; 2332 2...
        DB $BF,$E0                       ; 2333 32..
        DB $BF,$FA                       ; 2333 3322
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FA,$FF                       ; 3322 3333
        DB $FB,$BF                       ; 3323 2333
        DB $FB,$EB                       ; 3323 3223
        DB $FB,$FB                       ; 3323 3323
        DB $FA,$FB                       ; 3322 3323
        DB $FF,$BB                       ; 3333 2323
        DB $FF,$EB                       ; 3333 3223
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $3F,$FF                       ; .333 3333

; Pattern (8 Pixels x 22 Pixels High)
L34D2:
        DB 2,22                          ; Width in bytes, height in rows
        DB $A0,$00                       ; 22.. ....
        DB $88,$00                       ; 2.2. ....
        DB $8A,$80                       ; 2.22 2...
        DB $8B,$E0                       ; 2.23 32..
        DB $AB,$FA                       ; 2223 3322
        DB $FB,$FF                       ; 3323 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$AF                       ; 3333 2233
        DB $FF,$BB                       ; 3333 2323
        DB $FF,$BE                       ; 3333 2332
        DB $FF,$BF                       ; 3333 2333
        DB $FF,$AF                       ; 3333 2233
        DB $FF,$FB                       ; 3333 3323
        DB $FF,$FE                       ; 3333 3332
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FC                       ; 3333 333.
        DB $FF,$F0                       ; 3333 33..
        DB $FF,$00                       ; 3333 ....
        DB $F0,$00                       ; 33.. ....

; Pattern (8 Pixels x 13 Pixels High)
L3500:
        DB 2,13                          ; Width in bytes, height in rows
        DB $80,$00                       ; 2... ....
        DB $E0,$00                       ; 32.. ....
        DB $FA,$00                       ; 3322 ....
        DB $F8,$80                       ; 332. 2...
        DB $F8,$A8                       ; 332. 222.
        DB $B8,$BE                       ; 232. 2332
        DB $BA,$BF                       ; 2322 2333
        DB $BF,$BF                       ; 2333 2333
        DB $BF,$FF                       ; 2333 3333
        DB $BF,$FF                       ; 2333 3333
        DB $FF,$FA                       ; 3333 3322
        DB $FF,$FB                       ; 3333 3323
        DB $00,$03                       ; .... ...3

; Pattern (8 Pixels x 13 Pixels High)
L351C:
        DB 2,13                          ; Width in bytes, height in rows
        DB $00,$02                       ; .... ...2
        DB $00,$02                       ; .... ...2
        DB $80,$0B                       ; 2... ..23
        DB $E8,$0B                       ; 322. ..23
        DB $FE,$2F                       ; 3332 .233
        DB $FF,$AF                       ; 3333 2233
        DB $FF,$BB                       ; 3333 2323
        DB $FF,$BA                       ; 3333 2322
        DB $BF,$BB                       ; 2333 2323
        DB $EB,$AB                       ; 3223 2223
        DB $FB,$FB                       ; 3323 3323
        DB $03,$FF                       ; ...3 3333
        DB $00,$0F                       ; .... ..33

; Pattern (4 Pixels x 21 Pixels High)
L3538:
        DB 1,21                          ; Width in bytes, height in rows
        DB $02                           ; ...2
        DB $02                           ; ...2
        DB $0B                           ; ..23
        DB $0B                           ; ..23
        DB $2F                           ; .233
        DB $2F                           ; .233
        DB $BF                           ; 2333
        DB $BF                           ; 2333
        DB $FF                           ; 3333
        DB $FF                           ; 3333
        DB $FE                           ; 3332
        DB $FE                           ; 3332
        DB $F8                           ; 332.
        DB $F8                           ; 332.
        DB $E0                           ; 32..
        DB $A0                           ; 22..
        DB $FA                           ; 3322
        DB $FF                           ; 3333
        DB $FF                           ; 3333
        DB $F0                           ; 33..
        DB $F0                           ; 33..

; Pattern (4 Pixels x 15 Pixels High)
L354F:
        DB 1,15                          ; Width in bytes, height in rows
        DB $08                           ; ..2.
        DB $28                           ; .22.
        DB $28                           ; .22.
        DB $BA                           ; 2322
        DB $BF                           ; 2333
        DB $FF                           ; 3333
        DB $FF                           ; 3333
        DB $FE                           ; 3332
        DB $FE                           ; 3332
        DB $F8                           ; 332.
        DB $F8                           ; 332.
        DB $E0                           ; 32..
        DB $E0                           ; 32..
        DB $80                           ; 2...
        DB $80                           ; 2...

; Pattern (4 Pixels x 5 Pixels High)
L3560:
        DB 1,5                           ; Width in bytes, height in rows
        DB $A0                           ; 22..
        DB $E0                           ; 32..
        DB $E0                           ; 32..
        DB $80                           ; 2...
        DB $80                           ; 2...

; Pattern (8 Pixels x 40 Pixels High)
L3567:
        DB 2,40                          ; Width in bytes, height in rows
        DB $AA,$00                       ; 2222 ....
        DB $FF,$AA                       ; 3333 2222
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $BF,$FF                       ; 2333 3333
        DB $EA,$AB                       ; 3222 2223
        DB $FF,$FB                       ; 3333 3323
        DB $FF,$FE                       ; 3333 3332
        DB $BA,$FF                       ; 2322 3333
        DB $BB,$AB                       ; 2323 2223
        DB $BB,$EE                       ; 2323 3232
        DB $BA,$EF                       ; 2322 3233
        DB $BB,$AB                       ; 2323 2223
        DB $BB,$EE                       ; 2323 3232
        DB $BA,$EF                       ; 2322 3233
        DB $FF,$AB                       ; 3333 2223
        DB $FF,$FE                       ; 3333 3332
        DB $AA,$FF                       ; 2222 3333
        DB $FF,$AA                       ; 3333 2222
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $AA,$FF                       ; 2222 3333
        DB $FF,$AA                       ; 3333 2222
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $AA,$BF                       ; 2222 2333
        DB $FF,$EA                       ; 3333 3222
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FC,$0F                       ; 333. ..33
        DB $FC,$03                       ; 333. ...3

; Pattern (8 Pixels x 41 Pixels High)
L35B9:
        DB 2,41                          ; Width in bytes, height in rows
        DB $AA,$00                       ; 2222 ....
        DB $FF,$AA                       ; 3333 2222
        DB $FF,$FE                       ; 3333 3332
        DB $FF,$FE                       ; 3333 3332
        DB $FF,$FE                       ; 3333 3332
        DB $FF,$FE                       ; 3333 3332
        DB $FF,$FE                       ; 3333 3332
        DB $AA,$BE                       ; 2222 2332
        DB $FF,$EA                       ; 3333 3222
        DB $BF,$FE                       ; 2333 3332
        DB $BF,$FF                       ; 2333 3333
        DB $BF,$FF                       ; 2333 3333
        DB $BF,$FE                       ; 2333 3332
        DB $BF,$FE                       ; 2333 3332
        DB $BF,$FB                       ; 2333 3323
        DB $BF,$AE                       ; 2333 2232
        DB $FE,$FF                       ; 3332 3333
        DB $FB,$BF                       ; 3323 2333
        DB $AF,$EF                       ; 2233 3233
        DB $FB,$FB                       ; 3323 3323
        DB $FB,$FB                       ; 3323 3323
        DB $FE,$FE                       ; 3332 3332
        DB $FE,$FF                       ; 3332 3333
        DB $FE,$FF                       ; 3332 3333
        DB $FF,$BA                       ; 3333 2322
        DB $AA,$AF                       ; 2222 2233
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $AB,$FF                       ; 2223 3333
        DB $FE,$AF                       ; 3332 2233
        DB $FF,$FA                       ; 3333 3322
        DB $FF,$FF                       ; 3333 3333
        DB $0F,$FF                       ; ..33 3333
        DB $00,$3F                       ; .... .333
        DB $00,$03                       ; .... ...3

; Pattern (8 Pixels x 45 Pixels High)
L360D:
        DB 2,45                          ; Width in bytes, height in rows
        DB $00,$02                       ; .... ...2
        DB $00,$02                       ; .... ...2
        DB $00,$0B                       ; .... ..23
        DB $00,$0B                       ; .... ..23
        DB $00,$2F                       ; .... .233
        DB $00,$2F                       ; .... .233
        DB $00,$BF                       ; .... 2333
        DB $00,$BF                       ; .... 2333
        DB $02,$FF                       ; ...2 3333
        DB $02,$FE                       ; ...2 3332
        DB $0B,$FE                       ; ..23 3332
        DB $0B,$F8                       ; ..23 332.
        DB $2F,$F8                       ; .233 332.
        DB $AF,$E0                       ; 2233 32..
        DB $EF,$E0                       ; 3233 32..
        DB $FB,$80                       ; 3323 2...
        DB $FE,$80                       ; 3332 2...
        DB $FF,$E0                       ; 3333 32..
        DB $FF,$FA                       ; 3333 3322
        DB $AF,$F8                       ; 2233 332.
        DB $BB,$F8                       ; 2323 332.
        DB $BE,$B8                       ; 2332 232.
        DB $BF,$BA                       ; 2333 2322
        DB $AF,$BF                       ; 2233 2333
        DB $FB,$BF                       ; 3323 2333
        DB $FE,$BF                       ; 3332 2333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $00,$3F                       ; .... .333

; Pattern (8 Pixels Wide x 39 Pixels High)
L3669:
        DB 2,39                          ; Width in bytes, height in rows
        DB $80,$00                       ; 2... ....
        DB $E0,$00                       ; 32.. ....
        DB $F8,$00                       ; 332. ....
        DB $FE,$00                       ; 3332 ....
        DB $FF,$A0                       ; 3333 22..
        DB $FF,$88                       ; 3333 2.2.
        DB $FF,$8A                       ; 3333 2.22
        DB $FF,$8B                       ; 3333 2.23
        DB $BF,$AB                       ; 2333 2223
        DB $AF,$FB                       ; 2233 3323
        DB $FA,$FF                       ; 3322 3333
        DB $EF,$BF                       ; 3233 2333
        DB $EB,$EF                       ; 3223 3233
        DB $FA,$EF                       ; 3322 3233
        DB $BE,$EF                       ; 2332 3233
        DB $EB,$EF                       ; 3223 3233
        DB $FE,$EF                       ; 3332 3233
        DB $FF,$AF                       ; 3333 2233
        DB $FF,$BF                       ; 3333 2333
        DB $FE,$FF                       ; 3332 3333
        DB $BB,$FF                       ; 2323 3333
        DB $AF,$FF                       ; 2233 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $FF,$FF                       ; 3333 3333
        DB $AF,$FF                       ; 2233 3333
        DB $FA,$FF                       ; 3322 3333
        DB $FF,$AC                       ; 3333 223.
        DB $FF,$C0                       ; 3333 3...

; Eel Pattern (20 Pixels Wide x 5 Pixels High)
; -----------------------------------------------------------------------------
EEL_PATTERN:
        DB 5,0                           ; X/Y displacement
        DB 4,5                           ; Width in bytes, height in rows
        DB $00,$01,$40,$00               ; .... ...1 1... ....
        DB $50,$05,$50,$54               ; 11.. ..11 11.. 111.
        DB $14,$14,$15,$5D               ; .11. .11. .111 1131
        DB $05,$50,$05,$54               ; ..11 11.. ..11 111.
        DB $01,$40,$00,$00               ; ...1 1... .... ....

; Eel Pattern,alt (20 Pixels Wide x 5 Pixels High)
; -----------------------------------------------------------------------------
EEL_ALT:
        DB 5,0                           ; X/Y displacement
        DB 4,5                           ; Width in bytes, height in rows
        DB $01,$40,$00,$54               ; ...1 1... .... 111.
        DB $05,$50,$05,$5D               ; ..11 11.. ..11 1131
        DB $14,$14,$15,$54               ; .11. .11. .111 111.
        DB $50,$05,$50,$00               ; 11.. ..11 11.. ....
        DB $00,$01,$40,$00               ; .... ...1 1... ....

PROMPT:
        DB "NUMBER OF     PLAYERS",0
        DB $00

; Treasure Pattern (4 Pixels Wide x 4 Pixels High)
TREASURE_PATTERN:
        DB 1,4                           ; Width in bytes, height in rows
        DB $3C                           ; .33.
        DB $FF                           ; 3333
        DB $FF                           ; 3333
        DB $3C                           ; .33.

; Boat Pattern (36 Pixels Wide x 10 Pixels High)
; -----------------------------------------------------------------------------

BOAT_PATTERN:
        DB 0,0                           ; X/Y displacement
        DB 9,10                          ; Width in bytes, height in rows
        DB $00,$00,$00,$00,$00,$0A,$80,$00,$00 ; .... .... .... .... .... ..22 2... .... ....
        DB $00,$00,$00,$00,$00,$02,$00,$00,$00 ; .... .... .... .... .... ...2 .... .... ....
        DB $00,$00,$00,$00,$00,$02,$00,$00,$00 ; .... .... .... .... .... ...2 .... .... ....
        DB $00,$00,$00,$00,$00,$2A,$A0,$00,$00 ; .... .... .... .... .... .222 22.. .... ....
        DB $00,$00,$00,$00,$50,$29,$60,$00,$00 ; .... .... .... .... 11.. .221 12.. .... ....
        DB $20,$00,$A0,$AA,$AA,$AA,$A0,$05,$54 ; .2.. .... 22.. 2222 2222 2222 22.. ..11 111.
        DB $88,$02,$A2,$AA,$AA,$A9,$55,$55,$50 ; 2.2. ...2 22.2 2222 2222 2221 1111 1111 11..
        DB $02,$02,$A9,$55,$55,$55,$55,$55,$40 ; ...2 ...2 2221 1111 1111 1111 1111 1111 1...
        DB $05,$55,$55,$55,$55,$55,$55,$55,$40 ; ..11 1111 1111 1111 1111 1111 1111 1111 1...
        DB $02,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$80 ; ...2 2222 2222 2222 2222 2222 2222 2222 2...

; Octopus Pattern, Alt (20 Pixels Wide x 14 Pixels High)
; -----------------------------------------------------------------------------
OCTOPUS_ALT:
        DB 7,0                           ; X/Y displacement
OCTOPUS_ALT_BITMAP:
        DB 5,14                          ; Width in bytes, height in rows
        DB $00,$00,$3F,$00,$00           ; .... .... .333 .... ....
        DB $00,$00,$FF,$C0,$00           ; .... .... 3333 3... ....
        DB $00,$00,$FF,$C0,$00           ; .... .... 3333 3... ....
        DB $00,$3C,$FF,$C3,$C0           ; .... .33. 3333 3..3 3...
        DB $00,$CC,$DD,$CC,$30           ; .... 3.3. 3131 3.3. .3..
        DB $00,$0C,$FF,$CC,$C0           ; .... ..3. 3333 3.3. 3...
        DB $00,$0C,$3F,$0C,$00           ; .... ..3. .333 ..3. ....
        DB $3C,$30,$FF,$F0,$3C           ; .33. .3.. 3333 33.. .33.
        DB $C3,$FF,$FF,$FF,$C3           ; 3..3 3333 3333 3333 3..3
        DB $30,$0F,$33,$F0,$0C           ; .3.. ..33 .3.3 33.. ..3.
        DB $00,$30,$33,$3C,$00           ; .... .3.. .3.3 .33. ....
        DB $00,$30,$33,$03,$CC           ; .... .3.. .3.3 ...3 3.3.
        DB $03,$C3,$33,$00,$30           ; ...3 3..3 .3.3 .... .3..
        DB $00,$00,$C0,$F0,$00           ; .... .... 3... 33.. ....

; Shark Pattern (36 Pixels Wide x 11 Pixels High)
; -----------------------------------------------------------------------------

SHARK_PATTERN:
        DB 0,0                           ; X/Y displacement
        DB 9,11                          ; Width in bytes, height in rows
        DB $00,$00,$00,$F0,$00,$00,$00,$00,$00 ; .... .... .... 33.. .... .... .... .... ....
        DB $F0,$00,$00,$3F,$00,$00,$00,$00,$00 ; 33.. .... .... .333 .... .... .... .... ....
        DB $3F,$00,$00,$3F,$F0,$00,$00,$00,$00 ; .333 .... .... .333 33.. .... .... .... ....
        DB $0F,$F0,$00,$0F,$FC,$00,$00,$00,$00 ; ..33 33.. .... ..33 333. .... .... .... ....
        DB $03,$FF,$FF,$FF,$FF,$FF,$C0,$00,$00 ; ...3 3333 3333 3333 3333 3333 3... .... ....
        DB $03,$FF,$FF,$FF,$FF,$FF,$FF,$F0,$00 ; ...3 3333 3333 3333 3333 3333 3333 33.. ....
        DB $3F,$CF,$FF,$FF,$FF,$33,$3E,$FF,$00 ; .333 3.33 3333 3333 3333 .3.3 .332 3333 ....
        DB $F0,$00,$0F,$FF,$FF,$33,$3F,$FF,$F0 ; 33.. .... ..33 3333 3333 .3.3 .333 3333 33..
        DB $00,$00,$00,$3F,$FF,$FF,$FF,$FF,$C0 ; .... .... .... .333 3333 3333 3333 3333 3...
        DB $00,$00,$00,$00,$03,$FF,$FF,$F0,$00 ; .... .... .... .... ...3 3333 3333 33.. ....
        DB $00,$00,$00,$00,$0F,$00,$00,$00,$00 ; .... .... .... .... ..33 .... .... .... ....

SCODIV:
        DB "SCORE",0

; Ten data bytes at $381B; possible graphics fragment.
        DB $45
        DB $00
        DB $15
        DB $40
        DB $15
        DB $90
        DB $41
        DB $40
        DB $05
        DB $00

; Start of Ground
L3825:
        DB 3,7                           ; Width in bytes, height in rows
        DB $55,$00,$00                   ; 1111 .... ....
        DB $55,$50,$00                   ; 1111 11.. ....
        DB $55,$55,$00                   ; 1111 1111 ....
        DB $55,$55,$40                   ; 1111 1111 1...
        DB $55,$55,$50                   ; 1111 1111 11..
        DB $55,$55,$54                   ; 1111 1111 111.
        DB $55,$55,$55                   ; 1111 1111 1111

L383C:
        DB 2,2                           ; Width in bytes, height in rows
        DB $00,$01                       ; .... ...1
        DB $15,$55                       ; .111 1111

GAMOVR:
        DB "FAREWELL",0

DPRMPT:
        DB "NUMBER OF     DIVERS",0

LOGO2:
        DB "SOFTWARE FROM        SPECTRECADE     ",0

L3886:
        DB 5,5                           ; Width in bytes, height in rows
        DB $00,$05,$40,$00,$00           ; .... ..11 1... .... ....
        DB $00,$05,$50,$00,$00           ; .... ..11 11.. .... ....
        DB $05,$55,$55,$40,$00           ; ..11 1111 1111 1... ....
        DB $15,$55,$55,$55,$00           ; .111 1111 1111 1111 ....
        DB $55,$55,$55,$55,$50           ; 1111 1111 1111 1111 11..

L38A1:
        DB 3,2                           ; Width in bytes, height in rows
        DB $05,$55,$00                   ; ..11 1111 ....
        DB $55,$55,$55                   ; 1111 1111 1111

L38A9:
        DB 11,5                          ; Width in bytes, height in rows

        DB $00,$05,$55,$40,$00,$00,$00,$05,$40,$00,$00 ; .... ..11 1111 1... .... .... .... ..11 1... .... ....
        DB $00,$15,$55,$50,$00,$00,$01,$55,$50,$00,$00 ; .... .111 1111 11.. .... .... ...1 1111 11.. .... ....
        DB $00,$55,$55,$55,$40,$00,$55,$55,$55,$40,$00 ; .... 1111 1111 1111 1... .... 1111 1111 1111 1... ....
        DB $05,$55,$55,$55,$55,$00,$55,$55,$55,$50,$00 ; ..11 1111 1111 1111 1111 .... 1111 1111 1111 11.. ....
        DB $55,$55,$55,$55,$55,$55,$55,$55,$55,$55,$54 ; 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 111.

L38E2:
        DB 5,4                           ; Width in bytes, height in rows
        DB $00,$01,$54,$00,$00           ; .... ...1 111. .... ....
        DB $00,$55,$55,$00,$00           ; .... 1111 1111 .... ....
        DB $05,$55,$55,$50,$00           ; ..11 1111 1111 11.. ....
        DB $55,$55,$55,$55,$55           ; 1111 1111 1111 1111 1111

L38F8:
        DB 4,5                           ; Width in bytes, height in rows
        DB $00,$01,$55,$40               ; .... ...1 1111 1...
        DB $00,$15,$55,$40               ; .... .111 1111 1...
        DB $00,$15,$55,$40               ; .... .111 1111 1...
        DB $01,$55,$55,$40               ; ...1 1111 1111 1...
        DB $55,$55,$55,$40               ; 1111 1111 1111 1...

; Sub Pattern (40 Pixels Wide x 12 Pixels High)
; -----------------------------------------------------------------------------
SUB_PATTERN:
        DB 0,0                           ; X/Y displacement

SUB_BITMAP:
        DB 8,12                          ; Width in bytes, height in rows
        DB $00,$00,$00,$00,$3C,$00,$00,$00 ; .... .... .... .... .33. .... .... ....
        DB $00,$00,$00,$00,$30,$00,$00,$00 ; .... .... .... .... .3.. .... .... ....
        DB $00,$00,$00,$0A,$A8,$00,$00,$00 ; .... .... .... ..22 222. .... .... ....
        DB $00,$00,$00,$29,$9A,$00,$00,$00 ; .... .... .... .221 2122 .... .... ....
        DB $A0,$00,$00,$2A,$AA,$00,$00,$00 ; 22.. .... .... .222 2222 .... .... ....
        DB $A8,$00,$00,$AA,$AF,$FF,$00,$00 ; 222. .... .... 2222 2233 3333 .... ....
        DB $AA,$AA,$AA,$AA,$BA,$AA,$AA,$A0 ; 2222 2222 2222 2222 2322 2222 2222 22..
        DB $AA,$AA,$AF,$FF,$E9,$9A,$AB,$E8 ; 2222 2222 2233 3333 3221 2122 2223 322.
        DB $AC,$2A,$BA,$AA,$AA,$AA,$AA,$A8 ; 223. .222 2322 2222 2222 2222 2222 222.
        DB $0E,$AA,$E9,$99,$9A,$AA,$AA,$A0 ; ..32 2222 3221 2121 2122 2222 2222 22..
        DB $0C,$2A,$EA,$AA,$AA,$AA,$AA,$00 ; ..3. .222 3222 2222 2222 2222 2222 ....
        DB $00,$00,$2A,$AA,$AA,$AA,$A8,$00 ; .... .... .222 2222 2222 2222 222. ....

; Clam Pattern, Alt (8 Pixels Wide x 5 Pixels High)
CLAM_ALT:
        DB 13,0                          ; X/Y displacement
        DB 2,5                           ; Width in bytes, height in rows
        DB $0F,$F0                       ; ..33 33..
        DB $35,$5C                       ; .311 113.
        DB $FF,$FF                       ; 3333 3333
        DB $35,$5C                       ; .311 113.
        DB $0F,$F0                       ; ..33 33..

; Clam Pattern (8 Pixels Wide x 9 Pixels High)
CLAM_PATTERN:
        DB 13,0                          ; X/Y displacement
        DB 2,9                           ; Width in bytes, height in rows
        DB $03,$F0                       ; ...3 33..
        DB $0D,$5F                       ; ..31 1133
        DB $35,$FC                       ; .311 333.
        DB $3F,$00                       ; .333 ....
        DB $C0,$00                       ; 3... ....
        DB $3F,$00                       ; .333 ....
        DB $35,$FC                       ; .311 333.
        DB $0D,$5F                       ; ..31 1133
        DB $03,$F0                       ; ...3 33..

        DB $00
        DB $00
        DB $00

; Octopus Pattern (20 Pixels Wide x 14 Pixels High)
; -----------------------------------------------------------------------------
OCTOPUS_PATTERN:
        DB 7,0                           ; X/Y displacement
        DB 5,14                          ; Width in bytes, height in rows
        DB $00,$00,$3F,$00,$00           ; .... .... .333 .... ....
        DB $00,$00,$FF,$C0,$00           ; .... .... 3333 3... ....
        DB $00,$00,$FF,$C0,$00           ; .... .... 3333 3... ....
        DB $00,$C0,$FF,$C0,$F0           ; .... 3... 3333 3... 33..
        DB $03,$30,$EE,$C3,$0C           ; ...3 .3.. 3232 3..3 ..3.
        DB $00,$0C,$FF,$C3,$30           ; .... ..3. 3333 3..3 .3..
        DB $00,$0C,$3F,$0C,$00           ; .... ..3. .333 ..3. ....
        DB $0C,$30,$FF,$F0,$0C           ; ..3. .3.. 3333 33.. ..3.
        DB $33,$3F,$FF,$FF,$F3           ; .3.3 .333 3333 3333 33.3
        DB $C0,$CF,$C3,$C0,$03           ; 3... 3.33 3..3 3... ...3
        DB $30,$30,$C3,$F0,$00           ; .3.. .3.. 3..3 33.. ....
        DB $00,$C3,$0C,$0C,$C0           ; .... 3..3 ..3. ..3. 3...
        DB $03,$03,$0C,$03,$00           ; ...3 ...3 ..3. ...3 ....
        DB $03,$3C,$03,$00,$00           ; ...3 .33. ...3 .... ....

; Party Sub, Alt (32 Pixels Wide x 12 Pixels High)
; -----------------------------------------------------------------------------

SUB_ALT:
        DB 0,0                           ; X/Y displacement
        DB 8,12                          ; Width in bytes, height in rows
        DB $00,$00,$00,$00,$3C,$00,$00,$00 ; .... .... .... .... .33. .... .... ....
        DB $00,$00,$00,$00,$30,$00,$00,$00 ; .... .... .... .... .3.. .... .... ....
        DB $00,$00,$00,$0A,$A8,$00,$00,$00 ; .... .... .... ..22 222. .... .... ....
        DB $00,$00,$00,$29,$9A,$00,$00,$00 ; .... .... .... .221 2122 .... .... ....
        DB $A0,$00,$00,$2A,$AA,$00,$00,$00 ; 22.. .... .... .222 2222 .... .... ....
        DB $A8,$00,$00,$AA,$AF,$FF,$00,$00 ; 222. .... .... 2222 2233 3333 .... ....
        DB $AA,$AA,$AA,$AA,$BA,$AA,$AA,$A0 ; 2222 2222 2222 2222 2322 2222 2222 22..
        DB $AA,$AA,$AF,$FF,$E9,$AA,$AB,$E8 ; 2222 2222 2233 3333 3221 2222 2223 322.
        DB $A0,$2A,$BA,$AA,$AA,$AA,$AA,$A8 ; 22.. .222 2322 2222 2222 2222 2222 222.
        DB $0E,$AA,$E9,$99,$9A,$AA,$AA,$A0 ; ..32 2222 3221 2121 2122 2222 2222 22..
        DB $00,$2A,$EA,$AA,$AA,$AA,$AA,$00 ; .... .222 3222 2222 2222 2222 2222 ....
        DB $00,$00,$2A,$AA,$AA,$AA,$A8,$00 ; .... .... .222 2222 2222 2222 222. ....

; Crab (8 Pixels Wide x 6 Pixel Height)
; -----------------------------------------------------------------------------
CRAB_PATTERN:
        DB 13,0                          ; X/Y displacement
        DB 2,6                           ; Width in bytes, height in rows
        DB $0C,$C0                       ; ..3. 3...
        DB $3F,$F0                       ; .333 33..
        DB $FB,$BC                       ; 3323 233.
        DB $3F,$F0                       ; .333 33..
        DB $30,$30                       ; .3.. .3..
        DB $3C,$F0                       ; .33. 33..

; Crab, Alt (8 Pixels Wide x 6 Pixel Height)
; -----------------------------------------------------------------------------
CRAB_ALT:
        DB 13,0                          ; X/Y displacement
        DB 2,6                           ; Width in bytes, height in rows
        DB $0C,$C0                       ; ..3. 3...
        DB $3F,$F0                       ; .333 33..
        DB $F3,$3C                       ; 33.3 .33.
        DB $3F,$F0                       ; .333 33..
        DB $30,$30                       ; .3.. .3..
        DB $0C,$C0                       ; ..3. 3...

; "COVE" String
COVE:
        DB "COVE",0

; Two data bytes at $3A6C.
        DB $A0
        DB $00

; Nosefish Pattern (16 Pixels Wide x 8 Pixels High)
; -----------------------------------------------------------------------------
NOSEFISH_PATTERN:
        DB 9,0                           ; X/Y displacement
        DB 4,8                           ; Width in bytes, height in rows
        DB $00,$55,$40,$00               ; .... 1111 1... ....
        DB $01,$55,$50,$00               ; ...1 1111 11.. ....
        DB $21,$55,$74,$00               ; .2.1 1111 131. ....
        DB $A1,$55,$54,$10               ; 22.1 1111 111. .1..
        DB $A9,$69,$55,$40               ; 2221 1221 1111 1...
        DB $81,$5A,$55,$00               ; 2..1 1122 1111 ....
        DB $01,$69,$54,$00               ; ...1 1221 111. ....
        DB $00,$55,$50,$00               ; .... 1111 11.. ....

; Nosefish Pattern, Alt (16 Pixels Wide x 8 Pixels High)
; -----------------------------------------------------------------------------
NOSEFISH_ALT:
        DB 9,0                           ; X/Y displacement
        DB 4,8                           ; Width in bytes, height in rows
        DB $00,$55,$40,$00               ; .... 1111 1... ....
        DB $01,$55,$50,$00               ; ...1 1111 11.. ....
        DB $81,$55,$74,$00               ; 2..1 1111 131. ....
        DB $A1,$69,$54,$00               ; 22.1 1221 111. ....
        DB $A9,$5A,$55,$00               ; 2221 1122 1111 ....
        DB $81,$69,$55,$50               ; 2..1 1221 1111 11..
        DB $01,$55,$54,$00               ; ...1 1111 111. ....
        DB $00,$55,$50,$00               ; .... 1111 11.. ....

; Octopus Pattern (20 Pixels Wide x 14 Pixels High)
; -----------------------------------------------------------------------------
OCTP3:
        DB 7,0                           ; X/Y displacement
        DB 5,14                          ; Width in bytes, height in rows
        DB $00,$00,$FC,$00,$00           ; .... .... 333. .... ....
        DB $00,$03,$FF,$00,$00           ; .... ...3 3333 .... ....
        DB $00,$03,$FF,$03,$00           ; .... ...3 3333 ...3 ....
        DB $0F,$03,$FF,$0C,$C0           ; ..33 ...3 3333 ..3. 3...
        DB $30,$C3,$77,$30,$C0           ; .3.. 3..3 1313 .3.. 3...
        DB $00,$C3,$FF,$0C,$00           ; .... 3..3 3333 ..3. ....
        DB $00,$30,$FC,$30,$00           ; .... .3.. 333. .3.. ....
        DB $3C,$33,$FF,$C0,$00           ; .33. .3.3 3333 3... ....
        DB $C3,$3F,$FF,$FF,$C0           ; 3..3 .333 3333 3333 3...
        DB $C0,$CC,$CF,$C0,$30           ; 3... 3.3. 3.33 3... .3..
        DB $30,$30,$CF,$30,$C0           ; .3.. .3.. 3.33 .3.. 3...
        DB $00,$33,$03,$0C,$00           ; .... .3.3 ...3 ..3. ....
        DB $03,$C3,$03,$03,$C0           ; ...3 3..3 ...3 ...3 3...
        DB $00,$0C,$00,$C0,$00           ; .... ..3. .... 3... ....

; Dead Diver Pattern (20 Pixels Wide x 8 Pixels High)
; -----------------------------------------------------------------------------
DEADPT:
        DB 0,0                           ; X/Y displacement
        DB 5,8                           ; Width in bytes, height in rows
        DB $02,$80,$00,$00,$00           ; ...2 2... .... .... ....
        DB $08,$2A,$A9,$AA,$BC           ; ..2. .222 2221 2222 233.
        DB $0C,$02,$A9,$AA,$E9           ; ..3. ...2 2221 2222 3221
        DB $3A,$A8,$15,$56,$15           ; .322 222. .111 1112 .111
        DB $20,$00,$15,$56,$08           ; .2.. .... .111 1112 ..2.
        DB $20,$00,$00,$08,$00           ; .2.. .... .... ..2. ....
        DB $30,$00,$00,$20,$00           ; .3.. .... .... .2.. ....
        DB $C0,$00,$00,$C0,$00           ; 3... .... .... 3... ....

; Swordfish Pattern (32 Pixels Wide x 11 Pixels High)
; -----------------------------------------------------------------------------

SWORDFISH_PATTERN:
        DB 0,0                           ; X/Y displacement
        DB 8,11                          ; Width in bytes, height in rows
        DB $00,$00,$00,$00,$3C,$00,$00,$00 ; .... .... .... .... .33. .... .... ....
        DB $00,$00,$00,$00,$0F,$00,$00,$00 ; .... .... .... .... ..33 .... .... ....
        DB $C0,$00,$00,$00,$0F,$C0,$00,$00 ; 3... .... .... .... ..33 3... .... ....
        DB $30,$00,$00,$00,$FF,$F0,$00,$00 ; .3.. .... .... .... 3333 33.. .... ....
        DB $3C,$00,$03,$FF,$FF,$FF,$00,$00 ; .33. .... ...3 3333 3333 3333 .... ....
        DB $0F,$3F,$FF,$FF,$FF,$FE,$C0,$00 ; ..33 .333 3333 3333 3333 3332 3... ....
        DB $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; ..33 3333 3333 3333 3333 3333 3333 3333
        DB $0F,$03,$FF,$FF,$FF,$FC,$00,$00 ; ..33 ...3 3333 3333 3333 333. .... ....
        DB $3C,$00,$3F,$FF,$FF,$FF,$C0,$00 ; .33. .... .333 3333 3333 3333 3... ....
        DB $30,$00,$30,$00,$03,$C0,$00,$00 ; .3.. .... .3.. .... ...3 3... .... ....
        DB $C0,$00,$00,$00,$3F,$00,$00,$00 ; 3... .... .... .... .333 .... .... ....

; It looks like these eight bytes SHOULD have been the bottom row of
; the Swordfish Pattern, but the Y Size used was 11 instead of 12
        DB $00,$00,$00,$F0,$00,$00,$00,$00

; Swordfish Pattern, Alt (32 Pixels Wide x 11 Pixels High)
; -----------------------------------------------------------------------------

SWORDFISH_ALT:
        DB 0,0                           ; X/Y displacement
        DB 8,12                          ; XY Size
        DB $00,$00,$00,$00,$3C,$00,$00,$00
        DB $00,$00,$00,$00,$0F,$00,$00,$00
        DB $30,$00,$00,$00,$0F,$C0,$00,$00
        DB $0C,$00,$00,$00,$FF,$F0,$00,$00
        DB $0F,$00,$03,$FF,$FF,$FF,$00,$00
        DB $03,$FF,$FF,$FF,$FF,$FD,$C0,$00
        DB $03,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB $03,$C3,$FF,$FF,$FF,$FF,$00,$00
        DB $0F,$00,$3F,$FF,$FF,$FC,$00,$00
        DB $0C,$00,$C0,$00,$03,$C0,$00,$00
        DB $30,$00,$00,$00,$0F,$00,$00,$00
        DB $00,$00,$00,$00,$3C,$00,$00,$00

; Shark Pattern, Alt (and for Title Screen (36 Pixels Wide x 11 Pixels High)
; -----------------------------------------------------------------------------

SHARK_ALT:
        DB 0,0                           ; X/Y displacement
SHARK_ALT_BITMAP:
        DB 9,11                          ; Width in bytes, height in rows
        DB $00,$00,$03,$C0,$00,$00,$00,$00,$00 ; .... .... ...3 3... .... .... .... .... ....
        DB $00,$00,$00,$FC,$00,$00,$00,$00,$00 ; .... .... .... 333. .... .... .... .... ....
        DB $F0,$00,$00,$FF,$C0,$00,$00,$00,$00 ; 33.. .... .... 3333 3... .... .... .... ....
        DB $3F,$00,$00,$3F,$F0,$00,$00,$00,$00 ; .333 .... .... .333 33.. .... .... .... ....
        DB $0F,$FF,$FF,$FF,$FF,$FF,$C0,$00,$00 ; ..33 3333 3333 3333 3333 3333 3... .... ....
        DB $03,$FF,$FF,$FF,$FF,$FF,$FF,$F0,$00 ; ...3 3333 3333 3333 3333 3333 3333 33.. ....
        DB $03,$FF,$FF,$FF,$FF,$FF,$FE,$FF,$00 ; ...3 3333 3333 3333 3333 3333 3332 3333 ....
        DB $3F,$C0,$0F,$FF,$FF,$FF,$FF,$FF,$F0 ; .333 3... ..33 3333 3333 3333 3333 3333 33..
        DB $F0,$00,$00,$3F,$FF,$FF,$F0,$0F,$C0 ; 33.. .... .... .333 3333 3333 33.. ..33 3...
        DB $00,$00,$00,$00,$03,$FF,$FF,$00,$00 ; .... .... .... .... ...3 3333 3333 .... ....
        DB $00,$00,$00,$00,$03,$C0,$00,$00,$00 ; .... .... .... .... ...3 3... .... .... ....

; Sailfish Pattern (35 Pixels Wide x 11 Pixels High)
; -----------------------------------------------------------------------------

SAILFISH_PATTERN:
        DB 0,0                           ; X/Y displacement
        DB 7,11                          ; Width in bytes, height in rows
        DB $00,$00,$00,$05,$50,$00,$00   ; .... .... .... ..11 11.. .... ....
        DB $00,$00,$05,$55,$54,$00,$00   ; .... .... ..11 1111 111. .... ....
        DB $C0,$01,$55,$55,$55,$00,$00   ; 3... ...1 1111 1111 1111 .... ....
        DB $30,$05,$55,$57,$FF,$C0,$00   ; .3.. ..11 1111 1113 3333 3... ....
        DB $3C,$05,$57,$FF,$FF,$FC,$00   ; .33. ..11 1113 3333 3333 333. ....
        DB $0F,$3F,$FF,$FF,$FF,$FB,$00   ; ..33 .333 3333 3333 3333 3323 ....
        DB $0F,$FF,$FF,$FF,$FF,$FF,$FF   ; ..33 3333 3333 3333 3333 3333 3333
        DB $0F,$03,$FF,$FF,$FF,$FC,$00   ; ..33 ...3 3333 3333 3333 333. ....
        DB $3C,$00,$3F,$FF,$FF,$F0,$00   ; .33. .... .333 3333 3333 33.. ....
        DB $30,$00,$30,$00,$0F,$00,$00   ; .3.. .... .3.. .... ..33 .... ....
        DB $C0,$00,$00,$00,$FC,$00,$00   ; 3... .... .... .... 333. .... ....

PLAYUP:
        DB "PLAYER   UP",0

        DB $00
        DB $00

; Sailfish Pattern, Alt (35 Pixels Wide x 12 Pixels High)
; -----------------------------------------------------------------------------

SAILFISH_ALT:
        DB 0,0                           ; X/Y displacement
        DB 7,12                          ; Width in bytes, height in rows
        DB $00,$00,$00,$05,$50,$00,$00   ; .... .... .... ..11 11.. .... ....
        DB $00,$00,$05,$55,$54,$00,$00   ; .... .... ..11 1111 111. .... ....
        DB $30,$01,$55,$55,$55,$00,$00   ; .3.. ...1 1111 1111 1111 .... ....
        DB $0C,$05,$55,$57,$FF,$C0,$00   ; ..3. ..11 1111 1113 3333 3... ....
        DB $0F,$05,$57,$FF,$FF,$FC,$00   ; ..33 ..11 1113 3333 3333 333. ....
        DB $03,$FF,$FF,$FF,$FF,$FB,$00   ; ...3 3333 3333 3333 3333 3323 ....
        DB $03,$FF,$FF,$FF,$FF,$FF,$FF   ; ...3 3333 3333 3333 3333 3333 3333
        DB $03,$C3,$FF,$FF,$FF,$F0,$00   ; ...3 3..3 3333 3333 3333 33.. ....
        DB $0F,$00,$3F,$FF,$FF,$FC,$00   ; ..33 .... .333 3333 3333 333. ....
        DB $0C,$00,$C0,$00,$0F,$00,$00   ; ..3. .... 3... .... ..33 .... ....
        DB $30,$00,$00,$00,$3C,$00,$00   ; .3.. .... .... .... .33. .... ....
        DB $00,$00,$00,$00,$F0,$00,$00   ; .... .... .... .... 33.. .... ....

; Squid (28 Pixels Wide x 14 Pixels High)
; -----------------------------------------------------------------------------

SQUID_PATTERN:
        DB 3,0                           ; X/Y displacement
        DB 7,14                          ; Width in bytes, height in rows
        DB $03,$00,$00,$00,$00,$00,$00   ; ...3 .... .... .... .... .... ....
        DB $00,$FC,$00,$00,$00,$00,$00   ; .... 333. .... .... .... .... ....
        DB $F0,$03,$00,$00,$00,$00,$00   ; 33.. ...3 .... .... .... .... ....
        DB $0F,$FF,$C0,$00,$00,$00,$00   ; ..33 3333 3... .... .... .... ....
        DB $00,$00,$FF,$F0,$00,$3F,$00   ; .... .... 3333 33.. .... .333 ....
        DB $00,$0F,$F3,$FF,$FF,$FF,$F0   ; .... ..33 33.3 3333 3333 3333 33..
        DB $0F,$FF,$FF,$FF,$FF,$FF,$FF   ; ..33 3333 3333 3333 3333 3333 3333
        DB $00,$0F,$FF,$FF,$FF,$FF,$F0   ; .... ..33 3333 3333 3333 3333 33..
        DB $00,$00,$FF,$F0,$00,$3F,$00   ; .... .... 3333 33.. .... .333 ....
        DB $3F,$FF,$C0,$00,$00,$00,$00   ; .333 3333 3... .... .... .... ....
        DB $F0,$03,$00,$00,$00,$00,$00   ; 33.. ...3 .... .... .... .... ....
        DB $00,$0C,$00,$00,$00,$00,$00   ; .... ..3. .... .... .... .... ....
        DB $00,$F0,$00,$00,$00,$00,$00   ; .... 33.. .... .... .... .... ....
        DB $0F,$00,$00,$00,$00,$00,$00   ; ..33 .... .... .... .... .... ....

; Chest (16 Pixels Wide x 13 Pixels High)
; -----------------------------------------------------------------------------
CHEST_PATTERN:
        DB 4,13                          ; Width in bytes, height in rows
        DB $00,$03,$F0,$00               ; .... ...3 33.. ....
        DB $03,$FF,$AF,$00               ; ...3 3333 2233 ....
        DB $00,$EA,$FA,$C0               ; .... 3222 3322 3...
        DB $00,$3E,$BF,$FC               ; .... .332 2333 333.
        DB $3F,$FF,$EA,$AC               ; .333 3333 3222 223.
        DB $EB,$D5,$7F,$EF               ; 3223 3111 1333 3233
        DB $EA,$BD,$55,$7F               ; 3222 2331 1111 1333
        DB $EA,$AF,$FF,$FC               ; 3222 2233 3333 333.
        DB $EA,$AE,$AA,$AC               ; 3222 2232 2222 223.
        DB $3E,$AE,$AA,$AC               ; .332 2232 2222 223.
        DB $03,$EE,$AA,$AC               ; ...3 3232 2222 223.
        DB $00,$3E,$AA,$AC               ; .... .332 2222 223.
        DB $00,$03,$FF,$F0               ; .... ...3 3333 33..

; Anchor (16 Pixels Wide x 11 Pixels High)
; -----------------------------------------------------------------------------
ANCHOR_PATTERN:
        DB 4,11                          ; Width in bytes, height in rows
        DB $00,$FC,$0F,$00               ; .... 333. ..33 ....
        DB $00,$03,$F3,$00               ; .... ...3 33.3 ....
        DB $30,$00,$3F,$C0               ; .3.. .... .333 3...
        DB $FC,$00,$C0,$3F               ; 333. .... 3... .333
        DB $30,$03,$00,$00               ; .3.. ...3 .... ....
        DB $30,$0C,$00,$00               ; .3.. ..3. .... ....
        DB $0C,$30,$00,$00               ; ..3. .3.. .... ....
        DB $03,$C0,$00,$00               ; ...3 3... .... ....
        DB $03,$C0,$30,$00               ; ...3 3... .3.. ....
        DB $00,$3F,$FC,$00               ; .... .333 333. ....
        DB $00,$00,$30,$00               ; .... .... .3.. ....

; Seahorse Pattern (12 Pixels Wide x 17 Pixels High)
; -----------------------------------------------------------------------------
SEAHORSE_PATTERN:
        DB 11,0                          ; X/Y displacement
        DB 3,17                          ; Width in bytes, height in rows
        DB $00,$30,$00                   ; .... .3.. ....
        DB $00,$3C,$00                   ; .... .33. ....
        DB $00,$FF,$00                   ; .... 3333 ....
        DB $03,$FE,$C0                   ; ...3 3332 3...
        DB $00,$3F,$FC                   ; .... .333 333.
        DB $00,$FF,$FF                   ; .... 3333 3333
        DB $03,$FC,$00                   ; ...3 333. ....
        DB $00,$3C,$00                   ; .... .33. ....
        DB $01,$3F,$00                   ; ...1 .333 ....
        DB $01,$7F,$00                   ; ...1 1333 ....
        DB $01,$7F,$C0                   ; ...1 1333 3...
        DB $01,$3F,$C0                   ; ...1 .333 3...
        DB $00,$3F,$C0                   ; .... .333 3...
        DB $30,$3F,$00                   ; .3.. .333 ....
        DB $C0,$FC,$00                   ; 3... 333. ....
        DB $F3,$F0,$00                   ; 33.3 33.. ....
        DB $3F,$00,$00                   ; .333 .... ....

; Seahorse Pattern, Alt (12 Pixels Wide x 18 Pixels High)
; -----------------------------------------------------------------------------
SEAHORSE_ALT:
        DB 11,0                          ; X/Y displacement
        DB 3,18                          ; Width in bytes, height in rows
        DB $00,$00,$00                   ; .... .... ....
        DB $00,$30,$00                   ; .... .3.. ....
        DB $00,$3C,$00                   ; .... .33. ....
        DB $00,$FF,$00                   ; .... 3333 ....
        DB $03,$FE,$C0                   ; ...3 3332 3...
        DB $00,$3F,$FC                   ; .... .333 333.
        DB $00,$FF,$FF                   ; .... 3333 3333
        DB $03,$FF,$00                   ; ...3 3333 ....
        DB $00,$0F,$00                   ; .... ..33 ....
        DB $05,$0F,$C0                   ; ..11 ..33 3...
        DB $01,$5F,$C0                   ; ...1 1133 3...
        DB $01,$5F,$F0                   ; ...1 1133 33..
        DB $00,$4F,$F0                   ; .... 1.33 33..
        DB $0C,$0F,$F0                   ; ..3. ..33 33..
        DB $33,$0F,$C0                   ; .3.3 ..33 3...
        DB $30,$3F,$00                   ; .3.. .333 ....
        DB $0F,$FC,$00                   ; ..33 333. ....
        DB $03,$C0,$00                   ; ...3 3... ....

; Turtle Pattern (20 Pixels Wide x 7 Pixels High)
; -----------------------------------------------------------------------------
TURTLE_PATTERN:
        DB 7,0                           ; X/Y displacement
        DB 5,7                           ; Width in bytes, height in rows
        DB $00,$3F,$FF,$00,$00           ; .... .333 3333 .... ....
        DB $00,$D7,$75,$C0,$00           ; .... 3113 1311 3... ....
        DB $03,$5D,$5D,$70,$54           ; ...3 1131 1131 13.. 111.
        DB $0F,$FF,$FF,$FD,$75           ; ..33 3333 3333 3331 1311
        DB $56,$BF,$FF,$A5,$55           ; 1112 2333 3333 2211 1111
        DB $0A,$80,$00,$A8,$00           ; ..22 2... .... 222. ....
        DB $0A,$00,$00,$28,$00           ; ..22 .... .... .22. ....

; Turtle Pattern, Alt (20 Pixels Wide x 7 Pixels High)
; -----------------------------------------------------------------------------
TURTLE_ALT:
        DB 7,0                           ; X/Y displacement
        DB 5,7                           ; Width in bytes, height in rows
        DB $00,$3F,$FF,$00,$00           ; .... .333 3333 .... ....
        DB $00,$D7,$75,$C0,$54           ; .... 3113 1311 3... 111.
        DB $03,$5D,$5D,$70,$75           ; ...3 1131 1131 13.. 1311
        DB $43,$FF,$FF,$FD,$55           ; 1..3 3333 3333 3331 1111
        DB $16,$BF,$FF,$A5,$00           ; .112 2333 3333 2211 ....
        DB $02,$80,$00,$A0,$00           ; ...2 2... .... 22.. ....
        DB $00,$A0,$02,$80,$00           ; .... 22.. ...2 2... ....

; Snark Pattern (4 Pixels Wide x 3 Pixels High)
; -----------------------------------------------------------------------------
SNARK_PATTERN:
        DB 13,0                          ; X/Y displacement
        DB 2,3                           ; Width in bytes, height in rows
        DB $CF,$00                       ; 3.33 ....
        DB $3D,$C0                       ; .331 3...
        DB $CF,$00                       ; 3.33 ....

; Snark Pattern, Alt (4 Pixels Wide x 3 Pixels High)
; -----------------------------------------------------------------------------
SNARK_ALT:
        DB 13,0                          ; X/Y displacement
        DB 2,3                           ; Width in bytes, height in rows
        DB $3F,$00                       ; .333 ....
        DB $FD,$C0                       ; 3331 3...
        DB $3F,$00                       ; .333 ....

; Yellow Anim Pattern, Alt (8 Pixels Wide x 6 Pixels High)
; -----------------------------------------------------------------------------
YELLOW_FISH_ALT:
        DB 13,0                          ; X/Y displacement
        DB 2,6                           ; Width in bytes, height in rows
        DB $28,$00                       ; .22. ....
        DB $0A,$00                       ; ..22 ....
        DB $AA,$80                       ; 2222 2...
        DB $2A,$E0                       ; .222 32..
        DB $82,$80                       ; 2..2 2...
        DB $02,$00                       ; ...2 ....

; Generic Fish Pattern 2, (16 Pixels Wide x 4 Pixels High)
; -----------------------------------------------------------------------------
GENERIC_FISH_2:
        DB 8,0                           ; X/Y displacement
        DB 4,4                           ; Width in bytes, height in rows
        DB $00,$00,$50,$00               ; .... .... 11.. ....
        DB $50,$FF,$FF,$80               ; 11.. 3333 3333 2...
        DB $07,$FF,$FF,$FF               ; ..13 3333 3333 3333
        DB $10,$00,$04,$00               ; .1.. .... ..1. ....

; Generic Fish Pattern 2, Alt (16 Pixels Wide x 4 Pixels High)
; -----------------------------------------------------------------------------
GENERIC_FISH_2_ALT:
        DB 8,0                           ; X/Y displacement
        DB 4,4                           ; Width in bytes, height in rows
        DB $00,$00,$50,$00               ; .... .... 11.. ....
        DB $10,$FF,$FF,$80               ; .1.. 3333 3333 2...
        DB $07,$FF,$FF,$FF               ; ..13 3333 3333 3333
        DB $50,$00,$01,$00               ; 11.. .... ...1 ....

LOGO:
        DB "   (C) 1983         SPECTRE SYSTEMS  ",0

TOURNAMENT_TEXT:
        DB "*TOURNAMENT LEVEL*",0

; 80 zero bytes of cartridge padding.
        DEFS $50

; Sound Effect made when Player is HOME Safe [lower pitched "DING"]

; Sound effect for returning safely to the boat.
HOMER:
        MASTER OA2-1                     ; set TONMO to $46
        JP DING_REST                     ; muzJumP to DING+2

; Sound Effect made when Player is DEAD (x2)

; Sound effect for losing a diver.
MDEAD:
        MASTER $90
        REST $05
; Duration= TC= TB= TA=
        NOTE3 $28, A1,CS2, E2
        NOTE3 $28, E1,GS1, B1
        MASTER OA3                       ; set TONMO to $23
        REST $10
        JP MUZRET                        ; muzJumP to $4F58 [in RAM]

; Sound Effect made when Player picks up PEARL

; Sound effect for collecting a pearl.
DING:
        MASTER OA3                       ; set TONMO to $23
DING_REST:
        REST $05
        DB $91                           ; Push music loop count 2 (BIOS alias of $A1)
DING_DECAY_LOOP:
; [two times TRIANGLE DECAY ENVELOPE]
        VOLUME $FF,$0F                   ; VA = 15, VB = 15, VC= 15
        NOTE3 $01, E3,$24,$23
        VOLUME $EE,$0E                   ; VA = 14, VB = 14, VC= 14
        NOTE3 $01, E3,$24,$23
        VOLUME $DD,$0D                   ; VA = 13, VB = 13, VC= 13
        NOTE3 $01, E3,$24,$23
        VOLUME $CC,$0C                   ; VA = 12, VB = 12, VC= 12
        NOTE3 $01, E3,$24,$23
        VOLUME $BB,$0B                   ; VA = 11, VB = 11, VC= 11
        NOTE3 $01, E3,$24,$23
        VOLUME $AA,$0A                   ; VA = 10, VB = 10, VC= 10
        NOTE3 $01, E3,$24,$23
        VOLUME $99,$09                   ; VA = 9, VB = 9, VC= 9
        NOTE3 $01, E3,$24,$23
        VOLUME $88,$08                   ; VA = 8, VB = 8, VC= 8
        NOTE3 $01, E3,$24,$23
        VOLUME $77,$07                   ; VA = 7, VB = 7, VC= 7
        NOTE3 $01, E3,$24,$23
        VOLUME $66,$06                   ; VA = 6, VB = 6, VC= 6
        NOTE3 $01, E3,$24,$23
        VOLUME $55,$05                   ; VA = 5, VB = 5, VC= 5
        NOTE3 $01, E3,$24,$23
        VOLUME $44,$04                   ; VA = 4, VB = 4, VC= 4
        NOTE3 $01, E3,$24,$23
        VOLUME $33,$03                   ; VA = 3, VB = 3, VC= 3
        NOTE3 $01, E3,$24,$23
        VOLUME $22,$02                   ; VA = 2, VB = 2, VC= 2
        NOTE3 $01, E3,$24,$23
        VOLUME $11,$01                   ; VA = 1, VB = 1, VC= 1
        NOTE3 $01, E3,$24,$23
        DSJNZ DING_DECAY_LOOP

        REST $05
        MASTER OA3                       ; set TONMO to $23
        JP MUZRET                        ; muzJumP to $4F58 [in RAM]
