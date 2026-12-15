local popup = hs.menubar.new(false)
local request = 0

local function buildMenu(app, items, parentPath)
    local menu = {}
    for _, item in ipairs(items) do
        local title = item.AXTitle
        if not title or title == "" then
            table.insert(menu, { title = "-" })
        else
            local path = { table.unpack(parentPath) }
            table.insert(path, title)
            local entry = {
                title = title,
                disabled = item.AXEnabled == false,
                checked = (item.AXMenuItemMarkChar or "") ~= "",
            }
            -- Hammerspoon wraps each submenu's item list in an AXChildren array.
            local children = item.AXChildren and item.AXChildren[1]
            if children then
                entry.menu = buildMenu(app, children, path)
            else
                entry.fn = function()
                    if not app:selectMenuItem(path) then
                        hs.alert.show("Menu command unavailable: " .. title)
                    end
                end
            end
            table.insert(menu, entry)
        end
    end
    return menu
end

hs.urlevent.bind("application-menu", function()
    request = request + 1
    local currentRequest = request
    local app = hs.application.frontmostApplication()
    if not app then
        return
    end
    local point = hs.mouse.absolutePosition()
    app:getMenuItems(function(items)
        if currentRequest ~= request or app ~= hs.application.frontmostApplication() then
            return
        end
        if not items or #items == 0 then
            hs.alert.show("No application menu available for " .. app:name())
            return
        end
        popup:setMenu(buildMenu(app, items, {}))
        popup:popupMenu(point)
    end)
end)
