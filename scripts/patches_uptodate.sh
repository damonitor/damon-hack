#!/bin/bash

if [ $# -ne 1 ]
then
	echo "Usage: $0 <patch queue>"
	echo
	echo "E.g., $0 hack"
	exit 1
fi

bindir=$(dirname "$0")
patch_queue="$1"

branch="unknown"
case "$patch_queue" in
	"hack"|"for-next"|"for-next-fixes")
		branch="damon-${patch_queue}"
		;;
	"mm/for-next"|"mm/for-next-fixes")
		branch="$patch_queue"
		;;
	*)
		;;
esac
if [ "$branch" = "unknown" ]
then
	echo "Unknown patches queue"
	exit 1
fi

if ! git -C "$bindir" ls-files --error-unmatch -- \
	"../patches/${patch_queue}/series" &> /dev/null
then
	echo "not created"
	exit 1
fi

commit_prefix="patches/${patch_queue}: "
assembled_tree_description=$(
	git -C "$bindir" log -42 --pretty=%b --grep "^$commit_prefix" | \
	grep "^Assembled tree:" | head -n 1 | awk '{print $3}')
assembled_tree=$(git rev-parse "${assembled_tree_description}^{commit}")

linux_head="$(git rev-parse "$branch")"
if [ "$assembled_tree" = "$linux_head" ]
then
	echo "up to date"
	exit 0
fi

echo "not up to date"
exit 1
