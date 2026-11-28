; Public hooks called by placement/upgrade and Smart calibration.

ServiceSummerCards(force := false) {
    global mode, CARD_ENABLED, rblxID, CARD_OFFER_ACTIVE, CARD_INPUT_BLOCKED, CARD_ACTION_BUSY
    static busy := false, lastCheck := 0
    if (busy || !CARD_ENABLED || mode != "Summer Event" || !WinActive(rblxID))
        return false
    if (!force && A_TickCount - lastCheck < 350)
        return false
    lastCheck := A_TickCount
    busy := true
    try {
        if (!CARD_OFFER_ACTIVE && !CardScreenVisible(force || CARD_INPUT_BLOCKED)) {
            ; UnitActionAllowed can see a brief offer that disappears before
            ; WaitForCardChoice starts. Smart checks the lock before it calls
            ; UnitActionAllowed again, so this orphan lock must recover here.
            if CARD_INPUT_BLOCKED && !CARD_ACTION_BUSY && WinActive(rblxID) {
                CARD_INPUT_BLOCKED := false
                ProcessLog("Card: board gone; released pending input lock and resuming units")
            }
            return false
        }
        if CapysResultScreenVisible()
            return false
        ; WaitForCardChoice clears the ghost after confirming the offer is visible.
        WaitForCardChoice(mode)
        return true
    } finally {
        busy := false
        lastCheck := A_TickCount
    }
}

UnitActionAllowed(freshCard := false, freshResult := false) {
    global rblxID, mode, CARD_ACTION_BUSY, CARD_INPUT_BLOCKED, CARD_OFFER_ACTIVE
    if (!WinActive(rblxID) || CARD_ACTION_BUSY || CARD_OFFER_ACTIVE)
        return false
    if CARD_INPUT_BLOCKED {
        if CardScreenVisible(freshCard)
            return false
        CARD_INPUT_BLOCKED := false
    }
    if (mode = "Summer Event" && CardScreenVisible(freshCard)) {
        CARD_INPUT_BLOCKED := true
        return false
    }
    ; Results take priority over selecting/placing/upgrading another unit.
    return !CapysResultScreenVisible(freshResult ? 0 : 1000)
}

CardEngineBlocksInput() {
    global CARD_ACTION_BUSY, CARD_INPUT_BLOCKED
    return CARD_ACTION_BUSY || CARD_INPUT_BLOCKED
}
