import QtQuick
import qs.modules.common
import qs.modules.common.widgets
import qs.services

/** CPU threads as an engine section seen from below: one dot per thread, lit by its load. */
Item {
    id: root

    property var loads: Telemetry.coreLoads
    property bool warning: ResourceUsage.cpuUsage * 100 >= Config.options.bar.resources.cpuWarningThreshold

    // More threads than fit are shown in pairs, fours, ...
    readonly property int perDot: Math.max(1, Math.ceil(loads.length / 32))
    readonly property int dotCount: Math.ceil(loads.length / perDot)
    readonly property var positions: layout(dotCount)
    readonly property color ink: warning ? Appearance.colors.colError : Appearance.m3colors.m3onBackground
    readonly property real size: 34
    readonly property real dotSize: dotCount > 20 ? 4 : 5

    readonly property Glide usage: Glide { target: Math.round(ResourceUsage.cpuUsage * 100) / 100 }

    implicitWidth: size + 6 + texts.width
    implicitHeight: Appearance.sizes.baseBarHeight

    // Ring sizes in multiples of four where possible, so the cluster mirrors on both axes
    function ringSizes(count: int): var {
        if (count <= 12) return [count];
        if (count <= 20) {
            const inner = 4 * Math.round(count * 0.35 / 4);
            return [count - inner, inner];
        }
        const middle = 4 * Math.round((count - 4) * 0.4 / 4);
        return [count - 4 - middle, middle, 4];
    }

    function layout(count: int): var {
        const sizes = ringSizes(count);
        const radii = sizes.length === 3 ? [14.5, 9.5, 4.5] : [14, 7.5];
        const points = [];
        sizes.forEach((n, ring) => {
            for (let i = 0; i < n; i++) {
                const angle = 2 * Math.PI * (i + (ring > 0 ? 0.5 : 0)) / n - Math.PI / 2;
                points.push({ x: radii[ring] * Math.cos(angle), y: radii[ring] * Math.sin(angle) });
            }
        });
        return points;
    }

    function dotLoad(dot: int): real {
        const part = loads.slice(dot * perDot, (dot + 1) * perDot);
        return part.length > 0 ? part.reduce((a, b) => a + b, 0) / part.length : 0;
    }

    Item {
        id: cluster
        width: root.size
        height: root.size
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: root.dotCount
            Rectangle {
                required property int index
                readonly property var place: root.positions[index] ?? ({ x: 0, y: 0 })
                x: root.size / 2 + place.x - width / 2
                y: root.size / 2 + place.y - height / 2
                width: root.dotSize
                height: root.dotSize
                radius: root.dotSize / 2
                antialiasing: true
                color: root.ink
                // In steps of 10%, so idle noise does not cause redraws
                readonly property Glide glide: Glide { target: Math.round(root.dotLoad(index) * 10) / 10 }
                opacity: 0.2 + 0.8 * glide.value
            }
        }
    }

    Column {
        id: texts
        width: Math.ceil(metrics.advanceWidth) + 8
        anchors {
            left: cluster.right
            leftMargin: 6
            verticalCenter: parent.verticalCenter
        }
        StyledText {
            text: Telemetry.hasTemperature ? `CPU ${Math.round(Telemetry.temperature)}°` : "CPU"
            color: Appearance.colors.colSubtext
            font.pixelSize: 10
            font.letterSpacing: 1
            font.weight: Font.Bold
        }
        StyledText {
            text: `${Math.round(root.usage.value * 100)}%`
            color: root.ink
            font.pixelSize: 13
        }
        TextMetrics {
            id: metrics
            text: "CPU 100°"
            font.family: Appearance.font.family.main
            font.pixelSize: 10
            font.weight: Font.Bold
        }
    }
}
