-- JEJE HUB | Fish It catch notification companion v1.2 Lite
-- Protocol matched to JEJE Collection v1.0.0 Pterodactyl Lite (POST /catch; GET /healthz).
-- No autofishing, game remote calls, private game hooks, or anti-cheat bypass.
-- Only use with sessions and data you are authorized to access.
-- Delta is an unofficial executor; its runtime and the actual Fish It UI have not been tested.
local CONFIG = {
    ENDPOINT = "https://jejehub.nekohost.id/catch", -- public gateway URL; no secret bundled
    TOKEN = "",              -- sender-only token, NEVER the admin token
    POPUP_PATH = "",         -- PlayerGui-relative path, e.g. ExampleGui/ExampleFrame (not a real Fish It path)
    USE_CATALOG_TIER = false,   -- candidate catalog is not authoritative; verify during calibration
    ASSUME_NORMAL = false,     -- enable only if verified that absent mutation means Normal
}
local CATALOG = {
    {name="Midnight Blue Wildes Shark",tier="SECRET"},
    {name="Strawberry Choc Megalodon",tier="SECRET"},
    {name="Ancient Lochness Monster",tier="SECRET"},
    {name="Blocky Lochness Monster",tier="SECRET"},
    {name="Tribunal Withering Core",tier=""},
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
local function parsePopup(lines, useCatalog, assumeNormal)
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
local function passFilter(d, tiers, selected)
    return tiers[d.tier]==true and (next(selected)==nil or selected[mutationKey(d.mutation)]==true)
end
local function validToken(token)
    return #token==64 and token:match("^[0-9a-f]+$")~=nil
end
local function fingerprint(d)
    return table.concat({d.fish or "",d.tier or "",d.mutation or "",d.weight or "",d.chance or "",d.location or "",tostring(d.shiny),tostring(d.big)},"|")
end
-- Public catch announcements only. No private chat, inventory, or game remote hooks.
local function chatPlain(v)
    return trim(tostring(v or ""):gsub("<[^>]*>", ""):gsub("&nbsp;", " "):gsub("%s+", " "))
end
local function parseAnnouncement(raw, normalIfAbsent)
    local text=chatPlain(raw)
    if #text>600 then return nil,"Announcement too long" end
    local scope,body=text:match("^%[([%a]+)%]%s*:?%s*(.+)$")
    if not scope or (scope:lower()~="global" and scope:lower()~="server") then return nil,"Not a catch announcement" end
    local who,item,weight,chance=body:match("^(.+)%s+[oO]btained%s+an?%s+(.+)%s+%(([%d][%d,%.]*%s*[kKmMbBtT]?%s*[kK][gG])%)%s+with%s+a%s+1%s+in%s+([%d][%d,%.]*%s*[kKmMbBtT]?)%s+chance!?$")
    if not who then return nil,"Catch format not recognized" end
    who=trim(who);item=trim(item);weight=trim(weight);chance=trim(chance)
    -- Names must be a Roblox-style username or a conservative plain display name.
    if #who>40 or not who:match("^[%w_][%w_ %-]*$") or #item>110 or #weight>32 or #chance>27 then return nil,"Invalid public catch fields" end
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
    -- Optional attributes: strip only explicit separate leading words, not parts of fish names.
    for _=1,2 do
        local first,rest=prefix:match("^(%S+)%s*(.*)$")
        if first and first:lower()=="shiny" and not shiny then shiny=true;prefix=trim(rest)
        elseif first and first:lower()=="big" and not big then big=true;prefix=trim(rest)
        else break end
    end
    local mutation
    if prefix=="" then mutation=normalIfAbsent and "Normal" or "Unknown"
    else
        for _,m in ipairs(MUTATIONS) do if mutationKey(m)==mutationKey(prefix) then mutation=m;break end end
        if not mutation then return nil,"Unrecognized mutation prefix" end
    end
    return {player=who,fish=chosen.name,tier=tier,mutation=mutation,weight=weight,chance="1 in "..chance:gsub("%s+", ""),location="N/A",shiny=shiny,big=big}
end
local function announcementText(prefix,text)
    local body=chatPlain(text)
    if body:match("^%[[%a]+%]") then return body end
    local p=chatPlain(prefix)
    if p:match("^%[[%a]+%]%s*:?$") then return p.." "..body end
    return body
end
local function publicFingerprint(d)
    return table.concat({d.player:lower(),d.fish:lower(),d.tier,mutationKey(d.mutation),d.weight:lower():gsub("%s+", ""),d.chance:lower():gsub("%s+", ""),tostring(d.shiny==true),tostring(d.big==true)},"|")
end
local function publicEventId(id)
    if type(id)=="string" and #id>0 and #id<=90 and id:match("^[%w_.:%-]+$") then return "chat:"..id end
end

-- Pure parser interface for offline tests. Not reached in Roblox.
if not game then return {parsePopup=parsePopup,validEndpoint=validEndpoint,validToken=validToken,fingerprint=fingerprint,normalizeEndpoint=normalizeEndpoint,mutationSet=mutationSet,passFilter=passFilter,parseAnnouncement=parseAnnouncement,announcementText=announcementText,publicFingerprint=publicFingerprint,publicEventId=publicEventId} end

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
local endpoint=normalizeEndpoint(CONFIG.ENDPOINT) or "";local token=CONFIG.TOKEN
local tierFilter={SECRET=true,FORGOTTEN=true};local selectedMutations={}
local calibratedPath=nil;local calibratedPolicy=nil;local lastFingerprint=nil;local absentSince=nil
local inferredTier=CONFIG.USE_CATALOG_TIER;local assumeNormal=CONFIG.ASSUME_NORMAL
local statusBox,autoButton
stop.Event:Connect(function() alive=false;auto=false;token="";if stopPublicMonitor then stopPublicMonitor() end end)
gui.Destroying:Connect(function() alive=false;auto=false;token="";if stopPublicMonitor then stopPublicMonitor() end end)

local C={bg=Color3.fromRGB(13,22,33),surface=Color3.fromRGB(25,39,54),text=Color3.fromRGB(235,243,249),muted=Color3.fromRGB(155,180,196),teal=Color3.fromRGB(103,225,211),red=Color3.fromRGB(245,130,144)}
local function round(o,r) local u=Instance.new("UICorner");u.CornerRadius=UDim.new(0,r or 8);u.Parent=o end
local frame=Instance.new("Frame");frame.Size=UDim2.new(.92,0,.82,0);frame.Position=UDim2.new(.5,0,.5,0);frame.AnchorPoint=Vector2.new(.5,.5);frame.BackgroundColor3=C.bg;frame.BorderSizePixel=0;frame.Parent=gui;round(frame,12)
local limit=Instance.new("UISizeConstraint");limit.MaxSize=Vector2.new(420,680);limit.Parent=frame
local header=Instance.new("TextLabel");header.BackgroundTransparency=1;header.Position=UDim2.fromOffset(14,0);header.Size=UDim2.new(1,-100,0,52);header.Font=Enum.Font.GothamBold;header.TextSize=18;header.TextColor3=C.teal;header.Text="JEJE HUB | LITE 1.2";header.TextXAlignment=Enum.TextXAlignment.Left;header.Parent=frame
local mini=Instance.new("TextButton");mini.Size=UDim2.fromOffset(68,32);mini.Position=UDim2.new(1,-78,0,10);mini.BackgroundColor3=C.surface;mini.TextColor3=C.text;mini.Font=Enum.Font.GothamBold;mini.TextSize=12;mini.Text="Hide";mini.Parent=frame;round(mini)
local show=Instance.new("TextButton");show.Size=UDim2.fromOffset(110,38);show.Position=UDim2.new(0,12,.5,-19);show.BackgroundColor3=C.bg;show.TextColor3=C.teal;show.Font=Enum.Font.GothamBold;show.TextSize=13;show.Text="JEJE HUB";show.Visible=false;show.Parent=gui;round(show)
mini.Activated:Connect(function() frame.Visible=false;show.Visible=true end)
show.Activated:Connect(function() show.Visible=false;frame.Visible=true end)
local scroll=Instance.new("ScrollingFrame");scroll.Position=UDim2.fromOffset(10,52);scroll.Size=UDim2.new(1,-20,1,-62);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=4;scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.CanvasSize=UDim2.new();scroll.Parent=frame
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,6);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=scroll
local order=0
local function add(o,h) order=order+1;o.LayoutOrder=order;o.Size=UDim2.new(1,-8,0,h);o.Parent=scroll;return o end
local function label(text,h,color)
    local o=Instance.new("TextLabel");o.BackgroundTransparency=1;o.Text=text;o.TextColor3=color or C.muted;o.Font=Enum.Font.Gotham;o.TextSize=13;o.TextWrapped=true;o.TextXAlignment=Enum.TextXAlignment.Left;return add(o,h or 28)
