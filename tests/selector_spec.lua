-- selector.luaのテスト
local selector = require('inferno-haiku.selector')

describe('selector', function()
  describe('count_chars', function()
    it('英数字を正しくカウントする', function()
      assert.equals(5, selector.count_chars('hello'))
      assert.equals(5, selector.count_chars('12345'))
      assert.equals(11, selector.count_chars('hello world'))
    end)

    it('ひらがなを正しくカウントする', function()
      assert.equals(5, selector.count_chars('あいうえお'))
      assert.equals(7, selector.count_chars('あいうえおかき'))
      assert.equals(3, selector.count_chars('ひらがな'))
    end)

    it('カタカナを正しくカウントする', function()
      assert.equals(5, selector.count_chars('アイウエオ'))
      assert.equals(4, selector.count_chars('カタカナ'))
    end)

    it('漢字を正しくカウントする', function()
      assert.equals(3, selector.count_chars('古池や'))
      assert.equals(5, selector.count_chars('蛙飛び込む'))
      assert.equals(3, selector.count_chars('水の音'))
    end)

    it('混在文字列を正しくカウントする', function()
      assert.equals(7, selector.count_chars('あいう123'))
      assert.equals(10, selector.count_chars('Hello世界です'))
    end)

    it('空文字列は0を返す', function()
      assert.equals(0, selector.count_chars(''))
    end)

    it('空白文字もカウントする', function()
      assert.equals(3, selector.count_chars('a b'))
      assert.equals(1, selector.count_chars(' '))
    end)
  end)

  describe('select_haiku_lines', function()
    before_each(function()
      -- テスト用のバッファを作成
      vim.cmd('enew')
    end)

    after_each(function()
      -- テスト後にバッファを削除
      vim.cmd('bwipeout!')
    end)

    it('5-7-5パターンに従って行を選択する', function()
      local lines = {
        'あいうえお',      -- 5文字
        'かきくけこさしす',  -- 9文字
        'たちつてとなには',  -- 8文字
        'まみむめもやゆよ',  -- 9文字
        'らりるれろ',      -- 5文字
        'わをん',          -- 3文字
        'abcdefg',        -- 7文字
      }

      vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
      local result = selector.select_haiku_lines(0, { 5, 7, 5 })

      assert.is_not_nil(result)
      assert.equals(3, #result.selected)

      -- 5文字に最も近い行が選ばれているか
      assert.equals(5, result.selected[1].char_count)
      -- 7文字に最も近い行が選ばれているか
      assert.equals(7, result.selected[2].char_count)
      -- もう一つの5文字行が選ばれているか
      assert.equals(5, result.selected[3].char_count)
    end)

    it('空のバッファではエラーを返す', function()
      local result, err = selector.select_haiku_lines(0, { 5, 7, 5 })
      assert.is_nil(result)
      assert.is_not_nil(err)
      assert.matches('空のバッファ', err)
    end)

    it('行数が不足している場合はエラーを返す', function()
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'line1', 'line2' })
      local result, err = selector.select_haiku_lines(0, { 5, 7, 5 })
      assert.is_nil(result)
      assert.is_not_nil(err)
      assert.matches('最低3行必要', err)
    end)

    it('カスタムパターンで動作する', function()
      local lines = {
        'abc',
        'abcdefghij',
        'abcde',
      }

      vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
      local result = selector.select_haiku_lines(0, { 3, 10, 5 })

      assert.is_not_nil(result)
      assert.equals(3, #result.selected)
      assert.equals(3, result.selected[1].char_count)
      assert.equals(10, result.selected[2].char_count)
      assert.equals(5, result.selected[3].char_count)
    end)

    it('選択された行は重複しない', function()
      local lines = {
        'あいうえお',  -- 5文字
        'かきくけこ',  -- 5文字
        'さしすせそ',  -- 5文字
        'abc',
      }

      vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
      local result = selector.select_haiku_lines(0, { 5, 5, 5 })

      assert.is_not_nil(result)
      assert.equals(3, #result.selected)

      -- すべて異なる行インデックスを持つか確認
      local indices = {}
      for _, line_info in ipairs(result.selected) do
        assert.is_nil(indices[line_info.index], '重複した行が選択されています')
        indices[line_info.index] = true
      end
    end)
  end)
end)
