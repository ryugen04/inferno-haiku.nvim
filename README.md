# inferno-haiku.nvim

> "Burn away the noise, keep only the essence"
> （雑音を焼き払い、本質だけを残せ）

コードの本質だけを残し、冗長な部分をビジュアル的に削ぎ落とすことで、俳句の精神性をNeovimで体現するプラグインです。

## コンセプト

**「心に俳句だけを抱いて生きろ」**

バッファ内のテキストから5-7-5の文字数パターンに最も近い3行を選出し、他の行を美しいアニメーション（燃焼→灰化→崩落）で消し去ります。

## デモ

（TODO: GIF/動画を追加予定）

## 機能

- 5-7-5パターンに基づく行選択アルゴリズム
- 4段階のアニメーション効果
  - Phase 1: 発火 - ランダムな位置から燃え始める
  - Phase 2: 燃焼 - 文字色が段階的に変化（白→黄→橙→赤→暗赤）
  - Phase 3: 灰化 - 文字が灰の記号に置き換わる
  - Phase 4: 崩落 - 灰が重力に従って落下
- 元の状態への復元機能
- 完全なカスタマイズ性

## 要件

- Neovim 0.9.0以上
- 依存関係: なし（ゼロ依存）

## インストール

### lazy.nvim

```lua
{
  'your-username/inferno-haiku.nvim',
  config = function()
    require('inferno-haiku').setup({
      -- オプション設定
    })
  end,
}
```

### vim-plug

```vim
Plug 'your-username/inferno-haiku.nvim'
```

### packer.nvim

```lua
use {
  'your-username/inferno-haiku.nvim',
  config = function()
    require('inferno-haiku').setup()
  end
}
```

## 使い方

### 基本的な使い方

1. 任意のテキストファイルを開く
2. `:InfernoHaiku` コマンドを実行
3. 5-7-5パターンに従って行が選出され、アニメーションが開始される
4. 元に戻すには `:InfernoRestore` コマンドを実行

### キーマップの設定例

```lua
vim.keymap.set('n', '<leader>ih', '<cmd>InfernoHaiku<CR>', { desc = 'Inferno Haiku Mode' })
vim.keymap.set('n', '<leader>ir', '<cmd>InfernoRestore<CR>', { desc = 'Restore Buffer' })
```

## 設定

デフォルト設定:

```lua
require('inferno-haiku').setup({
  -- アニメーション速度（FPS）
  fps = 50,

  -- 対象パターン（5-7-5）
  pattern = { 5, 7, 5 },

  -- アニメーション有効/無効
  animation_enabled = true,

  -- 燃焼エフェクト設定
  fire = {
    enabled = true,
    duration = 300, -- ms
    colors = { '#FFFF00', '#FFA500', '#FF4500', '#8B0000' }, -- 黄→橙→赤→暗赤
    phases = {
      ignition = 300,  -- 発火フェーズ (ms)
      burning = 500,   -- 燃焼フェーズ (ms)
      ashing = 400,    -- 灰化フェーズ (ms)
      falling = 1000,  -- 崩落フェーズ (ms)
    },
  },

  -- 灰化設定
  ash = {
    char = '░', -- 灰を表す文字: '░', '▒', '▓', '·', '∴'
    color = '#808080', -- 灰色
  },

  -- 文字が落ちる速度
  gravity = 0.5,

  -- 選択された行のハイライト
  highlight_group = 'Visual',
})
```

## コマンド

| コマンド | 説明 |
|---------|------|
| `:InfernoHaiku` | 現在のバッファに俳句モードを適用 |
| `:InfernoRestore` | バッファを元の状態に復元 |

## アーキテクチャ

```
inferno-haiku.nvim/
├── lua/
│   └── inferno-haiku/
│       ├── init.lua          # メインエントリーポイント
│       ├── animation.lua     # アニメーションエンジン
│       ├── selector.lua      # 5-7-5選択ロジック
│       ├── fire.lua          # 燃焼エフェクト
│       ├── physics.lua       # 灰の落下演算
│       └── config.lua        # 設定管理
├── plugin/
│   └── inferno-haiku.vim         # コマンド定義
└── doc/
    └── inferno-haiku.txt         # ヘルプドキュメント
```

## 類似プラグイン

- [cellular-automaton.nvim](https://github.com/Eandrju/cellular-automaton.nvim) - アニメーション実装の参考
- [drop.nvim](https://github.com/folke/drop.nvim) - パーティクルエフェクトの参考

## ライセンス

MIT License

## 開発者向け

### テスト方法

自動テストを実行:

```bash
# すべてのテストを実行
make test

# 特定のテストファイルを実行
make test-file FILE=tests/selector_spec.lua

# Lintチェック
make lint
```

手動テスト:

```bash
# サンプルファイルでテスト
nvim examples/sample.txt
# Neovim内で
:set rtp+=.
:runtime plugin/inferno-haiku.vim
:InfernoHaiku
```

### テストフレームワーク

- [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) - テストフレームワーク
- [luacheck](https://github.com/mpeterv/luacheck) - Lintツール
- [stylua](https://github.com/JohnnyMorganz/StyLua) - コードフォーマッター

### 貢献

プルリクエストを歓迎します。

1. このリポジトリをフォーク
2. フィーチャーブランチを作成 (`git checkout -b feature/amazing-feature`)
3. テストを書く・実行する (`make test`)
4. 変更をコミット (`git commit -m 'feat: add amazing feature'`)
5. ブランチをプッシュ (`git push origin feature/amazing-feature`)
6. プルリクエストを作成

## クレジット

作成者: inferno-haiku.nvim contributors

---

**"心に俳句だけを抱いて生きろ"**
