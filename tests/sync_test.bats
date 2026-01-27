#!/usr/bin/env bats
TEST_DIR="${BATS_TEST_DIRNAME}/.."

setup() {
    load "${BATS_TEST_DIRNAME}/libs/bats-support/load.bash"
    load "${BATS_TEST_DIRNAME}/libs/bats-assert/load.bash"
    load "${BATS_TEST_DIRNAME}/libs/bats-file/load.bash"

    # The rest of your setup...
    mkdir -p /tmp/mock_source
    mkdir -p "${TEST_DIR}/test_dest"
    echo "test_data" > /tmp/mock_source/data.zip
    ssh-keygen -t rsa -N "" -f "${TEST_DIR}/private_key"
}

teardown() {
    docker rm -f bats-test-container || true
    rm -rf /tmp/mock_source
    rm -rf "${TEST_DIR}/test_dest"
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