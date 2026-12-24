import QtQuick
import QtQuick.Layouts

/** Disks and network, after the processor and memory readings. */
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
        visible: root.tier < 3
        label: "NET"
        rate: Telemetry.totalRate
    }
    RateGauge {
        visible: root.tier >= 3
        label: "DOWN"
        rate: Telemetry.downloadRate
    }
    RateGauge {
        visible: root.tier >= 3
        label: "UP"
        rate: Telemetry.uploadRate
    }
}
