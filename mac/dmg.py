# the window that opens with the .dmg: the app, and the Applications folder to drag it to
import os
app = os.environ['APP']
files = [app]; symlinks = {'Applications': '/Applications'}; format = 'ULMO'; filesystem = 'HFS+'
icon = app + '/Contents/Resources/app.icns'; background = 'mac/dmg-background.png'
window_rect = ((200, 200), (640, 400)); icon_size = 128; text_size = 13; default_view = 'icon-view'; show_icon_preview = False
icon_locations = {os.path.basename(app): (170, 190), 'Applications': (470, 190)}
