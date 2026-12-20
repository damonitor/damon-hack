#!/bin/bash

echo "ensure gpg password"
bindir=$(dirname "$0")
"$bindir/ensure_gpg_password.sh"

echo "push linux branches"

git fetch linus

remote="sj"
echo
echo "$remote"
echo
git push "$remote" damon-baseline --force
git push "$remote" damon-hack --force
git push "$remote" damon/next --force
git push "$remote" linus/master:master
git push "$remote" mm.akpm/mm-new:refs/heads/mm-new --force
git push "$remote" mm.akpm/mm-unstable:refs/heads/mm-unstable --force
git push "$remote" mm.akpm/mm-stable:refs/heads/mm-stable --force
git push "$remote" damon-for-next --force
git push "$remote" damon-for-next-fixes --force
git push "$remote" mm/for-next:refs/heads/mm-for-next --force
git push "$remote" mm/for-next-fixes:refs/heads/mm-for-next-fixes --force

remote="sj.gh"
echo
echo "$remote"
echo
git push "$remote" damon-baseline --force
git push "$remote" damon-hack --force
git push "$remote" damon/next --force
git push "$remote" linus/master:master
git push "$remote" mm.akpm/mm-new:refs/heds/mm-new --force
git push "$remote" mm.akpm/mm-unstable:refs/heads/mm-unstable --force
git push "$remote" mm.akpm/mm-stable:refs/heads/mm-stable --force
git push "$remote" damon-for-next --force
git push "$remote" damon-for-next-fixes --force
git push "$remote" mm/for-next:refs/heads/mm-for-next --force
git push "$remote" mm/for-next-fixes:refs/heads/mm-for-next-fixes --force

remote="damon.gh"
echo
echo "$remote"
echo
git push "$remote" damon-baseline:baseline --force
git push "$remote" damon-hack:hack --force
git push "$remote" damon/next:next --force
git push "$remote" linus/master:master
git push "$remote" mm.akpm/mm-new:refs/heads/mm-new --force
git push "$remote" mm.akpm/mm-unstable:refs/heads/mm-unstable --force
git push "$remote" mm.akpm/mm-stable:refs/heads/mm-stable --force
git push "$remote" damon-for-next:refs/heads/for-next --force
git push "$remote" damon-for-next-fixes:refs/heds/for-next-fixes --force
git push "$remote" mm/for-next:refs/heads/mm-for-next --force
git push "$remote" mm/for-next-fixes:refs/heads/mm-for-next-fixes --force

remote="damon"
echo
echo "$remote"
echo

git push "$remote" damon-baseline:baseline --force
git push "$remote" damon-hack:hack --force
git push "$remote" linus/master:refs/heads/master
git push "$remote" mm/for-next:refs/heads/mm-for-next --force
git push "$remote" mm/for-next-fixes:refs/heads/mm-for-next-fixes --force

extra_version=$(git show refs/heads/damon-for-next:Makefile | \
	grep "EXTRAVERSION = " | awk '{print $3}' | awk -F"-rc" '{print $2}')
# Starting from rc6, avoid force-push
if [ "$extra_version" -gt 5 ]
then
	force_push="false"
else
	force_push="true"
fi

if [ "$force_push" = "true" ]
then
	git push "$remote" refs/heads/damon-for-next:for-next --force
	git push "$remote" refs/heads/damon-for-next-fixes:for-next-fixes --force
else
	git push "$remote" refs/heads/damon-for-next:for-next
	git push "$remote" refs/heads/damon-for-next-fixes:for-next-fixes
fi

echo
"$bindir/push_damon_hack.sh"
