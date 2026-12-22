"""Run with python3 coverage/test_progress.py, without network or Lean."""
from pathlib import Path
import csv
import io
import tempfile
import unittest
from unittest.mock import patch

import progress as p


class RegistryTests(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.addCleanup(self.dir.cleanup)
        self.tmp = Path(self.dir.name)

    def test_snapshot_and_generated_views(self):
        rows = p.collect()
        files = p.render(rows)
        flat = [r for f, text in files.items() if f.suffix == '.csv'
                for r in csv.DictReader(io.StringIO(text))]
        self.assertEqual([r['asc'] for r in flat], list(rows))
        self.assertEqual(len(flat), 23898)
        self.assertEqual(sum(int(r['sec']) for r in flat), 921)
        self.assertEqual(sum(int(r['pending']) for r in flat), 1015)
        self.assertEqual(p.lookup(rows, 'ASC 606-10-25-16a')['status'], 'done')
        self.assertEqual(p.lookup(rows, '606-10-32-25')['pending'], 1)
        with self.assertRaisesRegex(ValueError, 'not in this snapshot'):
            p.lookup(rows, '606-10-25-99999')
        p.sync(rows)

    def test_reservation_is_all_or_nothing(self):
        rows = p.inventory()
        available, taken = '606-10-32-3', '606-10-32-25'
        p.reserve(rows, [taken], 'alice')
        with self.assertRaisesRegex(ValueError, 'claimed'):
            p.reserve(rows, [available, taken], 'bob')
        self.assertEqual(rows[available]['status'], 'todo')
        with self.assertRaisesRegex(ValueError, 'Duplicate'):
            p.reserve(rows, [available, 'ASC ' + available], 'bob')
        with self.assertRaisesRegex(ValueError, 'done'):
            p.reserve(p.collect(), [taken], 'bob')
        self.assertNotIn('bob', p.as_csv(rows.values()))

    def test_duplicate_model_or_missing_tests(self):
        rows = p.inventory()
        p.scan(p.PILOT, rows)
        with self.assertRaisesRegex(ValueError, 'already registered'):
            p.scan(p.PILOT, rows)
        sample = self.tmp / 'Fixture.lean'
        sample.write_text('-- ASC 606-10-32-3 · fixture\n-- Source: https://example.org/\n'
                          '-- Scope: mock\n'
                          'def fixture (x : Bool) : Bool := !x\n'
                          'example : fixture true = false := by decide\n', encoding='utf-8')
        with self.assertRaisesRegex(ValueError, 'test cases'):
            p.scan(sample, rows)

    def test_duplicate_claim_and_done_claim(self):
        file = self.tmp / 'claims.tsv'
        with patch.object(p, 'CLAIMS', file):
            file.write_text('asc\towner\n606-10-32-3\ta\n606-10-32-3\tb\n')
            with self.assertRaisesRegex(ValueError, 'repeated'):
                p.reservations()
            file.write_text('asc\towner\n606-10-25-1\ta\n')
            with self.assertRaisesRegex(ValueError, 'already has'):
                p.collect()

    def test_stale_output(self):
        rows = p.inventory()
        with patch.object(p, 'HERE', self.tmp):
            p.sync(rows, True)
            p.reserve(rows, ['606-10-32-3'], 'alice')
            with self.assertRaisesRegex(ValueError, 'stale'):
                p.sync(rows)


if __name__ == '__main__':
    unittest.main()
