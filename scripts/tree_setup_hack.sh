#!/bin/bash
# SPDX-License-Identifier: GPL-2.0

set -e

if [ $# -ne 1 ]
then
	echo "Usage: $0 <baseline>"
	echo
	echo "E.g., $0 damon-hack-baseline"
	exit 1
fi

baseline=$1
bindir=$(dirname "$0")

if ! "$bindir/patches_hack_uptodate.sh"
then
	echo "Patches queue is not up to date."
	exit 1
fi

git branch damon-hack.old damon-hack
git reset --hard "$baseline"

if ! to_pick_end=$("${bindir}/commit_of_subject.sh" \
	"==== squash-merge other mm patches ====" \
	"damon-hack-baseline..damon-hack.old")
then
	echo "other mm patches squash start point search fail"
	exit 1
fi

if ! git cherry-pick "damon-hack-baseline..${to_pick_end}"
then
	echo "before-mm patches merge fail"
	exit 1
fi

if ! "$bindir/squash_merge.sh" "mm/for-next-fixes"
then
	echo "mm/for-next-fixes squash-merge fail"
	exit 1
fi
if ! "$bindir/squash_merge.sh" "mm/for-next"
then
	echo "mm/for-next squash-merge fail"
	exit 1
fi

if ! to_pick_start=$("${bindir}/commit_of_subject.sh" \
	"=== hotfix review ===" \
	"damon-hack-baseline..damon-hack.old")
then
	echo "hotfix review start point search fail"
	exit 1
fi

if ! git cherry-pick "${to_pick_start}^..damon-hack.old"
then
	echo "remaining patches cherry-pick fail"
	exit 1
fi

git branch --force damon-hack-baseline "$baseline"
git branch -D damon-hack.old
