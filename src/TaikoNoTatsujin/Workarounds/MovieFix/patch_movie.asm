[TaikoAtsumete_JP_v16_MovieFix]
moduleMatches = 0x355568e5
.origin = codecave

# Cemu's H264DECGetImageSize returns 0x01000000 on op.h264 / ed.h264 / movie_z.h264
# (all 3 are 1280x720 High Profile L3.1), causing decodeH264 to abort immediately.
# Bypass H264DECGetImageSize and write 1280x720 directly, then let H264DECExecute decode normally.
_fixH264GetImageSize:
li r3, 1280
stw r3, 0(r6)
li r3, 720
stw r3, 0(r7)
li r3, 0
blr

0x02104294 = bl _fixH264GetImageSize
