import QtQuick

import qs.Ui as Ui

Ui.BarWidget {
    id: root
    moduleName: "io.github.henniedebruin.swiftwall"

    property var service: bar && bar.shell ? bar.shell.serviceFor(moduleName) : null
    readonly property bool showCountdown: setting("showCountdown", false) === true
    readonly property bool opened: panelLoader.item ? panelLoader.item.opened : false
    readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing : false
    readonly property bool paused: service ? service.status.paused === true : false
    readonly property bool protectivelySuspended: service ? !!service.status.protective_suspension : false
    readonly property string stateText: !service ? "Service unavailable" : !service.online
        ? (service.error || "Swiftwall is offline") : protectivelySuspended
        ? "Protectively suspended" + (paused ? " · Explicitly paused" : "")
          + ": " + String(service.status.protective_suspension) + " · Resume manually when ready"
        : paused ? "Explicitly paused" : String(service.status.state || "Connected")
    readonly property bool countdownVisible: visible && (showCountdown || opened)
    readonly property bool ticking: countdownVisible && service !== null && service.online
                                   && !paused && !protectivelySuspended && service.countdownDeadline > 0
    property double now: Date.now()
    readonly property var frozenSeconds: service ? service.status.paused_remaining_seconds : null
    readonly property bool hasCountdown: service !== null && service.online && !protectivelySuspended
        && (paused ? typeof frozenSeconds === "number" && isFinite(frozenSeconds) && frozenSeconds >= 0
                   : service.countdownDeadline > 0)
    readonly property int secondsRemaining: !hasCountdown ? 0 : paused ? Math.ceil(frozenSeconds)
        : Math.max(0, Math.ceil((service.countdownDeadline - now) / 1000))
    readonly property string countdownText: hasCountdown
        ? Math.floor(secondsRemaining / 60) + ":" + (secondsRemaining % 60 < 10 ? "0" : "") + secondsRemaining % 60 : "—"

    function open() { if (panelLoader.item) panelLoader.item.open() }
    function close() { if (panelLoader.item) panelLoader.item.close() }
    function toggle() { if (panelLoader.item) panelLoader.item.toggle() }
    function closeForPopoutSwitch() { if (panelLoader.item) panelLoader.item.closeForPopoutSwitch() }
    function resync() {
        now = Date.now()
        if (countdownVisible && service && service.online) service.requestStatus()
    }
    function setShowCountdown(value) {
        let entry = { id: moduleName }
        for (const key in settings) if (key !== "id") entry[key] = settings[key]
        entry.showCountdown = value
        settings = entry
        if (bar && bar.shell && typeof bar.shell.updateEntryInline === "function")
            bar.shell.updateEntryInline(moduleName, entry)
    }
    function injectPanel() {
        let target = panelLoader.item
        if (!target) return
        target.bar = bar
        target.anchorItem = button
        target.hostWidget = root
        target.service = service
        target.settings = settings
    }
    onBarChanged: injectPanel()
    onServiceChanged: injectPanel()
    onSettingsChanged: injectPanel()
    onCountdownVisibleChanged: if (countdownVisible) resync()
    onTickingChanged: now = Date.now()

    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight

    Timer {
        interval: 1000
        repeat: true
        running: root.ticking
        onTriggered: {
            let current = Date.now()
            if (Math.abs(current - root.now - 1000) > 5000 && root.service) root.service.requestStatus()
            root.now = current
        }
    }
    Connections {
        target: root.service
        function onCountdownDeadlineChanged() { root.now = Date.now() }
    }
    Loader {
        id: panelLoader
        active: true
        source: Qt.resolvedUrl("Panel.qml")
        visible: false
        onLoaded: { root.injectPanel(); Qt.callLater(root.injectPanel) }
    }
    Ui.WidgetButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        tooltipText: {
            if (!root.service) return "Swiftwall · Service unavailable"
            if (!root.service.online) return "Swiftwall · " + (root.service.error || root.service.connectionState)
            let lines = ["Swiftwall · " + root.stateText]
            if (root.countdownVisible && root.hasCountdown)
                lines.push((root.paused ? "Remaining time " : "Next wallpaper in ") + root.countdownText)
            else if (root.service.status.no_schedule_reason)
                lines.push(String(root.service.status.no_schedule_reason))
            if (root.service.error) lines.push(root.service.error)
            if (root.service.status.error) lines.push(String(root.service.status.error))
            return lines.join("\n")
        }
        Accessible.role: Accessible.Button
        Accessible.name: "Swiftwall wallpaper controls"
        Accessible.description: tooltipText
        Accessible.onPressAction: root.toggle()
        text: "󰸉 " + (!root.service || !root.service.online ? "󰅙" : root.paused || root.protectivelySuspended ? "󰏤" : "󰐊")
              + (root.showCountdown && !root.vertical && root.service && root.service.online ? " " + root.countdownText : "")
        onPressed: b => { if (b === Qt.LeftButton) root.toggle() }
    }
}
