; Smooth shell angle hook for Micro Machines Military.
; Replaces the input hook's first jsr $7424; at $E3DE4 we jmp here.
; The player's bullet table is at $EDA0; $EDA6 is its 10-bit direction.
        org     $000E4200

shell_hook:
        movem.l d0,-(sp)
        tst.w   $FFFFEDA4.l
        beq.s   done
        cmpi.w  #1,$FFFFEDAE.l
        bne.s   done
        move.w  $FFFFD08A.l,d0
        andi.w  #$3FF,d0
        move.w  d0,$FFFFEDA6.l
done:
        movem.l (sp)+,d0
        jsr     $7424
        move.b  $A10005.l,d7
        jmp     $000E3DEE.l
