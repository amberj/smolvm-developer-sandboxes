#!/bin/bash

#!/bin/bash

echo "!!! WARNING !!!"
echo "This will force delete all sandboxes on host without confirmation."
echo "Do you want to continue?"
read -p 'Type "DANGER" to continue: ' input

if [ "$input" = "DANGER" ]; then
    echo "Proceeding..."
    # Your logic here
else
    echo "Error: Wrong input!"
    echo "Exiting."
    exit 1
fi
smolvm machine ls --json | jq '.[].name' | xargs -I {} smolvm machine delete -f {}