pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

/**
 * CPU temperature, network throughput and time since boot.
 * CPU and memory load come from the shell's own ResourceUsage service.
 */
Singleton {
    id: root

    property real uptimeSeconds: 0
    property real downloadRate: 0 // bytes per second
    property real uploadRate: 0
    property bool hasTemperature: tempFile.path != ""
    property real temperature: 0 // °C
    property var lastNet: null

    readonly property real totalRate: downloadRate + uploadRate
    // Logarithmic: 1 KB/s reads as empty, 125 MB/s (1 Gbit/s) as full
    readonly property real netLevel: Math.max(0, Math.min(1, Math.log10(Math.max(totalRate, 1000) / 1000) / Math.log10(125000)))

    function pad(n: int): string {
        return n.toString().padStart(2, "0");
    }

    function missionTime(seconds: real): string {
        const s = Math.max(0, Math.floor(seconds));
        const days = Math.floor(s / 86400);
        const hms = `${pad(Math.floor(s % 86400 / 3600))}:${pad(Math.floor(s % 3600 / 60))}:${pad(s % 60)}`;
        return days > 0 ? `${days}D ${hms}` : hms;
    }

    function rateValue(bytes: real): string {
        const kb = bytes / 1000;
        if (kb < 1000) return Math.round(kb).toString();
        const mb = kb / 1000;
        return mb < 10 ? mb.toFixed(1) : Math.round(mb).toString();
    }

    function rateUnit(bytes: real): string {
        return bytes < 1000000 ? "KB/S" : "MB/S";
    }

    function readNetwork(): void {
        let rx = 0, tx = 0;
        for (const line of netFile.text().split("\n")) {
            // Physical links only, so docker, bridges and VPNs are not counted twice
            const m = line.match(/^\s*((?:en|eth|wl|ww)[^:]*):\s*(.*)$/);
            if (!m) continue;
            const fields = m[2].trim().split(/\s+/).map(Number);
            rx += fields[0] || 0;
            tx += fields[8] || 0;
        }
        const now = Date.now();
        if (lastNet && now > lastNet.time) {
            const dt = (now - lastNet.time) / 1000;
            downloadRate = Math.max(0, (rx - lastNet.rx) / dt);
            uploadRate = Math.max(0, (tx - lastNet.tx) / dt);
        }
        lastNet = { rx: rx, tx: tx, time: now };
    }

    // A shell that was already running does not see newly installed fonts
    readonly property string fontDir: `${Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share"}/fonts/ii-mission-control`
    FontLoader { source: `file://${root.fontDir}/D-DIN.otf` }
    FontLoader { source: `file://${root.fontDir}/D-DIN-Bold.otf` }
    FontLoader { source: `file://${root.fontDir}/D-DINCondensed.otf` }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            uptimeFile.reload();
            root.uptimeSeconds = Number(uptimeFile.text().split(" ")[0]) || 0;
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            netFile.reload();
            root.readNetwork();
            if (root.hasTemperature) {
                tempFile.reload();
                root.temperature = (Number(tempFile.text()) || 0) / 1000;
            }
        }
    }

    FileView { id: uptimeFile; path: "/proc/uptime"; blockLoading: true }
    FileView { id: netFile; path: "/proc/net/dev"; blockLoading: true }
    FileView { id: tempFile; path: ""; blockLoading: true }

    Process {
        running: true
        command: ["sh", "-c", "for s in coretemp k10temp zenpower cpu_thermal; do for h in /sys/class/hwmon/hwmon*; do if [ \"$(cat \"$h/name\" 2>/dev/null)\" = \"$s\" ] && [ -r \"$h/temp1_input\" ]; then printf %s \"$h/temp1_input\"; exit; fi; done; done"]
        stdout: StdioCollector {
            onStreamFinished: tempFile.path = this.text.trim()
        }
    }
}
