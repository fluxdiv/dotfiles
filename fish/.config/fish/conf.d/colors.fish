# ===========================================================
# Colors
# ===========================================================

# Fish syntax highlighting
fish_config theme choose ayu-mirage

# File type                   Default          My config
# --------------------------  ---------------  -------------------
# Directories                 Bold blue        Cyan
# Symbolic links              Bold cyan        Yellow
# Executables                 Bold green       Green
# Archives                    Bold red         Red
# Images/videos               Bold magenta     Magenta
# Audio files                 Cyan             Blue
# Sockets                     Bold magenta     Regular magenta
# Other-writable directories  Blue on green    Bold black on green

# Initialize GNU ls colors from system defaults
set -gx LS_COLORS (dircolors -c | string split "'")[2]

# Remove bold from common file types
set -gx LS_COLORS (string replace -ar '=01;([0-9]+):' '=$1:' $LS_COLORS)

# Directories cyan
set -gx LS_COLORS (string replace 'di=34:' 'di=36:' $LS_COLORS)

# Symlinks yellow
set -gx LS_COLORS (string replace 'ln=36:' 'ln=38;5;220:' $LS_COLORS)

# Audio files blue
set -gx LS_COLORS (string replace -a '=00;36:' '=00;34:' $LS_COLORS)

# Other-writable directories: black text on green background
set -gx LS_COLORS (string replace 'ow=34;42:' 'ow=30;42;01:' $LS_COLORS)

