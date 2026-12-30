#!/bin/bash

damon_hack_baseline="damon-hack-baseline"

if [ $# -ne 1 ] && [ $# -ne 2 ]
then
	echo "Usage: $0 <commit message> [hack commit]"
	echo
	echo "e.g., $0 \"rebase on 7.5-rc1\" HEAD"
	exit 1
fi

bindir=$(dirname $0)
commit_msg=$1

if [ $# -eq 2 ]
then
	damon_hack_commit=$2
else
	damon_hack_commit="HEAD"
fi

if "$bindir/patches_hack_uptodate.sh" > /dev/null
then
	echo "Patches queue is already up to date."
	exit 1
fi

dest_dir=$(realpath "$bindir/../patches/hack")

commits="${damon_hack_baseline}..${damon_hack_commit}"

commit_msg="$commit_msg

Assembled tree: $(git describe --long $damon_hack_commit)"

echo "git-rm old patches"
git -C "$bindir" rm -r "$dest_dir" > /dev/null
mkdir -p "$dest_dir"

lbx_path=$(realpath "$bindir/../../lazybox")
patches_queue_py="$lbx_path/version_control/patches_queue.py"
if [ ! -x "$patches_queue_py" ]
then
	echo "$patches_queue_py not found"
	exit 1
fi

echo "generate new patches"
"$patches_queue_py" \
	--series "${dest_dir}/series" --commits "$commits" --repo ./ \
	> /dev/null

echo "commit new patches"
git -C "$bindir" add "$dest_dir"
git -C "$bindir" commit -s -m "patches/hack: $commit_msg"

echo
echo "Done.  Diffstat is like below:"
echo
diff=$(git -C "$bindir" diff HEAD^.. --stat)
echo "$diff"

nr_series_lines=$(wc -l "$bindir/../patches/hack/series" | awk '{print $1}')
echo "nr_patches: $((nr_series_lines - 1))"
