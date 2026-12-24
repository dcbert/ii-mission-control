import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.services

/** Disk, network and volume gauges on the right of the clock. */
RowLayout {
    id: root

    property int tier: 0

    visible: tier > 0
    spacing: 14

    component RateGauge: TelemetryGauge {
        property real rate: 0
        value: Telemetry.rateLevel(rate)
        reading: Telemetry.rateValue(rate)
        detail: Telemetry.rateUnit(rate)
        detailTemplate: "MB/S"
    }

    DiskGauge {
        visible: root.tier >= 2
        disk: Telemetry.rootDisk
        label: Telemetry.homeDisk ? "ROOT" : "DISK"
    }
    DiskGauge {
        visible: root.tier >= 3 && Telemetry.homeDisk !== null
        disk: Telemetry.homeDisk
        label: "HOME"
    }
    RateGauge {
        visible: root.tier === 1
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
    TelemetryGauge {
        visible: root.tier >= 3
        label: "VOL"
        value: Audio.value
        detail: Audio.sink?.audio?.muted ? "MUTED" : "ON"
        detailTemplate: "MUTED"
    }
}
