# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Accepted MISO exception: keep the SAM7S shortfall visible, fail regressions."""
import csv
import json
import math
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
POLICY=ROOT/'config/boards/sidi/spi-miso-exception.json'
ID='pc2086-sam7s-miso-20261116'
CONDITIONS={'8_slow_1200mv_85c','8_slow_1200mv_0c','MIN_fast_1200mv_0c'}


def policy():
    p=json.loads(POLICY.read_text())
    if (p.get('id')!=ID or p.get('pin_delay_limit_ns')!=6.01 or
        p.get('SAM7S_informational_budget_ns')!=4.13 or p.get('MISO_hold_min_ns')!=0 or
        p.get('worst_case_SAM7S_closed') is not False or not p.get('justification') or
        not p.get('authorization') or not (ROOT/p['documentation']).is_file()):
        raise ValueError('Accepted MISO exception missing, changed or undocumented')
    return p


def validate_rows(rows):
    if len(rows)!=3 or {r['condition']for r in rows}!=CONDITIONS or {r['corner']for r in rows}!={'0','1','2'}:
        raise ValueError('Exactly three unique expected corners are required')
    for row in rows:
        names=['clock_pin_to_register_ns','register_to_pin_ns','pin_delay_ns','limit_ns',
               'limit_margin_ns','SAM7S_info_margin_ns','setup_slack_ns','hold_slack_ns']
        v={n:float(row[n])for n in names}
        if not all(math.isfinite(x)for x in v.values()):raise ValueError('Nonfinite SPI measurement')
        if abs(v['limit_ns']-6.01)>1e-9:raise ValueError('Unapproved SPI ceiling')
        total=v['pin_delay_ns']
        if abs(total-v['clock_pin_to_register_ns']-v['register_to_pin_ns'])>0.002:
            raise ValueError('Source clock insertion omitted or inconsistent')
        if abs(v['limit_margin_ns']-(6.01-total))>0.002 or abs(v['SAM7S_info_margin_ns']-(4.13-total))>0.002:
            raise ValueError('SPI margins inconsistent')
        if total>6.01 or min(v['setup_slack_ns'],v['hold_slack_ns'])<0:
            raise ValueError('MISO delay ceiling or falling-edge hold failed')
        if any(row[n]!='1'for n in ['IOE','direct_SCK','falling_launch','falling_capture']):
            raise ValueError('MISO must use an IOE and direct falling-edge SCK')
    return rows


def validate_gate(folder):
    folder=Path(folder);accepted=policy()
    if json.loads((folder/'spi-miso-exception.json').read_text())!=accepted:
        raise ValueError('Staged MISO exception differs from the accepted policy')
    gate=dict(line.split()for line in (folder/'timing-gate.txt').read_text().splitlines())
    if gate.get('TIMING_PASSED')!='1' or gate.get('SPI_EXCEPTION_PRESENT')!='1' or gate.get('SAM7S_WORST_CASE_CLOSED')!='0':
        raise ValueError('Strict timing gate or accepted exception failed')
    summary=(folder/'timing-summary.txt').read_text()
    if any(line.startswith(('NEGATIVE ','FAIL '))for line in summary.splitlines()):
        raise ValueError('Another negative timing path or physical regression remains')
    rows=list(csv.DictReader((folder/'spi-miso-corners.csv').open(newline='')))
    validate_rows(rows)
    return {'accepted_exception':ID,'strict_gate_passed_with_exception':True,
            'SAM7S_worst_case_closed':False,'corners':rows}
