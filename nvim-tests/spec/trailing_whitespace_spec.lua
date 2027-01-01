local fs = require('helpers.fs')

describe('trailing whitespace on save', function()
  local untouched = '# existing space '

  local function edit_and_save(line)
    vim.api.nvim_buf_set_lines(0, 1, 2, false, { line .. ' ' })
    vim.cmd('silent write')
    assert.are.same({ untouched, line }, vim.fn.readfile('.bashrc'))
  end

  it('strips only edited lines across repeated :edit! reloads', function()
    fs.with_temp_project({ ['.bashrc'] = { untouched, '# original' } }, function()
      vim.cmd('edit .bashrc')
      edit_and_save('# first edit')
      vim.cmd('edit!')
      edit_and_save('# after reload')
      vim.cmd('edit!')
      edit_and_save('# after second reload')
    end)
  end)

  it('keeps stripping after checktime reloads an external change', function()
    fs.with_temp_project({ ['.bashrc'] = { untouched, '# original' } }, function()
      vim.cmd('edit .bashrc')
      fs.write_file('.bashrc', { untouched, '# changed externally' })
      vim.cmd('checktime')
      assert.equals('# changed externally', vim.fn.getline(2))
      edit_and_save('# after autoread')
    end)
  end)

  it('preserves Markdown hard line breaks after a reload', function()
    fs.with_temp_project({ ['notes.md'] = { 'original' } }, function()
      vim.cmd('edit notes.md')
      vim.cmd('edit!')
      vim.api.nvim_buf_set_lines(0, 0, 1, false, { 'hard break  ' })
      vim.cmd('silent write')
      assert.equals('hard break  ', vim.fn.readfile('notes.md')[1])
    end)
  end)
end)

describe('trailing whitespace listener in list buffers', function()
  after_each(function()
    vim.cmd('lclose')
    vim.cmd('cclose')
  end)

  for _, list in ipairs({
    { name = 'location list', prefix = 'l' },
    { name = 'quickfix list', prefix = 'c' },
  }) do
    it('allows refreshing an open ' .. list.name, function()
      local source = vim.api.nvim_get_current_win()
      vim.cmd(list.prefix .. "getexpr 'example.hs:1: first'")
      vim.cmd(list.prefix .. 'open')
      local buf = vim.api.nvim_get_current_buf()
      vim.api.nvim_set_current_win(source)

      -- Filling the list fires BufReadPost while its change listener is still attached.
      vim.cmd(list.prefix .. "getexpr 'example.hs:2: updated'")
      assert.matches('updated', vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1])
    end)
  end
end)
