-- JEJE WEBHOOK | Fish It catch notification companion v1.8 Blue Glass | Here Only
-- Protocol matched to JEJE Collection v1.0.0 Pterodactyl Lite (POST /catch; GET /healthz).
-- No autofishing, game remote calls, private game hooks, or anti-cheat bypass.
-- Only use with sessions and data you are authorized to access.
-- Delta is an unofficial executor; its runtime and the actual Fish It UI have not been tested.
local CONFIG = {
    ENDPOINT = "https://jejehub.nekohost.id/catch", -- public gateway URL; no secret bundled
    ICON_IMAGE = "",         -- optional approved Roblox image asset: rbxassetid://123; default J mark
    TOKEN = "",              -- sender-only token, NEVER the admin token
    POPUP_PATH = "",         -- PlayerGui-relative path, e.g. ExampleGui/ExampleFrame (not a real Fish It path)
    USE_CATALOG_TIER = false,   -- candidate catalog is not authoritative; verify during calibration
    ASSUME_NORMAL = false,     -- enable only if verified that absent mutation means Normal
    ACCEPT_UNTAGGED_PUBLIC = true, -- Here catch messages do not contain a scope prefix
    HERE_CHANNEL = "Here", -- exact internal channel name; verify in Advanced if different from visible tab
}
local CATALOG = {
    {name="Midnight Blue Wildes Shark",tier="SECRET"},
    {name="Strawberry Choc Megalodon",tier="SECRET"},
    {name="Ancient Lochness Monster",tier="SECRET"},
    {name="Blocky Lochness Monster",tier="SECRET"},
    {name="Tribunal Withering Core",tier="SECRET"},
    {name="Emerald Winter Whale",tier="SECRET"},
    {name="Sky Blue Talon Shark",tier="SECRET"},
    {name="1x1x1x1 Comet Shark",tier="SECRET"},
    {name="Frostbite Leviathan",tier="FORGOTTEN"},
    {name="Spiritborn Axolotl",tier="SECRET"},
    {name="Winter Frost Shark",tier="SECRET"},
    {name="Dead Zombie Shark",tier="SECRET"},
    {name="ElRetro Gran Maja",tier="SECRET"},
    {name="Elshark Gran Maja",tier="SECRET"},
    {name="Cryoshade Glider",tier="SECRET"},
    {name="Icebreaker Whale",tier="SECRET"},
    {name="Lochness Monster",tier="SECRET"},
    {name="Skeleton Narwhal",tier="SECRET"},
    {name="Soulwake Express",tier="FORGOTTEN"},
    {name="Zombie Megalodon",tier="SECRET"},
    {name="Bloodmoon Whale",tier="SECRET"},
    {name="Depthseeker Ray",tier="SECRET"},
    {name="Elemental Hydra",tier="FORGOTTEN"},
    {name="Frostborn Shark",tier="SECRET"},
    {name="Ghost Worm Fish",tier="SECRET"},
    {name="Glacial Serpent",tier="SECRET"},
    {name="Gladiator Shark",tier="SECRET"},
    {name="Vineyard Kraken",tier="SECRET"},
    {name="Ashen Kingfish",tier="SECRET"},
    {name="Dark Megalodon",tier="SECRET"},
    {name="Mosasaur Shark",tier="SECRET"},
    {name="Withering Core",tier="SECRET"},
    {name="Ancient Whale",tier="SECRET"},
    {name="Armored Shark",tier="SECRET"},
    {name="Krampus Shark",tier="SECRET"},
    {name="Monster Shark",tier="SECRET"},
    {name="Talon Serpent",tier="SECRET"},
    {name="Trench Warden",tier="FORGOTTEN"},
    {name="Coral Reaper",tier="SECRET"},
    {name="Crystal Crab",tier="SECRET"},
    {name="Hacker Shark",tier="SECRET"},
    {name="Robot Kraken",tier="SECRET"},
    {name="Soulveil Koi",tier="SECRET"},
    {name="Zombie Shark",tier="SECRET"},
    {name="Eerie Shark",tier="SECRET"},
    {name="Ghost Shark",tier="SECRET"},
    {name="Giant Squid",tier="SECRET"},
    {name="Great Whale",tier="SECRET"},
    {name="Panther Eel",tier="SECRET"},
    {name="Blob Shark",tier="SECRET"},
    {name="Bone Whale",tier="SECRET"},
    {name="King Jelly",tier="SECRET"},
    {name="Queen Crab",tier="SECRET"},
    {name="Jellybeam",tier="SECRET"},
    {name="King Crab",tier="SECRET"},
    {name="Megalodon",tier="SECRET"},
    {name="Worm Fish",tier="SECRET"},
    {name="Astrelle",tier="SECRET"},
    {name="GigaByte",tier="SECRET"},
    {name="Iridesca",tier="FORGOTTEN"},
    {name="Scare",tier="SECRET"},
    {name="Orca",tier="SECRET"},
}
local MUTATIONS = {
    "Normal",
    "Arctic Frost",
    "Frozen",
    "Binary",
    "Bloodmoon",
    "8-Bit",
    "Glitch",
    "1x1x1x1",
    "Blueprint",
    "Invasion",
    "Duskbreaker",
    "Sparkletime",
    "Bewitched",
    "Haunted",
    "Equinox",
    "Aurora",
    "Elemental",
    "Solar",
    "Cosmic",
    "Color Burn",
    "Moon Fragment",
    "Leviathan Rage",
    "Heartbreaker",
    "Strawberry",
    "Carrot",
    "Pastel",
    "Festive",
    "Sandy",
    "Galaxy",
    "Gold",
    "Stone",
    "Albino",
    "Ghost",
    "Radioactive",
    "Lightning",
    "Midnight",
    "Fairy Dust",
    "Gemstone",
    "Corrupt",
    "Holographic",
    "Crystallized",
    "Abyssal",
    "Fire",
    "Cupid",
    "Disco",
    "Noob",
}

