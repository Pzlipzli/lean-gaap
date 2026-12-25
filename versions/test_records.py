"""Offline positive and negative controls. Never mutate the working tree."""
import copy
from pathlib import Path
import shutil
import tempfile
import unittest
from unittest.mock import patch

import ledger
import records
from source import HERE, ROOT, digest, extract, paragraphs, read, style


class Receipts(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.batches, cls.state = ledger.load()
        cls.current = extract()

    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.tmp = Path(folder.name)

    def changed(self):
        items, files = copy.deepcopy(self.current)
        items['G023']['term']['note'] += ' [fixture]'
        return items, files

    def plan(self, current, also=()):
        p = ledger.draft(self.batches, self.state, current, also)
        p.update(actor='ai', summary='Synthetic change in temporary test directory')
        for note in p['changes'].values():
            note.update(edition='test edition', citation='https://example.org/test',
                        checkedOn='2020-01-01', reason='test only')
        return p

    def test_baseline_and_trace(self):
        records.check(self.batches, self.state, self.current)
        past = list(records.trace(self.batches, '606-10-45-2'))
        self.assertEqual(past[1]['changed'], ['requires'])
        self.assertEqual(past[1]['entry']['previous'], past[0]['sha256'])
        self.assertEqual(past[1]['entry']['requires'], {'R06': 2})
        self.assertNotEqual(past[0]['entry']['requires'], past[1]['entry']['requires'])

    def test_missing_receipt_and_term_cascade(self):
        updated = self.changed()
        with self.assertRaisesRegex(ValueError, 'Missing receipts'):
            records.check(self.batches, self.state, updated)
        p = self.plan(updated)
        self.assertEqual(p['changes']['606-10-45-2']['kind'], 'dependency')
        self.assertIn('R06', p['changes'])
        edges = records.impact(self.state, 'G023')['edges']
        self.assertIn('606-10-45-2', [e['dependent'] for e in edges])
        batch = ledger.create(self.batches, self.state, updated, p)
        self.assertEqual(batch['entries']['R06']['requires']['G023'], self.state['G023']['rev'] + 1)
        folder = self.tmp / 'ledger'
        shutil.copytree(ledger.HISTORY, folder)
        ledger.save(batch, folder)
        with self.assertRaises(FileExistsError):
            ledger.save(batch, folder)
        _, state = ledger.load(folder)
        self.assertFalse(ledger.delta(state, updated[0]))

    def test_stale_draft_and_incomplete_impact(self):
        current = self.changed()
        p = self.plan(current)
        del p['changes']['R06']
        with self.assertRaisesRegex(ValueError, 'Missing or extra'):
            ledger.create(self.batches, self.state, current, p)
        current[0]['G023']['term']['note'] += 'new input'
        with self.assertRaisesRegex(ValueError, 'Stale draft'):
            ledger.create(self.batches, self.state, current, p)

    def test_review_and_dates(self):
        p = self.plan(self.current, ['G023'])
        n = p['changes']['G023']
        n.update(kind='amendment', review='reviewed')
        with self.assertRaisesRegex(ValueError, 'authority'):
            ledger.validate_note(n, False)
        n.update(authority='Test paragraph', effect='Fixture only')
        with self.assertRaisesRegex(ValueError, 'reviewer'):
            ledger.validate_note(n, False)
        n.update(reviewer='fixture', reviewEvidence='https://example.org/test')
        n['windows'] = [{'from': '2026-01-01', 'until': '2025-12-31', 'entity': 'fixture',
                         'basis': 'start', 'transition': 'fixture', 'earlyAdoption': 'fixture'}]
        with self.assertRaisesRegex(ValueError, 'end must be after'):
            ledger.validate_note(n, False)
        n['windows'][0]['until'] = None
        ledger.validate_note(n, False)
        self.assertIn('606-10-45-2', p['changes'])

    def test_deletion_and_shared_files(self):
        current = self.changed()
        del current[0]['G023']
        with self.assertRaisesRegex(ValueError, 'erase stable IDs'):
            ledger.delta(self.state, current[0])
        items, files = self.current
        with self.assertRaisesRegex(ValueError, 'Workbench'):
            records.check(self.batches, self.state, (items, dict(files, **{'Workbench.lean': 'changed'})))
        with self.assertRaisesRegex(ValueError, 'No changes'):
            self.plan(self.current)

    def test_changed_pilot_has_mapping_and_old_snapshot(self):
        items, files = copy.deepcopy(self.current)
        key = '606-10-45-2'
        snap = items[key]
        lines = snap['code'].splitlines()
        lead = [line for line in lines if not line.startswith(('-- Scope:', '-- Terms:', '-- Mapping:'))]
        snap['code'] = '\n'.join(lead) + '\n-- edited in a fixture\n'
        with self.assertRaisesRegex(ValueError, 'Scope'):
            ledger.delta(self.state, items)
        lead[1:1] = ['-- Scope: fixture', '-- Terms: G023', '-- Mapping: fixture']
        snap['code'] = '\n'.join(lead) + '\n'
        p = self.plan((items, files))
        e = ledger.create(self.batches, self.state, (items, files), p)['entries'][key]
        self.assertEqual(e['previous'], digest(self.state[key]))

    def test_history_edit_and_published_prefix(self):
        folder = self.tmp / 'ledger'
        shutil.copytree(ledger.HISTORY, folder)
        first = folder / '000001.json'
        raw = first.read_bytes()
        first.write_bytes(raw.replace(b'G023', b'G999', 1))
        with self.assertRaisesRegex(ValueError, 'Bad hash'):
            ledger.load(folder)
        replies = [b'a' * 40, b'versions/ledger/000001.json', raw]
        with patch.object(ledger, 'git', side_effect=replies):
            with self.assertRaisesRegex(ValueError, 'Published receipt'):
                ledger.check_base('base', folder)

    def test_manual_rehash_does_not_hide_broken_chain(self):
        folder = self.tmp / 'ledger'
        shutil.copytree(ledger.HISTORY, folder)
        first = folder / '000001.json'
        x = read(first)
        del x['sha256']
        x['summary'] += '!'
        x['sha256'] = digest(x)
        first.write_text(ledger.encoding(x), encoding='utf-8')
        with self.assertRaisesRegex(ValueError, 'Broken parent'):
            ledger.load(folder)

    def test_extension_and_style(self):
        source = (HERE / 'examples/ContractLiability.lean').read_text(encoding='utf-8')
        path = self.tmp / 'Formalization/Rules/ContractLiability.lean'
        path.parent.mkdir(parents=True)
        path.write_text(source, encoding='utf-8')
        terms = read(ROOT / 'data/terms.json')
        key, entry = next(paragraphs(self.tmp, terms, {'liability': 'R06'}))
        self.assertEqual(key, '606-10-45-2')
        self.assertEqual(set(entry['links']), {'R06', 'G023', 'S08', 'S09', 'S27'})
        for bad in ('-- Mapping:', '-- Scope:', '-- Source:', '-- Terms:', 'G023', 'advanceLiability',
                    '  USGAAP.liability'):
            path.write_text(source.replace(bad, 'bad_name'), encoding='utf-8')
            with self.assertRaises(ValueError, msg=bad):
                list(paragraphs(self.tmp, terms, {'liability': 'R06'}))
        for bad in ['by sorry', 'by admit', 'by decide']:
            code = 'def same (x : Bool) : Bool :=\n  x\n' + f'example : same true = true := {bad}\n' * 2
            with self.assertRaises(ValueError):
                style(code, 'same', True)


if __name__ == '__main__':
    unittest.main()
