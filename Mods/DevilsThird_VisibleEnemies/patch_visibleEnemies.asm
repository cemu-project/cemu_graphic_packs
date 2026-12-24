[DevilsThird_VisibleEnemies_V16]
moduleMatches = 0xd148e8e6

; Disables optical camouflage visuals (body Cloak Strength, Ludmilla Hair_Opacity,
; and WeaponShowHide) on all AD3AIPawn_OpticalCamouflage instances (including
; D3AIPawn_Ludmilla_Base) by clearing bOpticalCamouflageEnabled (bit 1 = 0x40000000
; at struct offset 0xC48), while leaving bShowHide / NowCloakVol / IsCloaked() intact
; so vanilla AI and boss fight behavior are unaffected.
;
; Verified RPX addresses (EU v16, checksum 0xd148e8e6):
;   0x104A82B0 = AD3AIPawn_OpticalCamouflage::PrivateStaticClass (UClass*)
;   0x03D1EF50 = ADevilsThirdPawn::PreBeginPlay()   [hook @ 0x03D1EFA4]
;   0x03C6083C = ADevilsThirdAIPawn::TickSpecial()  [hook @ 0x03C608A8]

.origin = codecave

_disableCamo_PreBeginPlay:
lis r11, 0x104A
ori r11, r11, 0x82B0
lwz r11, 0(r11)          ; r11 = AD3AIPawn_OpticalCamouflage::PrivateStaticClass
cmpwi r11, 0
beq _preDone
lwz r12, 0x34(r31)       ; r12 = this->Class
_preLoop:
cmpwi r12, 0
beq _preDone
cmplw r12, r11           ; this->IsA(AD3AIPawn_OpticalCamouflage)?
beq _preMatched
lwz r12, 0x48(r12)       ; r12 = r12->SuperField
b _preLoop
_preMatched:
lwz r10, 0xC48(r31)      ; load optical camouflage bitfield
lis r11, 0x4000          ; bit 1 (MSB=0) = bOpticalCamouflageEnabled
andc r10, r10, r11       ; clear bOpticalCamouflageEnabled
stw r10, 0xC48(r31)
_preDone:
lwz r0, 0x14(r1)         ; original instruction at 0x03D1EFA4
blr

_disableCamo_TickSpecial:
lis r11, 0x104A
ori r11, r11, 0x82B0
lwz r11, 0(r11)          ; r11 = AD3AIPawn_OpticalCamouflage::PrivateStaticClass
cmpwi r11, 0
beq _tickDone
lwz r12, 0x34(r31)       ; r12 = this->Class
_tickLoop:
cmpwi r12, 0
beq _tickDone
cmplw r12, r11           ; this->IsA(AD3AIPawn_OpticalCamouflage)?
beq _tickMatched
lwz r12, 0x48(r12)       ; r12 = r12->SuperField
b _tickLoop
_tickMatched:
lwz r10, 0xC48(r31)      ; load optical camouflage bitfield
lis r11, 0x4000          ; bit 1 (MSB=0) = bOpticalCamouflageEnabled
andc r10, r10, r11       ; clear bOpticalCamouflageEnabled
stw r10, 0xC48(r31)
_tickDone:
lwz r31, 0xC(r1)         ; original instruction at 0x03C608A8
blr

0x03D1EFA4 = bla _disableCamo_PreBeginPlay
0x03C608A8 = bla _disableCamo_TickSpecial