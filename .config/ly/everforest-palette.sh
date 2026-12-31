#!/bin/sh
# Set the 16-color palette of the Linux VT (tty1) to Everforest Dark Hard.
# Format: ESC ] P followed by 16 x RRGGBB hex digits, then ST.
# Indices 0-7: bg, red, green, yellow, blue, purple, aqua, fg
# Indices 8-15: bright variants (bright black = bg3 #414b50)
printf '\033]P0272e33e67e80a7c080dbbc7f7fbbb3d699b683c092d3c6aa414b50e67e80a7c080dbbc7f7fbbb3d699b683c092d3c6aa\033\\' > /dev/tty1
