# 俳句 Neovim プラグイン 企画書

## 🎯 プロジェクト概要

### プロジェクト名
**`ash-haiku.nvim`** ✨

> "Burn away the noise, keep only the essence"
> （雑音を焼き払い、本質だけを残せ）

**命名の意図**:
- ash（灰）= 燃え尽きた後に残る本質
- 破壊と創造の両面を持つ
- 視覚的なアニメーション（燃焼→灰化→崩落）との親和性

### コンセプト
**「心に俳句だけを抱いて生きろ」**

コードの本質だけを残し、冗長な部分をビジュアル的に削ぎ落とすことで、俳句の精神性をNeovimで体現する。

### ターゲットユーザー
- Neovimユーザー
- 日本文化に興味のある開発者
- ミニマリズムを愛する人々
- 「useless but beautiful」なプラグインを楽しめる人

---

## 🌸 機能仕様

### コア機能

#### コマンド1: `:AshHaiku`
表示中のバッファに対して、以下の動作を実行：

1. **文字選択アルゴリズム**
   - カーソル位置を含む行範囲の中心を基準点とする
   - 5-7-5の文字数に最も近い行を選出
   - 選出基準：
     - 1行目: 5文字に最も近い行
     - 2行目: 7文字に最も近い行  
     - 3行目: 5文字に最も近い行

