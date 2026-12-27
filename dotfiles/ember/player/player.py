import sys
from pathlib import Path

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")
from gi.repository import Gdk, Gio, GLib, Gtk

BUS = "org.mpris.MediaPlayer2.playerctld"
PATH = "/org/mpris/MediaPlayer2"
IFACE = "org.mpris.MediaPlayer2.Player"
LOOP_NEXT = {"None": "Playlist", "Playlist": "Track", "Track": "None"}

CSS = """
.ember-player { padding: 16px; }
.ember-art { background: @ember_raised; border: 1px solid @ember_border; }
.ember-label { color: @ember_faint; font-size: 0.75em; font-weight: bold; letter-spacing: 1px; }
.ember-title { color: @ember_bright; font-weight: bold; font-size: 1.2em; }
.ember-artist { color: @ember_fg; }
.ember-album, .ember-time { color: @ember_muted; font-size: 0.9em; }
.ember-player progressbar trough { min-height: 3px; background: @ember_raised; border-radius: 0; }
.ember-player progressbar progress { min-height: 3px; background: @ember_accent; border-radius: 0; }
.ember-player button { border-radius: 0; min-width: 36px; min-height: 30px; font-family: "JetBrainsMono Nerd Font"; }
.ember-player button.on { color: @ember_accent; border-color: @ember_accent; }
.ember-player button.play { background: @ember_accent; color: @ember_black; }
"""


