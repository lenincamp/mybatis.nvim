-- Test helper: add plugin lua path
local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h")
package.path = plugin_root .. "/lua/?.lua;" .. plugin_root .. "/lua/?/init.lua;" .. package.path

local xml_context = require("mybatis.xml_context")

describe("mybatis.xml_context", function()
  local function set_buffer_lines(lines, filetype)
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].filetype = filetype or "xml"
    return buf
  end

  describe("is_xml_like_filetype", function()
    it("returns true for xml filetype", function()
      local buf = set_buffer_lines({}, "xml")
      assert.is_true(xml_context.is_xml_like_filetype())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("returns true for mybatis filetype", function()
      local buf = set_buffer_lines({}, "mybatis")
      assert.is_true(xml_context.is_xml_like_filetype())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("returns false for java filetype", function()
      local buf = set_buffer_lines({}, "java")
      assert.is_false(xml_context.is_xml_like_filetype())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  describe("ensure_xml_buffer", function()
    it("returns true for xml buffer", function()
      local buf = set_buffer_lines({}, "xml")
      assert.is_true(xml_context.ensure_xml_buffer())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("returns false and notifies for non-xml buffer", function()
      local notified
      vim.notify = function(msg) notified = msg end
      local buf = set_buffer_lines({}, "lua")
      assert.is_false(xml_context.ensure_xml_buffer())
      assert.truthy(notified and notified:find("mapper XML"))
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  describe("current_mapper_namespace", function()
    it("extracts namespace from mapper tag", function()
      local buf = set_buffer_lines({
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<!DOCTYPE mapper>',
        '<mapper namespace="com.example.UserMapper">',
        "  <select id='getUser'>",
        "  </select>",
        "</mapper>",
      }, "xml")

      assert.equals("com.example.UserMapper", xml_context.current_mapper_namespace())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("returns nil when no mapper tag", function()
      local buf = set_buffer_lines({
        '<?xml version="1.0"?>',
        "<root></root>",
      }, "xml")

      assert.is_nil(xml_context.current_mapper_namespace())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("handles single-quoted namespace", function()
      local buf = set_buffer_lines({
        "<mapper namespace='com.example.OrderMapper'>",
        "</mapper>",
      }, "xml")

      assert.equals("com.example.OrderMapper", xml_context.current_mapper_namespace())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  describe("current_mapper_statement_id", function()
    it("extracts id from statement near cursor", function()
      local buf = set_buffer_lines({
        '<mapper namespace="com.example.Mapper">',
        '  <select id="getUserById" parameterType="int">',
        "    SELECT * FROM users WHERE id = #{id}",
        "  </select>",
        "</mapper>",
      }, "xml")

      vim.api.nvim_win_set_cursor(0, { 3, 0 })
      assert.equals("getUserById", xml_context.current_mapper_statement_id())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("returns nil when not inside a statement", function()
      local buf = set_buffer_lines({
        '<mapper namespace="com.example.Mapper">',
        "</mapper>",
      }, "xml")

      vim.api.nvim_win_set_cursor(0, { 1, 0 })
      assert.is_nil(xml_context.current_mapper_statement_id())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  describe("current_mapper_parameter_type", function()
    it("extracts parameterType from statement", function()
      local buf = set_buffer_lines({
        '<mapper namespace="com.example.Mapper">',
        '  <insert id="createUser" parameterType="com.example.User">',
        "    INSERT INTO users ...",
        "  </insert>",
        "</mapper>",
      }, "xml")

      vim.api.nvim_win_set_cursor(0, { 3, 0 })
      assert.equals("com.example.User", xml_context.current_mapper_parameter_type())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  describe("attr_under_cursor", function()
    it("returns attr and value when cursor is on attribute", function()
      local buf = set_buffer_lines({
        '  <select id="getUser" parameterType="int">',
      }, "xml")

      -- cursor on 'id' attr value
      vim.api.nvim_win_set_cursor(0, { 1, 14 })
      local attr, value, on_value = xml_context.attr_under_cursor()
      assert.equals("id", attr)
      assert.equals("getUser", value)
      assert.is_true(on_value)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("returns nil when cursor is not on an attribute", function()
      local buf = set_buffer_lines({
        "  plain text here",
      }, "xml")

      vim.api.nvim_win_set_cursor(0, { 1, 5 })
      local attr, value, on_value = xml_context.attr_under_cursor()
      assert.is_nil(attr)
      assert.is_nil(value)
      assert.is_false(on_value)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  describe("java_type_under_cursor", function()
    it("returns type for parameterType attr", function()
      local buf = set_buffer_lines({
        '  <select id="get" parameterType="com.example.Request">',
      }, "xml")

      -- cursor on parameterType value
      vim.api.nvim_win_set_cursor(0, { 1, 38 })
      local result = xml_context.java_type_under_cursor()
      assert.equals("com.example.Request", result)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("returns nil for non-java-type attributes", function()
      local buf = set_buffer_lines({
        '  <select id="getUser">',
      }, "xml")

      vim.api.nvim_win_set_cursor(0, { 1, 14 })
      local result = xml_context.java_type_under_cursor()
      assert.is_nil(result)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)
end)
