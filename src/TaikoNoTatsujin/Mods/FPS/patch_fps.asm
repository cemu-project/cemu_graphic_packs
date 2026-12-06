[TaikoAtsumete_JP_v16_FPS]
moduleMatches = 0x355568e5
.origin = codecave

# -----------------------------------------------------------------------------
# Taiko no Tatsujin: Atsumete Tomodachi Daisakusen! (JP v16 / Update 1.1)
# High Framerate Patch (60 / 120 / 144 / 240 FPS)
# -----------------------------------------------------------------------------
# State block layout:
# +0x00: frameTicks   (u32)  - fallback ticks per frame (62156250 / $fps)
# +0x04: lumenMode    (u32)  - 1 = Normal 60Hz-equivalent UI speed, 0 = Raw
# +0x08: ensoLastTick (u32)  - previous OSGetTime() low 32-bit for Enso delta
# +0x0C: ensoHasInit  (u32)  - initialization flag for Enso delta timer
# +0x10: magicDouble  (f64)  - 0x4330000080000000 (signed int32 -> double)
# +0x18: tickToMs     (f32)  - 1000.0 / 62156250.0 (ticks -> milliseconds)
# +0x1C: fpsScale     (f32)  - $fps / 60.0
# +0x20: autoRenda4   (u32)  - auto-play normal/big drumroll interval (15 hits/sec)
# +0x24: autoRenda2   (u32)  - auto-play balloon/kusudama interval (30 hits/sec)
_fpsState:
.int $frameTicks
.int $lumenMode
.int 0
.int 0
.int 0x43300000
.int 0x80000000
.int 0x3786f5c3
.float $fpsScale
.int $autoRenda4
.int $autoRenda2

# Real-time delta updater for SysDon::CTaikoEnsoManagerBase::Process()
# Entered from 0x02174f94 with r30 = this, r31 = 0x101e0000.
_updateEnsoDelta:
stwu r1, -0x20(r1)
mflr r0
stw r0, 0x14(r1)
stw r28, 0x10(r1)

lis r28, _fpsState@ha
addi r28, r28, _fpsState@l

bl import.coreinit.OSGetTime
lwz r5, 0x0c(r28)
cmpwi r5, 0
bne _ued_has_prev

li r5, 1
stw r5, 0x0c(r28)
stw r4, 0x08(r28)
lwz r6, 0x00(r28)
b _ued_conv

_ued_has_prev:
lwz r5, 0x08(r28)
stw r4, 0x08(r28)
subf r6, r5, r4
cmpwi r6, 0
ble _ued_fallback
# Clamp max delta to ~33.3ms (0x00200000 ticks)
lis r7, 0x20
cmpw r6, r7
ble _ued_conv

_ued_fallback:
lwz r6, 0x00(r28)

_ued_conv:
# Convert signed int32 r6 -> float ms
lis r7, 0x4330
xoris r8, r6, 0x8000
stw r7, 0x08(r1)
stw r8, 0x0c(r1)
lfd f0, 0x08(r1)
lfd f1, 0x10(r28)
fsub f0, f0, f1
frsp f0, f0
lfs f1, 0x18(r28)
fmuls f0, f0, f1
stfs f0, -0x306c(r31)

lwz r0, 0x14(r1)
lwz r28, 0x10(r1)
mtlr r0
addi r1, r1, 0x20
mr r3, r30
b 0x02174fac

# Scale dynamic lumen::Player::set_frame_rate(float) calls
_lumenScaleSetFps:
lis r11, _fpsState@ha
addi r11, r11, _fpsState@l
lwz r0, 0x04(r11)
cmpwi r0, 0
beq _lssf_done
lfs f0, 0x1c(r11)
fmuls f31, f31, f0
_lssf_done:
fmr f2, f31
blr

# Auto-play drumroll rate limiter (preserves r6 = counter, sets CR0 EQ when hit)
_autoMod4:
lis r9, _fpsState@ha
addi r9, r9, _fpsState@l
lwz r8, 0x20(r9)
divwu r7, r6, r8
mullw r7, r7, r8
cmpw r6, r7
blr

_autoMod2:
lis r9, _fpsState@ha
addi r9, r9, _fpsState@l
lwz r8, 0x24(r9)
divwu r7, r6, r8
mullw r7, r7, r8
cmpw r6, r7
blr

# 1. Bypass 60/30 FPS whitelist check in fwdr::GameClockObject::SetFPS(int)
0x023107e4 = b 0x02310800

# 2. Pass target $fps to SetFPS in Launcher::__ct and GameClockObject::__ct
0x020711c8 = li r4, $fps
0x023108cc = li r4, $fps

# 3. Scale CTaikoEnsoManagerBase::Process default frame delta
0x1001b9f0 = .float $frameMs

# 4. Feed real OSGetTime() delta (ms) every frame into CTaikoEnsoManagerBase::Process
0x02174f94 = b _updateEnsoDelta

# 5. Set lumen::Player default frame rate constant (m_frame_rate & m_accum)
0x1002f0bc = .float (($lumenMode == 1) * $fps) + (($lumenMode == 0) * 60.0)

# 6. Scale dynamic lumen::Player::set_frame_rate() calls
0x022b8010 = bl _lumenScaleSetFps

# 7. Scale 3D Don-chan animation delta in CDonAnimation::Update (1/60s -> 1/$fps s)
0x100024c8 = .float $frameSec

# 8. Scale auto-play drumroll / balloon / kusudama hit intervals in CLocalInput::UpdateAutoInput
0x0213f3a0 = bl _autoMod4
0x0213f3b0 = bl _autoMod4
0x0213f3c8 = bl _autoMod2

# 9. Scale post-song end-to-result wait frame counters in CTaikoEnsoManagerBase
0x02174c14 = cmpwi r8, $endWait22
0x02174c6c = li r7, $endWait240
0x02174c84 = li r7, $endWait240
0x02174cfc = cmpwi r10, $endWait90
0x02174dec = li r6, $endWait360
0x02174f3c = cmpwi r9, $endWait480
