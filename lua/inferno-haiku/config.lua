local M = {}

-- デフォルト設定
M.defaults = {
  -- アニメーション速度（FPS）
  fps = 50,

  -- 対象パターン（5-7-5）
  pattern = { 5, 7, 5 },

  -- アニメーション有効/無効
  animation_enabled = true,

  -- 燃焼エフェクト設定
  fire = {
    enabled = true,
    duration = 300, -- ms
    colors = { '#FFFF00', '#FFA500', '#FF4500', '#8B0000' }, -- 黄→橙→赤→暗赤
    phases = {
      ignition = 300, -- 発火フェーズ (ms)
      burning = 500, -- 燃焼フェーズ (ms)
      ashing = 400, -- 灰化フェーズ (ms)
      falling = 1000, -- 崩落フェーズ (ms)
    },
  },

  -- 灰化設定
  ash = {
    char = '░', -- 灰を表す文字
    color = '#808080', -- 灰色
  },

  -- 重力加速度
  gravity = 0.5,

  -- 選択された行のハイライト
  highlight_group = 'Visual',
}

-- 現在の設定
M.options = vim.deepcopy(M.defaults)

-- 設定のセットアップ
function M.setup(user_config)
  M.options = vim.tbl_deep_extend('force', M.defaults, user_config or {})
  return M.options
end

-- 設定の取得
function M.get()
  return M.options
end

return M
