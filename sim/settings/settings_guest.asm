; SPDX-License-Identifier: GPL-3.0-or-later
; Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
; System ROM of the settings bench (16 KiB). The first thing it does is to
; copy the 64 bytes of the clock chip to 0:1000h, so the copy shows what the
; CPU finds at its first instruction. Then it changes one setting: it counts
; the starts in byte 40 and takes the same from byte 41, which keeps every
; checksum of the BIOS. After that it only writes the date and the time of
; "the PC was last on" (bytes 14 to 19) once a second, in the middle of the
; second; the BIOS does it every 14.
;   0:1000h  copy of the chip   0:1042h  number of starts, written last
cpu 8086
bits 16
org 0xc000
start:
 cli
 cld
 xor ax,ax
 mov ds,ax
 mov es,ax
 mov ss,ax
 mov sp,0x7ffe
 mov di,0x1000
 xor bl,bl
copy:
 mov al,bl
 out 0x70,al
 in al,0x71
 stosb
 inc bl
 cmp bl,64
 jne copy
 mov ah,40
 mov bl,[0x1000+40]
 inc bl
 call put
 mov ah,41
 mov bl,[0x1000+41]
 dec bl
 call put
 inc word [0x1042]
stamps:
 xor al,al
 out 0x70,al
 in al,0x71
 mov dl,al
.second:
 xor al,al
 out 0x70,al
 in al,0x71
 cmp al,dl
 je .second
 mov cx,2000
.wait:
 loop .wait
 inc bh
 mov ah,14
.next:
 mov bl,ah
 add bl,bh
 call put
 inc ah
 cmp ah,20
 jne .next
%ifdef STAMP_CHECKSUM
 ; This BIOS keeps the sum of bytes 14 to 20 in byte 21.
 xor bl,bl
 mov ah,14
.sum:
 mov al,ah
 out 0x70,al
 in al,0x71
 add bl,al
 inc ah
 cmp ah,21
 jne .sum
 call put
%endif
 jmp stamps
put: ; register ah = bl
 mov al,ah
 out 0x70,al
 mov al,bl
 out 0x71,al
 ret
 times 0x3ff0-($-$$) db 0xff
 jmp 0xf000:start
 times 0x4000-($-$$) db 0xff
