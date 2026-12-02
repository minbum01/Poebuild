#!/usr/bin/env python3
"""PoE1 Path of Building 헤드리스 시뮬레이터 CLI.

  python3 sim/pob.py calc <PoB코드 | pobb.in URL | build.xml>   # 계산 결과 출력
  python3 sim/pob.py calc ... --json                            # JSON으로 출력
  python3 sim/pob.py decode <코드|URL> -o builds/foo.xml         # 코드 -> XML
  python3 sim/pob.py encode builds/foo.xml                      # XML -> PoB 코드
"""
import argparse, base64, json, os, pathlib, re, subprocess, sys, tempfile, urllib.request, zlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
POB_SRC = pathlib.Path(os.environ.get("POB_DIR", ROOT.parent / "pob")) / "src"


def decode_code(code: str) -> str:
    code = code.strip().replace("-", "+").replace("_", "/")
    code += "=" * (-len(code) % 4)
    return zlib.decompress(base64.b64decode(code)).decode("utf-8")


def encode_xml(xml: str) -> str:
    return base64.b64encode(zlib.compress(xml.encode("utf-8"), 9)).decode().replace("+", "-").replace("/", "_")


def load_xml(src: str) -> str:
    p = pathlib.Path(src)
    if p.exists():
        text = p.read_text(encoding="utf-8")
        return text if text.lstrip().startswith("<") else decode_code(text)
    m = re.match(r"https?://pobb\.in/([\w-]+)", src)
    if m:
        req = urllib.request.Request(f"https://pobb.in/{m.group(1)}/raw", headers={"User-Agent": "Path of Building/2.69.0"})
        with urllib.request.urlopen(req, timeout=30) as r:
            return decode_code(r.read().decode())
    return decode_code(src)


def calc(xml: str, tree: str = "3_30", save: str | None = None) -> dict:
    with tempfile.NamedTemporaryFile("w", suffix=".xml", delete=False, encoding="utf-8") as t:
        t.write(xml)
    env = dict(os.environ, LUA_PATH="../runtime/lua/?.lua;../runtime/lua/?/init.lua;;", POB_TREE=tree)
    if save:
        env["POB_SAVE"] = str(pathlib.Path(save).resolve())
    r = subprocess.run(["luajit", str(ROOT / "sim" / "pob_calc.lua"), t.name],
                       cwd=POB_SRC, env=env, capture_output=True, text=True, errors="replace")
    os.unlink(t.name)
    line = next((l for l in r.stdout.splitlines() if l.startswith("@@POBJSON@@")), None)
    if not line:
        sys.exit("PoB 계산 실패:\n" + r.stdout[-3000:] + r.stderr[-3000:])
    return json.loads(line[len("@@POBJSON@@"):])


def fmt(v):
    if v is None: return "∞"
    return f"{v:,.1f}" if abs(v) < 1000 else f"{v:,.0f}"


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("calc"); c.add_argument("src"); c.add_argument("--json", action="store_true")
    c.add_argument("--tree", default="3_30", help="기준 패시브트리 버전 (기본 3_30, keep=변환 안 함)")
    c.add_argument("--save", help="(트리 변환된) 빌드를 이 경로에 XML로 저장")
    d = sub.add_parser("decode"); d.add_argument("src"); d.add_argument("-o")
    e = sub.add_parser("encode"); e.add_argument("xml")
    u = sub.add_parser("upload", help="XML -> pobb.in 업로드 (PoB와 같은 방식: 코드를 POST)")
    u.add_argument("xml")
    b = sub.add_parser("build", help="스펙(.lua) -> 빌드 XML 생성 후 계산")
    b.add_argument("spec"); b.add_argument("-o", required=True)
    a = ap.parse_args()
    if a.cmd == "upload":
        code = encode_xml(pathlib.Path(a.xml).read_text(encoding="utf-8"))
        req = urllib.request.Request("https://pobb.in/pob/", data=code.encode(), method="POST",
                                     headers={"User-Agent": "Path of Building/2.69.0"})
        with urllib.request.urlopen(req, timeout=60) as r:
            print("https://pobb.in/" + r.read().decode().strip())
        return
    if a.cmd == "build":
        out = pathlib.Path(a.o).resolve()
        r = subprocess.run(["luajit", str(ROOT / "sim" / "build_from_spec.lua"), str(pathlib.Path(a.spec).resolve()), str(out)],
                           cwd=POB_SRC, capture_output=True, text=True, errors="replace")
        msgs = [l for l in r.stdout.splitlines() if l.startswith("@@")]
        if not out.exists() or r.returncode:
            sys.exit("빌드 생성 실패:\n" + r.stdout[-3000:] + r.stderr[-3000:])
        print("\n".join(m.replace("@@BUILD@@", "생성:").replace("@@WARN@@", "  !") for m in msgs))
        return
    if a.cmd == "decode":
        xml = load_xml(a.src)
        (pathlib.Path(a.o).write_text(xml, encoding="utf-8") if a.o else print(xml))
    elif a.cmd == "encode":
        print(encode_xml(pathlib.Path(a.xml).read_text(encoding="utf-8")))
    else:
        res = calc(load_xml(a.src), a.tree, a.save)
        if a.json:
            print(json.dumps(res, ensure_ascii=False, indent=2)); return
        print(f"{res.get('className')} / {res.get('ascendancy')}  Lv{res.get('level')}  "
              f"tree {res.get('treeVersion')}  main skill: {res.get('mainSkill')}")
        tc = res.get("treeConverted")
        if tc:
            print(f"  * 트리 {tc['from']} -> {tc['to']} 변환: 찍은 노드 {tc['nodesBefore']} -> {tc['nodesAfter']}"
                  + ("  (사라진 노드 있음! 트리 재확인 필요)" if tc['nodesAfter'] < tc['nodesBefore'] else ""))
        for k, v in res["stats"].items():
            print(f"  {k:28s} {fmt(v)}")
        for w in res.get("warnings", []):
            print("  ! " + w)


if __name__ == "__main__":
    main()
