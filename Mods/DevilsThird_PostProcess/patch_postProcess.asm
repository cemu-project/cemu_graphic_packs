[DevilsThird_NoGameOverDecals_V16]
moduleMatches = 0xd148e8e6

; Individually toggles UE3 UMaterialEffect post-process overlays by hooking
; UMaterialEffect::CreateSceneProxy (0x02BB79D8) and returning NULL when a
; disabled effect matches by UPostProcessEffect::EffectName (offset 0x44) or
; Material->Name (offset 0x2C).
;
; Verified RPX addresses (EU v16, checksum 0xd148e8e6):
;   0x02BB79C8 = UMaterialEffect::CreateSceneProxy(const FPostProcessSettings*) [hook @ 0x02BB79D8]
;   0x104E4CFC = FName::Names.Data (FNameEntry**)
;   UPostProcessEffect::EffectName offset = 0x44
;   UMaterialEffect::Material offset      = 0x70
;   UObject::Name offset                  = 0x2C

.origin = codecave

_cfgBloodStamp:
.int $removeBloodStamp
_cfgDamageVignette:
.int $removeDamageVignette
_cfgFlash:
.int $removeFlash
_cfgSpirit:
.int $removeSpirit
_cfgNoiseFader:
.int $removeNoiseFader
_cfgCinematicVignette:
.int $removeCinematicVignette

_filterPostProcessEffect:
lwz r3, 0x70(r12)            ; original instruction: r3 = this->Material
cmpwi r3, 0
beq _ppDone
lis r9, 0x104E
lwz r9, 0x4CFC(r9)           ; r9 = FName::Names.Data (FNameEntry**)
cmpwi r9, 0
beq _ppDone

; --- Check UPostProcessEffect::EffectName (0x44(r12)) ---
lwz r5, 0x44(r12)            ; r5 = this->EffectName.Index
rlwinm r5, r5, 2, 0, 29      ; r5 = Index * 4
lwzx r6, r9, r5              ; r6 = FNameEntry* for EffectName
cmpwi r6, 0
beq _checkMaterialName
lwz r5, 0(r6)
andi. r5, r5, 1              ; skip if wide string
bne _checkMaterialName

lwz r7, 8(r6)                ; first 4 ASCII bytes of EffectName

; 1) "BloodStamp" (Game Over blood decals)
lis r8, 0x426C               ; "Bloo"
ori r8, r8, 0x6F6F
cmpw r7, r8
bne _tryVignette
lwz r5, 12(r6)
lis r8, 0x6453               ; "dSta"
ori r8, r8, 0x7461
cmpw r5, r8
bne _tryVignette
lhz r5, 16(r6)
cmplwi r5, 0x6D70            ; "mp"
bne _tryVignette
lis r8, _cfgBloodStamp@ha
lwz r8, _cfgBloodStamp@l(r8)
cmpwi r8, 0
bne _ppBlock
b _ppDone

; 2) "Vignette" (Low-health / damage blood vignette across all chapters & MP)
_tryVignette:
lis r8, 0x5669               ; "Vign"
ori r8, r8, 0x676E
cmpw r7, r8
bne _tryFlash
lwz r5, 12(r6)
lis r8, 0x6574               ; "ette"
ori r8, r8, 0x7465
cmpw r5, r8
bne _tryFlash
lbz r5, 16(r6)
cmpwi r5, 0
bne _tryFlash
lis r8, _cfgDamageVignette@ha
lwz r8, _cfgDamageVignette@l(r8)
cmpwi r8, 0
bne _ppBlock
b _ppDone

; 3) "Flash" (Screen flash)
_tryFlash:
lis r8, 0x466C               ; "Flas"
ori r8, r8, 0x6173
cmpw r7, r8
bne _trySpirit
lhz r5, 12(r6)
cmplwi r5, 0x6800            ; "h\0"
bne _trySpirit
lis r8, _cfgFlash@ha
lwz r8, _cfgFlash@l(r8)
cmpwi r8, 0
bne _ppBlock
b _ppDone

; 4) "Spirit" (Spiritual / Berserk mode overlay)
_trySpirit:
lis r8, 0x5370               ; "Spir"
ori r8, r8, 0x6972
cmpw r7, r8
bne _tryNoiseFader
lhz r5, 12(r6)
cmplwi r5, 0x6974            ; "it"
bne _tryNoiseFader
lbz r5, 14(r6)
cmpwi r5, 0
bne _tryNoiseFader
lis r8, _cfgSpirit@ha
lwz r8, _cfgSpirit@l(r8)
cmpwi r8, 0
bne _ppBlock
b _ppDone

; 5) "NoizeFader" (TV static / noise transition)
_tryNoiseFader:
lis r8, 0x4E6F               ; "Noiz"
ori r8, r8, 0x697A
cmpw r7, r8
bne _checkMaterialName
lwz r5, 12(r6)
lis r8, 0x6546               ; "eFad"
ori r8, r8, 0x6164
cmpw r5, r8
bne _checkMaterialName
lhz r5, 16(r6)
cmplwi r5, 0x6572            ; "er"
bne _checkMaterialName
lis r8, _cfgNoiseFader@ha
lwz r8, _cfgNoiseFader@l(r8)
cmpwi r8, 0
bne _ppBlock
b _ppDone

; --- Fallback check on Material->Name (0x2C(r3)) for unnamed effects ---
_checkMaterialName:
lwz r5, 0x2C(r3)             ; r5 = Material->Name.Index
rlwinm r5, r5, 2, 0, 29
lwzx r6, r9, r5              ; r6 = FNameEntry* for Material->Name
cmpwi r6, 0
beq _ppDone
lwz r5, 0(r6)
andi. r5, r5, 1
bne _ppDone
lwz r7, 8(r6)

; 6) "cinemtaic_vignette" (EffectName is None on this MaterialEffect)
lis r8, 0x6369               ; "cine"
ori r8, r8, 0x6E65
cmpw r7, r8
bne _tryMatBloodStamp
lwz r5, 12(r6)
lis r8, 0x6D74               ; "mtai"
ori r8, r8, 0x6169
cmpw r5, r8
bne _tryMatBloodStamp
lhz r5, 16(r6)
cmplwi r5, 0x635F            ; "c_"
bne _tryMatBloodStamp
lis r8, _cfgCinematicVignette@ha
lwz r8, _cfgCinematicVignette@l(r8)
cmpwi r8, 0
bne _ppBlock
b _ppDone

; Fallback: Material name starts with "BloodStamp" even if EffectName is unset
_tryMatBloodStamp:
lis r8, 0x426C               ; "Bloo"
ori r8, r8, 0x6F6F
cmpw r7, r8
bne _ppDone
lwz r5, 12(r6)
lis r8, 0x6453               ; "dSta"
ori r8, r8, 0x7461
cmpw r5, r8
bne _ppDone
lhz r5, 16(r6)
cmplwi r5, 0x6D70            ; "mp"
bne _ppDone
lis r8, _cfgBloodStamp@ha
lwz r8, _cfgBloodStamp@l(r8)
cmpwi r8, 0
beq _ppDone

_ppBlock:
li r3, 0                     ; return NULL Material -> CreateSceneProxy returns NULL

_ppDone:
blr

0x02BB79D8 = bla _filterPostProcessEffect