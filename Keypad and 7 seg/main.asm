;**********************************************
; EE3405 LAB 7 - Keypad and 7-Segment Display
;**********************************************

.include "m328pdef.inc"  ;loads ATmega328p definitions so that register ports can be readable


; REGISTER DEFINITIONS

.def temp = r16
.def key  = r17  ;holds results of a keypad scan (to detect pressed button)OR 0xFF if no button is pressed 
.def row  = r18   ;tracks current keypad row that is being scanned 

;-------------------------------------------
; RESET VECTOR
;-------------------------------------------
.org 0x0000
    rjmp RESET

;===========================================
; Stack pointer setup, Relative Jump redirects to this label at bootup or 
; whenever RESET is called within the program
;===========================================
RESET:

    ; Initializing Stack Pointer
    ldi temp, HIGH(RAMEND)
    out SPH, temp
    ldi temp, LOW(RAMEND)
    out SPL, temp

    ;---------------------------------------
    ; PORTB ? 7-Segment (a–f)
    ;---------------------------------------
    ldi temp, 0b00111111      ; PB0–PB5 output
    out DDRB, temp			; writing this to the Data Detection Register as output for the 7-seg display 

    ;---------------------------------------
    ; PORTC ? segment g (PC0)
    ;---------------------------------------
    sbi DDRC, PC0             ; PC0 as output, since g is connected to A0, while a-f is 
							  ;	connceted to pins 8-13, set bit in I/O register to 1, making PC0(A0) an output pin 

    ;---------------------------------------
    ; PORTD ? Keypad
    ; PD0–PD3 = ROWS (output)
    ; PD4–PD7 = COLUMNS (input)
    ;---------------------------------------
    ldi temp, 0b00001111
    out DDRD, temp

    ; Enable pull-ups on columns
    ldi temp, 0b11110000		; PD4-PD7 are input pins, writng 1 to them enables internal pull-up resistors 
							    ; pins PD0-3 startout low and once scanning starts, we only leave one row at 0 at a time 
    out PORTD, temp

    ;---------------------------------------
    ; Display initial "0"
    ;---------------------------------------
    ldi key, 0
    rcall DISPLAY

;===========================================
; MAIN LOOP
;===========================================
MAIN:
    rcall SCAN_KEYPAD

    cpi key, 0xFF
    breq MAIN

    rcall DISPLAY
    rjmp MAIN

;===========================================
; SCAN KEYPAD
;===========================================
SCAN_KEYPAD:
    ldi key, 0xFF

    ; ROW 0
    ldi row, 0
    ldi temp, 0b00001110
    out PORTD, temp
    rcall READ_COL
    cpi key, 0xFF
    brne DONE

    ; ROW 1
    ldi row, 1
    ldi temp, 0b00001101
    out PORTD, temp
    rcall READ_COL
    cpi key, 0xFF
    brne DONE

    ; ROW 2
    ldi row, 2
    ldi temp, 0b00001011
    out PORTD, temp
    rcall READ_COL
    cpi key, 0xFF
    brne DONE

    ; ROW 3
    ldi row, 3
    ldi temp, 0b00000111
    out PORTD, temp
    rcall READ_COL

DONE:
    ret

;===========================================
; READ COLUMN + MAP KEYS
;===========================================
READ_COL:
    in temp, PIND

    ; COLUMN 0 (PD4)
    sbrs temp, 4
    rjmp C0

    ; COLUMN 1 (PD5)
    sbrs temp, 5
    rjmp C1

    ; COLUMN 2 (PD6)
    sbrs temp, 6
    rjmp C2

    ; COLUMN 3 (PD7)
    sbrs temp, 7
    rjmp C3

    ret

;-------------------------------------------
; KEY MAPPING
;-------------------------------------------

C0:
    cpi row, 0
    breq Key1
    cpi row, 1
    breq Key4
    cpi row, 2
    breq Key7
    cpi row, 3
    breq IGNORE  ;ignore '*'
    ret

C1:
    cpi row, 0
    breq Key2
    cpi row, 1
    breq Key5
    cpi row, 2
    breq Key8
    cpi row, 3
    breq Key0
    ret

C2:
    cpi row, 0
    breq Key3
    cpi row, 1
    breq Key6
    cpi row, 2
    breq Key9
    cpi row, 3
    breq IGNORE  ; ignore '#'
    ret

C3:
    rjmp IGNORE   ;ignore 'A,B,C,D'

;-------------------------------------------
; NUMBERS
;-------------------------------------------
Key0: ldi key, 0
    ret
Key1: ldi key, 1
    ret
Key2: ldi key, 2
    ret
Key3: ldi key, 3
    ret
Key4: ldi key, 4
    ret
Key5: ldi key, 5
    ret
Key6: ldi key, 6
    ret
Key7: ldi key, 7
    ret
Key8: ldi key, 8
    ret
Key9: ldi key, 9
    ret

IGNORE:
    ldi key, 0xFF  ;store 0xFF when a button outside specified range is pressed 
    ret

;===========================================
; DISPLAY FUNCTION
;===========================================
DISPLAY:

    cpi key, 0
    breq NUM0
    cpi key, 1
    breq NUM1
    cpi key, 2
    breq NUM2
    cpi key, 3
    breq NUM3
    cpi key, 4
    breq NUM4
    cpi key, 5
    breq NUM5
    cpi key, 6
    breq NUM6
    cpi key, 7
    breq NUM7
    cpi key, 8
    breq NUM8
    cpi key, 9
    breq NUM9
    ret

;-------------------------------------------
; 7-SEGMENT CODES (a–g)
;-------------------------------------------
NUM0: ldi temp, 0b00111111
      rjmp OUTSEG
NUM1: ldi temp, 0b00000110
      rjmp OUTSEG
NUM2: ldi temp, 0b01011011
      rjmp OUTSEG
NUM3: ldi temp, 0b01001111
      rjmp OUTSEG
NUM4: ldi temp, 0b01100110
      rjmp OUTSEG
NUM5: ldi temp, 0b01101101
      rjmp OUTSEG
NUM6: ldi temp, 0b01111101
      rjmp OUTSEG
NUM7: ldi temp, 0b00000111
      rjmp OUTSEG
NUM8: ldi temp, 0b01111111
      rjmp OUTSEG
NUM9: ldi temp, 0b01101111

;-------------------------------------------
; OUTPUT TO DISPLAY
;-------------------------------------------
OUTSEG:
    out PORTB, temp

    ; Handle segment g separately (PC0)
    sbrc temp, 6
    sbi PORTC, PC0
    sbrs temp, 6
    cbi PORTC, PC0

    ret