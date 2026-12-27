RemapAlphNorthConnection:
	ld a, [wMapGroup]
	cp GROUP_RUINS_OF_ALPH_OUTSIDE
	ret nz
	ld a, [wMapNumber]
	cp MAP_RUINS_OF_ALPH_OUTSIDE
	ret nz
	ld hl, wNorthConnectionStripLocation
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wNorthConnectionStripLength]
	ld b, a
	ld de, AlphNorthConnectionAliases
	jr RemapAlphConnectionStrip

RemapAlphSouthConnection:
	ld a, [wMapGroup]
	cp GROUP_ROUTE_36
	ret nz
	ld a, [wMapNumber]
	cp MAP_ROUTE_36
	ret nz
	ld hl, wSouthConnectionStripLocation
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wSouthConnectionStripLength]
	ld b, a
	ld de, AlphSouthConnectionAliases
RemapAlphConnectionStrip:
	; Only translate copied connection IDs, never either map's own blocks.
	; The overworld block buffer is in WRAM0, so no bank switch is needed.
	ld c, 3
.row
	push hl
	push bc
.column
	push bc
	ld c, [hl]
	push hl
	ld h, d
	ld l, e
.lookup
	ld a, [hli]
	cp -1
	jr z, .done_lookup
	cp c
	jr z, .replace
	inc hl
	jr .lookup
.replace
	ld c, [hl]
.done_lookup
	pop hl
	ld a, c
	ld [hli], a
	pop bc
	dec b
	jr nz, .column
	pop bc
	pop hl
	ld a, [wMapWidth]
	add 6
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	dec c
	jr nz, .row
	ret

INCLUDE "data/maps/alph_connection_aliases.asm"
