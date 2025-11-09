# テスト戦略とガイドライン

## テスト構造

```
tests/
├── minimal_init.lua      # テスト用のNeovim初期化設定
├── config_spec.lua       # config.luaのテスト
├── selector_spec.lua     # selector.luaのテスト
└── animation_spec.lua    # animation.luaのテスト
```

## テストフレームワーク

### plenary.nvim

Neovimプラグインのテストに広く使われているテストフレームワーク。

- BDDスタイルのテスト（describe/it/assert）
- 非同期テストのサポート
- Neovim APIへの完全なアクセス

### テストの実行方法

#### すべてのテストを実行

```bash
make test
```

#### 特定のテストファイルを実行

```bash
make test-file FILE=tests/selector_spec.lua
```

#### 個別にテストを実行（デバッグ用）

```bash
nvim --headless --noplugin -u tests/minimal_init.lua \
  -c "PlenaryBustedFile tests/selector_spec.lua"
```

## テストの書き方

### 基本的な構造

```lua
local module = require('inferno-haiku.module')

describe('module', function()
  describe('function_name', function()
    it('期待される動作の説明', function()
      -- Arrange: テストデータの準備
      local input = 'test'

      -- Act: テスト対象の関数を実行
      local result = module.function_name(input)

      -- Assert: 期待される結果を検証
      assert.equals('expected', result)
    end)
  end)
end)
```

### バッファを使うテスト

```lua
before_each(function()
  vim.cmd('enew')  -- 新しいバッファを作成
end)

after_each(function()
  vim.cmd('bwipeout!')  -- テスト後にバッファを削除
end)

it('バッファに対する操作をテスト', function()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, {'line1', 'line2'})
  -- テストコード
end)
```

### アサーション

```lua
-- 等価性
assert.equals(expected, actual)
assert.same(expected_table, actual_table)

-- 真偽値
assert.is_true(value)
assert.is_false(value)

-- nil チェック
assert.is_nil(value)
assert.is_not_nil(value)

-- 文字列マッチ
assert.matches('pattern', string)

-- テーブル
assert.is_table(value)
```

## テストカバレッジ

### カバレッジ対象

1. **config.lua**
   - デフォルト設定の検証
   - ユーザー設定のマージ
   - 深いネストした設定の処理

2. **selector.lua**
   - UTF-8文字カウント（英数字、ひらがな、カタカナ、漢字、混在）
   - 5-7-5パターンによる行選択
   - エラーケース（空バッファ、行数不足）
   - カスタムパターンのサポート

3. **animation.lua**
   - Animationオブジェクトの初期化
   - フェーズ管理
   - FPS計算

4. **fire.lua と physics.lua**
   - 現在は統合テストで検証
   - 今後、個別のユニットテストを追加予定

## CI/CD

### GitHub Actions

プルリクエストとプッシュ時に自動的にテストを実行します。

- **テストジョブ**: Ubuntu/macOS × Neovim stable/nightly
- **Lintジョブ**: luacheckによる静的解析
- **フォーマットジョブ**: StyLuaによるコードスタイルチェック

### ローカルでのCI再現

```bash
# テスト
make test

# Lint
make lint

# フォーマットチェック（StyLuaが必要）
stylua --check lua/ tests/
```

## デバッグ

### テスト失敗時のデバッグ

1. 個別のテストファイルを実行
```bash
make test-file FILE=tests/selector_spec.lua
```

2. テスト内にデバッグ出力を追加
```lua
it('テスト', function()
  print(vim.inspect(value))  -- 値の詳細を出力
  assert.equals(expected, actual)
end)
```

3. Neovimを対話的に起動してテスト
```bash
nvim -u tests/minimal_init.lua
:lua require('plenary.test_harness').test_directory('tests/')
```

## 今後の拡張

### 追加予定のテスト

1. **統合テスト**
   - 実際のアニメーションフローのテスト
   - バッファ復元機能のテスト

2. **パフォーマンステスト**
   - 大きなファイルでの動作確認
   - アニメーションのFPS測定

3. **エッジケーステスト**
   - マルチバイト文字の境界条件
   - 空白のみの行
   - 非常に長い行

## ベストプラクティス

1. **テストの独立性**: 各テストは他のテストに依存しない
2. **クリーンアップ**: `before_each`/`after_each`で状態をリセット
3. **明確な期待値**: アサーションメッセージで何をテストしているか明示
4. **Fast Fail**: 失敗したらすぐに停止し、原因を特定しやすくする
5. **モックの最小化**: 実際のNeovim APIを使用し、本番環境に近いテストを行う
