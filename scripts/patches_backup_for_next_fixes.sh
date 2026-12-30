#!/bin/bash

bindir=$(dirname $0)

if "$bindir/patches_uptodate.sh" "for-next-fixes" > /dev/null
then
	echo "for-next-fixes patch queue is already up to date."
	exit 1
fi

dest_dir_rel="patches/for-next-fixes"
dest_dir=$(realpath "$bindir/../${dest_dir_rel}")
base="damon-for-next-fixes-baseline"
tip="damon-for-next-fixes"

commits="${base}..${tip}"

commit_msg="${dest_dir_rel}: update

Assembled tree: $(git describe --long "${tip}")

Update the patches queue using patches_backup_for_next.sh."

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
git -C "$bindir" commit -s -m "$commit_msg"

echo
echo "Done.  Diffstat is like below:"
echo
diff=$(git -C "$bindir" diff HEAD^.. --stat)
echo "$diff"

nr_series_lines=$(wc -l "$dest_dir/series" | awk '{print $1}')
echo "nr_patches: $((nr_series_lines - 1))"
