import QtQuick
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.bar
import qs.services

/** Battery level with the time left. Replaces the stock battery pill. */
MouseArea {
    id: root

    property real percentage: Battery.percentage
    property bool charging: Battery.isCharging
    property bool low: Battery.isLow && !Battery.isCharging
    property real seconds: charging ? Battery.timeToFull : Battery.timeToEmpty

    implicitWidth: column.implicitWidth + 8
    implicitHeight: Appearance.sizes.barHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    acceptedButtons: Qt.NoButton

    function timeText(s: real): string {
        const minutes = Math.floor(s / 60);
        return `${Math.floor(minutes / 60)}H ${Telemetry.pad(minutes % 60)}M`;
    }

    Column {
        id: column
        anchors.centerIn: parent

        TankRow {
            label: "BAT"
            labelWidth: 26
            barWidth: 30
            value: root.percentage
            detail: `${Math.round(root.percentage * 100)}%`
            detailTemplate: "100%"
            warning: root.low
        }
        StyledText {
            visible: root.charging || root.seconds > 0
            height: 14
            text: (root.charging ? "CHARGING " : "") + (root.seconds > 0 ? root.timeText(root.seconds) + (root.charging ? "" : " LEFT") : "")
            width: Math.min(implicitWidth, 100)
            elide: Text.ElideRight
            color: Appearance.colors.colSubtext
            font.pixelSize: 10
            font.weight: Font.Bold
        }
    }

    BatteryPopup {
        hoverTarget: root
    }
}
