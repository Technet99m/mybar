pragma ComponentBehavior: Bound

import Quickshell

ShellRoot {
    Theme { id: sharedTheme }

    Variants {
        model: Quickshell.screens
        Bar { theme: sharedTheme }
    }
}
