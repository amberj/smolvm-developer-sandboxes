#!/bin/bash

################################
# START OF INPUT CONFIGURATION #
################################

PROJECT_DIR=/Users/amberj/Insync/me.jain1989@gmail.com/me.jain1989_OneDrive/A/projects

##############################
# END OF INPUT CONFIGURATION #
##############################

SECTION_START=$SECONDS

SCRIPT_PATH=$(which sb.sh)
SANDBOX_DIR_PATH=$(dirname "$SCRIPT_PATH")
echo "$DIR_PATH"

if [ -z "$1" ]; then
  echo "Error! Usage: ./sb.sh <project-name>"
  echo "Exiting..."
  exit 1
fi

if [ -d "$PROJECT_DIR/$1" ]; then
  echo "ERROR!"
  echo "Directory '$PROJECT_DIR/$1' already exists."
  echo "Exiting..."
  exit 1
fi

# TBD Check if VM exists with this name; If yes, then how to handle?

cd $PROJECT_DIR
mkdir "$1"
cd "$1"
#cp ~/.codex/auth.json ./
touch preliminary-spec.md
open -a "MacDown 3000" preliminary-spec.md

cp $SANDBOX_DIR_PATH/Smolfile ./

echo ">>>>>>>>>>>>> smolvm machine create START"
smolvm machine create --ssh-agent "$1" -s Smolfile
echo ">>>>>>>>>>>>> smolvm machine create DONE"
smolvm machine start --name "$1"
echo ">>>>>>>>>>>>> smolvm machine create STARTED"

#################################################################
# Create vm.sh to access interactive terminal of vm again later #
#################################################################
echo "smolvm machine stop --name $1" > ./vm.sh
echo "smolvm machine start --name $1" >> ./vm.sh
#echo "smolvm machine exec --name $1 -it -- /bin/sh" >> ./vm.sh

printf 'smolvm machine exec --name %s -it -- env TERM=xterm-256color COLUMNS=$(tput cols) LINES=$(tput lines) /bin/bash -c '\''stty rows $LINES cols $COLUMNS 2>/dev/null ; cd /app && codex --dangerously-bypass-approvals-and-sandbox ; exec /bin/bash'\''\n' "$1" >> ./vm.sh

chmod ugo+rx ./vm.sh

##############################################################
# Create rm-vm.sh to delete the vm with name of this project #
#################################################################
echo "smolvm machine rm $1" > ./rm-vm.sh
chmod ugo+rx ./rm-vm.sh

echo
echo
elapsed_time=$((SECONDS - SECTION_START))
echo "VM ready in: ${elapsed_time} seconds"
osascript -e "display notification \"VM ready in $elapsed_time seconds!\" with title \"$1 (New Project)\""


echo "========== LOADING VM TERMINAL NOW =========="
#smolvm machine exec --name "$1" -it -- /bin/bash
# The above command is replaced with below command to set settings to make sure that running codex does not shows blank screen: https://claude.ai/share/2b4412af-0019-4e54-992f-b20fa9e036a4
smolvm machine exec --name "$1" -it -- \
  env TERM=xterm-256color COLUMNS=$(tput cols) LINES=$(tput lines) \
  /bin/bash -c 'stty rows $LINES cols $COLUMNS 2>/dev/null ; cd /app && codex --dangerously-bypass-approvals-and-sandbox ; exec /bin/bash'