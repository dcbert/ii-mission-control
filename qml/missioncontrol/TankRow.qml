import QtQuick
import qs.modules.common
import qs.modules.common.widgets

/** One labelled fill level, like a propellant tank readout. Stack two in a Column. */
Row {
    id: root

    property string label: ""
    property real value: 0 // 0..1
    property string detail: ""
    property string detailTemplate: "00.0 GB"
    property real labelWidth: 34
    property real barWidth: 60
    property bool warning: false
    readonly property color ink: warning ? Appearance.colors.colError : Appearance.m3colors.m3onBackground

    readonly property Glide glide: Glide { target: Math.max(0, Math.min(1, root.value || 0)) }

    spacing: 6
    height: 14

    StyledText {
        width: root.labelWidth
        height: parent.height
        text: root.label
        color: Appearance.colors.colSubtext
        font.pixelSize: 10
        font.letterSpacing: 1
        font.weight: Font.Bold
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: root.barWidth
        height: 6
        color: Appearance.colors.colOutlineVariant

        Rectangle {
            height: parent.height
            width: Math.round(parent.width * root.glide.value)
            color: root.ink
        }
    }

    StyledText {
        width: Math.ceil(metrics.advanceWidth)
        height: parent.height
        text: root.detail
        color: root.ink
        font.pixelSize: 12
    }
    TextMetrics {
        id: metrics
        text: root.detailTemplate
        font.family: Appearance.font.family.main
        font.pixelSize: 12
    }
}
