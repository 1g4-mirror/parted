#!/bin/sh

# Test disk_uuid and uuid commands with GPT label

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

dev=loop-file

# create image
truncate --size 50MiB "$dev" || fail=1

# create gpt label and one partition
parted --script "$dev" mklabel gpt > out 2>&1 || fail=1
parted --script "$dev" mkpart "test1" ext4 10% 20% > out 2>&1 || fail=1

# set disk uuid and partition uuid
parted --script "$dev" disk_uuid "351df77b-cfce-40fe-8fb2-3fb09ea36b4f" || fail=1
parted --script "$dev" uuid 1 "f92e01b5-be06-4e95-8957-e97db3be2db1" || fail=1

# print with json format (without replacing UUIDs since they are deterministic)
parted --script --json "$dev" unit s print > out 2>&1 || fail=1

cat <<EOF > exp || fail=1
{
   "disk": {
      "path": "loop-file",
      "size": "102400s",
      "model": "",
      "transport": "file",
      "logical-sector-size": 512,
      "physical-sector-size": 512,
      "label": "gpt",
      "uuid": "351df77b-cfce-40fe-8fb2-3fb09ea36b4f",
      "max-partitions": 128,
      "partitions": [
         {
            "number": 1,
            "start": "10240s",
            "end": "20479s",
            "size": "10240s",
            "type": "primary",
            "type-uuid": "0fc63daf-8483-4772-8e79-3d69d8477de4",
            "uuid": "f92e01b5-be06-4e95-8957-e97db3be2db1",
            "name": "test1"
         }
      ]
   }
}
EOF

# remove full path of device from actual output
mv out o2 && sed "s,\"/.*/$dev\",\"$dev\"," o2 > out || fail=1

# check for expected output
compare exp out || fail=1

# test invalid UUIDs
parted --script "$dev" disk_uuid "invalid-uuid" && fail=1
parted --script "$dev" disk_uuid "00000000-0000-0000-0000-000000000000" && fail=1
parted --script "$dev" uuid 1 "invalid-uuid" && fail=1
parted --script "$dev" uuid 1 "00000000-0000-0000-0000-000000000000" && fail=1

# test non-existent partition
parted --script "$dev" uuid 2 "704cee3d-3d76-4450-8ed7-3b283325a526" && fail=1

# test unsupported label (msdos)
dev_msdos=loop-msdos
truncate --size 20MiB "$dev_msdos" || fail=1
parted --script "$dev_msdos" disk_uuid "67261cd9-da45-437e-a57c-c2250d0a1aa1" && fail=1
parted --script "$dev_msdos" mklabel msdos mkpart primary ext4 1MiB 5MiB || fail=1
parted --script "$dev_msdos" uuid 1 "14a812a3-0633-4069-bd19-79eb6f8fe8b1" && fail=1

Exit $fail
