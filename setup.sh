#!/usr/bin/env bash
# Path of Building (PoE1) 헤드리스 환경 설치. 여러 번 실행해도 안전함.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
POB_DIR="${POB_DIR:-$ROOT/../pob}"
POB_REF="${POB_REF:-}"   # 비우면 최신 dev 브랜치, 특정 커밋/태그 고정 가능

if ! command -v luajit >/dev/null; then
  apt-get update -qq && apt-get install -y -qq luajit libluajit-5.1-dev luarocks
fi
command -v luarocks >/dev/null || apt-get install -y -qq luarocks libluajit-5.1-dev
luajit -e 'require "lua-utf8"' 2>/dev/null || luarocks --lua-version=5.1 install luautf8
luajit -e 'require "lfs"' 2>/dev/null || luarocks --lua-version=5.1 install luafilesystem

# --with-tests: PoB 단위테스트 도구(busted). 일부 의존성은 github archive 다운로드가
# 막힌 환경이 있어 git clone 으로 직접 빌드한다.
if [ "${1:-}" = "--with-tests" ] && ! command -v busted >/dev/null; then
  tmp=$(mktemp -d)
  git -c advice.detachedHead=false clone -q --depth 1 --branch 0.08 https://github.com/hoelzro/lua-term.git "$tmp/lua-term"
  (cd "$tmp/lua-term" && luarocks --lua-version=5.1 make lua-term-0.8-1.rockspec)
  git -c advice.detachedHead=false clone -q --depth 1 --branch v1.1.2-0 https://github.com/Olivine-Labs/mediator_lua.git "$tmp/mediator"
  (cd "$tmp/mediator" && luarocks --lua-version=5.1 make mediator_lua-1.1.2-0.rockspec)
  luarocks --lua-version=5.1 install busted
  rm -rf "$tmp"
fi

if [ ! -d "$POB_DIR/.git" ]; then
  git clone --depth 1 https://github.com/PathOfBuildingCommunity/PathOfBuilding.git "$POB_DIR"
fi
if [ -n "$POB_REF" ]; then
  git -C "$POB_DIR" fetch --depth 1 origin "$POB_REF" && git -C "$POB_DIR" checkout -q FETCH_HEAD
fi

# PoB는 자체 LuaJIT 포크(?. 연산자, ..= 복합대입)를 씀 -> 일반 LuaJIT용으로 변환
python3 "$ROOT/sim/patch_pob.py" "$POB_DIR/src"
echo "OK: PoB at $(git -C "$POB_DIR" log -1 --format='%h %cd')"
