# snippet-picker.nvim

현재 버퍼에서 사용할 수 있는 LuaSnip 스니펫을 Snacks Picker로 검색합니다. 본문과 세부 정보를 확인하고, 선택한 스니펫을 확장하거나 텍스트를 복사할 수 있습니다.

## 요구사항

- Neovim 0.11.3 이상. `vim.pack` 예시는 0.12 이상을 사용합니다.
- LuaSnip (`L3MON4D3/LuaSnip`)과 Snacks.nvim (`folke/snacks.nvim`)
- 시스템 클립보드 복사에는 Neovim의 클립보드 공급자가 필요합니다. 자세한 내용은 `:help clipboard`를 참조하세요.

## 설치

### lazy.nvim

플러그인 스펙에 추가합니다. 이미 Snacks.nvim 스펙이 있으면 그 스펙에 Picker 설정을 유지하고, 아래 의존성에는 `"folke/snacks.nvim"`만 선언해도 됩니다.

```lua
return {
  "jo4086/snippet-picker.nvim",
  main = "snippet-picker",
  dependencies = {
    "L3MON4D3/LuaSnip",
    { "folke/snacks.nvim", opts = { picker = { enabled = true } } },
  },
  opts = {},
  keys = {
    {
      "<leader>sz",
      function()
        require("snippet-picker").open()
      end,
      desc = "Search Snippets",
    },
  },
}
```

로컬 체크아웃을 사용하려면 스펙의 저장소 이름 대신 `dir = vim.fn.expand("~/path/to/snippet-picker.nvim"),`를 지정합니다.

### vim.pack

`init.lua`에서 세 플러그인을 추가한 뒤 [공통 설정](#공통-설정)을 적용합니다.

```lua
vim.pack.add({
  "https://github.com/L3MON4D3/LuaSnip",
  "https://github.com/folke/snacks.nvim",
  "https://github.com/jo4086/snippet-picker.nvim",
})
```

### 수동 설치

Neovim에서 `:echo stdpath('data')`로 데이터 경로를 확인합니다. 다음 예시의 `nvim_data_dir`에 그 경로를 지정하고 셸에서 실행합니다.

```sh
nvim_data_dir="$HOME/.local/share/nvim"
packages="$nvim_data_dir/site/pack/snippet-picker/start"
mkdir -p "$packages"
git clone https://github.com/L3MON4D3/LuaSnip "$packages/LuaSnip"
git clone https://github.com/folke/snacks.nvim "$packages/snacks.nvim"
git clone https://github.com/jo4086/snippet-picker.nvim "$packages/snippet-picker.nvim"
```

[공통 설정](#공통-설정)을 추가하고 Neovim을 다시 시작합니다. 이 경로는 Neovim이 시작할 때 읽는 기본 패키지 경로입니다.

### 공통 설정

`vim.pack`이나 수동 설치 후 `init.lua`에 추가합니다. Snacks를 이미 초기화하고 있다면 기존 `setup()`에 `picker = { enabled = true }`를 추가합니다.

```lua
require("snacks").setup({ picker = { enabled = true } })
require("snippet-picker").setup({})

vim.keymap.set("n", "<leader>sz", function()
  require("snippet-picker").open()
end, { desc = "Search Snippets" })
```

피커에는 LuaSnip에 등록된 스니펫이 표시됩니다. 스니펫 로더는 기존 LuaSnip 설정에서 관리합니다. 예를 들어 Neovim 설정 디렉터리의 `snippets/`에 Lua 형식으로 정의했다면 LuaSnip 설정에 다음을 추가할 수 있습니다.

```lua
require("luasnip.loaders.from_lua").lazy_load({
  paths = { vim.fn.stdpath("config") .. "/snippets" },
})
```

## 사용법

- 위 예시의 `<leader>sz`로 열거나 Lua에서 `require("snippet-picker").open()`을 호출합니다.
- 트리거, 이름, 설명, 파일타입으로 검색하고 Preview와 Details에서 선택 항목을 확인합니다.
- `<CR>`로 원래 편집 위치에서 확장합니다. `<C-y>`로 LuaSnip의 미리보기 텍스트를 시스템 클립보드에 복사합니다. 자리표시자가 있는 스니펫은 복사본에도 자리표시자가 남습니다.

## 설정

Lua에서 `require("snippet-picker").setup(opts)`를 호출하거나 lazy.nvim 스펙의 `opts`에 값을 지정합니다. `setup()` 없이 피커를 열면 기본값을 사용합니다.

| 옵션 | 기본값 | 설명 |
| --- | --- | --- |
| `title` | `"Snippets"` | 피커와 목록 패널 제목 |
| `layout.width` | `0.9` | 편집 영역 대비 피커 너비 비율 |
| `layout.height` | `0.85` | 편집 영역 대비 피커 높이 비율 |
| `layout.preview_ratio` | `0.6` | 오른쪽 패널 높이 중 Preview가 차지하는 비율 |
| `keys.copy` | `"<C-y>"` | 피커 내부 복사 키. `false`로 비활성화 |

레이아웃 비율은 0보다 크고 1보다 작은 값입니다. 생략한 옵션에는 기본값이 적용됩니다.

## 문서

- Neovim 도움말 `:help snippet-picker`
- [아키텍처](docs/ARCHITECTURE.md)
- [로드맵](docs/ROADMAP.md)

## 라이선스

[Apache License 2.0](LICENSE)
