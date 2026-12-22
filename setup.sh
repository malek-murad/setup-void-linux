#!/bin/bash

set -e
####################################################################################################
echo "==> Updating Void package manager & system packages..."
sudo xbps-install -Suy xbps
sudo xbps-install -Suy
####################################################################################################
echo "==> Installing packages..."
# prepare packages
# reviewing these packages: 
# docker docker-compose 
# dbeaver vscode:installed_as_standalone 
# mysql_or_mariadb
# unzip
# qemu-system-amd64 qemu-img
# tmux
# xprop, setxkbmap
# sxiv, sxhkd
# xclip
# note: other options tools could be good alternatives: dwm -> awesome, st -> alacritty
CORE=(opendoas vim-x11 htop elogind xz tar wget curl unzip xdg-utils)
BUILD=(git make patch gcc pkg-config)
XORG=(xorg-server xinit xauth xorg-input-drivers libX11-devel libXft-devel libXinerama-devel xsetroot xclip xprop)
GRAPHICS=(mesa-dri)
FONTS=(liberation-fonts-ttf dejavu-fonts-ttf font-inconsolata-otf)
APPS=(firefox ffmpeg mpv pipewire speech-dispatcher yt-dlp zathura-pdf-mupdf)
CONTAINERS=(docker docker-compose)
GUI_WEBKIT=(libwebkit2gtk41)
PACKAGES=("${CORE[@]}" "${BUILD[@]}" "${XORG[@]}" "${GRAPHICS[@]}" "${FONTS[@]}" "${APPS[@]}" "${CONTAINERS[@]}" "${GUI_WEBKIT[@]}")
sudo xbps-install -Suy "${PACKAGES[@]}"
####################################################################################################
echo "==> Setting up src directory structure..."
mkdir -p ~/src/{suckless/_patches,vscode,books,workspace/{workspace-eclipse},java/{ide,jdk,tomcat},database/{dbeaver,sql/{mysql,postgresql}},docker,ai,dotnet,js/{node},golang}
####################################################################################################
echo "==> Configuring ~/.xinitrc file..."
cat << 'EOF' > ~/.xinitrc
#!/bin/sh
pipewire &
pipewire-pulse &
xsetroot -solid "#282828" &
slstatus &
exec dbus-run-session -- dwm
EOF
####################################################################################################
echo "==> Configuring ~/.vim/vimrc file..."
mkdir -p ~/.vim
cat << 'EOF' > ~/.vim/vimrc
syntax on
colorscheme desert
EOF
####################################################################################################
# suckless patches
# dwm -> splitstatus-20201114-61bb8b2, noborderfloatingfix-6.2, push_no_master-6.4, center-6.2
# st -> scrollback-20210507-4536f46
####################################################################################################

cd ~/src/suckless/_patches
if [ ! -f "st-scrollback-20210507-4536f46.diff" ]; then
    wget https://st.suckless.org/patches/scrollback/st-scrollback-20210507-4536f46.diff
fi

if [ ! -f "dwm-splitstatus-20201114-61bb8b2.diff" ]; then
#    wget https://dwm.suckless.org/patches/splitstatus/dwm-splitstatus-20201114-61bb8b2.diff
cat << 'EOF' > ~/src/suckless/_patches/dwm-splitstatus-20201114-61bb8b2.diff
From d2efb5e19eb466f77f0860f0175b84247799bb93 Mon Sep 17 00:00:00 2001
From: Alex Cole <ajzcole@airmail.cc>
Date: Sat, 14 Nov 2020 21:03:09 +1300
Subject: [PATCH] splitstatus patch

---
 config.def.h |  2 ++
 dwm.c        | 31 +++++++++++++++----------------
 2 files changed, 17 insertions(+), 16 deletions(-)

diff --git a/config.def.h b/config.def.h
index 1c0b587..4161652 100644
--- a/config.def.h
+++ b/config.def.h
@@ -5,6 +5,8 @@ static const unsigned int borderpx  = 1;        /* border pixel of windows */
 static const unsigned int snap      = 32;       /* snap pixel */
 static const int showbar            = 1;        /* 0 means no bar */
 static const int topbar             = 1;        /* 0 means bottom bar */
