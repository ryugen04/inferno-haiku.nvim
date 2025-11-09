local M = {}

-- UTF-8文字数をカウント（日本語対応）
local function count_chars(line)
  local count = 0
  -- UTF-8文字をマッチ（1-4バイト文字に対応）
  for _ in line:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
    count = count + 1
  end
  return count
end

-- 指定された文字数に最も近い行を見つける
local function find_closest_line(lines, target_count, excluded_indices)
  local best_index = nil
  local best_diff = math.huge

  for i, line in ipairs(lines) do
    -- 除外された行はスキップ
    if not excluded_indices[i] then
      local char_count = count_chars(line)
      local diff = math.abs(char_count - target_count)

      if diff < best_diff then
        best_diff = diff
        best_index = i
      end
    end
  end

  return best_index
end

-- 5-7-5パターンに従って行を選択
function M.select_haiku_lines(bufnr, pattern)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  pattern = pattern or { 5, 7, 5 }

  -- バッファの全行を取得
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local total_lines = #lines

  if total_lines == 0 then
    return nil, '空のバッファです'
  end

  if total_lines < #pattern then
    return nil, string.format('最低%d行必要です', #pattern)
  end

  local selected = {}
  local excluded = {}

  -- パターンに従って行を選択
  for i, target_count in ipairs(pattern) do
    local line_index = find_closest_line(lines, target_count, excluded)

    if not line_index then
      return nil, string.format('%d文字の行が見つかりません', target_count)
    end

    table.insert(selected, {
      index = line_index,
      line = lines[line_index],
      char_count = count_chars(lines[line_index]),
      target = target_count,
    })

    -- 選択された行を除外リストに追加
    excluded[line_index] = true
  end

  -- 選択されなかった行のインデックスを収集
  local unselected = {}
  for i = 1, total_lines do
    if not excluded[i] then
      table.insert(unselected, i)
    end
  end

  return {
    selected = selected,
    unselected = unselected,
    total_lines = total_lines,
  }
end

-- 文字数カウント関数をエクスポート（テスト用）
M.count_chars = count_chars

return M
