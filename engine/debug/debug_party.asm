SetDebugNewGameParty: ; unreferenced except in _DEBUG
	ld de, DebugNewGameParty
.loop
	ld a, [de]
	cp -1
	ret z
	ld [wcf91], a
	inc de
	ld a, [de]
	ld [wCurEnemyLVL], a
	inc de
	call AddPartyMon
	jr .loop

DebugNewGameParty: ; unreferenced except in _DEBUG
	; Exeggutor is the only debug party member shared with Red, Green, and Japanese Blue.
	; "Tsunekazu Ishihara: Exeggutor is my favorite. That's because I was
	; always using this character while I was debugging the program."
	; From https://web.archive.org/web/20000607152840/http://pocket.ign.com/news/14973.html
	db CHARIZARD, 65
IF DEF(_BLUE)
	db CHANSEY, 100
	db RHYDON, 5
ELSE
	db JOLTEON, 61
	db SCYTHER, 59
	db PERSIAN, 61
	db DODRIO, 63
	db LAPRAS, 61
ENDC
	db -1 ; end

PrepareNewGameDebug: ; dummy except in _DEBUG
IF DEF(_DEBUG)
	xor a ; PLAYER_PARTY_DATA
	ld [wMonDataLocation], a

	; Fly anywhere.
	dec a ; $ff (all bits)
	ld [wTownVisitedFlag], a
	ld [wTownVisitedFlag + 1], a

	; Get all badges except Earth Badge.
	ld a, ~(1 << BIT_EARTHBADGE)
	ld [wObtainedBadges], a

	call SetDebugNewGameParty

	; Exeggutor has four HM moves.
	ld hl, wPartyMon1Moves
	ld a, FIRE_BLAST
	ld [hli], a
	ld a, MEGA_PUNCH
	ld [hli], a
	ld a, SLASH
	ld [hli], a
	ld a, FIRE_SPIN
	ld [hl], a
	ld hl, wPartyMon1PP
	ld a, 24
	ld [hli], a
	ld a, 32
	ld [hli], a
	ld a, 32
	ld [hli], a
	ld a, 24
	ld [hli], a
	ld [hl], a

	ld hl, wPartyMon2Moves
	ld a, QUICK_ATTACK
	ld [hli], a
	ld a, THUNDERBOLT
	ld [hli], a
	ld a, THUNDER
	ld [hli], a
	ld a, DOUBLE_KICK
	ld [hl], a
	ld hl, wPartyMon1PP
	ld a, 48
	ld [hli], a
	ld a, 24
	ld [hli], a
	ld a, 16
	ld [hli], a
	ld a, 48
	ld [hli], a
	ld [hl], a

	ld hl, wPartyMon3Moves
	ld a, AGILITY
	ld [hli], a
	ld a, SWORDS_DANCE
	ld [hli], a
	ld a, CUT
	ld [hli], a
	ld a, SLASH
	ld [hl], a
	ld hl, wPartyMon1PP
	ld a, 48
	ld [hli], a
	ld a, 24
	ld [hli], a
	ld a, 16
	ld [hli], a
	ld a, 48
	ld [hli], a
	ld [hl], a

	ld hl, wPartyMon4Moves
	ld a, DOUBLE_TEAM
	ld [hli], a
	ld a, FURY_SWIPES
	ld [hli], a
	ld a, TAKE_DOWN
	ld [hli], a
	ld a, SLASH
	ld [hl], a
	ld hl, wPartyMon1PP
	ld a, 48
	ld [hli], a
	ld a, 24
	ld [hli], a
	ld a, 16
	ld [hli], a
	ld a, 48
	ld [hli], a
	ld [hl], a

	ld hl, wPartyMon5Moves
	ld a, DRILL_PECK
	ld [hli], a
	ld a, FLY
	ld [hli], a
	ld a, AGILITY
	ld [hli], a
	ld a, DOUBLE_EDGE
	ld [hl], a
	ld hl, wPartyMon1PP
	ld a, 48
	ld [hli], a
	ld a, 24
	ld [hli], a
	ld a, 16
	ld [hli], a
	ld a, 48
	ld [hli], a
	ld [hl], a

	ld hl, wPartyMon6Moves
	ld a, SURF
	ld [hli], a
	ld a, ICE_BEAM
	ld [hli], a
	ld a, BODY_SLAM
	ld [hli], a
	ld a, BLIZZARD
	ld [hl], a
	ld hl, wPartyMon1PP
	ld a, 48
	ld [hli], a
	ld a, 24
	ld [hli], a
	ld a, 16
	ld [hli], a
	ld a, 48
	ld [hli], a
	ld [hl], a

	; Get some debug items.
	ld hl, wNumBagItems
	ld de, DebugItemsList
.items_loop
	ld a, [de]
	cp -1
	jr z, .items_end
	ld [wcf91], a
	inc de
	ld a, [de]
	inc de
	ld [wItemQuantity], a
	call AddItemToInventory
	jr .items_loop
.items_end

	; Complete the Pokédex.
	ld hl, wPokedexOwned
	call DebugSetPokedexEntries
	ld hl, wPokedexSeen
	call DebugSetPokedexEntries
	SetEvent EVENT_GOT_POKEDEX

	; Rival chose Squirtle,
	; Player chose Charmander.
	ld hl, wRivalStarter
	ld a, STARTER2
	ld [hli], a
	inc hl ; hl = wPlayerStarter
	ld a, STARTER1
	ld [hl], a

	ret

DebugSetPokedexEntries:
	ld b, wPokedexOwnedEnd - wPokedexOwned - 1
	ld a, %11111111
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ld [hl], %01111111
	ret

DebugItemsList:
	db BICYCLE, 1
	db FULL_RESTORE, 99
	db FULL_HEAL, 99
	db ESCAPE_ROPE, 99
	db RARE_CANDY, 99
	db MASTER_BALL, 99
	db TOWN_MAP, 1
	db SECRET_KEY, 1
	db CARD_KEY, 1
	db S_S_TICKET, 1
	db LIFT_KEY, 1
	db -1 ; end

DebugUnusedList:
	db -1 ; end
ELSE
	ret
ENDC
