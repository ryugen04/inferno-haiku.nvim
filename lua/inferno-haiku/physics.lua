local M = {}

-- パーティクル（落下する灰）の構造
local Particle = {}
Particle.__index = Particle

function Particle.new(char, row, col)
  local self = setmetatable({}, Particle)
  self.char = char
  self.row = row
  self.col = col
  self.velocity = 0
  self.settled = false
  return self
end

function Particle:update(gravity, ground_level, settled_positions)
  if self.settled then
    return
  end

  -- 重力を適用
  self.velocity = self.velocity + gravity
  self.row = self.row + self.velocity

  -- 地面または他のパーティクルに到達したか確認
  local key = string.format('%d,%d', math.floor(self.row), self.col)
  if self.row >= ground_level or settled_positions[key] then
    self.row = math.floor(self.row)
    self.settled = true
    settled_positions[key] = true
  end
end

-- 崩落フェーズ: 灰が重力に従って落下
function M.create_falling_phase(bufnr, unselected_lines, selected_lines, config)
  local particles = {}
  local ash_char = config.ash.char
  local gravity = config.gravity
  local settled_positions = {}

  -- 選択された行の位置を記録（これらは動かない）
  local protected_rows = {}
  for _, line_info in ipairs(selected_lines) do
    protected_rows[line_info.index] = true
  end

  -- パーティクルを初期化
  for _, line_idx in ipairs(unselected_lines) do
    if not protected_rows[line_idx] then
      local line = vim.api.nvim_buf_get_lines(bufnr, line_idx - 1, line_idx, false)[1]
      if line then
        for col = 1, #line do
          local char = line:sub(col, col)
          if char ~= ' ' then
            table.insert(particles, Particle.new(ash_char, line_idx - 1, col - 1))
          end
        end
      end
    end
  end

  local total_lines = vim.api.nvim_buf_line_count(bufnr)
  local ground_level = total_lines - 1

  return function(frame, total_frames)
    -- パーティクルを更新
    for _, particle in ipairs(particles) do
      particle:update(gravity, ground_level, settled_positions)
    end

    -- バッファをクリア（保護された行以外）
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    for i, line in ipairs(lines) do
      if not protected_rows[i] then
        lines[i] = string.rep(' ', #line)
      end
    end

    -- パーティクルを描画
    for _, particle in ipairs(particles) do
      local row = math.floor(particle.row)
      if row >= 0 and row < #lines then
        local line = lines[row + 1]
        local col = particle.col
        if col >= 0 and col < #line then
          -- 文字を配置
          local before = line:sub(1, col)
          local after = line:sub(col + 2)
          lines[row + 1] = before .. particle.char .. after
        end
      end
    end

    vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)

    -- 灰のハイライトを適用
    local ns_id = vim.api.nvim_create_namespace('inferno-haiku-falling')
    vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
    for i = 1, #lines do
      if not protected_rows[i] then
        vim.api.nvim_buf_add_highlight(bufnr, ns_id, 'InfernoHaikuAsh', i - 1, 0, -1)
      end
    end
  end
end

M.Particle = Particle

return M
