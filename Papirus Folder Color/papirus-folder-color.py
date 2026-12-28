"""Right-click folder colours for the Papirus icon theme.

Mint's folder-color-switcher only knows the Mint-L/X/Y icon themes. This reuses
its menu with the coloured folders that Papirus already includes.
"""
import importlib.util
import os
import re

from gi.repository import GLib

MINT_EXT = "/usr/share/nemo-python/extensions/nemo-folder-color-switcher.py"
PLACES = "/usr/share/icons/Papirus/64x64/places"
THEMES = ("Papirus", "Papirus-Dark", "Papirus-Light")
COLORS = ("Red", "Carmine", "Pink", "Magenta", "Violet", "Indigo", "Blue", "Cyan", "Teal",
          "Green", "Yellow", "Orange", "DeepOrange", "Brown", "Grey", "BlueGrey", "Black", "White")

_spec = importlib.util.spec_from_file_location("mint_folder_color_switcher", MINT_EXT)
_mint = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_mint)


def _front_color(name):
    """The colour of the folder's front, for the menu button."""
    with open(os.path.join(PLACES, "folder-%s.svg" % name)) as f:
        found = [m for m in re.findall(r"#[0-9a-fA-F]{6}", f.read())]
    return found[0] if found else "#888888"


class PapirusFolderColor(_mint.ChangeFolderColor):
    __gtype_name__ = "PapirusFolderColor"

    def __init__(self):
        super().__init__()
        colors = [{"name": c, "color": _front_color(c.lower()), "theme": c.lower()}
                  for c in COLORS if os.path.exists(os.path.join(PLACES, "folder-%s.svg" % c.lower()))]
        # Stay out of the way if Mint adds Papirus support itself.
        self.styles = {t: {"icon-themes": colors} for t in THEMES if t not in self.styles}

    def get_icon_uri_for_color_size_and_scale(self, icon_name, color, size, scale):
        # folder-documents -> folder-red-documents, user-home -> user-red-home
        kind, _, rest = icon_name.partition("-")
        for name in ("%s-%s%s" % (kind, color, "-" + rest if rest else ""), "folder-" + color):
            path = os.path.join(PLACES, name + ".svg")
            if os.path.exists(path):
                return GLib.filename_to_uri(path, None)
        return None

    def get_name_and_desc(self):
        return [("papirus-folder-color:::Change Papirus folder colours from the context menu")]
