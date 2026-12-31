#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0

import argparse
import os
import subprocess

def get_rc_version(linux_dir):
    git_cmd = ['git', '-C', linux_dir]
    res = subprocess.run(git_cmd +
                         ['show', 'refs/heads/damon-for-next:Makefile'],
                         capture_output=True, text=True)
    force_push = True
    for line in res.stdout.split('\n'):
        if not line.startswith('EXTRAVERSION = '):
            continue
        fields = line.split()
        if len(fields) < 3:
            return None
        extra_version = line.split()[2]
        return int(extra_version[len('-rc'):])
    return None

def pr_cmd(words):
    to_print = []
    for w in words:
        if ' ' in w:
            w = '"%s"' % w
        to_print.append(w)
    print(' '.join(to_print))

def git_push(linux_dir, remote, branch, dryrun, rc_version, do_force):
    dst_branch = branch

    if remote in ['damon', 'damon.gh']:
        if dst_branch.startswith('damon-'):
            dst_branch = dst_branch[len('damon-'):]
    if dst_branch.startswith('mm/'):
        dst_branch=dst_branch[len('mm/'):]
        dst_branch='mm-%s' % dst_branch
    if branch.startswith('torvalds/'):
        dst_branch=dst_branch[len('torvalds/'):]

    dst_branch='refs/heads/%s' % dst_branch

    force_push = True
    if branch in [
            'damon-for-next-fixes-baseline',
            'damon-for-next-fixes',
            'damon-for-next-baseline',
            'damon-for-next',
            ] and do_force is False:
        force_push = rc_version is not None and rc_version < 6

    git_cmd = ['git', '-C', linux_dir]
    cmd = git_cmd + ['push', remote, '%s:%s' % (branch, dst_branch)]
    if force_push is True:
        cmd += ['--force']
    pr_cmd(cmd)
    if dryrun is True:
        return
    subprocess.run(cmd)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--dry', action='store_true',
                        help='dry run')
    parser.add_argument('--linux_dir', metavar='<dir>', default='./',
                        help='linux local linux_dirdir')
    parser.add_argument('--force', action='store_true',
                        help='force-push')
    args = parser.parse_args()

    bindir = os.path.dirname(os.path.realpath(__file__))

    if args.dry is False:
        subprocess.run([os.path.join(bindir, 'ensure_gpg_password.sh')])
        subprocess.run(['git', '-C', args.linux_dir, 'fetch', 'torvalds'])

    rc_version = get_rc_version(args.linux_dir)

    for remote in ['sj', 'sj.gh', 'damon', 'damon.gh']:
        print()
        print(remote)
        print()
        for branch in ['damon-hack-baseline',
                       'damon-hack',
                       'damon-for-next-fixes-baseline',
                       'damon-for-next-fixes',
                       'damon-for-next-baseline',
                       'damon-for-next',
                       'mm/for-next-fixes',
                       'mm/for-next',
                       'torvalds/master']:
            git_push(args.linux_dir, remote, branch, args.dry, rc_version,
                     args.force)

    print()
    print('push damon-hack')
    print()

    git_cmd = ['git', '-C', bindir]
    result = subprocess.run(git_cmd + ['remote'], capture_output=True,
                            text=True)
    for remote in result.stdout.strip().split('\n'):
        cmd = git_cmd + ['push', remote, 'master']
        pr_cmd(cmd)
        if args.dry is False:
            subprocess.run(cmd)

if __name__ == '__main__':
    main()
