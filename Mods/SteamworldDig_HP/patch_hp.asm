[SteamworldDig_HP]
moduleMatches = 0x1d8fb6b8

.origin = codecave

hp_cave_1:
stwu r1, -0x10(r1)
stw r0, 0x08(r1)
lwz r0, 0x168(r28)
cmpwi cr1, r0, 0
bne cr1, skip_1
lwz r0, 0x16C(r28)
cmpwi cr1, r0, 0
bne cr1, skip_1
stfs f31, 0x164(r28)
skip_1:
lwz r0, 0x08(r1)
addi r1, r1, 0x10
b 0x0210B454

hp_cave_2:
stwu r1, -0x10(r1)
stw r0, 0x08(r1)
lwz r0, 0x168(r28)
cmpwi cr1, r0, 0
bne cr1, skip_2
lwz r0, 0x16C(r28)
cmpwi cr1, r0, 0
bne cr1, skip_2
stfs f31, 0x164(r28)
skip_2:
lwz r0, 0x08(r1)
addi r1, r1, 0x10
b 0x0210B570

hp_cave_3:
stwu r1, -0x10(r1)
stw r0, 0x08(r1)
lwz r0, 0x168(r28)
cmpwi cr1, r0, 0
bne cr1, skip_3
lwz r0, 0x16C(r28)
cmpwi cr1, r0, 0
bne cr1, skip_3
stfs f13, 0x164(r28)
skip_3:
lwz r0, 0x08(r1)
addi r1, r1, 0x10
b 0x0210B6B8

# Jump back to original game addresses to inject hooks
0x0210B450 = b hp_cave_1
0x0210B56C = b hp_cave_2
0x0210B6B4 = b hp_cave_3
