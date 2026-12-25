#!/bin/bash
# SPDX-License-Identifier: GPL-2.0

set -e

if [ $# -ne 1 ]
then
	echo "Usage: $0 <baseline>"
	echo
	echo "E.g., $0 damon-for-next-fixes-baseline"
	exit 1
fi

baseline=$1
bindir=$(dirname "$0")

work_branch="damon-for-next-fixes"
old_baseline="${work_branch}-baseline"

start_marker="=== damon/for-next-fixes ==="
end_marker="=== damon/for-next-fixes end ==="
marker_search_range="damon-hack-baseline..damon-hack"

branch=$(git rev-parse --abbrev-ref HEAD)
if [ ! "$branch" = "$work_branch" ]
then
	echo "Should be on ${work_branch} branch"
	exit 1
fi

if ! to_pick_start=$("${bindir}/commit_of_subject.sh" \
	"$start_marker" "$marker_search_range")
then
	echo "pickup start point search fail"
	exit 1
fi

if ! to_pick_end=$("${bindir}/commit_of_subject.sh" \
	"$end_marker" "$marker_search_range")
then
	echo "pickup end point search fail"
	exit 1
fi

echo "make backup branch"
backup_branch="${work_branch}.old"
git branch "$backup_branch" "$work_branch"

echo "reset to $baseline"
git reset --hard "$baseline"

echo "cherry-pick ${to_pick_start}..${to_pick_end}^"
if ! git cherry-pick "${to_pick_start}..${to_pick_end}^"
then
	echo "cherry-pick fail"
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

echo "force-update baseline and remove backup"
git branch --force "$old_baseline" "$baseline"
git branch -D "$backup_branch"
