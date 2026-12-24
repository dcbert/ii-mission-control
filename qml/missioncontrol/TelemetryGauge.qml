import QtQuick
import QtQuick.Shapes
import qs.modules.common
import qs.modules.common.widgets
import qs.services

/**
 * Launch-broadcast style gauge: an open 270° arc with the reading inside,
 * and a label with a secondary reading next to it.
 */
Item {
    id: root

    property real value: 0 // 0..1
    property string reading: Math.round(value * 100).toString()
    property string icon: "" // Shown instead of the reading
    property string label: ""
    property string detail: ""
    property string detailTemplate: "00.0 GB" // Reserves width so the bar does not shift
    property bool showDetail: true
    property bool warning: false

    readonly property color ink: warning ? Appearance.colors.colError : Appearance.m3colors.m3onBackground
    readonly property real arcSize: 32
    // Small changes are skipped and medium ones jump: every animated frame redraws the whole bar
    property real shownValue: 0
    onValueChanged: {
        const target = Math.max(0, Math.min(1, value || 0));
        const change = Math.abs(target - shownValue);
        if (change < 0.01 && target > 0) return;
        sweep.enabled = change >= 0.05 && !Battery.available;
        shownValue = target;
    }
    Behavior on shownValue {
        id: sweep
        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
    }

    implicitWidth: arcSize + (showDetail ? textColumn.width + 6 : 0)
    implicitHeight: Appearance.sizes.baseBarHeight

    component Arc: ShapePath {
        property real sweep: 270
        fillColor: "transparent"
        capStyle: ShapePath.FlatCap
        PathAngleArc {
            centerX: root.arcSize / 2
            centerY: root.arcSize / 2
            radiusX: root.arcSize / 2 - 1.5
            radiusY: radiusX
            startAngle: 135
            sweepAngle: sweep
        }
    }

    Item {
        id: dial
        width: root.arcSize
        height: root.arcSize
        anchors.verticalCenter: parent.verticalCenter

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            Arc {
                strokeColor: Appearance.colors.colOutlineVariant
                strokeWidth: 1
            }
            Arc {
                strokeColor: root.shownValue > 0 ? root.ink : "transparent"
                strokeWidth: 2.5
                sweep: Math.max(0.01, 270 * root.shownValue)
            }
        }

        MaterialSymbol {
            visible: root.icon !== ""
            anchors.centerIn: parent
            text: root.icon
            iconSize: 16
            fill: 1
            color: root.ink
        }

        StyledText {
            visible: root.icon === ""
            anchors.centerIn: parent
            text: root.reading
            color: root.ink
            font.family: Appearance.font.family.numbers
            font.pixelSize: text.length > 2 ? 11 : 13
            font.weight: Font.Bold
        }
    }

    Column {
        id: textColumn
        visible: root.showDetail
        width: Math.ceil(Math.max(labelText.implicitWidth, detailMetrics.advanceWidth))
        anchors {
            left: dial.right
            leftMargin: 6
            verticalCenter: parent.verticalCenter
        }

        StyledText {
            id: labelText
            text: root.label
            color: Appearance.colors.colSubtext
            font.pixelSize: 10
            font.letterSpacing: 1
            font.weight: Font.Bold
        }
        StyledText {
            text: root.detail
            color: root.ink
            font.pixelSize: 13
        }
        TextMetrics {
            id: detailMetrics
            text: root.detailTemplate
            font.family: Appearance.font.family.main
            font.pixelSize: 13
        }
    }
}
