import QtQuick
import qs.modules.common
import qs.modules.common.widgets

/** Text whose digits all take the same width, so counters do not shift. D-DIN has no tabular digits. */
Row {
    id: root

    property string text: ""
    property color color: Appearance.m3colors.m3onBackground
    property int pixelSize: 16
    property int weight: Font.Bold

    TextMetrics {
        id: digit
        text: "0"
        font.family: Appearance.font.family.main
        font.pixelSize: root.pixelSize
        font.weight: root.weight
    }

    Repeater {
        model: root.text.length
        StyledText {
            required property int index
            readonly property string glyph: root.text.charAt(index)
            width: glyph >= "0" && glyph <= "9" ? Math.ceil(digit.advanceWidth) : implicitWidth
            horizontalAlignment: Text.AlignHCenter
            text: glyph
            color: root.color
            font.family: Appearance.font.family.main
            font.pixelSize: root.pixelSize
            font.weight: root.weight
        }
    }
}
