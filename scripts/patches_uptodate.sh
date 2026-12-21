#!/bin/bash

bindir=$(dirname "$0")

commit_prefix="unknown"
branch_name=$(git rev-parse --abbrev-ref HEAD)
if [ "$branch_name" = "damon-hack" ]
then
	commit_prefix="patches/hack: "
elif [ "$branch_name" = "damon/next" ]
then
	commit_prefix="patches/next: "
fi

if [ "$commit_prefix" = "unknown" ]
then
	echo "should be on damon-hack or damon/next"
	exit 1
fi

assembled_tree_description=$(
	git -C "$bindir" log -42 --pretty=%b --grep "^$commit_prefix" | \
	grep "^Assembled tree:" | head -n 1 | awk '{print $3}')
assembled_tree=$(git rev-parse "${assembled_tree_description}")
linux_head="$(git rev-parse HEAD)"
if [ "$assembled_tree" = "$linux_head" ]
then
	echo "up to date"
	exit 0
fi

echo "not up to date"
exit 1
