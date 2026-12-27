#!/usr/bin/env python3
"""Regression checks for the Ruins' overlapping map connections."""

from pathlib import Path
import shutil
import struct
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class AlphConnectionTests(unittest.TestCase):
    @unittest.skipUnless(shutil.which('rgbasm') and shutil.which('rgblink'), 'requires RGBDS')
    def test_compiled_overlap_strips_and_player_entry_coordinates(self):
        # Check the actual macro output against the world-space reference:
        # Ruins (13x22) begins six columns west and ten rows north of Route 32,
        # and its top row overlaps Route 36's bottom row.
        cases = [
            ('east', 13, 22, 12, 46, 10, ', 6', 6, 263, 15, -20, 12, 25),
            ('west', 12, 46, 13, 22, -10, ', 6', 95, 0, 15, 20, 13, 26),
            ('north', 13, 22, 24, 10, -15, ', 1', 156, 0, 12, 17, 30, 271),
            ('south', 24, 10, 13, 22, 15, ', 1', 13, 408, 12, 2, -30, 39),
            # Omitting the new argument retains ordinary edge-to-edge behavior.
            ('east', 13, 22, 12, 46, 10, '', 0, 263, 15, -20, 0, 19),
        ]
        with tempfile.TemporaryDirectory() as directory:
            directory = Path(directory)
            for direction, w, h, tw, th, offset, overlap, source, dest, length, y, x, window in cases:
                with self.subTest(direction=direction, overlap=overlap):
                    source_file = directory / 'connection.asm'
                    source_file.write_text(f'''
INCLUDE "macros/scripts/maps.asm"
DEF NORTH = 8
DEF SOUTH = 4
DEF WEST = 2
DEF EAST = 1
DEF CURRENT_MAP_ID EQUS "CURRENT"
DEF CURRENT_MAP_WIDTH = {w}
DEF CURRENT_MAP_HEIGHT = {h}
DEF MAP_CONNECTIONS_CURRENT = 0
DEF TARGET_WIDTH = {tw}
DEF TARGET_HEIGHT = {th}
DEF GROUP_TARGET = 1
DEF MAP_TARGET = 1
DEF wDecompressScratch = $d000
DEF wOverworldMapBlocks = $c100
SECTION "Connection", ROM0[0]
connection {direction}, Target, TARGET, {offset}{overlap}
''')
                    subprocess.run(['rgbasm', '-I', str(ROOT) + '/', '-o', str(directory / 'test.o'),
                                    str(source_file)], check=True, capture_output=True)
                    subprocess.run(['rgblink', '-x', '-o', str(directory / 'test.gb'),
                                    str(directory / 'test.o')], check=True, capture_output=True)
                    record = (directory / 'test.gb').read_bytes()[:12]
                    self.assertEqual(record, struct.pack('<BBHHBBBBH', 1, 1, 0xd000 + source,
                                     0xc100 + dest, length, tw, y & 255, x & 255, 0xc100 + window))

    def test_ruin_entrances_and_sinjoh_callback_block_collisions(self):
        layout = (ROOT / 'maps/RuinsOfAlphOutside.ablk').read_bytes()
        self.assertEqual(len(layout), 13 * 22)
        collisions = [line.split(';')[0].strip().removeprefix('tilecoll ').split(', ')
                      for line in (ROOT / 'data/tilesets/redplusplus_ruins_collision.asm').read_text().splitlines()]
        # These are visual entrances in the rebuilt background, not the old
        # event coordinates, which the user will place separately in the editor.
        for x, y, expected in [(5, 1, 'DOOR'), (18, 11, 'DOOR'), (21, 17, 'DOOR'), (15, 18, 'DOOR'),
                               (6, 23, 'DOOR'), (10, 25, 'CAVE'), (10, 33, 'CAVE'),
                               (6, 35, 'DOOR'), (20, 39, 'DOOR')]:
            self.assertEqual(collisions[layout[y // 2 * 13 + x // 2]][y % 2 * 2 + x % 2], expected)
        self.assertEqual(collisions[0x2b], ['WALL', 'WALL', 'WALL', 'CAVE'])

    def test_connection_aliases_preserve_gate_and_rock_meanings(self):
        def block(family, block_id):
            return tuple((ROOT / f'data/tilesets/{family}_{kind}.bin').read_bytes()
                         [block_id * 16:(block_id + 1) * 16] for kind in ('metatiles', 'attributes'))

        # $07 has different meanings in the two old blocksets. Both maps keep
        # their own definition; copied connection strips use separate IDs.
        self.assertEqual(block('redplusplus_ruins', 0xf9), block('redplusplus_ecruteak', 0x07))
        self.assertEqual(block('redplusplus_ecruteak', 0xfa), block('redplusplus_ruins', 0x07))
        self.assertNotEqual(block('redplusplus_ecruteak', 0x07), block('redplusplus_ruins', 0x07))


if __name__ == '__main__':
    unittest.main()
