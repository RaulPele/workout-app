# Simulator support for run-device-tests.sh, which sources this file for --simulator.
#
# Every run makes its own iPhone (and Apple Watch, when the suite needs one), sets the apps up with sample
# workouts, and deletes the simulators at the end. Simulators the run didn't make are never touched.

SIM_IPHONE="${SIM_IPHONE:-iPhone 17}"
SIM_WATCH="${SIM_WATCH:-Apple Watch SE 3 (40mm)}"
SIMULATORS=()

# MARK: - Suites
# What a simulator can't do: hand a finished watch workout to the iPhone app (the watch reports it as
# delivered, but the app never gets it), or be locked by someone.
simulator_refusal() {
    case "$1" in
        sessions-without-healthkit|sync-reliability)
            echo "checks workouts going from the watch to the iPhone, which simulators don't deliver" ;;
        phone-rest-alert)
            echo "needs someone to lock and unlock the iPhone" ;;
    esac
}

# MARK: - Creating and deleting
# newest_runtime <iOS|watchOS> <model> — "<runtime id> <version>" of the newest installed runtime that has
# the model. SIM_OS=26.5 limits it to that version.
newest_runtime() {
    xcrun simctl list runtimes --json | python3 -I -c '
import json, sys
platform, model, wanted = sys.argv[1:]
found = [
    ([int(part) for part in r["version"].split(".")], r["identifier"], r["version"])
    for r in json.load(sys.stdin)["runtimes"]
    if r["isAvailable"] and r.get("platform") == platform
    and (not wanted or r["version"] == wanted or r["version"].startswith(wanted + "."))
    and any(d["name"] == model for d in r.get("supportedDeviceTypes", []))
]
if found:
    print(*max(found)[1:])
' "$1" "$2" "${SIM_OS:-}"
}

# create_simulator <iOS|watchOS> <model> — sets NEW_SIMULATOR to its UDID, and adds it to the report. Not
# printed: a subshell couldn't add it to SIMULATORS, and it would never be deleted.
create_simulator() {
    local platform="$1" model="$2" runtime version
    read -r runtime version <<< "$(newest_runtime "$platform" "$model")"
    [[ -n "$runtime" ]] || fail_early "No installed $platform ${SIM_OS:-} simulator runtime has a \"$model\". Install one in Xcode's settings, or pick another with SIM_IPHONE, SIM_WATCH or SIM_OS."
    NEW_SIMULATOR="$(xcrun simctl create "WorkoutApp tests $$ $platform" "$model" "$runtime")" \
        || fail_early "Couldn't create a $model simulator."
    SIMULATORS+=("$NEW_SIMULATOR")
    report "- **Simulator:** $model, $platform $version"
}

# Stops what still runs in the background, then deletes the run's simulators. Ctrl-C doesn't reach background
# jobs, so a build would carry on by itself.
clean_up_simulators() {
    local id job
    for job in $(jobs -p); do
        pkill -P "$job"
        kill "$job" 2>/dev/null
    done
    for id in ${SIMULATORS[@]+"${SIMULATORS[@]}"}; do
        xcrun simctl shutdown "$id" >/dev/null 2>&1
        xcrun simctl delete "$id" >/dev/null 2>&1 || log "Couldn't delete the simulator $id; run: xcrun simctl delete $id"
    done
    SIMULATORS=()
}

# Makes the simulators. They start once everything is built, because building and starting them at the same time is
# more than a Mac with 16 GB of memory handles.
make_simulators() {
    trap clean_up_simulators EXIT
    trap 'exit 130' INT TERM
    log "Making the simulators"
    create_simulator iOS "$SIM_IPHONE"
    IPHONE_ID="$NEW_SIMULATOR"
    if needs_watch; then
        create_simulator watchOS "$SIM_WATCH"
        WATCH_ID="$NEW_SIMULATOR"
        xcrun simctl pair "$WATCH_ID" "$IPHONE_ID" > "$RUN_DIR/simulator-pair.log" 2>&1 \
            || fail_early "Couldn't pair the simulators; see simulator-pair.log."
    fi
}

# MARK: - Building
# simulator_build <label> <xcodebuild arguments> — a build whose log is <label>.log.
simulator_build() {
    local label="$1"; shift
    xcodebuild "$@" > "$RUN_DIR/$label.log" 2>&1 && return 0
    grep -E 'error:' "$RUN_DIR/$label.log" | sort -u | head -10 >&2
    return 1
}

