[WWHDProMenu]
moduleMatches = 0xa8745b2f,0x475BD29F
# setMode(0): read buttons from the GamePad instead of a Pro Controller
0x026180C0 = nop
# "is a Pro Controller connected?" -> yes
0x02617FCC = li r3, 1
0x02617FD0 = blr
# allow gyro in Pro Controller mode
0x02618650 = nop
# ignore touch during gameplay (sIngameUi != 0), keep it on the title screen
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
0x02618F14 = bl _pointer