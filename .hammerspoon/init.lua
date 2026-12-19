-- Hammerspoon: paste Mac clipboard images/files into remote Claude Code sessions.
--
-- Ctrl+Shift+V in Ghostty:
--   • clipboard holds an image (screenshot, copied picture) → upload it to couch-gaming
--   • clipboard holds a copied Finder file                → upload that file
--   then type the remote path at the cursor, so Claude Code attaches it.
-- Plain Cmd+V / Ctrl+V keep working as usual for text and local sessions.

local HOST       = "couch-gaming"
local REMOTE_DIR = "/home/varadrane7/.cache/clip"   -- swept after 7 days by `ws up`

local function shellQuote(s) return "'" .. s:gsub("'", "'\\''") .. "'" end

local function localSource()
  -- Files first: for a file copied in Finder, readImage() returns its icon.
  local url = hs.pasteboard.readURL()
  if type(url) == "table" then url = url.url end
  if url and url:match("^file://") then
    local p = url:gsub("^file://", "")
    p = p:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)
    return p, p:match("%.([%w]+)$") or "bin"
  end
  local img = hs.pasteboard.readImage()
  if img then
    local p = os.tmpname() .. ".png"
    if img:saveToFile(p) then return p, "png" end
  end
end

local paste = hs.hotkey.new({ "ctrl", "shift" }, "V", function()
  local src, ext = localSource()
  if not src then hs.alert.show("Clipboard has no image or file"); return end

  local name   = os.date("%Y%m%d-%H%M%S") .. "." .. ext
  local remote = REMOTE_DIR .. "/" .. name
  local cmd = string.format("/usr/bin/ssh %s %s < %s", HOST,
    shellQuote("mkdir -p " .. REMOTE_DIR .. " && cat > " .. remote), shellQuote(src))

  hs.alert.show("Uploading to " .. HOST .. "…", 1)
  hs.task.new("/bin/sh", function(code, _, err)
    if code == 0 then
      hs.eventtap.keyStrokes(remote .. " ")
    else
      hs.alert.show("Upload failed: " .. (err or code))
    end
  end, { "-c", cmd }):start()
end)

-- Only active while Ghostty is in front, so other apps keep Ctrl+Shift+V.
local GHOSTTY = "com.mitchellh.ghostty"
ghosttyWatcher = hs.application.watcher.new(function(_, event, app)
  if not app or app:bundleID() ~= GHOSTTY then return end
  if event == hs.application.watcher.activated then paste:enable()
  elseif event == hs.application.watcher.deactivated or event == hs.application.watcher.terminated then paste:disable() end
end):start()
local front = hs.application.frontmostApplication()
if front and front:bundleID() == GHOSTTY then paste:enable() end

hs.autoLaunch(true)

-- Typing the path needs Accessibility. Asking also adds Hammerspoon to that list.
if not hs.accessibilityState() then hs.accessibilityState(true) end
