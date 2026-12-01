; Two-player Smooth Angle hook v3 for Micro Machines (Europe) 1993.
; P1 car object $A612, angle $A656. P2 car object $A6FC, angle $A740.
; Bit 11 of the angle word marks "XE-1AP active this frame" (angles are 10-bit).
; Input hook at $080100 (from $00627C); steering hook at $080000 (from $001ED6).
        org     $080000

steer_hook:
        move.w  a0,d1
        cmpi.w  #$A612,d1
        beq.s   player1
        cmpi.w  #$A6FC,d1
        beq.s   player2
fallback_obj:
        andi.w  #$7FF,d0
        move.w  d0,$44(a0)
        jmp     $00001EDE.l
player1:
        move.w  $FFFFA656.l,d0
        btst.l  #11,d0
        beq.s   fallback_player1
        andi.w  #$7FF,d0
        jmp     $00001EDE.l
fallback_player1:
        andi.w  #$7FF,d0
        move.w  d0,$FFFFA656.l
        jmp     $00001EDE.l
player2:
        move.w  $FFFFA740.l,d0
        btst.l  #11,d0
        beq.s   fallback_player2
        andi.w  #$7FF,d0
        jmp     $00001EDE.l
fallback_player2:
        andi.w  #$7FF,d0
        move.w  d0,$FFFFA740.l
        jmp     $00001EDE.l

        org     $080100
input_hook:
        movem.l d0-d7/a0-a6,-(a7)

        bsr.w   readxe_p1
        bsr.w   readxe_p1
        tst.b   d4
        beq.s   p1_clear
        move.b  d3,d2
        subi.b  #$80,d2
        ext.w   d2
        asr.w   #4,d2
        move.w  $FFFFA656.l,d0
        andi.w  #$7FF,d0
        add.w   d2,d0
        andi.w  #$7FF,d0
        ori.w   #$800,d0
        move.w  d0,$FFFFA656.l
        bra.s   p2_read
p1_clear:
        andi.w  #$7FF,$FFFFA656.l

p2_read:
        bsr.w   readxe_p2
        bsr.w   readxe_p2
        tst.b   d4
        beq.s   p2_clear
        move.b  d3,d2
        subi.b  #$80,d2
        ext.w   d2
        asr.w   #4,d2
        move.w  $FFFFA740.l,d0
        andi.w  #$7FF,d0
        add.w   d2,d0
        andi.w  #$7FF,d0
        ori.w   #$800,d0
        move.w  d0,$FFFFA740.l
        bra.s   input_done
p2_clear:
        andi.w  #$7FF,$FFFFA740.l

input_done:
        movem.l (a7)+,d0-d7/a0-a6
        movem.l (a7)+,d0-d2/a0-a1
        rts

        org     $080200
readxe_p1:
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
read_loop_p1:
        move.w  #$100,d0
wait_lh_low_p1:
        btst.b  #4,(a0)
        dbeq    d0,wait_lh_low_p1
        bne.w   fail_p1
        move.w  #$100,d0
wait_ack_low_p1:
        btst.b  #5,(a0)
        dbne    d0,wait_ack_low_p1
        beq.w   fail_p1
        move.b  (a0),d1
        andi.w  #$F,d1
        move.b  d1,-(a1)
        move.w  #$100,d0
wait_lh_high_p1:
        btst.b  #4,(a0)
        dbne    d0,wait_lh_high_p1
        beq.w   fail_p1
        move.w  #$100,d0
wait_ack_low2_p1:
        btst.b  #5,(a0)
        dbne    d0,wait_ack_low2_p1
        beq.w   fail_p1
        move.b  (a0),d1
        andi.w  #$F,d1
        move.b  d1,-(a1)
        bset.b  #6,(a0)
        dbra    d2,read_loop_p1

        move.b  -3(a2),d3
        lsl.b   #4,d3
        or.b    -7(a2),d3
        moveq   #1,d4
fail_p1:
        unlk    a2
        move.w  (sp)+,sr
        move.b  d7,$A10009.l
        movem.l (a7)+,d0-d2/d7/a0-a2
        rts

        org     $080300
readxe_p2:
        movem.l d0-d2/d7/a0-a2,-(a7)
        moveq   #0,d4
        moveq   #$80,d3
        move.b  $A1000B.l,d7
        move.b  #$40,$A1000B.l
        move.w  sr,-(a7)
        ori.w   #$700,sr
        link    a2,#-10
        movea.l a2,a1
        movea.l #$A10005,a0
        bset.b  #6,(a0)
        bclr.b  #6,(a0)
        move.w  #4,d2
read_loop_p2:
        move.w  #$100,d0
wait_lh_low_p2:
        btst.b  #4,(a0)
        dbeq    d0,wait_lh_low_p2
        bne.w   fail_p2
        move.w  #$100,d0
wait_ack_low_p2:
        btst.b  #5,(a0)
        dbne    d0,wait_ack_low_p2
        beq.w   fail_p2
        move.b  (a0),d1
        andi.w  #$F,d1
        move.b  d1,-(a1)
        move.w  #$100,d0
wait_lh_high_p2:
        btst.b  #4,(a0)
        dbne    d0,wait_lh_high_p2
        beq.w   fail_p2
        move.w  #$100,d0
wait_ack_low2_p2:
        btst.b  #5,(a0)
        dbne    d0,wait_ack_low2_p2
        beq.w   fail_p2
        move.b  (a0),d1
        andi.w  #$F,d1
        move.b  d1,-(a1)
        bset.b  #6,(a0)
        dbra    d2,read_loop_p2

        move.b  -3(a2),d3
        lsl.b   #4,d3
        or.b    -7(a2),d3
        moveq   #1,d4
fail_p2:
        unlk    a2
        move.w  (sp)+,sr
        move.b  d7,$A1000B.l
        movem.l (a7)+,d0-d2/d7/a0-a2
        rts
