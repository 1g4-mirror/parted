#include <config.h>
#include <unistd.h>

#include <check.h>

#include <parted/parted.h>

#include "common.h"
#include "progname.h"

static char* temporary_disk;

static void
create_disk (void)
{
        temporary_disk = _create_disk (get_sector_size () * 4 * 10 * 1024);
        ck_assert_msg(temporary_disk != NULL, "Failed to create temporary disk");
}

static void
destroy_disk (void)
{
        unlink (temporary_disk);
        free (temporary_disk);
}

/* TEST: Test the mac disklabel's partition naming function with spaces */
START_TEST (test_mac_name_spaces)
{
        PedDevice* dev = ped_device_get (temporary_disk);
        if (dev == NULL)
                return;

        PedDisk* disk = _create_disk_label (dev, ped_disk_type_get ("mac"));
        PedConstraint* constraint = ped_constraint_any (dev);
        PedPartition *part = ped_partition_new (disk, PED_PARTITION_NORMAL,
            ped_file_system_type_get("ext4"), 2048, 4096);
        ck_assert_msg(ped_partition_set_name(part, " ") == 1, "No name feature support");
	ped_disk_add_partition (disk, part, constraint);
	int num = part->num;
        ped_disk_commit (disk);
        ped_constraint_destroy (constraint);

        // Check name to confirm it is the expected value
        part = ped_disk_get_partition (disk, num);
        ck_assert_msg(strcmp(ped_partition_get_name(part), "") == 0, "Incorrect partition name");

        ped_disk_destroy (disk);
        ped_device_destroy (dev);
}
END_TEST

/* TEST: Test the mac disklabel's partition naming function with a name */
START_TEST (test_mac_name_normal)
{
        PedDevice* dev = ped_device_get (temporary_disk);
        if (dev == NULL)
                return;

        PedDisk* disk = _create_disk_label (dev, ped_disk_type_get ("mac"));
        PedConstraint* constraint = ped_constraint_any (dev);
        PedPartition *part = ped_partition_new (disk, PED_PARTITION_NORMAL,
            ped_file_system_type_get("ext4"), 2048, 4096);
        ck_assert_msg(ped_partition_set_name(part, "user part") == 1, "No name feature support");
	ped_disk_add_partition (disk, part, constraint);
	int num = part->num;
        ped_disk_commit (disk);
        ped_constraint_destroy (constraint);

        // Check name to confirm it is the expected value
        part = ped_disk_get_partition (disk, num);
        ck_assert_msg(strcmp(ped_partition_get_name(part), "user part") == 0, "Incorrect partition name");

        ped_disk_destroy (disk);
        ped_device_destroy (dev);
}
END_TEST

int
main (int argc, char **argv)
{
        set_program_name (argv[0]);
        int number_failed;
        Suite* suite = suite_create ("Partition Names");
        TCase* tcase_mac_name = tcase_create ("Mac Partition Name");

        /* Fail when an exception is raised */
        ped_exception_set_handler (_test_exception_handler);

        tcase_add_checked_fixture (tcase_mac_name, create_disk, destroy_disk);
        tcase_add_test (tcase_mac_name, test_mac_name_spaces);
        tcase_add_test (tcase_mac_name, test_mac_name_normal);
        suite_add_tcase (suite, tcase_mac_name);

        SRunner* srunner = srunner_create (suite);
        srunner_run_all (srunner, CK_VERBOSE);

        number_failed = srunner_ntests_failed (srunner);
        srunner_free (srunner);

        return (number_failed == 0) ? EXIT_SUCCESS : EXIT_FAILURE;
}
