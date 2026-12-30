; SPDX-License-Identifier: GPL-3.0-or-later
; Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
; System ROM of the hard disk change bench (16 KiB). At each start it counts
; the start, resets the disk controller and reads sector 0 by programmed I/O,
; as a BIOS looks for the disk. Then, by the number of the start modulo 3, it
; does nothing, reads sectors, or writes sectors filled with that number. A
; command that fails is given again.
;   0:1042h starts          0:1044h first byte of sector 0
;   0:1046h result of that read (0 good, 2 error, FFh no answer)
;   0:1048h starts, once sector 0 has been read
;   0:104Ah commands done   0:104Ch commands failed
cpu 8086
bits 16
org 0xc000
DATA equ 0x320
STAT equ 0x321
SELECT equ 0x322
MASK equ 0x323
start:
 cli
 cld
 xor ax,ax
 mov ds,ax
 mov es,ax
 mov ss,ax
 mov sp,0x7ffe
 inc word [0x1042]
 mov bp,[0x1042]
 mov dx,STAT
 out dx,al
 mov cx,200
.settle:
 loop .settle
 mov byte [0x1040],8
 mov byte [0x1041],0
 call command
 mov [0x1046],ax
 mov al,[0x2000]
 mov ah,0
 mov [0x1044],ax
 mov [0x1048],bp
 mov ax,bp
 xor dx,dx
 mov cx,3
 div cx
 mov si,dx
 xor di,di
work:
 or si,si
 jz work
 inc di
 and di,7
 mov ax,di
 or al,8
 mov [0x1041],al
 mov byte [0x1040],8
 cmp si,1
 je .go
 mov byte [0x1040],10
.go:
 push di
 call command
 pop di
 inc word [0x104a]
 or ax,ax
 jz work
 inc word [0x104c]
 jmp work
; Command [1040h] (8 read, 10 write) on sector [1041h]. AX=0 good.
command:
 mov dx,MASK
 xor al,al
 out dx,al
 mov dx,SELECT
 out dx,al
 mov al,[0x1040]
 call put
 jc none
 xor al,al
 call put
 jc none
 mov al,[0x1041]
 call put
 jc none
 xor al,al
 call put
 jc none
 mov al,1
 call put
 jc none
 mov al,5
 call put
 jc none
 mov di,0x2000
 mov cx,512
.byte:
 call request
 jc none
 test al,4
 jnz .result
 mov dx,DATA
 test al,2
 jz .out
 in al,dx
 stosb
 loop .byte
 jmp .last
.out:
 mov ax,bp
 out dx,al
 loop .byte
.last:
 call request
 jc none
.result:
 mov dx,DATA
 in al,dx
 and ax,2
 ret
none:
 mov dx,STAT
 out dx,al
 mov ax,0xff
 ret
put:
 mov ah,al
 call request
 jc .end
 mov al,ah
 mov dx,DATA
 out dx,al
 clc
.end:
 ret
; Waits for REQ and gives the status in AL; carry if it does not come.
request:
 push cx
 mov dx,STAT
 mov cx,20000
.again:
 in al,dx
 test al,1
 jnz .yes
 loop .again
 pop cx
 stc
 ret
.yes:
 pop cx
 clc
 ret
 times 0x3ff0-($-$$) db 0xff
 jmp 0xf000:start
 times 0x4000-($-$$) db 0xff
