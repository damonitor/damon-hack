#!/bin/bash
# SPDX-License-Identifier: GPL-2.0

bindir=$(dirname "$0")

for tree in hack for-next for-next-fixes
do
	echo "$tree"
	patches_dir="../patches/$tree"
	line=$(git -C "$bindir" log -1 --grep "Assembled tree: " \
		-- "$patches_dir" | grep "Assembled tree: ")
	echo "- patch queue:	$(echo "$line" | awk '{print $3}')"
	echo "- local tree:	$(git describe --long "damon-${tree}")"
	echo "- damon tree:	$(git describe --long "damon/${tree}")"
done

for tree in for-next for-next-fixes
do
	echo "mm/$tree"
	patches_dir="../patches/mm"
	line=$(git -C "$bindir" log -1 \
		--grep "Original assembled trees are below." \
		-- "$patches_dir" | grep "\- ${tree}: ")
	echo "- patch queue:	$(echo "$line" | awk '{print $3}')"
	echo "- mm tree:	$(git describe --long "mm/$tree")"
done
