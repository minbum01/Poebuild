"""PoB 고유 아이템 원문(데이터 그대로)을 raw 로. 최신 변형 선택, 영향력 줄 삽입. (아이템 텍스트 직접 타이핑 금지용)"""
import re, pathlib
D = pathlib.Path(__file__).resolve().parent.parent.parent / "pob/src/Data/Uniques"
def maxroll(t):
    return re.sub(r"\((-?[\d.]+)-(-?[\d.]+)\)", lambda m: m.group(2) if float(m.group(2)) >= float(m.group(1)) else m.group(1), t)
def raw(name, influence=None, variant=None, extra_lines=(), best=True):
    for f in D.rglob("*.lua"):
        for blk in re.findall(r"\[\[(.*?)\]\]", f.read_text(encoding="utf-8", errors="replace"), re.S):
            L = blk.strip().splitlines()
            if not L or L[0] != name: continue
            L = [l for l in L if not l.startswith("Selected Variant")]
            vidx = [i for i, l in enumerate(L) if l.startswith("Variant:")]
            ins = (vidx[-1] + 1) if vidx else next(i for i, l in enumerate(L) if i >= 2 and not l.startswith("{variant") and not l.startswith(("Source:", "League:", "Requires", "Limited", "Radius", "Has Alt"))) 
            add = []
            if vidx: add.append(f"Selected Variant: {variant or len(vidx)}")
            if influence: add.append(f"{influence} Item")
            L = L[:ins] + add + L[ins:]
            out = "\n".join(["Rarity: UNIQUE"] + L + list(extra_lines))
            return maxroll(out) if best else out
    raise KeyError(name)
