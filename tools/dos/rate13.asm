; SPDX-License-Identifier: GPL-3.0-or-later
; Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
; RATE13.COM: how fast the CPU works on video memory while mode 13h is shown.
; For each kind of access it counts the blocks of 1,000 words done in 91 ticks
; of the BIOS clock (4.998 s) and prints the count: bytes per second are the
; count times 400.2. Same program for a real PC and for a core.
; nasm -f bin rate13.asm -o RATE13.COM
; DOS, any 8086. Run it without resident programs, three times.
cpu 8086
bits 16
org 0x100
TICKS equ 91
WORDS equ 1000
 cld
 mov ax,0x0013
 int 0x10
 mov bx,tests
.next:
 mov si,[bx]          ; the routine, 0 ends
 or si,si
 jz .done
 push bx
 mov [routine],si
 call measure
 pop bx
 mov [bx+4],ax
 add bx,6
 jmp .next
.done:
 push cs
 pop ds
 push cs
 pop es
 mov ax,0x0003
 int 0x10
 mov dx,title
 mov ah,9
 int 0x21
 mov bx,tests
.print:
 cmp word [bx],0
 je .end
 mov dx,[bx+2]
 mov ah,9
 int 0x21
 mov ax,[bx+4]
 call decimal
 add bx,6
 jmp .print
.end:
 mov ax,0x4c00
 int 0x21

; Blocks done by [routine] in TICKS ticks, in AX.
measure:
 xor ax,ax
 mov es,ax
 mov dx,[es:0x46c]
.edge:
 cmp dx,[es:0x46c]
 je .edge
 mov dx,[es:0x46c]
 mov [start],dx
 mov word [blocks],0
.block:
 call [routine]
 push cs
 pop ds
 inc word [blocks]
 xor ax,ax
 mov es,ax
 mov ax,[es:0x46c]
 sub ax,[start]
 cmp ax,TICKS
 jb .block
 mov ax,[blocks]
 ret

ram_to_video:
 mov ax,0xa000
 mov es,ax
 xor si,si            ; the program itself is the source
 xor di,di
 mov cx,WORDS
 rep movsw
 ret
write_video:
 mov ax,0xa000
 mov es,ax
 xor di,di
 mov ax,0x5a5a
 mov cx,WORDS
 rep stosw
 ret
read_video:
 mov ax,0xa000
 mov ds,ax
 xor si,si
 mov cx,WORDS
 rep lodsw
 ret
scroll_video:         ; one line of 320 dots up
 mov ax,0xa000
 mov ds,ax
 mov es,ax
 mov si,320
 xor di,di
 mov cx,WORDS
 rep movsw
 ret
ram_to_ram:           ; for comparison: no video memory
 push cs
 pop es
 mov si,buffer
 mov di,buffer+2*WORDS
 mov cx,WORDS
 rep movsw
 ret

decimal:              ; AX and a new line
 push bx
 mov bx,10
 xor cx,cx
.digit:
 xor dx,dx
 div bx
 push dx
 inc cx
 or ax,ax
 jnz .digit
.out:
 pop dx
 add dl,'0'
 mov ah,2
 int 0x21
 loop .out
 mov dx,newline
 mov ah,9
 int 0x21
 pop bx
 ret

title db 'RATE13 1: blocks of 1000 words in 91 ticks, mode 13h',13,10,'$'
newline db 13,10,'$'
name1 db 'MOVSW RAM to video    $'
name2 db 'STOSW video           $'
name3 db 'LODSW video           $'
name4 db 'MOVSW video to video  $'
name5 db 'MOVSW RAM to RAM      $'
align 2
tests dw ram_to_video,name1,0, write_video,name2,0, read_video,name3,0
 dw scroll_video,name4,0, ram_to_ram,name5,0, 0
routine dw 0
start dw 0
blocks dw 0
align 2
buffer:
