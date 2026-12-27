MACRO dual_connection
;\1: direction
;\2: map id
;\3: split coordinate (lesser/greater) (y for east/west, x for north/south)
;\4: lesser map name
;\5: lesser map id
;\6: lesser map offset (x for north/south, y for east/west)
;\7: greater map name
;\8: greater map id
;\9: greater map offset (x for north/south, y for east/west)
;\10: lesser map overlap (optional)
;\11: greater map overlap (optional)

	map_id \2

	if "\1" === "north"
		db UP
		dw wXCoord
		db \3
		dw wNorthMapConnection
	elif "\1" === "south"
		db DOWN
		dw wXCoord
		db \3
		dw wSouthMapConnection
	elif "\1" === "west"
		db LEFT
		dw wYCoord
		db \3
		dw wWestMapConnection
	elif "\1" === "east"
		db RIGHT
		dw wYCoord
		db \3
		dw wEastMapConnection
	else
		fail "Invalid direction for 'dual_connection'."
	endc

	REDEF CURRENT_MAP_ID EQUS "\2"
	DEF CURRENT_MAP_WIDTH = \2_WIDTH
	DEF CURRENT_MAP_HEIGHT = \2_HEIGHT
	DEF MAP_CONNECTIONS_\2 = -1 ; sentinel for dual connections
	if _NARG >= 10
		connection \1, \4, \5, \6, \<10>
	else
		connection \1, \4, \5, \6
	endc
	if _NARG >= 11
		connection \1, \7, \8, \9, \<11>
	else
		connection \1, \7, \8, \9
	endc
ENDM

DualMapConnections:
	; Preserve Route 35's original exit while the eastern end meets the Ruins.
	dual_connection south, ROUTE_36, 30, \
		Route35, ROUTE_35, -8, \
		RuinsOfAlphOutside, RUINS_OF_ALPH_OUTSIDE, 15, 0, 1
	; The northern west edge overlaps the Ruins; the southern exit remains Magnet Tunnel.
	dual_connection west, ROUTE_32, 24, \
		RuinsOfAlphOutside, RUINS_OF_ALPH_OUTSIDE, -10, \
		MagnetTunnelEast, MAGNET_TUNNEL_EAST, 10, 6
	; When you walk south off of Route13, if [wXCoord] < 18,
	; then use "connection south, Route14, ROUTE_14, 0",
	; else use "connection south, LuckyIsland, LUCKY_ISLAND, 9".
	dual_connection south, ROUTE_13, 18, \
		Route14, ROUTE_14, 0, \
		LuckyIsland, LUCKY_ISLAND, 9
	; When you walk north off of Route35CoastSouth, if [wXCoord] < 30,
	; then use "connection north, OlivineCity, OLIVINE_CITY, -7",
	; else use "connection north, Route35CoastNorth, ROUTE_35_COAST_NORTH, 15".
	dual_connection north, ROUTE_35_COAST_SOUTH, 30, \
		OlivineCity, OLIVINE_CITY, -7, \
		Route35CoastNorth, ROUTE_35_COAST_NORTH, 15
	; When you walk east off of CherrygroveBay, if [wYCoord] < 32,
	; then use "connection east, CherrygroveTrainTrackDual, CHERRYGROVE_TRAIN_TRACK_DUAL, 0",
	; else use "connection east, CherrygroveCity, CHERRYGROVE_CITY, 16".
	dual_connection east, CHERRYGROVE_BAY, 32, \
		CherrygroveTrainTrackDual, CHERRYGROVE_TRAIN_TRACK_DUAL, 0, \
		CherrygroveCity, CHERRYGROVE_CITY, 16
	db 0 ; end
