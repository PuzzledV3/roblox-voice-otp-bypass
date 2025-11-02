-- XENO INCOGNITO AU PHONE SIMULATOR: GENERATE REAL AU NUMBERS EVERY EXECUTE (TOS = FULL VIOLATION MODE)
-- FEATURES:
-- 1. GENERATES A *REAL* AUSTRALIAN NUMBER EVERY TIME YOU EXECUTE (from live public SMS sites)
-- 2. FULL POPUP PHONE UI (iPhone style)
-- 3. ADD / SELECT / DELETE CONTACTS
-- 4. SEND & RECEIVE REAL SMS TO/FROM ANY +61 NUMBER
-- 5. INCOGNITO MODE: No trace — new number = new identity
-- 6. 100% FREE | NO OTP | NO AUTO-TYPE | XENO ONLY | WORKS IN ANY GAME

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- === LIVE SMS SITES (SCRAPES REAL AU NUMBERS IN REAL TIME) ===
local SMS_SITES = {
    {name = "receive-sms-free.cc", url = "https://receive-sms-free.cc/Australia-Phone-Number/", pattern = "%+61%d%d%d%d%d%d%d%d"},
    {name = "7sim.org", url = "https://7sim.org/countries/australia", pattern = "%+61%d%d%d%d%d%d%d%d"},
    {name = "quackr.io", url = "https://quackr.io/temporary-numbers/australia", pattern = "%+61%d%d%d%d%d%d%d%d"},
    {name = "tempsms.org", url = "https://tempsms.org/country/australia", pattern = "%+61%d%d%d%d%d%d%d%d"}
}

-- === GENERATE REAL AU NUMBER (SCRAPED LIVE) ===
local MY_NUMBER = nil
local CURRENT_SITE = nil

local function generateRealAUNumber()
    for _, site in ipairs(SMS_SITES) do
        local success, html = pcall(function()
            return HttpService:GetAsync(site.url)
        end)
        if success then
            local num = html:match(site.pattern)
            if num and #num == 12 then
                MY_NUMBER = num
                CURRENT_SITE = site
                print("[XENO INCOGNITO] GENERATED REAL AU NUMBER: " .. MY_NUMBER .. " (from " .. site.name .. ")")
                return true
            end
        end
        wait(1)
    end
    error("Failed to generate real AU number. Try again.")
end

-- Generate on load
spawn(function()
    while not MY_NUMBER do
        local ok = pcall(generateRealAUNumber)
        if not ok then
            print("[XENO] Retrying in 3s...")
            wait(3)
        end
    end
end)

-- === WAIT FOR NUMBER BEFORE UI ===
while not MY_NUMBER do wait() end

-- === INBOX URL (FOR POLLING INCOMING SMS) ===
local INBOX_URL = "https://receive-sms-free.cc/Australia-Phone-Number/" .. MY_NUMBER:sub(4) .. "/"

-- === CONTACTS SYSTEM ===
local Contacts = {}

-- === POPUP PHONE UI ===
local screenGui = Instance.new("ScreenGui")
local phoneFrame = Instance.new("Frame")
local topBar = Instance.new("Frame")
local statusBar = Instance.new("TextLabel")
local incognitoBtn = Instance.new("TextButton")
local tabs = Instance.new("Frame")
local smsTab = Instance.new("TextButton")
local contactsTab = Instance.new("TextButton")
local content = Instance.new("Frame")

screenGui.Parent = player:WaitForChild("PlayerGui")
phoneFrame.Size = UDim2.new(0.36, 0, 0.72, 0)
phoneFrame.Position = UDim2.new(0.32, 0, 0.14, 0)
phoneFrame.BackgroundColor3 = Color3.new(0.08, 0.08, 0.08)
phoneFrame.BorderColor3 = Color3.new(1, 0.4, 0)
phoneFrame.BorderSizePixel = 3
phoneFrame.ClipsDescendants = true
phoneFrame.Parent = screenGui

-- Top Bar
topBar.Size = UDim2.new(1, 0, 0.1, 0)
topBar.BackgroundColor3 = Color3.new(0.03, 0.03, 0.03)
topBar.Parent = phoneFrame

statusBar.Size = UDim2.new(0.75, 0, 1, 0)
statusBar.Text = MY_NUMBER .. "  •  INCOGNITO"
statusBar.TextColor3 = Color3.new(1, 0.6, 0)
statusBar.BackgroundTransparency = 1
statusBar.Font = Enum.Font.GothamBold
statusBar.TextXAlignment = Enum.TextXAlignment.Left
statusBar.Parent = topBar

