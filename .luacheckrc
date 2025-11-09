-- luacheckの設定ファイル
std = 'lua51'

globals = {
  'vim',
}

read_globals = {
  'vim',
}

-- 無視するディレクトリ
exclude_files = {
  '.git/',
  'examples/',
}

-- 未使用の引数を無視
ignore = {
  '212', -- 未使用の引数
}

-- 各ファイルの最大行長
max_line_length = 120

-- コードの複雑さ
max_cyclomatic_complexity = 10
