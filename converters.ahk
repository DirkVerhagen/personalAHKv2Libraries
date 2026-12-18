/************************************************************************
 * @description
 * @author
 * @date 2026/05/19
 * @version 0.0.0
 ***********************************************************************/

/**
 * 
 * @param strArray An array of strings
 * @param {String} delimiter The symbol used to separate them in the result string
 * @returns {String} The array returned as a string formatted as val1 delimiter val2 delimiter etc.
 */
JoinStrings(strArray, delimiter := ", ") {
    result := ""
    for index, value in strArray {
        result .= (index == 1 ? "" : delimiter) . value
    }
    return result
}

/**
 * 
 * @param time1 Time 1 formatted as HH:MM:SS
 * @param time2 Time 2 formatted as HH:MM:SS (or without hours/minutes)
 * @returns {Float | Integer} Difference between the two times in seconds (can use secondsToTimeString to convert)
 */
ShortTimeStringsDifference(time1, time2) {
    time1Seconds := convertShortStringToSeconds(time1)
    time2Seconds := convertShortStringToSeconds(time2)
    diff := Abs(time2Seconds - time1Seconds)
    return diff
}


/**
 * 
 * @param seconds total number of seconds
 * @returns {String} Outputs a string formatted as hh:mm:ss (or mm:ss or ss)
 */
secondsToTimeString(seconds) {
    hours := Floor(seconds / 3600)
    minutes := Floor(Mod(seconds, 3600) / 60)
    newSeconds := Floor(Mod(seconds, 60))


    if (seconds < 0) {
        return "No time!"
    }

    if (hours < 1)
        formattedTime := Format("{:02d}:{:02d}", minutes, newSeconds)
    else
        formattedTime := Format("{:02d}:{:02d}:{:02d}", hours, minutes, newSeconds)


    return formattedTime
}
/**
 * Given a string in hh:mm:ss format this function returns the number of seconds
 * @param str A time string in the format hh:mm:ss
 * @returns {Integer} The number of seconds this string represents
 */
convertShortStringToSeconds(str) {
    if !RegExMatch(str, "(\d+:[\d:]+)", &match)
        return 0

    parts := StrSplit(match[1], ":")
    seconds := 0

    if (parts.Length == 3) { ; H:MM:SS
        seconds += parts[1] * 3600 ; Uren
        seconds += parts[2] * 60   ; Minuten
        seconds += parts[3]        ; Seconden
    } else if (parts.Length == 2) { ; MM:SS
        seconds += parts[1] * 60   ; Minuten
        seconds += parts[2]        ; Seconden
    } else if (parts.Length == 1) { ; SS
        seconds += parts[1]
    }
    else { ;not able to split the string
        return -1
    }
    if (IsNumber(seconds))
        return seconds
    else return -1
}
/**
 * Converts a string in the form of x hours, y minutes, z seconds of a hours, b minutes and c seconds to the second value for a:b:c
 * @param str The entire long timestring
 * @returns {Integer | Float} Total time in seconds
 */
convertLongTimeStringToTotalSeconds(str) {
    totalSec := 0

    ; We look at the part after " of " to get the total duration
    if RegExMatch(str, "of (.*)", &match) {
        durationPart := match[1]

        ; Extract Hours
        if RegExMatch(durationPart, "(\d+) hour", &h)
            totalSec += h[1] * 3600

        ; Extract Minutes
        if RegExMatch(durationPart, "(\d+) minute", &m)
            totalSec += m[1] * 60

        ; Extract Seconds
        if RegExMatch(durationPart, "(\d+) second", &s)
            totalSec += s[1]
    }
    else {
        return 0
    }

    return Number(totalSec)
}

/**
 * * Converts a string in the form of x hours, y minutes, z seconds of a hours, b minutes and c seconds to the second value for x:y:z
 * @param str The entire long timestring
 * @returns {Integer | Float} Number of seconds that have elapsed
 */
