# Poebuild

PoE1 빌드를 Path of Building Community(PoB)로 **헤드리스(화면 없이) 시뮬레이션**하는 작업 공간.

## 설치
```bash
./setup.sh               # LuaJIT, lua 라이브러리 설치 + PoB를 ../pob 에 클론 + 문법 패치
./setup.sh --with-tests  # PoB 단위테스트 도구(busted)까지
```
- PoB 위치는 `POB_DIR`, 특정 버전 고정은 `POB_REF=<커밋|태그>` 환경변수로 지정.
- PoB 공식 배포판은 자체 LuaJIT 포크를 쓴다(`?.` 안전 탐색, `..=` 복합대입).
  `sim/patch_pob.py`가 이를 일반 LuaJIT 문법으로 바꾸고, 모든 파일 문법 검사를 한다.

## 사용
```bash
python3 sim/pob.py calc <PoB코드 | https://pobb.in/xxxx | builds/foo.xml>
python3 sim/pob.py calc builds/foo.xml --json
python3 sim/pob.py decode <코드|URL> -o builds/foo.xml   # 공유코드 -> XML
python3 sim/pob.py encode builds/foo.xml                # XML -> 공유코드 (PoB에 붙여넣기용)
```
### 기준 버전: 3.30
- 젬·아이템·몬스터 데이터는 PoB 최신판(=3.30) 것이 항상 쓰인다.
- 패시브 트리는 빌드에 저장된 버전을 따르므로, `calc`는 기본으로 **3_30 트리로 변환 후 계산**한다.
  변환 시 사라진 노드가 있으면 경고를 띄운다. `--tree keep`으로 끌 수 있고, `--save out.xml`로 변환 결과 저장.

헤드리스 PoB에는 압축(zlib) 함수가 비어 있어서, 공유코드 변환은 Python에서 한다.

## 검증 상태 (PoB c93b63b, 2026-11-29 기준)
- PoB CI가 실제로 돌리는 단위테스트(`busted --lua=luajit`) **928개 전부 통과**.
- `spec/TestBuilds`의 빌드별 기대값은 3.13 시절 값이라 PoB CI도 `exclude-tags = "builds"`로 제외한다.
  따라서 그 불일치는 환경 문제가 아님 (`sim/verify_fixtures.lua`로 확인 가능).

## 한계
- PoB의 계산 = 게임 실제 수치 아님. PoB가 모델링하지 않는 메커니즘은 반영 안 됨.
- 설정(Config) 탭의 조건(적 상태, 보스 종류, 버프 유무 등)이 결과를 크게 바꾼다. 비교할 땐 조건을 고정할 것.
