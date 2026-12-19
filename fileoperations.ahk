#include "..\JSON.ahk"

/**
 * Function that reads a specific JSON formatted file and returns its contents as a map. Depends on the JSON.ahk library by thqby.
 * It will return 0 if it cannot access the file or parse the JSON
 * @param {String} filename The name of the JSON file you want to read (has to be placed in the same folder as script)
 * @returns {Map} Returns a map that you can assign to a variable (eg, varName["settings"]["color"])
 */
readJSON(filename := "settings.json") {
    jsonFilePath := A_ScriptDir . "\" . filename
    if !FileExist(jsonFilePath) {
        MsgBox("Error: The file '" jsonFilePath "' was not found.")
        return 0
    }

    jsonText := FileRead(jsonFilePath, "UTF-8")

    try {
        parsedData := JSON.parse(jsonText)

        ; Return the Map containing all services and their grouped properties
        return parsedData

    } catch Error as err {
        MsgBox("Failed to parse JSON:`n" err.Message)
        return 0
    }
}