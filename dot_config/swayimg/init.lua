local trash_cmd = "gio trash" -- or "trash-put" if you install trash-cli

local video_ext = {
  ["3gp"] = true, ["3g2"] = true, ["mp4"] = true, ["m4v"] = true,
  ["mov"] = true, ["mkv"] = true, ["avi"] = true, ["webm"] = true,
  ["wmv"] = true, ["flv"] = true, ["mpg"] = true, ["mpeg"] = true,
}

local function sh_quote(s)
  return "'" .. s:gsub("'", "'\\''") .. "'"
end

local function is_video(path)
  local ext = path:match("%.([^.]+)$")
  return ext and video_ext[ext:lower()] or false
end

local anchor_index = nil

-- Toggle mark on current thumbnail and set range anchor
swayimg.gallery.on_key("m", function()
  local cur = swayimg.gallery.get_image()
  if not cur then return end
  anchor_index = cur.index
  swayimg.gallery.mark_image()
end)

-- Mark or unmark everything from anchor to current thumbnail
swayimg.gallery.on_key("Shift-m", function()
  local cur = swayimg.gallery.get_image()
  if not cur then return end
  if not anchor_index then
    anchor_index = cur.index
    swayimg.gallery.mark_image(true)
    return
  end
  local lo = math.min(anchor_index, cur.index)
  local hi = math.max(anchor_index, cur.index)
  local target_state = not cur.mark
  for _, entry in ipairs(swayimg.imagelist.get()) do
    if entry.index >= lo and entry.index <= hi then
      swayimg.gallery.select_path(entry.path)
      swayimg.gallery.mark_image(target_state)
    end
  end
  swayimg.gallery.select_path(cur.path)
  anchor_index = cur.index
end)

-- Trash all marked items (or current item if nothing is marked)
swayimg.gallery.on_key("Delete", function()
  local paths = {}
  for _, entry in ipairs(swayimg.imagelist.get()) do
    if entry.mark then
      table.insert(paths, entry.path)
    end
  end
  if #paths == 0 then
    local cur = swayimg.gallery.get_image()
    if not cur then return end
    paths = { cur.path }
  end

  local quoted = {}
  for _, p in ipairs(paths) do
    table.insert(quoted, sh_quote(p))
  end

  local ok = os.execute(trash_cmd .. " " .. table.concat(quoted, " "))
  if ok == true or ok == 0 then
    swayimg.imagelist.remove(paths)
    anchor_index = nil
    swayimg.text.status = "Trashed " .. #paths .. " item(s)"
  else
    swayimg.text.status = "Trash failed"
  end
end)

-- Videos open in mpv; images open in swayimg viewer mode
swayimg.gallery.on_key("Return", function()
  local cur = swayimg.gallery.get_image()
  if not cur then return end
  if is_video(cur.path) then
    os.execute("mpv " .. sh_quote(cur.path) .. " >/dev/null 2>&1 &")
  else
    swayimg.mode = "viewer"
  end
end)

