local highlight = require("yanky.highlight")

local function has_highlight(buf)
  return #vim.api.nvim_buf_get_extmarks(buf, highlight.hl_put, 0, -1, {}) > 0
end

local function put()
  vim.fn.setreg("a", "text", "v")
  vim.cmd('normal! "ap')
  highlight.highlight_put({ register = "a" })
end

describe("Put highlighting", function()
  before_each(function()
    require("yanky.config").setup({ highlight = { timer = 30 } })
    highlight.setup()
    vim.api.nvim_set_current_buf(vim.api.nvim_create_buf(false, true))
  end)

  it("clears the original buffer after switching buffers", function()
    local first = vim.api.nvim_get_current_buf()
    put()
    assert.is_true(has_highlight(first))
    vim.api.nvim_set_current_buf(vim.api.nvim_create_buf(false, true))

    assert.is_true(vim.wait(500, function()
      return not has_highlight(first)
    end))
  end)

  it("clears the previous put when another buffer receives a put", function()
    local first = vim.api.nvim_get_current_buf()
    put()
    local second = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_set_current_buf(second)
    put()

    assert.is_false(has_highlight(first))
    assert.is_true(has_highlight(second))
    assert.is_true(vim.wait(500, function()
      return not has_highlight(second)
    end))
  end)
end)
