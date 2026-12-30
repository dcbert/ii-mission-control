import QtQuick
import qs.services

/** Eases `value` towards `target` on Telemetry's shared clock. Jumps on battery-powered machines. */
QtObject {
    id: root

    property real target: 0
    property real value: 0
    readonly property bool moving: value !== target

    function follow(): void {
        if (Battery.available) value = target;
        else if (value !== target) Telemetry.glide(); // `moving` may not be updated yet here
    }
    onTargetChanged: follow()
    Component.onCompleted: follow()

    property Connections clock: Connections {
        target: Telemetry
        enabled: root.moving
        function onFrame() {
            const rest = root.target - root.value;
            root.value = Math.abs(rest) < 0.005 ? root.target : root.value + rest * 0.22;
        }
    }
}