# Builds the apps and the tests side by side.
build_for_simulators() {
    local project="$APP_DIR/WorkoutApp/WorkoutApp.xcodeproj" dd
    dd="$(app_derived_data)-simulator"
    report_app_under_test
    log "Building the apps and the UI tests"

    local apps_pid phone_pid watch_pid="" failed=""
    simulator_build app-build build -project "$project" -scheme WorkoutApp -configuration Debug \
        -destination "id=$IPHONE_ID" -derivedDataPath "$dd" &
    apps_pid=$!
    simulator_build tests-build-phone build-for-testing -project "$TEST_PROJECT" -scheme PhoneUITests \
        -destination "id=$IPHONE_ID" -derivedDataPath "$(tests_derived_data phone)" &
    phone_pid=$!
    if needs_watch; then
        simulator_build tests-build-watch build-for-testing -project "$TEST_PROJECT" -scheme WatchUITests \
            -destination "id=$WATCH_ID" -derivedDataPath "$(tests_derived_data watch)" &
        watch_pid=$!
    fi
    wait "$apps_pid" || failed="$failed app-build.log"
    wait "$phone_pid" || failed="$failed tests-build-phone.log"
    [[ -z "$watch_pid" ]] || wait "$watch_pid" || failed="$failed tests-build-watch.log"
    [[ -z "$failed" ]] || fail_early "A build failed; see$failed."
}

# MARK: - Setup
# start_simulator <phone|watch> <simulator> <seconds> — starts it and waits until it's ready. Fails when that takes
# longer than the seconds: a new one can get stuck in its first start for over 20 minutes.
start_simulator() {
    local pid waited=0
    xcrun simctl bootstatus "$2" -b >> "$RUN_DIR/simulator-boot-$1.log" 2>&1 &
    pid=$!
    while kill -0 "$pid" 2>/dev/null; do
        if [[ $waited -ge $3 ]]; then
            kill "$pid" 2>/dev/null
            wait "$pid" 2>/dev/null
            return 1
        fi
        sleep 2
        waited=$((waited + 2))
    done
    wait "$pid"
}

# set_up_simulator <phone|watch> — starts it, installs the app and runs SimulatorSetupTests: past the first
# screens, Health access, and the sample workouts. Nothing after this can work without it, so a failure stops the run.
#
# The iPhone has to be done before the watch starts. The watch gets Health access and the workouts from it, and the
# first start of a new simulator keeps the Mac so busy that two at once can hold Health up for minutes.
set_up_simulator() {
    local device="$1" id app
    app="$(app_derived_data)-simulator/Build/Products/Debug-iphonesimulator/WorkoutApp.app"
    if [[ "$device" == "phone" ]]; then id="$IPHONE_ID"; else id="$WATCH_ID"; app="$app/Watch/$WATCH_APP_NAME.app"; fi
    log "Starting and setting up the $device simulator"
    if ! start_simulator "$device" "$id" 300; then
        log "The $device simulator is stuck starting; restarting it"
        xcrun simctl shutdown "$id" >/dev/null 2>&1
        start_simulator "$device" "$id" 300 || fail_early "The $device simulator didn't start; see simulator-boot-$device.log."
    fi
    xcrun simctl install "$id" "$app" > "$RUN_DIR/install-$device.log" 2>&1 \
        || fail_early "Installing on the $device simulator failed; see install-$device.log."
    run_xctest "$device" SimulatorSetupTests/testSetUp "00-$device-setup" \
        || fail_early "Setting up the $device simulator failed: $(failure_reason "$RUN_DIR/00-$device-setup.log") Screenshots are in 00-$device-setup-attachments."
}

# MARK: - The app's process and files
# simulator_app_pid <simulator> <bundle id> — empty when the app isn't running.
simulator_app_pid() {
    xcrun simctl spawn "$1" launchctl list 2>/dev/null | grep -F "UIKitApplication:$2[" | awk '$1 ~ /^[0-9]+$/ { print $1; exit }'
}

# simulator_app_folder <simulator> <bundle id> <folder> — where a folder of the app's data is on this Mac.
simulator_app_folder() {
    echo "$(xcrun simctl get_app_container "$1" "$2" data)/$3"
}