def fmt(us):
    s = max(0, int(us // 1_000_000))
    return f"{s // 60}:{s % 60:02d}"


def label(cls, **kw):
    w = Gtk.Label(xalign=0, css_classes=[cls], **kw)
    w.set_ellipsize(3)
    return w


class Window(Gtk.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app, title="Player", default_width=520, default_height=200)
        self.bus = Gio.bus_get_sync(Gio.BusType.SESSION)
        self.proxy = Gio.DBusProxy.new_sync(self.bus, Gio.DBusProxyFlags.NONE, None, BUS, PATH, IFACE)
        self.proxy.connect("g-properties-changed", lambda *_: self.refresh())

        self.art = Gtk.Picture(content_fit=Gtk.ContentFit.COVER, css_classes=["ember-art"])
        self.art.set_size_request(140, 140)
        self.source = label("ember-label")
        self.title = label("ember-title")
        self.artist = label("ember-artist")
        self.album = label("ember-album")
        self.bar = Gtk.ProgressBar()
        self.time = label("ember-time")

        def btn(icon, tip, fn):
            b = Gtk.Button(label=icon, tooltip_text=tip)
            b.connect("clicked", lambda *_: fn())
            return b

        self.shuffle = btn("󰒟", "Shuffle", self.toggle_shuffle)
        self.play = btn("󰐊", "Play / pause", lambda: self.call("PlayPause"))
        self.play.add_css_class("play")
        self.loop = btn("󰑖", "Repeat", self.cycle_loop)
        controls = Gtk.Box(spacing=6, margin_top=6)
        for b in (self.shuffle, btn("󰒮", "Previous", lambda: self.call("Previous")),
                  self.play, btn("󰒭", "Next", lambda: self.call("Next")), self.loop):
            controls.append(b)

        info = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4, hexpand=True, valign=Gtk.Align.CENTER)
        for w in (self.source, self.title, self.artist, self.album, self.bar, self.time, controls):
            info.append(w)
        root = Gtk.Box(spacing=16, css_classes=["ember-player"])
        root.append(self.art)
        root.append(info)
        self.set_child(root)

        keys = Gtk.EventControllerKey()
        keys.connect("key-pressed", self.on_key)
        self.add_controller(keys)

        self.refresh()
        GLib.timeout_add_seconds(1, self.tick)

    def prop(self, name):
        v = self.proxy.get_cached_property(name)
        return v.unpack() if v is not None else None

    def call(self, method):
        self.proxy.call(method, None, Gio.DBusCallFlags.NONE, -1, None, None)

    def set(self, name, value):
        self.bus.call(BUS, PATH, "org.freedesktop.DBus.Properties", "Set",
                      GLib.Variant("(ssv)", (IFACE, name, value)), None, Gio.DBusCallFlags.NONE, -1, None, None)

    def toggle_shuffle(self):
        self.set("Shuffle", GLib.Variant("b", not self.prop("Shuffle")))

    def cycle_loop(self):
        self.set("LoopStatus", GLib.Variant("s", LOOP_NEXT.get(self.prop("LoopStatus") or "None", "None")))

    def on_key(self, _c, keyval, _code, _state):
        actions = {Gdk.KEY_space: lambda: self.call("PlayPause"),
                   Gdk.KEY_Left: lambda: self.call("Previous"), Gdk.KEY_Right: lambda: self.call("Next"),
                   Gdk.KEY_s: self.toggle_shuffle, Gdk.KEY_r: self.cycle_loop}
        fn = actions.get(keyval)
        if fn:
            fn()
        return fn is not None

    def position(self):
        try:
            r = self.bus.call_sync(BUS, PATH, "org.freedesktop.DBus.Properties", "Get",
                                   GLib.Variant("(ss)", (IFACE, "Position")), None, Gio.DBusCallFlags.NONE, 500, None)
            return r.unpack()[0]
        except GLib.Error:
            return 0

    def tick(self):
        length = (self.prop("Metadata") or {}).get("mpris:length") or 0
        pos = self.position()
        self.bar.set_fraction(min(1, pos / length) if length else 0)
        self.time.set_text(f"{fmt(pos)} / {fmt(length)}" if length else fmt(pos))
        return True

    def refresh(self):
        md = self.prop("Metadata") or {}
        status = self.prop("PlaybackStatus")
        if not md:
            self.source.set_text("NOTHING PLAYING")
            for w in (self.title, self.artist, self.album):
                w.set_text("")
        else:
            player = self.active_player()
            self.source.set_text(f"{(status or '').upper()} · {player.upper()}".strip(" ·"))
            self.title.set_text(md.get("xesam:title", ""))
            self.artist.set_text(", ".join(md.get("xesam:artist", [])))
            self.album.set_text(md.get("xesam:album", ""))
        art = md.get("mpris:artUrl", "")
        # shortcut: only local art (file://); http art from browsers shows blank, load it via Gio if wanted.
        self.art.set_file(Gio.File.new_for_uri(art) if art.startswith("file://") else None)
        self.play.set_label("󰏤" if status == "Playing" else "󰐊")
        for b, on in ((self.shuffle, self.prop("Shuffle")), (self.loop, self.prop("LoopStatus") not in (None, "None"))):
            (b.add_css_class if on else b.remove_css_class)("on")
        self.loop.set_label("󰑘" if self.prop("LoopStatus") == "Track" else "󰑖")
        self.tick()

    def active_player(self):
        try:
            r = self.bus.call_sync(BUS, PATH, "org.freedesktop.DBus.Properties", "Get",
                                   GLib.Variant("(ss)", ("com.github.altdesktop.playerctld", "PlayerNames")),
                                   None, Gio.DBusCallFlags.NONE, 500, None)
            names = r.unpack()[0]
        except GLib.Error:
            return ""
        return names[0].removeprefix("org.mpris.MediaPlayer2.").split(".")[0] if names else ""


def main():
    app = Gtk.Application(application_id="ember.Player")

    def activate(a):
        css = Gtk.CssProvider()
        css.load_from_string(f'@import url("file://{Path.home() / ".config/ember"}/colors.css");' + CSS)
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(), css, Gtk.STYLE_PROVIDER_PRIORITY_USER + 1)
        Window(a).present()

    app.connect("activate", activate)
    app.run(sys.argv[:1])


if __name__ == "__main__":
    main()
