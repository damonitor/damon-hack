#!/bin/bash
# SPDX-License-Identifier: GPL-2.0

if [ $# -ne 2 ]
then
	echo "Usage: <subject> <commits>"
	echo
	echo "E.g., $0 \"=== damon/for-next ===\" -500"
	exit 1
fi

subject=$1
commits=$2

for commit in $(git log "$commits" --pretty=%H)
do
	commit_subject=$(git log -1 "$commit" --pretty=%s)
	if [ "$commit_subject" = "$subject" ]
	then
		echo $commit
		exit
	fi
done
exit 1
