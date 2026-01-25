#!/usr/bin/env bats
setup() {
    mkdir -p /tmp/mock_source
    mkdir -p $(pwd)/test_dest
    echo "test_data" > /tmp/mock_source/data.zip
    ssh-keygen -t rsa -N "" -f ./private_key
}

teardown() {
    docker rm -f bats-test-container || true
    rm -rf /tmp/mock_source
    rm -rf $(pwd)/test_dest
    rm -f ./private_key
}

@test "Container builds successfully" {
    run docker build -t periodic-rsync:test .
    [ "$status" -eq 0 ]
}

@test "Manual sync execution copies files correctly" {
    docker build -t periodic-rsync:test .
    docker run -d --name bats-test-container \
        -v $(pwd)/test_dest:/data \
        -v /tmp/mock_source:/mock_source:ro \
        -v $(pwd)/private_key:/tmp/private_key:ro \
        -e SOURCE=/mock_source/ \
        -e CRON_TIMER="* * * * *" \
        periodic-rsync:test

    # Manually trigger the sync script
    run docker exec bats-test-container /usr/local/bin/sync-backups.sh
    [ "$status" -eq 0 ]

    # Verify the file exists in the destination
    [ -f "$(pwd)/test_dest/data.zip" ]
}