end
local function input(placeholder,value,h)
    local o=Instance.new("TextBox");o.BackgroundColor3=C.surface;o.TextColor3=C.text;o.PlaceholderColor3=C.muted;o.PlaceholderText=placeholder;o.Text=value or "";o.ClearTextOnFocus=false;o.TextSize=13;o.Font=Enum.Font.Gotham;o.TextXAlignment=Enum.TextXAlignment.Left;o.BorderSizePixel=0;round(o);local p=Instance.new("UIPadding");p.PaddingLeft=UDim.new(0,9);p.PaddingRight=UDim.new(0,9);p.Parent=o;return add(o,h or 38)
end
local function button(text,fn,color)
    local o=Instance.new("TextButton");o.BackgroundColor3=color or C.surface;o.TextColor3=C.text;o.Font=Enum.Font.GothamBold;o.TextSize=13;o.Text=text;o.TextWrapped=true;o.BorderSizePixel=0;round(o);add(o,39);o.Activated:Connect(function() if alive then fn(o) end end);return o
end
local function status(text,bad)
    if not alive then return end
    statusBox.Text=tostring(text);statusBox.TextColor3=bad and C.red or C.teal
end
local function setAuto(value)
    if stopPublicMonitor then stopPublicMonitor() end
    auto=value
    if autoButton then autoButton.Text=auto and "AUTO: ON | Stop" or "AUTO: OFF | Start" end