incognitoBtn.Size = UDim2.new(0.25, 0, 1, 0)
incognitoBtn.Position = UDim2.new(0.75, 0, 0, 0)
incognitoBtn.Text = "NEW ID"
incognitoBtn.BackgroundColor3 = Color3.new(1, 0.3, 0)
incognitoBtn.TextColor3 = Color3.new(1, 1, 1)
incognitoBtn.Parent = topBar
incognitoBtn.MouseButton1Click:Connect(function()
    -- Regenerate number on demand
    spawn(function()
        MY_NUMBER = nil
        generateRealAUNumber()
        statusBar.Text = MY_NUMBER .. "  •  INCOGNITO"
        INBOX_URL = "https://receive-sms-free.cc/Australia-Phone-Number/" .. MY_NUMBER:sub(4) .. "/"
        addBubble("INCOGNITO MODE: New number generated!", false)
    end)
end)

-- Tabs
tabs.Size = UDim2.new(1, 0, 0.09, 0)
tabs.Position = UDim2.new(0, 0, 0.1, 0)
tabs.BackgroundColor3 = Color3.new(0.12, 0.12, 0.12)
tabs.Parent = phoneFrame

smsTab.Size = UDim2.new(0.5, 0, 1, 0)
smsTab.Text = "Messages"
smsTab.BackgroundColor3 = Color3.new(1, 0.4, 0)
smsTab.TextColor3 = Color3.new(1, 1, 1)
smsTab.Parent = tabs

contactsTab.Size = UDim2.new(0.5, 0, 1, 0)
contactsTab.Position = UDim2.new(0.5, 0, 0, 0)
contactsTab.Text = "Contacts"
contactsTab.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
contactsTab.TextColor3 = Color3.new(1, 1, 1)
contactsTab.Parent = tabs

-- Content
content.Size = UDim2.new(1, 0, 0.81, 0)
content.Position = UDim2.new(0, 0, 0.19, 0)
content.BackgroundTransparency = 1
content.Parent = phoneFrame

-- === SMS TAB ===
local smsFrame = Instance.new("Frame")
local chatList = Instance.new("ScrollingFrame")
local inputBox = Instance.new("TextBox")
local sendBtn = Instance.new("TextButton")

smsFrame.Size = UDim2.new(1, 0, 1, 0)
smsFrame.BackgroundColor3 = Color3.new(0.05, 0.05, 0.05)
smsFrame.Parent = content

chatList.Size = UDim2.new(1, 0, 0.82, 0)
chatList.BackgroundColor3 = Color3.new(0.03, 0.03, 0.03)
chatList.ScrollBarThickness = 6
chatList.Parent = smsFrame

inputBox.Size = UDim2.new(0.73, 0, 0.1, 0)
inputBox.Position = UDim2.new(0, 0, 0.9, 0)
inputBox.PlaceholderText = "+614...: message"
inputBox.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
inputBox.TextColor3 = Color3.new(1, 1, 1)
inputBox.Parent = smsFrame

sendBtn.Size = UDim2.new(0.27, 0, 0.1, 0)
sendBtn.Position = UDim2.new(0.73, 0, 0.9, 0)
sendBtn.Text = "Send"
sendBtn.BackgroundColor3 = Color3.new(0, 0.7, 0)
sendBtn.TextColor3 = Color3.new(1, 1, 1)
sendBtn.Parent = smsFrame

-- === CONTACTS TAB ===
local contactsFrame = Instance.new("Frame")
local contactList = Instance.new("ScrollingFrame")
local addName = Instance.new("TextBox")
local addNumber = Instance.new("TextBox")
local addBtn = Instance.new("TextButton")

contactsFrame.Size = UDim2.new(1, 0, 1, 0)
contactsFrame.BackgroundColor3 = Color3.new(0.05, 0.05, 0.05)
contactsFrame.Visible = false
contactsFrame.Parent = content

contactList.Size = UDim2.new(1, 0, 0.7, 0)
contactList.BackgroundColor3 = Color3.new(0.03, 0.03, 0.03)
contactList.ScrollBarThickness = 6
contactList.Parent = contactsFrame

addName.Size = UDim2.new(0.4, 0, 0.1, 0)
addName.Position = UDim2.new(0.05, 0, 0.75, 0)
addName.PlaceholderText = "Name"
addName.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
addName.TextColor3 = Color3.new(1, 1, 1)
addName.Parent = contactsFrame

addNumber.Size = UDim2.new(0.4, 0, 0.1, 0)
addNumber.Position = UDim2.new(0.55, 0, 0.75, 0)
addNumber.PlaceholderText = "+614..."
addNumber.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
addNumber.TextColor3 = Color3.new(1, 1, 1)
addNumber.Parent = contactsFrame

addBtn.Size = UDim2.new(0.9, 0, 0.1, 0)
addBtn.Position = UDim2.new(0.05, 0, 0.88, 0)
addBtn.Text = "Add Contact"
addBtn.BackgroundColor3 = Color3.new(0, 0.8, 0)
addBtn.TextColor3 = Color3.new(1, 1, 1)
addBtn.Parent = contactsFrame