+static const int splitstatus        = 1;        /* 1 for split status items */
+static const char *splitdelim        = ";";       /* Character used for separating status */
 static const char *fonts[]          = { "monospace:size=10" };
 static const char dmenufont[]       = "monospace:size=10";
 static const char col_gray1[]       = "#222222";
diff --git a/dwm.c b/dwm.c
index ab3a84c..bf73dc8 100644
--- a/dwm.c
+++ b/dwm.c
@@ -706,12 +706,9 @@ drawbar(Monitor *m)
	if (!m->showbar)
		return;

-	/* draw status first so it can be overdrawn by tags later */
-	if (m == selmon) { /* status is only drawn on selected monitor */
-		drw_setscheme(drw, scheme[SchemeNorm]);
-		tw = TEXTW(stext) - lrpad + 2; /* 2px right padding */
-		drw_text(drw, m->ww - tw, 0, tw, bh, 0, stext, 0);
-	}
+	char *mstext;
+	char *rstext;
+	int msx;

	for (c = m->clients; c; c = c->next) {
		occ |= c->tags;
@@ -729,17 +725,20 @@ drawbar(Monitor *m)
 	drw_setscheme(drw, scheme[SchemeNorm]);
 	x = drw_text(drw, x, 0, w, bh, lrpad / 2, m->ltsymbol, 0);
 
-	if ((w = m->ww - tw - x) > bh) {
-		if (m->sel) {
-			drw_setscheme(drw, scheme[m == selmon ? SchemeSel : SchemeNorm]);
-			drw_text(drw, x, 0, w, bh, lrpad / 2, m->sel->name, 0);
-			if (m->sel->isfloating)
-				drw_rect(drw, x + boxs, boxs, boxw, boxw, m->sel->isfixed, 0);
-		} else {
-			drw_setscheme(drw, scheme[SchemeNorm]);
-			drw_rect(drw, x, 0, w, bh, 1, 1);
+	drw_setscheme(drw, scheme[SchemeNorm]);
+	drw_rect(drw, x, 0, m->ww - x, bh, 1, 1);
+
+	if (m == selmon) { /* status is only drawn on selected monitor */
+		rstext = strdup(stext);
+		if (splitstatus) {
+			mstext = strsep(&rstext, splitdelim);
+			msx = (m->ww - TEXTW(mstext) + lrpad) / 2; /* x position of middle status text */
+			drw_text(drw, msx, 0, TEXTW(mstext) - lrpad, bh, 0, mstext, 0);
 		}
+		tw = TEXTW(rstext) - lrpad + 2; /* 2px right padding */
+		drw_text(drw, m->ww - tw, 0, tw, bh, 0, rstext, 0);
 	}
+
 	drw_map(drw, m->barwin, 0, 0, m->ww, bh);
 }
 
-- 
2.29.2
EOF
fi

if [ ! -f "dwm-noborderfloatingfix-6.2.diff" ]; then
    wget https://dwm.suckless.org/patches/noborder/dwm-noborderfloatingfix-6.2.diff
fi

if [ ! -f "dwm-push_no_master-6.4.diff" ]; then
    wget https://dwm.suckless.org/patches/push/dwm-push_no_master-6.4.diff
fi

if [ ! -f "dwm-center-6.2.diff" ]; then
    wget https://dwm.suckless.org/patches/center/dwm-center-6.2.diff
fi

####################################################################################################

echo "==> Configuring st..."
# Clone & build st
if [ ! -d "$HOME/src/suckless/st" ]; then
    git clone https://git.suckless.org/st $HOME/src/suckless/st
fi

cd ~/src/suckless/st
rm -f config.h

patch -N -p1 -r - < ~/src/suckless/_patches/st-scrollback-20210507-4536f46.diff || true

sed -i 's/static char \*font = .*/static char \*font = "DejaVu Sans Mono:size=11:antialias=true:autohint=true";/' config.def.h
sed -i 's/static int borderpx = 2;/static int borderpx = 5;/g' config.def.h
sed -i 's/"gray90", \/\* default foreground colour \*\//"#ebdbb2", \/\* default foreground colour \*\/ \/\* previous value is gray90 \*\//g' config.def.h 
sed -i 's/"black", \/\* default background colour \*\//"#282828", \/\* default background colour \*\/ \/\* previous value is black \*\//g' config.def.h

sudo make clean install
####################################################################################################
echo "==> Configuring dwm..."
# Clone & build dwm
if [ ! -d "$HOME/src/suckless/dwm" ]; then
    git clone https://git.suckless.org/dwm $HOME/src/suckless/dwm
fi

cd ~/src/suckless/dwm
rm -f config.h

SYS_VENDOR=$(cat /sys/class/dmi/id/sys_vendor 2>/dev/null)
if [[ "$SYS_VENDOR" == "QEMU" ]]; then
sed -i 's/#define MODKEY Mod1Mask/#define MODKEY Mod1Mask/g' config.def.h
else
sed -i 's/#define MODKEY Mod1Mask/#define MODKEY Mod4Mask/g' config.def.h
fi

patch -N -p1 -r - < ~/src/suckless/_patches/dwm-splitstatus-20201114-61bb8b2.diff || true
patch -N -p1 -r - < ~/src/suckless/_patches/dwm-noborderfloatingfix-6.2.diff || true
patch -N -p1 -r - < ~/src/suckless/_patches/dwm-push_no_master-6.4.diff || true
patch -N -p1 -r - < ~/src/suckless/_patches/dwm-center-6.2.diff || true

sed -i 's/static const char \*fonts\[\] .*/static const char \*fonts[]          = {"DejaVu Sans Mono:size=11:antialias=true:autohint=true", "monospace:size=10"};/' config.def.h
sed -i 's/static const char col_gray1\[\]\s*=\s*"#222222";/static const char col_gray1\[\]       = "#282828";/' config.def.h
sed -i 's/static const char col_gray3\[\]\s*=\s*"#bbbbbb";/static const char col_gray3[]       = "#ebdbb2";/' config.def.h
sed -i '/"firefox"/d' config.def.h
sed -i 's/static const int resizehints = 1;/static const int resizehints = 0;/g' config.def.h
sed -i '/XK_period.*tagmon/a \\t{ MODKEY|ControlMask,           XK_j,      pushdown,       {0} },\n\t{ MODKEY|ControlMask,           XK_k,      pushup,         {0} },' config.def.h

sudo make clean install
####################################################################################################
# Clone & build slstatus
if [ ! -d "$HOME/src/suckless/slstatus" ]; then
    git clone https://git.suckless.org/slstatus $HOME/src/suckless/slstatus
fi

cd ~/src/suckless/slstatus
rm -f config.h
sed -i '/static const struct arg args\[\] = {/,/};/c\
static const struct arg args[] = {\
\t/* function format           argument */\
\t{ cpu_perc,      ";cpu: %s%% ",     NULL },\
\t{ ram_perc,      "| ram: %s%% ",    NULL },\
\t{ run_command,   "| inet: %s ",     "ping -q -c 1 -W 1 1.1.1.1 >/dev/null 2>&1 && echo 'up' || echo 'down'" },\
\t{ battery_perc,  "| battary: %s%%", "BAT0" },\
\t{ battery_state, "(%s) ",           "BAT0" },\
\t{ datetime,      "| %s ",           "%a %F %T" },\
\t{ keymap,        "| %s ",           NULL },\
};' config.def.h

sudo make clean install
####################################################################################################
echo "==> Configuring ~/.config/bash/ dir..."
mkdir -p ~/.config/bash/
cat << 'EOF' > ~/.config/bash/.bash_functions
# ~/.config/bash/.bash_functions

bat() {
    if [ "$1" = "-s" ]; then
        printf "Battery: %s%% (%s)\n" \
            "$(cat /sys/class/power_supply/BAT0/capacity)" \
            "$(cat /sys/class/power_supply/BAT0/status)"
    else
        cat /sys/class/power_supply/BAT0/capacity
    fi
}
EOF
cat << 'EOF' > ~/.config/bash/alias.sh
#!/bin/sh
#xbps
alias i='doas xbps-install -S'
alias u='i; doas xbps-install -u xbps; doas xbps-install -u'
alias q='doas xbps-query -Rs'
alias r='doas xbps-remove -R'
#ls
alias ll='ls -l'
alias la='ls -a'
#battary
#alias bat='cat /sys/class/power_supply/BAT0/capacity'
#alias bat_status='cat /sys/class/power_supply/BAT0/status'
# Source the functions file relative to its location
if [ -f ~/.config/bash/.bash_functions ]; then
    . ~/.config/bash/.bash_functions
fi
#wifi
alias reswifi='doas sv restart wpa_supplicant dhcpcd'
#vim
alias vi='vim'
#firefox
alias firefox='(nohup firefox &>/dev/null) & exit'
#eclipse
alias eclipse='nohup SpringToolsForEclipse &>/dev/null & exit'
#intellij
alias intellij='nohup idea &>/dev/null & exit'
alias idea='nohup idea &>/dev/null & exit'
#visual-code
alias code='f(){ nohup code "$@" &>/dev/null & exit; }; f'
alias update-vscode='curl -L "https://code.visualstudio.com/sha/download?build=stable&os=linux-x64" | tar -xzf - -C ~/src/vscode --strip-components=1'
#dbeaver
alias update-dbeaver='curl -L "https://dbeaver.io/files/dbeaver-ce-latest-linux-x86_64.tar.gz" | tar -xzf - -C ~/src/database/dbeaver --strip-components=1'
alias db='nohup dbeaver &>/dev/null & exit'
#zathura
alias zathura='f(){ command zathura "$@" 2>/dev/null & disown; exit; }; f'
#dir size
alias size='du -sh'
#copy
alias copy='sh -c '\''cat -- "$@" | xclip -selection clipboard -in'\'' copy'
#antigravity
alias antigravity='nohup antigravity &>/dev/null & exit'
EOF
chmod +x ~/.config/bash/alias.sh
####################################################################################################
echo "==> Configuring ~/.bashrc file..."
touch ~/.bashrc
grep -qF 'PS1="\[\e[38;2;104;157;106m\]\u@\h:\[\e[0m\]\w$ \[\e[0m\]"' ~/.bashrc || sed -i '/^PS1='\''\[\\u@\\h \\W\]\\\$ '\''/s|.*|# &\nPS1="\\[\\e[38;2;104;157;106m\\]\\u@\\h:\\[\\e[0m\\]\\w$ \\[\\e[0m\\]"|' ~/.bashrc
if ! grep -qF '# start source alias.sh' ~/.bashrc; then
cat << 'EOF' >> ~/.bashrc

# start source alias.sh
if [ -f ~/.config/bash/alias.sh ]; then
    . ~/.config/bash/alias.sh
fi
EOF
fi
####################################################################################################
echo "==> Configuring ~/.bash_profile file..."
touch ~/.bash_profile
if ! grep -qF '# Update PATH' ~/.bash_profile; then
cat << 'EOF' >> ~/.bash_profile

# Update PATH
export VSCODE_HOME=~/src/vscode
export ECLIPSE_HOME=~/src/java/ide/eclipse
export DBEAVER_HOME=~/src/database/dbeaver
export JAVA_HOME=~/src/java/jdk/jdk-25.0.5.1
export JRE_HOME=$JAVA_HOME
export ANTIGRAVITY_HOME=~/src/ai/antigravity
export NODE_HOME=~/src/js/node/node-v26.15.1-linux-x64
export DOTNET_HOME=~/src/dotnet/dotnet-10.0.405
export GO_HOME=~/src/golang/go
export PATH=$VSCODE_HOME/bin:$ECLIPSE_HOME:$DBEAVER_HOME:$JAVA_HOME/bin:$JRE_HOME:$ANTIGRAVITY_HOME:$NODE_HOME/bin:$DOTNET_HOME:$GO_HOME/bin:$PATH
EOF
fi
####################################################################################################
echo "==> Configuring /etc/X11/xorg.conf.d/30-keyboard.conf file..."
sudo mkdir -p /etc/X11/xorg.conf.d/
sudo tee /etc/X11/xorg.conf.d/30-keyboard.conf << 'EOF'
Section "InputClass"
  Identifier "keyboard-all"
  Driver "evdev"
  MatchIsKeyboard "on"
  Option "XkbLayout" "us,ara"
  Option "XkbModel" "pc104"
  Option "XkbOptions" "grp:caps_toggle"
EndSection
EOF
####################################################################################################
echo "==> Configuring doas by adding doas.conf file to /etc dir..."
[ ! -f /etc/doas.conf ] && echo "permit nopass $USER as root" | sudo tee /etc/doas.conf > /dev/null
echo "==> doas.conf added!"
####################################################################################################
echo "==> Starting services..."
####################################################################################################
echo "==> Start docker service..."

sudo usermod -aG docker $USER

if [ ! -L /var/service/docker ] && [ ! -d /var/service/docker ]; then
    echo "==> Enabling docker service..."
    sudo ln -s /etc/sv/docker /var/service/
else
    echo "==> docker service already enabled, skipping."
fi


echo "==> Wait for Docker daemon to be ready..."
until sudo docker info >/dev/null 2>&1; do
    sleep 1
done

echo "==> Start Setup Docker Containers!"

mkdir -p ~/src/docker/databases/mysql
mkdir -p ~/src/docker/databases/postgresql

cd ~/src/docker

echo "==> Generating MySQL compose file..."
cat << 'EOF' > mysql.yml
services:
  mysql-db:
    image: mysql:8.4.11
    container_name: mysql-db
    hostname: mysql-db
    restart: unless-stopped
    ports:
      - "3306:3306"
      - "33060:33060"
    environment:
      MYSQL_ROOT_PASSWORD: "admin@123"
    volumes:
      - ./databases/mysql:/var/lib/mysql
EOF

echo "==> Generating PostgreSQL compose file..."
cat << 'EOF' > postgresql.yml
services:
  postgres-db:
    image: postgres:17.11
    container_name: postgres-db
    hostname: postgres-db
    restart: unless-stopped
    ports:
      - "5432:5432"
    environment:
      POSTGRES_USER: "postgres"
      POSTGRES_PASSWORD: "admin@123"
    volumes:
      - ./databases/postgresql:/var/lib/postgresql/data
EOF

#echo "==> Starting MySQL container (if not already running)..."
#sudo docker compose -f mysql.yml up -d

echo "==> Starting PostgreSQL container (if not already running)..."
sudo docker compose -f postgresql.yml up -d
echo "==> Docker Setup Done!"
####################################################################################################
echo "==> Start dbus service..."

# 1. Enable dbus service if not already enabled
if [ ! -L /var/service/dbus ] && [ ! -d /var/service/dbus ]; then
    echo "==> Enabling dbus runit service..."
    sudo ln -s /etc/sv/dbus /var/service/
else
    echo "==> dbus service already enabled, skipping."
fi
# 2. Set XDG_CONFIG_HOME fallback
: "${XDG_CONFIG_HOME:=${HOME}/.config}"
# 3. Create PipeWire config directory safely
mkdir -p "${XDG_CONFIG_HOME}/pipewire/pipewire.conf.d"
# 4. Symlink WirePlumber config only if the link/file does not already exist
PIPEWIRE_CONF_TARGET="${XDG_CONFIG_HOME}/pipewire/pipewire.conf.d/10-wireplumber.conf"
if [ ! -e "${PIPEWIRE_CONF_TARGET}" ] && [ ! -L "${PIPEWIRE_CONF_TARGET}" ]; then
    echo "==> Linking WirePlumber config for PipeWire..."
    ln -s /usr/share/examples/wireplumber/10-wireplumber.conf "${PIPEWIRE_CONF_TARGET}"
else
    echo "==> WirePlumber config link already present, skipping."
fi
####################################################################################################
echo "==> Setup complete! Log out or run 'source ~/.bashrc' to finish."
