-- animation.luaのテスト
local animation = require('inferno-haiku.animation')
local config = require('inferno-haiku.config')

describe('animation', function()
  describe('Animation', function()
    it('Animationオブジェクトを作成できる', function()
      local conf = config.get()
      local anim = animation.Animation.new(conf)

      assert.is_not_nil(anim)
      assert.equals(50, anim.fps)
      assert.equals(20, anim.frame_duration) -- 1000 / 50
      assert.is_false(anim.is_running)
    end)

    it('カスタムFPSで初期化できる', function()
      local conf = { fps = 30 }
      local anim = animation.Animation.new(conf)

      assert.equals(30, anim.fps)
      assert.equals(1000 / 30, anim.frame_duration)
    end)

    it('フェーズを追加できる', function()
      local conf = config.get()
      local anim = animation.Animation.new(conf)
      local called = false

      local update_fn = function(frame, total_frames)
        called = true
      end

      anim:add_phase('test', 100, update_fn)

      assert.equals(1, #anim.phases)
      assert.equals('test', anim.phases[1].name)
      assert.equals(100, anim.phases[1].duration)
      -- 100ms / 20ms/frame = 5 frames
      assert.equals(5, anim.phases[1].frames)
    end)

    it('複数のフェーズを追加できる', function()
      local conf = config.get()
      local anim = animation.Animation.new(conf)

      anim:add_phase('phase1', 100, function() end)
      anim:add_phase('phase2', 200, function() end)
      anim:add_phase('phase3', 150, function() end)

      assert.equals(3, #anim.phases)
      assert.equals('phase1', anim.phases[1].name)
      assert.equals('phase2', anim.phases[2].name)
      assert.equals('phase3', anim.phases[3].name)
    end)
  end)
end)
