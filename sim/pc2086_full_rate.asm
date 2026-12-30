; SPDX-License-Identifier: GPL-3.0-or-later
; Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
; Test ROM of pc2086_full_rate_tb.sv: sets a 256-colour mode and then works in
; the way that the word at 0:0500h asks for, without changing the picture.
cpu 8086
bits 16
org 0xc000
 cli
 cld
 xor ax,ax
 mov ds,ax
 mov ss,ax
 mov sp,0x600
 mov dx,0x3c2
 mov al,0x63
 out dx,al
 push cs
 pop ds
 mov si,registers
.next:
 lodsw                ; port, 0 ends
 or ax,ax
 jz .indexed_done
 mov dx,ax
 lodsw                ; number of index/value pairs
 mov cx,ax
.pair:
 lodsw
 out dx,al
 inc dx
 mov al,ah
 out dx,al
 dec dx
 loop .pair
 jmp .next
.indexed_done:
 mov dx,0x3d4         ; CRTC 0-24
 mov si,crtc
 xor bx,bx
.crtc:
 mov al,bl
 out dx,al
 inc dx
 lodsb
 out dx,al
 dec dx
 inc bx
 cmp bx,25
 jne .crtc
 mov dx,0x3c6
 mov al,0xff
 out dx,al
 mov dx,0x3da
 in al,dx
 mov dx,0x3c0
 xor bx,bx
.attribute:
 mov al,bl
 out dx,al
 out dx,al
 inc bx
 cmp bx,16
 jne .attribute
 mov si,controls
 mov cx,5
.control:
 lodsw
 out dx,al
 mov al,ah
 out dx,al
 loop .control
 mov al,0x20
 out dx,al
 xor ax,ax
 mov ds,ax
 mov bx,[0x500]
 mov byte [0x502],1   ; the mode is set
 cmp bx,1
 je move_from_ram
 cmp bx,2
 je move_in_video
 cmp bx,3
 je fill_hidden
 cmp bx,4
 je read_video
 cmp bx,5
 je scattered
 cmp bx,6
 je latched
 cmp bx,7
 je scroll_hidden
idle:
 jmp idle
; 1: 64 KB blocks from RAM to the bank of video memory with the same data.
move_from_ram:
 mov ax,0x2000
 mov ds,ax
 mov ax,0xa000
 mov es,ax
.again:
 xor si,si
 xor di,di
 mov cx,0x8000
 rep movsw
 jmp .again
; 2: every byte of video memory read and written back, bank by bank.
move_in_video:
 mov ax,0xa000
 mov ds,ax
 mov es,ax
 xor bl,bl
.bank:
 mov dx,0x3ce
 mov al,9
 mov ah,bl
 out dx,al
 inc dx
 mov al,ah
 out dx,al
 xor si,si
 xor di,di
 mov cx,0x8000
 rep movsw
 add bl,0x10
 and bl,0x30
 jmp .bank
; 3: the fastest writes, to the last bytes of the fourth bank, not shown.
fill_hidden:
 mov dx,0x3ce
 mov al,9
 out dx,al
 inc dx
 mov al,0x30
 out dx,al
 mov ax,0xa000
 mov es,ax
.again:
 mov di,0xe800
 mov cx,0xc00
 mov ax,0x5a5a
 rep stosw
 jmp .again
; 7: the hidden bytes of the fourth bank, one line of 320 up.
scroll_hidden:
 mov dx,0x3ce
 mov al,9
 out dx,al
 inc dx
 mov al,0x30
 out dx,al
 mov ax,0xa000
 mov ds,ax
 mov es,ax
.again:
 mov di,0xe800
 mov si,0xe940
 mov cx,0xb00
 rep movsw
 jmp .again
; 4: the fastest reads.
read_video:
 mov ax,0xa000
 mov ds,ax
.again:
 xor si,si
 mov cx,0x8000
 rep lodsw
 jmp .again
; 5: main memory reads that miss the cache, one after another.
scattered:
 mov ax,0x2000
 mov ds,ax
 xor bx,bx
.again:
%rep 32
 mov al,[bx]
 add bx,0x1010
%endrep
 jmp .again
; 6: writes through the latches, in planar mode and past the shown picture.
; The byte at 0:0503h tells the result: 1 right, 2 wrong.
latched:
 mov ax,0xa000
 mov es,ax
 mov dx,0x3c4
 mov ax,0x0604
 out dx,ax
.again:
 mov di,0xc000        ; 11h, 22h, 44h and 88h, one in each plane
 mov ax,0x0102
 mov cx,4
 mov bl,0x11
.plane:
 mov dx,0x3c4
 out dx,ax
 mov [es:di],bl
 shl ah,1
 shl bl,1
 loop .plane
 mov ax,0x0f02
 out dx,ax
 mov al,[es:di]       ; the read loads the latches
 mov dx,0x3ce
 mov ax,0xf008
 out dx,ax
 mov al,0xff          ; the first write must leave them as they are
 mov [es:0xc101],al
 mov [es:0xc202],al
 mov ax,0xff08
 out dx,ax
 mov ax,0x4105        ; write mode 1 copies the latches
 out dx,ax
 mov [es:0xc303],al
 mov ax,0x4005
 out dx,ax
 mov ax,0x0004
 mov cx,4
 mov bx,0xf111
.check:
 out dx,ax
 cmp [es:0xc101],bh
 jne .wrong
 cmp [es:0xc202],bh
 jne .wrong
 cmp [es:0xc303],bl
 jne .wrong
 inc ah
 shl bl,1
 mov bh,bl
 and bh,0x0f
 or bh,0xf0
 loop .check
 cmp byte [0x503],2
 je .again
 mov byte [0x503],1
 jmp .again
.wrong:
 mov byte [0x503],2
 jmp .again
registers:
 dw 0x3c4,5
 db 0,3,1,1,2,0x0f,3,0,4,0x0e
 dw 0x3ce,12
 db 0x0f,5,0,0,1,0,2,0,3,0,4,0,5,0x40,6,5,7,0x0f,8,0xff,0x0b,0x40,0x0e,FULL_RATE
 dw 0
crtc: db 0x5f,0x4f,0x50,2,0x54,0x80,0xbf,0x1f,0,0x40+1-FULL_RATE,0,0,0,0,0,0
 db 0x9c,0x8e,0x8f,0x28+0x28*FULL_RATE,0x40,0x96,0xb9,0xa3,0xff
controls: db 0x10,0x41,0x11,0,0x12,0x0f,0x13,0,0x14,0
 times 0x3ff0-($-$$) db 0x90
 jmp 0xf000:0xc000
 times 0x4000-($-$$) db 0x90
