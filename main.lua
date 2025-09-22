--- STEAMODDED HEADER
--- MOD_NAME: Jimbo Clicker
--- MOD_ID: JimboClicker
--- MOD_AUTHOR: [Your Name]
--- MOD_DESCRIPTION: Floating top-left button that opens a full-screen blank window
--- VERSION: 1.0.1

-- State
local blank_window_open = false

-- Floating button layout (absolute top-left)
local btn = {
    x = 16,
    y = 16,
    w = 160,
    h = 44,
    radius = 8
}

-- Close button layout for the fullscreen window
local close = {
    w = 54,
    h = 40,
    margin = 16
}

-- Save original callbacks (safe fallbacks)
local old_draw = love.draw
local old_mousepressed = love.mousepressed
local old_keypressed = love.keypressed
local old_mousemoved = love.mousemoved
local old_mousereleased = love.mousereleased

-- Helpers
local function pointInRect(px, py, rx, ry, rw, rh)
    return px >= rx and px <= rx + rw and py >= ry and py <= ry + rh
end

local function open_blank_window()
    blank_window_open = true
end

local function close_blank_window()
    blank_window_open = false
end

-- Override draw: call original then draw floating button + modal (so they sit on top)
function love.draw(...)
    if old_draw then old_draw(...) end

    -- draw floating button (only when not opened; can be visible even when opened if you prefer)
    if not blank_window_open then
        local mx, my = love.mouse.getPosition()
        local hover = pointInRect(mx, my, btn.x, btn.y, btn.w, btn.h)
        -- button background
        if hover then
            love.graphics.setColor(0.18, 0.55, 0.98, 1) -- hover color
        else
            love.graphics.setColor(0.16, 0.5, 0.92, 1) -- normal color
        end
        love.graphics.rectangle("fill", btn.x, btn.y, btn.w, btn.h, btn.radius, btn.radius)
        -- label
        love.graphics.setColor(1,1,1,1)
        love.graphics.printf("Jimbo Clicker", btn.x, btn.y + 12, btn.w, "center")
    end

    -- draw fullscreen blank window modal (if open)
    if blank_window_open then
        local w, h = love.graphics.getWidth(), love.graphics.getHeight()

        -- dim background so user sees modal state
        love.graphics.setColor(0,0,0,0.55)
        love.graphics.rectangle("fill", 0, 0, w, h)

        -- main modal surface (light)
        love.graphics.setColor(0.95, 0.95, 0.95, 1)
        love.graphics.rectangle("fill", 0, 0, w, h)

        -- border
        love.graphics.setColor(0.15, 0.15, 0.15, 1)
        love.graphics.setLineWidth(3)
        love.graphics.rectangle("line", 2, 2, w - 4, h - 4)

        -- title bar text
        love.graphics.setColor(0.12, 0.12, 0.12, 1)
        love.graphics.printf("Jimbo's Full-Screen Blank Window", 24, 18, w - 48, "left")

        -- close button (top-right)
        local cx = w - close.w - close.margin
        local cy = close.margin
        love.graphics.setColor(0.86, 0.22, 0.22, 1)
        love.graphics.rectangle("fill", cx, cy, close.w, close.h, 6, 6)
        love.graphics.setColor(1,1,1,1)
        love.graphics.printf("X", cx, cy + 10, close.w, "center")

        -- content placeholder (centered)
        love.graphics.setColor(0.08, 0.08, 0.08, 1)
        love.graphics.printf("This is Jimbo's blank fullscreen window!\nPress ESC or click X to close.",
                             0, h/2 - 24, w, "center")
    end
end

-- Override mousepressed: handle button & modal, otherwise forward to old handler
function love.mousepressed(x, y, button, ...)
    -- If modal is open, capture all input and only react to close button
    if blank_window_open then
        if button == 1 then
            local w = love.graphics.getWidth()
            local cx = w - close.w - close.margin
            local cy = close.margin
            if pointInRect(x, y, cx, cy, close.w, close.h) then
                close_blank_window()
                return
            end
        end
        -- block other input while modal open
        return
    end

    -- If user clicked our floating button, open modal and block original click
    if button == 1 and pointInRect(x, y, btn.x, btn.y, btn.w, btn.h) then
        open_blank_window()
        return
    end

    if old_mousepressed then old_mousepressed(x, y, button, ...) end
end

-- Forward other mouse functions when modal closed, but block when open
function love.mousereleased(x, y, button, ...)
    if blank_window_open then return end
    if old_mousereleased then old_mousereleased(x, y, button, ...) end
end

function love.mousemoved(x, y, dx, dy, ...)
    if blank_window_open then return end
    if old_mousemoved then old_mousemoved(x, y, dx, dy, ...) end
end

-- Key presses: ESC closes modal; otherwise forward when modal closed
function love.keypressed(key, scancode, isrepeat, ...)
    if blank_window_open then
        if key == "escape" then
            close_blank_window()
        end
        return
    end
    if old_keypressed then old_keypressed(key, scancode, isrepeat, ...) end
end

-- Expose optional function for other scripts if needed
if not G then G = {} end
if not G.FUNCS then G.FUNCS = {} end
G.FUNCS.jimbo_open_window = function()
    open_blank_window()
end

print("Jimbo Clicker (floating button) loaded — button pinned top-left, modal locks input.")
