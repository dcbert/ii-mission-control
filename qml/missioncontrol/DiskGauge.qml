import QtQuick

TelemetryGauge {
    property var disk: null

    value: disk ? disk.used / (disk.used + disk.free) : 0
    detail: disk ? `${Telemetry.sizeText(disk.free)} FREE` : ""
    detailTemplate: "000 GB FREE"
    warning: value >= 0.9
}
