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
	exit 1
fi
log_file=$(mktemp log_file-XXXX)
echo "merge $tree" >> "$log_file"
echo >> "$log_file"
nr_logs=$(git rev-list --count HEAD.."$tree")
echo "Squash-add below ${nr_logs} commits from ${tree}." >> "$log_file"
echo >> "$log_file"
git log HEAD.."$tree" --pretty="%H%n%s%n%an <%ae>%n%ad%n" >> \
	"$log_file"

git commit -s -m "$(cat "$log_file")"
rm "$log_file"