2. **アニメーション効果（4フェーズ）**
   
   **Phase 1: 発火 (Ignition) - 0.3秒**
   - 選ばれなかった行の文字周辺に 🔥 絵文字が散発的に出現
   - ランダムな位置から燃え始める
   
   **Phase 2: 燃焼 (Burning) - 0.5秒**
   - 文字色が段階的に変化: 白 → 黄 → 橙 → 赤 → 暗赤
   - 文字が「ちらつく」効果（明滅）
   - 隣接する文字に燃え広がる
   
   **Phase 3: 灰化 (Ashing) - 0.4秒**
   - 燃えた文字が灰の記号 `░` に置き換わる
   - 色が灰色 (#808080) に変化
   
   **Phase 4: 崩落 (Falling) - 1.0秒**
   - 灰化した記号が重力に従って下方向に落下
   - 文字は列（column）を維持したまま移動
   - 画面下部に灰が積み上がる

3. **最終状態**
   - 5-7-5の3行だけが画面中央に残る
   - 他の文字は画面下部に積み上がっている

#### コマンド2: `:AshRestore`
元のバッファ状態に復元する

### 拡張機能（オプション）

#### Phase 2 で実装予定
- `:AshYank` - 残った俳句をクリップボードにコピー
- `:AshSave` - 俳句をファイルに保存
- 英語対応（5-7-5音節カウント）
- カスタマイズ可能な文字数パターン

---

## 🔧 技術仕様

### 開発環境
- **言語**: Lua
- **ターゲット**: Neovim 0.9.0+
- **依存関係**: なし（ゼロ依存）

### 技術アプローチ

#### 1. アニメーションシステム
**参考実装**: [cellular-automaton.nvim](https://github.com/Eandrju/cellular-automaton.nvim)

```lua
-- アニメーションの基本構造
local animation = {
  fps = 50,
  duration = 2000, -- ms
  update = function(grid)
    -- グリッド更新ロジック
  end
}
```

#### 2. バッファ操作
- `vim.api.nvim_buf_get_lines()` でバッファ内容取得
- `vim.api.nvim_buf_set_extmark()` でextmarksを使った視覚効果
- `vim.api.nvim_buf_set_virtual_text()` で仮想テキスト表示

#### 3. 文字カウントロジック

```lua
-- 日本語と英語の混在対応
local function count_chars(line)
  local count = 0
  for char in line:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
    count = count + 1
  end
  return count
end
```

#### 4. 物理演算（簡易版）

```lua
-- 各文字に「落下速度」を持たせる
local char = {
  row = 5,
  col = 10,
  velocity = 0,
  acceleration = 0.5
}
```

---

## 📁 プロジェクト構造

```
ash-haiku.nvim/
├── lua/
│   └── ash-haiku/
│       ├── init.lua          # メインエントリーポイント
│       ├── animation.lua     # アニメーションエンジン
│       ├── selector.lua      # 5-7-5選択ロジック
│       ├── fire.lua          # 燃焼エフェクト
│       ├── physics.lua       # 灰の落下演算
│       └── config.lua        # 設定管理
├── plugin/
│   └── ash-haiku.vim         # コマンド定義
├── doc/
│   └── ash-haiku.txt         # ヘルプドキュメント
├── README.md
├── LICENSE
└── .luarc.json
```

---

## 🗓️ 実装スケジュール

### Phase 1: MVP (Minimum Viable Product)
**期間**: 1-2日

- [x] プロジェクト初期化
- [ ] 基本的な文字カウント機能
- [ ] 5-7-5選択アルゴリズム
- [ ] シンプルな「消失」エフェクト（アニメーションなし）
- [ ] `:AshHaiku` コマンド実装

### Phase 2: アニメーション
**期間**: 2-3日

- [ ] 落下アニメーション実装
- [ ] extmarks/virtual textを使った視覚効果
- [ ] FPS制御とパフォーマンス最適化
- [ ] `:AshRestore` コマンド実装

### Phase 3: 洗練
**期間**: 1-2日

- [ ] エラーハンドリング
- [ ] ユーザー設定対応
- [ ] ドキュメント作成
- [ ] GIF/動画デモ作成

### Phase 4: 公開準備
**期間**: 1日

- [ ] README.md充実
- [ ] GitHub Actions CI/CD
- [ ] r/neovimで紹介
- [ ] Twitter/Xで宣伝

---

## 🎨 設定例

```lua
require('ash-haiku').setup({
  -- アニメーション速度（FPS）
  fps = 50,
  
  -- 対象パターン（5-7-5 以外も可能に）
  pattern = {5, 7, 5},
  
  -- アニメーション有効/無効
  animation_enabled = true,
  
  -- 燃焼エフェクト設定
  fire = {
    enabled = true,
    duration = 300, -- ms
    colors = {'#FFFF00', '#FFA500', '#FF4500', '#8B0000'}, -- 黄→橙→赤→暗赤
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

-- キーマップ例
vim.keymap.set('n', '<leader>az', '<cmd>AshHaiku<CR>', { desc = 'Ash Haiku Mode' })
vim.keymap.set('n', '<leader>ar', '<cmd>AshRestore<CR>', { desc = 'Restore Buffer' })
```

---

## 📚 参考資料

### 類似プラグイン
1. **cellular-automaton.nvim**  
   https://github.com/Eandrju/cellular-automaton.nvim  
   アニメーション実装の参考

2. **drop.nvim**  
   https://github.com/folke/drop.nvim  
   パーティクルエフェクトの参考

3. **vim-muse**  
   https://github.com/gmarmstrong/vim-muse  
   音節カウントロジックの参考

### 技術リソース
- [Neovim API documentation](https://neovim.io/doc/user/api.html)
- [nvim_buf_set_extmark()](https://neovim.io/doc/user/api.html#nvim_buf_set_extmark())
- [Lua patterns for UTF-8](http://lua-users.org/wiki/LuaUnicode)

---

## 🌟 マーケティング戦略

### キャッチフレーズ候補
- "心に俳句だけを抱いて生きろ"
- "Code like poetry, edit with zen"
- "Less is more, 5-7-5 at its core"

### 宣伝チャネル
1. **Reddit**: r/neovim, r/vim
2. **Twitter/X**: #neovim #vim #haiku
3. **Hacker News**: Show HN
4. **Qiita/Zenn**: 日本語技術記事

### デモ動画のシナリオ
1. 長いコードファイルを開く
2. `:Haiku` を実行
3. 文字が崩れ落ちるアニメーション
4. 5-7-5だけが美しく残る
5. 禅的な音楽をBGMに

---

## 🚀 成功の定義

- GitHub Stars: 100+ (1ヶ月以内)
- Reddit r/neovim で 100+ upvotes
- awesome-neovim リストに掲載
- 日本の技術ブログで言及される

---

## 💭 備考

### 技術的課題
1. **Unicode処理**: 日本語、絵文字、結合文字の正確なカウント
2. **パフォーマンス**: 大きなファイルでのアニメーション最適化
3. **端末互換性**: 各種ターミナルでの動作確認

### 将来的な拡張
- AI連携で本当に意味のある俳句を生成
- 川柳モード（5-7-5で面白いものを選出）
- 季語データベース統合
- コミュニティ俳句コンテスト機能

---

**作成日**: 2025-11-09  
**バージョン**: 1.0  
**ステータス**: 企画フェーズ
