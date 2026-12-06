[TaikoAtsumete_JP_v16_UnlockAnimals]
moduleMatches = 0x355568e5
.origin = codecave

# Dummy SKatsuModeFriendData (16 bytes):
# +0x00: nakayoshiGage = 100 (MAX)
# +0x04: gokigenGage   = 100 (MAX)
# +0x08: playCount     = 1
# +0x0C: flags         = 0
_maxFriendData:
.int 100
.int 100
.int 1
.int 0

# Hook PlayData::GetKatsuModeFriendData(int) epilogue to return max-friendship data
_retMaxFriend:
lis r3, _maxFriendData@ha
addi r3, r3, _maxFriendData@l
blr

0x0204f4a4 = b _retMaxFriend