end
local function configured() return validEndpoint(endpoint) and validToken(token) and type(requestFn)=="function" end
local function requestSend(d,retry)
    if busy then status("Sedang mengirim...",true);return false end
    if not configured() then status("Simpan URL HTTPS + sender token dulu. HTTP request harus tersedia.",true);return false end
    if pending and not retry then status("Ada pengiriman gagal. Retry atau buang antrean dulu.",true);return false end
    if retry and not pending then status("Tidak ada antrean retry.",true);return false end
    if os.clock()-lastAttempt<8.3 then status("Cooldown 8 detik; coba kembali dengan ID yang sama.",true);return false end
    if retry then d=pending end
    if not retry and not d.isTest and not passFilter(d,tierFilter,selectedMutations) then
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
label("01 / WEBHOOK CONNECTION",26,C.teal)
local endpointBox=input("https://webhook.domainkamu.com",endpoint)
local tokenBox=input("Sender-only token (64 hex)","")
statusBox=label("Belum dikonfigurasi. Token tidak disimpan ke file.",86,C.teal)
button("Simpan URL & token (lokal dalam memori)",function()
    if busy or pending or #publicQueue>0 then status("Selesaikan / buang antrean sebelum mengganti koneksi.",true);return end
    local e=normalizeEndpoint(endpointBox.Text);local t=trim(tokenBox.Text)
    if t=="" then t=token end
    if not e or not validToken(t) then status("URL harus HTTPS /catch; token 64 hex.",true);return end
    endpoint=e;endpointBox.Text=e;token=t;tokenBox.Text="";setAuto(false);status("Konfigurasi tersimpan di memori. Cek koneksi, lalu Test DEMO.")
end)
button("Cek koneksi server (tanpa kirim WA)",function()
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
label("Gunakan server DEMO atau grup test. Data test akan ditandai TEST; server LIVE dapat mengirim pesan nyata.",58)
button("Test Notification (simulasi)",function()
    setAuto(false)
    requestSend({isTest=true,player=("[TEST] "..player.Name):sub(1,40),fish="TEST - Withering Core",tier="SECRET",mutation="Arctic Frost",weight="900K kg",chance="1 in 3M"})
end)
button("Retry pengiriman terakhir (ID tetap)",function() requestSend(nil,true) end)
button("Buang antrean gagal (jangan retry)",function()
    if busy then status("Masih mengirim.",true);return end
    pending=nil;setAuto(false);status("Pengiriman gagal dibuang. Auto OFF.")
end)

label("02 / NOTIFICATION FILTER (LOCAL)",28,C.teal)
local function tierToggle(tier)
    button(tier..": ON",function(o)
        tierFilter[tier]=not tierFilter[tier];o.Text=tier..(tierFilter[tier] and ": ON" or ": OFF")
        status("Filter panel diperbarui. Filter server tetap berlaku.")
    end)
end
tierToggle("SECRET");tierToggle("FORGOTTEN")
local mutationFilterBox=input("Mutation filter: Binary, Glitch (kosong = semua)","")
button("Simpan filter mutation",function()
    selectedMutations=mutationSet(mutationFilterBox.Text)
    status(next(selectedMutations) and "Mutation filter aktif." or "Semua mutation diizinkan.")
end)
-- Separate opt-in monitor: a single listener, no polling of chat history.
label("03 / PUBLIC CATCH MONITOR",32,C.teal)
label("Meneruskan pengumuman tangkapan publik yang diterima client ini. Aktifkan hanya di sesi yang mengizinkan. Satu monitor aktif per gateway disarankan.",66)
local publicOn=false;local chatConnection=nil;local publicButton
local publicNormal=false;local acceptedCount=0;local droppedCount=0;local publicSeen={};local lastPreview="Belum ada pengumuman baru."
local publicStatus=label("Monitor OFF | Antrean 0",70,C.teal)
local function refreshPublic()
    if not alive then return end
    publicStatus.Text=(publicOn and "Monitor ON" or "Monitor OFF").." | Antrean "..#publicQueue.." | Masuk "..acceptedCount.." | Penuh "..droppedCount.."\n"..lastPreview
    if publicButton then publicButton.Text=publicOn and "PUBLIC CATCH MONITOR: ON | Stop" or "PUBLIC CATCH MONITOR: OFF | Start" end
end
stopPublicMonitor=function()
    publicOn=false
    if chatConnection then chatConnection:Disconnect();chatConnection=nil end
    refreshPublic()
end
button("Mutation kosong = Unknown (ubah jika sudah diverifikasi)",function(o)
    stopPublicMonitor();publicNormal=not publicNormal
    o.Text=publicNormal and "Mutation kosong = Normal" or "Mutation kosong = Unknown"
    status("Aturan mutation diperbarui. Normal hanya jika aturan game sudah diverifikasi.")
end)
local sampleChat=input("Tempel pengumuman untuk uji parser (tidak dikirim)","[Global]: SamplePlayer obtained a BINARY Ghost Shark (1.14K kg) with a 1 in 500K chance!",76)
sampleChat.MultiLine=true;sampleChat.TextWrapped=true
button("Uji parser chat (tanpa kirim WA)",function()
    local d,why=parseAnnouncement(sampleChat.Text,publicNormal)
    if not d then lastPreview="Parser: "..why;refreshPublic();return end
    lastPreview=d.player.." | "..d.fish.." | "..d.tier.." | "..d.mutation.." | "..d.weight.." | "..d.chance
    refreshPublic()
end)
local function enqueuePublic(message)
    if not alive or not publicOn then return end
    -- Roblox TextSource is nil for system messages, non-nil for regular player chat.
    -- Exclude private/team channels even if they contain a system message.
    local ok,source,channel,prefix,body,id=pcall(function()
        return message.TextSource,message.TextChannel and message.TextChannel.Name or "",message.PrefixText,message.Text,message.MessageId
    end)
    if not ok or source~=nil then return end
    channel=tostring(channel):lower()
    if channel:find("whisper",1,true) or channel:find("team",1,true) or channel:find("private",1,true) then return end
    local d=parseAnnouncement(announcementText(prefix,body),publicNormal)
    if not d or not passFilter(d,tierFilter,selectedMutations) then return end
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
publicButton=button("PUBLIC CATCH MONITOR: OFF | Start",function()
    if publicOn then stopPublicMonitor();status("Monitor dihentikan; antrean dipertahankan.");return end
    if not configured() or busy or pending then status("Simpan URL/token dan selesaikan pengiriman gagal terlebih dahulu.",true);return end
    setAuto(false)
    local ok,connection=pcall(function() return game:GetService("TextChatService").MessageReceived:Connect(enqueuePublic) end)
    if not ok then status("Event chat tidak tersedia pada runtime ini. Tidak ada hook cadangan.",true);return end
    chatConnection=connection;publicOn=true;refreshPublic();status("Monitor ON. Menunggu pengumuman baru; tidak membaca riwayat chat.")
end,Color3.fromRGB(30,102,103))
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

label("05 / VISIBLE CATCH POPUP (EXPERIMENTAL)",36,C.teal)
label("Tangkap ikan manual lalu cari popup. Pilih path yang benar; bukan Inventory, Index, atau chat. Tidak membaca remote game.",58)
local pathBox=input("Path relatif PlayerGui: ScreenGui/Frame",CONFIG.POPUP_PATH)
local diagnostic=input("Hasil cari popup (path kandidat)","",90);diagnostic.MultiLine=true;diagnostic.TextWrapped=true;diagnostic.TextYAlignment=Enum.TextYAlignment.Top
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
label("v1.2 Lite | Hanya notifikasi. Tidak autofish. Tidak memanggil remote game. Deteksi popup belum diuji live; gunakan grup pengujian.",63)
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
