import QtQuick
import qs.services

TankRow {
    label: "VOL"
    labelWidth: 24
    barWidth: 44
    value: Audio.value
    detail: Audio.sink?.audio?.muted ? "MUTED" : `${Math.round(Audio.value * 100)}%`
    detailTemplate: "MUTED"
}
