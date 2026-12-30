pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

/**
 * CPU temperature, NVIDIA GPU, disks, network throughput and time since boot.
 * CPU and memory load come from the shell's own ResourceUsage service.
 */
Singleton {
    id: root

    property real uptimeSeconds: 0
    property real bootAge: 0 // uptimeSeconds, refreshed once a minute

    // T- while a Pomodoro runs, T+ while the stopwatch runs, time since boot otherwise
    readonly property string missionLabel: TimerService.pomodoroRunning ? (TimerService.pomodoroBreak ? "Break" : "Focus")
        : TimerService.stopwatchRunning ? "Stopwatch" : "Uptime"
    readonly property string missionCounter: TimerService.pomodoroRunning ? `T-${missionTime(TimerService.pomodoroSecondsLeft)}`
        : TimerService.stopwatchRunning ? `T+${missionTime(TimerService.stopwatchTime / 100)}`
        : `T+${missionTime(uptimeSeconds)}`
    // 0..1 through the current Pomodoro lap, -1 without one
    readonly property real missionProgress: !TimerService.pomodoroRunning ? -1
        : Math.max(0, Math.min(1, 1 - TimerService.pomodoroSecondsLeft / Math.max(1, TimerService.pomodoroLapDuration)))

    property real downloadRate: 0 // bytes per second
    property real uploadRate: 0
    property bool hasTemperature: tempFile.path != ""
    property real temperature: 0 // °C
    property var lastNet: null
    property list<real> coreLoads: [] // 0..1 for each CPU thread
    property var lastCores: []
    property real mediaX: -1 // Where the media dial starts, for its popup

    readonly property real totalRate: downloadRate + uploadRate

    property bool hasGpu: false
    property real gpuUsage: 0 // 0..1
    property real gpuTemperature: 0 // °C
    property real gpuMemoryUsed: 0 // MiB
    property real gpuMemoryTotal: 1

    property var rootDisk: null // { used, free } in bytes
    property var homeDisk: null // null when /home is on the root file system

    // Logarithmic: 1 KB/s reads as empty, 125 MB/s (1 Gbit/s) as full
    function rateLevel(bytes: real): real {
        return Math.max(0, Math.min(1, Math.log10(Math.max(bytes, 1000) / 1000) / Math.log10(125000)));
    }

    function sizeText(bytes: real): string {
        const gb = bytes / 1073741824;
        return gb >= 1000 ? `${(gb / 1024).toFixed(1)} TB` : `${Math.round(gb)} GB`;
    }

    function readDisks(text: string): void {
        const rows = text.trim().split("\n").slice(1).map(line => line.trim().split(/\s+/));
        const disk = row => row ? ({ used: Number(row[1]), free: Number(row[2]) }) : null;
        rootDisk = disk(rows[0]);
        homeDisk = rows.length > 1 && rows[1][0] !== rows[0][0] ? disk(rows[1]) : null;
    }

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
            readNow(uptimeFile);
            root.uptimeSeconds = Number(uptimeFile.text().split(" ")[0]) || 0;
            if (Math.abs(root.uptimeSeconds - root.bootAge) >= 60 || root.bootAge === 0) root.bootAge = root.uptimeSeconds;
        }
    }

    function readCores(): void {
        const now = [];
        const loads = [];
        for (const line of coreFile.text().split("\n")) {
            if (!/^cpu\d/.test(line)) continue;
            const v = line.split(/\s+/).slice(1, 9).map(Number);
            const total = v.reduce((a, b) => a + b, 0);
            const idle = v[3] + v[4];
            const last = lastCores[now.length];
            now.push({ total: total, idle: idle });
            const span = last ? total - last.total : 0;
            loads.push(span > 0 ? Math.max(0, Math.min(1, 1 - (idle - last.idle) / span)) : 0);
        }
        lastCores = now;
        coreLoads = loads;
    }

    // One 30 fps clock for all gliding values: every frame redraws the whole bar, so a
    // regular animation would do that at the full refresh rate of the screen
    signal frame()
    property int framesLeft: 0
    function glide(): void {
        framesLeft = 30;
    }
    Timer {
        interval: 33
        running: root.framesLeft > 0
        repeat: true
        onTriggered: {
            root.framesLeft--;
            root.frame();
        }
    }

    // Without the wait, text() still returns the contents of the previous poll
    function readNow(file: FileView): void {
        file.reload();
        file.waitForJob();
    }

    function refresh(): void {
        readNow(coreFile);
        readCores();
        readNow(netFile);
        readNetwork();
        if (hasTemperature) {
            readNow(tempFile);
            temperature = (Number(tempFile.text()) || 0) / 1000;
        }
    }

    // Follows the shell's own resource poll, so everything redraws in one frame.
    // A full history changes twice per poll (push, shift); a second read with no time passed would zero the loads.
    Connections {
        target: ResourceUsage
        function onCpuUsageHistoryChanged() {
            Qt.callLater(root.refresh);
        }
    }

    FileView { id: coreFile; path: "/proc/stat"; blockLoading: true }

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: diskProcess.running = true
    }

    Process {
        id: diskProcess
        command: ["df", "-B1", "--output=source,used,avail", "/", "/home"]
        stdout: StdioCollector {
            onStreamFinished: root.readDisks(this.text)
        }
    }

    // Skipped on battery-powered machines: polling would keep a laptop's NVIDIA GPU awake
    Process {
        running: !Battery.available
        command: ["sh", "-c", "command -v nvidia-smi >/dev/null && exec nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits --id=0 --loop=3"]
        stdout: SplitParser {
            onRead: line => {
                const values = line.split(",").map(Number);
                if (values.length !== 4 || values.some(isNaN)) return;
                root.gpuUsage = values[0] / 100;
                root.gpuTemperature = values[1];
                root.gpuMemoryUsed = values[2];
                root.gpuMemoryTotal = values[3];
                root.hasGpu = true;
            }
        }
        onExited: root.hasGpu = false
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
