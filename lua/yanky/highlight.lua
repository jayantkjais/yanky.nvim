local highlight = {}

-- Use the non-deprecated `vim.hl` if available.
vim.hl = vim.hl or vim.highlight

local function hl_op(opts)
  if vim.hl.hl_op then
    return vim.hl.hl_op(opts)
  end

  return vim.hl.on_yank(opts)
end

function highlight.setup()
  highlight.config = require("yanky.config").options.highlight
  if highlight.config.on_put then
    highlight.hl_put = vim.api.nvim_create_namespace("yanky.put")
    highlight.timer = vim.loop.new_timer()

    vim.api.nvim_set_hl(0, "YankyPut", { link = "Search", default = true })
  end

  if highlight.config.on_yank then
    vim.api.nvim_create_autocmd("TextYankPost", {
      pattern = "*",
      callback = function(_)
        pcall(hl_op, { higroup = "YankyYanked", timeout = highlight.config.timer })
      end,
    })

    vim.api.nvim_set_hl(0, "YankyYanked", { link = "Search", default = true })
  end
end

local function get_region()
  local start = vim.api.nvim_buf_get_mark(0, "[")
  local finish = vim.api.nvim_buf_get_mark(0, "]")

  return {
    start_row = start[1] - 1,
    start_col = start[2],
    end_row = finish[1] - 1,
    end_col = finish[2],
  }
end

local clear_put

function highlight.highlight_put(state)
  if not highlight.config.on_put then
    return
  end

  highlight.timer:stop()
  if clear_put then
    clear_put()
  end

  local buf = vim.api.nvim_get_current_buf()
  local region = get_region()

  vim.hl.range(
    buf,
    highlight.hl_put,
    "YankyPut",
    { region.start_row, region.start_col },
    { region.end_row, region.end_col },
    { regtype = vim.fn.getregtype(state.register), inclusive = true }
  )

  local function clear()
    -- A previous timer may already be scheduled when another put starts.
    if clear_put ~= clear then
      return
    end
    clear_put = nil
    if vim.api.nvim_buf_is_loaded(buf) then
      vim.api.nvim_buf_clear_namespace(buf, highlight.hl_put, 0, -1)
    end
  end

  clear_put = clear
  highlight.timer:start(highlight.config.timer, 0, vim.schedule_wrap(clear))
end

return highlight
