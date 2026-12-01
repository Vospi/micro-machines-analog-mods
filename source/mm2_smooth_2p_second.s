; Second-car XE-1AP smooth angle hook for Micro Machines 2.
; Called from the main hook at $100300 after the first-car processing.
; Updates the second car's 10-bit angle pair $D87C/$D88C.
        org     $100300

p1_hook:
        movem.l d0-d2/d5/d7/a0-a2,-(sp)
        move.b  $A10007.l,d7
        move.b  #$40,$A10007.l
        move.w  sr,-(sp)
        ori.w   #$700,sr
        link    a2,#-10
        movea.l a2,a1
        movea.l #$A10005,a0
        bset.b  #6,(a0)
        bclr.b  #6,(a0)
        move.w  #4,d2
p1_read_loop:
        move.w  #$100,d0
p1_wait_lh_low:
        btst.b  #4,(a0)
        dbeq    d0,p1_wait_lh_low
        bne.w   p1_fail
        move.w  #$100,d0
p1_wait_ack_low:
        btst.b  #5,(a0)
        dbne    d0,p1_wait_ack_low
        beq.w   p1_fail
        move.b  (a0),d1
        andi.w  #$F,d1
        move.b  d1,-(a1)
        move.w  #$100,d0
p1_wait_lh_high:
        btst.b  #4,(a0)
        dbne    d0,p1_wait_lh_high
        beq.w   p1_fail
        move.w  #$100,d0
p1_wait_ack_low2:
        btst.b  #5,(a0)
        dbne    d0,p1_wait_ack_low2
        beq.w   p1_fail
        move.b  (a0),d1
        andi.w  #$F,d1
        move.b  d1,-(a1)
        bset.b  #6,(a0)
        dbra    d2,p1_read_loop

        ; X = (nibble3 << 4) | nibble7
        move.b  -3(a2),d1
        lsl.b   #4,d1
        or.b    -7(a2),d1

        ; second-car angle = $D87C/$D88C
        move.w  $FFFFD87C.l,d0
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
        move.w  d0,$FFFFD87C.l
        move.w  d0,$FFFFD88C.l

p1_fail:
        unlk    a2
        move.w  (sp)+,sr
        move.b  d7,$A10007.l
        movem.l (sp)+,d0-d2/d5/d7/a0-a2
        rts
