# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Regression gate controls, using measured PC2086 corner rows."""
import copy,csv,json,sys,tempfile,unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'tools'))
import sidi_spi_exception as gate
class GateTests(unittest.TestCase):
 def rows(self):return list(csv.DictReader((Path(__file__).parent/'fixtures/spi-baseline.csv').read_text().splitlines()))
 def test_measured_pc2086_passes(self):self.assertEqual(len(gate.validate_rows(self.rows())),3);self.assertFalse(gate.policy()['worst_case_SAM7S_closed'])
 def test_degraded_pin_delay_rejected(self):
  rows=self.rows();rows[0]['pin_delay_ns']='6.11';rows[0]['clock_pin_to_register_ns']='2.949';rows[0]['limit_margin_ns']='-0.10';rows[0]['SAM7S_info_margin_ns']='-1.98'
  with self.assertRaises(ValueError):gate.validate_rows(rows)
 def test_lost_ioe_rejected(self):
  rows=self.rows();rows[0]['IOE']='0'
  with self.assertRaises(ValueError):gate.validate_rows(rows)
 def test_negative_hold_rejected(self):
  rows=self.rows();rows[0]['hold_slack_ns']='-0.01'
  with self.assertRaises(ValueError):gate.validate_rows(rows)
 def test_omitted_source_clock_insertion_rejected(self):
  rows=self.rows();rows[0]['pin_delay_ns']=rows[0]['register_to_pin_ns']
  with self.assertRaises(ValueError):gate.validate_rows(rows)
 def test_missing_or_duplicate_corner_rejected(self):
  rows=self.rows();rows[2]=copy.deepcopy(rows[0])
  with self.assertRaises(ValueError):gate.validate_rows(rows)
 def test_signed_sampler_margin_cannot_be_hidden(self):
  rows=self.rows();rows[0]['SAM7S_info_margin_ns']='0'
  with self.assertRaises(ValueError):gate.validate_rows(rows)
 def test_other_negative_path_blocks_constructor_gate(self):
  with tempfile.TemporaryDirectory(prefix='pc2086-gate-test-') as temp:
   p=Path(temp);(p/'spi-miso-exception.json').write_text(json.dumps(gate.policy()));(p/'timing-gate.txt').write_text('TIMING_PASSED 1\nSPI_EXCEPTION_PRESENT 1\nSAM7S_WORST_CASE_CLOSED 0\n');(p/'timing-summary.txt').write_text('NEGATIVE setup -0.01 CPU -> RAM\n')
   with self.assertRaises(ValueError):gate.validate_gate(p)
if __name__=='__main__':unittest.main()
