-- JEJE WEBHOOK | Fish It catch notification companion v3.0.4 Multi Bot Blue Glass | Automatic local player catches
-- Protocol matched to JEJE Collection v3.0 Multi Bot (POST /catch; GET /bot-info).
-- No autofishing, game remote calls, private game hooks, or anti-cheat bypass.
-- Only use with sessions and data you are authorized to access.
-- Delta is an unofficial executor; its runtime and the actual Fish It UI have not been tested.
local CONFIG = {
    ENDPOINT = "https://jejehub.nekohost.id/catch", -- public gateway URL; no secret bundled
    ICON_IMAGE = "",         -- optional approved Roblox image asset: rbxassetid://123; default J mark
    TOKEN = "",              -- sender-only token, NEVER the admin token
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
    {name="Birthday Maja",tier="SECRET"},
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
    {name="Kraken",tier="SECRET"},
    {name="Grand Maja",tier="SECRET"},
    {name="Retro Maja",tier="SECRET"},
    {name="Big Crystal Goliath",tier="SECRET"},
    {name="Flame Tyrant",tier="SECRET"},
    {name="Steamforged Whale",tier="SECRET"},
    {name="Elemental Tempest Ray",tier="SECRET"},
    {name="Frost Moon Whale",tier="SECRET"},
    {name="Heartbreak Nessie",tier="SECRET"},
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
    "Birthday",
}

local function trim(v)
    return (tostring(v or ""):gsub("^%s+", ""):gsub("%s+$", ""))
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
    if k=="none" or k=="unknown" or k=="" then return "normal" end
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
-- Public system catch announcements only. No private chat, inventory, or game remote hooks.
local function chatPlain(v)
    return trim(tostring(v or ""):gsub("<[^>]*>", ""):gsub("&nbsp;", " "):gsub("&#160;", " "):gsub("&#x[Aa]0;", " "):gsub("\194\160", " "):gsub("\226\128\175", " "):gsub("%s+", " "))
end
local function stripRarityTags(raw)
    local tier,conflict
    local text=tostring(raw or ""):gsub("%[%s*([%a]+)%s*%]",function(label)
        local t=validTier(label)
        if not t then return "["..label.."]" end
        if tier and tier~=t then conflict=true end
        tier=t;return " "
    end)
    return trim(text:gsub("%s+"," ")),tier,conflict
