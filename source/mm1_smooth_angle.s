; Smooth Angle hook v3 for Micro Machines (Europe) 1993
; Input hook at $080100 (from $00627C): reads XE-1AP Port B in VBlank and
; adjusts player 1 angle $FFFFA656 directly (only when a race is active, $8052 != 0).
; Steering hook at $080000 (from $001ED6): keeps the analog angle for player 1.
        org     $080000

steer_hook:
        move.w  a0,d1
        cmpi.w  #$A612,d1
        bne.w   fallback_obj
        tst.b   $FFFF800D.l
        beq.w   fallback_player
        move.w  $FFFFA656.l,d0
        jmp     $00001EDE.l
fallback_player:
        move.w  d0,$FFFFA656.l
        jmp     $00001EDE.l
fallback_obj:
        move.w  d0,$44(a0)
        jmp     $00001EDE.l

        org     $080100
input_hook:
        movem.l d0-d7/a0-a6,-(a7)
        clr.b   $FFFF800D.l
        tst.w   $FFFF8052.l
        beq.w   input_done
        bsr.w   readxe
        bsr.w   readxe
        tst.b   d4
        beq.w   input_done
        move.b  #1,$FFFF800D.l
        move.b  d3,d2
        subi.b  #$80,d2
        ext.w   d2
        asr.w   #4,d2
        move.w  $FFFFA656.l,d0
        add.w   d2,d0
        andi.w  #$7FF,d0
        move.w  d0,$FFFFA656.l
input_done:
        movem.l (a7)+,d0-d7/a0-a6
        movem.l (a7)+,d0-d2/a0-a1
        rts

        org     $080200
readxe:
        movem.l d0-d2/d7/a0-a2,-(a7)
        moveq   #0,d4
        moveq   #$80,d3
        move.b  $A10009.l,d7
        move.b  #$40,$A10009.l
        move.w  sr,-(a7)
        ori.w   #$700,sr
        link    a2,#-10
        movea.l a2,a1
        movea.l #$A10003,a0
        bset.b  #6,(a0)
        bclr.b  #6,(a0)
        move.w  #4,d2
read_loop:
        move.w  #$800,d0
wait_lh_low:
        btst.b  #4,(a0)
        dbeq    d0,wait_lh_low
        bne.w   fail
        move.w  #$800,d0
wait_ack_low:
        btst.b  #5,(a0)
        dbne    d0,wait_ack_low
        beq.w   fail
        move.b  (a0),d1
        andi.w  #$F,d1
        move.b  d1,-(a1)
        move.w  #$800,d0
wait_lh_high:
        btst.b  #4,(a0)
        dbne    d0,wait_lh_high
        beq.w   fail
        move.w  #$800,d0
wait_ack_low2:
        btst.b  #5,(a0)
        dbne    d0,wait_ack_low2
        beq.w   fail
        move.b  (a0),d1
        andi.w  #$F,d1
        move.b  d1,-(a1)
        bset.b  #6,(a0)
        dbra    d2,read_loop

        move.b  -3(a2),d3
        lsl.b   #4,d3
        or.b    -7(a2),d3
        move.b  -1(a2),d5
        not.b   d5
        move.b  -2(a2),d6
        not.b   d6
        moveq   #1,d4
fail:
        unlk    a2
        move.w  (sp)+,sr
        move.b  d7,$A10009.l
        movem.l (a7)+,d0-d2/d7/a0-a2
        rts
