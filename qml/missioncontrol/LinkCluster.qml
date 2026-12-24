import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.services

/** Disks, network and volume on the right of the clock. */
RowLayout {
    id: root

    property int tier: 0

    spacing: tier > 1 ? 18 : 12

    component RateGauge: TelemetryGauge {
        property real rate: 0
        value: Telemetry.rateLevel(rate)
        reading: Telemetry.rateValue(rate)
        detail: Telemetry.rateUnit(rate)
        detailTemplate: "MB/S"
    }

    Column {
        visible: root.tier >= 2
        Layout.alignment: Qt.AlignVCenter

        DiskRow {
            label: Telemetry.homeDisk ? "ROOT" : "DISK"
            disk: Telemetry.rootDisk
        }
        DiskRow {
            visible: Telemetry.homeDisk !== null
            label: "HOME"
            disk: Telemetry.homeDisk
        }
    }
    RateGauge {
        visible: root.tier === 1 || (root.tier === 0 && !Battery.available)
        label: "NET"
        rate: Telemetry.totalRate
    }
    RateGauge {
        visible: root.tier >= 2
        label: "DOWN"
        rate: Telemetry.downloadRate
    }
    RateGauge {
        visible: root.tier >= 2
        label: "UP"
        rate: Telemetry.uploadRate
    }
    TankRow {
        visible: root.tier >= 3 && !Battery.available // the battery takes its place
        Layout.alignment: Qt.AlignVCenter
        label: "VOL"
        labelWidth: 24
        barWidth: 44
        value: Audio.value
        detail: Audio.sink?.audio?.muted ? "MUTED" : `${Math.round(Audio.value * 100)}%`
        detailTemplate: "MUTED"
    }
}
