; Smooth shot hook for Micro Machines Military (Battle Arena / weapons)
; Patched at $0049728: jmp $000E4000
; Recomputes the weapon muzzle vector from the shooter's 10-bit angle $D08A
; using the game's sine table and 10-bit velocity routine.
        org     $000E4000

smooth_shot:
        movem.l d0-d2/d5/a0-a3,-(sp)
        move.w  $FFFFD08A.l,d0
        move.w  #5,d1
        lea.l   $00043B64.l,a3
        jsr     $0004AAF6.l
        move.l  d0,$FFFFD702.l
        move.l  d1,$FFFFD706.l
        movem.l (sp)+,d0-d2/d5/a0-a3
        andi.w  #$1f,d2
        cmp.w   #$10,d2
        jmp     $00049730.l
