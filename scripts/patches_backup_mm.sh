#!/bin/bash

# - save all mm/linux.git commits that not in torvalds/linux.git/master as
#   patches
# - show and save a list of the full DAMON patches
# - show and save the list of DAMON patches that are reviewed by SJ.

set -e

bindir=$(dirname "$0")
damon_hack_dir=$(realpath "${bindir}/../")
linux_dir=$(realpath "${bindir}/../../linux")
mm_next_summary=$(realpath \
	"${bindir}/../../lazybox/linux_hack/mm_next_summary.py")

mm_next_patches_dir=${damon_hack_dir}/patches/mm
summary_dir=${mm_next_patches_dir}/summary

commit_info_json="${summary_dir}/commits_info.json"
if [ -e "$commit_info_json" ]
then
	old_info_exist="true"
else
	old_info_exist="false"
fi

if [ "$old_info_exist" = "true" ]
then
	old_info=$(mktemp old_mm_info_XXXXX)
	cp "${summary_dir}/commits_info.json" "$old_info"
fi

if ! git -C "$bindir" rm -r "$mm_next_patches_dir"
then
	echo "git rm -r "$mm_next_patches_dir" fail; maybe first run"
fi

mkdir -p "$summary_dir"

# save mm patches for backup.  This might not needed later...
"$mm_next_summary" --linux_dir "$linux_dir" \
	--export_info "${summary_dir}/commits_info.json" \
	--save_patches "$mm_next_patches_dir" > /dev/null

# save brief summary of review status.
"$mm_next_summary" --linux_dir "$linux_dir" \
	--import_info "${summary_dir}/commits_info.json" \
	--filter allow subsystem DAMON \
	--filter allow subsystem "MEMORY MANAGEMENT - DAMON" \
	> "${summary_dir}/summary"

# save the summary with full patches list.
"$mm_next_summary" --linux_dir "$linux_dir" \
	--import_info "${summary_dir}/commits_info.json" \
	--filter allow subsystem DAMON \
	--filter allow subsystem "MEMORY MANAGEMENT - DAMON" \
	--full_commits_list > "${summary_dir}/commits_list"

# save the summary for patches not authored by SJ but not reviewed by SJ.
"$mm_next_summary" --linux_dir "$linux_dir" \
	--import_info "${summary_dir}/commits_info.json" \
	--filter reject author "SeongJae Park <sj@kernel.org>" \
	--filter reject author "SJ Park <sj@kernel.org>" \
	--filter reject reviewer "SeongJae Park <sj@kernel.org>" \
	--filter reject reviewer "SJ Park <sj@kernel.org>" \
	--filter allow subsystem DAMON \
	--filter allow subsystem "MEMORY MANAGEMENT - DAMON" \
	--full_commits_list > "${summary_dir}/sj_to_review"

if [ "$old_info_exist" = "true" ]
then
	# save diff of the patches.
	"$mm_next_summary" --linux_dir "$linux_dir" \
		--import_info "${summary_dir}/commits_info.json" \
		--filter allow subsystem DAMON \
		--filter allow subsystem "MEMORY MANAGEMENT - DAMON" \
		--diff_old "$old_info" --list_changed_commits \
		> "${summary_dir}/changes_from_last_update"

	rm "$old_info"
fi

git -C "$bindir" add "$mm_next_patches_dir"
git -C "$bindir" commit -s -m "patches/mm: update

This is generated via $(basename "$0").

Original assembled trees are below.

- for-next-fixes: $(git -C "$linux_dir" describe --long mm/for-next-fixes)
- for-next: $(git -C "$linux_dir" describe --long mm/for-next)"

if [ "$old_info_exist" = "true" ]
then
	echo
	echo "Changes from last update"
	echo "========================"
	echo
	cat "${summary_dir}/changes_from_last_update"
fi

echo
echo "DAMON patches review stat"
echo "========================="
echo
cat "${summary_dir}/summary"
echo
echo "# for full info, read ${summary_dir}/commits_list"

echo
echo "SJ to review"
echo "============"
echo
cat "${summary_dir}/sj_to_review"
