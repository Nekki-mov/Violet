# ORACLE — Interactive Tab Bar
# Kitty 0.41.1

from kitty.tab_bar import as_rgb, TabBar
from kitty.tabs import TabManager
from kitty.fast_data_types import (
    wcswidth,
    get_boss,
    GLFW_MOUSE_BUTTON_LEFT,
    GLFW_PRESS,
    GLFW_RELEASE,
)

BG       = 0x151320
ACTIVE   = 0x30263F
INACTIVE = 0x1E1C2B
BUTTON   = 0x292538
LAVENDER = 0xCBA6F7
MUTED    = 0x9399B2
DIM      = 0x58546C
PINK     = 0xF38BA8
GREEN    = 0xA6E3A1

HITBOXES = {}
PRESSED = {}

original_update = TabBar.update
original_mouse = TabManager.handle_click_on_tab


def truncate(text, limit):
    if limit <= 0:
        return ""
    if wcswidth(text) <= limit:
        return text
    while text and wcswidth(text + "…") > limit:
        text = text[:-1]
    return text + "…"


def update_bar(self, data):
    HITBOXES[id(self.screen)] = {}
    return original_update(self, data)


def handle_mouse(self, x, button, modifiers, action):
    bar = self.tab_bar

    if not bar.laid_out_once:
        return original_mouse(
            self, x, button, modifiers, action
        )

    cell = (
        (x - bar.window_geometry.left)
        // bar.cell_width
    )

    target = HITBOXES.get(
        id(bar.screen), {}
    ).get(cell)

    wid = self.os_window_id

    if button == GLFW_MOUSE_BUTTON_LEFT:
        if action == GLFW_PRESS and target:
            PRESSED[wid] = target
            return

        if action == GLFW_RELEASE:
            pressed = PRESSED.pop(wid, None)

            if pressed:
                if pressed == target:
                    kind, tab_id = target

                    if kind == "new":
                        self.new_tab()

                    elif kind == "close":
                        for tab in self.tabs:
                            if tab.id == tab_id:
                                get_boss().close_tab(tab)
                                break
                return

    return original_mouse(
        self, x, button, modifiers, action
    )


TabBar.update = update_bar
TabManager.handle_click_on_tab = handle_mouse


def draw_tab(draw_data, screen, tab, before,
             max_tab_length, index, is_last, extra_data):

    width = min(
        max_tab_length,
        screen.columns - before,
        40
    )

    if width <= 0:
        return before

    def paint(text, fg, bg, bold=False):
        screen.cursor.fg = as_rgb(fg)
        screen.cursor.bg = as_rgb(bg)
        screen.cursor.bold = bold
        screen.cursor.italic = False
        screen.draw(text)

    def button(text, fg, bg, action):
        start = screen.cursor.x
        paint(text, fg, bg)

        if not extra_data.for_layout:
            targets = HITBOXES.setdefault(id(screen), {})
            for cell in range(start, screen.cursor.x):
                targets[cell] = action

    active = tab.is_active
    bg = ACTIVE if active else INACTIVE
    fg = LAVENDER if active else MUTED
    accent = LAVENDER if active else DIM

    if tab.needs_attention:
        accent = PINK
    elif tab.has_activity_since_last_focus:
        accent = GREEN

    title = "".join(
        c for c in tab.title if c.isprintable()
    ).strip()

    if title in ("", "~", "zsh", "bash"):
        title = "Local"

    label = f"{index:02d} · {title}"

    # Adaptive tab dimensions
    show_plus = is_last and width >= 12
    plus_width = 3 if show_plus else 0

    # Accent, padding, close button and separator
    overhead = 6 + plus_width

    desired = max(24, wcswidth(label) + overhead)
    total = min(width, desired)

    budget = total - 1 - plus_width

    if budget < 8:
        paint(truncate(label, max(1, width - 1)),
              fg, bg, active)

        end = screen.cursor.x

        if screen.cursor.x < screen.columns:
            paint(" ", MUTED, BG)

        return end

    label_width = budget - 5
    visible_label = truncate(label, label_width)

    paint("▌ ", accent, bg)
    paint(visible_label, fg, bg, active)

    padding = max(0, label_width - wcswidth(visible_label))
    paint(" " * padding, fg, bg)

    button(" × ", PINK if active else MUTED, bg,
           ("close", tab.tab_id))

    end = screen.cursor.x

    if screen.cursor.x < screen.columns:
        paint(" ", MUTED, BG)

    if show_plus and screen.columns - screen.cursor.x >= 3:
        button(" + ", LAVENDER, BUTTON, ("new", None))

    return end
