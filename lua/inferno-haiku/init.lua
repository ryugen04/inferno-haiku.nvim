local config = require('inferno-haiku.config')
local selector = require('inferno-haiku.selector')
local animation = require('inferno-haiku.animation')
local fire = require('inferno-haiku.fire')
local physics = require('inferno-haiku.physics')

local M = {}

-- バッファの元の状態を保存
local saved_state = {}

-- setup関数
function M.setup(user_config)
  config.setup(user_config)
end

-- InfernoHaikuコマンドのメイン処理
function M.inferno_haiku()
  local bufnr = vim.api.nvim_get_current_buf()
  local conf = config.get()

  -- バッファの状態を保存
  saved_state[bufnr] = {
    lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false),
    modifiable = vim.bo[bufnr].modifiable,
  }

  -- 5-7-5の行を選択
  local result, err = selector.select_haiku_lines(bufnr, conf.pattern)
  if not result then
    vim.notify('InfernoHaiku: ' .. err, vim.log.levels.ERROR)
    return
  end

  -- バッファを編集可能にする
  vim.bo[bufnr].modifiable = true

  -- アニメーションが無効な場合はシンプルに処理
  if not conf.animation_enabled then
    M._simple_haiku(bufnr, result)
    return
  end

  -- アニメーションを実行
  M._animate_haiku(bufnr, result, conf)
end

-- シンプルな俳句表示（アニメーションなし）
function M._simple_haiku(bufnr, result)
  local new_lines = {}
  for _, line_info in ipairs(result.selected) do
    table.insert(new_lines, line_info.line)
  end

  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, new_lines)
  vim.notify('俳句を抽出しました', vim.log.levels.INFO)
end

-- アニメーション付き俳句表示
function M._animate_haiku(bufnr, result, conf)
  local anim = animation.Animation.new(conf)

  -- Phase 1: 発火
  if conf.fire.enabled then
    local ignition = fire.create_ignition_phase(bufnr, result.unselected, conf)
    anim:add_phase('ignition', conf.fire.phases.ignition, ignition)
  end

  -- Phase 2: 燃焼
  if conf.fire.enabled then
    local burning = fire.create_burning_phase(bufnr, result.unselected, conf)
    anim:add_phase('burning', conf.fire.phases.burning, burning)
  end

  -- Phase 3: 灰化
  if conf.fire.enabled then
    local ashing = fire.create_ashing_phase(bufnr, result.unselected, conf)
    anim:add_phase('ashing', conf.fire.phases.ashing, ashing)
  end

  -- Phase 4: 崩落
  local falling = physics.create_falling_phase(bufnr, result.unselected, result.selected, conf)
  anim:add_phase('falling', conf.fire.phases.falling, falling)

  -- アニメーションを開始
  anim:start(function()
    -- アニメーション完了後、俳句だけを中央に配置
    M._finalize_haiku(bufnr, result)
  end)
end

-- 俳句を最終的にきれいに配置
function M._finalize_haiku(bufnr, result)
  local lines = {}

  -- 上部に空行を追加（中央配置のため）
  local win_height = vim.api.nvim_win_get_height(0)
  local padding_top = math.floor((win_height - #result.selected) / 2)

  for _ = 1, padding_top do
    table.insert(lines, '')
  end

  -- 選択された行を追加
  for _, line_info in ipairs(result.selected) do
    table.insert(lines, line_info.line)
  end

  -- 下部に空行を追加
  for _ = 1, padding_top do
    table.insert(lines, '')
  end

  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)

  -- 俳句行をハイライト
  local ns_id = vim.api.nvim_create_namespace('inferno-haiku-final')
  local conf = config.get()
  for i = 1, #result.selected do
    local line_num = padding_top + i - 1
    vim.api.nvim_buf_add_highlight(bufnr, ns_id, conf.highlight_group, line_num, 0, -1)
  end

  vim.notify('俳句が完成しました', vim.log.levels.INFO)
end

-- InfernoRestoreコマンド: 元の状態に復元
function M.inferno_restore()
  local bufnr = vim.api.nvim_get_current_buf()

  if not saved_state[bufnr] then
    vim.notify('InfernoHaiku: 復元する状態がありません', vim.log.levels.WARN)
    return
  end

  -- 全てのnamespaceをクリア
  local namespaces = {
    'inferno-haiku-fire',
    'inferno-haiku-burning',
    'inferno-haiku-ashing',
    'inferno-haiku-falling',
    'inferno-haiku-final',
  }

  for _, ns_name in ipairs(namespaces) do
    local ns_id = vim.api.nvim_create_namespace(ns_name)
    vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
  end

  -- 元の内容を復元
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, saved_state[bufnr].lines)
  vim.bo[bufnr].modifiable = saved_state[bufnr].modifiable

  -- 保存された状態をクリア
  saved_state[bufnr] = nil

  vim.notify('バッファを復元しました', vim.log.levels.INFO)
end

return M
