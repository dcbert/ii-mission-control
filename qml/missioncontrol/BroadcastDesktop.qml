import QtQuick
import QtQuick.Shapes
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.services

/**
 * Launch-broadcast overlay for the bottom of the desktop: system readings on the left,
 * mission counter and the events of the day in the middle, date, time and weather on the right.
 * It takes the place of the desktop clock; enabling that clock hides this.
 */
Item {
    id: root

    required property Item picture
    property string wallpaperPath: ""

    // Even steps keep lines and dots sharp
    readonly property real u: Math.max(0.7, Math.min(width / 1920, height / 1080))
    readonly property color ink: Appearance.m3colors.m3onBackground
    readonly property color faint: Appearance.colors.colOutlineVariant
    readonly property date now: DateTime.clock.date
    readonly property real dayFraction: (now.getHours() * 60 + now.getMinutes()) / 1440

    visible: opacity > 0
    opacity: GlobalStates.screenLocked || Config.options.background.widgets.clock.enable ? 0 : 1

    function even(n: real): int {
        return 2 * Math.round(n / 2);
    }

    // "07:58 AM" to a fraction of the day, or -1
    function clockFraction(text: var): real {
        const m = String(text).match(/^(\d+):(\d+)\s*([AP])M$/i);
        if (!m) return -1;
        return ((Number(m[1]) % 12 + (m[3].toUpperCase() === "P" ? 12 : 0)) * 60 + Number(m[2])) / 1440;
    }

    readonly property var events: {
        const list = [
            { name: "Sunrise", at: clockFraction(Weather.data?.sunrise) },
            { name: "Sunset", at: clockFraction(Weather.data?.sunset) }
        ];
        const boot = new Date(now.getTime() - Telemetry.bootAge * 1000);
        if (boot.toDateString() === now.toDateString())
            list.push({ name: "Boot", at: (boot.getHours() * 60 + boot.getMinutes()) / 1440 });
        // Labels alternate below and above the line when they would touch
        let lastBelow = -1;
        return list.filter(e => e.at >= 0).sort((a, b) => a.at - b.at).map(e => {
            const above = lastBelow >= 0 && e.at - lastBelow < 0.12;
            if (!above) lastBelow = e.at;
            return { name: e.name, at: e.at, above: above };
        });
    }

    component Caption: StyledText {
        color: Appearance.colors.colSubtext
        font.pixelSize: Math.round(11 * root.u)
        font.letterSpacing: 1.5 * root.u
        font.weight: Font.Bold
        font.capitalization: Font.AllUppercase
    }

    component Reading: Column {
        property string label: ""
        property string text: ""
        property bool warning: false
        Caption { text: parent.label }
        FixedText {
            text: parent.text
            pixelSize: Math.round(17 * root.u)
            color: parent.warning ? Appearance.colors.colError : root.ink
        }
    }

    component DialArc: ShapePath {
        property real size: 0
        property real sweep: 270
        fillColor: "transparent"
        capStyle: ShapePath.FlatCap
        PathAngleArc {
            centerX: size / 2
            centerY: size / 2
            radiusX: size / 2 - 4 * root.u
            radiusY: radiusX
            startAngle: 135
            sweepAngle: sweep
        }
    }

    component Dial: Item {
        id: dial
        property real value: 0
        property string reading: ""
        property string unit: ""
        property string label: ""
        property bool warning: false
        readonly property color tone: warning ? Appearance.colors.colError : root.ink
        width: root.even(136 * root.u)
        height: width

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            DialArc {
                size: dial.width
                strokeColor: root.faint
                strokeWidth: 2 * root.u
            }
            DialArc {
                size: dial.width
                strokeColor: dial.tone
                strokeWidth: 6 * root.u
                sweep: Math.max(0.01, 270 * Math.max(0, Math.min(1, dial.value || 0)))
            }
        }
        Column {
            anchors.centerIn: parent
            FixedText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: dial.reading
                pixelSize: Math.round(38 * root.u)
                color: dial.tone
            }
            Caption {
                anchors.horizontalCenter: parent.horizontalCenter
                text: dial.unit
            }
        }
        Caption {
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
            }
            text: dial.label
            color: root.ink
        }
    }

    // Live marker on the ascent track of the theme's wallpaper
    Rectangle {
        visible: root.wallpaperPath.endsWith("ii-mission-control/assets/wallpaper.png")
        readonly property real t: Telemetry.missionProgress >= 0 ? Telemetry.missionProgress : root.dayFraction
        // Same curve as tools/wallpaper.c, as fractions of the picture
        function curve(a: real, b: real, c: real): real {
            return (1 - t) * (1 - t) * a + 2 * (1 - t) * t * b + t * t * c;
        }
        width: root.even(10 * root.u)
        height: width
        radius: width / 2
        antialiasing: true
        color: root.ink
        x: root.picture.x + root.picture.width * curve(0.12, 0.17, 1.02) - width / 2
        y: root.picture.y + root.picture.height * curve(0.7916, 0.40, 0.30) - height / 2
    }

    Row { // System readings
        anchors {
            left: parent.left
            bottom: parent.bottom
            leftMargin: Math.round(56 * root.u)
            bottomMargin: Math.round(40 * root.u)
        }
        spacing: Math.round(24 * root.u)
        Dial {
            label: "CPU"
            value: ResourceUsage.cpuUsage
            reading: Math.round(ResourceUsage.cpuUsage * 100).toString()
            unit: "%"
            warning: value * 100 >= Config.options.bar.resources.cpuWarningThreshold
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(84 * root.u) // Keeps the next dial in place
            spacing: Math.round(8 * root.u)
            Reading {
                visible: Telemetry.hasTemperature
                label: "Core temp"
                text: `${Math.round(Telemetry.temperature)} °C`
            }
            Reading {
                label: "Memory"
                text: `${(ResourceUsage.memoryUsed / 1048576).toFixed(1)} GB`
            }
            Reading {
                visible: Telemetry.hasGpu
                label: "GPU"
                text: `${Math.round(Telemetry.gpuUsage * 100)}%`
            }
        }
        Dial {
            label: "Network"
            value: Telemetry.rateLevel(Telemetry.totalRate)
            reading: Telemetry.rateValue(Telemetry.totalRate)
            unit: Telemetry.rateUnit(Telemetry.totalRate)
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Math.round(8 * root.u)
            Reading {
                label: "Down"
                text: `${Telemetry.rateValue(Telemetry.downloadRate)} ${Telemetry.rateUnit(Telemetry.downloadRate)}`
            }
            Reading {
                label: "Up"
                text: `${Telemetry.rateValue(Telemetry.uploadRate)} ${Telemetry.rateUnit(Telemetry.uploadRate)}`
            }
            Reading {
                visible: Telemetry.rootDisk !== null
                label: "Disk free"
                text: Telemetry.rootDisk ? Telemetry.sizeText(Telemetry.rootDisk.free) : ""
                warning: Telemetry.rootDisk ? Telemetry.rootDisk.used / (Telemetry.rootDisk.used + Telemetry.rootDisk.free) >= 0.9 : false
            }
        }
    }

    Column { // Date, time and weather
        anchors {
            right: parent.right
            bottom: parent.bottom
            rightMargin: Math.round(56 * root.u)
            bottomMargin: Math.round(48 * root.u)
        }
        spacing: Math.round(10 * root.u)
        Column {
            anchors.right: parent.right
            Caption {
                anchors.right: parent.right
                text: Qt.locale().toString(root.now, "dddd d MMMM")
            }
            FixedText {
                anchors.right: parent.right
                text: DateTime.time
                pixelSize: Math.round(52 * root.u)
            }
        }
        Row {
            visible: Config.options.bar.weather.enable
            anchors.right: parent.right
            spacing: Math.round(28 * root.u)
            Reading {
                label: "Outside"
                text: Weather.data?.temp ?? ""
            }
            Reading {
                label: "Feels like"
                text: Weather.data?.tempFeelsLike ?? ""
            }
            Reading {
                label: "Wind"
                text: String(Weather.data?.wind ?? "").toUpperCase()
            }
        }
    }

    Column { // Mission counter
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: timeline.top
            bottomMargin: Math.round(34 * root.u)
        }
        Caption {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Telemetry.missionLabel
        }
        FixedText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Telemetry.missionCounter
            pixelSize: Math.round(52 * root.u)
        }
    }

    Item { // The day from 00:00 to 24:00
        id: timeline
        readonly property real line: root.even(2 * root.u)
        readonly property real dot: root.even(10 * root.u)
        width: Math.round(620 * root.u)
        height: dot
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: Math.round(76 * root.u)
        }

        Rectangle {
            width: parent.width
            height: timeline.line
            y: (parent.height - height) / 2
            color: root.faint
        }
        Rectangle {
            width: Math.round(parent.width * root.dayFraction)
            height: timeline.line
            y: (parent.height - height) / 2
            color: root.ink
        }

        Repeater {
            model: root.events
            Item {
                id: event
                required property var modelData
                readonly property bool past: modelData.at <= root.dayFraction
                x: Math.round(timeline.width * modelData.at)
                height: timeline.height
                Rectangle {
                    x: -width / 2
                    width: timeline.dot
                    height: width
                    radius: width / 2
                    antialiasing: true
                    color: event.past ? root.ink : "#000000"
                    border.width: timeline.line
                    border.color: event.past ? root.ink : Appearance.colors.colSubtext
                }
                Caption {
                    anchors.horizontalCenter: parent.left
                    y: event.modelData.above ? -height - 6 * root.u : parent.height + 6 * root.u
                    text: event.modelData.name
                    color: event.past ? root.ink : Appearance.colors.colSubtext
                }
            }
        }

        Rectangle { // Now
            x: Math.round(timeline.width * root.dayFraction) - width / 2
            y: (parent.height - height) / 2
            width: timeline.line
            height: root.even(22 * root.u)
            color: root.ink
        }
    }
}
