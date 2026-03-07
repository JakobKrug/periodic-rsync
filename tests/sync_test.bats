#!/usr/bin/env bats
TEST_DIR="${BATS_TEST_DIRNAME}/.."

setup() {
    load "${BATS_TEST_DIRNAME}/libs/bats-support/load.bash"
    load "${BATS_TEST_DIRNAME}/libs/bats-assert/load.bash"
    load "${BATS_TEST_DIRNAME}/libs/bats-file/load.bash"

    # The rest of your setup...
    mkdir -p /tmp/mock_source
    mkdir -p /tmp/mock_source2
    mkdir -p "${TEST_DIR}/test_dest"
    mkdir -p "${TEST_DIR}/test_dest2"
    echo "test_data" > /tmp/mock_source/data.zip
    echo "test_data2" > /tmp/mock_source2/data2.zip
    ssh-keygen -t rsa -N "" -f "${TEST_DIR}/private_key"
}

teardown() {
    docker rm -f bats-test-container || true
    rm -rf /tmp/mock_source /tmp/mock_source2
    rm -rf "${TEST_DIR}/test_dest" "${TEST_DIR}/test_dest2"
    rm -f "${TEST_DIR}/private_key"
}

@test "Container builds successfully" {
    run docker build -t periodic-rsync:test .
    [ "$status" -eq 0 ]
}

@test "Manual sync execution copies files correctly" {
    docker build --no-cache -t periodic-rsync:test .
    docker run -d --name bats-test-container \
        --cap-add=SYS_ADMIN \
        -v "${TEST_DIR}/test_dest:/data" \
        -v /tmp/mock_source:/mock_source:ro \
        -v "${TEST_DIR}/private_key:/tmp/private_key:ro" \
        -e SOURCE=/mock_source/ \
        -e CRON_TIMER="* * * * *" \
        periodic-rsync:test

    echo "Test Container Started"

    docker logs bats-test-container

    # Manually trigger the sync script
    run docker exec bats-test-container /bin/sh /sync-backups.sh
    echo "Error was: $output"
    [ "$status" -eq 0 ]

    # Verify the file exists in the destination
    [ -f "${TEST_DIR}/test_dest/data.zip" ]
}

@test "Multiple tasks sync files to separate destinations" {
    docker build --no-cache -t periodic-rsync:test .
    docker run -d --name bats-test-container \
        --cap-add=SYS_ADMIN \
        -v "${TEST_DIR}/test_dest:/data/task_1" \
        -v "${TEST_DIR}/test_dest2:/data/task_2" \
        -v /tmp/mock_source:/mock_source:ro \
        -v /tmp/mock_source2:/mock_source2:ro \
        -v "${TEST_DIR}/private_key:/tmp/private_key:ro" \
        -e TASK_1_SOURCE=/mock_source/ \
        -e TASK_1_DEST=/data/task_1/ \
        -e TASK_1_CRON_TIMER="* * * * *" \
        -e TASK_2_SOURCE=/mock_source2/ \
        -e TASK_2_DEST=/data/task_2/ \
        -e TASK_2_CRON_TIMER="* * * * *" \
        periodic-rsync:test

    echo "Test Container Started"

    docker logs bats-test-container

    # Manually trigger both sync tasks
    run docker exec bats-test-container /bin/sh /sync-backups.sh 1 /mock_source/ /data/task_1/
    echo "Task 1 output: $output"
    [ "$status" -eq 0 ]

    run docker exec bats-test-container /bin/sh /sync-backups.sh 2 /mock_source2/ /data/task_2/
    echo "Task 2 output: $output"
    [ "$status" -eq 0 ]

    # Verify files exist in their respective destinations
    [ -f "${TEST_DIR}/test_dest/data.zip" ]
    [ -f "${TEST_DIR}/test_dest2/data2.zip" ]
}