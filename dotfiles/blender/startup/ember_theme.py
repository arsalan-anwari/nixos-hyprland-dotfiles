import bpy

BLACK = "#000000"
BASE = "#0a0a0a"
SURFACE = "#120f0e"
RAISED = "#1c1817"
HOVER = "#242020"
BORDER = "#2a2524"
BORDER_HI = "#3a3433"
FAINT = "#6f6e6e"
MUTED = "#989898"
FG = "#e7e7e7"
BRIGHT = "#f8f8f8"
ACCENT = "#d2b5ab"
ACCENT_HI = "#ffe6d5"
ROSE = "#8f6f6e"
BLOOD = "#483938"
RED = "#c25b56"
AMBER = "#c9a26b"
GREEN = "#8fa98a"


def rgb(hex_):
    return [int(hex_[i:i + 2], 16) / 255 for i in (1, 3, 5)]


def put(obj, **colors):
    for name, value in colors.items():
        if not hasattr(obj, name):
            continue
        old = getattr(obj, name)
        if isinstance(value, (int, float)):
            setattr(obj, name, value)
        elif len(old) == 4:
            setattr(obj, name, rgb(value) + [old[3]])
        else:
            setattr(obj, name, rgb(value))


def apply(theme):
    ui = theme.user_interface
    for name in dir(ui):
        if name.startswith("wcol_"):
            put(getattr(ui, name), outline=BORDER, outline_sel=ACCENT, inner=RAISED, inner_sel=BLOOD,
                item=ACCENT, text=FG, text_sel=BRIGHT, roundness=0.0, shadetop=0, shadedown=0)
    put(ui.wcol_menu_back, inner=SURFACE)
    put(ui.wcol_menu_item, inner=SURFACE, inner_sel=RAISED)
    put(ui.wcol_tooltip, inner=SURFACE, text=FG)
    put(ui.wcol_text, inner=BASE, outline=BORDER_HI)
    put(ui.wcol_num, inner=BASE, outline=BORDER_HI)
    put(ui.wcol_numslider, inner=BASE, outline=BORDER_HI, item=BLOOD)
    put(ui.wcol_progress, item=ACCENT)
    put(ui.wcol_tool, inner_sel=BLOOD)
    put(ui.wcol_toolbar_item, inner=SURFACE, inner_sel=BLOOD)
    put(ui.wcol_list_item, inner=SURFACE, inner_sel=RAISED, text_sel=BRIGHT)
    put(ui.wcol_tab, inner=SURFACE, inner_sel=RAISED, outline=BORDER, text=MUTED, text_sel=BRIGHT)
    put(ui, editor_border=BLACK, editor_outline=BORDER, editor_outline_active=ACCENT,
        widget_text_cursor=ACCENT, link=ACCENT, panel_roundness=0.0,
        panel_header=SURFACE, panel_title=BRIGHT, panel_text=FG, panel_back=SURFACE,
        panel_sub_back=BASE, panel_outline=BORDER, panel_active=ACCENT, gizmo_hi=ACCENT_HI)

    for prop in theme.bl_rna.properties:
        editor = getattr(theme, prop.identifier, None)
        space = getattr(editor, "space", None)
        if space is None:
            continue
        put(space, back=BASE, title=BRIGHT, text=FG, text_hi=BRIGHT, header=SURFACE, header_text=FG,
            header_text_hi=BRIGHT)
        if hasattr(space, "gradients"):
            space.gradients.background_type = "SINGLE_COLOR"
            put(space.gradients, gradient=BASE, high_gradient=BASE)
    put(theme.topbar.space, header=BLACK)
    put(theme.statusbar.space, header=BLACK)

    put(theme.regions.sidebars, back=SURFACE, tab_back=BASE)
    put(theme.regions.asset_shelf, back=SURFACE, header_back=BASE)
    put(theme.regions.channels, back=SURFACE, text=FG, text_selected=ACCENT)
    put(theme.regions.scrubbing, back=SURFACE, text=MUTED, time_marker_selected=ACCENT)
    put(theme.common.anim, playhead=ACCENT, keyframe_selected=ACCENT)

    put(theme.view_3d, object_active=ACCENT_HI, object_selected=ACCENT, vertex_select=ACCENT,
        edge_select=ACCENT, edge_mode_select=ACCENT_HI, editmesh_active=ACCENT_HI)
    put(theme.outliner, active=BLOOD, selected_highlight=RAISED, active_object=ACCENT_HI,
        selected_object=ACCENT, row_alternate=SURFACE)
    put(theme.file_browser, selected_file=BLOOD, row_alternate=SURFACE)
    put(theme.properties, match=ACCENT)
    put(theme.text_editor, line_numbers=FAINT, line_numbers_background=SURFACE, selected_text=BLOOD,
        cursor=ACCENT, syntax_builtin=ACCENT, syntax_reserved=ROSE, syntax_comment=FAINT,
        syntax_string=GREEN, syntax_numbers=AMBER, syntax_special=ACCENT_HI, syntax_symbols=MUTED,
        syntax_preprocessor=ROSE)
    put(theme.console, line_output=FG, line_input=BRIGHT, line_info=ACCENT, line_error=RED,
        cursor=ACCENT, select=BLOOD)
    put(theme.node_editor, node_selected=ACCENT, node_active=ACCENT_HI, wire_select=ACCENT)


def register():
    # Applied on every start, so picking another preset in Preferences only lasts the session.
    apply(bpy.context.preferences.themes[0])


def unregister():
    pass
