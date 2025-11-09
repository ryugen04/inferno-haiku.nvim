-- config.luaのテスト
local config = require('inferno-haiku.config')

describe('config', function()
  before_each(function()
    -- 各テストの前に設定をリセット
    package.loaded['inferno-haiku.config'] = nil
    config = require('inferno-haiku.config')
  end)

  describe('defaults', function()
    it('デフォルト設定が正しく定義されている', function()
      assert.is_not_nil(config.defaults)
      assert.equals(50, config.defaults.fps)
      assert.is_table(config.defaults.pattern)
      assert.equals(3, #config.defaults.pattern)
      assert.equals(5, config.defaults.pattern[1])
      assert.equals(7, config.defaults.pattern[2])
      assert.equals(5, config.defaults.pattern[3])
    end)

    it('fire設定が正しく定義されている', function()
      assert.is_true(config.defaults.fire.enabled)
      assert.is_table(config.defaults.fire.colors)
      assert.is_table(config.defaults.fire.phases)
      assert.equals(300, config.defaults.fire.phases.ignition)
      assert.equals(500, config.defaults.fire.phases.burning)
      assert.equals(400, config.defaults.fire.phases.ashing)
      assert.equals(1000, config.defaults.fire.phases.falling)
    end)

    it('ash設定が正しく定義されている', function()
      assert.equals('░', config.defaults.ash.char)
      assert.equals('#808080', config.defaults.ash.color)
    end)
  end)

  describe('setup', function()
    it('ユーザー設定がマージされる', function()
      local user_config = {
        fps = 60,
        pattern = { 3, 5, 3 },
      }

      config.setup(user_config)
      local opts = config.get()

      assert.equals(60, opts.fps)
      assert.equals(3, opts.pattern[1])
      assert.equals(5, opts.pattern[2])
      assert.equals(3, opts.pattern[3])
      -- デフォルト値は保持される
      assert.is_true(opts.animation_enabled)
    end)

    it('深いネストした設定もマージされる', function()
      local user_config = {
        fire = {
          phases = {
            ignition = 500,
          },
        },
      }

      config.setup(user_config)
      local opts = config.get()

      assert.equals(500, opts.fire.phases.ignition)
      -- 他のフェーズはデフォルト値を保持
      assert.equals(500, opts.fire.phases.burning)
      assert.equals(400, opts.fire.phases.ashing)
    end)

    it('空の設定でも動作する', function()
      config.setup({})
      local opts = config.get()
      assert.is_not_nil(opts)
      assert.equals(50, opts.fps)
    end)

    it('nil設定でも動作する', function()
      config.setup(nil)
      local opts = config.get()
      assert.is_not_nil(opts)
      assert.equals(50, opts.fps)
    end)
  end)

  describe('get', function()
    it('現在の設定を返す', function()
      local opts = config.get()
      assert.is_not_nil(opts)
      assert.is_table(opts)
    end)

    it('setup前はデフォルト設定を返す', function()
      local opts = config.get()
      assert.equals(50, opts.fps)
      assert.equals(5, opts.pattern[1])
    end)

    it('setup後はマージされた設定を返す', function()
      config.setup({ fps = 100 })
      local opts = config.get()
      assert.equals(100, opts.fps)
    end)
  end)
end)
