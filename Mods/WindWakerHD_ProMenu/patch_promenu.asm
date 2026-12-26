[WWHDProMenuUS]
moduleMatches = 0x475BD29F,0xa8745b2f
.origin = codecave
_pointer:
lis r9, 0x1020
lwz r9, -0x7CBC(r9)      # sIngameUi
cmpwi r9, 0
bne _off
lbz r9, 0x26c(r12)       # outside gameplay: game value
blr
_off:
li r9, 0
blr

# setMode(0): read buttons from the GamePad instead of a Pro Controller
0x026180C0 = nop
# "is a Pro Controller connected?" -> yes
0x02617FCC = li r3, 1
0x02617FD0 = blr
# allow gyro in Pro Controller mode
0x02618650 = nop
# ignore touch during gameplay, keep it on the title screen
0x02618F14 = bl _pointer

[WWHDProMenuEU]
moduleMatches = 0xB7E748DE
.origin = codecave
_pointer:
lis r9, 0x1020
lwz r9, -0x7CA4(r9)      # sIngameUi
cmpwi r9, 0
bne _off
lbz r9, 0x26c(r12)       # outside gameplay: game value
blr
_off:
li r9, 0
blr

# setMode(0): read buttons from the GamePad instead of a Pro Controller
0x026187C4 = nop
# "is a Pro Controller connected?" -> yes
0x026186D0 = li r3, 1
0x026186D4 = blr
# allow gyro in Pro Controller mode
0x02618D54 = nop
# ignore touch during gameplay, keep it on the title screen
0x02619618 = bl _pointer

[WWHDProMenuJP]
moduleMatches = 0x74BD3F6A
.origin = codecave
_pointer:
lis r9, 0x1020
lwz r9, -0x7C74(r9)      # sIngameUi
cmpwi r9, 0
bne _off
lbz r9, 0x26c(r12)       # outside gameplay: game value
blr
_off:
li r9, 0
blr

# setMode(0): read buttons from the GamePad instead of a Pro Controller
0x02618C98 = nop
# "is a Pro Controller connected?" -> yes
0x02618BA4 = li r3, 1
0x02618BA8 = blr
# allow gyro in Pro Controller mode
0x02619228 = nop
# ignore touch during gameplay, keep it on the title screen
0x02619AEC = bl _pointer