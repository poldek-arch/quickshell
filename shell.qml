import Quickshell
import Quickshell.Io
import QtQuick
import qs.modules

ShellRoot {
    id: root

    property var allTags: []

    // MangoWM tag listener (unchanged)
    Process {
        command: ["mmsg", "watch", "all-tags"]
        running: true

        stdout: SplitParser {
            onRead: data => {
                try {
                    const result = JSON.parse(data)

                    if (result.all_tags)
                        root.allTags = result.all_tags

                } catch (error) {
                    console.warn("Tag update error:", error)
                }
            }
        }
    }

    Variants {
        model: Quickshell.screens

        ScreenScope {
            allTags: root.allTags
        }
    }
}
