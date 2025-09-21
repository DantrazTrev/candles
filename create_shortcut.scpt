(*
Candle App - macOS Shortcut Creator
This AppleScript creates a macOS Shortcut for toggling Wiz lights
*)

tell application "Shortcuts"
    set shortcutName to "Toggle Wiz Lights"
    set scriptPath to (path to home folder as string) & "HomeAutomation:toggle_lights.py"

    try
        -- Delete existing shortcut if it exists
        delete shortcut shortcutName
    end try

    -- Create new shortcut
    set newShortcut to make new shortcut with properties {name:shortcutName}

    -- Add shell script action to run the toggle script
    tell newShortcut
        set shellAction to make new action with properties {identifier:"is.workflow.actions.runshellscript"}
        tell shellAction
            set value of parameter "WFInput" to "python3 " & quoted form of POSIX path of scriptPath
            set value of parameter "WFInputType" to "Text"
        end tell
    end tell

    display dialog "✅ Shortcut 'Toggle Wiz Lights' created successfully!" & return & return & "You can now:" & return & "• Add it to your Control Center" & return & "• Assign a keyboard shortcut" & return & "• Use it with Siri" buttons {"OK"} default button "OK"

end tell