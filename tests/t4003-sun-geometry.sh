#!/bin/sh
# A SUN disklabel whose geometry differs from the device's but covers it
# exactly must be read without a question, also in script mode

# Copyright (C) 2026 Free Software Foundation, Inc.

# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 3 of the License, or
# (at your option) any later version.

# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.

# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.

. "${srcdir=.}/init.sh"; path_prepend_ ../parted $srcdir
ss=$sector_size_

n_sectors=2000 # number of sectors
dev=sun-disk-file
# create an empty file as a test disk
dd if=/dev/zero of=$dev bs=$ss count=$n_sectors 2> /dev/null || fail=1

# label the test disk as a sun disk, with one partition
parted -s $dev mklabel sun mkpart ext2 0 1023s > out 2>&1 || fail=1
compare /dev/null out || fail=1

# 2 tracks of 10 sectors: 100 cylinders cover the 2000 sectors exactly
sun-geometry $dev 2 10 100 || fail=1

parted -m -s $dev u s p > out 2>&1 || fail=1
grep ':sun:' out || { cat out; fail=1; }
grep '^1:' out || { cat out; fail=1; }

Exit $fail
