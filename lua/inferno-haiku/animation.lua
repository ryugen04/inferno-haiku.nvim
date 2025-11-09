local M = {}

-- アニメーションコントローラ
local Animation = {}
Animation.__index = Animation

function Animation.new(config)
  local self = setmetatable({}, Animation)
  self.config = config
  self.fps = config.fps or 50
  self.frame_duration = 1000 / self.fps -- ms
  self.is_running = false
  self.timer = nil
  self.current_frame = 0
  self.phases = {}
  return self
end

-- フェーズを追加
function Animation:add_phase(name, duration, update_fn)
  table.insert(self.phases, {
    name = name,
    duration = duration,
    frames = math.ceil(duration / self.frame_duration),
    update = update_fn,
  })
end

-- アニメーションを開始
function Animation:start(on_complete)
  if self.is_running then
    return
  end

  self.is_running = true
  self.current_frame = 0
  self.current_phase_index = 1
  self.phase_frame = 0

  self.timer = vim.loop.new_timer()
  self.timer:start(
    0,
    self.frame_duration,
    vim.schedule_wrap(function()
      if not self.is_running then
        return
      end

      local phase = self.phases[self.current_phase_index]
      if not phase then
        self:stop()
        if on_complete then
          on_complete()
        end
        return
      end

      -- フェーズのアップデート関数を呼び出し
      phase.update(self.phase_frame, phase.frames)

      self.phase_frame = self.phase_frame + 1
      self.current_frame = self.current_frame + 1

      -- 次のフェーズへ移行
      if self.phase_frame >= phase.frames then
        self.current_phase_index = self.current_phase_index + 1
        self.phase_frame = 0
      end
    end)
  )
end

-- アニメーションを停止
function Animation:stop()
  self.is_running = false
  if self.timer then
    self.timer:stop()
    self.timer:close()
    self.timer = nil
  end
end

M.Animation = Animation

return M
