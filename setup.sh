################################################################################
## install neccesary packages
pacman -S --needed git
################################################################################

################################################################################
## git clone repo and all of the resources
git pull https://github.com/rassawyer/.scripts.git
################################################################################

################################################################################
## check if neccesary directories exist, create them if they do not
if [ -d "$HOME/.config" ]; then
	echo "Backing up .config"
	mv "$HOME/.config" "$HOME/.config_$(date +%Y%m%d_%H%M%S).bak"
	echo "Deleting .config"
	rm -rf "$HOME/.config"
fi

if [ ! -L "$HOME/.config" ]; then
    echo "Creating symlink for ~/.config"
    ln -s "$HOME/.scripts/dotFiles" "$HOME/.config"
fi
################################################################################

################################################################################
## Create symlinks for the zsh config files.
ln -sf "$HOME/.scripts/dotFiles/zshenv" "$HOME/.zshenv"
################################################################################

################################################################################
## Move scripts that set local IP variables into place
cp Set_IP_ENV.sh /etc/NetworkManager/dispatcher.d/Set_IP_ENV.sh
cp update_local_ip.sh /usr/local/bin/update_local_ip.sh

## How it works: on network change, NetworkManager calls dispatchers. That
# dipatcher runs the script Set_IP_ENV.sh, which in turn calls the scrip
# update_local_ip.sh. That script creates one or two small files, depending on 
# the number of active network connections, which consist of simply an export
# command, that export an env with the current local IP. This env can then be 
# added to the current environment by sourcing these files. The script that 
# creates them, also sets them as world readable, so that they can be sourced
# without sudo.

################################################################################

################################################################################
## setup Android build utilities and directories
curl https://storage.googleapis.com/git-repo-downloads/repo > $HOME/.scripts/repo
chmod a+x "$HOME/.scripts/repo"
################################################################################
