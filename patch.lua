local modal_path = "/www/docroot/modals/mmpbx-global-modal.lp"
local providers_path = "/root/voip-providers"
local backup_path = "/root/mmpbx-global-modal.lp.before-voip-providers"
local legacy_backup = modal_path .. ".before-voip-providers"

local snippet = [=[
-- voip-provider-dropdown-start
local voip_providers = {}

local function voip_html_escape(value)
  return (value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function voip_js_escape(value)
  return (value:gsub("\\", "\\\\"):gsub('"', '\\"'))
end

local function voip_slug(name, list)
  local id = name:lower():gsub("[^a-z0-9]", "")
  if id == "" then
    id = "provider"
  end
  local base, n, candidate = id, 2, id
  local function used(candidate_id)
    for _, provider in ipairs(list) do
      if provider.id == candidate_id then
        return true
      end
    end
    return false
  end
  while used(candidate) do
    candidate = base .. tostring(n)
    n = n + 1
  end
  return candidate
end

local function load_voip_providers()
  local list = {}
  local file = io.open("/root/voip-providers", "r")
  if not file then
    return list
  end
  local current = {}
  local function push()
    if current.name and current.name ~= "" and current.registrar and current.registrar ~= "" then
      list[#list + 1] = {
        id = voip_slug(current.name, list),
        name = current.name,
        registrar = current.registrar,
      }
    end
    current = {}
  end
  for line in file:lines() do
    if line:match("^%s*#") then
      -- A comment is not a provider.
      push()
    else
      local key, value = line:match("^%s*([%w_]+)%s*:%s*(.-)%s*$")
      if key == "name" then
        if current.name or current.registrar then
          push()
        end
        current.name = value
      elseif key == "registrar" then
        current.registrar = value
      end
    end
  end
  push()
  file:close()
  return list
end

voip_providers = load_voip_providers()

local function current_sip_value(option)
  local got = proxy.get("uci.mmpbxrvsipnet.network.@sip_net." .. option)
  if got and got[1] and got[1].value then
    return untaint(got[1].value)
  end
  return ""
end

local function current_registrar()
  return current_sip_value("primary_registrar")
end

local function current_provider_id(reg)
  for _, provider in ipairs(voip_providers) do
    if reg == provider.registrar then
      return provider.id
    end
  end
  return ""
end

local function plain(value)
  if type(value) == "table" then
    value = value[#value]
  end
  if type(value) == "string" then
    return value
  end
  if value == nil then
    return ""
  end
  local ok, cleaned = pcall(untaint, value)
  if ok and type(cleaned) == "string" then
    return cleaned
  end
  return ""
end

local function apply_voip_provider()
  if ngx.req.get_method() ~= "POST" then
    return
  end
  ngx.req.read_body()
  local args = ngx.req.get_post_args()
  if not args or plain(args.action) ~= "SAVE" then
    return
  end
  local chosen = plain(args.voip_provider)
  if chosen == "" then
    if current_sip_value("user_friendly_name") == "" and current_registrar() == "" then
      return
    end
    proxy.set("uci.mmpbxrvsipnet.network.@sip_net.user_friendly_name", "")
    proxy.set("uci.mmpbxrvsipnet.network.@sip_net.primary_registrar", "")
    proxy.apply()
    return
  end
  local provider
  for _, item in ipairs(voip_providers) do
    if chosen == item.id then
      provider = item
      break
    end
  end
  if not provider or current_registrar() == provider.registrar then
    return
  end
  proxy.set("uci.mmpbxrvsipnet.network.@sip_net.user_friendly_name", provider.name)
  proxy.set("uci.mmpbxrvsipnet.network.@sip_net.primary_registrar", provider.registrar)
  proxy.set("uci.wansensing.global.voiceonfailover", "1")
  local ok = proxy.apply()
  if ok then
    content["voiceonfailover"] = "1"
  end
end

apply_voip_provider()

local function voip_provider_html(selected)
  local options = {}
  local scripts = {}
  local widest = 6
  options[#options + 1] = '<option value=""'
  if selected == "" then
    options[#options + 1] = " selected"
  end
  options[#options + 1] = ">" .. T"Custom" .. "</option>"
  for _, provider in ipairs(voip_providers) do
    if #provider.name > widest then
      widest = #provider.name
    end
    options[#options + 1] = '<option value="' .. provider.id .. '"'
    if selected == provider.id then
      options[#options + 1] = " selected"
    end
    options[#options + 1] = ">" .. voip_html_escape(provider.name) .. "</option>"
    scripts[#scripts + 1] = '"' .. voip_js_escape(provider.id) .. '":["' .. voip_js_escape(provider.name) .. '","' .. voip_js_escape(provider.registrar) .. '"]'
  end
  local width = widest + 6
  return '<div class="control-group"><label class="control-label">' .. T"VoIP Provider" .. ':</label><div class="controls"><select name="voip_provider" style="width:' .. width .. 'ch">' .. table.concat(options) .. '</select></div></div><script>(function(){var providers={' .. table.concat(scripts, ",") .. '};$(document).on("change","select[name=voip_provider]",function(){var row=$("#sipnet tbody tr").first();if(!row.length||row.hasClass("line-edit"))return;var cells=row.children("td");var choice=providers[$(this).val()];if(!choice){cells.eq(0).text("");cells.eq(1).text("");return;}cells.eq(0).text(choice[0]);cells.eq(1).text(choice[1]);});})();</script>'
end
-- voip-provider-dropdown-end
]=]

local function read_file(path)
  local file = assert(io.open(path, "rb"))
  local text = file:read("*a")
  file:close()
  if text:sub(-1) == "\n" then
    text = text:sub(1, -2)
  end
  return text
end

local function split_lines(text)
  local lines = {}
  local pos = 1
  while pos <= #text do
    local found = text:find("\n", pos, true)
    if not found then
      lines[#lines + 1] = text:sub(pos)
      break
    end
    lines[#lines + 1] = text:sub(pos, found - 1)
    pos = found + 1
  end
  return lines
end

local function drop_existing(lines)
  local kept = {}
  local skipping = false
  for _, line in ipairs(lines) do
    if not skipping and (line == "-- voip-provider-dropdown" or line == "-- voip-provider-dropdown-start") then
      skipping = true
    elseif skipping then
      if line == "-- voip-provider-dropdown-end" then
        skipping = false
      elseif line == 'local split = require("split").split' then
        skipping = false
        kept[#kept + 1] = line
      end
    elseif line:find("voip_provider_html", 1, true) or line:find("select[name=voip_provider]", 1, true) then
    else
      kept[#kept + 1] = line
    end
  end
  if skipping then
    error("The Telephony page has a broken VoIP provider block.")
  end
  return kept
end

local function insert_snippet(lines)
  local snippet_lines = split_lines(snippet:gsub("\n$", ""))
  local out = {}
  local inserted = false
  local anchor = "local content = post_helper.handleQuery(mapParams,mapValid)"
  for _, line in ipairs(lines) do
    out[#out + 1] = line
    if line == anchor then
      for _, snippet_line in ipairs(snippet_lines) do
        out[#out + 1] = snippet_line
      end
      inserted = true
    end
  end
  if not inserted then
    error("Could not find the Telephony page insert point.")
  end
  return out
end

local function insert_dropdown(lines)
  local call = "  html[#html+1] = voip_provider_html(current_provider_id(current_registrar()))"
  local out = {}
  local inserted = false
  for _, line in ipairs(lines) do
    if not inserted and line:find("ui_helper.createTable(sipnet_columns", 1, true) then
      out[#out + 1] = call
      inserted = true
    end
    out[#out + 1] = line
  end
  if not inserted then
    error("Could not find the SIP Network table.")
  end
  return out
end

local function count_providers()
  local file = io.open(providers_path, "r")
  if not file then
    return 0
  end
  local count = 0
  local current = {}
  local function push()
    if current.name and current.name ~= "" and current.registrar and current.registrar ~= "" then
      count = count + 1
    end
    current = {}
  end
  for line in file:lines() do
    if line:match("^%s*$") then
      push()
    else
      local key, value = line:match("^%s*([%w_]+)%s*:%s*(.-)%s*$")
      if key == "name" then
        if current.name or current.registrar then
          push()
        end
        current.name = value
      elseif key == "registrar" then
        current.registrar = value
      end
    end
  end
  push()
  file:close()
  return count
end

local function retire_legacy_backup()
  local legacy = io.open(legacy_backup, "rb")
  if not legacy then
    return
  end
  local body = legacy:read("*a")
  legacy:close()
  local kept = io.open(backup_path, "rb")
  if kept then
    kept:close()
  else
    local copy = assert(io.open(backup_path, "wb"))
    copy:write(body)
    copy:close()
  end
  os.remove(legacy_backup)
end

retire_legacy_backup()

local original = read_file(modal_path)
local lines = insert_dropdown(insert_snippet(drop_existing(split_lines(original))))
local updated = table.concat(lines, "\n") .. "\n"
local syntax, err = loadstring(updated)
if not syntax then
  error("The Telephony page did not compile: " .. tostring(err))
end

local changed = updated ~= (original .. "\n") and updated ~= original
if changed then
  local existing = io.open(backup_path, "rb")
  if existing then
    existing:close()
  else
    local source = assert(io.open(modal_path, "rb"))
    local body = source:read("*a")
    source:close()
    local copy = assert(io.open(backup_path, "wb"))
    copy:write(body)
    copy:close()
  end
  local out = assert(io.open(modal_path, "wb"))
  out:write(updated)
  out:close()
  os.execute("/etc/init.d/nginx restart >/dev/null 2>&1")
  print("Telephony page updated.")
else
  print("Telephony page already had this dropdown.")
end
print(string.format("%d providers in %s", count_providers(), providers_path))
