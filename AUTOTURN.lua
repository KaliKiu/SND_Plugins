--AUTHOR: KaliKiu

--[[
Requirements: 
    vnavmesh : Movement (https://puni.sh/api/repository/veyn)
    SND (SomethingNeedDoing): (https://love.puni.sh/ment.json)
    PandorasBox (https://love.puni.sh/ment.json)
    AutoRetainer (https://love.puni.sh/ment.json)
    Lifestream (https://github.com/NightmareXIV/MyDalamudPlugins/raw/main/pluginmaster.json)
    YesAlready
--]]

--!!DO NOT START SCRIPT FROM IDYLLSHIRE!!

--IPCDependencies
local IPCRequirements ={
    "vnavmesh",
  --"PandorasBox",
    "AutoRetainer",
    "Lifestream",
    "YesAlready"
}

--ITEMS ID + COUNT
local Tarnished = {
    TGB = {id=12680, count},
    TGC = {id=12676, count},
    TGSP = {id=12677, count},
    TGSH = {id=12675, count},
    TGP = {id=12678, count}
}

--CONSTANTS
local INVENTORY_MIN_SPACE = 40
local NORMAL = 0.4
local ITEM_MIN_COUNT = 60

--HELPER
local run = true

--WaitHelperFunction
local function SimpleWait(seconds)
    yield("/wait " .. seconds)
end

--LogHelperFunction
local function KaliLog(loggin)
    Dalamud.Log("[SND_AE]" .. loggin)
end

--Checks is IPCDependencies are installed
local function Requirements()
    local meow = IPC.GetAvailablePlugins()
    for _, name in ipairs(IPCRequirements) do
        local installed = false
        for i = 0, meow.Length - 1 do
            if not (name == meow[i]) then
            else
                KaliLog("Installed : " .. name)
                installed = true
                goto continue
            end
        end
        ::continue::
        if not installed then
            KaliLog("Not Installed! : " .. name)
            return false
        end
    end
    return true
end

--Sets up the plugin, checks for edgecases that'd crash the plugin
local function Pre()
    if not Requirements() then
        run = false
        return false
    end

    for key, item in pairs(Tarnished) do
        item.count = Inventory.GetItemCount(item.id)
        KaliLog(key .. " count: " .. item.count)
    end
    local meow = 0;
    for key, item in pairs(Tarnished) do
        if item.count > meow then
            if item.id == 12680 then
                goto continue
            end
            meow = item.count
        end
        ::continue::
    end
    if meow < 30 then
        KaliLog("Not enough items")
        run = false
        yield("/snd stop AUTO")
    end

    if Inventory.GetFreeInventorySlots() < INVENTORY_MIN_SPACE then
        KaliLog("Not enough space in Inventory")
        return false
    end
    return true
end

--Teleports to Idyllshire
local function Tp()
    if(IPC.Lifestream.GetRealTerritoryType() == 478) then
        return
    end

    KaliLog("Traveling to Idyllshire...")
    IPC.Lifestream.Teleport(75, 0)

    while IPC.Lifestream.GetRealTerritoryType() ~= 478 do
        SimpleWait(NORMAL)
        KaliLog("waiting..")
    end
    SimpleWait(5)
end

--Vnavmesh to Exchange
local function SabinaSetup()
    KaliLog("Walking to Sabina...")
    yield("/vnavmesh moveto -19.45 211 -36.3")
    SimpleWait(10)

    while Player.IsMoving do
        SimpleWait(1)
    end
    yield("/target Sabina")
    yield("/interact")
    while not Addons.GetAddon("SelectIconString").Ready do
        SimpleWait(NORMAL)
        KaliLog("waiting..")
    end
    yield("/callback SelectIconString true 0")
    while not Addons.GetAddon("SelectString").Ready do
        SimpleWait(NORMAL)
        KaliLog("waiting..")
    end
end

--Exchanges for all 3 index
local function Exchange(index)
    KaliLog("Exchange " .. index .. "meow")
    local cases = {
        [0] = 22,
        [1] = 13,
        [2]  =17,
    }
    local runs = cases[index]
    yield("/callback SelectString true ".. index)
    while not Addons.GetAddon("ShopExchangeItem").Ready do
        SimpleWait(NORMAL)
        KaliLog("waiting..")
    end
    SimpleWait(NORMAL)
    for i = 2, runs do
        yield("/callback ShopExchangeItem true 0 " .. i .. " 1")
        SimpleWait(NORMAL)
        yield("/click ShopExchangeItemDialog Exchange")
        SimpleWait(1)
    end
    yield("/pcall ShopExchangeItem true -1")
    SimpleWait(3)
end

--Sets up Grand Company Exchange
local function SetupSerpent()
    yield("/pcall SelectString true -1")
    SimpleWait(2)

    gcDeliverDone = false
    yield("/autoretainer deliver")

    local idleTicks = 0
    while idleTicks < 4 do
        if IPC.AutoRetainer.IsBusy() then
            idleTicks = 0
        else
            idleTicks = idleTicks + 1
        end
        SimpleWait(0.5)
    end
    KaliLog("Seals Exchange Complete")
    SimpleWait(2)
end

--HelperFunction
local function ExchangeTarnished()
    Exchange(0)
    Exchange(1)
    Exchange(2)
    KaliLog("Sabina Exchange Complete")
end

--HelperFunction
local function ExchangeSeals()
    SimpleWait(2)
    SetupSerpent()
end

--meow
while(run) do
    if Pre() then
        Tp()
        SabinaSetup()
        ExchangeTarnished()
        ExchangeSeals()
    else
        SimpleWait(1)
    end
end