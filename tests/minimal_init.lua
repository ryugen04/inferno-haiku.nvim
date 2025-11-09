-- テスト用の最小限のNeovim初期化設定
-- plenary.nvimとinferno-haiku.nvimをロードする

local plenary_dir = os.getenv('PLENARY_DIR') or '/tmp/plenary.nvim'
local plugin_dir = vim.fn.fnamemodify(vim.fn.expand('<sfile>'), ':p:h:h')

vim.opt.rtp:append(plenary_dir)
vim.opt.rtp:append(plugin_dir)

-- プラグインをロード
vim.cmd('runtime plugin/inferno-haiku.vim')

-- Luaモジュールのキャッシュをクリア（テスト間の影響を避ける）
package.loaded['inferno-haiku'] = nil
package.loaded['inferno-haiku.config'] = nil
package.loaded['inferno-haiku.selector'] = nil
package.loaded['inferno-haiku.animation'] = nil
package.loaded['inferno-haiku.fire'] = nil
package.loaded['inferno-haiku.physics'] = nil
