local M = {}

-- ハイライトグループを作成
local function create_highlight_groups(colors)
  for i, color in ipairs(colors) do
    local hl_name = 'InfernoHaikuFire' .. i
    vim.api.nvim_set_hl(0, hl_name, { fg = color })
  end
  vim.api.nvim_set_hl(0, 'InfernoHaikuAsh', { fg = '#808080' })
end

-- 発火フェーズ: ランダムな位置に🔥絵文字を表示
function M.create_ignition_phase(bufnr, unselected_lines, config)
  local ns_id = vim.api.nvim_create_namespace('inferno-haiku-fire')
  local fire_positions = {}

  return function(frame, total_frames)
    -- 進行度（0.0 ~ 1.0）
    local progress = frame / total_frames

    -- いくつかの炎を配置
    local num_fires = math.floor(#unselected_lines * progress * 0.3)

    for i = 1, num_fires do
      if not fire_positions[i] then
        -- ランダムな行と列を選択
        local line_idx = unselected_lines[math.random(#unselected_lines)]
        local line = vim.api.nvim_buf_get_lines(bufnr, line_idx - 1, line_idx, false)[1]
        if line and #line > 0 then
          local col = math.random(0, #line - 1)
          fire_positions[i] = { line = line_idx - 1, col = col }
        end
      end
    end

    -- 炎を表示（仮想テキストとして）
    vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
    for _, pos in ipairs(fire_positions) do
      if math.random() > 0.3 then -- ちらつき効果
        vim.api.nvim_buf_set_extmark(bufnr, ns_id, pos.line, pos.col, {
          virt_text = { { '🔥', 'WarningMsg' } },
          virt_text_pos = 'overlay',
        })
      end
    end
  end
end

-- 燃焼フェーズ: 文字の色を段階的に変化
function M.create_burning_phase(bufnr, unselected_lines, config)
  local ns_id = vim.api.nvim_create_namespace('inferno-haiku-burning')
  local colors = config.fire.colors
  create_highlight_groups(colors)

  return function(frame, total_frames)
    local progress = frame / total_frames
    local color_index = math.min(math.floor(progress * #colors) + 1, #colors)
    local hl_group = 'InfernoHaikuFire' .. color_index

    vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)

    for _, line_idx in ipairs(unselected_lines) do
      local line = vim.api.nvim_buf_get_lines(bufnr, line_idx - 1, line_idx, false)[1]
      if line and #line > 0 then
        -- ちらつき効果: ランダムに文字を強調
        if math.random() > 0.3 then
          vim.api.nvim_buf_add_highlight(bufnr, ns_id, hl_group, line_idx - 1, 0, -1)
        end
      end
    end
  end
end

-- 灰化フェーズ: 文字を灰の記号に置き換え
function M.create_ashing_phase(bufnr, unselected_lines, config)
  local ns_id = vim.api.nvim_create_namespace('inferno-haiku-ashing')
  local ash_char = config.ash.char

  return function(frame, total_frames)
    local progress = frame / total_frames

    for _, line_idx in ipairs(unselected_lines) do
      local line = vim.api.nvim_buf_get_lines(bufnr, line_idx - 1, line_idx, false)[1]
      if line and #line > 0 then
        -- 徐々に文字を灰に置き換え
        local ash_count = math.floor(#line * progress)
        local new_line = string.rep(ash_char, ash_count) .. string.sub(line, ash_count + 1)

        vim.api.nvim_buf_set_lines(bufnr, line_idx - 1, line_idx, false, { new_line })
        vim.api.nvim_buf_add_highlight(bufnr, ns_id, 'InfernoHaikuAsh', line_idx - 1, 0, ash_count)
      end
    end
  end
end

return M