local function trim(v)
    return (tostring(v or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end
local function plain(v)
    return trim(tostring(v or ""):gsub("<[^>]*>", " "):gsub("%s+", " "))
end
local function containsName(text, name)
    local a,b = text:find(name:lower(),1,true)
    while a do
        local before = a > 1 and text:sub(a-1,a-1) or ""
        local after = text:sub(b+1,b+1)
        if not before:match("[%w]") and not after:match("[%w]") then return a,b end
        a,b=text:find(name:lower(),b+1,true)
    end
end
local function findFish(text)
    local lower=text:lower()
    local chosen,first,last
    for _,entry in ipairs(CATALOG) do
        local a,b=containsName(lower,entry.name)
        if a then
            if not chosen then chosen,first,last=entry,a,b
            elseif not (a>=first and b<=last) then return nil,"Lebih dari satu nama ikan" end
        end
    end
    return chosen
end
local function validTier(tier)
    tier=trim(tier):upper()
    if tier=="FORGOTTON" then tier="FORGOTTEN" end
    if tier=="SECRET" or tier=="FORGOTTEN" then return tier end
end
local function globalTag(v)
    local t=tostring(v or ""):lower():gsub("<[^>]*>", "")
    return t:find("%[%s*global%s*%]")~=nil or t:find("%[%s*global%s+alerts?%s*%]")~=nil
end
local function parsePopup(lines, useCatalog, assumeNormal)
    -- The calibrated personal popup must never be a labeled global announcement.
    for _,line in ipairs(lines) do if globalTag(line) then return nil,"Global notification ignored" end end
    local clean={}
    for _,v in ipairs(lines) do
        local s=plain(v)
        if s~="" then clean[#clean+1]=s end
    end
    local text=table.concat(clean,"\n")
    local fish,why=findFish(text)
    if not fish then return nil,why or "Nama ikan tidak terdeteksi" end
    local chance=text:match("1%s+[iI][nN]%s+([%d][%d,%.]*%s*[kKmMbBtT]?)")
        or text:match("1%s*/%s*([%d][%d,%.]*%s*[kKmMbBtT]?)")
    local weight=text:match("([%d][%d,%.]*%s*[kKmMbBtT]?%s*[kK][gG])")
    if not chance or not weight then return nil,"Chance / weight belum lengkap" end
    local tier,mutation,location,shiny,big,explicitTier
    for _,line in ipairs(clean) do
        local lower=line:lower()
        local explicit=lower:match("^tier%s*:%s*(.+)$") or lower:match("^rarity%s*:%s*(.+)$")
        local t=validTier(explicit or lower)
        if (explicit and not t) or lower=="common" or lower=="uncommon" or lower=="rare" or lower=="epic" or lower=="legendary" or lower=="mythic" then return nil,"Rarity bukan Secret/Forgotten" end
        if t then
            if tier and tier~=t then return nil,"Rarity konflik" end
            tier=t; explicitTier=true
        end
        local raw=line:match("^[Mm][Uu][Tt][Aa][Tt][Ii][Oo][Nn]%s*:%s*(.+)$")
        if raw then mutation=trim(raw) end
        if not mutation then
            for _,m in ipairs(MUTATIONS) do
                if lower==m:lower() then mutation=m;break end
            end
        end
        location=location or line:match("^[Ll][Oo][Cc][Aa][Tt][Ii][Oo][Nn]%s*:%s*(.+)$")
        if lower=="shiny" or lower=="shiny: yes" or lower=="shiny: true" then shiny=true end
        if lower=="big" or lower=="big: yes" or lower=="big: true" then big=true end
    end
    if not tier and useCatalog then tier=validTier(fish.tier) end
    if not tier then return nil,"Rarity tidak terlihat / belum ada di katalog" end
    if explicitTier and validTier(fish.tier) and tier~=fish.tier then
        return nil,"Rarity popup berbeda dengan katalog; isi manual"
    end
    local d={fish=fish.name,tier=tier,weight=trim(weight),chance="1 in "..chance:gsub("%s+",""),location=location,shiny=shiny,big=big}
    d.mutation=mutation or (assumeNormal and "Normal" or nil)
    d.inferredTier=not explicitTier
    d.inferredNormal=not mutation and assumeNormal or false
    if not d.mutation then return d,"Mutation tidak terlihat; isi manual" end
    return d
end
local function validEndpoint(url)
    local authority=trim(url):match("^https://([^/]+)/catch$")
    if not authority then return false end
    local host,port=authority:match("^([%w%.%-]+):(%d+)$")
    if not host then host=authority:match("^([%w%.%-]+)$") end
    if not host or #host>253 or host:find("..",1,true) or host:sub(1,1)=="." or host:sub(-1)=="." then return false end
    if port and (tonumber(port)<1 or tonumber(port)>65535) then return false end
    for part in host:gmatch("[^.]+") do
        if #part>63 or part:sub(1,1)=="-" or part:sub(-1)=="-" then return false end
    end
    return true
end
local function normalizeEndpoint(url)
    url=trim(url):gsub("/$","")
    if url:match("^https://[^/]+$") then url=url.."/catch" end
    if validEndpoint(url) then return url end
end
local function mutationKey(m)
    local k=trim(m):lower():gsub("[^a-z0-9]", "")
    if k=="golden" then return "gold" end
    if k=="leviathansrage" then return "leviathanrage" end
    if k=="none" or k=="" then return "normal" end
    return k
end
local function mutationSet(csv)
    local selected={}
    for name in tostring(csv or ""):gmatch("[^,]+") do
        if trim(name)~="" then selected[mutationKey(name)]=true end
    end
    return selected
end
local function fishSet(csv)
    local selected={}
    for name in tostring(csv or ""):gmatch("[^,]+") do
        local key=trim(name):lower()
        if key~="" then selected[key]=true end
    end
    return selected
end
local function passFilter(d, tiers, selected, extra)
    if not tiers[d.tier] or (next(selected)~=nil and not selected[mutationKey(d.mutation)]) then return false end
    if extra then
        if extra.fish and next(extra.fish)~=nil and not extra.fish[trim(d.fish):lower()] then return false end
        if extra.shiny and d.shiny~=true then return false end
        if extra.big and d.big~=true then return false end
    end
    return true
end
local function validToken(token)
    return #token==64 and token:match("^[0-9a-f]+$")~=nil
end
local function fingerprint(d)
    return table.concat({d.fish or "",d.tier or "",d.mutation or "",d.weight or "",d.chance or "",d.location or "",tostring(d.shiny),tostring(d.big)},"|")
end
-- Current-server public system catch announcements only. No private chat, inventory, or game remote hooks.
local function chatPlain(v)
    return trim(tostring(v or ""):gsub("<[^>]*>", ""):gsub("&nbsp;", " "):gsub("%s+", " "))
end
local function catchFields(raw)
    local text=chatPlain(raw)
    if #text>600 then return nil,"Announcement too long" end
    if globalTag(text) then return nil,"Global ignored" end
    local scope,body=text:match("^%[%s*([%a]+)%s*%]%s*:?%s*(.+)$")
    if scope then
        scope=scope:lower()
        if scope~="server" and scope~="public" and scope~="local" and scope~="here" then return nil,"Not a server/public announcement" end
    else
        if text:sub(1,1)=="[" then return nil,"Unknown announcement scope" end
        if not CONFIG.ACCEPT_UNTAGGED_PUBLIC then return nil,"Missing server/public scope" end
        body=text
    end
    local who,item,weight,chance=body:match("^(.+)%s+[oO]btained%s+an?%s+(.+)%s+%(([%d][%d,%.]*%s*[kKmMbBtT]?%s*[kK][gG])%)%s+with%s+a%s+1%s+in%s+([%d][%d,%.]*%s*[kKmMbBtT]?)%s+chance!?$")
    if not who then return nil,"Catch format not recognized" end
    who=trim(who);item=trim(item);weight=trim(weight);chance=trim(chance)
    -- Names must be a Roblox-style username or a conservative plain display name.
    if #who>40 or not who:match("^[%w_][%w_ %-]*$") or #item>110 or #weight>32 or #chance>27 then return nil,"Invalid public catch fields" end
    return {player=who,item=item,weight=weight,chance=chance}
end
local function parseAnnouncement(raw, normalIfAbsent)
    local fields,why=catchFields(raw)
    if not fields then return nil,why end
    local who,item,weight,chance=fields.player,fields.item,fields.weight,fields.chance
    local lower=item:lower()
    local chosen,prefix
    for _,entry in ipairs(CATALOG) do
        local name=entry.name:lower()
        if lower==name or (#lower>#name and lower:sub(-#name)==name and lower:sub(-#name-1,-#name-1)==" ") then
            if not chosen or #entry.name>#chosen.name then chosen=entry;prefix=trim(item:sub(1,#item-#entry.name)) end
        end
    end
    if not chosen then return nil,"Fish not in catalog" end
    local tier=validTier(chosen.tier)
    if not tier then return nil,"Fish rarity not verified" end
    local shiny,big
    -- Attributes may appear before or after a mutation (e.g. BINARY Big).
    -- Only inspect the prefix preceding the longest exact catalog fish name.
    local mutationWords={}
    for word in prefix:gmatch("%S+") do
        local key=word:lower()
        if key=="shiny" then shiny=true
        elseif key=="big" then big=true
        else mutationWords[#mutationWords+1]=word end
    end
    prefix=table.concat(mutationWords," ")
    local mutation
    if prefix=="" then mutation=normalIfAbsent and "Normal" or "Unknown"
    else
        for _,m in ipairs(MUTATIONS) do if mutationKey(m)==mutationKey(prefix) then mutation=m;break end end
        if not mutation then return nil,"Unrecognized mutation prefix" end
    end
    return {player=who,fish=chosen.name,tier=tier,mutation=mutation,weight=weight,chance="1 in "..chance:gsub("%s+", ""),location="N/A",shiny=shiny,big=big}
end
local function announcementText(prefix,text)
    local body,p=chatPlain(text),chatPlain(prefix)
    -- Reject global markers in either part BEFORE choosing the displayed text.
    if globalTag(p) or globalTag(body) then return nil,"Global ignored" end
    if p:sub(1,1)=="[" then
        local scope=p:match("^%[%s*([%a]+)%s*%]%s*:?$")
        if not scope then return nil,"Unknown prefix" end
        scope=scope:lower()
        if scope~="server" and scope~="public" and scope~="local" and scope~="here" then return nil,"Non-public prefix" end
        if body:sub(1,1)=="[" then return body end
        return p.." "..body
    end
    -- Some clients put the system catch username in PrefixText rather than Text.
    if body:lower():match("^obtained%s+an?%s+") then
        local who=trim(p:gsub(":%s*$", ""))
        if who:match("^[%w_][%w_]*$") then return who.." "..body end
    end
    return body
end
local function validHereChannel(value)
    local name=trim(value)
    if #name==0 or #name>80 or not name:match("^[%w_ .%-]+$") then return false end
    local compact=name:lower():gsub("[^%w]", "")
    if compact=="" then return false end
    for _,word in ipairs({"global","friend","whisper","private","team","direct","system"}) do
        if compact:find(word,1,true) then return false end
    end
    return true
end
local function channelMatches(channel,hereChannel)
    return validHereChannel(channel) and validHereChannel(hereChannel) and trim(channel):lower()==trim(hereChannel):lower()
end
-- Only identify the internal channel from eligible system catch-shaped messages.
-- Lower rarity catches can help diagnose channel naming, but are never counted or sent.
local function observeHere(prefix,body,channel,metadata,hasSource,roster)
    if hasSource then return nil,"Player-written chat ignored" end
    if not validHereChannel(channel) then return nil,"Non-local channel ignored" end
    if tostring(metadata or ""):lower():find("global",1,true) then return nil,"Global metadata ignored" end
    local text,why=announcementText(prefix,body)
    if not text then return nil,why end
    local fields,err=catchFields(text)
    if not fields then return nil,err end
    local username=roster[trim(fields.player):lower()]
    if type(username)~="string" or username=="" then return nil,"Player not in current server" end
    return text,username
end
local function parseServerMessage(prefix,body,channel,metadata,hasSource,roster,normalIfAbsent,hereChannel)
    if not channelMatches(channel,hereChannel or CONFIG.HERE_CHANNEL) then return nil,"Channel is not confirmed Here" end
    local text,username=observeHere(prefix,body,channel,metadata,hasSource,roster)
    if not text then return nil,username end
    local d,err=parseAnnouncement(text,normalIfAbsent)
    if not d then return nil,err end
    d.player=username
    return d
end
local function publicFingerprint(d)
    return table.concat({d.player:lower(),d.fish:lower(),d.tier,mutationKey(d.mutation),d.weight:lower():gsub("%s+", ""),d.chance:lower():gsub("%s+", ""),tostring(d.shiny==true),tostring(d.big==true)},"|")
end
local function publicEventId(id)
    if type(id)=="string" and #id>0 and #id<=90 and id:match("^[%w_.:%-]+$") then return "chat:"..id end
end

-- Local notification mute uses exact, case-insensitive public usernames.
local function playerKey(name) return trim(name):lower() end
local function pruneMutedQueue(queue,muted)
    local count=0
    for i=#queue,1,-1 do
        if muted[playerKey(queue[i].player)] then table.remove(queue,i);count=count+1 end
    end
    return count
end
-- Pure parser interface for offline tests. Not reached in Roblox.
if not game then return {playerKey=playerKey,pruneMutedQueue=pruneMutedQueue,parsePopup=parsePopup,validEndpoint=validEndpoint,validToken=validToken,fingerprint=fingerprint,normalizeEndpoint=normalizeEndpoint,mutationSet=mutationSet,passFilter=passFilter,fishSet=fishSet,parseAnnouncement=parseAnnouncement,announcementText=announcementText,parseServerMessage=parseServerMessage,observeHere=observeHere,validHereChannel=validHereChannel,channelMatches=channelMatches,publicFingerprint=publicFingerprint,publicEventId=publicEventId} end

local Players=game:GetService("Players")
local HttpService=game:GetService("HttpService")
local player=Players.LocalPlayer
if not player then error("JEJE HUB: LocalPlayer unavailable") end
local pg=player:WaitForChild("PlayerGui")
local requestFn=request or http_request or (syn and syn.request)
local old=pg:FindFirstChild("JEJE_Webhook_v1")
if old then
    local stop=old:FindFirstChild("Stop")
    if stop and stop:IsA("BindableEvent") then stop:Fire() end
    old:Destroy()
end
local gui=Instance.new("ScreenGui")
gui.Name="JEJE_Webhook_v1";gui.ResetOnSpawn=false;gui.DisplayOrder=120;gui.Parent=pg
local stop=Instance.new("BindableEvent");stop.Name="Stop";stop.Parent=gui
local alive=true;local auto=false;local busy=false;local pending=nil;local lastAttempt=-100;local lastCompleted=-100
local stopPublicMonitor
local publicQueue={}
local mutedPlayers={}
local endpoint=normalizeEndpoint(CONFIG.ENDPOINT) or "";local token=CONFIG.TOKEN
local tierFilter={SECRET=true,FORGOTTEN=true};local selectedMutations={};local extraFilter={fish={},shiny=false,big=false}
local calibratedPath=nil;local calibratedPolicy=nil;local lastFingerprint=nil;local absentSince=nil
local inferredTier=CONFIG.USE_CATALOG_TIER;local assumeNormal=CONFIG.ASSUME_NORMAL
local statusBox,autoButton
stop.Event:Connect(function() alive=false;auto=false;token="";if stopPublicMonitor then stopPublicMonitor() end end)
gui.Destroying:Connect(function() alive=false;auto=false;token="";if stopPublicMonitor then stopPublicMonitor() end end)

-- Compact blue glass shell: native Roblox GUI; no external UI library.
local C={bg=Color3.fromRGB(7,24,54),surface=Color3.fromRGB(18,49,86),raised=Color3.fromRGB(20,66,112),line=Color3.fromRGB(51,105,166),text=Color3.fromRGB(237,247,255),muted=Color3.fromRGB(165,195,227),teal=Color3.fromRGB(29,157,242),green=Color3.fromRGB(81,223,164),red=Color3.fromRGB(255,145,145),dark=Color3.fromRGB(7,26,54)}
local function round(o,r) local u=Instance.new("UICorner");u.CornerRadius=UDim.new(0,r or 8);u.Parent=o end
local function stroke(o,col,thickness) local u=Instance.new("UIStroke");u.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;u.Color=col or C.line;u.Thickness=thickness or 1;u.Parent=o;return u end
local function padding(o,l,r,t,b) local u=Instance.new("UIPadding");u.PaddingLeft=UDim.new(0,l or 0);u.PaddingRight=UDim.new(0,r or l or 0);u.PaddingTop=UDim.new(0,t or 0);u.PaddingBottom=UDim.new(0,b or t or 0);u.Parent=o end
local function textObject(class,parent,text,size,bold)
    local o=Instance.new(class);o.BackgroundTransparency=1;o.BorderSizePixel=0;o.Text=tostring(text or "");o.TextColor3=C.text;o.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham;o.TextSize=size or 13;o.Parent=parent;return o
end
local root=Instance.new("Frame");root.Name="SafeArea";root.BackgroundTransparency=1;root.BorderSizePixel=0;root.Size=UDim2.fromScale(1,1);root.Parent=gui
local frame=Instance.new("Frame");frame.Name="Panel";frame.Size=UDim2.new(.90,0,.88,0);frame.Position=UDim2.fromScale(.5,.5);frame.AnchorPoint=Vector2.new(.5,.5);frame.BackgroundColor3=C.bg;frame.BackgroundTransparency=.16;frame.BorderSizePixel=0;frame.ClipsDescendants=true;frame.Parent=root;round(frame,13);local border=stroke(frame,C.teal,1.4);border.Transparency=.15
local limit=Instance.new("UISizeConstraint");limit.MaxSize=Vector2.new(370,350);limit.Parent=frame
local mark=textObject("TextLabel",frame,"J",22,true);mark.Position=UDim2.fromOffset(10,8);mark.Size=UDim2.fromOffset(32,32);mark.BackgroundTransparency=0;mark.BackgroundColor3=C.raised;round(mark,9);stroke(mark,C.teal)
local header=textObject("TextLabel",frame,"JEJE WEBHOOK",15,true);header.Position=UDim2.fromOffset(50,6);header.Size=UDim2.new(1,-112,0,20);header.TextXAlignment=Enum.TextXAlignment.Left;header.TextTruncate=Enum.TextTruncate.AtEnd
local subtitle=textObject("TextLabel",frame,"FISH IT  /  LITE 1.8",10,false);subtitle.Position=UDim2.fromOffset(50,25);subtitle.Size=UDim2.new(1,-112,0,14);subtitle.TextColor3=C.muted;subtitle.TextXAlignment=Enum.TextXAlignment.Left;subtitle.TextTruncate=Enum.TextTruncate.AtEnd
local mini=textObject("TextButton",frame,"-",22,true);mini.Size=UDim2.fromOffset(34,32);mini.Position=UDim2.new(1,-44,0,8);mini.BackgroundTransparency=0;mini.BackgroundColor3=C.surface;round(mini,9);stroke(mini)
local show=textObject("TextButton",root,"J",25,true);show.Name="FloatingLogo";show.Size=UDim2.fromOffset(48,48);show.Position=UDim2.new(0,12,.5,-27);show.BackgroundTransparency=0;show.BackgroundColor3=C.bg;show.BackgroundTransparency=.13;show.AutoButtonColor=false;show.Active=true;show.Visible=false;round(show,24);stroke(show,C.teal,2)
local iconId=trim(CONFIG.ICON_IMAGE)
if iconId:match("^rbxassetid://%d+$") then
    local headIcon=Instance.new("ImageLabel");headIcon.BackgroundTransparency=1;headIcon.Size=UDim2.fromScale(1,1);headIcon.Image=iconId;headIcon.ScaleType=Enum.ScaleType.Fit;headIcon.Parent=mark;round(headIcon,8)
    headIcon:GetPropertyChangedSignal("IsLoaded"):Connect(function() mark.Text=headIcon.IsLoaded and "" or "J" end)
    if headIcon.IsLoaded then mark.Text="" end
    local icon=Instance.new("ImageLabel");icon.BackgroundTransparency=1;icon.Size=UDim2.fromScale(.86,.86);icon.AnchorPoint=Vector2.new(.5,.5);icon.Position=UDim2.fromScale(.5,.5);icon.Image=iconId;icon.ScaleType=Enum.ScaleType.Fit;icon.Parent=show;round(icon,24)
    icon:GetPropertyChangedSignal("IsLoaded"):Connect(function() show.Text=icon.IsLoaded and "" or "J" end)
    if icon.IsLoaded then show.Text="" end
end
local floatingDot=Instance.new("Frame");floatingDot.Size=UDim2.fromOffset(11,11);floatingDot.Position=UDim2.new(1,-12,1,-12);floatingDot.BackgroundColor3=C.muted;floatingDot.BorderSizePixel=0;floatingDot.Parent=show;round(floatingDot,8);stroke(floatingDot,C.bg,2)
local UIS=game:GetService("UserInputService")
local gesture=nil;local dragConnections={};local hasFloatingPosition=false
local function placeLogo(x,y)
    local size=root.AbsoluteSize;local buttonSize=show.AbsoluteSize
    x=math.clamp(x,0,math.max(0,size.X-buttonSize.X));y=math.clamp(y,0,math.max(0,size.Y-buttonSize.Y))
    show.Position=UDim2.fromOffset(math.floor(x+.5),math.floor(y+.5))
end
local function clampLogo()
    local p=show.AbsolutePosition-root.AbsolutePosition;placeLogo(p.X,p.Y)
end
local function restorePanel()
    gesture=nil;show.Visible=false;frame.Visible=true
end
mini.Activated:Connect(function()
    frame.Visible=false;show.Visible=true
    if hasFloatingPosition then clampLogo() else placeLogo(12,math.max(0,(root.AbsoluteSize.Y-48)/2));hasFloatingPosition=true end
end)
-- Separate a tap from a drag. Do not use the deprecated Draggable property.
show.InputBegan:Connect(function(inputObject)
    local kind=inputObject.UserInputType
    if gesture or not show.Visible or (kind~=Enum.UserInputType.Touch and kind~=Enum.UserInputType.MouseButton1) then return end
    local p=show.AbsolutePosition-root.AbsolutePosition
    gesture={input=inputObject,kind=kind,start=Vector2.new(inputObject.Position.X,inputObject.Position.Y),origin=p,moved=false}
end)
local function moveGesture(position)
    if not gesture then return end
    local delta=Vector2.new(position.X,position.Y)-gesture.start
    if delta.Magnitude>=7 then gesture.moved=true end
    if gesture.moved then placeLogo(gesture.origin.X+delta.X,gesture.origin.Y+delta.Y) end
end
dragConnections[#dragConnections+1]=UIS.InputChanged:Connect(function(inputObject)
    if not gesture or not show.Visible then return end
    if (gesture.kind==Enum.UserInputType.Touch and inputObject==gesture.input) or (gesture.kind==Enum.UserInputType.MouseButton1 and inputObject.UserInputType==Enum.UserInputType.MouseMovement) then moveGesture(inputObject.Position) end
end)
dragConnections[#dragConnections+1]=UIS.InputEnded:Connect(function(inputObject)
    if not gesture then return end
    if inputObject==gesture.input or (gesture.kind==Enum.UserInputType.MouseButton1 and inputObject.UserInputType==Enum.UserInputType.MouseButton1) then
        moveGesture(inputObject.Position);local moved=gesture.moved;gesture=nil
        if not moved and show.Visible and inputObject.UserInputState~=Enum.UserInputState.Cancel then restorePanel() end
    end
end)
-- Activated only handles non-pointer activation (e.g. gamepad); pointer gestures are handled above.
show.Activated:Connect(function(inputObject)
    if inputObject and inputObject.UserInputType==Enum.UserInputType.Gamepad1 and show.Visible then restorePanel() end
end)
dragConnections[#dragConnections+1]=root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if show.Visible and not gesture then clampLogo() end end)
dragConnections[#dragConnections+1]=UIS.WindowFocusReleased:Connect(function() gesture=nil end)
local function disconnectDrag()
    gesture=nil;for _,conn in ipairs(dragConnections) do conn:Disconnect() end;dragConnections={}
end
gui.Destroying:Connect(disconnectDrag);stop.Event:Connect(disconnectDrag)
local nav=Instance.new("Frame");nav.BackgroundTransparency=1;nav.Position=UDim2.fromOffset(8,46);nav.Size=UDim2.new(1,-16,0,32);nav.Parent=frame
local tabs,pages={},{}
local function selectTab(which)
    for i,p in ipairs(pages) do
        p.Visible=(i==which);tabs[i].BackgroundColor3=i==which and C.teal or C.surface;tabs[i].TextColor3=i==which and C.text or C.muted
    end
end
for i,name in ipairs({"Monitor","Filter","Players","Webhook"}) do
    local t=textObject("TextButton",nav,name,12,true);t.BackgroundTransparency=.08;t.BackgroundColor3=C.surface;t.Size=UDim2.new(1/4,-4,1,0);t.Position=UDim2.new((i-1)/4,2,0,0);round(t,8);tabs[i]=t
    local p=Instance.new("ScrollingFrame");p.Name=name;p.Position=UDim2.fromOffset(10,84);p.Size=UDim2.new(1,-20,1,-130);p.BackgroundTransparency=1;p.BorderSizePixel=0;p.ScrollBarThickness=3;p.ScrollBarImageColor3=C.muted;p.AutomaticCanvasSize=Enum.AutomaticSize.Y;p.CanvasSize=UDim2.new();p.ScrollingDirection=Enum.ScrollingDirection.Y;p.Parent=frame;pages[i]=p
    local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,5);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=p
    local tabIndex=i;t.Activated:Connect(function() selectTab(tabIndex) end)
end
selectTab(4)
local footer=Instance.new("Frame");footer.Name="Status";footer.Position=UDim2.new(0,10,1,-40);footer.Size=UDim2.new(1,-20,0,32);footer.BackgroundTransparency=.16;footer.BackgroundColor3=C.surface;footer.BorderSizePixel=0;footer.Parent=frame;round(footer,9);stroke(footer)
local statusDot=Instance.new("Frame");statusDot.Size=UDim2.fromOffset(7,7);statusDot.Position=UDim2.fromOffset(10,11);statusDot.BackgroundColor3=C.muted;statusDot.BorderSizePixel=0;statusDot.Parent=footer;round(statusDot,5)
statusBox=textObject("TextLabel",footer,"Belum dikonfigurasi. Token hanya dalam memori.",11,false);statusBox.Position=UDim2.fromOffset(24,4);statusBox.Size=UDim2.new(1,-32,1,-8);statusBox.TextWrapped=true;statusBox.TextScaled=true;statusBox.TextXAlignment=Enum.TextXAlignment.Left;statusBox.TextYAlignment=Enum.TextYAlignment.Center;statusBox.TextColor3=C.muted
local textLimit=Instance.new("UITextSizeConstraint");textLimit.MinTextSize=9;textLimit.MaxTextSize=12;textLimit.Parent=statusBox
local order=0;local buildPage=4
local collecting=nil
local function add(o,h)
    order=order+2;o.LayoutOrder=order;o.Size=UDim2.new(1,-5,0,h);o.Parent=pages[buildPage]
    if collecting then collecting[#collecting+1]=o;o.Visible=false end
    return o
end
local function label(text,h,color)
    local section=tonumber(text:match("^(%d%d) /"))
    if section then buildPage=section==1 and 4 or (section==2 and 2 or 1) end
    local o=textObject("TextLabel",nil,text,section and 11 or 12,section~=nil);o.TextColor3=color or C.muted;o.TextWrapped=true;o.TextXAlignment=Enum.TextXAlignment.Left
    return add(o,h or 24)
end
local function input(placeholder,value,h)
    local o=textObject("TextBox",nil,value or "",13,false);o.BackgroundTransparency=.12;o.BackgroundColor3=C.surface;o.PlaceholderColor3=C.muted;o.PlaceholderText=placeholder;o.ClearTextOnFocus=false;o.TextXAlignment=Enum.TextXAlignment.Left;o.TextTruncate=Enum.TextTruncate.AtEnd;round(o,9);stroke(o);padding(o,10,10,4,4);return add(o,h or 34)
end
local function button(text,fn,color)
    local o=textObject("TextButton",nil,text,12,true);o.BackgroundTransparency=.10;o.BackgroundColor3=color and C.teal or C.surface;o.TextColor3=C.text;o.TextWrapped=true;round(o,9);stroke(o,color and C.teal or C.line);padding(o,8,8,3,3);add(o,34);o.Activated:Connect(function() if alive then fn(o) end end);return o
end
-- Compact two-column controls; the outer scroll list owns just one row.
local function pair(a,b)
    local holder=Instance.new("Frame");holder.Name="ButtonPair";holder.BackgroundTransparency=1;holder.BorderSizePixel=0
    holder.LayoutOrder=math.min(a.LayoutOrder,b.LayoutOrder);holder.Size=UDim2.new(1,-5,0,34);holder.Parent=a.Parent
    a.Parent=holder;b.Parent=holder
    a.Size=UDim2.new(.5,-3,1,0);b.Size=UDim2.new(.5,-3,1,0)
    a.Position=UDim2.fromOffset(0,0);b.Position=UDim2.new(.5,3,0,0)
    return holder
end
local function fold(title,group)
    local open=false
    return button(title.."  +",function(o)
        open=not open;o.Text=title..(open and "  -" or "  +")
        for _,item in ipairs(group) do item.Visible=open end
    end)
end
local function status(text,bad)
    if not alive then return end
    statusBox.Text=tostring(text);statusBox.TextColor3=bad and C.red or C.text;statusDot.BackgroundColor3=bad and C.red or C.green
end
local function setAuto(value)
    if stopPublicMonitor then stopPublicMonitor() end
    auto=value
    floatingDot.BackgroundColor3=auto and C.green or C.muted
    if autoButton then autoButton.Text=auto and "AUTO: ON | Stop" or "AUTO: OFF | Start";autoButton.BackgroundColor3=auto and C.green or C.teal end
end
local function configured() return validEndpoint(endpoint) and validToken(token) and type(requestFn)=="function" end
local function requestSend(d,retry)
    if busy then status("Sedang mengirim...",true);return false end
    if not configured() then status("Simpan URL HTTPS + sender token dulu. HTTP request harus tersedia.",true);return false end
    if pending and not retry then status("Ada pengiriman gagal. Retry atau buang antrean dulu.",true);return false end
    if retry and not pending then status("Tidak ada antrean retry.",true);return false end
    if os.clock()-lastAttempt<8.3 then status("Cooldown 8 detik; coba kembali dengan ID yang sama.",true);return false end
    if retry then d=pending end
    if d.fromPublic and mutedPlayers[playerKey(d.player)] then
        if retry then pending=nil end
        status("Notifikasi player dimute; tidak dikirim.");return true
    end
    if not retry and not d.isTest and not passFilter(d,tierFilter,selectedMutations,extraFilter) then
        status("Dilewati oleh filter panel: "..d.tier.." / "..d.mutation)
        return true -- mark visible popup handled; no HTTP request
    end
    d.eventId=d.eventId or HttpService:GenerateGUID(false)
    d.player=d.player or player.Name
    -- Only these fields go to your own endpoint. Never send inventory, cookies, or admin secrets.
    local payload={eventId=d.eventId,player=d.player,fish=d.fish,tier=d.tier,mutation=d.mutation,weight=d.weight,chance=d.chance,location=d.location,caughtAt=d.caughtAt,shiny=d.shiny,big=d.big}
    local okBody,body=pcall(function() return HttpService:JSONEncode(payload) end)
    if not okBody then status("Data JSON tidak valid.",true);return false end
    busy=true;pending=d;lastAttempt=os.clock();status("Mengirim "..d.fish.."...")
    task.spawn(function()
        local ok,res=pcall(requestFn,{Url=endpoint,Method="POST",Headers={["Content-Type"]="application/json",Authorization="Bearer "..token},Body=body})
        busy=false;lastCompleted=os.clock()
        if not alive then return end
        if not ok or type(res)~="table" then setAuto(false);status("HTTP gagal. Auto dihentikan. Gunakan Retry dengan ID sama.",true);return end
        local code=tonumber(res.StatusCode or res.Status or 0) or 0
        local decodedOk,result=pcall(function() return HttpService:JSONDecode(res.Body or "{}") end)
        local answer=decodedOk and type(result)=="table" and result.status or nil
        if code>=200 and code<300 and (answer=="submitted" or answer=="simulated" or answer=="duplicate" or answer=="filtered") then
            pending=nil
            local msg={submitted="Diteruskan ke WhatsApp (cek grup)",simulated="DEMO berhasil; tidak mengirim WA",duplicate="Duplikat: tidak dikirim lagi",filtered="Disaring oleh pengaturan gateway"}
            status("HTTP "..code.." | "..msg[answer])
        else
            setAuto(false)
            local hints={
                [400]="Data tidak valid; periksa detail, buang antrean dan koreksi.",
                [401]="Sender token salah / sudah direset. Buang antrean sebelum mengganti token.",
                [403]="Periksa domain HTTPS dan konfigurasi reverse proxy hosting.",
                [409]="Pilih grup tujuan di dashboard admin.",
                [429]="Server sibuk / cooldown. Tunggu lalu Retry dengan ID sama.",
                [502]="Pengiriman WA gagal; periksa izin dan riwayat sebelum retry.",
                [503]="WhatsApp atau renderer belum siap; periksa dashboard.",
            }
            status("HTTP "..code.." | "..(hints[code] or "Periksa log Pterodactyl.").." Auto OFF.",true)
        end
    end)
    return true
end
label("01 / WHATSAPP GATEWAY",22,C.teal)
local endpointBox=input("https://webhook.domainkamu.com",endpoint)
local tokenBox=input("Sender-only token (64 hex)","")
-- Connection status stays visible in the footer of every tab.
local saveButton=button("Simpan koneksi",function()
    if busy or pending or #publicQueue>0 then status("Selesaikan / buang antrean sebelum mengganti koneksi.",true);return end
    local e=normalizeEndpoint(endpointBox.Text);local t=trim(tokenBox.Text)
    if t=="" then t=token end
    if not e or not validToken(t) then status("URL harus HTTPS /catch; token 64 hex.",true);return end
    endpoint=e;endpointBox.Text=e;token=t;tokenBox.Text="";setAuto(false);status("Konfigurasi tersimpan di memori. Cek koneksi, lalu Test DEMO.")
end)
local healthButton=button("Cek server",function()
    local e=normalizeEndpoint(endpointBox.Text)
    if busy then status("Sedang mengirim...",true);return end
    if not e or type(requestFn)~="function" then status("Isi domain HTTPS yang valid; HTTP request harus tersedia.",true);return end
    setAuto(false);busy=true;status("Memeriksa /healthz...")
    task.spawn(function()
        local ok,res=pcall(requestFn,{Url=e:sub(1,-7).."/healthz",Method="GET",Headers={Accept="application/json"}})
        busy=false
        if not alive then return end
        if not ok or type(res)~="table" then status("Server tidak terjangkau; cek domain dan SSL.",true);return end
        local code=tonumber(res.StatusCode or res.Status or 0) or 0
        local decodedOk,result=pcall(function() return HttpService:JSONDecode(res.Body or "{}") end)
        if code==200 and decodedOk and type(result)=="table" and result.status=="ok" then
            status("Gateway ONLINE. Status WhatsApp/token belum diuji.")
        else status("Health check HTTP "..code.."; cek reverse proxy HTTPS.",true) end
    end)
end)
pair(saveButton,healthButton)
button("Test WhatsApp (simulasi)",function()
    setAuto(false)
    requestSend({isTest=true,player=("[TEST] "..player.Name):sub(1,40),fish="TEST - Withering Core",tier="SECRET",mutation="Arctic Frost",weight="900K kg",chance="1 in 3M"})
end)
label("Token hanya di memori. Test LIVE mengirim pesan nyata.",30)
local connectionAdvanced={};fold("Pengiriman gagal",connectionAdvanced);collecting=connectionAdvanced
button("Retry pengiriman terakhir (ID tetap)",function() requestSend(nil,true) end)
button("Buang antrean gagal (jangan retry)",function()
    if busy then status("Masih mengirim.",true);return end
    pending=nil;setAuto(false);status("Pengiriman gagal dibuang. Auto OFF.")
end)

collecting=nil
label("02 / FILTER TANGKAPAN",22,C.teal)
local function tierToggle(tier)
    return button(tier..": ON",function(o)
        tierFilter[tier]=not tierFilter[tier];o.Text=tier..(tierFilter[tier] and ": ON" or ": OFF");o.TextColor3=tierFilter[tier] and C.green or C.muted
        status("Filter panel diperbarui. Filter server tetap berlaku.")
    end)
end
pair(tierToggle("SECRET"),tierToggle("FORGOTTEN"))
local mutationFilterBox=input("Mutation: Binary, Glitch (kosong = semua)","")
local fishFilterBox=input("Fish: Ghost Shark (kosong = semua)","")
button("Terapkan filter",function()
    selectedMutations=mutationSet(mutationFilterBox.Text);extraFilter.fish=fishSet(fishFilterBox.Text)
    status("Filter diperbarui. Pisahkan nama dengan koma.")
end,C.teal)
local shinyFilterButton=button("Shiny only: OFF",function(o)
    extraFilter.shiny=not extraFilter.shiny;o.Text="Shiny only: "..(extraFilter.shiny and "ON" or "OFF");o.TextColor3=extraFilter.shiny and C.green or C.text
end)
local bigFilterButton=button("Big only: OFF",function(o)
    extraFilter.big=not extraFilter.big;o.Text="Big only: "..(extraFilter.big and "ON" or "OFF");o.TextColor3=extraFilter.big and C.green or C.text
end)
pair(shinyFilterButton,bigFilterButton)
label("Shiny/Big disaring hanya jika tertulis pada pengumuman.",32)
-- Separate opt-in monitor: a single listener, no polling of chat history.
label("03 / HERE CATCH MONITOR",22,C.teal)
local publicOn=false;local chatConnection=nil;local publicButton
local hereChannel=CONFIG.HERE_CHANNEL;local observedChannel="-"
local publicNormal=false;local acceptedCount=0;local droppedCount=0;local publicSeen={};local lastPreview="Belum ada pengumuman baru."
local publicStatus=label("Here Only OFF | Antrean 0",78,C.text)
local function refreshPublic()
    if not alive then return end
    publicStatus.Text=(publicOn and "Here Only ON" or "Here Only OFF").." | Antrean "..#publicQueue.." | Terdeteksi "..acceptedCount.." | Drop "..droppedCount.."\nKanal: "..hereChannel.." | Terlihat: "..observedChannel.."\n"..lastPreview
    floatingDot.BackgroundColor3=publicOn and C.green or C.muted
    if publicButton then
        publicButton.Text=publicOn and "Stop Monitor" or "Start Monitor"
        publicButton.BackgroundColor3=publicOn and C.green or C.teal;publicButton.TextColor3=publicOn and C.dark or C.text
    end
end
stopPublicMonitor=function()
    publicOn=false
    if chatConnection then chatConnection:Disconnect();chatConnection=nil end
    refreshPublic()
end
local monitorAdvanced={};local monitorFold=fold("Advanced",monitorAdvanced);collecting=monitorAdvanced
label("Kanal internal Here. Jika berbeda, cocokkan nama terdeteksi dengan tab Here sebelum menyimpan. Jangan pilih Global Alerts/Friends.",60)
local hereChannelBox=input("Nama internal kanal Here",hereChannel)
button("Simpan kanal Here",function()
    local value=trim(hereChannelBox.Text)
    if not validHereChannel(value) then status("Nama kanal tidak valid atau bukan kanal lokal.",true);return end
    if busy or pending then status("Selesaikan pengiriman aktif/gagal terlebih dahulu.",true);return end
    stopPublicMonitor();hereChannel=value;publicQueue={};refreshPublic()
    status("Kanal disimpan untuk sesi ini. Antrean lama dibuang. Start Monitor kembali.")
end)
button("Mutation kosong = Unknown (ubah jika sudah diverifikasi)",function(o)
    stopPublicMonitor();publicNormal=not publicNormal
    o.Text=publicNormal and "Mutation kosong = Normal" or "Mutation kosong = Unknown"
    status("Aturan mutation diperbarui. Normal hanya jika aturan game sudah diverifikasi.")
end)
local sampleChat=input("Tempel pengumuman server untuk uji parser (tidak dikirim)",player.Name.." obtained a FIRE Withering Core (1.10M kg) with a 1 in 3M chance!",76)
sampleChat.MultiLine=true;sampleChat.TextWrapped=true;sampleChat.TextTruncate=Enum.TextTruncate.None
button("Uji parser chat (tanpa kirim WA)",function()
    local names={}
    for _,p in ipairs(Players:GetPlayers()) do names[p.Name:lower()]=p.Name end
    local d,why=parseServerMessage("",sampleChat.Text,hereChannel,"",false,names,publicNormal,hereChannel)
    if not d then lastPreview="Parser: "..why;refreshPublic();return end
    lastPreview=d.player.." | "..d.fish.." | "..d.tier.." | "..d.mutation.." | "..d.weight.." | "..d.chance
    refreshPublic()
end)
collecting=nil
local function enqueuePublic(message)
    if not alive or not publicOn then return end
    -- Roblox TextSource is nil for system messages, non-nil for regular player chat.
    -- Exclude private/team channels even if they contain a system message.
    local ok,source,channel,prefix,body,id,metadata=pcall(function()
        return message.TextSource,message.TextChannel and message.TextChannel.Name or "",message.PrefixText,message.Text,message.MessageId,message.Metadata
    end)
    if not ok or source~=nil or not validHereChannel(channel) or globalTag(prefix) or globalTag(body) or tostring(metadata or ""):lower():find("global",1,true) then return end
    local names={}
    for _,p in ipairs(Players:GetPlayers()) do names[p.Name:lower()]=p.Name end
    local text,username=observeHere(prefix,body,channel,metadata,false,names)
    if not text then return end
    -- Show only the observed channel name; do not forward any data until it matches.
    local observed=trim(channel)
    if observedChannel~=observed then observedChannel=observed;refreshPublic() end
    if not channelMatches(channel,hereChannel) then return end
    local d,why=parseAnnouncement(text,publicNormal)
    if not d then
        -- Avoid noisy logs from ordinary lower-tier catches.
        if why~="Fish not in catalog" then lastPreview="Parser: "..tostring(why);refreshPublic() end
        return
    end
    d.player=username
    if mutedPlayers[playerKey(d.player)] then lastPreview="Dilewati: player dimute";refreshPublic();return end
    if not passFilter(d,tierFilter,selectedMutations,extraFilter) then lastPreview="Dilewati filter: "..d.fish;refreshPublic();return end
    d.fromPublic=true
    local now=os.clock();local fp="data:"..publicFingerprint(d);local eid=publicEventId(id);local key=eid and ("id:"..eid) or nil
    local count=0;local oldest,oldestTime
    for k,expires in pairs(publicSeen) do
        if expires<=now then publicSeen[k]=nil else
            count=count+1;if not oldestTime or expires<oldestTime then oldest=k;oldestTime=expires end
        end
    end
    if publicSeen[fp] or (key and publicSeen[key]) then return end
    if #publicQueue>=24 then droppedCount=droppedCount+1;lastPreview="Antrean penuh; hentikan monitor jika notifikasi terlalu ramai.";refreshPublic();return end
    while count>=254 do
        local kMin,tMin
        for k,t in pairs(publicSeen) do if not tMin or t<tMin then kMin=k;tMin=t end end
        if not kMin then break end
        publicSeen[kMin]=nil;count=count-1
    end
    publicSeen[fp]=now+20;if key then publicSeen[key]=now+600 end
    d.eventId=eid or HttpService:GenerateGUID(false)
    publicQueue[#publicQueue+1]=d;acceptedCount=acceptedCount+1
    lastPreview=d.player.." | "..d.fish.." | "..d.mutation;refreshPublic()
end
publicButton=button("Start Monitor",function()
    if publicOn then stopPublicMonitor();status("Monitor dihentikan; antrean dipertahankan.");return end
    if not configured() or busy or pending then status("Simpan URL/token dan selesaikan pengiriman gagal terlebih dahulu.",true);return end
    setAuto(false)
    local ok,connection=pcall(function() return game:GetService("TextChatService").MessageReceived:Connect(enqueuePublic) end)
    if not ok then status("Event chat tidak tersedia pada runtime ini. Tidak ada hook cadangan.",true);return end
    chatConnection=connection;publicOn=true;refreshPublic();status("Here Only ON. Hanya kanal terkonfirmasi dan player server ini.")
end,Color3.fromRGB(30,102,103))
publicButton.LayoutOrder=monitorFold.LayoutOrder-1
collecting=monitorAdvanced
button("Buang antrean monitor (belum dikirim)",function()
    stopPublicMonitor();publicQueue={};refreshPublic();status("Antrean monitor dibuang; pengiriman yang sudah dimulai tidak dibatalkan.")
end)
-- Keep the server's eight-second send cooldown, even after a slow render/WA submission.
task.spawn(function()
    while alive do
        task.wait(.5)
        if alive and publicOn and #publicQueue>0 and not busy and not pending and os.clock()-math.max(lastAttempt,lastCompleted)>=9 then
            local d=publicQueue[1]
            if requestSend(d) then table.remove(publicQueue,1);refreshPublic() end
        end
    end
end)

label("04 / CATCH DETAILS",26,C.teal)
local fishBox=input("Nama ikan: misalnya Withering Core","")
local tierBox=input("SECRET / FORGOTTEN","SECRET")
local mutationBox=input("Mutation: Normal / Binary / dll","")
local weightBox=input("Weight: misalnya 900K kg","")
local chanceBox=input("Chance: misalnya 1 in 3M","")
local locBox=input("Location (kosong jika tidak diketahui)","")
local timeBox=input("CaughtAt ISO 8601 (opsional; kosong = received time)","")
local shiny=false;local big=false
local shinyButton=button("Shiny: No",function(o) shiny=not shiny;o.Text=shiny and "Shiny: Yes" or "Shiny: No" end)
local bigButton=button("Big: No",function(o) big=not big;o.Text=big and "Big: Yes" or "Big: No" end)
local function fields()
    local d={fish=trim(fishBox.Text),tier=validTier(tierBox.Text),mutation=trim(mutationBox.Text),weight=trim(weightBox.Text),chance=trim(chanceBox.Text),location=trim(locBox.Text),caughtAt=trim(timeBox.Text),shiny=shiny,big=big}
    if d.fish=="" or not d.tier or d.mutation=="" or d.weight=="" or d.chance=="" then return nil,"Lengkapi nama, rarity, mutation, weight, chance." end
    for k,max in pairs({fish=64,mutation=48,weight=32,chance=32,location=64}) do if #d[k]>max then return nil,k.." terlalu panjang" end end
    if d.caughtAt=="" then d.caughtAt=nil end
    if d.location=="" then d.location=nil end
    return d
end
button("Kirim tangkapan yang sudah diperiksa",function()
    setAuto(false);local d,why=fields();if not d then status(why,true);return end
    requestSend(d)
end)

label("05 / PERSONAL CATCH POPUP (EXPERIMENTAL)",36,C.teal)
label("Kalibrasi popup tangkapan sendiri. Jangan pilih popup Global, player lain, Inventory, Index, atau chat. Tidak membaca remote game.",58)
local pathBox=input("Path relatif PlayerGui: ScreenGui/Frame",CONFIG.POPUP_PATH)
local diagnostic=input("Hasil cari popup (path kandidat)","",90);diagnostic.MultiLine=true;diagnostic.TextWrapped=true;diagnostic.TextTruncate=Enum.TextTruncate.None;diagnostic.TextYAlignment=Enum.TextYAlignment.Top
local function isVisible(o)
    local a=o
    while a and a~=pg do
        if a==gui then return false end
        if a:IsA("GuiObject") and not a.Visible then return false end
        if a:IsA("LayerCollector") and not a.Enabled then return false end
        a=a.Parent
    end
    return a==pg
end
local function isLabel(o) return o:IsA("TextLabel") or o:IsA("TextButton") end
local function scopedLines(root)
    local lines={}
    if not root or not root:IsA("GuiObject") or not isVisible(root) then return lines end
    if isLabel(root) then lines[#lines+1]=root.Text end
    local descendants=root:GetDescendants()
    if #descendants>250 then return lines end
    for _,o in ipairs(descendants) do if isLabel(o) and isVisible(o) then lines[#lines+1]=o.Text end end
    return lines
end
local function pathOf(o)
    local parts={};local a=o
    while a and a~=pg do
        if a.Name:find("/",1,true) then return nil end
        table.insert(parts,1,a.Name);a=a.Parent
    end
    if a~=pg or #parts<2 then return nil end
    return table.concat(parts,"/")
end
local function resolve(path)
    local o=pg;local count=0
    for part in path:gmatch("[^/]+") do
        count=count+1;local nextObj=nil
        for _,child in ipairs(o:GetChildren()) do
            if child.Name==part then if nextObj then return nil end;nextObj=child end
        end
        if not nextObj or nextObj==gui then return nil end
        o=nextObj
    end
    if count<2 or not o:IsA("GuiObject") then return nil end
    return o
end
local function previewData(d)
    fishBox.Text=d.fish;tierBox.Text=d.tier;mutationBox.Text=d.mutation or "";weightBox.Text=d.weight;chanceBox.Text=d.chance;locBox.Text=d.location or "";timeBox.Text=""
    shiny=d.shiny==true;big=d.big==true;shinyButton.Text=shiny and "Shiny: Yes" or "Shiny: No";bigButton.Text=big and "Big: Yes" or "Big: No"
end
local function policyKey() return tostring(inferredTier).."/"..tostring(assumeNormal) end
button("Cari popup saat tangkapan terlihat",function()
    setAuto(false);calibratedPath=nil
    local candidates,seen={},{}
    local all=pg:GetDescendants()
    for i=1,math.min(#all,7000) do
        local o=all[i]
        if isLabel(o) and isVisible(o) and (o.Text:lower():match("1%s+in%s+%d") or o.Text:match("%d[%d,%.]*%s*[kKmMbBtT]?%s*[kK][gG]")) then
            local a=o
            for _=1,5 do
                if not a or a==pg or a==gui then break end
                local p=pathOf(a)
                if p and not seen[p] then
                    seen[p]=true
                    local d=parsePopup(scopedLines(a),inferredTier,assumeNormal)
                    if d and #candidates<12 then candidates[#candidates+1]=p end
                end
                a=a.Parent
            end
        end
    end
    diagnostic.Text=table.concat(candidates,"\n")
    if #candidates==1 then pathBox.Text=candidates[1] end
    status(#candidates>0 and ("Ditemukan "..#candidates.." kandidat. Verifikasi path popup.") or "Popup belum cocok. Bisa isi detail manual atau tangkap screenshot untuk kalibrasi.",#candidates==0)
end)
button("Catalog rarity: "..(inferredTier and "ON" or "OFF"),function(o)
    inferredTier=not inferredTier;setAuto(false);calibratedPath=nil;o.Text="Catalog rarity: "..(inferredTier and "ON" or "OFF")
    status("Rarity katalog bukan sumber resmi; cek hasil preview.")
end)
button("Assume Normal: "..(assumeNormal and "ON" or "OFF"),function(o)
    assumeNormal=not assumeNormal;setAuto(false);calibratedPath=nil;o.Text="Assume Normal: "..(assumeNormal and "ON" or "OFF")
    status("Aktifkan hanya jika sudah memastikan popup tanpa mutation berarti Normal.")
end)
button("Ambil preview dari path (tanpa kirim)",function()
    setAuto(false);calibratedPath=nil
    local root=resolve(trim(pathBox.Text));if not root then status("Path popup tidak ditemukan / ambigu.",true);return end
    local d,why=parsePopup(scopedLines(root),inferredTier,assumeNormal)
    if not d then status(why,true);return end
    previewData(d)
    if not d.mutation then status(why..". Isi manual, atau verifikasi aturan Normal.",true);return end
    calibratedPath=trim(pathBox.Text);calibratedPolicy=policyKey();lastFingerprint=fingerprint(d)
    status("Preview siap. Cek semua detail; "..(d.inferredTier and "rarity dari katalog; " or "")..(d.inferredNormal and "Normal diasumsikan; " or "").."Auto hanya untuk popup berikutnya.")
end)
autoButton=button("AUTO: OFF | Start",function()
    if auto then setAuto(false);status("Auto dihentikan.");return end
    if not configured() or pending or busy then status("Konfigurasi koneksi / antrean belum siap.",true);return end
    if not calibratedPath or calibratedPath~=trim(pathBox.Text) or calibratedPolicy~=policyKey() then status("Ambil preview dan verifikasi path + detail terlebih dahulu.",true);return end
    local d=parsePopup(scopedLines(resolve(calibratedPath)),inferredTier,assumeNormal)
    lastFingerprint=d and fingerprint(d) or lastFingerprint
    absentSince=nil;setAuto(true);status("Auto ON. Popup saat ini dilewati; menunggu popup baru.")
end,Color3.fromRGB(30,102,103))
button("Tutup & hapus token dari panel",function() alive=false;auto=false;token="";stopPublicMonitor();publicQueue={};gui:Destroy() end)
label("Hanya notifikasi. Deteksi popup eksperimental.",32)
collecting=nil
-- Player tools: public server roster, official local block prompts, local notification mute.
do
    buildPage=3
    local StarterGui=game:GetService("StarterGui")
    local roster={};local blocked={};local blockKnown=false
    local selectedId=nil;local rows={};local connections={};local lastChange="Roster siap."
    local countLabel=label("0 player online",24,C.text)
    local changeLabel=label(lastChange,20)
    local search=input("Cari username / display name","")
    local selectedLabel=label("Pilih player dari daftar di bawah.",34,C.text)
    local refreshRoster,refreshBlocked
    local function selectedPlayer() return selectedId and roster[selectedId] or nil end
    local function readBlocked()
        local ok,ids=pcall(function() return StarterGui:GetCore("GetBlockedUserIds") end)
        if ok and type(ids)=="table" then
            blocked={};for _,id in ipairs(ids) do if tonumber(id) then blocked[tonumber(id)]=true end end;blockKnown=true
        else blockKnown=false end
    end
    local function prompt(action)
        local target=selectedPlayer()
        if not target or target==player or target.Parent~=Players then status("Pilih player lain yang masih berada di server.",true);return end
        local ok=pcall(function() StarterGui:SetCore(action,target) end)
        if ok then status("Konfirmasi tindakan di dialog resmi Roblox. Status belum berubah sampai disetujui.")
        else status("Dialog Roblox belum tersedia. Gunakan menu People bawaan game.",true) end
    end
    button("Block Player (Roblox)",function() prompt("PromptBlockPlayer") end)
    button("Unblock Player (Roblox)",function() prompt("PromptUnblockPlayer") end)
    local muteButton=button("Mute Catch Notification",function()
        local target=selectedPlayer()
        if not target or target==player then status("Pilih player lain dahulu.",true);return end
        local key=playerKey(target.Name)
        if mutedPlayers[key] then
            mutedPlayers[key]=nil;status("Notifikasi @"..target.Name.." diaktifkan kembali.")
        else
            mutedPlayers[key]=true
            local removed=pruneMutedQueue(publicQueue,mutedPlayers)
            if not busy and pending and pending.fromPublic and mutedPlayers[playerKey(pending.player)] then pending=nil;removed=removed+1 end
            lastPreview="Mute @"..target.Name.." | antrean dibuang: "..removed;refreshPublic()
            status("Notifikasi @"..target.Name.." dimute di client ini. Pesan yang sudah dikirim tidak ditarik.")
        end
        refreshRoster()
    end)
    local mutedLabel=label("Muted: 0",54)
    button("Unmute semua notifikasi lokal",function()
        for key in pairs(mutedPlayers) do mutedPlayers[key]=nil end
        refreshRoster();status("Mute list lokal dikosongkan.")
    end)
    button("Refresh Player List",function()
        roster={};for _,p in ipairs(Players:GetPlayers()) do roster[p.UserId]=p end
        readBlocked();refreshRoster();status("Daftar player diperbarui.")
    end)
    local rosterTitle=label("PLAYER LIST",22,C.text)
    local listFrame=Instance.new("Frame");listFrame.BackgroundTransparency=1;add(listFrame,38)
    -- Roster first; action controls remain below it in the same scroll area.
    local afterSearch=search.LayoutOrder
    rosterTitle.LayoutOrder=afterSearch+1
    listFrame.LayoutOrder=afterSearch+2
    selectedLabel.LayoutOrder=afterSearch+3
    -- Move existing action controls after the roster; all original callbacks are retained.
    for _,child in ipairs(pages[3]:GetChildren()) do
        if child:IsA("GuiObject") and child~=rosterTitle and child~=listFrame and child~=selectedLabel and child.LayoutOrder>afterSearch then child.LayoutOrder=child.LayoutOrder+100 end
    end
    local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,6);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=listFrame
    refreshRoster=function()
        if not alive then return end
        local target=selectedPlayer()
        if selectedId and not target then selectedId=nil end
        local total=0;local visible={};local needle=playerKey(search.Text)
        for _,p in pairs(roster) do
            total=total+1
            if playerKey(p.Name):find(needle,1,true) or playerKey(p.DisplayName):find(needle,1,true) then visible[#visible+1]=p end
        end
        table.sort(visible,function(a,b) if a==player then return b~=player elseif b==player then return false end;return a.Name:lower()<b.Name:lower() end)
        countLabel.Text=total.." player online | "..#visible.." ditampilkan"
        changeLabel.Text=lastChange
        for _,row in ipairs(rows) do row:Destroy() end;rows={}
        for i,p in ipairs(visible) do
            local id=p.UserId;local suffix=p==player and " | YOU" or ""
            if blocked[id] and blockKnown then suffix=suffix.." | BLOCKED" end
            if mutedPlayers[playerKey(p.Name)] then suffix=suffix.." | MUTED" end
            local row=textObject("TextButton",listFrame,p.DisplayName.."\n@"..p.Name..suffix,12,true)
            row.Size=UDim2.new(1,0,0,46);row.LayoutOrder=i;row.BackgroundTransparency=0;row.BackgroundColor3=id==selectedId and C.teal or C.surface;row.TextColor3=C.text;row.TextXAlignment=Enum.TextXAlignment.Left;row.TextWrapped=true;round(row,8);padding(row,10,8,2,2);rows[#rows+1]=row
            row.Activated:Connect(function() if alive and roster[id] then selectedId=id;refreshRoster() end end)
        end
        if #visible==0 then local row=textObject("TextLabel",listFrame,"Tidak ada player yang cocok.",12,false);row.Size=UDim2.new(1,0,0,38);rows[1]=row end
        listFrame.Size=UDim2.new(1,-5,0,math.max(38,#visible*52-6))
        if target then
            local state=not blockKnown and "Unknown" or (blocked[target.UserId] and "Blocked" or "Not blocked")
            selectedLabel.Text=target.DisplayName.." | @"..target.Name.."\nRoblox: "..state..(target==player and " | YOU" or "")
            muteButton.Text=mutedPlayers[playerKey(target.Name)] and "Unmute Catch Notification" or "Mute Catch Notification"
        else selectedLabel.Text="Pilih player dari daftar di bawah.";muteButton.Text="Mute Catch Notification" end
        local names={};for key in pairs(mutedPlayers) do names[#names+1]=key end;table.sort(names)
        local summary=table.concat(names,", ");if #summary>180 then summary=summary:sub(1,177).."..." end
        mutedLabel.Text="Muted lokal: "..#names..(#names>0 and "\n"..summary or "")
    end
    refreshBlocked=function() readBlocked();refreshRoster() end
    -- Connect only to documented public APIs; no polling or hidden game remotes.
    for _,p in ipairs(Players:GetPlayers()) do roster[p.UserId]=p end
    connections[#connections+1]=Players.PlayerAdded:Connect(function(p) roster[p.UserId]=p;lastChange="JOIN | @"..p.Name;refreshRoster() end)
    connections[#connections+1]=Players.PlayerRemoving:Connect(function(p) roster[p.UserId]=nil;lastChange="LEAVE | @"..p.Name;refreshRoster() end)
    connections[#connections+1]=search:GetPropertyChangedSignal("Text"):Connect(refreshRoster)
    for _,eventName in ipairs({"PlayerBlockedEvent","PlayerUnblockedEvent"}) do
        local ok,event=pcall(function() return StarterGui:GetCore(eventName) end)
        if ok and event then
            local connected,conn=pcall(function() return event.Event:Connect(refreshBlocked) end)
            if connected then connections[#connections+1]=conn end
        end
    end
    local function cleanupPlayers() for _,conn in ipairs(connections) do conn:Disconnect() end;connections={} end
    gui.Destroying:Connect(cleanupPlayers);stop.Event:Connect(cleanupPlayers)
    refreshBlocked()
    local info=label("Block: dialog resmi Roblox. Mute: hanya notifikasi lokal.",34);info.LayoutOrder=order+200
end

if configured() then status("Konfigurasi awal tersedia. Test DEMO terlebih dahulu.") end

-- Monitor only the user-calibrated, visible popup. No broad scanning in background.
task.spawn(function()
    while alive do
        task.wait(1)
        if auto and alive then
            local d=parsePopup(scopedLines(resolve(calibratedPath)),inferredTier,assumeNormal)
            if not d then
                absentSince=absentSince or os.clock()
                if os.clock()-absentSince>1.5 then lastFingerprint=nil end
            elseif d.mutation then
                absentSince=nil;local fp=fingerprint(d)
                if fp~=lastFingerprint then
                    -- The visible popup is new. If a previous event failed, stop rather than fabricate/retry blindly.
                    if pending or busy then setAuto(false);status("Popup baru muncul saat antrean sibuk. Auto OFF; periksa manual.",true)
                    elseif os.clock()-lastAttempt<8.3 then
                        -- Wait while popup remains visible; do not mark sent before request starts.
                    else
                        -- No authoritative catch timestamp in popup. Let server label RECEIVED AT.
                        d.caughtAt=nil
                        previewData(d)
                        if requestSend(d) then lastFingerprint=fp end
                    end
                end
            else
                setAuto(false);previewData(d);status("Mutation tidak terlihat. Auto OFF; periksa detail manual.",true)
            end
        end
    end
end)