end
local function replaceCatalog(rows)
    if type(rows)~="table" or #rows<1 or #rows>1100 then return false end
    local list,seen={},{}
    for _,entry in ipairs(rows) do
        if type(entry)~="table" or type(entry.name)~="string" then return false end
        local name,tier=trim(entry.name),validTier(entry.tier)
        if not tier or #name<1 or #name>64 or name:find("[%c%[%]]") or seen[name:lower()] then return false end
        seen[name:lower()]=true;list[#list+1]={name=name,tier=tier}
    end
    CATALOG=list;return true
end
local function catchFields(raw,mode)
    local text,declaredTier,conflict=stripRarityTags(chatPlain(raw))
    if conflict then return nil,"Rarity labels conflict" end
    if #text>600 then return nil,"Announcement too long" end
    mode=mode or "here"
    if globalTag(text) and mode~="global" then return nil,"Global ignored" end
    local scope,body=text:match("^%[%s*([%a%s]+)%s*%]%s*:?%s*(.+)$")
    if scope then
        scope=trim(scope):lower():gsub("%s+"," ")
        if mode=="global" then
            if scope~="global" and scope~="global alerts" and scope~="global alert" then return nil,"Not a global announcement" end
        elseif scope~="server" and scope~="public" and scope~="local" and scope~="here" and scope~="di sini" then return nil,"Not a server/public announcement" end
    else
        if text:sub(1,1)=="[" then return nil,"Unknown announcement scope" end
        body=text
    end
    local who,item,weight,chance
    -- Match using a lowercase shadow, then extract the original spelling and
    -- capitalization by byte position. The fish/mutation distinction needs it.
    local lower=body:lower()
    for _,verb in ipairs({"has%s+obtained","has%s+caught","obtained","caught"}) do
        local a,b,c,d,e,f,g,h=lower:match("^().+()".."%s+"..verb.."%s+an?%s+().+()%s+%(()[%d][%d,%.]*%s*[kmbt]?%s*kg()%)%s+with%s+a%s+1%s+in%s+()[%d][%d,%.]*%s*[kmbt]?()%s+chance[!%.]*$")
        if a then
            who=body:sub(a,b-1);item=body:sub(c,d-1);weight=body:sub(e,f-1);chance=body:sub(g,h-1);break
        end
    end
    if not who then return nil,"Catch format not recognized" end
    who=trim(who);item=trim(item);weight=trim(weight);chance=trim(chance)
    -- Names must be a Roblox-style username or a conservative plain display name.
    if #who>40 or not who:match("^[%w_][%w_ %-]*$") or #item>110 or #weight>32 or #chance>27 then return nil,"Invalid public catch fields" end
    return {player=who,item=item,weight=weight,chance=chance,declaredTier=declaredTier}
end
local function parseAnnouncement(raw,mode,metadataTier)
    local fields,why=catchFields(raw,mode)
    if not fields then return nil,why end
    local who,item,weight,chance=fields.player,fields.item,fields.weight,fields.chance
    local lower=item:lower()
    local chosen,prefix,chosenExact
    for _,entry in ipairs(CATALOG) do
        local name=entry.name:lower()
        if lower==name or (#lower>#name and lower:sub(-#name)==name and lower:sub(-#name-1,-#name-1)==" ") then
            -- Preserve the game's case distinction: GHOST Worm Fish is a
            -- mutation of Worm Fish, whereas Ghost Worm Fish is a fish name.
            -- Prefer an exact-case suffix, then the longest match within it.
            local exact=item:sub(-#entry.name)==entry.name
            if not chosen or (exact and not chosenExact) or (exact==chosenExact and #entry.name>#chosen.name) then
                chosen=entry;chosenExact=exact;prefix=trim(item:sub(1,#item-#entry.name))
            end
        end
    end
    local declared=fields.declaredTier or validTier(metadataTier)
    if fields.declaredTier and validTier(metadataTier) and fields.declaredTier~=validTier(metadataTier) then return nil,"Rarity labels conflict" end
    if not chosen then
        if not declared then return nil,"Ikan belum di katalog: "..item:sub(1,64) end
        -- Only an explicitly identified rare catch may use the no-artwork path.
        -- Unknown mutations and Big/Shiny prefixes are uppercase/known labels.
        local rest=trim(item);local modifiers={}
        for _=1,12 do
            local head,tail=rest:match("^(%S+)%s+(.+)$")
            if not head or not tail then break end
            local k=head:lower()
            if k=="big" or k=="shiny" then modifiers[#modifiers+1]=head;rest=tail
            else
                local matched
                for _,m in ipairs(MUTATIONS) do
                    if #rest>#m and rest:sub(1,#m):lower()==m:lower() and rest:sub(#m+1,#m+1)==" " and rest:sub(1,#m)==rest:sub(1,#m):upper() then
                        if not matched or #m>#matched then matched=m end
                    end
                end
                if matched then modifiers[#modifiers+1]=rest:sub(1,#matched);rest=trim(rest:sub(#matched+1))
                elseif head:match("^[A-Z0-9][A-Z0-9%-]*$") and head:find("[A-Z]") and #head>1 then modifiers[#modifiers+1]=head;rest=tail
                else break end
            end
        end
        if #rest>64 or not rest:match("^[%w][%w '%-]*$") or rest==rest:upper() then return nil,"Nama ikan baru ambigu; daftarkan di katalog" end
        chosen={name=rest,tier=declared};prefix=table.concat(modifiers," ")
    elseif declared and validTier(chosen.tier)~=declared then return nil,"Rarity berbeda dari katalog: "..chosen.name end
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
    if prefix=="" then mutation="Normal"
    else
        if #prefix>48 or not prefix:match("^[%w][%w '%-]*$") then return nil,"Invalid mutation prefix" end
        for _,m in ipairs(MUTATIONS) do if mutationKey(m)==mutationKey(prefix) then mutation=m;break end end
        if not mutation then
            -- New mutations in public catch notices use uppercase labels (e.g. BIRTHDAY).
            -- Preserve the label instead of requiring a static mutation whitelist.
            -- A conservative shape check avoids interpreting arbitrary title-case
            -- fish-name prefixes as mutations. Match only known catalog fish above.
            -- Limit to the gateway's 48-character mutation field.
            if #prefix>48 or not prefix:match("^[A-Z0-9][A-Z0-9 '%-]*$") or not prefix:find("[A-Z]") then
                return nil,"Unknown mutation / fish prefix"
            end
            mutation=prefix
        end
    end
    return {player=who,fish=chosen.name,tier=tier,mutation=mutation,weight=weight,chance="1 in "..chance:gsub("%s+", ""),location="N/A",shiny=shiny,big=big}
end
local function announcementText(prefix,text,mode)
    mode=mode or "here"
    local body,p=chatPlain(text),chatPlain(prefix)
    local plainPrefix,prefixTier,prefixConflict=stripRarityTags(p)
    if prefixConflict then return nil,"Rarity labels conflict" end
    if prefixTier then p=plainPrefix;body="["..prefixTier.."] "..body end
    if mode~="global" and (globalTag(p) or globalTag(body)) then return nil,"Global ignored" end
    if p:sub(1,1)=="[" then
        local scope=p:match("^%[%s*([%a%s]+)%s*%]%s*:?$")
        if not scope then return nil,"Unknown prefix" end
        scope=trim(scope):lower():gsub("%s+"," ")
        if mode=="global" then
            if scope~="global" and scope~="global alerts" and scope~="global alert" then return nil,"Non-global prefix" end
        elseif scope~="server" and scope~="public" and scope~="local" and scope~="here" and scope~="di sini" then return nil,"Non-public prefix" end
        if body:sub(1,1)=="[" then return body end
        return p.." "..body
    end
    -- Some clients put the system catch username in PrefixText rather than Text.
    local bodyPlain,bodyTier=stripRarityTags(body)
    local low=bodyPlain:lower()
    if low:match("^obtained%s+an?%s+") or low:match("^caught%s+an?%s+") or low:match("^has%s+obtained%s+an?%s+") or low:match("^has%s+caught%s+an?%s+") then
        local who=trim(p:gsub(":%s*$", ""))
        if who:match("^[%w_][%w_]*$") then return (bodyTier and ("["..bodyTier.."] ") or "")..who.." "..bodyPlain end
    end
    return body
end
local function channelKey(channel)
    return trim(channel):lower():gsub("[%s_%-]+", "")
end
local function isHere(channel)
    local key=channelKey(channel)
    return key=="here" or key=="chathere" or key=="herechat" or key=="disini"
        or key=="server" or key=="serveralerts" or key=="serverchat" or key=="local"
        or key=="localalerts" or key=="localchat" or key=="public" or key=="publicchat"
end
local function isSharedPublicChannel(channel)
    local key=channelKey(channel)
    return key=="rbxgeneral" or key=="rbxsystem"
end
local function explicitLocalTag(value)
    local v=chatPlain(value):lower()
    local scope=v:match("^%[%s*([%a%s]+)%s*%]")
    scope=trim(scope)
    return scope=="here" or scope=="server" or scope=="local" or scope=="public" or scope=="di sini"
end
-- Resolve only public roster aliases; ambiguous display names are never forwarded.
local function rosterAliases(players)
    local roster={}
    local function add(alias,username)
        local key=trim(alias):lower()
        if key=="" then return end
        if roster[key]==nil then roster[key]=username
        elseif roster[key]~=username then roster[key]=false end
    end
    for _,p in ipairs(players) do
        add(p.Name,p.Name)
        add(p.DisplayName,p.Name)
    end
    return roster
end
local function isGlobalChannel(channel)
    local key=channelKey(channel)
    return key=="global" or key=="globalalerts" or key=="globalalert"
end
local function excludedMetadata(metadata,mode)
    local m=tostring(metadata or ""):lower()
    for _,tag in ipairs({"friend","whisper","private","team","direct","teman"}) do
        if m:find(tag,1,true) then return true end
    end
    return mode~="global" and m:find("global",1,true)~=nil or false
end
local function diagnosticChannel(channel,metadata,hasSource)
    if hasSource or excludedMetadata(metadata,"global") or excludedMetadata(channel,"global") then return false end
    local name=trim(channel):lower()
    if name:find("party",1,true) or tostring(metadata or ""):lower():find("party",1,true) then return false end
    return true
end
-- Automatic local-player policy. Public system messages on known public channels
-- may have no scope label. The live roster check below is mandatory for all catches.
-- A scope-less message on a shared channel cannot prove the origin server, but
-- the named catcher must be present in this server. Explicit Global is always rejected.
local function localMetadata(value)
    local key=channelKey(value)
    return key=="here" or key=="server" or key=="local" or key=="public"
        or key=="herecatch" or key=="servercatch" or key=="localcatch"
end
local function eligibleSource(channel,prefix,body,metadata,hasSource,mode)
    if mode=="global" then return false end
    if not diagnosticChannel(channel,metadata,hasSource) or excludedMetadata(metadata,"here") then return false end
    if globalTag(prefix) or globalTag(body) or isGlobalChannel(channel)
        or trim(channel):lower():find("global",1,true) then return false end
    if isHere(channel) or isSharedPublicChannel(channel) then return true end
    -- Accept a renamed/missing channel only when the game explicitly marks it local.
    return explicitLocalTag(prefix) or explicitLocalTag(body) or localMetadata(metadata)
end
local function parseServerMessage(prefix,body,channel,metadata,hasSource,roster,mode)
    mode="here"
    if not eligibleSource(channel,prefix,body,metadata,hasSource,mode) then return nil,"Sumber bukan "..mode.." / bukan pesan sistem publik" end
    local text,why=announcementText(prefix,body,mode)
    if not text then return nil,why end
    local fields,err=catchFields(text,mode)
    if not fields then return nil,err end
    local username=fields.player
    if mode=="here" then
        username=roster[trim(fields.player):lower()]
        if type(username)~="string" or username=="" then return nil,"Player tidak ditemukan / nama ambigu" end
    end
    local metaTier=validTier(metadata) or validTier(trim(metadata):match("^%[%s*([%a]+)%s*%]$"))
    local d,parseErr=parseAnnouncement(text,mode,metaTier)
    if not d then return nil,parseErr end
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
if not game then return {playerKey=playerKey,pruneMutedQueue=pruneMutedQueue,validEndpoint=validEndpoint,validToken=validToken,normalizeEndpoint=normalizeEndpoint,mutationSet=mutationSet,passFilter=passFilter,fishSet=fishSet,replaceCatalog=replaceCatalog,parseAnnouncement=parseAnnouncement,announcementText=announcementText,parseServerMessage=parseServerMessage,isHere=isHere,isGlobalChannel=isGlobalChannel,eligibleSource=eligibleSource,rosterAliases=rosterAliases,publicFingerprint=publicFingerprint,publicEventId=publicEventId} end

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
local alive=true;local busy=false;local pending=nil;local lastAttempt=-100;local lastCompleted=-100;local sendInterval=8;local nextSendAt=-100
local QUEUE_LIMIT=2048;local MAX_RETRIES=5
local stopPublicMonitor,startPublicMonitor,resetMonitorData,recordDelivery
local publicQueue={}
local mutedPlayers={}
local endpoint=normalizeEndpoint(CONFIG.ENDPOINT) or "";local token="";local botReady=false;local infoBusy=false
local tierFilter={SECRET=true,FORGOTTEN=true};local selectedMutations={};local extraFilter={fish={},shiny=false,big=false}
local statusBox
local cleanupHooks={}
local function shutdown()
    if not alive then return end
    alive=false;token="";pending=nil
    for i=#publicQueue,1,-1 do publicQueue[i]=nil end
    if stopPublicMonitor then stopPublicMonitor() end
    for _,cleanup in ipairs(cleanupHooks) do pcall(cleanup) end
    cleanupHooks={}
end
stop.Event:Connect(shutdown)
gui.Destroying:Connect(shutdown)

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
local header=textObject("TextLabel",frame,"JEJE WEBHOOK",15,true);header.Position=UDim2.fromOffset(50,6);header.Size=UDim2.new(1,-144,0,20);header.TextXAlignment=Enum.TextXAlignment.Left;header.TextTruncate=Enum.TextTruncate.AtEnd
local subtitle=textObject("TextLabel",frame,"FISH IT / MULTI BOT 3.0.4",10,false);subtitle.Position=UDim2.fromOffset(50,25);subtitle.Size=UDim2.new(1,-144,0,14);subtitle.TextColor3=C.muted;subtitle.TextXAlignment=Enum.TextXAlignment.Left;subtitle.TextTruncate=Enum.TextTruncate.AtEnd
local mini=textObject("TextButton",frame,"-",22,true);mini.Size=UDim2.fromOffset(34,32);mini.Position=UDim2.new(1,-82,0,8);mini.BackgroundTransparency=0;mini.BackgroundColor3=C.surface;round(mini,9);stroke(mini)
local close=textObject("TextButton",frame,"×",20,true);close.Name="Close";close.Size=UDim2.fromOffset(34,32);close.Position=UDim2.new(1,-44,0,8);close.BackgroundTransparency=.10;close.BackgroundColor3=C.surface;close.TextColor3=C.red;round(close,9);stroke(close)
close.Activated:Connect(function()
    if not alive then return end
    shutdown() -- synchronous cleanup, even with deferred Roblox signals
    gui:Destroy()
end)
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
cleanupHooks[#cleanupHooks+1]=disconnectDrag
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
local function add(o,h)
    order=order+2;o.LayoutOrder=order;o.Size=UDim2.new(1,-5,0,h);o.Parent=pages[buildPage]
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
local function status(text,bad)
    if not alive then return end
    statusBox.Text=tostring(text);statusBox.TextColor3=bad and C.red or C.text;statusDot.BackgroundColor3=bad and C.red or C.green
end
local function pauseMonitor()
    if stopPublicMonitor then stopPublicMonitor() end
end
local refreshFailure
local function configured() return botReady and validEndpoint(endpoint) and validToken(token) and type(requestFn)=="function" end
local function requestSend(d,retry)
    if busy then status("Sedang mengirim...",true);return false end
    if not configured() then status("Hubungkan token bot yang valid terlebih dahulu.",true);return false end
    if pending and not retry then status("Ada pengiriman gagal. Retry atau buang antrean dulu.",true);return false end
    if retry and not pending then status("Tidak ada antrean retry.",true);return false end
    if os.clock()<nextSendAt then status("Menunggu cooldown bot.",true);return false end
    if retry then d=pending end
    if d.fromPublic and mutedPlayers[playerKey(d.player)] then
        if retry then pending=nil;if refreshFailure then refreshFailure() end end
        status("Notifikasi player dimute; tidak dikirim.");return true
    end
    if not retry and not d.isTest and not passFilter(d,tierFilter,selectedMutations,extraFilter) then
        status("Dilewati oleh filter panel: "..d.tier.." / "..d.mutation);if recordDelivery then recordDelivery(d.fish,"Filter panel") end
        return true -- mark catch handled; no HTTP request
    end
    d.eventId=d.eventId or HttpService:GenerateGUID(false)
    d.player=d.player or player.Name
    -- Only these fields go to your own endpoint. Never send inventory, cookies, or admin secrets.
    local payload={eventId=d.eventId,player=d.player,fish=d.fish,tier=d.tier,mutation=d.mutation,weight=d.weight,chance=d.chance,location=d.location,caughtAt=d.caughtAt,shiny=d.shiny,big=d.big,isTest=d.isTest==true}
    local okBody,body=pcall(function() return HttpService:JSONEncode(payload) end)
    if not okBody then status("Data JSON tidak valid.",true);return false end
    busy=true;pending=d;if refreshFailure then refreshFailure() end;lastAttempt=os.clock();status("Mengirim "..d.fish.."...")
    task.spawn(function()
        if not alive then return end
        local ok,res=pcall(requestFn,{Url=endpoint,Method="POST",Headers={["Content-Type"]="application/json",Authorization="Bearer "..token},Body=body})
        busy=false;lastCompleted=os.clock();nextSendAt=lastCompleted+sendInterval+.05;if refreshFailure then refreshFailure() end
        if not alive then return end
        if not ok or type(res)~="table" then if d.fromPublic then d.retryAt=os.clock()+5;publicQueue[#publicQueue+1]=d end;pending=nil;if refreshFailure then refreshFailure() end;status("Respons HTTP tidak pasti. Cek riwayat bot; lanjut tangkapan berikutnya.",true);if recordDelivery then recordDelivery(d.fish,"HTTP tidak pasti") end;return end
        local code=tonumber(res.StatusCode or res.Status or 0) or 0
        local decodedOk,result=pcall(function() return HttpService:JSONDecode(res.Body or "{}") end)
        local answer=decodedOk and type(result)=="table" and result.status or nil
        if decodedOk and type(result)=="table" and type(result.nextSendInMs)=="number" and result.nextSendInMs>=0 and result.nextSendInMs<=15000 then
            nextSendAt=lastCompleted+result.nextSendInMs/1000+.05
        end
        if code>=200 and code<300 and (answer=="queued" or answer=="submitted" or answer=="simulated" or answer=="duplicate" or answer=="filtered") then
            pending=nil;if refreshFailure then refreshFailure() end
            local msg={queued="Masuk antrean render server",submitted="Diteruskan ke WhatsApp (cek grup)",simulated="DEMO berhasil; tidak mengirim WA",duplicate="Duplikat: tidak dikirim lagi",filtered="Disaring oleh pengaturan gateway"}
            status("HTTP "..code.." | "..msg[answer]..(result.reason and (": "..tostring(result.reason)) or ""));if recordDelivery then recordDelivery(d.fish,msg[answer]..(result.reason and (": "..tostring(result.reason)) or "")) end
        else
            pending=nil;if refreshFailure then refreshFailure() end
            if recordDelivery then recordDelivery(d.fish,"HTTP "..code.." / "..tostring(decodedOk and type(result)=="table" and result.error or "Gagal")) end
            if (code==429 or code>=500) and d.fromPublic then
                d.retries=math.min(6,(d.retries or 0)+1)
                local waitSeconds=math.min(60,math.max(sendInterval,2^(d.retries+1)))
                if decodedOk and type(result)=="table" and type(result.retryAfterMs)=="number" then waitSeconds=math.max(waitSeconds,math.min(60,math.max(0,result.retryAfterMs/1000))) end
                d.retryAt=os.clock()+waitSeconds
                publicQueue[#publicQueue+1]=d
                status("HTTP "..code.." | Retry "..d.retries.." ("..math.ceil(waitSeconds).."s)",true)
                if recordDelivery then recordDelivery(d.fish,"Retry "..d.retries.." dalam "..math.ceil(waitSeconds).."s") end
            elseif code==401 or code==403 or code==409 then
                botReady=false;pauseMonitor();status("HTTP "..code.." | Hubungkan ulang bot / periksa grup.",true)
            else
                status("HTTP "..code.." | "..tostring(decodedOk and type(result)=="table" and result.error or "Pengiriman gagal; cek riwayat")..". Monitor lanjut.",true)
            end
        end
    end)
    return true
end
label("01 / WHATSAPP BOT",22,C.teal)
local tokenBox=input("Masukkan token bot (64 hex)","")
local botDetails=label("Bot: -\nNomor: -\nGrup: -",66,C.text)
local botFilterDetails=label("Filter dashboard: -",42,C.muted)
local connectButton
local function botInfo(candidate,connecting)
    if infoBusy or busy then return end
    if not validToken(candidate) or type(requestFn)~="function" then status("Token harus 64 karakter hex.",true);return end
    infoBusy=true
    if connecting then
        pauseMonitor();botReady=false;token="";pending=nil
        for i=#publicQueue,1,-1 do publicQueue[i]=nil end
        if resetMonitorData then resetMonitorData() end
        botDetails.Text="Memeriksa token bot...";botFilterDetails.Text="Filter dashboard: -";status("Menghubungkan bot...")
    end
    task.spawn(function()
        local ok,res=pcall(requestFn,{Url=endpoint:sub(1,-7).."/bot-info",Method="GET",Headers={Accept="application/json",Authorization="Bearer "..candidate}})
        infoBusy=false
        if not alive then return end
        if not connecting and token~=candidate then return end
        local code=ok and type(res)=="table" and tonumber(res.StatusCode or res.Status or 0) or 0
        local decoded,info=pcall(function() return HttpService:JSONDecode(ok and type(res)=="table" and res.Body or "{}") end)
        if code~=200 or not decoded or type(info)~="table" or type(info.bot)~="table" or not replaceCatalog(info.catalog) then
            if connecting or code==401 or code==403 then
                token="";botReady=false;pauseMonitor();botDetails.Text="Bot belum terhubung";status("Token/API bot tidak valid (HTTP "..code..").",true)
            end
            return
        end
        token=candidate;tokenBox.Text="";botReady=info.ready==true
        local serverMs=tonumber(info.sendIntervalMs)
        sendInterval=(serverMs and serverMs>=1000 and serverMs<=15000) and serverMs/1000 or 8
        local b=info.bot
        botDetails.Text="Bot: "..tostring(b.name or "-").."\nNomor: "..tostring(b.phone or "Belum tersedia").."\nGrup: "..tostring(b.groupName or "Belum dipilih")
        local f=info.filters
        if type(f)=="table" and type(f.tiers)=="table" then
            local tiers={};for _,t in ipairs(f.tiers) do if validTier(t) then tiers[#tiers+1]=t end end
            botFilterDetails.Text="Dashboard: "..table.concat(tiers," + ").."\nMutation: "..(type(f.mutations)=="table" and #f.mutations>0 and "terbatas" or "semua").." | Shiny: "..(f.shinyOnly and "only" or "all").." | Big: "..(f.bigOnly and "only" or "all")
        else botFilterDetails.Text="Filter dashboard: tidak tersedia" end
        if connectButton then connectButton.Text=botReady and "Ganti / refresh token bot" or "Connect Bot" end
        if not botReady then pauseMonitor();status("Bot belum siap: "..tostring(b.status).." / periksa grup.",true)
        elseif connecting then status(info.demo and "Bot demo terhubung" or "Bot terhubung. Monitor otomatis.");if startPublicMonitor then startPublicMonitor();selectTab(1) end end
    end)
end
connectButton=button("Connect Bot",function()
    local candidate=trim(tokenBox.Text);if candidate=="" then candidate=token end
    botInfo(candidate,true)
end,C.teal)
button("Test WhatsApp",function()
    requestSend({isTest=true,player=player.Name,fish="Withering Core",tier="SECRET",mutation="Arctic Frost",weight="900K kg",chance="1 in 3M"})
end)
label("Nomor disamarkan. Token hanya dalam memori.",28)
refreshFailure=function() end
-- Synchronize the admin-maintained catalog without asking the player to replace Lua.
task.spawn(function()
    while alive do
        task.wait(90)
        if alive and validToken(token) and not busy and not infoBusy then botInfo(token,false) end
    end
end)

label("02 / FILTER TANGKAPAN",22,C.teal)
local function tierToggle(tier)
    return button(tier..": ON",function(o)
        tierFilter[tier]=not tierFilter[tier];o.Text=tier..(tierFilter[tier] and ": ON" or ": OFF");o.TextColor3=tierFilter[tier] and C.green or C.muted
        status("Filter panel diperbarui. Filter server tetap berlaku.")
    end)
end
local secretButton,forgottenButton=tierToggle("SECRET"),tierToggle("FORGOTTEN")
pair(secretButton,forgottenButton)
local mutationFilterBox=input("Mutation (kosong = semua)","")
local fishFilterBox=input("Nama ikan (kosong = semua)","")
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
button("Reset filter panel - semua Secret & Forgotten",function()
    tierFilter.SECRET=true;tierFilter.FORGOTTEN=true
    selectedMutations={};extraFilter.fish={};extraFilter.shiny=false;extraFilter.big=false
    mutationFilterBox.Text="";fishFilterBox.Text=""
    secretButton.Text="SECRET: ON";forgottenButton.Text="FORGOTTEN: ON"
    secretButton.TextColor3=C.green;forgottenButton.TextColor3=C.green
    shinyFilterButton.Text="Shiny only: OFF";bigFilterButton.Text="Big only: OFF"
    shinyFilterButton.TextColor3=C.text;bigFilterButton.TextColor3=C.text
    status("Filter panel reset. Filter dashboard tidak diubah.")
end)
label("Shiny/Big disaring hanya jika tertulis pada pengumuman.",32)
-- One automatic local-player monitor; no source selector.
label("03 / AUTO CATCH MONITOR",22,C.teal)
local publicOn=false;local publicButton
local chatConnections={};local channelConnections={}
local acceptedCount=0;local droppedCount=0;local publicSeen={};local receivedIds={}
local apiEvents=0;local systemEvents=0;local lastDiagnosticRefresh=-100
local lastPreview="Menunggu tangkapan baru."
local rejectionCount=0;local lastReject="-";local lastDelivery="-";local lastUnknown="-"
local publicStatus=label("AUTO MONITOR OFF",96,C.text)
local rejectionStatus=label("Ditolak: 0 | Terakhir: -",78,C.muted)
local deliveryStatus=label("Pengiriman terakhir: -",48,C.muted)
local function refreshPublic()
    if not alive then return end
    publicStatus.Text="AUTO MONITOR "..(publicOn and "ON" or "OFF")..
        " | Player "..#Players:GetPlayers().."\nCatch "..acceptedCount.." | Queue "..#publicQueue.."/"..QUEUE_LIMIT.." | Drop "..droppedCount..
        "\nEvent "..apiEvents.." | Sistem "..systemEvents.." | Jeda "..sendInterval.."s\n"..lastPreview
    rejectionStatus.Text="Ditolak: "..rejectionCount.." | "..lastReject.."\nBelum di katalog: "..lastUnknown
    deliveryStatus.Text="Pengiriman: "..lastDelivery
    floatingDot.BackgroundColor3=publicOn and C.green or C.muted
    if publicButton then
        publicButton.Text=publicOn and "Stop Monitor" or "Start Monitor"
        publicButton.BackgroundColor3=publicOn and C.green or C.teal;publicButton.TextColor3=publicOn and C.dark or C.text
    end
end
local function recordReject(reason)
    rejectionCount=rejectionCount+1;lastReject=tostring(reason):sub(1,120);local unknown=lastReject:match("Ikan belum di katalog: (.+)");if unknown then lastUnknown=unknown end;refreshPublic()
end
recordDelivery=function(fish,reason)
    lastDelivery=tostring(fish):sub(1,64).." | "..tostring(reason):sub(1,100);refreshPublic()
end
resetMonitorData=function()
    rejectionCount=0;lastReject="-";lastDelivery="-";lastUnknown="-"
    acceptedCount=0;droppedCount=0;publicSeen={};receivedIds={};apiEvents=0;systemEvents=0;lastPreview="Menunggu tangkapan baru.";refreshPublic()
end
stopPublicMonitor=function()
    publicOn=false
    for _,conn in ipairs(chatConnections) do conn:Disconnect() end
    chatConnections={}
    for _,conn in pairs(channelConnections) do conn:Disconnect() end
    channelConnections={}
    refreshPublic()
end
local function enqueuePublic(message,channelHint)
    if not alive or not publicOn then return end
    -- Count callbacks before reading properties; property errors must not look like no events.
    -- Only official public chat events; never log or forward ordinary/private chat.
    apiEvents=apiEvents+1
    local function refreshDiagnostic()
        local now=os.clock()
        if now-lastDiagnosticRefresh>=0.5 then lastDiagnosticRefresh=now;refreshPublic() end
    end
    local ok,source,channel,prefix,body,id,metadata=pcall(function()
        return message.TextSource,message.TextChannel and message.TextChannel.Name or channelHint or "",message.PrefixText,message.Text,message.MessageId,message.Metadata
    end)
    if not ok then lastPreview="Event masuk; properti chat tidak terbaca.";refreshPublic();return end
    if not diagnosticChannel(channel,metadata,source~=nil) then refreshDiagnostic();return end
    systemEvents=systemEvents+1
    local text,why=announcementText(prefix,body,"here")
    local fields,fieldError
    if text then fields,fieldError=catchFields(text,"here") end
    if not fields then
        -- Only show generic parser reasons for catch-shaped system announcements.
        if chatPlain(body):lower():find("obtained%s+an?%s+") or chatPlain(body):lower():find("caught%s+an?%s+") then
            recordReject("Parser: "..tostring(why or fieldError or "Format tidak dikenal"))
        else refreshDiagnostic() end
        return
    end
    if not eligibleSource(channel,prefix,body,metadata,source~=nil,"here") then
        recordReject("Kanal: "..(trim(channel)=="" and "(kosong)" or trim(channel):sub(1,36)));return
    end
    local receivedKey=publicEventId(id)
    local nowEvent=os.clock()
    if not receivedKey then receivedKey="raw:"..text end
    for key,expiry in pairs(receivedIds) do if expiry<=nowEvent then receivedIds[key]=nil end end
    if receivedIds[receivedKey] then return end
    -- Keep the per-session input dedup cache bounded even during busy servers.
    local n,oldestKey,oldestExpiry=0,nil,nil
    for key,expiry in pairs(receivedIds) do n=n+1;if not oldestExpiry or expiry<oldestExpiry then oldestKey,oldestExpiry=key,expiry end end
    if n>=256 and oldestKey then receivedIds[oldestKey]=nil end
    receivedIds[receivedKey]=nowEvent+10
    local names=rosterAliases(Players:GetPlayers())
    local d,why=parseServerMessage(prefix,body,channel,metadata,false,names,"here")
    if not d then
        recordReject("Parser: "..tostring(why));return
    end
    if mutedPlayers[playerKey(d.player)] then recordReject("Mute: "..d.fish);return end
    if not passFilter(d,tierFilter,selectedMutations,extraFilter) then recordReject("Filter panel: "..d.fish.." / "..d.tier);return end
    d.fromPublic=true
    local now=os.clock();local fp="data:"..publicFingerprint(d);local eid=publicEventId(id);local key=eid and ("id:"..eid) or nil
    local count=0;local oldest,oldestTime
    for k,expires in pairs(publicSeen) do
        if expires<=now then publicSeen[k]=nil else
            count=count+1;if not oldestTime or expires<oldestTime then oldest=k;oldestTime=expires end
        end
    end
    if (key and publicSeen[key]) or (not key and publicSeen[fp]) then return end
    if #publicQueue>=QUEUE_LIMIT then droppedCount=droppedCount+1;lastPreview="Antrean penuh; hentikan monitor jika notifikasi terlalu ramai.";refreshPublic();return end
    while count>=254 do
        local kMin,tMin
        for k,t in pairs(publicSeen) do if not tMin or t<tMin then kMin=k;tMin=t end end
        if not kMin then break end
        publicSeen[kMin]=nil;count=count-1
    end
    publicSeen[fp]=now+20;if key then publicSeen[key]=now+600 end
    d.eventId=eid or HttpService:GenerateGUID(false)
    local dateOK,iso=pcall(function() return DateTime.now():ToIsoDate() end)
    if dateOK and type(iso)=="string" then d.caughtAt=iso end
    publicQueue[#publicQueue+1]=d;acceptedCount=acceptedCount+1
    lastPreview=d.player.." | "..d.fish.." | "..d.mutation;refreshPublic()
end
startPublicMonitor=function()
    if not alive or publicOn then return end
    if not configured() or busy or pending then status("Simpan koneksi atau selesaikan pengiriman gagal dahulu.",true);return end
    local service=game:GetService("TextChatService")
    publicOn=true;lastPreview="Menunggu event tangkapan satu server."
    apiEvents=0;systemEvents=0;lastDiagnosticRefresh=-100
    local function attachChannel(obj)
        if not publicOn or not obj:IsA("TextChannel") or channelConnections[obj] then return end
        if not diagnosticChannel(obj.Name,"",false) or trim(obj.Name):lower():find("global",1,true) then return end
        -- A custom channel is accepted only if the message itself has a local tag.
        local directOK,directRequester=pcall(function() return obj.DirectChatRequester end)
        if directOK and directRequester~=nil and directRequester~=0 then return end
        local ok,conn=pcall(function() return obj.MessageReceived:Connect(function(msg) enqueuePublic(msg,obj.Name) end) end)
        if ok then channelConnections[obj]=conn end
        refreshPublic()
    end
    local function connect(obj,eventName,fn)
        local ok,conn=pcall(function() return obj[eventName]:Connect(fn) end)
        if ok then chatConnections[#chatConnections+1]=conn end
        return ok
    end
    -- Subscribe to the service and relevant known public channels; deduplicate deliveries.
    local serviceOK=connect(service,"MessageReceived",enqueuePublic)
    connect(service,"DescendantAdded",attachChannel)
    connect(service,"DescendantRemoving",function(obj)
        local conn=channelConnections[obj]
        if conn then conn:Disconnect();channelConnections[obj]=nil;refreshPublic() end
    end)
    local found,objects=pcall(function() return service:GetDescendants() end)
    if found then for _,obj in ipairs(objects) do attachChannel(obj) end end
    if not serviceOK and next(channelConnections)==nil then
        stopPublicMonitor();status("Event publik tidak tersedia. Tidak ada data dikirim.",true);return
    end
    refreshPublic();status("Monitor aktif. Event 0 berarti belum ada callback chat.")
end
publicButton=button("Start Monitor",function()
    if publicOn then stopPublicMonitor();status("Monitor dihentikan; antrean dipertahankan.");return end
    startPublicMonitor()
end,C.teal)
-- Use backend-advertised pacing and one in-flight send per bot. Delayed retries do not block fresh catches.
task.spawn(function()
    while alive do
        task.wait(.1)
        if alive and publicOn and #publicQueue>0 and not busy and not pending and os.clock()>=nextSendAt then
            local index;local now=os.clock()
            for i,d in ipairs(publicQueue) do if not d.retryAt or d.retryAt<=now then index=i;break end end
            if index then
                local d=table.remove(publicQueue,index)
                if not requestSend(d) then table.insert(publicQueue,index,d) end
                refreshPublic()
            end
        end
    end
end)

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
    local blockButton=button("Block",function() prompt("PromptBlockPlayer") end)
    local unblockButton=button("Unblock",function() prompt("PromptUnblockPlayer") end)
    pair(blockButton,unblockButton)
    local muteButton=button("Mute Catch Notification",function()
        local target=selectedPlayer()
        if not target or target==player then status("Pilih player lain dahulu.",true);return end
        local key=playerKey(target.Name)
        if mutedPlayers[key] then
            mutedPlayers[key]=nil;status("Notifikasi @"..target.Name.." diaktifkan kembali.")
        else
            mutedPlayers[key]=true
            local removed=pruneMutedQueue(publicQueue,mutedPlayers)
            if not busy and pending and pending.fromPublic and mutedPlayers[playerKey(pending.player)] then pending=nil;removed=removed+1;if refreshFailure then refreshFailure() end end
            lastPreview="Mute @"..target.Name.." | antrean dibuang: "..removed;refreshPublic()
            status("Notifikasi @"..target.Name.." dimute di client ini. Pesan yang sudah dikirim tidak ditarik.")
        end
        refreshRoster()
    end)
    local mutedLabel=label("Muted: 0",54)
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
    cleanupHooks[#cleanupHooks+1]=cleanupPlayers
    refreshBlocked()
    local info=label("Block: dialog resmi Roblox. Mute: hanya notifikasi lokal.",34);info.LayoutOrder=order+200
end

if configured() then status("Konfigurasi awal tersedia. Test DEMO terlebih dahulu.") end
refreshPublic()
