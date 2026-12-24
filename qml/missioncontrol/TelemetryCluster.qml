import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.ii.bar
import qs.services

/** System readings on the left of the workspaces. Higher tiers mean wider screens. */
MouseArea {
    id: root

    property int tier: 0
    readonly property bool showGpu: tier >= 2 && Telemetry.hasGpu

    implicitWidth: row.implicitWidth + 8
    implicitHeight: Appearance.sizes.barHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    acceptedButtons: Qt.NoButton

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: root.tier > 1 ? 18 : 12

        EngineCluster {}

        TelemetryGauge {
            visible: root.showGpu
            label: "GPU"
            value: Telemetry.gpuUsage
            detail: `${Math.round(Telemetry.gpuTemperature)} °C`
            detailTemplate: "000 °C"
        }

        Column {
            Layout.alignment: Qt.AlignVCenter

            TankRow {
                label: "MEM"
                barWidth: root.tier > 0 ? 60 : 36
                value: ResourceUsage.memoryUsedPercentage
                detail: root.tier > 0 ? `${(ResourceUsage.memoryUsed / 1048576).toFixed(1)} GB` : `${Math.round(value * 100)}%`
                detailTemplate: root.tier > 0 ? "00.0 GB" : "100%"
                warning: value * 100 >= Config.options.bar.resources.memoryWarningThreshold
            }
            TankRow {
                visible: root.showGpu
                label: "VRAM"
                value: Telemetry.gpuMemoryUsed / Telemetry.gpuMemoryTotal
                detail: `${(Telemetry.gpuMemoryUsed / 1024).toFixed(1)} GB`
                warning: value >= 0.95
            }
            DiskRow {
                visible: root.tier < 2
                label: "DISK"
                barWidth: root.tier > 0 ? 60 : 36
                brief: root.tier === 0
                disk: Telemetry.rootDisk
            }
        }
    }

    ResourcesPopup {
        hoverTarget: root
    }
}
