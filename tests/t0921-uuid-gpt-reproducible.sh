#!/bin/sh

# Test reproducible GPT creation using disk_uuid and uuid commands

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

. "${srcdir=.}/init.sh"; path_prepend_ ../parted

require_512_byte_sector_size_

sha256sum --version >/dev/null 2>&1 || skip_ "sha256sum is required for this test"

dev=loop-file

# create zeroed image
truncate --size 50MiB "$dev" || fail=1

# create gpt label, two partition, and set all UUIDs
parted --script "$dev" mklabel gpt \
       disk_uuid "d812fb48-9902-49a1-856a-eee66da8b826" || fail=1
parted --script "$dev" mkpart "test1" ext4 2048s 10239s \
       uuid 1 "7b492910-2456-4e62-80aa-0d877df63323" || fail=1
parted --script "$dev" mkpart "test2" ext4 10240s 20479s \
       uuid 2 "207d63b5-f9ec-4240-aa00-2fce00656723" || fail=1

# verify exact sha256 checksum for reproducible builds
sha256sum "$dev" > out || fail=1
echo "837f295e07a0f0333b142ceb3f6a94d67c7312862615ebd272941c6ad3eb4cdd  $dev" > exp || fail=1
compare exp out || fail=1

Exit $fail
