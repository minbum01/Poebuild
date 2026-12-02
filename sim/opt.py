#!/usr/bin/env python3
"""후보 평가 실행기. import 해서 evaluate(base_xml, candidates) -> 결과 리스트."""
import json, math, os, pathlib, subprocess, tempfile
ROOT = pathlib.Path(__file__).resolve().parent.parent
POB_SRC = pathlib.Path(os.environ.get("POB_DIR", ROOT.parent / "pob")) / "src"
GOAL_DPS, GOAL_EHP = 1e8, 1e5

def evaluate(base_xml, cands, chunk=40):
    out = []
    for s in range(0, len(cands), chunk):
        part = cands[s:s + chunk]
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as t:
            json.dump(part, t)
        r = subprocess.run(["luajit", str(ROOT / "sim/opt.lua"), str(pathlib.Path(base_xml).resolve()), t.name],
                           cwd=POB_SRC, capture_output=True, text=True, errors="replace")
        os.unlink(t.name)
        rows = [json.loads(l[7:]) for l in r.stdout.splitlines() if l.startswith("@@OPT@@")]
        if len(rows) != len(part):
            raise RuntimeError(r.stdout[-1500:] + r.stderr[-1500:])
        for row in rows: row["i"] += s
        out += rows
    return out

def score(m):
    """누수 있으면 탈락. 목표 대비 로그 점수(둘 다 목표 넘으면 넘친 만큼 작게 가산)."""
    if m["leak"] > 1e-6 or m.get("leakMin", 0) > 1e-6: return -1e9
    if m.get("Net", 0) < 0: return -1e8 + m.get("Net", 0)   # 마나 유지 불가 = 탈락 (적자 작을수록 덜 나쁨)
    # 사용자 목표(2026-12-02): EHP >= 10만 은 필수 조건, 그 위에서 DPS 최대화 (EHP 는 소폭 가중)
    EHP_MIN = 100000
    if m["EHP"] < EHP_MIN: return -1e7 + math.log10(max(m["EHP"], 1))
    return math.log10(max(m["DPS"], 1)) + 0.1 * math.log10(max(m["EHP"], 1))

def table(rows, base=None, top=20):
    base = base or rows[0]["m"]
    rows = sorted(rows, key=lambda r: score(r["m"]), reverse=True)[:top]
    lines = ["| 후보 | DPS | EHP | 누수(충전최소 시) | 비예약마나 | 최소 최대피격 |", "|---|---|---|---|---|---|"]
    for r in rows:
        m = r["m"]
        pct = lambda k: f" ({(m[k] / base[k] - 1) * 100:+.0f}%)" if base[k] else ""
        lines.append(f"| {r['name']} | {m['DPS']:,.0f}{pct('DPS')} | {m['EHP']:,.0f}{pct('EHP')} | {m['leak']:.1f} ({m.get('leakMin',0):.1f}) | {m['ManaUnreserved']:,.0f} | {min(m['minHit'],1e9):,.0f} |")
    return "\n".join(lines)