convertLongTimeStringToPlayedSeconds(str) {
    playedSeconds := 0

    ; Look at the part BEFORE " of " to get the current elapsed time
    if RegExMatch(str, "(.*) of", &match) {
        currentPart := match[1]

        ; Extract Hours (x)
        if RegExMatch(currentPart, "(\d+) hour", &h)
            playedSeconds += h[1] * 3600

        ; Extract Minutes (y)
        if RegExMatch(currentPart, "(\d+) minute", &m)
            playedSeconds += m[1] * 60

        ; Extract Seconds (z)
        if RegExMatch(currentPart, "(\d+) second", &s)
            playedSeconds += s[1]
    }
    else {
        return 0
    }

    return Number(playedSeconds)
}
#SuspendExempt true
BoolToStr(val) => val ? "true" : "false"
BoolToEnDisStr(val) => val ? "Enabled" : "Disabled"
BoolToRunSuspendStr(val) => val ? "Running" : "Suspended"

/**
 * Cycles over an array by a defined increment so you dont have to think about doing modulo math on a 1 indexed array
 * @param collection The array to cycle over
 * @param index The current index
 * @param {Integer} increment The amount to shift in the array, default is one
 * @returns {Number} The new index
 */
cycleArrayIndex(collection, index, increment := 1) {
    i := index
    i := i + increment
    i += collection.Length
    i := Mod(i - 1, collection.Length) + 1

    return i
}
getNextCycleItem(collection, currentindex) {
    newIndex := cycleArrayIndex(collection, currentindex)

    return collection[newIndex]
}
arrayIndexToMultiSelectString(index, items, cycling := false) {
    output := ""
    if (cycling)
        output .= "< "
    for i, item in items {
        ;; add to the string
        if (i == index) {
            output .= " [" . StrUpper(items[i]) . "]"
        }
        else {
            output .= " " . items[i]
        }
    }
    if (cycling)
        output .= " >"
    return output
}
/**
 * Given an array of options and an index returns a string formatted as Previous Item (first 5 chars) < [ CURRENT ITEM (caps) ] > Next item (first 5 chars)
 * @param index Currently selected index of array
 * @param items An array of items to show
 * @returns {String} The formatted string to show
 */
arrayIndexToCarousselString(index, items, layout := "horizontal") {

    mainItem := items[index]

    leftItemIndex := Mod(index - 2 + items.Length, items.Length) + 1 ; we pretend arrays start at 1 for ahk's sake
    rightItemIndex := Mod(Index, items.Length) + 1
    leftItem := items[leftItemIndex]
    rightItem := items[rightItemIndex]
    carousselString := ""
    switch layout {
        case "horizontal":
            carousselString := SubStr(leftItem, 1, 5) . "< [" . StrUpper(mainItem) . "] >" . SubStr(rightItem, 1, 5)
        case "vertical":
            carousselString := leftItem . "`n[" . StrUpper(mainItem) . "]`n" . rightItem
    }

    return carousselString
}

/**
 * 
 * @param timeString A string containing a time formatted as HH:MM:SS (all optional parts)
 * @returns {Number} The number of seconds it represents
 */
TimeToSecs(timeString) { ; MIGHT BE DUPLICATE OF CONVERTSHORT....
    ; Removes spaces and other things to keep an TT:TT:[TT] format
    timeString := RegExReplace(timeString, "[^\d:]")
    parts := StrSplit(timeString, ":")

    seconds := 0
    if (parts.Length = 2) { ; MM:SS
        seconds := (Integer(parts[1]) * 60) + Integer(parts[2])
    }
    else if (parts.Length = 3) { ; HH:MM:SS
        seconds := (Integer(parts[1]) * 3600) + (Integer(parts[2]) * 60) + Integer(parts[3])
    }

    return seconds
}
/**
 * Returns the index n of an array for the n-th entry matching the value specified
 * @param Arr Array in which the value will be searched
 * @param Value 
 * @returns {Any} Index of the value
 */
IndexOf(Arr, Value) {
    for i, v in Arr
        if (v = Value)
            return i
    return 0 ; Returns 0 if not found
}

/**
 * Returns an array containing the keys or values of a map object. The indices will be in alphanumeric order of the keys
 * @param m Map object to be converted
 * @param {String} mode Use "keys" to return an array of the keys, and "values" to return an array of the values
 * @returns {Array} Array object containing the specified keys or values
 */
MapToArray(m, mode := "keys") {
    arr := []
    for k, v in m {
        if (mode = "keys")
            arr.Push(k)
        else if (mode = "values")
            arr.Push(v)
        else
            arr.Push([k, v])
    }
    return arr
}