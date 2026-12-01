# 저장소 작업 지침

이 저장소는 개인 Neovim 설정의 LuaSnip 피커를 독립 플러그인으로 분리합니다. 사용법과 설치는 [README.md](README.md), 모듈 구조와 공개 API 설계는 [아키텍처](docs/ARCHITECTURE.md), 작업 순서는 [로드맵](docs/ROADMAP.md)을 참조합니다.

## 모듈 경계

- `lua/snippet-picker/init.lua`에 공개 API와 Snacks Picker 구성을 둡니다. 기존 `require("snippet-picker").open()` 호출을 유지합니다.
- LuaSnip은 스니펫 데이터와 확장을 담당하고, Snacks.nvim은 피커 UI를 담당합니다. 의존성은 설치 예시에 명시하고 Lua 모듈에서 직접 불러옵니다.
- 스니펫 경로·로더와 호출 키는 사용자 설정에 둡니다. 플러그인 코드에 개인 디렉터리, LazyVim 헬퍼, 전역 `Snacks` 접근을 추가하지 않습니다.
- 목록과 Preview/Details의 기본 배치, 검색 범위, 기본 복사 키 및 확장 동작을 회귀 기준으로 사용합니다. 피커 창과 예약된 갱신은 인스턴스 단위로 관리합니다.

## 작업 범위와 검증

- 첫 구현은 기존 기능의 안정화와 독립 실행에 집중합니다. 새로운 키보드 탐색 동작은 별도 요구가 확인되면 검토합니다.

- `~/.config/nvim3/` 수정과 Git 커밋은 별도 요청을 받은 뒤 진행합니다. 원본 설정은 동작을 확인하는 읽기 전용 참조로 사용합니다.
- 별도 Neovim 프로필에서 키 호출과 `open()`을 검증합니다. 설치 안내는 lazy.nvim, vim.pack, 수동 설치를 다룹니다. lazy.nvim의 `dir`이 가리키는 모듈이 실제로 로드되는지 확인하고, [로드맵](docs/ROADMAP.md)의 검증 항목을 사용합니다.
- 공개 API, 기본값, 의존성 또는 설치 동작이 바뀌면 README 예시와 `doc/snippet-picker.txt`를 실제 동작과 함께 확인합니다.
