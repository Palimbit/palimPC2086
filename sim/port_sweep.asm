; SPDX-License-Identifier: GPL-3.0-or-later
; Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
; Test ROM of the port sweep: reads the 1,024 I/O ports one by one, writes to
; those that no device of the machine decodes, and leaves what it read at
; 0800:0000 for the bench. Then the same with words, at even and odd ports: the
; 8086 makes two accesses of each, which may go to two different devices. Those
; reads are at 0A00:0000. 0:0500h says how it ended, 0:0502h the last port and
; 0:0506h the part of the test.
cpu 8086
bits 16
org 0xc000
 cli
 cld
 xor ax,ax
 mov ds,ax
 mov ss,ax
 mov sp,0x7000
 mov [0x500],ax
 mov [0x506],ax
 mov ax,0x800
 mov es,ax
 xor dx,dx
.read:
 mov [0x502],dx
 in al,dx
 mov di,dx
 stosb
 inc dx
 cmp dx,0x400
 jne .read
 mov si,writes
.range:
 cs lodsw             ; first port, 0FFFFh ends
 cmp ax,0xffff
 je .done
 mov dx,ax
 cs lodsw             ; last port
 mov cx,ax
.write:
 mov [0x502],dx
 mov al,0xff
 out dx,al
 xor al,al
 out dx,al
 inc dx
 cmp dx,cx
 jbe .write
 jmp .range
.done:
 ; word reads: port n in the low byte, port n+1 in the high byte
 mov word [0x506],1
 mov ax,0xa00
 mov es,ax
 xor di,di
 xor dx,dx
.read_word:
 mov [0x502],dx
 in ax,dx
 stosw
 inc dx
 cmp dx,0x400
 jne .read_word
 ; word writes where neither byte has a device
 mov word [0x506],2
 mov si,writes
.word_range:
 cs lodsw
 cmp ax,0xffff
 je .pairs
 mov dx,ax
 cs lodsw
 mov cx,ax
.write_word:
 cmp dx,cx
 jae .word_range
 mov [0x502],dx
 mov ax,0xffff
 out dx,ax
 xor ax,ax
 out dx,ax
 inc dx
 jmp .write_word
.pairs:
 ; word writes and reads whose two bytes belong to different owners
 mov word [0x506],3
 mov si,neighbours
.pair:
 cs lodsw             ; port of the low byte, 0FFFFh ends
 cmp ax,0xffff
 je .end
 mov dx,ax
 mov [0x502],dx
 cs lodsw             ; low byte for the port, high byte for the next one
 out dx,ax
 in ax,dx
 jmp .pair
.end:
 ; the machine still works: memory and a word access at an odd port
 mov dx,0x207
 in ax,dx
 mov [0x504],ax
 mov word [0x500],0xbead
 hlt
 jmp $
writes:
 dw 0x010,0x01f, 0x022,0x03f, 0x044,0x05f, 0x062,0x063, 0x067,0x06f, 0x072,0x077
 dw 0x088,0x09f, 0x0a1,0x0ff, 0x110,0x1ff, 0x200,0x25f, 0x264,0x2ff
 dw 0x300,0x31f, 0x324,0x377, 0x37c,0x387, 0x38a,0x3af, 0x3e0,0x3ef, 0xffff
neighbours:           ; values that leave the device idle; 66h restarts the PC
 dw 0x00f,0x000f, 0x01f,0x2000, 0x021,0x00ff, 0x03f,0x0000, 0x043,0x0000
 dw 0x05f,0x0000, 0x061,0x0030, 0x063,0x2d00, 0x064,0x0e2d, 0x06f,0x0d00
 dw 0x071,0x0000, 0x080,0x0000, 0x083,0x0000, 0x09f,0x0000, 0x0a0,0x0000
 dw 0x25f,0x0000, 0x263,0x0000, 0x31f,0x0000, 0x323,0x0000, 0x377,0x0000
 dw 0x37a,0x000c, 0x387,0x0000, 0x389,0x0000, 0x3df,0x0000, 0x3ef,0x0000
 dw 0x3f1,0x0000, 0x3f5,0x0000, 0x3f7,0x0000, 0x3ff,0x0000, 0xffff
 times 0x3ff0-($-$$) db 0x90
 jmp 0xf000:0xc000
 times 0x4000-($-$$) db 0x90
