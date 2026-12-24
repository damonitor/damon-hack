#!/bin/bash

if [ $# -lt 1 ]
then
	echo "Usage: $0 <commit to merge>"
	exit 1
fi

tree=$1
if ! git merge --squash "$tree"
then
	echo "'git merge --squash $tree' failed"
	echo "What to do?"
	echo "1. Just exit."
	echo "2. Wait until you manually resolve it in another window."
	read -p "Enter the item number: " answer
	if [ "$answer" = "1" ]
	then
		exit 1
	fi
	echo "Please resolve the conflict, do 'git add', and"
	read -p "enter anything when it is done"
fi
log_file=$(mktemp log_file-XXXX)
echo "merge $tree" >> "$log_file"
echo >> "$log_file"
nr_logs=$(git rev-list --count HEAD.."$tree")
echo "Squash-add below ${nr_logs} commits from ${tree}." >> "$log_file"
echo >> "$log_file"
echo "'''" >> "$log_file"
cmd="git log HEAD..\"$tree\" --pretty=\"%H%n%s%n%an <%ae>%n%ad%n\""
echo "$cmd" >> "$log_file"
eval "$cmd" >> "$log_file"
echo "'''" >> "$log_file"

if ! git commit -s -F "$log_file"
then
	echo "Commit of squash-merge failed; maybe empty diff?"
	echo "What to do?"
	echo "1. Just fail-exit."
	echo "2. Wait until you manually investigate in another window."
	read -p "Enter the item number: " answer
	if [ "$answer" = "1" ]
	then
		exit 1
	fi
	read -p "Enter anything when the investigation is done: "
fi
rm "$log_file"