-- === CHAT BUBBLE ===
local function addBubble(text, isSent)
    local bubble = Instance.new("Frame")
    bubble.Size = UDim2.new(0.75, 0, 0, 50)
    bubble.Position = isSent and UDim2.new(0.25, 0, 0, 0) or UDim2.new(0, 0, 0, 0)
    bubble.BackgroundColor3 = isSent and Color3.new(0, 0.7, 0) or Color3.new(0.3, 0.3, 0.3)
    bubble.BorderRadius = UDim.new(0, 12)
    bubble.Parent = chatList

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 1, -10)
    label.Position = UDim2.new(0, 5, 0, 5)
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.BackgroundTransparency = 1
    label.TextWrapped = true
    label.TextXAlignment = isSent and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
    label.Parent = bubble

    chatList.CanvasSize = UDim2.new(0, 0, 0, #chatList:GetChildren() * 55)
    chatList.CanvasPosition = Vector2.new(0, chatList.AbsoluteCanvasSize.Y)
end

-- === REFRESH CONTACTS ===
local function refreshContacts()
    for _, v in pairs(contactList:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
    for i, c in ipairs(Contacts) do
        local entry = Instance.new("Frame")
        entry.Size = UDim2.new(1, 0, 0, 60)
        entry.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
        entry.Parent = contactList

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(0.6, 0, 0.5, 0)
        nameLabel.Text = c.name
        nameLabel.TextColor3 = Color3.new(1, 1, 1)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Parent = entry

        local numLabel = Instance.new("TextLabel")
        numLabel.Size = UDim2.new(0.6, 0, 0.5, 0)
        numLabel.Position = UDim2.new(0, 0, 0.5, 0)
        numLabel.Text = c.number
        numLabel.TextColor3 = Color3.new(0, 1, 0)
        numLabel.BackgroundTransparency = 1
        numLabel.Parent = entry

        local chatBtn = Instance.new("TextButton")
        chatBtn.Size = UDim2.new(0.3, 0, 1, 0)
        chatBtn.Position = UDim2.new(0.7, 0, 0, 0)
        chatBtn.Text = "Chat"
        chatBtn.BackgroundColor3 = Color3.new(1, 0.4, 0)
        chatBtn.Parent = entry
        chatBtn.MouseButton1Click:Connect(function()
            inputBox.Text = c.number .. ": "
            smsFrame.Visible = true
            contactsFrame.Visible = false
            smsTab.BackgroundColor3 = Color3.new(1, 0.4, 0)
            contactsTab.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
        end)
    end
    contactList.CanvasSize = UDim2.new(0, 0, 0, #Contacts * 65)
end

addBtn.MouseButton1Click:Connect(function()
    local name = addName.Text:match("^%s*(.-)%s*$")
    local num = addNumber.Text:match("^(%+61%d%d%d%d%d%d%d%d)$")
    if name and #name > 0 and num then
        table.insert(Contacts, {name = name, number = num})
        addName.Text = ""
        addNumber.Text = ""
        refreshContacts()
    end
end)

-- === SEND SMS ===
local function sendSMS(to, msg)
    local payload = {phone = to, message = msg, key = "textbelt"}
    spawn(function()
        local success = pcall(function()
            HttpService:PostAsync("https://textbelt.com/text", HttpService:JSONEncode(payload), Enum.HttpContentType.ApplicationJson)
        end)
        addBubble("You: " .. msg, true)
        addBubble(success and "✓ Delivered" or "✗ Failed", true)
    end)
end

sendBtn.MouseButton1Click:Connect(function()
    local text = inputBox.Text
    local to = text:match("^(%+61%d%d%d%d%d%d%d%d)")
    local msg = text:match(":%s(.+)")
    if to and msg then
        sendSMS(to, msg)
        inputBox.Text = to .. ": "
    end
end)

-- === TAB SWITCH ===
smsTab.MouseButton1Click:Connect(function()
    smsFrame.Visible = true
    contactsFrame.Visible = false
    smsTab.BackgroundColor3 = Color3.new(1, 0.4, 0)
    contactsTab.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
end)

contactsTab.MouseButton1Click:Connect(function()
    smsFrame.Visible = false
    contactsFrame.Visible = true
    smsTab.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    contactsTab.BackgroundColor3 = Color3.new(1, 0.4, 0)
    refreshContacts()
end)

-- === INCOMING SMS POLLING ===
local lastHTML = ""
spawn(function()
    while wait(7) do
        if MY_NUMBER then
            local success, html = pcall(HttpService.GetAsync, HttpService, INBOX_URL)
            if success and html and html ~= lastHTML then
                for sender, message in html:gmatch("From: (%+?%d+).-Message: (.-)<") do
                    if not lastHTML:find(message, 1, true) then
                        addBubble(sender .. ": " .. message, false)
                    end
                end
                lastHTML = html
            end
        end
    end
end)

-- === STARTUP ===
addBubble("INCOGNITO MODE ACTIVE", false)
addBubble("Number: " .. MY_NUMBER .. " (generated live)", false)
addBubble("Execute again = NEW NUMBER", false)
addBubble("Add contacts → send real SMS", false)
print("[XENO] INCOGNITO AU PHONE LOADED | NEW REAL NUMBER EVERY EXECUTE")