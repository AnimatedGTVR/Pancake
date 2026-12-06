import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Scope {
    id: root

    property alias server: notificationServer
    property alias history: historyData.items
    property var pendingEntries: []
    readonly property var visibleHistory: pendingEntries.concat(Array.isArray(history) ? history : [])
    readonly property int count: visibleHistory.length
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME")
        || Quickshell.env("HOME") + "/.local/state"
    readonly property string historyPath: stateHome + "/pancake/notifications.json"
    property var liveNotifications: ({})
    property int sequence: 0
    readonly property int historyLimit: 100

    function mergePending(): void {
        const stored = Array.isArray(history) ? history : []
        const shouldWrite = pendingEntries.length > 0 || !Array.isArray(history)
            || stored.length > historyLimit
        const merged = pendingEntries.concat(stored)
        if (merged.length > historyLimit)
            merged.length = historyLimit
        pendingEntries = []
        if (shouldWrite)
            historyData.items = merged
    }

    function remember(notification): void {
        if (notification.transient)
            return

        sequence += 1
        const key = Date.now().toString() + "-" + notification.id + "-" + sequence
        const entry = {
            key: key,
            appName: notification.appName || "Notification",
            appIcon: notification.appIcon || "",
            desktopEntry: notification.desktopEntry || "",
            summary: notification.summary || "",
            body: notification.body || "",
            urgency: Number(notification.urgency),
            receivedAt: Date.now()
        }

        if (historyFile.loaded) {
            const nextHistory = Array.isArray(history) ? history.slice() : []
            nextHistory.unshift(entry)
            if (nextHistory.length > historyLimit)
                nextHistory.length = historyLimit
            historyData.items = nextHistory
        } else {
            const nextPending = pendingEntries.slice()
            nextPending.unshift(entry)
            if (nextPending.length > historyLimit)
                nextPending.length = historyLimit
            pendingEntries = nextPending
        }

        const nextLive = Object.assign({}, liveNotifications)
        nextLive[key] = notification
        liveNotifications = nextLive
        notification.closed.connect(() => root.forgetLive(key))
    }

    function forgetLive(key): void {
        if (!liveNotifications[key])
            return
        const nextLive = Object.assign({}, liveNotifications)
        delete nextLive[key]
        liveNotifications = nextLive
    }

    function keyForNotification(notification): string {
        const keys = Object.keys(liveNotifications)
        for (let i = 0; i < keys.length; i++) {
            if (liveNotifications[keys[i]] === notification)
                return keys[i]
        }
        return ""
    }

    function actionsFor(key): var {
        const notification = liveNotifications[key]
        return notification ? notification.actions : []
    }

    function canReply(key): bool {
        const notification = liveNotifications[key]
        return notification ? notification.hasInlineReply : false
    }

    function replyPlaceholder(key): string {
        const notification = liveNotifications[key]
        if (!notification || !notification.inlineReplyPlaceholder)
            return "Write a reply…"
        return notification.inlineReplyPlaceholder
    }

    function sendReply(key, replyText): void {
        const notification = liveNotifications[key]
        const reply = replyText.trim()
        if (!notification || !notification.hasInlineReply || !reply.length)
            return
        removeFromHistory(key)
        notification.sendInlineReply(reply)
    }

    function removeFromHistory(key): void {
        const nextHistory = []
        const stored = Array.isArray(history) ? history : []
        for (let i = 0; i < stored.length; i++) {
            if (stored[i].key !== key)
                nextHistory.push(stored[i])
        }
        historyData.items = nextHistory
        const nextPending = []
        for (let j = 0; j < pendingEntries.length; j++) {
            if (pendingEntries[j].key !== key)
                nextPending.push(pendingEntries[j])
        }
        pendingEntries = nextPending
        forgetLive(key)
    }

    function dismissEntry(entry): void {
        const notification = liveNotifications[entry.key]
        removeFromHistory(entry.key)
        if (notification)
            notification.dismiss()
    }

    function dismissNotification(notification): void {
        const key = keyForNotification(notification)
        if (key.length)
            removeFromHistory(key)
        notification.dismiss()
    }

    function clearAll(): void {
        const live = notificationServer.trackedNotifications.values.slice()
        historyData.items = []
        pendingEntries = []
        liveNotifications = ({})
        for (let i = 0; i < live.length; i++)
            live[i].dismiss()
    }

    FileView {
        id: historyFile
        path: root.historyPath
        watchChanges: true
        atomicWrites: true
        printErrors: false

        onFileChanged: reload()
        onLoaded: root.mergePending()
        onAdapterUpdated: writeAdapter()
        onSaved: {
            if (!loaded)
                reload()
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter()
        }

        JsonAdapter {
            id: historyData
            property var items: []
        }
    }

    NotificationServer {
        id: notificationServer
        keepOnReload: false
        persistenceSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        bodyHyperlinksSupported: false
        bodyImagesSupported: true
        actionsSupported: true
        actionIconsSupported: false
        imageSupported: true
        inlineReplySupported: true

        onNotification: notification => {
            notification.tracked = true
            root.remember(notification)
        }
    }
}
