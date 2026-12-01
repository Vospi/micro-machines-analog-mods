; XE-1AP analog input hook for Micro Machines 2 - Turbo Tournament (Europe) (J-Cart)
; Assembled at $100000, called from $41AD.

        org     $100000

hook:
        jsr     $41B0.w                 ; original controller read
        move.b  $A10005.l,d7            ; save port A control
        move.b  #$40,$A10005.l          ; TH = output
        move.w  sr,-(sp)
        ori.w   #$700,sr
        link    a2,#-10
        movea.l a2,a1
        movea.l #$A10003,a0
        bset.b  #6,(a0)
        bclr.b  #6,(a0)
        move.w  #4,d2
read_loop:
        move.w  #$100,d0
wait_lh_low:
        btst.b  #4,(a0)
        dbeq    d0,wait_lh_low
        bne.w   fail
        move.w  #$100,d0
wait_ack_low:
        btst.b  #5,(a0)
        dbne    d0,wait_ack_low
        beq.w   fail
        move.b  (a0),d1
        andi.w  #$F,d1
        move.b  d1,-(a1)
        move.w  #$100,d0
wait_lh_high:
        btst.b  #4,(a0)
        dbne    d0,wait_lh_high
        beq.w   fail
        move.w  #$100,d0
wait_ack_low2:
        btst.b  #5,(a0)
        dbne    d0,wait_ack_low2
        beq.w   fail
        move.b  (a0),d1
        andi.w  #$F,d1
        move.b  d1,-(a1)
        bset.b  #6,(a0)
        dbra    d2,read_loop

        ; X = (nibble3 << 4) | nibble7
        move.b  -3(a2),d1
        lsl.b   #4,d1
        or.b    -7(a2),d1
        ; Y = (nibble4 << 4) | nibble8
        move.b  -4(a2),d2
        lsl.b   #4,d2
        or.b    -8(a2),d2
        ; buttons
        move.b  -1(a2),d3
        not.b   d3
        move.b  -2(a2),d4
        not.b   d4

        move.w  d2,-(sp)
        move.w  d0,-(sp)
        move.w  $FFFFD87A.l,d0
        move.w  d0,d2
        andi.w  #$3FF,d0
        move.b  d1,d5
        subi.b  #$80,d5
        ext.w   d5
        asr.w   #4,d5
        add.w   d5,d0
        andi.w  #$3FF,d0
        andi.w  #$FC00,d2
        or.w    d2,d0
        move.w  d0,$FFFFD87A.l
        move.w  d0,$FFFFD88A.l
        move.w  (sp)+,d0
        move.w  (sp)+,d2
        moveq   #0,d5
        move.b  d1,d0
        sub.b   #$80,d0
        bmi.w   x_left
        cmpi.b  #$18,d0
        bls.w   x_neutral
        add.b   d0,$FFFFC230.l
        tst.b   $FFFFC230.l
        bpl.w   x_done
        subi.b  #$80,$FFFFC230.l
        ori.b   #$08,d5
        bra.w   x_done
x_left:
        neg.b   d0
        cmpi.b  #$18,d0
        bls.w   x_neutral
        add.b   d0,$FFFFC230.l
        tst.b   $FFFFC230.l
        bpl.w   x_done
        subi.b  #$80,$FFFFC230.l
        ori.b   #$04,d5
        bra.w   x_done
x_neutral:
        clr.b   $FFFFC230.l
x_done:
        move.b  d2,d0
        sub.b   #$80,d0
        bmi.w   y_up
        cmpi.b  #$18,d0
        bls.w   y_done
        ori.b   #$02,d5
        bra.w   y_done
y_up:
        neg.b   d0
        cmpi.b  #$18,d0
        bls.w   y_done
        ori.b   #$01,d5
y_done:
        moveq   #0,d6
        btst    #1,d3
        beq.w   no_start
        ori.b   #$80,d6
no_start:
        btst    #3,d4
        beq.w   no_accel
        ori.b   #$10,d6
no_accel:
        btst    #2,d4
        beq.w   no_brake
        ori.b   #$40,d6
no_brake:
        btst    #1,d4
        beq.w   no_horn
        ori.b   #$20,d6
no_horn:
        btst    #3,d3
        beq.w   no_e1
        ori.b   #$40,d6
no_e1:
        btst    #2,d3
        beq.w   no_e2
        ori.b   #$10,d6
no_e2:
        btst    #0,d3
        beq.w   no_select
        ori.b   #$80,d6
no_select:
        andi.b  #$0F,d5
        or.b    d6,d5
        move.b  d5,$FFFFC22C.l

        unlk    a2
        move.w  (sp)+,sr
        move.b  d7,$A10005.l
        jmp     $00100300.l
fail:
        unlk    a2
        move.w  (sp)+,sr
        move.b  d7,$A10005.l
        jmp     $00100300.l
