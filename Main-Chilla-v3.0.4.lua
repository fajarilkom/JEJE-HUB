-- Webhooknya Chilla | Fish It catch notification companion v3.0.4 Multi Bot Lotso Pink | Automatic local player catches
-- Protocol matched to JEJE Collection v3.0 Multi Bot (POST /catch; GET /bot-info).
-- No autofishing, game remote calls, private game hooks, or anti-cheat bypass.
-- Only use with sessions and data you are authorized to access.
-- Delta is an unofficial executor; its runtime and the actual Fish It UI have not been tested.
local CONFIG = {
    ENDPOINT = "https://jejehub.nekohost.id/catch", -- public gateway URL; no secret bundled
    ICON_IMAGE = "",         -- optional approved Roblox image asset: rbxassetid://123; default embedded Chilla portrait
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

-- Compact Lotso pink glass shell: native Roblox GUI; no external UI library.
local C={bg=Color3.fromRGB(53,17,37),surface=Color3.fromRGB(83,28,54),raised=Color3.fromRGB(131,39,77),line=Color3.fromRGB(187,80,120),text=Color3.fromRGB(255,242,230),muted=Color3.fromRGB(245,186,206),teal=Color3.fromRGB(178,48,101),green=Color3.fromRGB(81,223,164),red=Color3.fromRGB(255,145,145),dark=Color3.fromRGB(53,17,37)}
local function round(o,r) local u=Instance.new("UICorner");u.CornerRadius=UDim.new(0,r or 8);u.Parent=o end
local function stroke(o,col,thickness) local u=Instance.new("UIStroke");u.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;u.Color=col or C.line;u.Thickness=thickness or 1;u.Parent=o;return u end
local function padding(o,l,r,t,b) local u=Instance.new("UIPadding");u.PaddingLeft=UDim.new(0,l or 0);u.PaddingRight=UDim.new(0,r or l or 0);u.PaddingTop=UDim.new(0,t or 0);u.PaddingBottom=UDim.new(0,b or t or 0);u.Parent=o end
local function textObject(class,parent,text,size,bold)
    local o=Instance.new(class);o.BackgroundTransparency=1;o.BorderSizePixel=0;o.Text=tostring(text or "");o.TextColor3=C.text;o.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham;o.TextSize=size or 13;o.Parent=parent;return o
end
local root=Instance.new("Frame");root.Name="SafeArea";root.BackgroundTransparency=1;root.BorderSizePixel=0;root.Size=UDim2.fromScale(1,1);root.Parent=gui
local frame=Instance.new("Frame");frame.Name="Panel";frame.Size=UDim2.new(.90,0,.88,0);frame.Position=UDim2.fromScale(.5,.5);frame.AnchorPoint=Vector2.new(.5,.5);frame.BackgroundColor3=C.bg;frame.BackgroundTransparency=.16;frame.BorderSizePixel=0;frame.ClipsDescendants=true;frame.Parent=root;round(frame,13);local border=stroke(frame,C.teal,1.4);border.Transparency=.15
local limit=Instance.new("UISizeConstraint");limit.MaxSize=Vector2.new(370,350);limit.Parent=frame
local mark=textObject("TextLabel",frame,"C",22,true);mark.Position=UDim2.fromOffset(10,8);mark.Size=UDim2.fromOffset(32,32);mark.BackgroundTransparency=0;mark.BackgroundColor3=C.raised;round(mark,9);stroke(mark,C.teal)
local header=textObject("TextLabel",frame,"Webhooknya Chilla",15,true);header.Position=UDim2.fromOffset(50,6);header.Size=UDim2.new(1,-144,0,20);header.TextXAlignment=Enum.TextXAlignment.Left;header.TextTruncate=Enum.TextTruncate.AtEnd
local subtitle=textObject("TextLabel",frame,"FISH IT / MULTI BOT 3.0.4",10,false);subtitle.Position=UDim2.fromOffset(50,25);subtitle.Size=UDim2.new(1,-144,0,14);subtitle.TextColor3=C.muted;subtitle.TextXAlignment=Enum.TextXAlignment.Left;subtitle.TextTruncate=Enum.TextTruncate.AtEnd
local mini=textObject("TextButton",frame,"-",22,true);mini.Size=UDim2.fromOffset(34,32);mini.Position=UDim2.new(1,-82,0,8);mini.BackgroundTransparency=0;mini.BackgroundColor3=C.surface;round(mini,9);stroke(mini)
local close=textObject("TextButton",frame,"×",20,true);close.Name="Close";close.Size=UDim2.fromOffset(34,32);close.Position=UDim2.new(1,-44,0,8);close.BackgroundTransparency=.10;close.BackgroundColor3=C.surface;close.TextColor3=C.red;round(close,9);stroke(close)
close.Activated:Connect(function()
    if not alive then return end
    shutdown() -- synchronous cleanup, even with deferred Roblox signals
    gui:Destroy()
end)
local show=textObject("TextButton",root,"C",25,true);show.Name="FloatingLogo";show.Size=UDim2.fromOffset(48,48);show.Position=UDim2.new(0,12,.5,-27);show.BackgroundTransparency=0;show.BackgroundColor3=C.bg;show.BackgroundTransparency=.13;show.AutoButtonColor=false;show.Active=true;show.Visible=false;round(show,24);stroke(show,C.teal,2)
local ensureFloatingLogo
-- The floating portrait is embedded at icon resolution. No remote image request.
do
    local iconId=trim(CONFIG.ICON_IMAGE)
    local attempted=false
    local PHOTO_SIZE=44
    local PHOTO_RGB={
    "a06168af6573cd768cd77c96d57b94d76a8ce06d91dc6c90dc7091e27599f290aff18cade27299ee7ca5e976a1ab5970c65d76b25d70b57678fcd0c2c375889c476088455574434ab97b7ef79b9ef68c9ecf707cbf60679d5d738c8090867b868f8982936c75be6365d56c68e37664f99e75af6f60bd918b9d5f67b45c6e98515ab67977",
    "ed7b9cee7098eb799ced88a9f380aaeb6c97f0729ef577a8ee6e9df990b6ed86a8e97c9fe27397df678de46b91dc6385b854748f5c7672526b765e7564577765608466658a534b5d7d51619a5067c75e71ad627f66547c4f53796d5c915b55844c5777353d622e304996586dee7491fc988ec6785dc3918cbd797fa0656e945c62b47279",
    "cb7687da7d90c67481df7997ea779ed8738cf289abed779fe5648fef8dabe7839ee97c9ce6708fcc5b77c4608897639a5d5c925357904448793a3f673335583335554f4f754d4f6f656b8f686d876760777d697e5c536f443e646037724942753a407061497b99497ee45b94f881b1e9a0a2e17f63ce8e83c38385ae757baf727ab3737b",
    "c8707fd27f8cca6c7dd6718ad88195d56680dc7b91c9697cd16f84cc7385d47688ca70889d6391745a8e5a56935459a059589f4e4b8a3d3d6b2f2f4d2824361d1a251b192524233526253b3f3d5c575a835c5e7c6d68815a4e633c384744365bb7619ce85c96ef4e7ee4446da3505eac9c9cdb917bf8c79ad5988dc48486be7b81bc797f",
    "c88689c58284c77a82c37c83c7868cc8727fc3727dbb6973bb6c75c26e79985461412f452c2e5030325236355a3a39663b3c6d44447a48467e48497a46495d33323d0f0e1827283a36364d2b2b432d2d4d4142664f50795b5a8064657d9e5a84f95592db3159b62238691e28494c4e8e8d99d3bca6fff8b4dcae92c48580c07d7ec6847f",
    "b97f7cb57877b27475b37174b16f73af6f72b06d71af6c71b26e73945c602e1f2532232d251d2328202c2a233725233a36355f3b3a6946467e292847241c272d26332b2d46393a5e4d4d7953538345476f26263d2f2e4940406c55597a71596fd6456ea7233f291419181d1f504c597d7482ccc5baffffeae4c2a7cc8f88cb8f89d89e8e",
    "cf5d7dc9667ec16e7dbc737db7737cb37278b07376af7378a96c733c272821191c2f2023251b20241b2220191f271f2a251a272e273d462b355e2b27a66469a5758c413e684948743b3c603d3f684b4c7a4c4b7733304e2824383a37555a5d788a657677656a141718241c212b282a605c62a2979ff4d9dde0b1a5d39989e6b092ecbf98",
    "d84265d83d6ad53d6dd8406eda4271d04770c5496dcd52777a3a4c1a18162b2122241b1c251c1e21171a291e22311e1e3321276e3f3e9e4f46c7706fe79aa5e6a0af7449612b2a4a3635542a29422f2f4c3d3d654a487836324e211d31514f6a50526095978c55594f18141a292426413e4572636fe49dcae5acafdca47ffbe2a7f5daac",
    "e1956bdd8c68db7f66e07265e36865de5e61db5763db506553232a2e2223231b1b281e1f231a1b2b1f1f4526243d242673413daf594dc9736ce49296f2aab4f5afb7cd7e7e6335382f274128253d1f1a27211e2e2e2d4038384d2c293a28243b5150696c65605c5f520d090f26202629252b4c3f4cd38fc3f6baacf2cb9afdfec1f9dfbc",
    "dc956adf9b6ee19f6de3a46ee7a76ee4a46eeda977b8845d61302d63312e1a1918291d1e1e161823171a25191b2e1d1fae5a51d87b70e5908a8b575c714954ad7884d28b93c16d63884642452d41221e2c1b151a2d28335353696d6881342d3d3c3352785e7a443d411811191c161d221d223a303cbd759af4b19ff5e5b7ffffe5fbe3d1",
    "cb7662cd7963ce7c62d28163d68566d68666e3926e98624d1e101428191a251c1e1a13132f1c1f4526264c2e2c753e38d6766ae78e80e78d846537361a0f1321161e35263448313e6938367d403b4e2f2f231c20201b205250687878984e4d61261d31634864504a52251b1f1811171d181e312830c782b9e9a89fead5b8fdfcfcfcdcf4",
    "ce7064cd7164cd7163ca7062ca7062c96e61d576657c4442120c1323181b1e1415562a27ab534ac86258d0675adb7165e48277e88e80e5897ed3756dbb6359ad5b5198514a8145436135344b2a2769352f4a2b29231e21332f3a4845554a4c5f1a1a253c3b4870636d3c3836110c111c161c29222cb0638be59a8ae3a9acfed4fef7add8",
    "de6d6bde6c69dd6d6ada6c68dc6d69d56965e97671834145100b121f1319502624b25349cb6158cf635bd1655cdb726ae8867beb8c7fe58379dd776edb7166db6e64de6f66dd7169d76d62ba5d54753b35632f2c3821243531382c232c5c666832363c3631419c778d7254610d0c101d171d271e27b56a9cd78a88db6f82fb9fd6fab0ed",
    "e16f72e16e70e47476e57477ea7678e37174f77d7d89434b0e0b111c10158d423fc55a53c45c54cb605ad0645dde756de8877bea8a7ee37e75da7168d46962d0655dd0645cce665dcd665ecc655cc46159964641642f2e2c1e222319204542483535402d28387b707f5546521710181e181e2c202db96697ce837fde637fe44e77ef75b2",
    "dd6f6fdf7072e17373e27475e57678e47879f37f818a444a0e0b0f221313a74e4ac6605bce6f6ece6c6dcc6562da726ae8877bea8a7ee07a70d66c63ce655dcc6965d1706fcf6e6ec96764c4615ac25e57bb5c5496454047212323181e3227312b2532261f2d58536363525d1e121b1d191e2c1f2dbb688fcd7972ee82aeeb5e8fe863a6",
    "c87367c67467c37466c67467c57568c17365cd7c6c90554e120c10301b1bb25858b66168be6c72df7f86d77379d5716bea8b7fe98c7fdd796fce6961d47171e78690e58591e2838fda7b84c56565ba5a55ba5c55ab514c632e2d23181e2a202829212b29222e514a595c434d160e121d191e332233d582bdd97a7cdc5b7cfa85bdf686ce",
    "b47d5db47e5cb37d5bb47e5db37e5ab57f5ab7815caa76582b1c1d25181f47272c6e494d75504e7b4944c36d71dc7a77ea9086e98e84dc7a72d36e6cd5787fa35e628b53548b51568f4f57a65a60b35b5cb75a55b357526b333121171c2d222b2d252f26202d5e59683e363f110c10211b21302033bd6386e17c80dd5780dc4773f076b2",
    "b07d5cb2805db37e5cb37f5eb37f5cb47f5eb17d5cc0886568423f1f111a6f4a4faf847f573226321c12804944e28383ec938ceb9187df7c79d0707474443b4b281a563325805b5284605c5335366d383ca45251b85d58632f2e1d151c281e2830242f382f376b65733c37400c070c231b22362037c776a1da7678f47cb3df5585ee83c7",
    "b17a59ad7859ac785bac7959ae7959ad7759aa7a58c67a66883c44542f2fd98e9188554c160700070603673935e69395ed9d9ce89490e18182ad61605a30222d1616301815724d42c7988db4817e704342a75656c0615d69323324182133232e5e414dbb666ad37a84b47a7c332928161116442741dd8bc5da7a86d95784f982bdf68fd5",
    "a8785db58364be8464bc8262b78362b48563af845bc0655f9d3442a4636bd98e9cb2707478494c734d53b87179f58f9df09ba7eba8afe698a4bf777d6c342a140709170e0d4d291fb5857bcc9591b6716fcb6e6cdb7f7779413d361a285e2d41733e44d45d65ce5259ef6971d787892e2728492745e89fe4fdacf4d44e82d64a70f99ae4",
    "5636397248479f5951c96e61e17f6cee9373f3ae7cc56a62c85c6def909eec97a6f2a4b4faafbefdbdcbef929bdf5554e06b6decabb6f0b2c0f1aebcdd97a4b57a84ad747bbb7e7fdea19fe4a5a4e2a19debaaa3fec4b6a3676023131c311d269c4548b84148bc3d43c23841f3656d89615f4a2447eb91e2f697ebf575bcda517eec8ad4",
    "3619253618243d1f2a4a252f64343d914d4cc46e5ecc696cda6b7ae3757ee48289e78c92e69296e69ba1e49293de817de18887e99da5efa4afef9fadf09ca9f699a6f795a4f798a4f89fa7fdaeb1fec5c1faddd1ffe3d3a56d66171116572f32a54142af4146bb3e46c03a43e34e58ae6063552d4ee78adde886d9da5691fc7ebcf290dd",
    "3d1f293a1d263e1e26351a232e1720321b253f232ca55964d5636ad16061da6b69dd756fdc7b75d66b66ce544fd05f5bd6716edd7e7ae38585e47e82e0767bdb6e74d8646dd45d66db686fe98284f7a4a0f9c9bdfedccc8c625b190e149b5454a44445b3474ec14c56c64a55e75a63a05858795879f6a1ece78bddc94078d14b77ed8ada",
    "3a1920391b22371b24361b22341a23321b232a161d61343cd26064cc5953d06359d86e62da7669db7467d46f5dd16c59d36d5dd87368d97066d76a61d3635dcf5e59cc5855c75251c45050ce5f5ee57f7bf4a49bffc8b65f423e4c272bb0595ba6484fb74f5bc35664d15f6de7666d674644808388d694bbf196daeb82c8cc5c95db87d0",
    "2b141a2f161e30161f31161f321720311821321a222c171f66333ac05956c75951c96058d5736bd67169d56e60d36e5ed26c5bd36c5bd46b57cf6653cd5e52c75650c1524bbf514aba4d49ba4d4acd6760ed988ae0a08f331d1f8c4f52b45b61b45b6ac66678ce6578dc616d9143472a242890908dd2cbc8cf709de680b7ef8fccec97d5",
    "2a141b2a131a2a151a2d151b2f141c2b141c29151b2c192223182551282abf6262e58d93ee9ca4dc7377c55a53d1685bce6755ce654fcc624cc9604cc55b4cc05549ba5147b54e44b04b45ab4843b6574fe3897b87514a271619a05355b75b63c05f69c55e6bc96c73955f5b160a0e1a131b5a545da4b7a9b5a09d7d374cb9557cda699d",
    "3a1a212d161b2914192d151c2b131a28131829131827141b291821201218b96d6df79ea1e99192d05e62963030a24139bf584ac05949be5947b85646b55346b25044ad4c42a5483ea0463f9f443fa44a449f4d4a411f261d161d543e3eaf9a85bba0875c2d2898897ae0f8dd9fac9c797d727e887cbfd5bee4f7df5e5a4c402924663a41",
    "4e232b2d13192c141a2d131b2e131b28121824101623121729171e1d0f15884c4cf1877de2847ae99191c1757690424383332c9341369c46399c473b9c463b9a443a98433996433b8e4039823d396733343e2d283e423689997367704c9ba584d6edc1574d3c6c6154e9fadae3f9d8f4ffeaddfad6d0eecdedffeab2baa6352b1f3d362a",
    "683a432b13182d131a2b12192c13192813182612162011152311171c0e15311a1dc46052db6751d8715de5867ae5918ea25c5b652a2474342d7d37317e39338039327838335f322e503e32382b283c47314d7f49415b3b8fa574aac388797c57cbdaaf605141645747d3e5bad2e1b8dcecc6bcd2b0c0d2b8d4e2c7ddf2d6554d4049342d",
    "955e6c32171d2a13192912162611152612172612162310151e0e13210f151b0c113e1e21a64f44d16250cd614fd26f61d97d776f3b345e2f276e342f6f352e76383348302924292034413539413641643c3a5c3034302737352395ab7281895fb1bc92564737635745c8e0abc5dbaad5edc2999b82935d52a66457b59487715c51463329",
    "7d4a5434191d2912172a1317250f132611162310142410152211131e10131e0f131a0d10221315673431a34e44ca6759cb695f66483f51332b6c362f733630633931434d3c354134455146526758566e5b516150515b4c3e45366e805d84946fb6c59c817f65534539bacfa1bed7a5d1ecc3a58e7cc26248d7765d8e433b853e42643536",
    "4122253422242211151f080e250f14240f14231014220e142613162a1718200f121d0e122012152d302c643832bd665ca2685e50594c2e2e24472c244f352b422c245c584c34453631322933352b373a2f3d4338424b40444d43444e444a57495c695c67786c6a7a787b8781949d8ac1d5adb58483e1827cdb7c608b4c3c723133953943",
    "230a0d4d534b6a80762b342e170a0b1f0c101f0e12231115331e21361f222715171a0c0f2014164d50465d50466c5850576554364b3b2c32282f1e1a262b203e2c28643d3f252e222928202d2c232f2c25302e26312e27312e272e2b262c2c27353934484f4f525e604350524b5a5e6b736f9d5e6cd48293eb938a9048404f2023752c32",
    "35131c692233af47669d697854514f161311190b0d28161a3a24273f24283d23252511133a3835434c3c383a2b343a2b3644343c483b313e333c1f2127251d3424224b232720251c2e272125291f23281c27281f2928212b2a242a2b2331312b3e403b4046413e3a35443634425958805e65c93e60c3536df1a199b45c597a222e822632",
    "9930648c1a4891123da41a48b53b66742644270a121d10112c1e203d282946292c3c21254946403f4c3b3b3b2d3b392c3e4438516a59334536361d1c24291f321f1c3c1d1f262b2341262b3623272726211f281f22261f26281f282c222f2e2730312c2d241e4e1c19441310493f42bd727fd34566e8436beb6879b33548ba213fcf334e",
    "761e45922c5d983161972f5f9c285ea328638b2153711b44601d3b542437572f334a2f32514b47513e3a3c3a2e393f314c5b4c55725f2a291f2b1a171f261d2b251e242018405746382b2b280f1a311a2230222528252127271f25261e23241c2a241d4d1d18430e0a26110a6e4247b95e67aa4059c6456feb3a63b60624701b2a652228",
    "370f1642102055192f6a224079234a7d1e4b7c2248871c4b81154b8d2346cb553a612a268f2b4dda2964b72f5a843c4f5d655a2d43332b18182e211d1c241a24261d3e3d34698d744b4337230001260c12280e152710152b171a2e1b1f302221431a15441412311815210e0a623232a44d51923445ad4d76ce2f56c2000e321a16402020",
    "3d131b3a111938101638111740111c4b1424441a1e4d1325580f3066172a832c114e1719780928ac0831c71348db1c5bd43d6c4b33332c1b1836201e34221e3030265e4a45697766668a6c583f2b47170f370c0c29080826090d2b0f143f1a18390f082e1519382126220c0a2f0d0999464a943b499b5076ac425bd3244dbc3e67c84570",
    "3e131f3e131f3e131e3d141e3b151d3a141b350d133815193e171c3c15193710133b15193a1014490611570716620b1d781b3161222b4f191d53161e55171f4d1a1c4b22215439336863586f664f653b2363371e562a15471d113e170d431512410f123d131c4219213b1316420e14742a378a374d8a4d668a5c68bc3862ef3879e73c7b",
    "3a232a3c1c263e18243d17223c17213e17214017213d17213d171d3e171d491f26451a2344182147182341141c44161e41151b4113194d1a214c181e471317470f154a0f174a0c144a0a134b0f154c151a501b1c52211d5e23236b222f6e1c38641a376c2141641a3a712447671d426420466a2a5163264a701238db2c61e6376de53c77",
    "371d223c1f253b18234018234018243f1a24401a243f19243e1822461f2a481e2a481f2b4b2531421d28421a25431a25431720441922451b2442161d3e11173d1016401217421317411117400f164411174f131f55132b5f10305b14345511325014345818395619385017346021436225496125495f22456d1939841535b4234dcf2757",
    "3c0f15380c12350c123c11173e121a3f151d3f151e401620401a244a23314e2533421c26492431411d284019243f172340172140161f3e141c3d12183d11163d111734081132050c40131849181f500c235d15345019354a143146112c4a16304e16304c142e521530501530581c38541833531431551933551d364f1e354f102862132a",
    "3d0d13450e184f111f3b0d14380d123b0c133c0d133b0f153c1218451b244a202a4119214219234117204217224016204116214317213f151d3c12193b1118380c1568372eb58056deab6fedbf7fa36e61410d2848162f43132a45142a49172d48142b4811294e1029470e2749112a591d365519324e172f51172f51142d4f162d5c2537",
    "4c0e186a10267818305e0f2431090e380b0f360b104108123f0b1340161a45191c41161946191e471b2343181f3e131b4117204016203f141c3f141d42161f9f6750f3b167febb64fcbc61ffc964f7d4965e2f3e3f0c23451227491a2e48182d431026471027450d24420d24450f2653142e53142c4c142b52152e4d102756182d5f1f2f",
    }
    local function rgb(x,y)
        local row=PHOTO_RGB[y+1];local i=x*6+1
        return tonumber(row:sub(i,i+1),16),tonumber(row:sub(i+2,i+3),16),tonumber(row:sub(i+4,i+5),16)
    end
    local function prepareLayer(o)
        o.BackgroundTransparency=1;o.BorderSizePixel=0;o.Active=false;o.Selectable=false
        o.AnchorPoint=Vector2.new(.5,.5);o.Position=UDim2.fromScale(.5,.5)
        o.Size=UDim2.fromOffset(PHOTO_SIZE,PHOTO_SIZE);o.ZIndex=show.ZIndex+1
    end
    -- Use the official dynamic image API when the experience permits it.
    local function drawEditablePortrait()
        local image,layer
        local ok=pcall(function()
            image=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(PHOTO_SIZE,PHOTO_SIZE)})
            assert(image,"Image budget unavailable")
            local pixels=buffer.create(PHOTO_SIZE*PHOTO_SIZE*4)
            local radius=PHOTO_SIZE/2
            for y=0,PHOTO_SIZE-1 do
                for x=0,PHOTO_SIZE-1 do
                    local r,g,b=rgb(x,y)
                    local dx,dy=x+.5-radius,y+.5-radius
                    local a=math.floor(math.clamp(radius+.5-math.sqrt(dx*dx+dy*dy),0,1)*255+.5)
                    local i=(y*PHOTO_SIZE+x)*4
                    buffer.writeu8(pixels,i,r);buffer.writeu8(pixels,i+1,g)
                    buffer.writeu8(pixels,i+2,b);buffer.writeu8(pixels,i+3,a)
                end
            end
            image:WritePixelsBuffer(Vector2.new(0,0),Vector2.new(PHOTO_SIZE,PHOTO_SIZE),pixels)
            layer=Instance.new("ImageLabel");layer.Name="ChillaPortrait";prepareLayer(layer)
            layer.ScaleType=Enum.ScaleType.Fit;layer.ImageContent=Content.fromObject(image);layer.Parent=show
        end)
        if not ok then
            if layer then pcall(function() layer:Destroy() end) end
            if image then pcall(function() image:Destroy() end) end
            return false
        end
        cleanupHooks[#cleanupHooks+1]=function() pcall(function() image:Destroy() end) end
        return true
    end
    -- If dynamic images are unavailable, ordinary noninteractive GUI strips
    -- render a small local portrait instead. Nothing is uploaded or downloaded.
    local function drawGuiPortrait()
        local holder
        local ok=pcall(function()
            holder=Instance.new("Frame");holder.Name="ChillaPortraitFallback";prepareLayer(holder)
            local n=32
            local function colorAt(x,y)
                local sx=math.min(PHOTO_SIZE-1,math.floor((x+.5)*PHOTO_SIZE/n))
                local sy=math.min(PHOTO_SIZE-1,math.floor((y+.5)*PHOTO_SIZE/n))
                return Color3.fromRGB(rgb(sx,sy))
            end
            for y=0,n-1 do
                local lo,hi
                for x=0,n-1 do
                    local dx,dy=x+.5-n/2,y+.5-n/2
                    if dx*dx+dy*dy<=(n/2)^2 then lo=lo or x;hi=x end
                end
                if lo then
                    for x=lo,hi,6 do
                        local count=math.min(6,hi-x+1)
                        local strip=Instance.new("Frame");strip.BorderSizePixel=0;strip.Active=false;strip.Selectable=false
                        strip.Position=UDim2.fromOffset(math.floor(x*PHOTO_SIZE/n+.5),math.floor(y*PHOTO_SIZE/n+.5))
                        strip.Size=UDim2.fromOffset(math.floor((x+count)*PHOTO_SIZE/n+.5)-math.floor(x*PHOTO_SIZE/n+.5),math.floor((y+1)*PHOTO_SIZE/n+.5)-math.floor(y*PHOTO_SIZE/n+.5))
                        strip.ZIndex=holder.ZIndex;strip.BackgroundColor3=Color3.new(1,1,1)
                        if count==1 then strip.BackgroundColor3=colorAt(x,y) else
                            local points={}
                            for k=0,count-1 do points[k+1]=ColorSequenceKeypoint.new(k/(count-1),colorAt(x+k,y)) end
                            local gradient=Instance.new("UIGradient");gradient.Color=ColorSequence.new(points);gradient.Parent=strip
                        end
                        strip.Parent=holder
                    end
                end
            end
            holder.Parent=show
        end)
        if not ok and holder then pcall(function() holder:Destroy() end) end
        return ok
    end
    if iconId:match("^rbxassetid://%d+$") then
        local headIcon=Instance.new("ImageLabel");headIcon.BackgroundTransparency=1;headIcon.Size=UDim2.fromScale(1,1);headIcon.Image=iconId;headIcon.ScaleType=Enum.ScaleType.Fit;headIcon.Parent=mark;round(headIcon,8)
        headIcon:GetPropertyChangedSignal("IsLoaded"):Connect(function() mark.Text=headIcon.IsLoaded and "" or "C" end)
        if headIcon.IsLoaded then mark.Text="" end
    end
    ensureFloatingLogo=function()
        if attempted then return end;attempted=true
        if iconId:match("^rbxassetid://%d+$") then
            local icon=Instance.new("ImageLabel");icon.Name="ChillaAssetPortrait";prepareLayer(icon);icon.Image=iconId;icon.ScaleType=Enum.ScaleType.Crop;round(icon,PHOTO_SIZE/2);icon.Parent=show
            icon:GetPropertyChangedSignal("IsLoaded"):Connect(function() show.Text=icon.IsLoaded and "" or "C" end)
            if icon.IsLoaded then show.Text="" end
        elseif drawEditablePortrait() or drawGuiPortrait() then
            show.Text=""
        end
    end
end
local floatingDot=Instance.new("Frame");floatingDot.Size=UDim2.fromOffset(11,11);floatingDot.Position=UDim2.new(1,-12,1,-12);floatingDot.BackgroundColor3=C.muted;floatingDot.BorderSizePixel=0;floatingDot.Active=false;floatingDot.ZIndex=show.ZIndex+2;floatingDot.Parent=show;round(floatingDot,8);stroke(floatingDot,C.bg,2)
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
    ensureFloatingLogo();frame.Visible=false;show.Visible=true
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
