import QtQuick

TankRow {
    property var disk: null
    property bool brief: false

    value: disk ? disk.used / (disk.used + disk.free) : 0
    detail: !disk ? "" : brief ? `${Math.round(value * 100)}%` : `${Telemetry.sizeText(disk.free)} FREE`
    detailTemplate: brief ? "100%" : "000 GB FREE"
    warning: value >= 0.9
}
