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
if [ "$?" -ne 0 ]
then
	echo "assembled tree is not found"
	exit 1
fi
git reset --hard "$assembled_tree"
