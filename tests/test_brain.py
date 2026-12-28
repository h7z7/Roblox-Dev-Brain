import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from tools import brain


class Router(unittest.TestCase):
    def test_specialties(self):
        routes = json.loads(brain.INDEX.read_text(encoding='utf8'))
        cases = [
            ('A luzinha do portal fica girando', 'portal'),
            ('A pedra perdeu a TEXTURA do Blender', 'malha'),
            ('rig R15 animação e poses','gesto'),
            ('botão falha depois de morrer','testes'),
            ('HUD no PS4 com controle','interface'),
            ('três personagens e silhuetas','personagens'),
            ('fogo e partículas no impacto', 'movimento'),
            ('combo M1 com dano', 'combate'),
            ('votação de mapa no lobby', 'mundo'),
        ]
        for text, identifier in cases:
            with self.subTest(query=text):
                picks=brain.search(routes,text)
                self.assertEqual(picks[0]['id'],identifier)
                self.assertLessEqual(len(picks),2)
                for row in picks:
                    for name in row['arquivos']:
                        self.assertTrue((brain.ROOT / name).is_file(), name)
        self.assertEqual(brain.search(routes, 'abacaxi'), [])

    def test_projects(self):
        with tempfile.TemporaryDirectory() as directory, patch.dict(os.environ, XDG_STATE_HOME=directory):
            a,b = brain.note_path('arco'), brain.note_path('mundo')
            self.assertFalse(a.exists())
            brain.start_note(a)
            self.assertEqual(a.stat().st_mode & 0o777, 0o600)
            a.write_text('decisão mantida', encoding='utf8')
            brain.start_note(b)
            brain.start_note(a)
            self.assertEqual(a.read_text(encoding='utf8'), 'decisão mantida')
            self.assertNotIn('decisão mantida',b.read_text(encoding='utf8'))
            self.assertIn('mundo',b.read_text(encoding='utf8'))
            link=brain.note_path('atalho')
            link.symlink_to(a)
            with self.assertRaises(ValueError):
                brain.start_note(link)
        for invalid in ['../main', '/root', 'x/y', '..', '']:
            with self.assertRaises(ValueError):
                brain.note_path(invalid)
        with patch.dict(os.environ,XDG_STATE_HOME=str(brain.ROOT)):
            with self.assertRaises(ValueError):
                brain.note_path('projeto')
