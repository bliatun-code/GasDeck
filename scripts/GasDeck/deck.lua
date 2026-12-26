-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 bliatun-code and Ethos Widgets contributors.
-- GasDeck: receiver power, gasoline engines and fuel telemetry for ETHOS.
-- Read-only instrumentation. This widget NEVER controls ignition or throttle.
-- SPDX-License-Identifier: MIT
-- Release form-owned upvalues without retargeting retained native setters.
local FormLifecycle = {}
function FormLifecycle.release(owner)
    if type(owner) ~= "table" then return end
    local releases = owner._deckFormReleases
    owner._deckFormReleases, owner._deckFormModel = nil, nil
    if releases then
        for index = 1, #releases do releases[index](); releases[index] = nil end
    end
end
function FormLifecycle.begin(owner, model, release)
    owner._deckFormModel, owner._deckFormReleases = model, {release}
end
function FormLifecycle.attach(owner, release)
    local releases = owner._deckFormReleases
    if releases then releases[#releases + 1] = release end
end
function FormLifecycle.modelChanged(owner, model)
    if owner._deckFormReleases and owner._deckFormModel ~= model then FormLifecycle.release(owner) end
end
function FormLifecycle.current(owner, generation, model, identity, valid)
    if not valid(owner) or not owner._deckFormReleases or owner.configGeneration ~= generation then return false end
    -- The active model cannot change inside the synchronous configure() build.
    -- Skip the native identity lookup there; later field callbacks check it fully.
    if owner._deckFormBuilding then return owner._deckFormModel == model end
    local actual = identity()
    return valid(owner) and owner._deckFormReleases ~= nil and owner.configGeneration == generation
        and owner._deckFormModel == model and actual == model
end
-- Model captured by the form under construction, else the caller's lookup.
function FormLifecycle.buildModel(owner, identity)
    if owner._deckFormBuilding and owner._deckFormReleases then return owner._deckFormModel end
    return identity()
end
-- ETHOS can keep menu and dialog functions after they close. Under the small loader
-- they become relays that let go of this file when it is released. Menu rows reuse
-- one relay per position; each dialog button gets its own and closes once released.
function FormLifecycle.relay(list, menu)
    local relay = FormLifecycle.loader and FormLifecycle.loader.relay
    if type(relay) == "function" and type(list) == "table" then
        for index, item in ipairs(list) do
            if menu then item[2] = relay(item[2], nil, index)
            else item.action = relay(item.action, true) end
        end
    end
    return list
end
function FormLifecycle.openDialog(options)
    FormLifecycle.relay(options.buttons)
    return form.openDialog(options)
end
-- A full-width text row on the same height as the native labels. A fixed height
-- cut off the lower part of letters such as g and p. Measured once per form.
local textY, textW, textH
function FormLifecycle.text(panel, message)
    local line = form.addLine("", panel)
    if not textY then
        local ok, slots = pcall(form.getFieldSlots, line, {0})
        local slot = ok and type(slots) == "table" and slots[1]
        if slot then textY, textW, textH = slot.y, slot.x + slot.w - 20, slot.h
        else textY, textW, textH = 0, 720, 30 end
    end
    return form.addStaticText(line, {x = 0, y = textY, w = textW, h = textH}, message)
end
function FormLifecycle.configure(owner, build, valid)
    if not valid(owner) then return end
    FormLifecycle.release(owner)
    local outer = owner._deckFormBuilding
    owner._deckFormBuilding, textY = true, nil
    local ok, problem = pcall(build, owner)
    owner._deckFormBuilding = outer
    if not ok then FormLifecycle.release(owner); error(problem, 0) end
end
-- SPDX-License-Identifier: MIT
-- Keep unresolved stored references distinct from an explicit user selection of None.
-- No lookup by a display label and no shared routing between widget instances.
local SourcePersistence = {}
function SourcePersistence.decode(raw, restore)
    local values, retained = {}, {}
    for key, value in pairs(raw) do
        local source = restore(value)
        values[key] = source
        if source == nil and value ~= nil and value ~= false and value ~= "" then
            retained[key] = value
        end
    end
    return values, retained
end
function SourcePersistence.value(owner, key, source, model)
    if source ~= nil and source ~= false then return source end
    if owner.sourceReadModel == model and owner.sourceFallback then
        local retained = owner.sourceFallback[key]
        if retained ~= nil then return retained end
    end
    return nil
end
function SourcePersistence.selected(owner, key)
    if owner.sourceFallback then owner.sourceFallback[key] = nil end
end
function SourcePersistence.notice(owner)
    return owner.sourceFallback and next(owner.sourceFallback) ~= nil
        and "Unavailable source selections retained. Reselect to change." or nil
end
-- SPDX-License-Identifier: MIT
-- One page for every telemetry source. Each source has one field here and none
-- elsewhere. A field always edits the widget's own link.
local SensorSetup = {}

local function readInfo(source)
    return source:name(), source:unit(), source:member(), source:options(), source:category()
end

local function sensorInfo(source)
    if type(source)~="userdata" and type(source)~="table" then return end
    local ok,name,unit,member,options,category=pcall(readInfo,source)
    if not ok or type(name)~="string" or name=="" or name=="---" or type(member)~="number"
        or category==nil or category==CATEGORY_NONE then return end
    return {source=source,name=name,unit=unit,member=member,options=options,category=category}
end

local function same(a,b)
    return a and b and a.member==b.member and a.options==b.options and a.name==b.name and a.unit==b.unit and a.category==b.category
end

-- Every telemetry sensor by member and by unit. ETHOS stops a press that runs too
-- many Lua instructions, and a model can have 100 sensors. Keep each loop short.
local function catalog()
    local ok, sources = pcall(system.getSources, CATEGORY_TELEMETRY_SENSOR)
    if not ok or type(sources)~="table" or #sources>128 then return end
    local byMember,byUnit,index,last={},{},0,#sources
    local function read()
        local list,kind=sources,CATEGORY_TELEMETRY_SENSOR
        while index<last do
            index=index+1
            local source=list[index]
            local name,unit,member=source:name(),source:unit(),source:member()
            if name~="" and name~="---" and member and source:category()==kind then
                local info={source=source,name=name,unit=unit,member=member,options=source:options(),category=kind,
                    tag=name:lower():gsub("[^%w]","")}
                byMember[member]=info
                if unit~=nil then
                    local bucket=byUnit[unit]
                    if bucket then bucket[#bucket+1]=info else byUnit[unit]={info} end
                end
            end
        end
    end
    -- An unreadable sensor ends the run. The next one goes on after it.
    for _=1,last do if pcall(read) then break end end
    return byMember,byUnit
end

local function oneOf(unit,a,b,c,d)
    return unit~=nil and (unit==a or unit==b or unit==c or unit==d)
end

local roleUnits={}
local function units(roles,...)
    local set={}
    for index=1,select("#",...) do
        local unit=select(index,...)
        if unit~=nil then set[#set+1]=unit end
    end
    for _,role in ipairs(roles) do roleUnits[role]=set end
end
units({"pack","rx1","rx2"},UNIT_VOLT,UNIT_MILLIVOLT)
units({"current","rxcurrent"},UNIT_AMPERE,UNIT_MILLIAMPERE)
units({"used","rxused"},UNIT_MILLIAMPERE_HOUR,UNIT_AMPERE_HOUR)
units({"rpm"},UNIT_RPM)
units({"rf"},UNIT_DB,UNIT_PERCENT)
units({"flow"},UNIT_MILLILITER_PER_MINUTE)
units({"temperature","escTemperature"},UNIT_CELSIUS,UNIT_FAHRENHEIT,UNIT_DEGREE_CELSIUS,UNIT_DEGREE_FAHRENHEIT)
units({"altitude"},UNIT_METER,UNIT_FOOT,UNIT_KILOMETER)
units({"vario"},UNIT_METER_PER_SECOND,UNIT_FOOT_PER_SECOND,UNIT_METER_PER_MINUTE,UNIT_FOOT_PER_MINUTE)
units({"airspeed","groundspeed"},UNIT_KILOMETER_PER_HOUR,UNIT_METER_PER_SECOND,UNIT_MILE_PER_HOUR,UNIT_KNOT)

local aliases={}
local function names(role, words)
    local set={}
    for name in words:gmatch("%S+") do set[name]=true end
    aliases[role]=set
end
names("pack","escvoltage escvolt escv packvoltage packvolt flightbatteryvoltage vfas")
names("current","esccurrent esca packcurrent flightbatterycurrent curr current")
names("used","escconsumption escconsumed escmah packconsumption consumedmah consumption capa")
names("rxcurrent","rxcurrent rxtotalcurrent")
names("rxused","rxconsumption rxconsuption rxconsumed rxtotalconsumed rxmah consumption consumedmah")
names("rx1","rxbatt rxbt rxvoltage rxbattery rxbatt1 rx1voltage rxvoltage1")
names("rx2","rxbatt2 rx2voltage rxvoltage2")
names("escTemperature","esctemp esctemperature")
names("altitude","alt altitude baroalt baroaltitude gpsalt gpsaltitude galt")
names("vario","vario vspeed verticalspeed vspd climbrate")
names("airspeed","airspeed pitot pitotairspeed aspd")
names("groundspeed","gpsspeed groundspeed gpsgroundspeed gspd")
names("genericCurrent","current curr")
names("genericUsed","consumedmah consumption capa")
names("genericRxUsed","consumedmah consumption")
names("engineTemp","enginetemperature enginetemp aestemp cht")
names("flow","aesflow fuelflow flow")
names("percent","batterypercent batteryremaining soc")

local function match(sensor, role)
    local u,n=sensor.unit,sensor.tag
    if role=="rf" then
        return (u==UNIT_DB and n:match("^rssi[%dgmhz]*$"))
            or (u==UNIT_PERCENT and n:match("^vfr[%dgmhz]*$"))
    elseif role=="rpm" or role=="temperature" then
        return true
    end
    return aliases[role][n]
end

-- The unit gives the measurement type, but several roles share the same
-- unit. Offer unit-only matches as manual choices when no role name matches.
local function sameMeasurement(sensor,role)
    local u,n=sensor.unit,sensor.tag
    if role=="flow" then
        return u==UNIT_MILLILITER_PER_MINUTE and not n:find("max",1,true)
            and not n:find("avg",1,true) and not n:find("average",1,true) and not n:find("minflow",1,true)
    elseif role=="pack" or role=="rx1" or role=="rx2" then
        if not oneOf(u,UNIT_VOLT,UNIT_MILLIVOLT) then return false end
        if n:match("cell%d*$") or n:match("^cell%d*voltage$") or n:match("^tx") then return false end
        if role=="pack" then return not n:match("^rx") end
        return not match(sensor,"pack") and not match(sensor,role=="rx1" and "rx2" or "rx1")
    elseif role=="current" or role=="rxcurrent" then
        if not oneOf(u,UNIT_AMPERE,UNIT_MILLIAMPERE) then return false end
        if role=="current" then return not n:match("^rx") end
        return not n:match("^esc") and not n:match("^pack")
    elseif role=="used" or role=="rxused" then
        if not oneOf(u,UNIT_MILLIAMPERE_HOUR,UNIT_AMPERE_HOUR) then return false end
        if role=="used" then return not n:match("^rx") end
        return not n:match("^esc") and not n:match("^pack")
    elseif role=="altitude" then
        return oneOf(u,UNIT_METER,UNIT_FOOT,UNIT_KILOMETER) and not n:find("dist",1,true)
    elseif role=="vario" then
        return oneOf(u,UNIT_METER_PER_SECOND,UNIT_FOOT_PER_SECOND,UNIT_METER_PER_MINUTE,UNIT_FOOT_PER_MINUTE)
            and not match(sensor,"airspeed") and not match(sensor,"groundspeed")
    elseif role=="airspeed" or role=="groundspeed" then
        return oneOf(u,UNIT_KILOMETER_PER_HOUR,UNIT_METER_PER_SECOND,UNIT_MILE_PER_HOUR,UNIT_KNOT)
            and not match(sensor,"vario") and not match(sensor,role=="airspeed" and "groundspeed" or "airspeed")
    end
    return false
end

local function manualOnly(row, sensor)
    local n=sensor.tag
    return (row.role=="current" and aliases.genericCurrent[n])
        or (row.role=="used" and aliases.genericUsed[n])
        or (row.role=="rxused" and aliases.genericRxUsed[n])
        or (row.role=="temperature" and not aliases.engineTemp[n])
end

local function readStringUnit(source) return source:stringUnit() end
local function readState(source) return source:state() end
local function readAge(source) return source:age() end
local function readUnit(source) return source:unit(),source:category() end
local function readKind(source) return source:category(),source:options() end
local function choice(value)
    if value==nil or value==false or value=="" then return false end
    local ok,category=pcall(readKind,value)
    return not (ok and CATEGORY_NONE~=nil and category==CATEGORY_NONE) and value
end

-- The same unit rules as the instruments use. GasDeck accepts explicit flow and
-- volume overrides; VoltDeck and GasDeck also read sources without a unit.
local function fits(cfg,role,source,unit,smart)
    if role=="remaining" then role=cfg.fuelMethod==4 and "percent" or "volume" end
    if cfg.fuelMethod and (role=="volume" or role=="flow" or role=="temperature") then
        local ok,label=pcall(readStringUnit,source)
        label=ok and type(label)=="string" and label:lower():gsub("%s","") or ""
        if role=="volume" then return cfg.volumeUnit~=1 or label=="l" or label=="ml" or label=="litre"
        elseif role=="flow" then return cfg.flowUnit~=1 or label=="ml/min" or label=="ml/m" or label=="ml/minute"
            or label=="l/m" or label=="l/min" or label=="ml/s" end
        label=label:gsub("[^a-z]","")
        return label=="c" or label=="f" or label=="celsius" or label=="fahrenheit"
    end
    if unit==UNIT_NONE and not smart and not cfg.modelType and role~="rf" then
        if role~="percent" then return true end
        local ok,label=pcall(readStringUnit,source)
        return ok and type(label)=="string" and label:gsub("%s","")=="%"
    end
    local allowed=roleUnits[role]
    if not allowed or #allowed==0 then return true end
    for _,value in ipairs(allowed) do if unit==value then return true end end
    return false
end

-- A check of the links in use when Configure opens and after each choice. It
-- never searches the sensor list. need(key): true is required, false is unused.
local function diagnosis(owner,rows,sourceFor,options)
    local cfg=owner.cfg or owner
    local count,first=0,nil
    local function problem(label,reason)
        count=count+1
        if not first then first=label.." - "..reason end
    end
    local function inspect(row,need)
        local key,label,role=row.key,row.label,row.role
        local s=sourceFor(key)
        if not s then
            if need then problem(label,"missing") end
            return
        end
        local info=sensorInfo(s)
        if not info then problem(label,"unavailable");return end
        local smart=cfg.batteryMethod==4 and (role=="pack" or role=="used" or role=="current")
            or cfg.fuelMethod and key:match("^rx[12]") and cfg[key:sub(1,3).."Method"]==4
        if info.category~=CATEGORY_TELEMETRY_SENSOR then
            if smart then problem(label,"telemetry required") end
            return
        end
        if role~="custom" and not fits(cfg,role,s,info.unit,smart) then problem(label,"wrong unit");return end
        local ok,on=pcall(readState,s)
        if not ok or on==false then problem(label,"offline");return end
        local valid,age=pcall(readAge,s)
        if smart and (not valid or type(age)~="number" or age~=age) or
            valid and type(age)=="number" and (age<0 or age>(cfg.freshSeconds or 3)*1000) then problem(label,"stale") end
    end
    for _,row in ipairs(rows) do
        if not row.active or options.active(row.key) then
            local need=options.need(row.key)
            if need~=false then inspect(row,need) end
        end
    end
    return first and ("Check "..count.." | "..first) or "No missing sensors."
end
units({"percent"},UNIT_PERCENT)
units({"cell"},UNIT_VOLT,UNIT_MILLIVOLT)
local DEFAULT_HINT="Suggest fills empty fields. Your own choices save at once."
local function amount(n,word) return n.." "..word..(n==1 and "" or "s") end

-- Returns two functions. The first adds one source field: key, label, role and
-- flags. The second completes the page. Role "custom" takes any source. Flags:
--   "active" the field follows options.active(key)
--   "own"    the pilot chooses it, it is never suggested
--   "copy"   it may show a sensor that another field also uses
-- options: bind(field,active), active(key), need(key), choose(role), advanced,
-- hint (no mAh sensor found), review(found) and methods(sources,changes).
-- ETHOS before 26.2 has no sensor list. There, and with All source types, each
-- field is the ordinary source field and nothing else on this page is built.
function SensorSetup.open(owner,panel,current,sourceFor,apply,options)
    local discover=CATEGORY_TELEMETRY_SENSOR~=nil and type(system.getSources)=="function" and type(form.addSensorField)=="function"
    local suggest=discover and not (options.advanced and owner.anySource)
    local cfg=owner.cfg or owner
    local rows,fields,filters=suggest and {},suggest and {},suggest and {}
    local picks,review
    local function filter(role)
        local accept=filters[role]
        if not accept then
            accept=function(source)
                local ready,unit,category=pcall(readUnit,source)
                -- Not a sensor: let the empty choice of the list through.
                return not ready or category~=CATEGORY_TELEMETRY_SENSOR or fits(cfg,role,source,unit)
            end
            filters[role]=accept
        end
        return accept
    end
    local function add(key,label,role,flags)
        local active=flags~=nil and flags:find("active",1,true)~=nil
        local function get()
            if not current() then return nil end
            local pick=picks and picks[key]
            if pick then return pick.source end
            local source=sourceFor(key)
            -- A retained stored name is text. Native fields accept only a source.
            return type(source)~="string" and source or nil
        end
        local function set(value)
            if not current() or active and not options.active(key) then return end
            local source=choice(value)
            if not current() then return end
            SourcePersistence.selected(owner,key)
            if picks then picks[key]=nil end
            apply({[key]=source},{})
            if review and current() then review() end
        end
        local line=form.addLine(label,panel)
        local field
        if suggest then
            if role~="custom" then
                local info=sensorInfo(sourceFor(key))
                -- Keep other source types and derived options such as Max editable.
                if not info or info.category==CATEGORY_TELEMETRY_SENSOR and (info.options or 0)==0 then
                    field=form.addSensorField(line,nil,get,set,filter(role))
                end
            end
            rows[#rows+1]={key=key,label=label,role=role,active=active,
                own=flags~=nil and flags:find("own",1,true)~=nil,copy=flags~=nil and flags:find("copy",1,true)~=nil}
        end
        field=field or form.addSourceField(line,nil,get,set)
        if active then options.bind(field,function() return options.active(key) end) end
        if fields then fields[#fields+1]=field end
    end
    local function types()
        if discover and options.advanced then
            form.addBooleanField(form.addLine("All source types",panel),nil,
                function() return current() and owner.anySource==true or false end,
                function(value) if current() then owner.anySource=value==true end end)
            FormLifecycle.text(panel,"All source types applies when Configure reopens.")
        end
    end
    FormLifecycle.attach(owner,function()
        picks,review,rows,fields,filters,options,owner,cfg=nil,nil,nil,nil,nil,nil,nil,nil
    end)
    if not suggest then return add,types end

    -- Suggestions. The draft lives only as long as this form, is shown in the
    -- same fields, and is stored only after the dialog has confirmed it.
    local states,known,remap,pending,open,status,hint,feedback
    local function on(row) return not row.active or options.active(row.key) end
    local function sourceState(source,byMember)
        if not source then return end
        local info=sensorInfo(source)
        if not info then return "Unavailable",nil end
        if info.category~=CATEGORY_TELEMETRY_SENSOR then return info.name,info end
        local sensor=byMember and byMember[info.member]
        -- Existing derived telemetry options are valid even when the catalog
        -- only lists their base sensor. Never use telemetry freshness here.
        if not byMember or (sensor and sensor.name==info.name) then return info.name,info end
        return "Unavailable",nil
    end
    -- Keep the current links until the entire plan has been checked. During a
    -- remap, two mapped sensors may have swapped slots after ETHOS discovery.
    local function stateFor(byMember,editing,release)
        local snapshot,used={},{}
        for i,row in ipairs(rows) do
            local source=sourceFor(row.key)
            local label,info=sourceState(source,byMember)
            local occupied=info or (byMember and sensorInfo(source))
            local member=occupied and occupied.category==CATEGORY_TELEMETRY_SENSOR and occupied.member
            local telemetry=info and info.category==CATEGORY_TELEMETRY_SENSOR
            local editable=editing and row.role~="custom" and not row.own and (not info or telemetry) and on(row)
            snapshot[i]={source=source,label=label,replaceable=source~=nil and info==nil,info=info,editable=editable,member=member}
            if member and not row.copy and not editable and (telemetry or editing or release) and not (release and release[i]) then
                used[member]=true
            end
        end
        return snapshot,used
    end
    local function put(line,message)
        if line and type(line.value)=="function" then line:value(message) end
    end
    local function show(message,detail)
        if not current() then return end
        put(status,message)
        put(hint,detail or DEFAULT_HINT)
        put(feedback,message)
    end
    local function refresh()
        if not current() then return end
        for i,row in ipairs(rows) do
            local enabled=on(row)
            -- A sensor field shows a value set by a script at its next repaint.
            -- Turning it off and on asks for one now.
            fields[i]:enable(not enabled);fields[i]:enable(enabled)
        end
    end
    local function clear(message)
        picks,pending,remap=nil,nil,nil
        refresh()
        show(message)
    end
    local function suggested(count)
        return amount(count,remap and "change" or "sensor").." suggested. Not saved until Apply."
    end
    -- Fields with several possible sensors, until each has got one.
    local function leftOpen()
        local labels={}
        for _,i in ipairs(open) do
            if not states[i].source or states[i].replaceable then labels[#labels+1]=rows[i].label end
        end
        if #labels>0 then
            return "Choose yourself: "..table.concat(labels,", ",1,math.min(3,#labels))..(#labels>3 and " +"..(#labels-3) or "")
        end
    end
    review=function()
        pending=nil
        local left=0
        if picks then
            states=stateFor(known,remap)
            for _ in pairs(picks) do left=left+1 end
        end
        show(left>0 and suggested(left) or diagnosis(owner,rows,sourceFor,options),picks and leftOpen())
    end
    -- The first free sensor for a role, and true when it is the only one with a
    -- fitting name. Several names, or only the unit, leave the choice to the pilot.
    local function candidate(role,byUnit,used)
        local fitting,allowed,first=aliases[role],roleUnits[role] or {},nil
        for _,unit in ipairs(allowed) do
            for _,sensor in ipairs(byUnit[unit] or {}) do
                if (fitting and fitting[sensor.tag] or not fitting and match(sensor,role)) and not used[sensor.member] then
                    if first then return first,false end
                    first=sensor
                end
            end
        end
        if first then return first,true end
        for _,unit in ipairs(allowed) do
            for _,sensor in ipairs(byUnit[unit] or {}) do
                if not used[sensor.member] and sameMeasurement(sensor,role) then return sensor,false end
            end
        end
    end
    local function scan(editing)
        if not current() then return end
        local byMember,byUnit=catalog()
        if not current() then return end
        if not byMember then clear("Sensor list unavailable. Choose in the fields.");return end
        local used
        picks,pending,remap,known,open={},nil,editing,byMember,{}
        states,used=stateFor(byMember,editing)
        local ready,found,missing,matches=0,{},false,{}
        for i,row in ipairs(rows) do
            local state,role=states[i],row.role
            if state.source and not state.replaceable then found[role]=true end
            if role~="custom" and not row.own and (state.editable or not state.source or state.replaceable) and on(row) then
                local result=matches[role]
                if not result then
                    result={candidate(role,byUnit,used)}
                    matches[role]=result
                end
                local first,certain=result[1],result[2]
                if first then found[role]=true end
                local keep=state.replaceable and not remap
                if remap and state.info then
                    -- Keep offline sensors and derived options, unless the unit cannot be used.
                    local online,on=pcall(readState,state.source)
                    keep=(state.info.options or 0)~=0 or same(state.info,first)
                        or (not online or on~=true) and fits(cfg,role,state.source,state.info.unit)
                end
                if certain and not keep and not manualOnly(row,first) and not (options.choose and options.choose(role)) then
                    picks[row.key]=first
                    ready=ready+1
                elseif first and (not state.source or state.replaceable) then open[#open+1]=i
                elseif not first and not state.source and (role=="used" or role=="rxused") then missing=true end
            end
        end
        -- Drop suggestions that reuse kept links, including chains. Leave swaps intact.
        local changed
        repeat
            changed=false
            for i,state in ipairs(states) do
                if not picks[rows[i].key] and state.member and not rows[i].copy then used[state.member]=true end
            end
            for key,sensor in pairs(picks) do
                if used[sensor.member] then
                    picks[key]=nil
                    ready=ready-1
                    changed=true
                end
            end
        until not changed
        refresh()
        local detail
        if missing and (found.pack or found.rx1 or found.rx2) and (found.current or found.rxcurrent) then detail=options.hint
        else detail=leftOpen() end
        show(ready>0 and suggested(ready)
            or #open>0 and "No certain match."
            or remap and "No changes suggested." or "No new matches. Try Remap.",
            detail or options.review and options.review(found))
    end
    local function methodPlan(changes,snapshot)
        if not options.methods or remap then return {},nil end
        local sources={}
        for i,row in ipairs(rows) do
            if not snapshot[i].replaceable then sources[row.key]=snapshot[i].source end
        end
        for key,source in pairs(changes) do sources[key]=source end
        return options.methods(sources,changes)
    end
    local function confirm()
        if not current() then return end
        if not picks then show("Press Suggest or Remap first.");return end
        local proposed,release,chosen,seen,count,replaced={},{},{},{},0,0
        for i,row in ipairs(rows) do
            local sensor=picks[row.key]
            if sensor then
                if seen[sensor.member] then show("Two fields have the same sensor. Choose in the fields.");return end
                seen[sensor.member],release[i],chosen[i]=true,true,sensor
                proposed[row.key]=sensor.source
                count=count+1
                if states[i].source then replaced=replaced+1 end
            end
        end
        for i,state in ipairs(states) do
            if not release[i] and state.member and not rows[i].copy and seen[state.member] then
                show("Already linked to "..rows[i].label..". Choose in the fields.")
                return
            end
        end
        local updates,methodMessage=methodPlan(proposed,states)
        local originals,methodCount={},0
        for key in pairs(updates) do originals[key]=owner[key];methodCount=methodCount+1 end
        if count==0 and methodCount==0 then show("No suggestions to save.");return end
        local message=remap and string.format("Add %d, replace %d. Only this widget's sensor links will change.",count-replaced,replaced)
            or (count>0 and "Save "..amount(count,"suggested sensor")..". " or "")..(methodMessage or "Other fields stay as they are.")
        local before,token=states,{}
        pending=token
        FormLifecycle.openDialog({title=remap and "Remap sensors?" or "Use sensor suggestions?",message=message,
            buttons={{label="Cancel",action=function() if pending==token then pending=nil end;return true end},
                {label=remap and "Apply changes" or "Use suggestions",action=function()
                    if not current() or pending~=token then return true end
                    pending=nil
                    local byMember=catalog()
                    if not current() then return true end
                    if not byMember then clear("Sensor list unavailable. No changes.");return true end
                    if remap then
                        for id,now in pairs(byMember) do
                            local info=known[id]
                            if not info or now.name~=info.name or now.unit~=info.unit or now.options~=info.options then
                                clear("Sensor list changed. Remap again.");return true
                            end
                        end
                        for id in pairs(known) do
                            if not byMember[id] then clear("Sensor list changed. Remap again.");return true end
                        end
                    end
                    local latest,used=stateFor(byMember,false,remap and release)
                    if not current() then return true end
                    local changes,valid={},true
                    for i,sensor in pairs(chosen) do
                        local state,row,now=latest[i],rows[i],byMember[sensor.member]
                        if state.source==before[i].source and (not state.source or state.replaceable or before[i].editable)
                            and on(row) and not used[sensor.member] and same(now,sensor) then
                            changes[row.key]=now.source
                        else valid=false end
                    end
                    local nextUpdates,nextMessage=methodPlan(changes,latest)
                    if nextMessage~=methodMessage then valid=false end
                    for key,value in pairs(updates) do
                        if owner[key]~=originals[key] or nextUpdates[key]~=value then valid=false end
                    end
                    for key in pairs(nextUpdates) do if updates[key]==nil then valid=false end end
                    -- Existing sources used by a method proposal must also stay
                    -- identified and unchanged while the confirmation is open.
                    if methodCount>0 or remap then
                        for i,state in ipairs(before) do
                            if state.source~=latest[i].source or state.label~=latest[i].label or state.member~=latest[i].member
                                or state.replaceable~=latest[i].replaceable
                                or state.info and not same(state.info,latest[i].info) then valid=false end
                        end
                    end
                    if not current() then return true end
                    if valid then
                        for key in pairs(changes) do SourcePersistence.selected(owner,key) end
                        local done=remap and "Sensor links updated." or "Suggestions saved."
                        apply(changes,updates)
                        if current() then clear(done) end
                    else clear("No changes. Find sensors again.") end
                    return true
                end}}})
    end
    local function pair(label,first,press,second,other)
        local line=form.addLine(label,panel)
        local ready,slots=pcall(form.getFieldSlots,line,{0,0})
        ready=ready and type(slots)=="table"
        form.addButton(line,ready and slots[1] or nil,{text=first,press=press})
        -- Without slots a second button would cover the first one.
        if not ready then line=form.addLine("",panel) end
        form.addButton(line,ready and slots[2] or nil,{text=second,press=other})
    end
    pair("Find sensors","Suggest",function() scan(false) end,"Remap",function() scan(true) end)
    status=FormLifecycle.text(panel,"")
    hint=FormLifecycle.text(panel,DEFAULT_HINT)
    FormLifecycle.attach(owner,function()
        states,known,remap,pending,open,status,hint,feedback=nil,nil,nil,nil,nil,nil,nil,nil
    end)
    return add,function()
        put(status,diagnosis(owner,rows,sourceFor,options))
        feedback=FormLifecycle.text(panel,"No suggestions yet.")
        pair("Suggestions","Apply...",confirm,"Clear",function() if current() then clear("Suggestions cleared.") end end)
        types()
    end
end
local RenderLCD = lcd
local VERSION = "2026.12-v3"
local MAX_IMAGE_PIXELS, BITMAP_RESERVE = 160000, 65536
local FLIGHT_SESSION
local HISTORY_POINTS, GRAPH_BINS = 180, 48
local GRAPH_SOURCE_STEPS, GRAPH_BIN_STEPS = 24, 16
local BITMAP_CACHE = setmetatable({}, {__mode = "v"})
-- Ethos 1.6 uses STD names for the medium fonts.
local VALUE_FONTS = {FONT_XXL, FONT_XL, FONT_L_BOLD, FONT_L, FONT_M_BOLD or FONT_STD_BOLD, FONT_M or FONT_STD, FONT_S, FONT_XS}
local SMALL_FONTS = {FONT_S, FONT_XS}
local SURFACE_WIDTH,SURFACE_HEIGHT=800,480
local COLORS = {
    black=lcd.RGB(0,0,0), white=lcd.RGB(244,247,251), muted=lcd.RGB(145,160,175),
    accent=lcd.RGB(247,188,82), green=lcd.RGB(53,220,139), yellow=lcd.RGB(255,211,63),
    orange=lcd.RGB(255,151,48), red=lcd.RGB(255,73,91), border=lcd.RGB(106,122,139),
    track=lcd.RGB(112,127,144,0.14),
    ignitionOn=lcd.RGB(24,96,64), ignitionOff=lcd.RGB(104,30,42),
    ignitionUnknown=lcd.RGB(41,50,60),
}
local TYPES = {{name="LiPo",full=4.20,empty=3.30},{name="LiFe",full=3.65,empty=2.80}}
local SETTING_DEFS = {
    {"engineBrand",""},
    {"engineCC",60,0,1000},
    {"engineCount",1,1,4},
    {"backgroundMode",1,1,3},
    {"backgroundColor",COLORS.black},
    {"accentColor",COLORS.accent},
    {"imageMode",1,1,3},
    {"imageName",""},
    {"fontPath",""},
    {"preview",false},
    {"rpmCount",1,0,4},
    {"tempCount",2,0,4},
    {"meterStyle",2,1,2},
    {"rpmMaximum",10000,1000,100000},
    {"redZone",85,10,100},
    {"tempWarning",140,30,300},
    {"tempCritical",160,31,350},
    {"tempUnit",1,1,2},
    {"fuelMethod",2,1,4},
    {"tankCapacity",500,10,20000},
    {"fuelLoaded",500,10,20000},
    {"fuelBaselineCenti",0,-1,100000000}, -- -1: confirmed refill, waiting for the counter
    {"flowUnit",1,1,4},
    {"volumeUnit",1,1,3},
    {"flowCorrection",100,10,300},
    {"fuelWarning",20,1,50},
    {"fuelAlarm",true},
    {"fuelSound",""},
    {"rxAlarm",true},
    {"rxSound",""},
    {"alarmEstimate",true},
    {"audioFolder","/audio"},
    {"alertInterval",15,1,600},
    {"rfCount",2,1,3},
    {"signalMinimum",0,-150,199},
    {"signalMaximum",100,-149,200},
    {"logEnabled",false},
    {"flightMinimum",60,60,3600},
    {"throttleThreshold",50,10,100},
    {"highThrottleSeconds",5,1,120},
    {"endDelay",10,3,120},
    {"throttleMinimum",-1024,-2048,2047},
    {"throttleMaximum",1024,-2047,2048},
    {"autoLogEnabled",false},
    {"autoLogDelay",5,0,120},
    {"timerMode",1,1,2},
    {"ignitionThreshold",0,-2048,2048},
    {"rx1Chemistry",1,1,2},
    {"rx1Cells",2,1,8},
    {"rx1Capacity",2500,100,20000},
    {"rx1Method",1,1,3},
    {"rx2Chemistry",1,1,2},
    {"rx2Cells",2,1,8},
    {"rx2Capacity",2500,100,20000},
    {"rx2Method",1,1,3},
    {"rf1Profile",1,1,3},
    {"rfWarnDB",35,-149,200},
    {"rfCriticalDB",32,-150,199},
    {"rfWarnPercent",95,1,100},
    {"rfCriticalPercent",50,0,99},
    {"rf2Profile",1,1,3},
    {"rf2WarnDB",35,-149,200},
    {"rf2CriticalDB",32,-150,199},
    {"rf2WarnPercent",95,1,100},
    {"rf2CriticalPercent",50,0,99},
    {"rf3Profile",1,1,3},
    {"rf3WarnDB",35,-149,200},
    {"rf3CriticalDB",32,-150,199},
    {"rf3WarnPercent",95,1,100},
    {"rf3CriticalPercent",50,0,99},
}
-- GD2 is a strict positional scalar contract. Preserve its exact definitions;
-- a new GD3 record adds presentation only and defaults every older model to Deck.
local GD2_SETTING_DEFS = {}
for index, definition in ipairs(SETTING_DEFS) do GD2_SETTING_DEFS[index] = definition end
SETTING_DEFS[#SETTING_DEFS + 1] = {"displayStyle",1,1,2}
-- Channel 1 retains the GD3 keys. GD4 appends the other pairs. Keep writing
-- GD3 when the channels agree, including a model that has only been opened.
local GD3_SETTING_DEFS = {}
for i,d in ipairs(SETTING_DEFS) do GD3_SETTING_DEFS[i]=d end
local TEMP_LIMITS={{"tempWarning","tempCritical"}}
for i=2,4 do
    local warn,crit="temp"..i.."Warning","temp"..i.."Critical"
    TEMP_LIMITS[i]={warn,crit}
    SETTING_DEFS[#SETTING_DEFS+1]={warn,140,30,300}
    SETTING_DEFS[#SETTING_DEFS+1]={crit,160,31,350}
end
-- GD5 retains the scalar order. Zero explicitly marks unchosen RX pack
-- fields and method 4 opts in to Smart Fuel. GD2/3 defaults stay frozen.
for i,d in ipairs(SETTING_DEFS) do
    local suffix=d[1]:match("^rx[12](.+)$")
    -- Voltage estimate only seeds a new setup. All scalar formats store
    -- both methods explicitly, including incomplete battery setups.
    if suffix=="Method" then SETTING_DEFS[i]={d[1],3,1,4}
    elseif suffix=="Chemistry" or suffix=="Cells" or suffix=="Capacity" then
        SETTING_DEFS[i]={d[1],0,0,d[4]}
    end
end
local function rxConfigured(w,prefix)
    return w[prefix.."Chemistry"]>0 and w[prefix.."Cells"]>0 and w[prefix.."Capacity"]>=100
end
local function needsGD5(w)
    return w.rx1Method==4 or w.rx2Method==4 or not rxConfigured(w,"rx1") or not rxConfigured(w,"rx2")
end
-- GD6 appends one shared Smart Fuel start pair. Keeping the default values
-- leaves the model in the same GD3/4/5 layout as R3.
local GD5_SETTING_DEFS = {}
for i,d in ipairs(SETTING_DEFS) do GD5_SETTING_DEFS[i]=d end
local SMART_WARN,SMART_CRITICAL=70,50
SETTING_DEFS[#SETTING_DEFS+1]={"smartWarn",SMART_WARN,2,100}
SETTING_DEFS[#SETTING_DEFS+1]={"smartCritical",SMART_CRITICAL,1,99}
local function customSmartLimits(w)
    return w.smartWarn~=SMART_WARN or w.smartCritical~=SMART_CRITICAL
end
-- GD2-GD6 have no hold value. GD7 explicitly stores all values except
-- R7's former default. R7 treats GD7 with 5 s as corrupt and can silently
-- recover an older setup, so use GD8 for an explicit 5 s.
local GD6_SETTING_DEFS = {}
for i,d in ipairs(SETTING_DEFS) do GD6_SETTING_DEFS[i]=d end
local FLOW_HOLD={"flowHoldSeconds",10,0,15}
SETTING_DEFS[#SETTING_DEFS+1]=FLOW_HOLD
-- GD9 adds the RX reserve and the temperature alarm. It is written only when one of
-- them, or the alert on estimates, differs from its default. Other setups stay
-- readable in 2026.12-v2. GD9 stores every value, also a flow hold of 5 s.
local GD8_SETTING_DEFS = {}
for i,d in ipairs(SETTING_DEFS) do GD8_SETTING_DEFS[i]=d end
local RX_RESERVE={"rxReserve",30,1,90}
SETTING_DEFS[#SETTING_DEFS+1]=RX_RESERVE
SETTING_DEFS[#SETTING_DEFS+1]={"tempAlarm",true}
SETTING_DEFS[#SETTING_DEFS+1]={"tempSound",""}
local function customAlarms(w)
    return not w.alarmEstimate or not w.tempAlarm or w.tempSound~="" or w.rxReserve~=RX_RESERVE[2]
end
local SCHEMA_DEFS={GD2=GD2_SETTING_DEFS,GD3=GD3_SETTING_DEFS,GD4=GD5_SETTING_DEFS,
    GD5=GD5_SETTING_DEFS,GD6=GD6_SETTING_DEFS,GD7=GD8_SETTING_DEFS,GD8=GD8_SETTING_DEFS,GD9=SETTING_DEFS}
local function tempLimits(w,index)
    local keys=TEMP_LIMITS[index]
    return w[keys[1]],w[keys[2]]
end
local function tempTone(w,index,value)
    if not value then return end
    local warn,crit=tempLimits(w,index)
    if value>=crit then return COLORS.red end
    if value>=warn then return COLORS.yellow end
end
local SETTING_MAP = {}
for _, definition in ipairs(SETTING_DEFS) do SETTING_MAP[definition[1]] = definition end
local SETTINGS = {}
for _,definition in ipairs(SETTING_DEFS) do SETTINGS[#SETTINGS+1]=definition[1] end
local SOURCE_KEYS = {"rx1Source","rx2Source","currentSource","consumptionSource","rx1CurrentSource","rx2CurrentSource","rx1UsedSource","rx2UsedSource","rx1PercentSource","rx2PercentSource","flowSource","fuelUsedSource","fuelRemainingSource","rssi1Source","rssi2Source","rssi3Source","graph1Source","graph2Source","graph3Source","rpm1Source","rpm2Source","rpm3Source","rpm4Source","temp1Source","temp2Source","temp3Source","temp4Source","ignitionSource","armSource","throttleSource","airborneSource","powerSource","timerSource","txSource"}
-- The source layout is fixed. armSource is a reserved, unused slot.
local CONFIG_LIMIT, CONFIG_STATE = 8192, nil
-- SPDX-License-Identifier: MIT
-- Shared build-time code. Bundled into each widget; no runtime dependency.
local DeckCore = (function()
    local function clamp(value, minimum, maximum)
        return math.max(minimum, math.min(maximum, value))
    end
    local function round(value) return math.floor(value + 0.5) end
    local function finite(value)
        return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
    end
    -- Fixed readers for protected native calls. Polling runs about four times per
    -- second, also behind other widgets, so it must not create a closure per source.
    local function readCategory(source) return source:category() end
    local function readSample(source) return source:state(), source:value(), source:unit() end
    local function readStringUnit(source) return source:stringUnit() end
    local function readDetails(source) return source:name(), source:stringUnit(), source:decimals(), source:unit() end
    local function readUnit(source) return source:unit() end
    local function readValue(source) return source:value() end
    local function readStateValue(source) return source:state(), source:value() end
    local function selectedSource(source)
        if source == nil or source == false or source == "" then return nil end
        local ok, category = pcall(readCategory, source)
        if ok and CATEGORY_NONE ~= nil and category == CATEGORY_NONE then return nil, category end
        return source, ok and category or nil
    end
    local function getSource(parameters)
        local ok, source = pcall(system.getSource, parameters)
        if ok then return selectedSource(source) end
    end
    local function restoreSource(value)
        if type(value) == "string" and value ~= "" then return getSource(value)
        elseif type(value) == "number" then return getSource({category = CATEGORY_TELEMETRY_SENSOR, appId = value})
        elseif type(value) == "userdata" or type(value) == "table" then return selectedSource(value) end
    end
    local function validWidget(widget)
        return type(widget) == "table" and not widget.destroyed and type(widget.data) == "table"
            and type(widget.scratch) == "table" and finite(widget.nextPoll)
    end
    local function sample(source, quantity)
        source = selectedSource(source)
        if not source then return nil end
        local ok, active, value, unit = pcall(readSample, source)
        if not ok or not finite(value) then return nil end
        if active == false then
            local categoryOK, category = pcall(readCategory, source)
            if not categoryOK then return nil end
            if not (quantity == "timer" and category == CATEGORY_TIMER)
                and not (quantity == "control" and category ~= CATEGORY_TELEMETRY_SENSOR) then return nil end
        end
        if quantity == "signal" and unit ~= UNIT_DB and unit ~= UNIT_PERCENT then return nil end
        if quantity == "rpm" and unit ~= UNIT_RPM and unit ~= UNIT_NONE then return nil end
        if quantity == "voltage" and unit ~= UNIT_VOLT and unit ~= UNIT_MILLIVOLT and unit ~= UNIT_NONE then return nil end
        if quantity == "current" and unit ~= UNIT_AMPERE and unit ~= UNIT_MILLIAMPERE and unit ~= UNIT_NONE then return nil end
        if quantity == "capacity" and unit ~= UNIT_MILLIAMPERE_HOUR and unit ~= UNIT_AMPERE_HOUR and unit ~= UNIT_NONE then return nil end
        if quantity == "percent" then
            -- Accept explicitly labelled raw percent sources, never arbitrary voltage/current.
            if unit ~= UNIT_PERCENT then
                local labelOK, label = pcall(readStringUnit, source)
                if unit ~= UNIT_NONE or not labelOK or type(label) ~= "string" or label:gsub("%s", "") ~= "%" then return nil end
            end
            if value < 0 or value > 100 then return nil end
        end
        if quantity == "voltage" and unit == UNIT_MILLIVOLT then value = value / 1000
        elseif quantity == "current" and unit == UNIT_MILLIAMPERE then value = value / 1000
        elseif quantity == "capacity" and unit == UNIT_AMPERE_HOUR then value = value * 1000 end
        return value
    end
    local function details(source, name, label)
        source = selectedSource(source)
        local result = {name = name, label = label, decimals = 0, unit = nil}
        if source then
            local ok, n, l, d, u = pcall(readDetails, source)
            if ok then
                if type(n) == "string" and n ~= "" then result.name = n end
                if type(l) == "string" then result.label = l end
                if finite(d) then result.decimals = clamp(d, 0, 3) end
                result.unit = u
            end
        end
        return result
    end
    local function sourceDetails(source, name, label)
        local value = details(source, name, label)
        return value.name, value.label, value.decimals
    end
    local function rfDetails(source, name)
        source = selectedSource(source)
        if not source then return name, "dB" end
        local value = details(source, name, "")
        return value.name, value.unit == UNIT_PERCENT and "%" or value.unit == UNIT_DB and "dB" or "?"
    end
    local function metadata(widget, slot, source, clock, name, label, rf)
        if not validWidget(widget) then return name, rf and (not source and "dB" or "?") or label, 0 end
        local cache = widget.metadata or {}
        widget.metadata = cache
        local previous = cache[slot]
        local cached = previous
        if not cached or cached.source ~= source or clock < cached.clock or clock >= cached.clock + 5 then
            cached = details(source, name, label)
            cached.source, cached.clock = source, clock
        end
        local canonicalUnit = cached.unit
        if validWidget(widget) and source ~= nil and source ~= false and source ~= "" then
            local ok, unit = pcall(readUnit, source)
            canonicalUnit = ok and unit or nil -- canonical units must stay live
        end
        -- Native source calls can reenter changed/destroy or refresh this slot.
        -- Publish only into the same live cache; never revive invalidated state.
        if validWidget(widget) and widget.metadata == cache and cache[slot] == previous then
            cached.unit = canonicalUnit
            cache[slot] = cached
        end
        local unit = cached.label
        if rf then unit = not source and "dB"
            or canonicalUnit == UNIT_PERCENT and "%" or canonicalUnit == UNIT_DB and "dB" or "?" end
        return cached.name, unit, cached.decimals
    end
    -- Monotonic consumed-mAh high-water mark, separate from flight qualification.
    -- A sustained loss of a configured pack voltage is the same boundary as the log.
    local function batteryUsed(widget, slot, source, voltageSource, voltage, used, capacity, clock, key)
        widget.batteryStates = widget.batteryStates or {}
        local state = widget.batteryStates[slot]
        if not state or state.source ~= source or state.voltageSource ~= voltageSource
            or state.capacity ~= capacity or state.key ~= key then
            state = {source = source, voltageSource = voltageSource, capacity = capacity, key = key}
            widget.batteryStates[slot] = state
        end
        if selectedSource(voltageSource) then
            if voltage == nil then
                if not state.lossSince or clock < state.lossSince then state.lossSince = clock end
                if clock - state.lossSince >= widget.endDelay then state.newPack = true end
            else
                if state.newPack then state.high, state.uncertain, state.newPack = nil, nil, nil end
                state.lossSince = nil
            end
        end
        if used ~= nil then
            local tolerance = math.max(1, capacity * 0.001)
            if state.high and used + tolerance < state.high then state.uncertain = true end
            state.high = math.max(state.high or used, used)
        end
        return not state.uncertain and used or nil, state.uncertain == true
    end
    -- Cooldowns survive brief missing data, recovery and appearance edits.
    local function alarmReady(widget, slot, value, threshold, enabled, clock)
        widget.alertStates = widget.alertStates or {}
        local state = widget.alertStates[slot]
        if not state then state = {}; widget.alertStates[slot] = state end
        if value ~= nil then
            if value <= threshold then state.active = true
            elseif value >= threshold + 2 then state.active = false end
        end
        if not enabled or widget.preview or value == nil or value > threshold then return nil end
        if clock < (widget.audioUntil or 0) or clock < (state.nextDue or 0) then return nil end
        return state
    end
    local function alarmPlayed(widget, state, clock, interval, duration)
        duration = (duration or 0) + 0.5
        state.last, state.nextDue = clock, clock + math.max(interval, duration)
        widget.audioUntil = clock + duration
    end
    -- Strict, checksummed and versioned scalar records; unknown future schemas are read-only.
    local function decodeSettings(key, bytes, limit, digest, identityHex, decode, tag, definitions)
        if type(bytes) ~= "string" or #bytes > limit then return nil end
        local body, check = bytes:match("^(.*\n)CHECK=(%d+)\n$")
        if not body or tonumber(check) ~= digest(body) then return nil end
        local format, identity, sequence, payload = body:match("^(%u+%d+)|(%x+)|(%d+)\n(.*)$")
        sequence = tonumber(sequence)
        if identity ~= identityHex(key) or not sequence or sequence > 1000000000 then return nil end
        if format ~= tag then return nil, "Unsupported settings format; do not downgrade" end
        local values, count, position = {}, 0, 1
        while position <= #payload do
            local ending = payload:find("\n", position, true)
            if not ending then return nil end
            local name, kind, value = payload:sub(position, ending - 1):match("^([%a][%w]*)=([nbs]):(.*)$")
            if not name or values[name] ~= nil then return nil end
            if kind == "n" then value = tonumber(value); if not finite(value) then return nil end
            elseif kind == "b" then
                if value ~= "0" and value ~= "1" then return nil end
                value = value == "1"
            else
                if #value > 512 or #value % 2 ~= 0 or value:find("[^%x]") then return nil end
                value = value:lower():gsub("%x%x", decode)
            end
            values[name], count, position = value, count + 1, ending + 1
        end
        if values.schema ~= 1 then return nil, "Unsupported settings schema; do not downgrade" end
        values.schema, count = nil, count - 1
        if count ~= #definitions then return nil end
        for _, definition in ipairs(definitions) do
            if type(values[definition[1]]) ~= type(definition[2]) then return nil end
        end
        return {values = values, sequence = sequence, payload = payload, format = format}
    end
    -- Fixed-size native-font FIFO. Constant-time eviction; no retained custom fonts.
    local fitCache, fitKeys, fitCount, fitCursor = {}, {}, 0, 0
    local nativeFontHeights = {} -- fixed native font constants only
    local function fitText(value, width, height, customFont, small)
        value = tostring(value)
        local key = not customFont and (width .. "|" .. height .. "|" .. (small and "1" or "0") .. "|" .. value) or nil
        local cached = key and fitCache[key]
        if cached then return cached.font, cached.value, cached.w, cached.h end
        local fonts = small and SMALL_FONTS or VALUE_FONTS
        local chosen, tw, th
        if customFont and not small then
            lcd.font(customFont); tw, th = lcd.getTextSize(value)
            if tw <= width and th <= height then return customFont, value, tw, th end
        end
        for index, font in ipairs(fonts) do
            -- Native font heights do not depend on label width. Do not repeatedly
            -- measure fonts that are already known to be too tall for this field.
            local knownHeight = nativeFontHeights[font]
            if not knownHeight or knownHeight <= height or index == #fonts then
                chosen = font; lcd.font(font); tw, th = lcd.getTextSize(value)
                if not knownHeight then
                    nativeFontHeights[font] = th
                end
                if tw <= width and th <= height then break end
            end
        end
        if tw > width then
            local suffix = "..."
            local ew = lcd.getTextSize(suffix)
            if ew > width then value = ""
            else
                local low, high, best = 0, #value, 0
                while low < high do
                    local middle = math.ceil((low + high) / 2)
                    local boundary = middle
                    local byte = value:byte(boundary + 1)
                    while boundary > 0 and byte and byte >= 128 and byte < 192 do
                        boundary = boundary - 1; byte = value:byte(boundary + 1)
                    end
                    local candidate = value:sub(1, boundary) .. suffix
                    local candidateWidth = lcd.getTextSize(candidate)
                    if candidateWidth <= width then low, best = middle, boundary
                    else high = middle - 1 end
                end
                value = value:sub(1, best) .. suffix
            end
            tw, th = lcd.getTextSize(value)
        end
        if key then
            fitCursor = fitCursor % 64 + 1
            local previous = fitKeys[fitCursor]
            if previous then fitCache[previous] = nil else fitCount = fitCount + 1 end
            fitKeys[fitCursor] = key
            fitCache[key] = {font = chosen, value = value, w = tw, h = th}
        end
        return chosen, value, tw, th
    end
    return {clamp = clamp, round = round, finite = finite, selectedSource = selectedSource,
        getSource = getSource, restoreSource = restoreSource, validWidget = validWidget,
        sample = sample, sourceDetails = sourceDetails, rfDetails = rfDetails, metadata = metadata,
        batteryUsed = batteryUsed, alarmReady = alarmReady, alarmPlayed = alarmPlayed,
        decodeSettings = decodeSettings, fitText = fitText,
        readCategory = readCategory, readUnit = readUnit, readValue = readValue, readStateValue = readStateValue,
        readStringUnit = readStringUnit,
        cacheSize = function() return fitCount end}
end)()
local clamp, round, finite = DeckCore.clamp, DeckCore.round, DeckCore.finite
local selectedSource, getSource, restoreSource = DeckCore.selectedSource, DeckCore.getSource, DeckCore.restoreSource
local validWidget, sample = DeckCore.validWidget, DeckCore.sample
local sourceDetails, rfDetails = DeckCore.sourceDetails, DeckCore.rfDetails
-- SPDX-License-Identifier: MIT
-- One volatile session per pack. Never write these values to widget storage.
local SmartFuel={}
do
    local levels={0,3,6,10,15,20,25,30,40,50,60,65,70,80,90,100}
    local curves={
        {3300,3541,3618,3658,3695,3721,3747,3761,3778,3802,3863,3899,3929,3991,4076,4176},
        {3300,3571,3651,3675,3710,3743,3761,3770,3790,3825,3914,3953,3990,4088,4197,4313}
    }
    local function estimate(chem,mv)
        local c=curves[chem]
        if mv<=c[1] then return 0 end
        for i=2,#c do
            if mv<=c[i] then
                return math.floor(100*(levels[i-1]+(levels[i]-levels[i-1])*(mv-c[i-1])/(c[i]-c[i-1]))+0.5)
            end
        end
        return 10000
    end
    local function number(v) return type(v)=="number" and v>=0 and v<math.huge end
    local function online(src,seconds)
        if src:state()~=true then return false end
        local age=src:age()
        return number(age) and age<=seconds*1000
    end
    function SmartFuel.fresh(src,seconds)
        local ok,valid=pcall(online,src,seconds or 2)
        return ok and valid
    end
    local function matches(x,y)
        return x:category()==y:category() and x:member()~=nil and x:member()==y:member()
            and (x:options() or 0)==(y:options() or 0)
    end
    function SmartFuel.sameSource(x,y)
        if not x or not y then return false end
        if x==y then return true end
        local ok,result=pcall(matches,x,y)
        return ok and result
    end
    local function sample(src,seconds,unit,alternate,factor)
        if src:category()~=CATEGORY_TELEMETRY_SENSOR or not online(src,seconds) then return end
        local u,v=src:unit(),src:value()
        if u==nil or not number(v) then return end
        if u==unit then return v elseif u==alternate and number(v*factor) then return v*factor end
    end
    local function read(src,...)
        if not src then return end
        local ok,v=pcall(sample,src,...)
        if ok then return v end
    end
    local function clear(s)
        s.since,s.low,s.high,s.referenceBP,s.difference,s.unstable=nil,nil,nil,nil,nil,nil
        s.start,s.atStart,s.lastGood=nil,nil,nil
        s.startPercent,s.partial,s.accepted,s.band,s.alert=nil,nil,nil,nil,nil
        s.epoch=(s.epoch or 0)+1
    end
    local function wait(s,reason,status)
        s.reason,s.status=reason,status
        return s
    end
    -- The start band belongs to the connection. Load and voltage recovery
    -- never reclassify it. The normal reserve alarm uses the live percentage.
    local function show(s)
        s.remaining=math.max(0,s.start-(s.used-s.atStart))
        s.percent=math.floor(100*s.remaining/s.capacity+0.5)
        s.ready=true
        if s.partial then
            if s.startPercent<s.critical then
                s.band,s.alert,s.accepted="red",2,nil
                return wait(s,"ready","LOW START")
            elseif s.startPercent<s.warn and not s.accepted then
                s.band,s.alert="yellow",1
                return wait(s,"ready","ACCEPT PACK")
            end
            s.band,s.alert="green",nil
        end
        return wait(s,"ready","SMART EST")
    end
    local function lock(s,partial)
        s.start=math.min(s.capacity*s.referenceBP/10000,s.capacity-s.used)
        s.atStart,s.reset,s.returnAt=s.used,nil,nil
        s.startPercent=math.floor(100*s.start/s.capacity+0.5)
        s.partial,s.accepted=partial,nil
        s.epoch=s.epoch+1
        return show(s)
    end
    local function update(s,now,a,reviewing)
        s.ready,s.percent,s.remaining,s.band,s.alert=false,nil,nil,nil,nil
        local warn,critical=a.warn or 70,a.critical or 50
        if not number(warn) or not number(critical) or warn>100 or critical<1 or critical>=warn
            or warn%1~=0 or critical%1~=0 then warn,critical=70,50 end
        if s.warn~=warn or s.critical~=critical then
            s.warn,s.critical=warn,critical
            s.epoch=(s.epoch or 0)+1
        end
        local cap,cells,chem=a.capacity,a.cells,a.chemistry
        local v,i,m=a.voltageSource,a.currentSource,a.consumptionSource
        local fresh=a.fresh or 2
        s.voltage=read(v,fresh,UNIT_VOLT,UNIT_MILLIVOLT,0.001)
        s.current=read(i,fresh,UNIT_AMPERE,UNIT_MILLIAMPERE,0.001)
        s.used=read(m,fresh,UNIT_MILLIAMPERE_HOUR,UNIT_AMPERE_HOUR,1000)
        local changed=s.model~=a.model or s.identity~=a.identity or cap~=s.capacity or cells~=s.cells or chem~=s.chemistry
            or v~=s.v or i~=s.i or m~=s.m
        if changed then
            clear(s)
            s.v,s.i,s.m,s.model,s.identity=v,i,m,a.model,a.identity
            s.capacity,s.cells,s.chemistry=cap,cells,chem
            s.last,s.reset,s.zero,s.offline,s.returnAt=nil,nil,nil,nil,nil
        end
        if not number(now) or not number(cap) or cap==0 or not number(cells) or cells<1 or cells%1~=0 or not curves[chem] then
            clear(s)
            return wait(s,"setup","CHECK PACK")
        end
        if a.valid==false or not a.model or a.model=="" then
            clear(s)
            return wait(s,"invalid",a.problem or "CHECK INPUTS")
        end
        -- Require an observed loss of pack voltage. A slow menu or a missing
        -- current sensor alone is not evidence of a disconnection. Some ESCs
        -- keep reporting a small residual voltage after the pack is unplugged.
        local delay=a.delay or 10
        -- Keep a qualified pack through a current/mAh outage. A gap in
        -- wakeups is different: we could have missed a battery swap.
        local previousPoll=s.polledAt
        s.polledAt=now
        local powered=s.voltage and s.voltage>1
        if not powered and (not s.offline or now<s.offline) then s.offline=now end
        if s.offline and now-s.offline>=delay then
            if s.returnAt~=true then
                clear(s)
                s.last,s.reset,s.zero,s.returnAt=nil,nil,nil,true
            end
        elseif s.lastGood and (now<s.lastGood or (previousPoll and now<previousPoll) or (not reviewing and
            ((s.start and now-(previousPoll or s.lastGood)>=delay) or (not s.start and now-s.lastGood>1)))) then
            clear(s)
            s.zero=nil
        end
        if powered then s.offline=nil end
        -- At reconnect the first frames can contain the previous mAh value.
        -- Start a bounded grace period only with the first complete sample.
        -- Only one return to a measured zero at idle qualifies. Never treat
        -- an in-session rollback as a fresh pack, even during a second glide.
        local idle=a.idle or math.min(1.5,math.max(0.3,3*cap/20000))
        if s.returnAt then
            if (s.returnAt~=true and (now<s.returnAt or now-s.returnAt>3))
                or (powered and s.current and (s.current>idle+0.000001 or (s.used and a.ground~=true))) then
                s.returnAt=nil
            elseif powered and s.used then
                if s.used==0 then
                    if s.last then clear(s) end
                    s.last,s.zero,s.returnAt=nil,true,nil
                elseif s.current and s.returnAt==true then
                    s.returnAt=now
                end
            end
        end
        if powered and s.used and s.returnAt~=true then
            if s.zero==nil then s.zero=s.used==0 end
            if s.last and s.used<s.last then
                clear(s)
                s.reset,s.zero,s.returnAt=true,false,nil
            end
            s.last=s.used
        end
        if not powered or not s.current or not s.used then
            if not s.start then clear(s) end
            if not powered then return wait(s,"voltage","NO VOLTAGE") end
            if not s.current then return wait(s,"current","NO CURRENT") end
            return wait(s,"counter","NO mAh")
        end
        s.lastGood=now
        if s.start then return show(s) end
        if a.ground~=true or s.current>0.000001+idle then
            clear(s)
            return wait(s,"idle",a.ground~=true and (a.idleStatus or "WAIT FOR IDLE") or "HIGH CURRENT")
        end
        local mv=s.voltage*1000/cells
        if mv<3000 or mv>(chem==1 and 4350 or 4500) or s.used>cap then
            clear(s)
            return wait(s,"range",s.used>cap and "CHECK mAh" or "CHECK CELLS")
        end
        local low,high=math.min(s.low or mv,mv),math.max(s.high or mv,mv)
        if (high-low)*cells>200.000001 then
            clear(s)
            s.unstable=now
            low,high=mv,mv
        end
        s.low,s.high,s.since=low,high,s.since or now
        if now-s.since<10 then
            local status=s.unstable and now-s.unstable<1 and "VOLT UNSTABLE"
                or "CHECKING PACK "..math.ceil(10-(now-s.since)).."s"
            return wait(s,"checking",status)
        end
        local ref,upper=estimate(chem,low),estimate(chem,high)
        local meter=10000*(1-s.used/cap)
        s.referenceBP=ref
        s.difference=math.max(math.abs(meter-ref),math.abs(meter-upper))
        -- A newly selected meter may already be counting on a partially
        -- charged pack. After the full idle check, use the lower estimate
        -- and the same start warnings as a measured zero. A counter that
        -- went backwards in this session is not a new start.
        if s.zero and not s.reset then return lock(s,true) end
        if s.difference>2000.000001 then
            if s.reset then
                s.lossDelay=delay
                return wait(s,"blocked","SMART BLOCKED")
            end
            -- A review dialog for a different reading cannot authorize this one.
            if reviewing then return wait(s,"checking","CHECK AGAIN") end
            return lock(s,true)
        end
        if s.reset or s.difference>1000.000001 or reviewing then
            return wait(s,"review",s.reset and "COUNTER RESET" or "SMART REVIEW")
        end
        return lock(s)
    end
    function SmartFuel.update(s,now,a) return update(s,now,a,false) end
    function SmartFuel.review(s)
        if not s or not s.referenceBP or not s.used or not (s.ready or s.reason=="review" or s.reason=="blocked") then
            return s and s.status or "CHECKING PACK"
        end
        local message=string.format("%.3f V/cell ~%.1f%%. Meter %.0f mAh.",s.low/1000,s.referenceBP/100,s.used)
        if s.band=="yellow" then
            if s.percent<s.critical then
                return string.format("Now %d%%, below %d%%. Cannot accept this pack.",s.percent,s.critical)
            end
            return string.format("Started at %d%%. Now %d%%. Accept this pack and silence the start warning?",s.startPercent,s.percent),
                {owner=s,epoch=s.epoch,time=s.lastGood,partial=true,voltage=s.voltage}
        end
        if s.band=="red" then
            return string.format("Started at %d%%, below %d%%. Start alarm cannot be silenced. Now %d%%.",s.startPercent,s.critical,s.percent)
        end
        if s.ready then
            return message..string.format(" Start %.1f%%. Used %.0f mAh since start.",100*s.start/s.capacity,s.used-s.atStart)
        end
        if s.reason=="blocked" then
            return string.format("Counter fell. Check mAh source. On ground, unplug pack and wait for NO VOLTAGE for %d s before reconnecting.",s.lossDelay)
        end
        local why=s.reset and "Meter reset." or "10-20 points apart."
        return message..string.format(" %s Accept %.1f%%?",why,math.min(s.referenceBP/100,100*(1-s.used/s.capacity))),
            {owner=s,epoch=s.epoch,time=s.lastGood,low=s.low,high=s.high,used=s.used}
    end
    function SmartFuel.confirm(s,ticket,now,a)
        if not ticket or ticket.owner~=s or ticket.epoch~=s.epoch
            or not number(now) or now<ticket.time or now-ticket.time>60 then return false,"CHECK AGAIN" end
        ticket.owner=nil
        if ticket.partial then
            if not s.ready or s.band~="yellow" or a.ground~=true then return false,"CHECK AGAIN" end
            update(s,now,a,true)
            if ticket.epoch~=s.epoch or s.band~="yellow" or s.percent<s.critical then return false,"CHECK AGAIN" end
            local idle=a.idle or math.min(1.5,math.max(0.3,3*s.capacity/20000))
            if s.current>idle+0.000001
                or math.abs(ticket.voltage-s.voltage)>0.200001 then return false,"CHECK AGAIN" end
            -- No change to the voltage reference or mAh baseline on acceptance.
            s.accepted=true
            s.epoch=s.epoch+1
            show(s)
            return true,s.status
        end
        if s.reason~="review" then return false,"CHECK AGAIN" end
        -- ETHOS can pause wakeups during a dialog. Require the same measured
        -- window, meter, identity and ground checks before accepting its offer.
        update(s,now,a,true)
        if s.reason~="review" or ticket.epoch~=s.epoch or ticket.low~=s.low or ticket.high~=s.high
            or ticket.used~=s.used then return false,"CHECK AGAIN" end
        lock(s)
        return true,s.status
    end
    -- One cadence per widget. Two RX warnings share it, with critical priority.
    -- The second pip is deferred to a later poll instead of blocking ETHOS.
    function SmartFuel.beep(widget,now,first,second)
        local level=math.max(first and first.alert or 0,second and second.alert or 0)
        if level==0 then
            if not widget.smartToneAt then return end
            widget.smartToneAt,widget.smartToneLevel,widget.smartDouble=nil,nil,nil
            return
        end
        local at=widget.smartToneAt
        if not at or now<at or now-at>=5 then
            widget.smartToneAt,widget.smartToneLevel,widget.smartDouble=now,level,level==2
        elseif level==2 and widget.smartToneLevel==1 then
            widget.smartToneLevel=2
            if now-at<0.25 then widget.smartDouble=true;return end
            widget.smartToneAt,widget.smartDouble=now,true
        elseif widget.smartDouble and level==2 and now-at>=0.25 then
            widget.smartDouble=nil
        else
            if level==1 then widget.smartDouble=nil end
            return
        end
        if type(system.playTone)=="function" then pcall(system.playTone,1650,120,0) end
    end
end
-- SPDX-License-Identifier: MIT
-- True while a value stays at or below its limit. Servo load and sensor noise give
-- short dips, so it must stay there for hold seconds. It ends above limit + gap or
-- when the reading is lost. Pass negative numbers for an upper limit.
local function belowLimit(owner, slot, value, limit, gap, hold, clock)
    local states = owner.limitStates
    local state = states and states[slot]
    if value == nil or value > limit + gap or value > limit and not (state and state.on) then
        if state then states[slot] = nil end
        return false
    end
    if not state or clock < state.since then
        if not states then states = {}; owner.limitStates = states end
        state = {since = clock}
        states[slot] = state
    end
    if clock - state.since >= hold then state.on = true end
    return state.on == true
end

-- Drawing stays complete when ETHOS repaints behind a Home popup.
-- Only the first held paint records resolved native commands, never live telemetry.
local DisplayFrame = {active = nil}
DisplayFrame.proxy = setmetatable({}, {__index = lcd})
local unpackFrame = table.unpack or unpack
DisplayFrame.proxy.font = function(value)
    DisplayFrame.active.font = value
    return lcd.font(value)
end
DisplayFrame.proxy.color = function(value)
    DisplayFrame.active.color = value
    return lcd.color(value)
end
DisplayFrame.proxy.drawText = function(a, b, c, d)
    local frame = DisplayFrame.active
    local commands = frame.commands
    local index = #commands + 1
    if index <= 1536 then
        commands[index] = {"drawText", a, b, c, d, n = 4, color = frame.color, font = frame.font}
        frame.textBytes = frame.textBytes + #c
    else frame.overflow = true end
    return lcd.drawText(a, b, c, d)
end
DisplayFrame.proxy.drawBitmap = function(a, b, c, d, e)
    local frame = DisplayFrame.active
    local commands = frame.commands
    local index = #commands + 1
    if index <= 1536 then
        commands[index] = {"drawBitmap", a, b, c, d, e, n = 5, color = frame.color}
    else frame.overflow = true end
    return lcd.drawBitmap(a, b, c, d, e)
end
DisplayFrame.proxy.drawFilledRectangle = function(a, b, c, d)
    local frame = DisplayFrame.active
    local commands = frame.commands
    local index = #commands + 1
    if index <= 1536 then
        commands[index] = {"drawFilledRectangle", a, b, c, d, n = 4, color = frame.color}
    else frame.overflow = true end
    return lcd.drawFilledRectangle(a, b, c, d)
end
DisplayFrame.proxy.drawFilledCircle = function(a, b, c)
    local frame = DisplayFrame.active
    local commands = frame.commands
    local index = #commands + 1
    if index <= 1536 then
        commands[index] = {"drawFilledCircle", a, b, c, n = 3, color = frame.color}
    else frame.overflow = true end
    return lcd.drawFilledCircle(a, b, c)
end
DisplayFrame.proxy.drawFilledTriangle = function(a, b, c, d, e, f)
    local frame = DisplayFrame.active
    local commands = frame.commands
    local index = #commands + 1
    if index <= 1536 then
        commands[index] = {"drawFilledTriangle", a, b, c, d, e, f, n = 6, color = frame.color}
    else frame.overflow = true end
    return lcd.drawFilledTriangle(a, b, c, d, e, f)
end
DisplayFrame.proxy.drawLine = function(a, b, c, d)
    local frame = DisplayFrame.active
    local commands = frame.commands
    local index = #commands + 1
    if index <= 1536 then
        commands[index] = {"drawLine", a, b, c, d, n = 4, color = frame.color}
    else frame.overflow = true end
    return lcd.drawLine(a, b, c, d)
end
-- The widget calls only these fixed primitive signatures. Text is already fitted.
-- Check caps after the complete paint; only text draws count their byte lengths.
function DisplayFrame.finish(frame)
    frame.count = #frame.commands
    if frame.textBytes > 65536 then frame.overflow = true end
end
function DisplayFrame.key(widget, width, height)
    return table.concat({width, height, tostring(widget.configGeneration),
        tostring(widget.runtimeModel or widget.peakModelKey), tostring(widget.logVisible),
        tostring(widget.diagnosticsVisible), tostring(widget.modelImage), tostring(widget.valueFont)}, ":")
end
function DisplayFrame.replay(frame)
    local font, color
    for index = 1, frame.count do
        local command = frame.commands[index]
        if command.font ~= nil and command.font ~= font then lcd.font(command.font); font = command.font end
        if command.color ~= nil and command.color ~= color then lcd.color(command.color); color = command.color end
        if command[1]=="preparedRounded" then DisplayFrame.preparedRounded(command[2],command.color)
        else lcd[command[1]](unpackFrame(command, 2, command.n + 1)) end
    end
end

-- Private automatic display hold; telemetry and complete paint remain independent.
-- A visible, unfocused widget is not sufficient evidence of a Home popup.
local DisplayControl = {}
function DisplayControl.clear(widget)
    local state = widget.displayControl
    if not state then return end
    state.frame = nil
    state.epoch = (state.epoch or 0) + 1
    if state.holdUntil then state.pending = true end
    state.holdUntil, state.heldAt, state.focusedAt, state.exitUntil = nil, nil, nil, nil
    state.fullScreen = nil
    widget.focusRepaintAt = nil
end
function DisplayControl.hold(widget, clock)
    local state = widget.displayControl
    if not state or not state.fullScreen or not finite(clock) then return end
    if not state.holdUntil then state.heldAt, state.holdUntil = clock, clock + 30 end
    state.focusedAt, state.exitUntil = nil, nil
    widget.focusRepaintAt = nil
end
function DisplayControl.check(widget, clock)
    local state = widget.displayControl
    if not state then return end
    -- Hidden pages must discard arming too, before a later unfocused return.
    if not finite(clock) or type(lcd.isVisible) ~= "function" then
        DisplayControl.clear(widget); return
    end
    local visibleOK, visible = pcall(lcd.isVisible)
    if not validWidget(widget) then return end
    if not visibleOK or type(visible) ~= "boolean" or not visible then
        DisplayControl.clear(widget); return
    end
    if not state.holdUntil then return end
    -- Timeout and API failures release the hold, never indefinitely freeze a dashboard.
    if clock < state.heldAt or clock >= state.holdUntil or type(lcd.hasFocus) ~= "function" then
        DisplayControl.clear(widget); return
    end
    local focusOK, focused = pcall(lcd.hasFocus)
    if not validWidget(widget) then return end
    if not focusOK or type(focused) ~= "boolean" or focused then
        DisplayControl.clear(widget)
    end
end
function DisplayControl.request(widget)
    if not validWidget(widget) then return end
    local state = widget.displayControl
    if not state or not state.holdUntil then
        if state then state.pending = nil end
        lcd.invalidate()
    end
end
function DisplayControl.paint(widget, width, height)
    local state = widget.displayControl
    if not state then state = {}; widget.displayControl = state end
    local clock = os.clock()
    if not finite(clock) then DisplayControl.clear(widget); return end
    if not state.lcdWidth then
        if type(system.getVersion) ~= "function" then DisplayControl.clear(widget); return end
        local ok, version = pcall(system.getVersion)
        if not validWidget(widget) then return end
        if not ok or type(version) ~= "table" or not finite(version.lcdWidth)
            or not finite(version.lcdHeight) or version.lcdWidth <= 0 or version.lcdHeight <= 0 then
            DisplayControl.clear(widget); return
        end
        state.lcdWidth, state.lcdHeight = version.lcdWidth, version.lcdHeight
    end
    if width ~= state.lcdWidth or height ~= state.lcdHeight
        or type(lcd.hasFocus) ~= "function" or type(lcd.resetFocusTimeout) ~= "function" then
        DisplayControl.clear(widget); return
    end
    state.fullScreen = true
    local ok, focused = pcall(lcd.hasFocus)
    if not validWidget(widget) then return end
    if not ok or type(focused) ~= "boolean" then DisplayControl.clear(widget); return end
    if focused then
        if state.holdUntil then DisplayControl.clear(widget); state.fullScreen = true end
        -- RTN is passed to ETHOS. Do not rearm during its deliberate focus exit.
        if state.exitUntil and clock < state.exitUntil then
            state.focusedAt = nil; widget.focusRepaintAt = state.exitUntil; return
        end
        state.exitUntil = nil
        local renewed = pcall(lcd.resetFocusTimeout)
        if not validWidget(widget) then return end
        if not renewed then DisplayControl.clear(widget); return end
        state.focusedAt, widget.focusRepaintAt = clock, clock + 4
    else
        widget.focusRepaintAt = nil
        if state.exitUntil then
            state.exitUntil, state.focusedAt = nil, nil
        elseif state.focusedAt then
            local elapsed = clock - state.focusedAt
            if elapsed >= 0 and elapsed < 8 then DisplayControl.hold(widget, clock)
            else state.focusedAt = nil end
        end
    end
end
-- View controls are local to the focused widget; native Home retains its routing.
local Navigation = {}
function Navigation.key(value, constant)
    return type(constant) == "number" and value == constant
end
function Navigation.view(widget)
    return widget.diagnosticsVisible and "diagnostics" or widget.logVisible and "log" or "dashboard"
end
function Navigation.show(widget, diagnostics)
    DisplayControl.clear(widget)
    widget.autoLogDue = nil
    widget.logVisible, widget.diagnosticsVisible, widget.refresh = false, diagnostics, true
    local state = widget.navigation
    if state then state.selected, state.view = nil, Navigation.view(widget) end
    lcd.invalidate()
end
function Navigation.event(widget, category, value, x, y)
    if not validWidget(widget) or not finite(value) then return false end
    local key = Navigation.key(category, EVT_KEY)
    local touch = Navigation.key(category, EVT_TOUCH)
    if not key and not touch then return false end
    local clock = os.clock()
    if not finite(clock) then widget.navigation = nil; return false end
    local ok, focused
    if type(lcd.hasFocus) == "function" then ok, focused = pcall(lcd.hasFocus) end
    if not validWidget(widget) then return false end
    if not ok or focused ~= true then
        widget.navigation = nil
        -- Observe native Dashboard RTN even after Home took focus, as before.
        -- Log/diagnostics still leave popup RTN routing and its held frame alone.
        if key and Navigation.view(widget) == "dashboard"
            and (Navigation.key(value, KEY_RTN_FIRST) or Navigation.key(value, KEY_EXIT_FIRST)
                or Navigation.key(value, KEY_RTN_BREAK) or Navigation.key(value, KEY_EXIT_BREAK)
                or Navigation.key(value, KEY_RTN_LONG) or Navigation.key(value, KEY_EXIT_LONG)) then
            DisplayControl.clear(widget)
            local display = widget.displayControl
            if display then display.exitUntil = clock + 1 end
        end
        return false
    end
    local view, modelIdentity = Navigation.view(widget), widget.runtimeModel or widget.peakModelKey
    local state = widget.navigation
    if state and (state.model ~= modelIdentity or state.view ~= view or clock < state.clock) then
        widget.navigation, state = nil, nil
    end
    if state then
        state.clock = clock
        if state.rtnUntil and clock > state.rtnUntil then state.rtnUntil = nil end
        if state.enterUntil and clock > state.enterUntil then state.enterUntil, state.enterLong = nil, nil end
        if state.touchUntil and clock > state.touchUntil then state.touchUntil = nil end
    end
    if key then
        local first = Navigation.key(value, KEY_RTN_FIRST) or Navigation.key(value, KEY_EXIT_FIRST)
        local release = Navigation.key(value, KEY_RTN_BREAK) or Navigation.key(value, KEY_EXIT_BREAK)
        local long = Navigation.key(value, KEY_RTN_LONG) or Navigation.key(value, KEY_EXIT_LONG)
        if first or release or long then
            -- A fresh press supersedes a missing release; it never eats an extra Dashboard RTN.
            if first and state then state.rtnUntil = nil end
            if state and state.rtnUntil and (release or long) then
                if release then state.rtnUntil = nil else state.rtnUntil = clock + 30 end
                return true
            end
            if view ~= "dashboard" then
                state = state or {model = modelIdentity, view = view, clock = clock}
                widget.navigation = state
                if release then state.rtnUntil = nil else state.rtnUntil = clock + 30 end
                state.enterUntil, state.enterLong, state.touchUntil = nil, nil, nil
                Navigation.show(widget, false)
                return true
            end
            DisplayControl.clear(widget)
            local display = widget.displayControl
            if display then display.exitUntil = clock + 1 end
            return false
        end
        if state then state.rtnUntil, state.touchUntil = nil, nil end
        local enterFirst = Navigation.key(value, KEY_ENTER_FIRST)
        local enterBreak = Navigation.key(value, KEY_ENTER_BREAK)
        local enterLong = Navigation.key(value, KEY_ENTER_LONG)
        if enterFirst and state then state.enterUntil, state.enterLong = nil, nil end
        if state and state.enterUntil and enterBreak then
            local activate = not state.enterLong and state.selected and view == "log"
            state.enterUntil, state.enterLong = nil, nil
            if activate then Navigation.show(widget, true) end
            return true
        end
        if enterLong then
            if state and state.enterUntil then state.enterLong, state.enterUntil = true, clock + 30 end
            return false -- ETHOS owns the long-press Reset Home menu.
        end
        if view == "log" then
            local right = Navigation.key(value, KEY_ROTARY_RIGHT) or Navigation.key(value, ROTARY_RIGHT)
                or Navigation.key(value, KEY_DOWN_FIRST) or Navigation.key(value, KEY_RIGHT_FIRST)
            local left = Navigation.key(value, KEY_ROTARY_LEFT) or Navigation.key(value, ROTARY_LEFT)
                or Navigation.key(value, KEY_UP_FIRST) or Navigation.key(value, KEY_LEFT_FIRST)
            if right or left then
                state = state or {model = modelIdentity, view = view, clock = clock}
                widget.navigation = state
                state.selected, state.enterUntil, state.enterLong = right, nil, nil
                DisplayControl.clear(widget); widget.refresh = true; lcd.invalidate()
                return true
            end
            if state and state.selected and enterFirst then
                state.enterUntil = clock + 30
                return true
            end
        end
        return false
    end
    local start = Navigation.key(value, TOUCH_START)
    if start and state then state.touchUntil, state.enterUntil, state.enterLong, state.rtnUntil = nil, nil, nil, nil end
    if state and state.touchUntil then
        if Navigation.key(value, TOUCH_END) then state.touchUntil = nil; return true end
        if Navigation.key(value, TOUCH_MOVE) then return true end
        if Navigation.key(value, TOUCH_LONG) then state.touchUntil = clock + 30; return true end
    end
    if start and view == "log" and finite(x) and finite(y) and type(lcd.getWindowSize) == "function" then
        local sizeOK, width, height = pcall(lcd.getWindowSize)
        if not validWidget(widget) then return false end
        if sizeOK and finite(width) and finite(height) and width > 0 and height > 0
            and x >= width * 640 / 800 and x <= width * 776 / 800
            and y >= height * 450 / 480 and y <= height * 478 / 480 then
            state = state or {model = modelIdentity, view = view, clock = clock}
            widget.navigation = state; state.touchUntil = clock + 30
            Navigation.show(widget, true)
            return true
        end
    end
    return false
end
local function event(widget, category, value, x, y)
    return Navigation.event(widget, category, value, x, y)
end

-- changed() invalidates the active poll as well as scheduling the next one.
local function validPoll(widget)
    return validWidget(widget) and widget.nextPoll ~= 0
end

local function changed(widget, resetAlarm)
    if not validWidget(widget) then return end
    DisplayControl.clear(widget)
    widget.changeRevision=(widget.changeRevision or 0)+1
    widget.refresh = true
    widget.nextPoll = 0
    widget.metadata = nil
    if resetAlarm then widget.soundCache = nil end
    pcall(model.dirty)
end

local function themeColor(index, fallback)
    if index ~= nil then
        local ok, color = pcall(lcd.themeColor, index)
        if ok and finite(color) then return color end
    end
    return fallback
end

local function palette(widget)
    local background = COLORS.black
    local foreground = COLORS.white
    local secondary = COLORS.muted
    local accent = widget.accentColor
    if widget.backgroundMode == 1 then
        background = themeColor(THEME_PAGE_BGCOLOR or THEME_DEFAULT_BGCOLOR, COLORS.black)
        foreground = themeColor(THEME_PRIMARY_COLOR or THEME_DEFAULT_COLOR, COLORS.white)
        secondary = themeColor(THEME_SECONDARY_COLOR, foreground)
        accent = themeColor(THEME_HIGHLIGHT_COLOR or THEME_FOCUS_COLOR, accent)
    elseif widget.backgroundMode == 3 then
        background = widget.backgroundColor
        foreground = DeckCore.view.customForeground(background)
        secondary = foreground
    end
    local colors = widget.colors or {}
    colors.background, colors.foreground, colors.secondary = background, foreground, secondary
    colors.accent, colors.border, colors.track = accent, COLORS.border, COLORS.track
    widget.colors = colors
    return colors
end


-- Sensor setup method proposals are committed only by its confirmation dialog.
local function sensorMethods(widget,sources,changes)
    local updates,messages={},{}
    if sources.consumptionSource then
        for index=1,2 do
            local prefix="rx"..index
            if sources[prefix.."Source"] and widget[prefix.."Method"]==1
                and not widget[prefix.."UsedSource"]
                and not (widget.sourceFallback and widget.sourceFallback[prefix.."UsedSource"]) then
                updates[prefix.."Method"]=3
                messages[#messages+1]="RX"..index..": Voltage estimate."
            end
        end
    end
    if changes.flowSource and widget.fuelMethod~=2 then
        updates.fuelMethod=2
        messages[#messages+1]="Fuel: Integrate flow."
    end
    return updates,#messages>0 and table.concat(messages," ") or nil
end

local initializeConfig, bindConfig
local function create()
    local widget = {data={}, scratch={}, nextPoll=0, refresh=true, imageDirty=true, fontDirty=true,
        peakRPM={}, peakTemp={}}
    for _,definition in ipairs(SETTING_DEFS) do widget[definition[1]]=definition[2] end
    widget.timerSource=getSource({category=CATEGORY_TIMER,member=0})
    widget.builtinTx=getSource({category=CATEGORY_SYSTEM,member=SYSTEM_MAIN_VOLTAGE or MAIN_VOLTAGE})
    -- Bind to this model now; read() normally loads the files next. Any other
    -- first callback loads them for this same bound model (see ensureConfig).
    bindConfig(widget)
    SourcePersistence.track(widget)
    return widget
end
local function header(path, count)
    local ok, file = pcall(io.open, path, "rb")
    if not ok or not file then return nil end
    local readOK, bytes = pcall(io.read, file, count)
    pcall(io.close, file)
    if readOK and type(bytes) == "string" then return bytes end
end

local function modelKey()
    local ok, path = pcall(model.path)
    if ok and type(path) == "string" and path ~= "" and #path <= 256 then return path end
end

local function digest(value)
    local result, length = 5381, #value
    -- Four DJB2 steps at once, exactly representable below 2^52.
    -- This preserves existing filenames/checksums with far fewer VM instructions.
    local bulk = length - length % 4
    for index = 1, bulk, 4 do
        local a, b, c, d = value:byte(index, index + 3)
        result = (result * 1185921.0 + a * 35937.0 + b * 1089.0 + c * 33.0 + d) % 2147483647
    end
    for index = bulk + 1, length do result = (result * 33.0 + value:byte(index)) % 2147483647 end
    return math.floor(result)
end

local HEX_ENCODE, HEX_DECODE = {}, {}
for byte = 0, 255 do
    local character, encoded = string.char(byte), string.format("%02x", byte)
    HEX_ENCODE[character], HEX_DECODE[encoded] = encoded, character
end

local function identityHex(value)
    -- Table replacement runs inside Lua's string library, not a callback per byte.
    return (value:gsub(".", HEX_ENCODE))
end


-- Scalar settings belong to the model, not to a particular widget instance.
-- Native ETHOS storage retains only compact, strongly typed source references.

local function validSmartLimits(w)
    return finite(w.smartWarn) and finite(w.smartCritical)
        and w.smartWarn%1==0 and w.smartCritical%1==0
        and w.smartCritical>=1 and w.smartCritical<w.smartWarn and w.smartWarn<=100
end
local function validFlowHold(w)
    local n=w.flowHoldSeconds
    return finite(n) and n%1==0 and n>=FLOW_HOLD[3] and n<=FLOW_HOLD[4]
end
local function validReserve(w)
    local n=w.rxReserve
    return finite(n) and n%1==0 and n>=RX_RESERVE[3] and n<=RX_RESERVE[4]
end
local function configRecord(key, bytes)
    local version=type(bytes)=="string" and bytes:match("^(GD%d+)|")
    local old=version=="GD2" or version=="GD3"
    local defs=SCHEMA_DEFS[version]
    local record,problem=DeckCore.decodeSettings(key,bytes,CONFIG_LIMIT,digest,identityHex,
        HEX_DECODE,defs and version or "GD9",defs or SETTING_DEFS)
    if record then
        -- A malformed older value must never opt in to a new method.
        local v=record.values
        for i=1,2 do
            local k="rx"..i
            for _,suffix in ipairs({"Method","Chemistry","Cells","Capacity"}) do
                local n=k..suffix
                local d=SETTING_MAP[n]
                if v[n]~=math.floor(v[n]) or v[n]<d[3] or v[n]>d[4] then return nil end
            end
            local cap=v[k.."Capacity"]
            if cap>0 and cap<100 then return nil end
        end
        -- Up to GD8 the alert on estimates was off by default and hidden under
        -- Advanced. A stored "off" there says nothing about what the pilot wants.
        if version~="GD9" then v.alarmEstimate=true end
        if version=="GD9" then
            if not validSmartLimits(v) or not validFlowHold(v) or not validReserve(v) then return nil end
        elseif version=="GD7" or version=="GD8" then
            if not validSmartLimits(v) or not validFlowHold(v) or (version=="GD8")~=(v.flowHoldSeconds==5) then return nil end
            record.explicitHold=v.flowHoldSeconds
        elseif version=="GD6" then
            if not validSmartLimits(v) or not customSmartLimits(v) then return nil end
        else
            if needsGD5(v)~=(version=="GD5") then return nil end
            v.smartWarn,v.smartCritical=SMART_WARN,SMART_CRITICAL
        end
    end
    if old and record then
        local v=record.values
        if version=="GD2" then v.displayStyle=1 end
        for i=2,4 do
            local keys=TEMP_LIMITS[i]
            v[keys[1]],v[keys[2]]=v.tempWarning,v.tempCritical
        end
    end
    return record,problem
end
local function configLoad(key)
    if not key then return nil, nil, "Model path unavailable" end
    local base = "/scripts/gc1" .. tostring(digest(key))
    local a, b = header(base .. "a.cfg", CONFIG_LIMIT + 1), header(base .. "b.cfg", CONFIG_LIMIT + 1)
    local function generation(bytes)
        if not bytes or #bytes > CONFIG_LIMIT then return -1 end
        local format, identity, sequence = bytes:match("^(GD%d+)|(%x+)|(%d+)\n")
        if identity ~= identityHex(key) then return -1 end
        sequence = tonumber(sequence)
        return sequence and sequence <= 1000000000 and sequence or -1
    end
    -- Fully validate newest first; inspect the older copy only for recovery.
    if generation(b) > generation(a) then a, b = b, a end
    local latest, formatProblem = configRecord(key, a)
    if formatProblem then CONFIG_STATE = nil; return nil, base, formatProblem end
    if not latest then latest, formatProblem = configRecord(key, b) end
    if formatProblem then CONFIG_STATE = nil; return nil, base, formatProblem end
    if not latest and (a or b) then
        CONFIG_STATE = nil
        return nil, base, "Settings files invalid; restore backup"
    end
    CONFIG_STATE = {key = key, base = base, record = latest}
    return latest, base
end

-- ETHOS can create a new widget without calling read(). Bind its scalar
-- settings to this model before its first edit/write; retain the save guard.
initializeConfig=function(widget, key)
    widget.configKey=key or modelKey()
    local record,base,problem=configLoad(widget.configKey)
    widget.configBase,widget.configError=base,problem
    widget.configPayload=record and record.payload or nil
    -- Older records, including a reread on a reused widget.
    widget.flowHoldSeconds,widget.rxReserve=FLOW_HOLD[2],RX_RESERVE[2]
    widget.alarmEstimate,widget.tempAlarm,widget.tempSound=true,true,""
    if record then
        for _,definition in ipairs(SETTING_DEFS) do
            local key,default=definition[1],definition[2]
            local value=record.values[key]
            if type(value)==type(default) then
                if finite(value) then widget[key]=definition[3] and round(clamp(value,definition[3],definition[4])) or value
                elseif type(value)=="string" then widget[key]=value:sub(1,256)
                else widget[key]=value end
            end
        end
    end
    for _,keys in ipairs(TEMP_LIMITS) do
        widget[keys[2]]=math.max(widget[keys[1]],widget[keys[2]])
    end
end

-- create() binds the model; the scalar files are parsed once, by read() or by
-- whichever callback comes first when ETHOS skips read for a new instance.
bindConfig = function(widget)
    widget.configKey, widget.configPending = modelKey(), true
end
local function ensureConfig(widget)
    if type(widget) ~= "table" or not widget.configPending then return end
    widget.configPending = nil
    initializeConfig(widget, widget.configKey)
end

local function configPayload(widget,record)
    if not validSmartLimits(widget) or not validFlowHold(widget) or not validReserve(widget) then return nil end
    local lines = {}
    local tag="GD3"
    for i=2,4 do
        local warn,crit=tempLimits(widget,i)
        if warn~=widget.tempWarning or crit~=widget.tempCritical then tag="GD4";break end
    end
    if needsGD5(widget) then tag="GD5" end
    if customSmartLimits(widget) then tag="GD6" end
    -- Preserve a recorded 10 s from R7 even when other fields are edited.
    if widget.flowHoldSeconds==5 then tag="GD8"
    elseif widget.flowHoldSeconds~=FLOW_HOLD[2] or (record and record.explicitHold==widget.flowHoldSeconds) then tag="GD7" end
    if customAlarms(widget) then tag="GD9" end
    local count=#SCHEMA_DEFS[tag]
    for i=1,count do
        local key=SETTINGS[i]
        local value, kind = widget[key]
        if type(value) == "boolean" then kind, value = "b", value and "1" or "0"
        elseif finite(value) then kind, value = "n", string.format("%.0f", value)
        elseif type(value) == "string" and #value <= 256 then kind, value = "s", identityHex(value)
        else return nil end
        lines[#lines + 1] = key .. "=" .. kind .. ":" .. value .. "\n"
    end
    return "schema=n:1\n" .. table.concat(lines), tag
end

local function configSave(widget)
    local key = modelKey()
    if key ~= widget.configKey or not key then return false, "Model changed; reopen widget" end
    -- Refresh disk state in read(), never reparse both files on every save.
    -- External simulator-file changes are supported only while it is closed.
    if widget.configError and not CONFIG_STATE then return false, widget.configError end
    if not CONFIG_STATE or CONFIG_STATE.key ~= key then return false, "Reopen widget before saving" end
    local record, base = CONFIG_STATE.record, CONFIG_STATE.base
    local payload,tag = configPayload(widget,record)
    if not payload then return false, "Invalid or oversized setting" end
    if record and record.payload == payload then widget.configPayload = payload; return true end
    if record and record.payload ~= widget.configPayload then return false, "Settings changed in another instance; reopen" end
    local sequence = (record and record.sequence or 0) + 1
    if sequence > 1000000000 then return false, "Settings generation limit reached" end
    local body = tag .. "|" .. identityHex(key) .. "|" .. sequence .. "\n" .. payload
    local bytes = body .. "CHECK=" .. tostring(digest(body)) .. "\n"
    if #bytes > CONFIG_LIMIT then return false, "Settings file too large" end
    local path = base .. (sequence % 2 == 1 and "a.cfg" or "b.cfg")
    local ok, handle = pcall(io.open, path, "w")
    if not ok or not handle then return false, "Cannot open settings file" end
    local written = pcall(io.write, handle, bytes)
    local closed = pcall(io.close, handle)
    if not written or not closed or header(path, CONFIG_LIMIT + 1) ~= bytes then
        return false, "Settings write failed; previous copy retained"
    end
    CONFIG_STATE.record = {sequence = sequence, payload = payload,
        explicitHold = (tag=="GD7" or tag=="GD8") and widget.flowHoldSeconds or nil}
    widget.configPayload, widget.configPath = payload, path
    print("GasDeck settings saved: " .. path)
    return true
end


SourcePersistence.prefix="gs"
-- SPDX-License-Identifier: MIT
-- Model-local, confirmation-only source recovery. No battery, counter or session data.
do
    local live=setmetatable({},{__mode="k"})
    local function single(w,key)
        if not key or key~=w.configKey or not live[w] then return false end
        for other in pairs(live) do
            if other~=w and not other.destroyed and other.configKey==key then return false end
        end
        return true
    end
    local function describe(s)
        local c,m,o,n,u=s:category(),s:member(),s:options(),s:name(),s:unit()
        if type(c)~="number" or c==CATEGORY_NONE or type(m)~="number" or type(n)~="string" or n=="" then return end
        if c==CATEGORY_TELEMETRY_SENSOR and type(u)~="number" then return end
        return string.format("%d,%d,%d,%d,%s",c,m,o or 0,u or -1,identityHex(n)),n
    end
    local function path(key)
        return string.format("/scripts/%s%08x",SourcePersistence.prefix,digest(key))
    end
    local function newest(key,reading)
        local id,base,best=identityHex(key),path(key)
        for _,suffix in ipairs({"a.cfg","b.cfg"}) do
            local bytes=header(base..suffix,8193)
            if bytes then
                local body,sum=bytes:match("^(.*|)(%d+)\n$")
                local who,seq,list
                if body and digest(body)==tonumber(sum) then
                    who,seq,list=body:match("^SB1|(%x+)|(%d+)|([%x,;%-]*)|$")
                end
                if reading and not who then return nil,"Invalid source backup" end
                if who and who~=id then return nil,"Model identity mismatch" end
                if seq and (not best or tonumber(seq)>best.seq) then
                    best={seq=tonumber(seq),list=list,slot=suffix}
                end
            end
        end
        return best
    end
    local function save(w,key)
        local items={}
        for i,k in ipairs(SOURCE_KEYS) do
            local s=SourcePersistence.value(w,k,w[k],key)
            if s then
                local ok,item=pcall(describe,s)
                -- Never turn an unavailable reference into an explicit deletion.
                if not ok or not item then return false end
                items[i]=item
            else items[i]="" end
        end
        local list=table.concat(items,";")
        local last,problem=newest(key)
        if problem then return false end
        if (last and last.list==list) or (not last and not list:find("%d")) then return true end
        local seq=last and last.seq+1 or 1
        local body="SB1|"..identityHex(key).."|"..seq.."|"..list.."|"
        local bytes=body..digest(body).."\n"
        if #bytes>8192 or modelKey()~=key or not single(w,key) then return false end
        local target=path(key)..(last and last.slot=="a.cfg" and "b.cfg" or "a.cfg")
        local file=io.open(target,"w")
        if not file then return false end
        local ok=pcall(io.write,file,bytes)
        local closed=pcall(io.close,file)
        return ok and closed and header(target,8193)==bytes
    end
    function SourcePersistence.track(w)
        live[w]=true
        w.sourceEmpty=true
        w.initialTimer=w.timerSource
    end
    function SourcePersistence.loaded(w,empty,supported)
        w.sourceEdited,w.sourceNext,w.sourceAttempts=nil,nil,0
        w.sourceEmpty,w.sourceLocked=empty,not supported
        w.sourcePending=supported and not empty or nil
    end
    function SourcePersistence.queue(w)
        if not w.sourceLocked and (not w.sourceEmpty or w.sourceEdited) then
            w.sourcePending,w.sourceEmpty,w.sourceAttempts,w.sourceNext=true,false,0,nil
        end
    end
    function SourcePersistence.copy(w,key,now)
        if not w.sourcePending or not single(w,key) then return end
        if w.sourceNext and now<w.sourceNext and now>=w.sourceNext-10 then return end
        local ok,done=pcall(save,w,key)
        if ok and done then w.sourcePending,w.sourceProblem=nil,nil
        else
            w.sourceProblem="Source backup not updated"
            w.sourceAttempts=(w.sourceAttempts or 0)+1
            if w.sourceAttempts>=3 then w.sourcePending=nil else w.sourceNext=now+5*w.sourceAttempts end
        end
    end
    local function recover(w,key)
        if not w.sourceEmpty or w.sourceEdited or w.sourceLocked or not single(w,key) then return end
        for _,k in ipairs(SOURCE_KEYS) do
            if w[k] and not (k=="timerSource" and w[k]==w.initialTimer) then return end
        end
        local backup=newest(key,true)
        if not backup then return end
        local fields,names,count,index={}, {},0,0
        for item in (backup.list..";"):gmatch("([^;]*);") do
            index=index+1
            local k=SOURCE_KEYS[index]
            if not k then return end
            if item~="" then
                if SourcePersistence.prefix=="gs" and k=="armSource" then return end
                local c,m,o=item:match("^(%-?%d+),(%-?%d+),(%-?%d+),")
                if not c then return end
                local ok,s=pcall(system.getSource,{category=tonumber(c),member=tonumber(m),options=tonumber(o)})
                if ok and s then
                    local valid,identity,name=pcall(describe,s)
                    if valid and identity==item then
                        fields[k]=s;count=count+1
                        if count<=3 then names[count]=name end
                    end
                end
            end
        end
        if index==#SOURCE_KEYS and count>0 then return fields,count,table.concat(names,", "),backup.list end
    end
    function SourcePersistence.offer(w,key,panel,current,note,apply)
        if not single(w,key) then note("Source copy needs one widget per model.");return end
        if w.sourceProblem then note(w.sourceProblem) end
        local fields,count,names,list=recover(w,key)
        if not fields or not current() then return end
        form.addButton(form.addLine("Source backup ("..count..")",panel),nil,{text="Review...",press=function()
            if not current() or w.sourceEdited then return end
            FormLifecycle.openDialog({title="Restore matching sources?",
                message="Restore "..count.." checked selections including "..names.."? Check all fields before flying.",
                buttons={{label="Cancel",action=function() return true end},
                    {label="Restore",action=function()
                        if not current() then return true end
                        local latest,n,_,check=recover(w,key)
                        if latest and n==count and check==list and current() then
                            for k in pairs(fields) do if not latest[k] then return true end end
                            w.sourceEdited=true
                            apply(latest)
                        end
                        return true
                    end}}})
        end})
    end
end

local function read(widget)
    if not validWidget(widget) then return end
    widget.configPending=nil -- read() performs the complete load below
    widget.displayStyle=1 -- absence of a supported display setting always means Deck
    widget.rx1Smart,widget.rx2Smart=nil,nil
    widget.navigation = nil
    DisplayControl.clear(widget)
    local version=storage.read("v")
    if version=="GD1" then
        -- Retain the legacy fallback if only the source block survived.
        -- initializeConfig below reads both methods from either saved copy.
        widget.rx1Method,widget.rx2Method,widget.fuelMethod=1,1,1
        local raw={}
        for index,key in ipairs(SOURCE_KEYS) do raw[key]=storage.read("s"..index) end
        local values,retained=SourcePersistence.decode(raw,restoreSource)
        for _,key in ipairs(SOURCE_KEYS) do widget[key]=values[key] end
        widget.sourceFallback,widget.sourceReadModel=retained,modelKey()
    end
    widget.ignitionSource=selectedSource(widget.ignitionSource)
    widget.armSource=nil -- reserved source slot, never a second flight gate
    SourcePersistence.selected(widget,"armSource")
    initializeConfig(widget)
    widget.signalMaximum=math.max(widget.signalMinimum+1,widget.signalMaximum)
    widget.throttleMaximum=math.max(widget.throttleMinimum+1,widget.throttleMaximum)
    widget.fuelLoaded=math.min(widget.fuelLoaded,widget.tankCapacity)
    widget.imageDirty,widget.fontDirty,widget.nextPoll,widget.refresh=true,true,0,true
    widget.fuelState=nil -- integrated fuel is deliberately unknown after module restart
    SourcePersistence.loaded(widget,version==nil,version==nil or version=="GD1")
end
local function write(widget)
    if not validWidget(widget) then return end
    ensureConfig(widget)
    local ok,problem=configSave(widget)
    widget.configError=not ok and problem or nil
    if not ok then print("GasDeck settings NOT saved: "..tostring(problem)) end
    local sourceModel=modelKey()
    storage.write("v","GD1")
    for index,key in ipairs(SOURCE_KEYS) do storage.write("s"..index,SourcePersistence.value(widget,key,widget[key],sourceModel) or "") end
    if ok and sourceModel==widget.configKey then SourcePersistence.queue(widget) end
end




-- Source names and canonical units remain available without a live reading.



local function rfLimits(widget,unit,channel)
    local prefix=channel==1 and "rf" or "rf"..channel
    local profile=widget["rf"..channel.."Profile"]
    local warning,critical
    if unit=="%" then
        warning,critical=widget[prefix.."WarnPercent"],widget[prefix.."CriticalPercent"]
        if profile~=3 then warning,critical=95,50 end
    else
        warning,critical=widget[prefix.."WarnDB"],widget[prefix.."CriticalDB"]
        if profile==1 then warning,critical=35,32 elseif profile==2 then warning,critical=45,42 end
    end
    return unit=="%" and 0 or widget.signalMinimum,unit=="%" and 100 or widget.signalMaximum,
        warning,critical,profile==1 and "ACCESS/TD/TW" or profile==2 and "ACCST" or "Custom"
end
-- ETHOS uses io.read(handle, byteCount), not the standard Lua file:read().
-- Only resource changes perform file I/O; no file is left open on an error.
local function integer(bytes, offset, count, little)
    if not bytes or offset + count - 1 > #bytes then return nil end
    local value = 0
    for index = 0, count - 1 do
        local position = little and offset + count - 1 - index or offset + index
        value = value * 256 + bytes:byte(position)
    end
    return value
end

local function imagePath(name)
    if type(name) ~= "string" then return "" end
    name = name:gsub("\\", "/")
    if name == "" or name:sub(-1) == "/" or name:find("..", 1, true) then return "" end
    name = name:gsub("^BITMAPS:/", "/bitmaps/")
    if not name:find("/", 1, true) and not name:find(":", 1, true) then
        name = "/bitmaps/models/" .. name
    end
    return name
end

local function imageSize(bytes)
    if not bytes then return nil, nil, "Image file unavailable" end
    if bytes:sub(1, 8) == "\137PNG\r\n\26\n" and bytes:sub(13, 16) == "IHDR" then
        local depth, kind = bytes:byte(25), bytes:byte(26)
        if depth ~= 8 or (kind ~= 2 and kind ~= 6) then
            return nil, nil, "Use 8-bit RGB/RGBA PNG"
        end
        return integer(bytes, 17, 4), integer(bytes, 21, 4)
    elseif bytes:sub(1, 2) == "BM" then
        local height = integer(bytes, 23, 4, true)
        -- Top-down BITMAPV4 files stalled this simulator's native decoder.
        if height and height >= 2147483648 then
            return nil, nil, "Top-down BMP not supported; use PNG"
        end
        return integer(bytes, 19, 4, true), height
    elseif bytes:sub(1, 2) == "\255\216" then
        -- Bounded JPEG SOF search. Refuse unusual headers instead of a blind allocation.
        local position = 3
        while position + 8 <= #bytes do
            if bytes:byte(position) ~= 255 then return nil, nil, "Invalid JPEG header" end
            local marker = bytes:byte(position + 1)
            if marker == 255 then position = position + 1
            elseif marker == 216 or marker == 1 or (marker >= 208 and marker <= 215) then
                position = position + 2
            else
                local length = integer(bytes, position + 2, 2)
                if not length or length < 2 then break end
                if marker >= 192 and marker <= 207 and marker ~= 196 and marker ~= 200 and marker ~= 204 then
                    return integer(bytes, position + 7, 2), integer(bytes, position + 5, 2)
                end
                if marker == 218 or marker == 217 then break end
                position = position + length + 2
            end
        end
        return nil, nil, "JPEG header too long; use PNG"
    end
    return nil, nil, "Unsupported image header"
end

local function collectResources()
    if type(collectgarbage) == "function" then pcall(collectgarbage, "collect") end
end

local function memory()
    local ok, result = pcall(system.getMemoryUsage)
    if ok and type(result) == "table" then return result end
    return {}
end

local function updateResources(widget)
    local requested = widget.imageName
    if widget.imageMode == 1 then
        local ok, name = pcall(model.bitmap)
        requested = ok and name or ""
    elseif widget.imageMode == 3 then requested = "" end
    local path = imagePath(requested)
    if widget.loadedImagePath ~= path then widget.imageDirty = true end
    -- A full collection walks the whole shared Lua heap, including other apps.
    -- Run it at most once here, and only when a bitmap or font is released or loaded.
    local collected = false
    if widget.imageDirty then
        DisplayControl.clear(widget)
        local released = widget.modelImage ~= nil
        widget.modelImage, widget.imageError, widget.imagePixels = nil, nil, 0
        widget.imageDirty, widget.loadedImagePath = false, path
        widget.refresh = true
        if released or (path ~= "" and not BITMAP_CACHE[path]) then collectResources(); collected = true end
        if path ~= "" then
            local width, height, problem = imageSize(header(path, 4096))
            if not width or not height or width < 1 or height < 1 then
                widget.imageError = problem or "Invalid image dimensions"
            elseif width > 800 or height > 480 or width * height > MAX_IMAGE_PIXELS then
                widget.imageError = "Max 160k pixels; try 290x191"
            else
                widget.imagePixels, widget.imageWidth, widget.imageHeight = width * height, width, height
                widget.modelImage = BITMAP_CACHE[path]
                if not widget.modelImage then
                    local available = memory().luaBitmapsRamAvailable
                    -- Allow for transparency/decoder overhead and leave a reserve.
                    if finite(available) and available < width * height * 4 + BITMAP_RESERVE then
                        widget.imageError = "Not enough bitmap memory"
                    else
                        local ok, bitmap = pcall(lcd.loadBitmap, path, false)
                        if ok and bitmap then
                            widget.modelImage, BITMAP_CACHE[path] = bitmap, bitmap
                        else widget.imageError = "Image could not be decoded" end
                    end
                end
            end
            if widget.imageError then print("GasDeck: " .. widget.imageError .. " [" .. path .. "]") end
        end
    end
    if widget.fontDirty then
        DisplayControl.clear(widget)
        local released = widget.valueFont ~= nil
        widget.valueFont, widget.fontDirty = nil, false
        if not collected and (released or widget.fontPath ~= "") then collectResources() end
        if widget.fontPath ~= "" then
            local available = memory().luaRamAvailable
            if not finite(available) or available > 131072 then
                local ok, font = pcall(lcd.loadFont, widget.fontPath)
                if ok and finite(font) then widget.valueFont = font end
            end
        end
    end
end

local function normalizeAudioFolder(folder)
    folder = type(folder) == "string" and folder or ""
    folder = folder:gsub("\\", "/"):gsub("/+$", "")
    if folder == "" then return "/audio" end
    if folder:sub(1, 1) ~= "/" and not folder:match("^%a+:") then folder = "/" .. folder end
    return folder
end

local function audioPath(folder, filename)
    if type(filename) ~= "string" or filename == "" then return "" end
    filename = filename:gsub("\\", "/")
    local path = filename
    if filename:sub(1, 1) ~= "/" and not filename:match("^%a+:") then
        path = normalizeAudioFolder(folder) .. "/" .. filename
    end
    if not path:lower():match("%.wav$") then path = path .. ".wav" end
    return path
end

local function audioInfo(path)
    local bytes = header(path, 4096)
    if not bytes or bytes:sub(1, 4) ~= "RIFF" or bytes:sub(9, 12) ~= "WAVE" then return nil end
    local position, rate, valid = 13, nil, false
    while position + 7 <= #bytes do
        local kind = bytes:sub(position, position + 3)
        local length = integer(bytes, position + 4, 4, true)
        if not length then return nil end
        if kind == "fmt " and length >= 16 then
            valid = integer(bytes, position + 8, 2, true) == 1
                and integer(bytes, position + 10, 2, true) == 1
                and integer(bytes, position + 12, 4, true) == 32000
                and integer(bytes, position + 22, 2, true) == 16
            rate = integer(bytes, position + 16, 4, true)
        elseif kind == "data" then
            if valid and rate == 64000 and length > 0 then return length / rate end
            return nil
        end
        position = position + 8 + length + length % 2
    end
end


local function switchOn(source)
    local category
    source, category = selectedSource(source)
    if not source then return false end
    -- Always on is unconditional, not a positive analog value.
    if CATEGORY_ALWAYS_ON ~= nil and category == CATEGORY_ALWAYS_ON then return true, true end
    local ok, value = pcall(DeckCore.readValue, source)
    if not ok then return false, nil end
    -- Generic state() is validity for some sources: valid does not imply ON.
    return value == true or (finite(value) and value > 0), value
end

local function throttlePercent(widget)
    local value = sample(widget.throttleSource, "control")
    if value == nil then return nil end
    return clamp((value - widget.throttleMinimum) * 100
        / math.max(1, widget.throttleMaximum - widget.throttleMinimum), 0, 100), value
end

local function counterRecord(session, bytes)
    if not bytes then return nil end
    local identity, sequence, count, check = bytes:match("^GD2|(%x+)|(%d+)|(%d+)|(%d+)\n$")
    if not identity then return nil end
    local body = "GD2|" .. identity .. "|" .. sequence .. "|" .. count .. "|"
    if tonumber(check) ~= digest(body) then return nil end
    if identity ~= session.identity then session.storeBlocked = true; return nil end
    sequence, count = tonumber(sequence), tonumber(count)
    if not sequence or sequence > 1000000000 or not count or count > 999999 then return nil end
    return {sequence = sequence, count = count}
end

local function newSession(key)
    local session = {key = key, identity = identityHex(key), count = 0, sequence = 0,
        revision = 0, retryAt = 0, attempts = 0}
    session.basePath = "/scripts/gd" .. string.format("%08x", digest(key))
    local aBytes, bBytes = header(session.basePath .. "a.dat", 1024), header(session.basePath .. "b.dat", 1024)
    local a, b = counterRecord(session, aBytes), counterRecord(session, bBytes)
    local latest = a
    if b and (not a or b.sequence > a.sequence) then latest = b end
    if latest then session.count, session.sequence = latest.count, latest.sequence
    elseif aBytes or bBytes then session.storeBlocked = true end
    if session.storeBlocked then session.error = "Counter file invalid" end
    return session
end

-- Two alternating, checked slots retain the last valid count across an interrupted
-- write/reset. Only the tiny counter is persisted; all graphs and stats stay in RAM.
local function saveCounter(session)
    if session.storeBlocked then return false end
    local sequence = session.sequence + 1
    local body = "GD2|" .. session.identity .. "|" .. sequence .. "|" .. session.count .. "|"
    local bytes = body .. digest(body) .. "\n"
    local path = session.basePath .. (sequence % 2 == 1 and "a.dat" or "b.dat")
    local ok, handle = pcall(io.open, path, "w")
    if not ok or not handle then session.error = "Counter save failed"; return false end
    local wrote = pcall(io.write, handle, bytes)
    local closed = pcall(io.close, handle)
    if wrote and closed and header(path, 1024) == bytes then
        session.sequence, session.error, session.pending = sequence, nil, false
        return true
    end
    session.error = "Counter save failed"
    return false
end


local function minimum(a,b)
    if a==nil then return b end
    if b==nil then return a end
    return math.min(a,b)
end
local function positive(value)
    return value and value>0 and value or nil
end
local function unitLabel(source)
    local ok,unit=pcall(DeckCore.readStringUnit,source)
    return ok and type(unit)=="string" and unit:lower():gsub("%s","") or ""
end
-- ETHOS source:value() already applies its decimal precision. Never divide again.
local function volumeReading(source,mode)
    local value=sample(source)
    if not value or value<0 then return nil end
    local unit=unitLabel(source)
    if mode==2 or (mode==1 and unit=="ml") then return value end
    if mode==3 or (mode==1 and (unit=="l" or unit=="litre")) then return value*1000 end
end
local function flowReading(source,mode)
    local value=sample(source)
    if not value or value<0 then return nil end
    local unit=unitLabel(source)
    if mode==2 or (mode==1 and (unit=="ml/m" or unit=="ml/min" or unit=="ml/minute")) then return value end
    if mode==3 or (mode==1 and (unit=="l/m" or unit=="l/min")) then return value*1000 end
    if mode==4 or (mode==1 and unit=="ml/s") then return value*60 end
end
-- Telemetry age is in milliseconds. A cached value within one normal
-- reporting interval can be displayed, but cannot move the hold deadline.
local function flowTime(source,clock)
    if source:state()~=true then return end
    if source:category()~=CATEGORY_TELEMETRY_SENSOR then return clock end
    local age=source:age()
    if finite(age) and age>=0 and age<=1000 then return clock-age/1000 end
end
local function readFlow(widget,clock)
    local rate=flowReading(widget.flowSource,widget.flowUnit)
    if not finite(rate) then return end
    if widget.fuelMethod~=2 then return rate end
    local ok,stamp=pcall(flowTime,widget.flowSource,clock)
    if ok and stamp then return rate,stamp end
end
local function temperatureReading(source)
    local value=sample(source)
    if value==nil then return nil end
    local unit=unitLabel(source):gsub("[^a-z]","")
    if unit=="c" or unit=="celsius" then return value end
    if unit=="f" or unit=="fahrenheit" then return (value-32)*5/9 end
end
local function percentReading(source)
    return sample(source, "percent")
end
local function ignitionReading(widget)
    local source,category=selectedSource(widget.ignitionSource)
    if not source then return nil,"NOT SET" end
    if CATEGORY_ALWAYS_ON~=nil and category==CATEGORY_ALWAYS_ON then return true,"CMD",true end
    local value=sample(source,"control")
    if value==nil then return nil,category==CATEGORY_TELEMETRY_SENSOR and "SENSOR" or "CMD" end
    return value>widget.ignitionThreshold,category==CATEGORY_TELEMETRY_SENSOR and "SENSOR" or "CMD",value
end
local function smartGround(w,on,kind)
    if on==nil then return false,"CHECK IGNITION" end
    local _,category=selectedSource(w.ignitionSource)
    if category==nil or (kind=="SENSOR" and not SmartFuel.fresh(w.ignitionSource,3)) then
        return false,"CHECK IGNITION"
    end
    if on~=false then return false,"IGNITION ON" end
    return true
end
-- Use only the three dedicated inputs for this pack. A TD18 combined
-- current or consumption measurement belongs exclusively in RX TOTAL.
local function sensorName(source) return source:name() end
-- Reject explicit labels as a second line of defence. Only the installer
-- can verify the physical wiring of an otherwise generic voltage sensor.
local function unsuitableInput(source,voltage)
    if not source then return false end
    local ok,label=pcall(sensorName,source)
    if not ok or type(label)~="string" then return false end
    label=label:lower():gsub("[^%w]","")
    if voltage then return label:find("bec",1,true) or (label:find("regulated",1,true) and not label:find("unregulated",1,true)) end
    return label:find("rxtotal",1,true) or label:find("totalrx",1,true)
end
local function smartArgs(w,prefix,a,key,ground,idleStatus)
    local other=prefix=="rx1" and "rx2" or "rx1"
    a.model,a.ground,a.idleStatus=key,ground,idleStatus
    a.warn,a.critical=w.smartWarn,w.smartCritical
    a.cells,a.capacity=w[prefix.."Cells"],w[prefix.."Capacity"]
    a.chemistry=w[prefix.."Chemistry"]==1 and 1 or nil
    a.voltageSource,a.currentSource,a.consumptionSource=w[prefix.."Source"],w[prefix.."CurrentSource"],w[prefix.."UsedSource"]
    local same=SmartFuel.sameSource
    local problem
    if not rxConfigured(w,prefix) then problem="SET PACK"
    elseif key~=w.configKey then problem="CHECK MODEL"
    elseif same(a.voltageSource,w[other.."Source"]) or unsuitableInput(a.voltageSource,true) then problem="PACK V ONLY"
    elseif same(a.currentSource,w.currentSource) or same(a.currentSource,w[other.."CurrentSource"])
        or unsuitableInput(a.currentSource) then problem="SHARED A"
    elseif same(a.consumptionSource,w.consumptionSource) or same(a.consumptionSource,w[other.."UsedSource"])
        or unsuitableInput(a.consumptionSource) then problem="SHARED mAh" end
    a.valid,a.problem=not problem,problem
    return a
end
-- A live reading of 1 V or less is a dead or unplugged pack, also while the mAh
-- count or a % sensor still shows charge. Smart Fuel uses the same limit.
local function deadPack(widget,data,prefix,voltage,clock)
    local slot=prefix.."Dead"
    if not widget.preview and rxConfigured(widget,prefix)
        and belowLimit(widget,slot,voltage,1,0,5,clock) then data[slot],data.rxLow=true,true end
end
local function rxBattery(widget,data,index,clock,key)
    local prefix="rx"..index
    if widget[prefix.."Method"]==4 and not widget.preview then
        local pack=widget[prefix.."Smart"]
        if not pack then
            pack={state={},args={delay=10,fresh=3}}
            widget[prefix.."Smart"]=pack
        end
        local args=smartArgs(widget,prefix,pack.args,key,data.smartGround,data.smartIdleStatus)
        if not validPoll(widget) or widget[prefix.."Smart"]~=pack then return end
        local s=SmartFuel.update(pack.state,clock,args)
        if not validPoll(widget) or widget[prefix.."Smart"]~=pack then return end
        -- Keep the independent RX voltage and flight power gate available
        -- even when the capacity estimate is blocked.
        data[prefix],data[prefix.."Used"],data[prefix.."Current"]=s.voltage,s.used,s.current
        data[prefix.."Percent"],data[prefix.."Estimated"]=s.percent,true
        data[prefix.."Remaining"],data[prefix.."Status"]=s.remaining,s.status
        data[prefix.."Band"]=s.band
        if s.reason=="setup" then data[prefix.."Status"]=rxConfigured(widget,prefix) and "LIPO ONLY" or "SET PACK" end
        if s.percent and s.percent<=widget.rxReserve and widget.alarmEstimate then data.rxLow=true end
        deadPack(widget,data,prefix,s.voltage,clock)
        return
    end
    widget[prefix.."Smart"]=nil
    local voltage=sample(widget[prefix.."Source"],"voltage")
    if voltage and voltage<0 then voltage=nil end
    local used=sample(widget[prefix.."UsedSource"],"capacity")
    local current=sample(widget[prefix.."CurrentSource"],"current")
    local percent,estimated
    local configured=rxConfigured(widget,prefix)
    if configured and widget[prefix.."Method"]==2 then percent=percentReading(widget[prefix.."PercentSource"]) end
    if not validPoll(widget) then return end
    if used and used<0 then used=nil end
    local trustedUsed,reset=used,false
    if configured and not widget.preview then
        trustedUsed,reset=DeckCore.batteryUsed(widget,prefix,widget[prefix.."UsedSource"],
            widget[prefix.."Source"],positive(voltage),used,widget[prefix.."Capacity"],clock,key)
        if not validPoll(widget) then return end
    end
    data[prefix.."CounterReset"]=reset
    if not configured then
        if not widget.preview and (widget[prefix.."Source"] or widget[prefix.."UsedSource"]
            or widget[prefix.."PercentSource"]) then data[prefix.."Status"]="SET PACK" end
    elseif widget[prefix.."Method"]==1 then
        percent=trustedUsed and clamp((widget[prefix.."Capacity"]-trustedUsed)*100/widget[prefix.."Capacity"],0,100) or nil
    elseif widget[prefix.."Method"]==3 then
        local chemistry=TYPES[widget[prefix.."Chemistry"]]
        percent=voltage and clamp((voltage/widget[prefix.."Cells"]-chemistry.empty)
            *100/(chemistry.full-chemistry.empty),0,100) or nil
        estimated=true
    end
    if percent~=nil then percent=round(percent) end -- color/alert agree with displayed integer %
    data[prefix],data[prefix.."Used"],data[prefix.."Percent"],data[prefix.."Estimated"]=voltage,used,percent,estimated
    data[prefix.."Current"]=current
    deadPack(widget,data,prefix,voltage,clock)
    if estimated and not widget.preview then
        -- Servo load pulls the voltage down for a moment, so an estimate must stay low.
        if belowLimit(widget,prefix,percent,widget.rxReserve,2,5,clock) and widget.alarmEstimate then data.rxLow=true end
    elseif percent and percent<=widget.rxReserve then data.rxLow=true end
end
-- 2 when a temperature shown is at its critical limit, 1 at its warning limit.
local function engineHeat(widget,data,clock)
    local level
    for index=1,widget.tempCount do
        local keys,value=TEMP_LIMITS[index],data["temp"..index]
        value=value and -value
        local warm=belowLimit(widget,keys[1],value,-widget[keys[1]],3,2,clock)
        if belowLimit(widget,keys[2],value,-widget[keys[2]],3,2,clock) then level=2
        elseif warm then level=level or 1 end
    end
    return level
end
local function fuelSignature(widget,key,baseline)
    -- Changing a separate flow readout cannot clear a latched tank-counter reset.
    local flow=widget.fuelMethod==2 and tostring(widget.flowSource) or ""
    return table.concat({key or "",widget.fuelMethod,flow,tostring(widget.fuelUsedSource),
        tostring(widget.fuelRemainingSource),widget.tankCapacity,widget.fuelLoaded,baseline or widget.fuelBaselineCenti,
        widget.flowUnit,widget.volumeUnit,widget.flowCorrection},"|")
end
-- clock is the end of the interval already billed. freshAt is the time of
-- the most recent measured rate. Advancing one must not advance the other.
local function integratedLevel(w,state,data,clock,stamp)
    data.fuelEstimated=true
    if not state.primed then data.fuelNote="REFUEL TO START ESTIMATE";return end
    local rate=data.flow
    if not state.clock then
        if not rate then data.fuelNote="REFUEL SET: WAITING FOR FLOW";return end
        state.clock,state.freshAt,state.previousFlow=clock,stamp,rate
    end
    if not state.uncertain then
        local dt=clock-state.clock
        local limit=w.flowHoldSeconds
        -- Allow for timer quantisation when comparing two readings of the same packet.
        local newer=stamp and stamp>state.freshAt+0.01
        if stamp and (stamp<state.freshAt-0.01 or (state.holding and not newer)) then
            rate,data.flow=nil,nil
        end
        local missing=rate==nil
        local bridge=missing or state.holding or dt>2
        local elapsed=clock-state.freshAt
        local deadline=state.freshAt+limit
        local expired=dt<0 or (limit==0 and bridge)
            or (limit>0 and elapsed>limit+0.000001)
        local seconds=dt
        if expired then
            -- Stop at the deadline even when wakeup itself was delayed.
            seconds=math.max(0,math.min(clock,deadline)-state.clock)
            state.uncertain=true
        end
        -- The returning rate starts a new interval. Never interpolate it
        -- backwards across missing samples or charge a held interval twice.
        local average=state.previousFlow
        if not bridge and not expired and newer then average=(average+rate)/2 end
        state.used=state.used+average*seconds/60*w.flowCorrection/100
        state.lastKnown=clamp(w.fuelLoaded-state.used,0,w.tankCapacity)
        state.clock=clock
        if not expired then
            if missing then
                data.flowHold=math.min(limit,math.max(1,math.ceil(elapsed-0.000001)))
                data.fuelNote="FLOW HOLD "..data.flowHold.."s"
            else
                if bridge then data.flowResumed=true end
                if newer then state.freshAt,state.previousFlow=stamp,rate end
                data.fuelNote="INTEGRATED FLOW / EST"
            end
            state.holding=missing
            return state.lastKnown
        end
    end
    data.fuelUncertain,data.fuelNote=true,"FLOW GAP"
    data.fuelLastPercent=state.lastKnown/w.tankCapacity*100
end
local function updateFuel(widget,data,clock,key)
    local flow,stamp=readFlow(widget,clock)
    local used,remaining,percent
    if widget.fuelMethod==1 then used=volumeReading(widget.fuelUsedSource,widget.volumeUnit)
    elseif widget.fuelMethod==3 then remaining=volumeReading(widget.fuelRemainingSource,widget.volumeUnit)
    elseif widget.fuelMethod==4 then percent=percentReading(widget.fuelRemainingSource) end
    if not validPoll(widget) then return end
    local signature=fuelSignature(widget,key)
    if not validPoll(widget) then return end
    local state=widget.fuelState
    if not state or state.signature~=signature then
        state={signature=signature,used=0,primed=false}
        widget.fuelState=state
    end
    data.fuelSignature=signature
    data.flow=flow
    if widget.fuelMethod==1 then
        if widget.fuelBaselineCenti<0 and used~=nil then
            -- Offline confirmation cannot know the cumulative counter. Start at
            -- its first valid reading; do not subtract an old tank's baseline.
            local baseline=round(used*100)
            local nextSignature=fuelSignature(widget,key,baseline)
            if not validPoll(widget) then return end
            widget.fuelBaselineCenti=baseline
            state.signature=nextSignature
            data.fuelSignature=state.signature
            pcall(model.dirty)
            if not validPoll(widget) then return end
        end
        local baseline=widget.fuelBaselineCenti/100
        if baseline>=0 and used~=nil then
            -- A counter reset is not evidence of a refilled tank.
            if used+0.5<baseline or (state.previousUsed and used+0.5<state.previousUsed) then state.uncertain=true end
            state.previousUsed=used
            if not state.uncertain then remaining=clamp(widget.fuelLoaded-math.max(0,used-baseline),0,widget.tankCapacity) end
        end
        data.fuelNote=baseline<0 and "REFUEL SET: WAITING FOR SENSOR"
            or state.uncertain and "COUNTER RESET: REFUEL" or "CAPACITY - USED / EST"
        data.fuelEstimated=true
    elseif widget.fuelMethod==2 then
        remaining=integratedLevel(widget,state,data,clock,stamp)
    elseif widget.fuelMethod==3 then
        if remaining and remaining>widget.tankCapacity then remaining=nil end
        data.fuelNote="REMAINING VOLUME SENSOR"
    else
        remaining=percent and widget.tankCapacity*percent/100 or nil
        data.fuelNote="REMAINING PERCENT SENSOR"
    end
    if remaining~=nil then state.lastKnown=remaining end
    data.fuelRemaining,data.fuelLastKnown=remaining,state.lastKnown
    data.fuelPercent=remaining and remaining/widget.tankCapacity*100 or nil
    data.fuelLow=data.fuelPercent~=nil and data.fuelPercent<=widget.fuelWarning
end
local function graphSample(flight,clock,data)
    local history=flight.history
    for channel=1,flight.rfCount do
        local value=data["graph"..channel]
        history["low"..channel]=minimum(history["low"..channel],value)
        history["gap"..channel]=history["gap"..channel] or value==nil
    end
    if clock<history.next then return false end
    if history.count==HISTORY_POINTS then
        for channel=1,flight.rfCount do
            local values,gaps=history["rf"..channel],history["missing"..channel]
            for index=1,HISTORY_POINTS/2 do
                local a,b=index*2-1,index*2
                values[index]=minimum(values[a],values[b]);gaps[index]=gaps[a] or gaps[b]
            end
            for index=HISTORY_POINTS/2+1,HISTORY_POINTS do values[index],gaps[index]=nil,nil end
        end
        for index=1,HISTORY_POINTS/2 do history.times[index]=history.times[index*2] end
        for index=HISTORY_POINTS/2+1,HISTORY_POINTS do history.times[index]=nil end
        history.count,history.interval=HISTORY_POINTS/2,history.interval*2
        history.compaction=(history.compaction or 0)+1
    end
    local index=history.count+1
    history.count=index
    for channel=1,flight.rfCount do
        history["rf"..channel][index]=history["low"..channel]
        history["missing"..channel][index]=history["gap"..channel]
        history["low"..channel],history["gap"..channel]=nil,false
    end
    history.times[index]=clock-flight.started
    history.next,history.revision=clock+history.interval,(history.revision or 0)+1
    return true
end
local function completeFlight(session,clock,manual)
    local flight=session and session.current
    if not flight then return end
    flight.elapsed,flight.running=clock-flight.started,false
    if flight.counted then
        session.last=flight
        session.completedSerial=(session.completedSerial or 0)+1
        session.completedAt=clock
        session.completedManually=manual==true
    end
    session.current,session.revision=nil,session.revision+1
end
local function safeGroundAction(widget)
    if widget.preview then return false,"Exit preview before changing live state." end
    if not selectedSource(widget.ignitionSource) then return false,"Select a valid ignition source first." end
    local on=ignitionReading(widget)
    if on~=false then return false,"Confirm ignition OFF with valid source first." end
    return true
end
local function acceptRxCounters(widget)
    local safe, problem = safeGroundAction(widget)
    if not safe then return false, problem end
    widget.batteryStates, widget.nextPoll, widget.refresh = nil, 0, true
    return true
end
local function refuelAllowed(widget)
    if widget.preview then return false,"Exit preview before changing live state." end
    local key=modelKey()
    if not validWidget(widget) then return false,"Widget closed; reopen it before refuelling." end
    local session=FLIGHT_SESSION and FLIGHT_SESSION.key==key and FLIGHT_SESSION
    local flight=session and session.current
    if flight and flight.counted then
        -- A normal ignition-ON start creates an unqualified candidate, even at
        -- idle. Only a qualified flight with fresh live gates blocks refuelling.
        local owner=validWidget(session.owner) and session.owner or widget
        local revision=owner.changeRevision or 0
        local on=ignitionReading(owner)
        local throttle=throttlePercent(owner)
        local power
        if selectedSource(owner.powerSource) then power=positive(sample(owner.powerSource,"voltage"))
        else power=positive(sample(owner.rx1Source,"voltage")) or positive(sample(owner.rx2Source,"voltage")) end
        local gate=selectedSource(owner.airborneSource)
        local airborne=not gate or switchOn(gate)
        local finalKey=modelKey()
        if not validWidget(widget) or not validWidget(owner) or finalKey~=key
            or (owner.changeRevision or 0)~=revision or FLIGHT_SESSION~=session or session.current~=flight then
            return false,"Flight settings changed; confirm the refill again."
        end
        if on==true and throttle~=nil and power~=nil and airborne then
            return false,"Refuel unavailable during an active flight. Switch ignition OFF first."
        end
    end
    return true,nil,session
end
local function refuel(widget)
    local key,revision=modelKey(),widget.changeRevision or 0
    if not validWidget(widget) then return false,"Widget closed; reopen it before refuelling." end
    local signature=fuelSignature(widget,key)
    local safe,problem,session=refuelAllowed(widget)
    if not safe then return false,problem end
    local used=widget.fuelMethod==1 and volumeReading(widget.fuelUsedSource,widget.volumeUnit) or nil
    local flow,stamp=readFlow(widget,os.clock())
    safe,problem,session=refuelAllowed(widget)
    if not safe then return false,problem end
    local globalSession=FLIGHT_SESSION
    local flight=session and session.current
    local sessionRevision=session and session.revision
    local counted=flight and flight.counted
    local owner=session and session.owner
    local ownerRevision=validWidget(owner) and (owner.changeRevision or 0)
    local baseline=widget.fuelBaselineCenti
    if widget.fuelMethod==1 then baseline=used~=nil and round(used*100) or -1 end
    local nextSignature,clock=fuelSignature(widget,key,baseline),os.clock()
    local currentSignature=fuelSignature(widget,key)
    local finalKey=modelKey()
    if not validWidget(widget) then return false,"Widget closed; reopen it before refuelling." end
    if finalKey~=key or (widget.changeRevision or 0)~=revision or currentSignature~=signature then
        return false,"Fuel settings changed; confirm the refill again."
    end
    if FLIGHT_SESSION~=globalSession or (session and (session.current~=flight or session.revision~=sessionRevision
        or (flight and flight.counted~=counted) or session.owner~=owner
        or (ownerRevision and (not validWidget(owner) or (owner.changeRevision or 0)~=ownerRevision)))) then
        return false,"Flight settings changed; confirm the refill again."
    end
    if session then completeFlight(session,clock,true) end
    widget.autoLogDue=nil
    widget.fuelBaselineCenti=baseline
    widget.runtimeModel=key
    widget.fuelState={signature=nextSignature,used=0,primed=true,
        clock=flow~=nil and clock or nil,previousFlow=flow,freshAt=stamp}
    widget.lastFuelAlert,widget.nextPoll,widget.refresh=nil,0,true
    changed(widget,true)
    return true
end
local function updateFlight(widget,data,clock,key)
    data.throttlePercent,data.throttleRaw=throttlePercent(widget)
    -- Retain the internal armed alias; ignition is the only arm/flight gate.
    data.armed,data.armRaw=data.ignition==true,data.ignitionRaw
    local gate=selectedSource(widget.airborneSource)
    if gate then data.airborne,data.gateRaw=switchOn(gate)
    else data.airborne,data.gateOptional=true,true end
    if not validPoll(widget) then return end
    if not widget.logEnabled or widget.preview or not key then
        if FLIGHT_SESSION and FLIGHT_SESSION.owner==widget then
            FLIGHT_SESSION.owner,FLIGHT_SESSION.lastClock=nil,nil
            if FLIGHT_SESSION.current then FLIGHT_SESSION.current.running=false end
        end
        widget.flightSession=nil
        return
    end
    if not FLIGHT_SESSION or FLIGHT_SESSION.key~=key then
        local session=newSession(key)
        if not validPoll(widget) then return end
        FLIGHT_SESSION=session
    end
    if not validPoll(widget) then return end
    local session=FLIGHT_SESSION
    widget.flightSession=session
    -- Legacy replacement may omit Lua destroy. Retire only a non-polling owner.
    -- Pause at handoff so the missing interval cannot add flight time/counts.
    if session.owner and session.owner~=widget and finite(session.lastClock)
        and clock>=session.lastClock and clock-session.lastClock>2 then
        session.owner,session.lastClock=nil,nil
        if session.current then session.current.running=false end
    end
    if session.owner and session.owner~=widget then data.logState="Shared log";data.logCount=session.count;return end
    local dt=session.lastClock and clamp(clock-session.lastClock,0,1) or 0
    local ready=selectedSource(widget.ignitionSource)~=nil and data.ignition~=nil
        and data.throttlePercent~=nil and data.voltage~=nil
    if not validPoll(widget) then return end
    if ready and data.armed and data.airborne and not session.current then
        local flight={started=clock,duration=0,highTime=0,counted=false,rfCount=widget.rfCount,
            rpmCount=widget.rpmCount,tempCount=widget.tempCount,maxRPM={},maxTemp={},rpmSources={},tempSources={},
            fuelSignature=data.fuelSignature,startFuel=data.fuelRemaining,
            history={count=0,interval=1,next=clock+1,times={}}}
        for channel=1,flight.rfCount do
            local source=selectedSource(widget["graph"..channel.."Source"]) or selectedSource(widget["rssi"..channel.."Source"])
            flight["source"..channel]=source
            flight["name"..channel],flight["unit"..channel]=rfDetails(source,"RF"..channel)
            if not validPoll(widget) then return end
            flight.history["rf"..channel],flight.history["missing"..channel]={},{}
        end
        for index=1,4 do
            flight.rpmSources[index],flight.tempSources[index]=widget["rpm"..index.."Source"],widget["temp"..index.."Source"]
            flight["rpmName"..index]=sourceDetails(flight.rpmSources[index],"RPM "..index,"")
            flight["tempName"..index]=sourceDetails(flight.tempSources[index],"TEMP "..index,"")
            if not validPoll(widget) then return end
        end
        session.current=flight;dt=0
    end
    session.owner,session.lastClock=widget,clock
    local flight=session.current
    if flight then
        if data.voltage==nil then flight.lossSince=flight.lossSince or clock else flight.lossSince=nil end
        local running=data.armed and ready and data.airborne
        if running then
            local progress=flight.running and dt or 0
            flight.duration=flight.duration+progress
            if data.throttlePercent>=widget.throttleThreshold then flight.highTime=flight.highTime+progress end
            if not flight.counted and flight.duration>=widget.flightMinimum and flight.highTime>=widget.highThrottleSeconds then
                flight.counted=true;session.last=nil
                session.count=math.min(999999,session.count+1)
                session.pending,session.attempts,session.retryAt=true,0,clock
            end
        end
        -- Record active power/fuel/engine peaks through inspection pauses as well.
        for index=1,2 do
            local value=data["rx"..index]
            flight["minRX"..index]=minimum(flight["minRX"..index],value)
            if value then flight["maxRX"..index]=math.max(flight["maxRX"..index] or value,value) end
        end
        if data.current then flight.maxCurrent=math.max(flight.maxCurrent or 0,data.current) end
        if data.flow then flight.maxFlow=math.max(flight.maxFlow or 0,data.flow) end
        for index=1,4 do
            local rpm,temp=data["rpm"..index],data["temp"..index]
            if rpm then flight.maxRPM[index]=math.max(flight.maxRPM[index] or 0,rpm) end
            if temp and (not flight.maxTemp[index] or temp>flight.maxTemp[index]) then
                flight.maxTemp[index],flight["tempAt"..index]=temp,flight.duration
            end
        end
        if flight.fuelSignature==data.fuelSignature and data.fuelRemaining~=nil then
            flight.startFuel=flight.startFuel or data.fuelRemaining
            flight.fuelUsed=math.max(flight.fuelUsed or 0,flight.startFuel-data.fuelRemaining)
            flight.fuelRemaining=data.fuelRemaining
        elseif flight.fuelSignature~=data.fuelSignature then flight.fuelGap=true end
        if data.fuelRemaining==nil then flight.fuelGap=true end
        if data.flow~=nil then flight.hadFlow=true end
        if (data.flowHold or data.flowResumed) and not flight.holdingFlow then
            flight.flowHoldAt=flight.flowHoldAt or flight.duration
            flight.flowHolds=(flight.flowHolds or 0)+1
        end
        flight.holdingFlow=data.flowHold~=nil
        if not flight.flowGapAt and (data.fuelUncertain or (flight.hadFlow and data.flow==nil and not data.flowHold)) then
            flight.flowGapAt=flight.duration
        end
        if data.used then
            flight.startRXUsed=flight.startRXUsed or data.used
            flight.rxUsed=math.max(flight.rxUsed or 0,data.used-flight.startRXUsed)
        end
        flight.running=running
        for channel=1,flight.rfCount do flight["minRF"..channel]=minimum(flight["minRF"..channel],data["graph"..channel]) end
        if graphSample(flight,clock,data) then session.revision=session.revision+1 end
        -- OFF is a real engine stop. Missing feedback remains a pause; an
        -- unqualified warm-up is discarded without replacing the last log.
        if data.ignition==false or (flight.lossSince and clock-flight.lossSince>=widget.endDelay) then
            completeFlight(session,clock)
        end
    end
    if session.pending and clock>=session.retryAt and session.attempts<3 then
        session.attempts=session.attempts+1;saveCounter(session);session.retryAt=clock+5
    end
    flight=session.current
    data.logCount=session.count
    data.logShowingLast=session.last~=nil and (not flight or not flight.counted)
    data.logDuration=flight and flight.duration or 0
    data.logHighTime=flight and flight.highTime or 0
    data.logCounted=flight and flight.counted or false
    data.logLossTime=flight and flight.lossSince and clock-flight.lossSince or nil
    data.logState=session.error or (not selectedSource(widget.ignitionSource) and "Choose ignition source")
        or (data.ignition==nil and "Ignition unknown")
        or (not selectedSource(widget.throttleSource) and "Choose throttle")
        or (flight and (flight.lossSince and "Power loss wait" or flight.counted and
            (flight.running and "FLIGHT" or "FLIGHT paused") or (flight.running and "Qualifying" or "Qualify paused")))
        or (session.last and "Session complete") or "Ready"
end
local function cancelAutoLog(widget) widget.autoLogDue=nil end
local function updateAutoLog(widget,data,clock,key)
    local session=widget.flightSession
    if session~=widget.autoLogSession then
        widget.autoLogSession=session;widget.autoLogSeen=session and (session.completedSerial or 0) or 0
        cancelAutoLog(widget)
    end
    if not session or session.key~=key or not widget.logEnabled or widget.preview then cancelAutoLog(widget);return end
    local serial=session.completedSerial or 0
    if serial~=widget.autoLogSeen then
        widget.autoLogSeen=serial
        if widget.autoLogEnabled and session.last and not session.completedManually then
            widget.autoLogDue=session.completedAt+widget.autoLogDelay
        end
    end
    if not widget.autoLogEnabled or (data.voltage~=nil and data.ignition~=false)
        or session.current or not session.last then cancelAutoLog(widget);return end
    if widget.autoLogDue and clock>=widget.autoLogDue then
        cancelAutoLog(widget);widget.logVisible,widget.diagnosticsVisible,widget.refresh=true,false,true
    end
end
local function alerts(widget, data, clock)
    local rx = DeckCore.alarmReady(widget, "RX", data.rxLow and 0 or nil, 0, widget.rxAlarm, clock)
    -- Heat rises for a while after the engine stops, so ignition OFF is silent.
    local heat = data.engineHeat
    local hot = heat == 2
    local temp = DeckCore.alarmReady(widget, hot and "Hot" or "Temp", heat and 0 or nil, 0,
        widget.tempAlarm and data.ignition ~= false, clock)
    local fuel = DeckCore.alarmReady(widget, "Fuel", data.fuelPercent, widget.fuelWarning, widget.fuelAlarm, clock)
    -- The alarm that has waited longest goes first, at a tie RX, temperature, fuel.
    local state, kind = rx, rx and "RX"
    if temp and (not state or (temp.last or -1) < (state.last or -1)) then state, kind = temp, "Temp" end
    if fuel and (not state or (fuel.last or -1) < (state.last or -1)) then state, kind = fuel, "Fuel" end
    if not state then return end
    local path = audioPath(widget.audioFolder,
        kind == "RX" and widget.rxSound or kind == "Temp" and widget.tempSound or widget.fuelSound)
    local soundCache = widget.soundCache or {}
    widget.soundCache = soundCache
    local cached = soundCache[kind]
    if not cached or cached.path ~= path then
        cached = {path = path, duration = path ~= "" and audioInfo(path) or nil}
        -- File I/O can invalidate this lookup; never revive it or play stale audio.
        if not validWidget(widget) or widget.soundCache ~= soundCache then return end
        soundCache[kind] = cached
    end
    local played = cached.duration and pcall(system.playFile, path)
    if not validWidget(widget) or widget.soundCache ~= soundCache then return end
    hot = hot and kind == "Temp"
    if not played then
        for _ = 1, hot and 3 or 1 do
            pcall(system.playTone, kind == "Fuel" and 1000 or kind == "RX" and 1400 or 1800, hot and 150 or 250, 50)
        end
    end
    if not validWidget(widget) or widget.soundCache ~= soundCache then return end
    DeckCore.alarmPlayed(widget, state, clock, hot and math.min(5, widget.alertInterval) or widget.alertInterval,
        played and cached.duration or hot and 0.5 or 0)
    widget["last" .. kind .. "Alert"] = clock
end
local function prepareFlightGraphs(widget, clock)
    local session = widget.flightSession
    local flight = session and ((session.current and session.current.counted and session.current)
        or session.last or session.current)
    local width, height = widget.graphWidth, widget.graphHeight
    if not widget.logVisible or not flight or not width or not height then
        widget.rfGraphs, widget.rfGraphWork = nil, nil
        return false
    end
    local history = flight.history
    local unit1 = flight.unit1 ~= "" and flight.unit1 or "dB"
    local unit3=flight.unit3 or "dB"
    local channelCount=flight.rfCount or 2
    local unit2 = flight.unit2 ~= "" and flight.unit2 or "dB"
    unit1, unit2 = unit1 or "dB", unit2 or "dB"
    local signature = table.concat({width, height, widget.signalMinimum,
        widget.signalMaximum, widget.rfWarnDB, widget.rfCriticalDB,
        widget.rfWarnPercent, widget.rfCriticalPercent, widget.rf1Profile, widget.rf2Profile,
        widget.rf2WarnDB, widget.rf2CriticalDB, widget.rf2WarnPercent, widget.rf2CriticalPercent,
        widget.rf3Profile,widget.rf3WarnDB,widget.rf3CriticalDB,widget.rf3WarnPercent,widget.rf3CriticalPercent,channelCount,unit1, unit2,unit3}, ":")
    local ready, work = widget.rfGraphs, widget.rfGraphWork
    if ready and (ready.flight ~= flight or ready.signature ~= signature) then
        widget.rfGraphs, ready = nil, nil
    end
    local compaction = history.compaction or 0
    if work and (work.flight ~= flight or work.signature ~= signature
        or work.compaction ~= compaction) then
        widget.rfGraphWork, work = nil, nil
    end
    local revision = history.revision or history.count
    local total = math.max(1, math.floor(flight.elapsed or (clock - flight.started)))
    if not work then
        if ready and ready.revision == revision and ready.total == total then return false end
        local sx, sy = width / 800, height / 480
        work = {flight = flight, signature = signature, compaction = compaction,
            revision = revision, total = total, width = width, height = height,
            count = math.min(history.count, HISTORY_POINTS), sampleIndex = 1,
            binIndex = 1, binScale = GRAPH_BINS / total, channels = {}}
        for channel = 1, channelCount do
            local unit = flight["unit"..channel] or "dB"
            local low, high, warning, critical = rfLimits(widget, unit, channel)
            work.channels[channel] = {
                readings = history["rf"..channel],
                missing = history["missing"..channel],
                bins = {}, segments = {},
                minimum = low, maximum = high, warning = warning, critical = critical,
                x = (24+(channel-1)*(752/channelCount+8)) * sx, y = 282 * sy,
                w = (752/channelCount-16) * sx, h = 110 * sy,
                dotX = math.min(sx, 1), dotY = math.min(sy, 1),
            }
        end
        widget.rfGraphWork = work
    end
    if work.sampleIndex <= work.count then
        local last = math.min(work.count, work.sampleIndex + GRAPH_SOURCE_STEPS - 1)
        for index = work.sampleIndex, last do
            local time = history.times[index] or 0
            local bin = math.max(1, math.min(GRAPH_BINS,
                math.floor(time * work.binScale) + 1))
            for channel = 1, channelCount do
                local graph = work.channels[channel]
                local value, missing = graph.readings[index], graph.missing[index]
                local entry = graph.bins[bin]
                if not entry then entry = {}; graph.bins[bin] = entry end
                if value ~= nil and (entry.value == nil or value < entry.value) then
                    entry.value, entry.time = value, time
                end
                entry.gap = entry.gap or value == nil or missing
            end
        end
        work.sampleIndex = last + 1
        return false
    end
    local last = math.min(GRAPH_BINS, work.binIndex + GRAPH_BIN_STEPS - 1)
    for index = work.binIndex, last do
        for channel = 1, channelCount do
            local graph = work.channels[channel]
            local entry = graph.bins[index]
            if entry then
                if entry.value ~= nil then
                    local px = round(graph.x + clamp(entry.time / work.total, 0, 1) * graph.w)
                    local py = round(graph.y + graph.h - clamp((entry.value - graph.minimum)
                        / math.max(1, graph.maximum - graph.minimum), 0, 1) * graph.h)
                    local tone = entry.value <= graph.critical and 3
                        or (entry.value <= graph.warning and 2 or 1)
                    local segments, offset = graph.segments, #graph.segments
                    if graph.previousX and not graph.previousGap and not entry.gap then
                        segments[offset + 1], segments[offset + 2] = graph.previousX, graph.previousY
                        segments[offset + 3], segments[offset + 4] = px, py
                        segments[offset + 6] = 1
                    else
                        segments[offset + 1], segments[offset + 2] =
                            round(px - graph.dotX), round(py - graph.dotY)
                        segments[offset + 3], segments[offset + 4] =
                            round(2 * graph.dotX), round(2 * graph.dotY)
                        segments[offset + 6] = 0
                    end
                    segments[offset + 5] = tone
                    graph.previousX, graph.previousY, graph.previousGap = px, py, entry.gap
                else
                    graph.previousX, graph.previousY, graph.previousGap = nil, nil, true
                end
            end
        end
    end
    work.binIndex = last + 1
    if work.binIndex <= GRAPH_BINS then return false end
    for channel = 1, channelCount do
        local graph = work.channels[channel]
        graph.bins, graph.readings, graph.missing = nil, nil, nil
    end
    widget.rfGraphs, widget.rfGraphWork = work, nil
    return true
end


local showProblem
-- Unknown visibility counts as visible, so firmware without the API keeps its behaviour.
local function widgetVisible()
    if type(lcd.isVisible) ~= "function" then return true end
    local ok, visible = pcall(lcd.isVisible)
    return not ok or visible ~= false
end
local function wakeup(widget)
    if not validWidget(widget) then return end
    ensureConfig(widget)
    -- Telemetry, alarms, fuel/RX counters and the flight log keep running while
    -- another full-screen widget is shown. Only display work waits for view.
    local visible=widgetVisible()
    if not validWidget(widget) then return end
    -- A menu action result waits for this widget's own page, never over another widget.
    if widget.actionProblem and visible then
        local problem=widget.actionProblem
        widget.actionProblem=nil
        local key=modelKey()
        if not validWidget(widget) then return end
        if key==problem.key then showProblem(problem.message) end
    end
    local clock=os.clock()
    DisplayControl.check(widget, clock)
    if not validWidget(widget) then return end
    if widget.displayControl and widget.displayControl.pending then DisplayControl.request(widget) end
    if not validWidget(widget) then return end
    if widget.focusRepaintAt and clock >= widget.focusRepaintAt then
        widget.focusRepaintAt = nil
        DisplayControl.request(widget)
        if not validWidget(widget) then return end
    end
    if visible and widget.hiddenPoll then widget.hiddenPoll,widget.nextPoll,widget.refresh=nil,0,true end
    if clock<widget.nextPoll then return end
    widget.nextPoll=clock+0.25
    if not visible then widget.hiddenPoll=true end
    if visible or widget.imageDirty or widget.fontDirty then updateResources(widget) end
    if not validPoll(widget) then return end
    local key=modelKey()
    if not validPoll(widget) then return end
    if widget.sourcePending then SourcePersistence.copy(widget,key,clock) end
    if widget.runtimeModel~=key then
        FormLifecycle.modelChanged(widget,key)
        DisplayControl.clear(widget)
        widget.runtimeModel,widget.fuelState=key,nil
        widget.rx1Smart,widget.rx2Smart=nil,nil
        widget.peakRPM,widget.peakTemp={},{}
        widget.lastFuelAlert,widget.lastRXAlert,widget.lastTempAlert,widget.audioUntil=nil,nil,nil,nil
        widget.alertStates,widget.batteryStates,widget.metadata,widget.limitStates=nil,nil,nil,nil
    end
    local colors=(visible or not widget.colors) and palette(widget) or widget.colors
    if not validPoll(widget) then return end
    local data=widget.scratch
    for name in pairs(data) do data[name]=nil end
    local ok,name=pcall(model.name)
    if not validPoll(widget) then return end
    data.modelName=ok and name or "GasDeck"
    data.ignition,data.ignitionKind,data.ignitionRaw=ignitionReading(widget)
    if widget.rx1Method==4 or widget.rx2Method==4 then
        data.smartGround,data.smartIdleStatus=smartGround(widget,data.ignition,data.ignitionKind)
    end
    if not validPoll(widget) then return end
    rxBattery(widget,data,1,clock,key)
    if not validPoll(widget) then return end
    rxBattery(widget,data,2,clock,key)
    if not validPoll(widget) then return end
    data.current=sample(widget.currentSource,"current")
    data.used=sample(widget.consumptionSource,"capacity")
    if data.used and data.used<0 then data.used=nil end
    data.tx=sample(widget.txSource or widget.builtinTx,"voltage")
    data.timer=sample(widget.timerSource,"timer")
    if selectedSource(widget.powerSource) then data.voltage=positive(sample(widget.powerSource,"voltage"))
    else data.voltage=positive(data.rx1) or positive(data.rx2) end
    if not validPoll(widget) then return end
    local flight=widget.flightSession and widget.flightSession.key==key and widget.flightSession.current
    for index=1,4 do
        local rpmSource=flight and flight.rpmSources[index] or widget["rpm"..index.."Source"]
        local tempSource=flight and flight.tempSources[index] or widget["temp"..index.."Source"]
        local rpm,temp=sample(rpmSource,"rpm"),temperatureReading(tempSource)
        if not validPoll(widget) then return end
        if rpm and rpm<0 then rpm=nil end
        data["rpm"..index],data["temp"..index]=rpm,temp
        if index<=widget.rpmCount then
            data["rpmName"..index]=DeckCore.metadata(widget,"RPM"..index,rpmSource,clock,"RPM "..index,"")
            if not validPoll(widget) then return end
        end
        if index<=widget.tempCount then
            data["tempName"..index]=DeckCore.metadata(widget,"Temp"..index,tempSource,clock,"TEMP "..index,"")
            if not validPoll(widget) then return end
        end
        if not widget.preview and rpm then widget.peakRPM[index]=math.max(widget.peakRPM[index] or 0,rpm) end
        if not widget.preview and temp then widget.peakTemp[index]=math.max(widget.peakTemp[index] or temp,temp) end
    end
    for channel=1,3 do
        local source=widget["rssi"..channel.."Source"]
        data["rssi"..channel]=sample(source,"signal")
        if not validPoll(widget) then return end
        if channel<=widget.rfCount then
            data["rssi"..channel.."Name"],data["rssi"..channel.."Unit"]=DeckCore.metadata(widget,"RF"..channel,source,clock,"RF"..channel,"",true)
            if not validPoll(widget) then return end
        end
        local graphSource
        if flight then graphSource=flight["source"..channel]
        else graphSource=selectedSource(widget["graph"..channel.."Source"]) or selectedSource(source) end
        data["graph"..channel]=sample(graphSource,"signal")
        if not validPoll(widget) then return end
    end
    if not widget.preview then updateFuel(widget,data,clock,key) end
    if not validPoll(widget) then return end
    if widget.preview then
        data.rx1,data.rx2,data.rx1Percent,data.rx2Percent=7.8,6.5,78,66
        data.rx1Estimated,data.rx2Estimated=false,false
        data.current,data.used,data.tx,data.timer=1.8,460,7.9,437
        data.ignition,data.ignitionKind=true,"DEMO"
        data.flow,data.fuelRemaining,data.fuelPercent=46.2,widget.tankCapacity*0.62,62
        data.fuelNote,data.fuelLow,data.rxLow="SYNTHETIC PREVIEW",false,false
        for index=1,4 do data["rpm"..index],data["temp"..index]=6820-(index-1)*140,122+(index-1)*5 end
        for channel=1,3 do data["rssi"..channel]=data["rssi"..channel.."Unit"]=="%" and 98 or 81 end
    else data.engineHeat=engineHeat(widget,data,clock) end
    updateFlight(widget,data,clock,key)
    if not validPoll(widget) then return end
    updateAutoLog(widget,data,clock,key)
    if widget.timerMode==1 and widget.logEnabled and not widget.preview then
        local session=widget.flightSession
        local shown=session and (session.current or session.last)
        data.timer=shown and shown.duration or nil
    end
    data.themeBackground,data.themeForeground,data.themeAccent=colors.background,colors.foreground,colors.accent
    local graphDirty=visible and prepareFlightGraphs(widget,clock)
    local dirty=widget.refresh or graphDirty
    if visible and not dirty then
        for name,value in pairs(data) do if widget.data[name]~=value then dirty=true;break end end
        if not dirty then for name in pairs(widget.data) do if data[name]==nil then dirty=true;break end end end
    end
    widget.scratch,widget.data,widget.refresh=widget.data,data,false
    -- One cadence for both packs. An inactive or preview pack has no state.
    SmartFuel.beep(widget,clock,widget.rx1Smart and widget.rx1Smart.state,widget.rx2Smart and widget.rx2Smart.state)
    if not validPoll(widget) then return end
    alerts(widget,data,clock)
    if dirty and visible then DisplayControl.request(widget) end
end
local function batteryColor(percent,reserve,band,green)
    if percent == nil then return COLORS.muted end
    if percent <= reserve or band=="red" then return COLORS.red end
    if band=="yellow" then return COLORS.yellow end
    if band=="green" then return green or COLORS.green end
    if percent <= reserve + 5 then return COLORS.orange end
    if percent <= reserve + 10 then return COLORS.yellow end
    return green or COLORS.green
end

-- Renderer-only exact rounding; shared telemetry helpers are unchanged.
local renderFloor=math.floor
local function rect(x, y, w, h, color)
    if w <= 0 or h <= 0 then return end
    RenderLCD.color(color)
    RenderLCD.drawFilledRectangle(renderFloor((x)+0.5), renderFloor((y)+0.5), renderFloor((w)+0.5), renderFloor((h)+0.5))
end

local function rounded(x, y, w, h, radius, color)
    radius = math.max(0, renderFloor(math.min(radius, w / 2, h / 2)))
    if radius < 1 then rect(x, y, w, h, color); return end
    local left, top, middleX, middleY = renderFloor((x)+0.5), renderFloor((y)+0.5), renderFloor((x + radius)+0.5), renderFloor((y + radius)+0.5)
    local stripX, cornerX, cornerY = renderFloor((x + w - radius)+0.5), renderFloor((x + w - radius - 1)+0.5), renderFloor((y + h - radius - 1)+0.5)
    local innerW, innerH = math.max(0, renderFloor((w - 2 * radius)+0.5)), math.max(0, renderFloor((h - 2 * radius)+0.5))
    local hh=renderFloor((h)+0.5)
    local frame=DisplayFrame.active
    if frame then
        local commands,index=frame.commands,#frame.commands+1
        if index<=1536 then
            local shape={middleX,top,innerW,hh,left,middleY,radius,innerH,stripX,middleY,radius,innerH,
                middleX,middleY,cornerX,middleY,middleX,cornerY,cornerX,cornerY,radius=radius}
            commands[index]={"preparedRounded",shape,n=1,color=color}
        else frame.overflow=true end
        frame.color=color
    end
    lcd.color(color)
    lcd.drawFilledRectangle(middleX, top, innerW, hh)
    lcd.drawFilledRectangle(left, middleY, radius, innerH)
    lcd.drawFilledRectangle(stripX, middleY, radius, innerH)
    lcd.drawFilledCircle(middleX, middleY, radius)
    lcd.drawFilledCircle(cornerX, middleY, radius)
    lcd.drawFilledCircle(middleX, cornerY, radius)
    lcd.drawFilledCircle(cornerX, cornerY, radius)
end

-- Cache only the current widget's viewport geometry. Live values, colors and
-- native drawing order remain unchanged on every ETHOS-requested paint.
local function preparedRect(x,y,w,h)
    return {renderFloor((x)+0.5),renderFloor((y)+0.5),renderFloor((w)+0.5),renderFloor((h)+0.5),draw=w>0 and h>0}
end
local function drawPreparedRect(shape,color)
    if not shape.draw then return end
    RenderLCD.color(color)
    RenderLCD.drawFilledRectangle(shape[1],shape[2],shape[3],shape[4])
end
local function preparedRounded(x,y,w,h,radius)
    radius=math.max(0,renderFloor(math.min(radius,w/2,h/2)))
    if radius<1 then return {rectangle=preparedRect(x,y,w,h)} end
    local left,top,middleX,middleY=renderFloor((x)+0.5),renderFloor((y)+0.5),renderFloor((x+radius)+0.5),renderFloor((y+radius)+0.5)
    local stripX,cornerX,cornerY=renderFloor((x+w-radius)+0.5),renderFloor((x+w-radius-1)+0.5),renderFloor((y+h-radius-1)+0.5)
    local innerW,innerH=math.max(0,renderFloor((w-2*radius)+0.5)),math.max(0,renderFloor((h-2*radius)+0.5))
    return {middleX,top,innerW,renderFloor((h)+0.5),left,middleY,radius,innerH,
        stripX,middleY,radius,innerH,middleX,middleY,cornerX,middleY,
        middleX,cornerY,cornerX,cornerY,radius=radius}
end
local function drawPreparedRounded(shape,color)
    if shape.rectangle then drawPreparedRect(shape.rectangle,color);return end
    -- Prepared geometry contains integers only and is never changed after publication.
    -- Capture this fixed native group once instead of seven separate command tables.
    local frame=DisplayFrame.active
    if frame then
        local commands=frame.commands
        local index=#commands+1
        if index<=1536 then commands[index]={"preparedRounded",shape,n=1,color=color}
        else frame.overflow=true end
        frame.color=color
    end
    lcd.color(color)
    lcd.drawFilledRectangle(shape[1],shape[2],shape[3],shape[4])
    lcd.drawFilledRectangle(shape[5],shape[6],shape[7],shape[8])
    lcd.drawFilledRectangle(shape[9],shape[10],shape[11],shape[12])
    lcd.drawFilledCircle(shape[13],shape[14],shape.radius)
    lcd.drawFilledCircle(shape[15],shape[16],shape.radius)
    lcd.drawFilledCircle(shape[17],shape[18],shape.radius)
    lcd.drawFilledCircle(shape[19],shape[20],shape.radius)
end
DisplayFrame.preparedRounded=drawPreparedRounded

local function text(x, y, value, width, height, color, align, customFont, small)
    local font, fitted, tw, th = DeckCore.fitText(value, width, height, customFont, small)
    local px=renderFloor(x+0.5)
    local py,limit=y,SURFACE_HEIGHT-th
    if py>limit then py=limit end
    if py<0 then py=0 end
    py=renderFloor(py+0.5)
    local alignment=align or LEFT
    local frame=DisplayFrame.active
    if frame then
        local commands,index=frame.commands,#frame.commands+1
        if index<=1536 then
            commands[index]={"drawText",px,py,fitted,alignment,n=4,color=color,font=font}
            frame.textBytes=frame.textBytes+#fitted
        else frame.overflow=true end
        frame.font,frame.color=font,color
    end
    lcd.font(font);lcd.color(color);lcd.drawText(px,py,fitted,alignment)
    return tw, th
end

-- Unsupported widget areas draw a small notice, never an instrument frame.
-- A real full-screen match is independent of focus and preserves its old path.
function DisplayControl.fullScreenNotice(widget, width, height, appName)
    local state = widget.displayControl
    local known = state and finite(state.lcdWidth) and finite(state.lcdHeight)
        and state.lcdWidth > 0 and state.lcdHeight > 0
    if known and width == state.lcdWidth and height == state.lcdHeight then return false end
    DisplayControl.clear(widget)
    if not known then
        -- Invalid partial cache pairs must not prevent the existing lookup retry.
        if state then state.lcdWidth, state.lcdHeight = nil, nil end
        local clock = os.clock()
        if finite(clock) then widget.focusRepaintAt = clock + 1 end
    end
    local previousLCD, previousFrame = RenderLCD, DisplayFrame.active
    RenderLCD, DisplayFrame.active = lcd, nil
    local ok, problem = pcall(function()
        local colors = palette(widget)
        lcd.color(colors.background)
        lcd.drawFilledRectangle(0, 0, width, height)
        local padding = math.min(16, width * 0.04, height * 0.06)
        local availableWidth = math.max(0.01, width - 2 * padding)
        local availableHeight = math.max(0, height - 2 * padding)
        local _, _, _, minimum = DeckCore.fitText("0", availableWidth, 1, nil, true)
        if not finite(minimum) or minimum <= 0 then return end
        local gap = 4
        local count = math.min(3, math.floor((availableHeight + gap) / (minimum + gap)))
        if count < 1 then return end
        local title = known and "Full screen required" or "Screen size unavailable"
        local hint = known and "Use a full-screen widget area" or "Retrying automatically"
        local rows = count == 1 and {title} or count == 2 and {appName, title} or {appName, title, hint}
        local rowHeight = (availableHeight - (count - 1) * gap) / count
        for index = 1, count do
            local font, fitted, tw, th = DeckCore.fitText(rows[index], availableWidth, rowHeight, nil, index == 3)
            if fitted ~= "" and th <= rowHeight then
                local x = math.max(0, (width - tw) / 2)
                local y = padding + (index - 1) * (rowHeight + gap) + (rowHeight - th) / 2
                y = math.max(0, math.min(y, height - th))
                lcd.font(font)
                lcd.color(index == 3 and colors.secondary or colors.foreground)
                lcd.drawText(math.floor(x + 0.5), math.floor(y + 0.5), fitted, LEFT)
            end
        end
    end)
    RenderLCD, DisplayFrame.active = previousLCD, previousFrame
    if previousFrame then
        if previousFrame.font ~= nil then lcd.font(previousFrame.font) end
        if previousFrame.color ~= nil then lcd.color(previousFrame.color) end
    end
    if not ok then error(problem, 0) end
    return true
end

local function valueText(value, decimals, missing)
    if value == nil then return missing or "--" end
    if decimals==nil or decimals==0 then return string.format("%.0f",value) end
    if decimals==1 then return string.format("%.1f",value) end
    if decimals==2 then return string.format("%.2f",value) end
    return string.format("%." .. tostring(decimals or 0) .. "f", value)
end

local function timerText(value)
    if value == nil then return "--:--" end
    local seconds = math.floor(math.abs(value))
    local minutes = math.floor(seconds / 60)
    local result
    if minutes <= 99 then
        result = string.format("%02d:%02d", minutes, seconds % 60)
    else
        result = string.format("%dh%02d", math.floor(minutes / 60), minutes % 60)
    end
    return value < 0 and "-" .. result or result
end

local function drawFlightGraph(widget, colors, flight, channel, x, y, width, height, sx, sy)
    local unit = flight["unit"..channel]
    unit = unit ~= "" and unit or "dB"
    unit = unit or "dB"
    local minimumValue, maximumValue, warning, critical, profile = rfLimits(widget, unit, channel)
    local low = flight["minRF"..channel]
    local name = flight["name"..channel] or "RF" .. channel
    text(x, y - 24 * sy, name .. "  MIN " .. valueText(low, 0) .. unit,
        width, 19 * sy, colors.secondary, LEFT, nil, true)
    rect(x, y, width, height, colors.track)
    if unit ~= "dB" and unit ~= "%" then
        text(x + width / 2, y + height / 2, "Select RSSI (dB) or VFR (%)",
            width - 16 * sx, 18 * sy, colors.secondary, CENTERED, nil, true)
        return
    end
    local range = math.max(1, maximumValue - minimumValue)
    RenderLCD.color(COLORS.yellow)
    local warningY = round(y + height - clamp((warning - minimumValue) / range, 0, 1) * height)
    RenderLCD.drawLine(round(x), warningY, round(x + width), warningY)
    RenderLCD.color(COLORS.red)
    local criticalY = round(y + height - clamp((critical - minimumValue) / range, 0, 1) * height)
    RenderLCD.drawLine(round(x), criticalY, round(x + width), criticalY)
    local ready = widget.rfGraphs
    if ready and (ready.flight ~= flight or ready.width ~= widget.graphWidth
        or ready.height ~= widget.graphHeight) then ready = nil end
    if ready then
        local segments = ready.channels[channel].segments
        local tones = {colors.accent, COLORS.yellow, COLORS.red}
        local previousTone
        -- At most 48 primitives per channel: no history scan or per-point geometry.
        for index = 1, #segments, 6 do
            local tone = tones[segments[index + 4]]
            if tone ~= previousTone then RenderLCD.color(tone); previousTone = tone end
            if segments[index + 5] == 1 then
                RenderLCD.drawLine(segments[index], segments[index + 1],
                    segments[index + 2], segments[index + 3])
            else
                RenderLCD.drawFilledRectangle(segments[index], segments[index + 1],
                    segments[index + 2], segments[index + 3])
            end
        end
    else
        text(x + width / 2, y + height / 2, "Preparing RF trace...",
            width - 16 * sx, 18 * sy, colors.secondary, CENTERED, nil, true)
    end
    local total = ready and ready.total
        or math.max(1, math.floor(flight.elapsed or (os.clock() - flight.started)))
    text(x, y + height + 6 * sy, "0s", 40 * sx, 14 * sy, colors.secondary, LEFT, nil, true)
    text(x + width, y + height + 6 * sy, timerText(total), 80 * sx, 14 * sy,
        colors.secondary, RIGHT, nil, true)
    local limits = unit == "%" and "VFR early " .. warning .. "% / low " .. critical .. "%"
        or profile .. " low " .. warning .. " / crit " .. critical .. " dB"
    text(x, y + height + 23 * sy, limits, width, 14 * sy, colors.secondary, LEFT, nil, true)
end


function Navigation.draw(widget, colors, sx, sy)
    local state = widget.navigation
    local selected = state and state.selected and state.view == "log"
        and state.model == (widget.runtimeModel or widget.peakModelKey)
    rect(640 * sx, 450 * sy, 136 * sx, 28 * sy, selected and colors.accent or colors.border)
    rect(641 * sx, 451 * sy, 134 * sx, 26 * sy, colors.track)
    text(708 * sx, 456 * sy, "Diagnostics", 124 * sx, 16 * sy,
        selected and colors.accent or colors.secondary, CENTERED, nil, true)
end

local function paintFlight(widget,colors,sx,sy)
    local data,session=widget.data,widget.flightSession
    local flight=session and ((session.current and session.current.counted and session.current) or session.last or session.current)
    text(24*sx,15*sy,data.logShowingLast and "LAST FLIGHT LOG" or "FLIGHT LOG",420*sx,29*sy,colors.foreground)
    text(24*sx,52*sy,data.modelName or "GasDeck",490*sx,17*sy,colors.secondary,LEFT,nil,true)
    text(776*sx,16*sy,"FLIGHTS "..tostring(session and session.count or 0),260*sx,32*sy,colors.accent,RIGHT)
    text(776*sx,54*sy,data.logState or "Enable flight log",260*sx,15*sy,colors.secondary,RIGHT,nil,true)
    if not flight then
        text(400*sx,178*sy,"No qualifying flight yet",720*sx,34*sy,colors.foreground,CENTERED)
        text(400*sx,235*sy,"Ignition + receiver power + time/throttle gates",720*sx,19*sy,colors.secondary,CENTERED,nil,true)
        text(400*sx,272*sy,"Ignition OFF ends flight; ON starts a new candidate.",720*sx,18*sy,colors.secondary,CENTERED,nil,true)
        text(24*sx,465*sy,"RTN: Dashboard",580*sx,12*sy,colors.accent,LEFT,nil,true)
        Navigation.draw(widget,colors,sx,sy)
        return
    end
    local labels={"FLIGHT TIME","FUEL USED / MAX FLOW","RX1 / RX2 MIN VOLTS"}
    local values={timerText(flight.duration),valueText(flight.fuelUsed,0).." ml / "..valueText(flight.maxFlow,0).." ml/m",
        valueText(flight.minRX1,2).." / "..valueText(flight.minRX2,2).." V"}
    for index=1,3 do
        local x=(24+(index-1)*254)*sx
        text(x,92*sy,labels[index],238*sx,15*sy,colors.secondary,LEFT,nil,true)
        text(x,115*sy,values[index],238*sx,28*sy,colors.foreground)
    end
    local count=math.max(flight.rpmCount,flight.tempCount,1)
    local width=752/count
    for index=1,count do
        local x=(24+(index-1)*width)*sx
        if index<=flight.rpmCount then
            text(x,158*sy,(flight["rpmName"..index] or "RPM "..index).." MAX",(width-12)*sx,15*sy,colors.secondary,LEFT,nil,true)
            text(x,178*sy,valueText(flight.maxRPM[index],0).." rpm",(width-12)*sx,25*sy,colors.foreground)
        end
        if index<=flight.tempCount then
            local temp=flight.maxTemp[index]
            local shown=widget.tempUnit==2 and temp and temp*9/5+32 or temp
            text(x,214*sy,(flight["tempName"..index] or "TEMP "..index).." MAX"..(flight["tempAt"..index] and " @"..timerText(flight["tempAt"..index]) or ""),(width-12)*sx,15*sy,colors.secondary,LEFT,nil,true)
            text(x,234*sy,valueText(shown,0)..(widget.tempUnit==2 and " F" or " C"),(width-12)*sx,23*sy,
                tempTone(widget,index,temp) or colors.foreground)
        end
    end
    local graphWidth=752/flight.rfCount-16
    for channel=1,flight.rfCount do
        drawFlightGraph(widget,colors,flight,channel,(24+(channel-1)*(752/flight.rfCount+8))*sx,
            282*sy,graphWidth*sx,110*sy,sx,sy)
    end
    text(24*sx,439*sy,"RX MAX "..valueText(flight.maxCurrent,2).." A   RX USED "..valueText(flight.rxUsed,0).." mAh"
        ..(flight.flowGapAt and "   FLOW GAP @"..timerText(flight.flowGapAt) or flight.fuelGap and "   FUEL: DATA GAP"
        or flight.flowHoldAt and "   FLOW HOLD x"..flight.flowHolds.." @"..timerText(flight.flowHoldAt) or ""),600*sx,15*sy,colors.secondary,LEFT,nil,true)
    text(24*sx,465*sy,"RTN: Dashboard",580*sx,12*sy,colors.accent,LEFT,nil,true)
    Navigation.draw(widget,colors,sx,sy)
end
local function paintDiagnostics(widget,colors,sx,sy)
    local data=widget.data
    text(24*sx,16*sy,"FLIGHT DIAGNOSTICS",580*sx,32*sy,colors.foreground)
    text(24*sx,56*sy,data.modelName or "GasDeck",752*sx,18*sy,colors.secondary,LEFT,nil,true)
    local reason=not widget.logEnabled and "LOG DISABLED" or widget.preview and "PREVIEW: NO FLIGHT COUNT"
        or data.voltage==nil and "NO VALID RX / POWER VOLTAGE"
        or data.ignition==nil and "IGNITION UNKNOWN: SESSION PAUSED"
        or not data.armed and "IGNITION OFF"
        or not data.airborne and "AIRBORNE GATE OFF" or data.throttlePercent==nil and "SELECT VALID THROTTLE"
        or data.logCounted and "FLIGHT COUNTED" or "QUALIFYING: TIME + HIGH THROTTLE"
    rounded(24*sx,91*sy,752*sx,40*sy,5*math.min(sx,sy),colors.track)
    text(40*sx,100*sy,reason,720*sx,24*sy,colors.accent)
    local labels={"THROTTLE API RAW","THROTTLE 0-100%","CALIBRATION RAW","IGNITION","AIRBORNE GATE","RECEIVER POWER"}
    local values={valueText(data.throttleRaw,1),valueText(data.throttlePercent,1).."%",
        widget.throttleMinimum.." / "..widget.throttleMaximum,
        data.ignition==nil and "UNKNOWN" or data.armed and "ON / PASS" or "OFF / BLOCK",data.airborne and "PASS" or "BLOCK",valueText(data.voltage,2).." V"}
    for index=1,6 do
        local x=(24+((index-1)%3)*254)*sx
        local y=(166+math.floor((index-1)/3)*102)*sy
        text(x,y,labels[index],238*sx,18*sy,colors.secondary,LEFT,nil,true)
        text(x,y+29*sy,values[index],238*sx,35*sy,colors.foreground)
    end
    text(24*sx,381*sy,"QUALIFY "..valueText(data.logDuration,1).." / "..widget.flightMinimum.." s",355*sx,26*sy,colors.foreground)
    text(425*sx,381*sy,"HIGH THROTTLE "..valueText(data.logHighTime,1).." / "..widget.highThrottleSeconds.." s",351*sx,26*sy,colors.foreground)
    text(24*sx,436*sy,"Ignition OFF ends flight; unknown status pauses.",752*sx,16*sy,colors.secondary,LEFT,nil,true)
    text(24*sx,465*sy,"RTN: Dashboard",752*sx,12*sy,colors.accent,LEFT,nil,true)
end
local function keepFocus(widget, width, height)
    DisplayControl.paint(widget, width, height)
end

-- Digital · Engine is an optional presentation of the same polled data. It
-- never selects sensors, couples instrument counts, or changes engine state.
-- Hidden alone releases photo space: failed/missing selected photos keep it.
local DigitalEngine = {}
-- A returning flow reading cannot establish the amount lost during a gap.
-- Both views keep the last estimate distinct from a live reserve indication.
DigitalEngine.lastFuel=lcd.RGB(148,148,148)
function DigitalEngine.flowNotice(data,x,y,width,height,sx,sy)
    local notice=data.fuelNote
    local _,_,_,th=DeckCore.fitText(notice,width*sx,(height-4)*sy)
    rect(x*sx,y*sy,width*sx,height*sy,COLORS.ignitionUnknown)
    text((x+width/2)*sx,y*sy+(height*sy-th)/2,notice,width*sx,(height-4)*sy,
        data.fuelUncertain and COLORS.orange or COLORS.yellow,CENTERED)
end
function DigitalEngine.panel(colors,x,y,width,height,sx,sy)
    rect(x*sx,y*sy,width*sx,height*sy,colors.track)
    rect(x*sx,y*sy,2*sx,height*sy,colors.accent)
end
function DigitalEngine.reserve(colors,x,y,width,percent,tone,sx,sy)
    rect(x*sx,y*sy,width*sx,5*sy,colors.border)
    if percent~=nil then rect(x*sx,y*sy,width*clamp(percent,0,100)/100*sx,5*sy,tone) end
end
function DigitalEngine.rx(widget,colors,index,x,sx,sy)
    local data,prefix=widget.data,"rx"..index
    local percent=data[prefix.."Percent"]
    local tone=batteryColor(percent,widget.rxReserve,data[prefix.."Band"])
    local reset=data[prefix.."CounterReset"] and widget[prefix.."Method"]==1
    DigitalEngine.panel(colors,x,326,184,118,sx,sy)
    text((x+12)*sx,337*sy,"RX "..index,65*sx,22*sy,colors.secondary,LEFT,nil,true)
    text((x+172)*sx,337*sy,valueText(percent,0).."%",84*sx,22*sy,tone,RIGHT)
    text((x+12)*sx,365*sy,valueText(data[prefix],2).." V",160*sx,30*sy,
        data[prefix.."Dead"] and COLORS.red or colors.foreground,LEFT,widget.valueFont)
    local method=widget[prefix.."Method"]
    local detail=data[prefix.."Status"] or reset and "CHECK mAh" or method==1 and ("USED "..valueText(data[prefix.."Used"],0).."mAh")
        or method==4 and "SMART EST"
        or method==2 and "% SENSOR" or "VOLT ESTIMATE"
    text((x+12)*sx,397*sy,detail,160*sx,22*sy,reset and COLORS.red or colors.secondary,LEFT,nil,true)
    if method==4 then
        text((x+12)*sx,419*sy,"LEFT "..valueText(data[prefix.."Remaining"],0).." mAh",160*sx,22*sy,colors.secondary,LEFT,nil,true)
    elseif method==1 and widget[prefix.."Capacity"]>0 then
        text((x+12)*sx,419*sy,"CAP "..widget[prefix.."Capacity"].."mAh",160*sx,22*sy,colors.secondary,LEFT,nil,true)
    end
    rect((x+12)*sx,441*sy,160*sx,2*sy,colors.border)
    if percent~=nil then rect((x+12)*sx,441*sy,160*clamp(percent,0,100)/100*sx,2*sy,tone) end
end
function DigitalEngine.rpm(widget,colors,index,x,y,width,height,sx,sy)
    local data=widget.data
    local reading=data["rpm"..index]
    DigitalEngine.panel(colors,x,y,width,height,sx,sy)
    text((x+12)*sx,(y+8)*sy,data["rpmName"..index] or "RPM "..index,(width-24)*sx,22*sy,
        colors.secondary,LEFT,nil,true)
    text((x+12)*sx,(y+33)*sy,valueText(reading,0),(width-24)*sx,(height-65)*sy,
        colors.foreground,LEFT,widget.valueFont)
    if widget.meterStyle==1 then
        text((x+12)*sx,(y+height-27)*sy,"MAX "..valueText(widget.peakRPM[index],0).." rpm",
            (width-24)*sx,22*sy,colors.accent,LEFT,nil,true)
    else
        local count,gap=12,2
        local barWidth=(width-24-(count-1)*gap)/count
        local ratio=reading and clamp(reading/widget.rpmMaximum,0,1) or 0
        for segment=1,count do
            local position=segment/count*100
            local tone=segment<=math.ceil(ratio*count) and
                (position>=widget.redZone and COLORS.red or position>=widget.redZone-10 and COLORS.orange
                or position>=widget.redZone-20 and COLORS.yellow or colors.accent) or colors.border
            rect((x+12+(segment-1)*(barWidth+gap))*sx,(y+height-18)*sy,barWidth*sx,6*sy,tone)
        end
    end
end
function DigitalEngine.temperature(widget,colors,index,x,y,width,height,sx,sy)
    local data=widget.data
    local value=data["temp"..index]
    local shown=widget.tempUnit==2 and value and value*9/5+32 or value
    local tone=tempTone(widget,index,value) or colors.foreground
    DigitalEngine.panel(colors,x,y,width,height,sx,sy)
    text((x+12)*sx,(y+7)*sy,data["tempName"..index] or "TEMP "..index,(width-24)*sx,22*sy,
        colors.secondary,LEFT,nil,true)
    text((x+12)*sx,(y+33)*sy,valueText(shown,0)..(widget.tempUnit==2 and " F" or " C"),
        (width-24)*sx,(height-37)*sy,tone,LEFT,widget.valueFont)
end
local HEAT_TEXT={"HIGH ENGINE TEMP","ENGINE OVERHEAT"}
local function warnings(data)
    local list={}
    if data.rxLow then list[1]="LOW RX BATTERY" end
    if data.engineHeat then list[#list+1]=HEAT_TEXT[data.engineHeat] end
    if data.fuelLow then list[#list+1]="LOW FUEL" end
    return table.concat(list," / ")
end
function DigitalEngine.paint(widget,colors,sx,sy)
    local data=widget.data
    text(24*sx,10*sy,data.modelName or "GasDeck",292*sx,39*sy,colors.foreground,LEFT,widget.valueFont)
    text(24*sx,61*sy,(widget.engineBrand~="" and widget.engineBrand.." / " or "")
        ..widget.engineCC.." cc"..(widget.engineCount>1 and " / "..widget.engineCount.." engines" or ""),
        294*sx,22*sy,colors.secondary,LEFT,nil,true)
    for channel=1,widget.rfCount do
        local y=(11+(channel-1)*28)*sy
        local reading,unit=data["rssi"..channel],data["rssi"..channel.."Unit"] or "dB"
        local _,_,warning,critical=rfLimits(widget,unit,channel)
        local tone=reading==nil and colors.secondary or reading<=critical and COLORS.red
            or reading<=warning and COLORS.yellow or colors.accent
        text(353*sx,y,data["rssi"..channel.."Name"] or "RF"..channel,83*sx,22*sy,colors.secondary,LEFT,nil,true)
        text(501*sx,y,valueText(reading,0)..unit,63*sx,22*sy,tone,RIGHT,nil,true)
    end
    local ignitionColor=data.ignition==nil and colors.border or data.ignition and COLORS.green or COLORS.red
    local ignitionFill=data.ignition==nil and COLORS.ignitionUnknown
        or data.ignition and COLORS.ignitionOn or COLORS.ignitionOff
    rounded(525*sx,10*sy,94*sx,48*sy,5*math.min(sx,sy),ignitionFill)
    text(572*sx,12*sy,sx<0.8 and "IGN" or "IGNITION",82*sx,18*sy,COLORS.white,CENTERED,nil,true)
    text(572*sx,36*sy,data.ignition==nil and "--" or data.ignition and "ON" or "OFF",82*sx,18*sy,ignitionColor,CENTERED)
    text(572*sx,65*sy,"TX "..valueText(data.tx,1).." V",94*sx,22*sy,colors.foreground,CENTERED)
    text(776*sx,10*sy,timerText(data.timer),151*sx,40*sy,colors.foreground,RIGHT,widget.valueFont)
    text(776*sx,65*sy,"FLIGHT TIME",151*sx,22*sy,colors.secondary,RIGHT,nil,true)
    rect(24*sx,100*sy,752*sx,1*sy,colors.border)
    local hidden=widget.imageMode==3
    local x,width=hidden and 24 or 288,hidden and 752 or 488
    if not hidden then
        if widget.modelImage then
            local factor=math.min(248*sx/widget.imageWidth,184*sy/widget.imageHeight)
            local w,h=widget.imageWidth*factor,widget.imageHeight*factor
            RenderLCD.drawBitmap(round(24*sx+(248*sx-w)/2),round(112*sy+(184*sy-h)/2),widget.modelImage,round(w),round(h))
        else
            DigitalEngine.panel(colors,24,112,248,184,sx,sy)
            text(148*sx,181*sy,widget.imageError or "MODEL IMAGE",224*sx,22*sy,colors.secondary,CENTERED,nil,true)
        end
    end
    local rpmCount,tempCount=widget.rpmCount,widget.tempCount
    local rpmHeight=tempCount>0 and 108 or 184
    if rpmCount>0 then
        local column=(width+8)/rpmCount
        for index=1,rpmCount do DigitalEngine.rpm(widget,colors,index,x+(index-1)*column,112,column-8,rpmHeight,sx,sy) end
    end
    if tempCount>0 then
        local top,height=rpmCount>0 and 232 or 112,rpmCount>0 and 64 or 184
        local column=(width+8)/tempCount
        for index=1,tempCount do DigitalEngine.temperature(widget,colors,index,x+(index-1)*column,top,column-8,height,sx,sy) end
    end
    local gap=data.fuelUncertain
    local fuel,remaining=data.fuelPercent,data.fuelRemaining
    if gap then fuel,remaining=data.fuelLastPercent,data.fuelLastKnown end
    local fuelTone=gap and DigitalEngine.lastFuel or data.fuelLow and COLORS.red or colors.accent
    if rpmCount==0 and tempCount==0 then
        DigitalEngine.panel(colors,x,112,width,184,sx,sy)
        text((x+16)*sx,126*sy,gap and "LAST ESTIMATE" or "FUEL RESERVE",(width-32)*sx,22*sy,colors.secondary,LEFT,nil,true)
        text((x+16)*sx,162*sy,valueText(fuel,0).."%",(width-32)*sx,65*sy,fuelTone,LEFT,widget.valueFont)
        text((x+16)*sx,258*sy,"Engine instruments are hidden",(width-32)*sx,22*sy,colors.secondary,LEFT,nil,true)
    end
    text(24*sx,302*sy,"RX TOTAL  "..valueText(data.current,2).." A  /  "..valueText(data.used,0).." mAh",
        500*sx,22*sy,colors.secondary,LEFT,nil,true)
    DigitalEngine.panel(colors,24,326,352,118,sx,sy)
    if gap then
        text(40*sx,337*sy,sx<.5 and "LAST" or sx<.7 and "LAST EST." or "LAST ESTIMATE",154*sx,22*sy,colors.secondary,LEFT,nil,true)
        DigitalEngine.flowNotice(data,200,330,160,30,sx,sy)
    else
        local low=data.flowHold and data.fuelLow
        text(40*sx,337*sy,low and "LOW FUEL" or "FUEL",320*sx,22*sy,low and COLORS.red or colors.secondary,LEFT,nil,true)
    end
    text(40*sx,362*sy,valueText(fuel,0).."%",138*sx,37*sy,fuelTone,LEFT,widget.valueFont)
    text(360*sx,369*sy,valueText(remaining,0).." ml",169*sx,29*sy,fuelTone,RIGHT,widget.valueFont)
    if not gap then DigitalEngine.reserve(colors,40,405,320,fuel,fuelTone,sx,sy) end
    if data.flowHold then
        DigitalEngine.flowNotice(data,40,413,320,30,sx,sy)
    else
        text(40*sx,417*sy,"FLOW  "..valueText(data.flow,1).." ml/min",320*sx,22*sy,colors.foreground,LEFT,nil,true)
    end
    DigitalEngine.rx(widget,colors,1,392,sx,sy);DigitalEngine.rx(widget,colors,2,592,sx,sy)
    local low=data.rxLow or data.engineHeat or data.fuelLow and not data.flowHold
    local footer=widget.preview and "SYNTHETIC PREVIEW / NO ALERTS OR FLIGHT COUNT"
        or ((data.rx1CounterReset and widget.rx1Method==1) or (data.rx2CounterReset and widget.rx2Method==1)) and "RX COUNTER RESET: CHECK BATTERY"
        or low and warnings(data)
        or gap and "CHECK FUEL LEVEL / REFUEL TO RESTART" or not data.flowHold and (data.fuelNote or "SELECT TELEMETRY")
    if footer then text(24*sx,455*sy,footer,752*sx,22*sy,not low and colors.secondary
        or (data.rxLow or data.fuelLow or data.engineHeat==2) and COLORS.red or COLORS.orange,LEFT,nil,true) end
end

-- SPDX-License-Identifier: MIT
-- Full-screen Deck coordinates. All drawing is routed through the held-frame API.
do
    local V={bg=lcd.RGB(8,15,22),ink=lcd.RGB(242,247,255),sub=lcd.RGB(176,194,210),
        line=lcd.RGB(48,65,81),rail=lcd.RGB(32,50,63),good=lcd.RGB(66,228,161),
        blue=lcd.RGB(98,203,255),amber=lcd.RGB(255,189,75)}
    DeckCore.view=V
    V.__index=V
    function V.customForeground(bg)
        -- ETHOS 26.2 returns RGB565 without opacity. Opaque black supplies just
        -- the opacity bits, keeping the native text colour for filled shapes.
        if lcd.getContrastingColor then
            local ok, color = pcall(lcd.getContrastingColor, bg)
            if ok and finite(color) then return color | COLORS.black end
        end
        -- ETHOS 1.6.8 has no contrast API. Compare RGB565 luma at mid-grey.
        local r, g, b = (bg >> 11) & 31, (bg >> 5) & 63, bg & 31
        return 299*r/31 + 587*g/63 + 114*b/31 >= 500 and COLORS.black or COLORS.white
    end
    function V:box(x,y,width,height,tone)
        if width>0 and height>0 then rect(x*self.sx,y*self.sy,math.max(1,width*self.sx),math.max(1,height*self.sy),tone) end
    end
    function V:label(x,y,width,label,tone,align,h)
        text(x*self.sx,y*self.sy,label,width*self.sx,(h or 21)*self.sy,tone or self.muted,align or LEFT,nil,true)
    end
    function V:num(x,y,width,height,value,unit,tone)
        local sx,sy=self.sx,self.sy
        local uw=0
        local uh=math.min(38,math.max(19,height*.54))
        if unit and unit~="" then
            local _,_,size=DeckCore.fitText(unit,width*.43*sx,uh*sy,nil,uh<22)
            uw=size+4*sx
        end
        local tw,th=text(x*sx,y*sy,value,width*sx-uw,height*sy,tone or self.fg,LEFT,self.w.valueFont)
        if uw>0 then text((x+4)*sx+tw,y*sy+math.max(0,th-uh*sy-2*sy),unit,uw,uh*sy,
            tone or self.muted,LEFT,nil,uh<22) end
    end
    function V:bar(x,y,width,height,ratio,mark,color)
        self:box(x,y,width,height,self.track)
        if ratio then self:box(x,y,width*clamp(ratio,0,1),height,color or self.tint) end
        if mark then self:box(x+clamp(width*mark-1.5,0,width-3),y-4,3,height+8,self.fg) end
    end
    function V:gauge(i,total,label,value,unit,ratio,mark,note,tone,fill,numeric)
        local double=total>4
        local n=double and math.ceil(total/2) or total
        local col=(i-1)%n
        local x,width=24+col*786/n,786/n-34
        if col>0 and i<=n then self:box(x-17,361,1,103,self.rule) end
        if double then
            local y=i<=n and 347 or 411
            self:label(x,y,width*.55,label)
            self:label(x+width,y,width*.44,note:gsub("WARN ","W "):gsub("CRIT ","C "):gsub("0 %- ",""):gsub(" rpm",""),tone,RIGHT)
            self:num(x,y+18,width,33,value,unit,tone)
            if not numeric then self:bar(x,y+52,width,5,ratio,mark,fill) end
        else
            self:label(x,358,width,label)
            self:num(x,384,width,45,value,unit,tone)
            if not numeric then self:bar(x,431,width,8,ratio,mark,fill) end
            self:label(x,446,width,note,tone)
        end
    end
    function V.begin(w,p,sx,sy,app,desc,gas)
        local d=w.data
        local dark=w.backgroundMode==2 or w.backgroundMode==1 and p.background==COLORS.black
        local c=setmetatable({w=w,sx=sx,sy=sy,hidden=w.imageMode==3,
            fg=dark and V.ink or p.foreground,muted=dark and V.sub or p.secondary,
            rule=dark and V.line or p.border,track=dark and V.rail or p.track,
            tint=dark and (w.backgroundMode==2 and w.accentColor~=COLORS.accent and w.accentColor or (gas and V.amber or V.blue)) or p.accent},V)
        c:box(0,0,800,480,dark and V.bg or p.background)
        c:box(24,18,5,51,c.tint)
        c:label(40,14,286,w.preview and app.." / SYNTHETIC PREVIEW" or c.hidden and app.." / "..string.upper(desc) or app,w.preview and COLORS.yellow or c.tint)
        text(40*sx,39*sy,d.modelName or app,286*sx,33*sy,c.fg,LEFT,w.valueFont)
        local count=gas and w.rfCount or 2
        for i=1,count do
            local y=count==3 and 2+(i-1)*26 or count==1 and 31 or 15+(i-1)*28
            local key="rssi"..i
            local v,unit=d[key],d[key.."Unit"] or "dB"
            local _,_,warn,crit=rfLimits(w,unit,i)
            c:label(340,y+3,82,d[key.."Name"] or "RF"..i)
            text(479*sx,y*sy,valueText(v,0)..unit,59*sx,26*sy,
                v and (v<=crit and COLORS.red or v<=warn and COLORS.yellow) or c.fg,RIGHT)
        end
        c:label(503,18,36,gas and "IGN" or "RX")
        text(624*sx,15*sy,gas and (d.ignition==nil and "--" or d.ignition and "ON" or "OFF") or valueText(d.rx1,1).." V",
            85*sx,26*sy,gas and d.ignition~=nil and (d.ignition and c.good or COLORS.red)
                or d.rx1Low and COLORS.red or c.fg,RIGHT)
        c:label(503,46,36,"TX")
        text(624*sx,43*sy,valueText(d.tx,1).." V",85*sx,26*sy,c.fg,RIGHT)
        c:box(641,18,1,51,c.rule)
        text(776*sx,17*sy,timerText(d.timer),127*sx,44*sy,c.fg,RIGHT,w.valueFont)
        c:label(776,52,127,"FLIGHT TIME",nil,RIGHT)
        c:box(24,87,752,1,c.rule)
        c:box(24,344,752,1,c.rule)
        if not c.hidden then
            c:box(287,106,1,220,c.rule)
            if w.modelImage then
                local iw,ih=w.imageWidth or 290,w.imageHeight or 191
                local fit=math.min(244*sx/iw,181*sy/ih)
                RenderLCD.drawBitmap(round(146*sx-iw*fit/2),round(201*sy-ih*fit/2),w.modelImage,round(iw*fit),round(ih*fit))
            else
                c:label(146,176,244,"MODEL IMAGE",c.tint,CENTERED)
                c:label(146,207,244,w.imageError or "Choose model image in ETHOS",nil,CENTERED)
            end
            c:label(146,306,244,desc,nil,CENTERED)
        end
        return c
    end
end
function DeckCore.view.gas(w,p,sx,sy)
    local d=w.data
    local desc=(w.engineBrand~="" and w.engineBrand.." / " or "")..w.engineCC.." cc"..(w.engineCount>1 and " / "..w.engineCount.." engines" or "")
    local c=DeckCore.view.begin(w,p,sx,sy,"GASDECK",desc,true)
    local x,width=c.hidden and 24 or 312,c.hidden and 280 or 224
    local fuel,remaining=d.fuelPercent,d.fuelRemaining
    if d.fuelUncertain then fuel,remaining=d.fuelLastPercent,d.fuelLastKnown end
    local tint=d.fuelUncertain and DigitalEngine.lastFuel or d.fuelLow and COLORS.red or fuel and c.tint or COLORS.orange
    if d.fuelUncertain then
        c:label(x,103,width,sx<.5 and "LAST EST." or "LAST ESTIMATE")
    elseif d.flowHold and d.fuelLow and sx<.8 then
        c:label(x,103,width,"LOW FUEL",tint)
    else
        c:label(x,103,77,d.fuelLow and "LOW FUEL" or "FUEL",d.fuelLow and tint or nil)
        c:label(x+width,103,width-77,w.fuelMethod==2 and "FLOW EST." or w.fuelMethod==1 and "CONSUMED" or w.fuelMethod==3 and "VOLUME" or "% SENSOR",nil,RIGHT)
    end
    local mlWidth=(d.flowHold or d.fuelUncertain) and sx<.6 and 150 or 102
    local pad=mlWidth==150 and not c.hidden and 16 or 0
    c:num(x-pad,158,width+2*pad-mlWidth,77,valueText(fuel,0),"%",tint)
    text((x+width+pad)*sx,173*sy,valueText(remaining,0).." ml",mlWidth*sx,32*sy,d.fuelUncertain and tint or c.fg,RIGHT,w.valueFont)
    if d.fuelUncertain then
        DigitalEngine.flowNotice(d,x,235,width,43,sx,sy)
    else
        c:bar(x,232,width,14,fuel and fuel/100,w.fuelWarning/100,tint)
        c:label(x,265,width*.48,"RES "..w.fuelWarning.."%")
        c:label(x+width,265,width*.52,w.tankCapacity.." ml",nil,RIGHT)
    end
    if d.flowHold then
        DigitalEngine.flowNotice(d,x-pad,294,width+2*pad,39,sx,sy)
    elseif not fuel and not d.fuelUncertain then
        local why=d.fuelNote
        if why=="CAPACITY - USED / EST" then why="NO FUEL COUNTER"
        elseif w.fuelMethod>2 then why="NO FUEL DATA" end
        c:label(x,305,width,why or "NO FUEL DATA",COLORS.orange)
    else
        c:label(x,305,58,"FLOW")
        text((x+width)*sx,299*sy,valueText(d.flow,1).." ml/min",(width-58)*sx,30*sy,c.fg,RIGHT)
    end
    if c.hidden then
        c:label(377,127,160,"RX TOTAL")
        c:num(377,149,162,46,valueText(d.current,2),"A")
        c:label(377,239,160,"RX USED")
        c:num(377,261,162,46,valueText(d.used,0),"mAh")
    end
    local rx=c.hidden and 552 or 574
    for i=1,2 do
        local y=(c.hidden and 169 or 137)+(i-1)*54
        if i==1 and (d.rx1Status or d.rx2Status) then y=y-18 end
        local k="rx"..i
        local status=d[k.."Status"]
        if status then
            local remaining=d[k.."Remaining"]
            c:label(rx,y-23,776-rx-(remaining and 95 or 0),status)
            if remaining then c:label(776,y-23,95,valueText(remaining,0).." mAh",nil,RIGHT) end
        end
        local v=d[k.."Percent"]
        local tone=batteryColor(v,w.rxReserve,d[k.."Band"],c.good)
        local reset=d[k.."CounterReset"] and w[k.."Method"]==1
        c:label(rx,y+2,54,not status and d[k.."Estimated"] and "RX"..i.." EST" or "RX "..i)
        c:num(rx+56,y-3,95,35,valueText(d[k],2),"V",d[k.."Dead"] and COLORS.red)
        text(776*sx,(y-2)*sy,reset and "RESET" or valueText(v,0).."%",61*sx,31*sy,reset and COLORS.red or tone,RIGHT)
        c:bar(rx,y+35,776-rx,6,v and v/100,nil,tone)
    end
    if not c.hidden then
        c:box(rx,244,202,1,c.rule)
        c:label(rx,250,202,"RX TOTAL")
        text(rx*sx,271*sy,valueText(d.current,2).." A   /   "..valueText(d.used,0).." mAh",202*sx,27*sy,c.fg)
    end
    local reset=d.rx1CounterReset and w.rx1Method==1 or d.rx2CounterReset and w.rx2Method==1
    local heat=d.engineHeat
    local alert=w.preview and "PREVIEW / ALERTS OFF" or reset and "CHECK RX COUNTER" or d.rxLow and "LOW RX BATTERY"
        or heat and HEAT_TEXT[heat]
    if alert then c:label(rx,305,776-rx,alert,w.preview and c.tint or (d.rxLow or heat==2) and COLORS.red or COLORS.orange) end
    local n=w.rpmCount+w.tempCount
    for i=1,w.rpmCount do
        local v,peak=d["rpm"..i],w.peakRPM[i]
        local ratio=v and v/w.rpmMaximum
        local danger=ratio and ratio*100>=w.redZone
        c:gauge(i,n,d["rpmName"..i] or "RPM "..i,valueText(v,0),"rpm",ratio,w.redZone/100,
            peak and "MAX "..valueText(peak,0) or "0 - "..w.rpmMaximum.." rpm",danger and COLORS.red or nil,
            danger and COLORS.red or c.tint,w.meterStyle==1)
    end
    for i=1,w.tempCount do
        local v=d["temp"..i]
        local warn,crit=tempLimits(w,i)
        local tone=tempTone(w,i,v)
        local fahrenheit=w.tempUnit==2
        local unit=fahrenheit and "°F" or "°C"
        local limit=math.max(200,crit)
        local threshold=v and v>=crit and crit or warn
        c:gauge(w.rpmCount+i,n,d["tempName"..i] or "TEMP "..i,valueText(fahrenheit and v and v*9/5+32 or v,0),unit,
            v and v/limit,threshold/limit,(v and v>=crit and "CRIT " or "WARN ")..valueText(fahrenheit and threshold*9/5+32 or threshold,0).." "..unit,tone,tone or c.tint)
    end
end

local function render(widget, width, height)
    SURFACE_WIDTH,SURFACE_HEIGHT=width,height
    local sx,sy=width/800,height/480
    local colors,data=palette(widget),widget.data
    rect(0,0,width,height,colors.background)
    widget.graphWidth,widget.graphHeight=width,height
    if widget.diagnosticsVisible then paintDiagnostics(widget,colors,sx,sy);return end
    if widget.logVisible then paintFlight(widget,colors,sx,sy);return end
    if widget.displayStyle==2 then DigitalEngine.paint(widget,colors,sx,sy);return end
    DeckCore.view.gas(widget,colors,sx,sy)
end

local function paint(widget)
    if not validWidget(widget) then return end
    ensureConfig(widget)
    local width, height = lcd.getWindowSize()
    if not finite(width) or not finite(height) or width <= 0 or height <= 0 then
        DisplayControl.clear(widget); return
    end
    DisplayControl.check(widget, os.clock())
    if not validWidget(widget) then return end
    keepFocus(widget, width, height)
    if not validWidget(widget) then return end
    if DisplayControl.fullScreenNotice(widget, width, height, "GasDeck") then return end
    local state, key = widget.displayControl, DisplayFrame.key(widget, width, height)
    if state.frame and state.frame.signature ~= key then DisplayControl.clear(widget) end
    local held, epoch = state.holdUntil ~= nil, state.epoch or 0
    local frame = held and state.frame or nil
    -- Even a nested live paint must isolate itself from an outer capture.
    local previousLCD, previousFrame = RenderLCD, DisplayFrame.active
    RenderLCD, DisplayFrame.active = lcd, nil
    local ok, problem
    if frame then
        ok, problem = pcall(DisplayFrame.replay, frame)
    else
        if held then
            frame = {commands = {}, count = 0, textBytes = 0, signature = key, epoch = epoch}
            RenderLCD, DisplayFrame.active = DisplayFrame.proxy, frame
        end
        ok, problem = pcall(render, widget, width, height)
        if ok and held then DisplayFrame.finish(frame) end
    end
    RenderLCD, DisplayFrame.active = previousLCD, previousFrame
    if not ok then DisplayControl.clear(widget); error(problem, 0) end
    if held and frame and validWidget(widget) and widget.displayControl == state
        and state.holdUntil and (state.epoch or 0) == epoch then
        if frame.overflow or DisplayFrame.key(widget, width, height) ~= key then
            DisplayControl.clear(widget)
        else state.frame = frame end
    end
end


-- Discard the affected check immediately, even when the pilot switches a
-- field back before wakeup. Appearance and logging edits leave both intact.
local function setField(w,key,value)
    if key=="flowHoldSeconds" then
        if not finite(value) then return end
        value=clamp(round(value),FLOW_HOLD[3],FLOW_HOLD[4])
    end
    if key=="smartWarn" or key=="smartCritical" then
        if not finite(value) then return end
        local def=SETTING_MAP[key]
        value=clamp(round(value),def[3],def[4])
        if key=="smartWarn" then w.smartCritical=math.min(value-1,w.smartCritical)
        else w.smartWarn=math.max(value+1,w.smartWarn) end
    end
    -- Skip the gap between blank and the original 100 mAh minimum.
    if (key=="rx1Capacity" or key=="rx2Capacity") and value>0 and value<100 then
        value=w[key]==0 and 100 or 0
    end
    if w[key]~=value then
        if key=="preview" or key=="ignitionSource" or key=="ignitionThreshold" then
            w.rx1Smart,w.rx2Smart=nil,nil
        elseif key=="flowSource" and w.fuelMethod==2 then w.fuelState=nil
        elseif key:sub(1,3)=="rx1" then w.rx1Smart=nil
        elseif key:sub(1,3)=="rx2" then w.rx2Smart=nil end
    end
    w[key]=value
end
local function numberField(widget,label,key,low,high,suffix,step,onChanged)
    local generation=widget.configGeneration
    local formModel=FormLifecycle.buildModel(widget,modelKey)
    FormLifecycle.attach(widget,function() widget=nil;onChanged=nil;end)
    local definition=SETTING_MAP[key]
    if definition and definition[3] then low,high=definition[3],definition[4] end
    local line=form.addLine(label,widget.configPanel)
    local field=form.addNumberField(line,nil,low,high,function() return widget and widget[key] or 0 end,function(value) if not FormLifecycle.current(widget,generation,formModel,modelKey,validWidget) then return end; setField(widget,key,value)
        if key=="signalMinimum" then widget.signalMaximum=math.max(value+1,widget.signalMaximum) end
        if key=="signalMaximum" then widget.signalMinimum=math.min(value-1,widget.signalMinimum) end
        if key=="throttleMinimum" then widget.throttleMaximum=math.max(value+1,widget.throttleMaximum) end
        if key=="throttleMaximum" then widget.throttleMinimum=math.min(value-1,widget.throttleMinimum) end
        for _,keys in ipairs(TEMP_LIMITS) do
            if key==keys[1] then widget[keys[2]]=math.max(value+1,widget[keys[2]]) end
            if key==keys[2] then widget[keys[1]]=math.min(value-1,widget[keys[1]]) end
        end
        if key=="tankCapacity" then widget.fuelLoaded=math.min(value,widget.fuelLoaded) end
        if key=="fuelLoaded" then widget.fuelLoaded=math.min(value,widget.tankCapacity) end
        for channel=1,3 do
            local prefix=channel==1 and "rf" or "rf"..channel
            for _,unit in ipairs({"DB","Percent"}) do
                if key==prefix.."Warn"..unit then
                    widget[prefix.."Critical"..unit]=math.min(value,widget[prefix.."Critical"..unit])
                    widget["rf"..channel.."Profile"]=3
                elseif key==prefix.."Critical"..unit then
                    widget[prefix.."Warn"..unit]=math.max(value,widget[prefix.."Warn"..unit])
                    widget["rf"..channel.."Profile"]=3
                end
            end
        end
        changed(widget,true)
        if onChanged and validWidget(widget) and widget.configGeneration==generation then onChanged() end
    end)
    if suffix then field:suffix(suffix) end
    if step then field:step(step) end
    return field
end
local function choiceField(widget,label,key,choices,onChanged)
    local generation=widget.configGeneration
    local formModel=FormLifecycle.buildModel(widget,modelKey)
    FormLifecycle.attach(widget,function() widget=nil;onChanged=nil;end)
    local line=form.addLine(label,widget.configPanel)
    return form.addChoiceField(line,nil,choices,function() return widget and widget[key] or 1 end,function(value)
        if not FormLifecycle.current(widget,generation,formModel,modelKey,validWidget) then return end
        setField(widget,key,value);changed(widget,true)
        if onChanged and validWidget(widget) and widget.configGeneration==generation then onChanged() end
    end)
end
local function colorField(widget,label,key)
    local generation=widget.configGeneration
    local formModel=FormLifecycle.buildModel(widget,modelKey)
    FormLifecycle.attach(widget,function() widget=nil;end)
    local line=form.addLine(label,widget.configPanel)
    form.addColorField(line,nil,function() return widget and widget[key] or 0 end,function(value) if not FormLifecycle.current(widget,generation,formModel,modelKey,validWidget) then return end; widget[key]=value;changed(widget) end)
end
showProblem=function(message)
    FormLifecycle.openDialog({title="GasDeck",message=message,buttons={{label="OK",action=function() return true end}}})
end
local function askAction(widget,action,title,message,guard)
    if not validWidget(widget) then return end
    local safe,problem=(guard or safeGroundAction)(widget)
    if not validWidget(widget) then return end
    if not safe then showProblem(problem);return end
    local key=modelKey()
    if not validWidget(widget) then return end
    FormLifecycle.openDialog({title=title,message=message,buttons={{label="Cancel",action=function() return true end},
        {label="Confirm",action=function()
            if not validWidget(widget) then return true end
            local currentKey=modelKey()
            if not validWidget(widget) or currentKey~=key then return true end
            local ok,reason=action(widget)
            if not ok then
                -- Close this dialog before showing the reason on the next
                -- wakeup: opening a nested dialog inside Confirm is unreliable.
                if validWidget(widget) and modelKey()==key then
                    if validWidget(widget) then
                        widget.actionProblem={key=key,message=reason or "Action could not be completed."}
                    end
                end
                return true
            end
            lcd.invalidate();return true
        end}}})
end
local function reviewSmart(widget,index)
    local prefix="rx"..index
    local pack=widget[prefix.."Smart"]
    if widget.preview then showProblem("Exit preview before checking a live pack.");return end
    if widget[prefix.."Method"]~=4 or not pack or modelKey()~=widget.configKey then
        showProblem("Waiting for RX"..index.." data. Reopen the menu after the check.");return
    end
    local title="RX"..index.." Smart Fuel"
    local message,ticket=SmartFuel.review(pack.state)
    if not ticket then
        FormLifecycle.openDialog({title=title,message=message,buttons={{label="OK",action=function() return true end}}})
        return
    end
    askAction(widget,function(w)
        local key=modelKey()
        local ground,idleStatus=smartGround(w,ignitionReading(w))
        local args=smartArgs(w,prefix,pack.args,key,ground,idleStatus)
        if not validWidget(w) or w.preview or w[prefix.."Method"]~=4 or w[prefix.."Smart"]~=pack then
            return false,"Pack setup changed. Check this pack again."
        end
        local ok,reason=SmartFuel.confirm(pack.state,ticket,os.clock(),args)
        if validWidget(w) then w.nextPoll,w.refresh=0,true end
        return ok,reason
    end,title,message)
end
local function configureFields(widget)
    if not validWidget(widget) then return end
    widget.navigation = nil
    DisplayControl.clear(widget)
    widget.configGeneration=(widget.configGeneration or 0)+1
    local generation=widget.configGeneration
    local bindings={}
    local formModel=FormLifecycle.buildModel(widget,modelKey)
    FormLifecycle.begin(widget,formModel,function()
        for index=1,#bindings do bindings[index]=nil end
        widget=nil
    end)
    -- ETHOS keeps source choices while disabled. Keep field handles local to
    -- this form so an old picker callback cannot update a replacement form.
    local function currentForm()
        return FormLifecycle.current(widget,generation,formModel,modelKey,validWidget)
    end
    local function bind(field,active)
        bindings[#bindings+1]={field=field,active=active}
    end
    local function refreshFields()
        -- One check for the whole form keeps a press within the ETHOS instruction limit.
        if not currentForm() then return end
        for _,binding in ipairs(bindings) do
            local field=binding.field
            if binding.text then
                if field and type(field.value)=="function" then field:value(binding.text()) end
            elseif field and type(field.enable)=="function" then field:enable(binding.active()) end
        end
    end
    cancelAutoLog(widget)
    widget.configPanel=nil
    local function group(label)
        widget.configPanel=form.addExpansionPanel(label);widget.configPanel:open(false)
    end
    local function note(message) return FormLifecycle.text(widget.configPanel,message) end
    note("GasDeck "..VERSION)
    local function boolean(label,key)
        local line=form.addLine(label,widget.configPanel)
        form.addBooleanField(line,nil,function() if currentForm() then return widget[key] end;return false end,function(value) if not currentForm() then return end; setField(widget,key,value);cancelAutoLog(widget);changed(widget,true)
        end)
    end
    local function sourceField(label,key,active)
        local line=form.addLine(label,widget.configPanel)
        local field=form.addSourceField(line,nil,function() if currentForm() then return widget[key] end;return nil end,function(value)
            if not currentForm() or (active and not active()) then return end
            local source=selectedSource(value)
            if not currentForm() or (active and not active()) then return end
            SourcePersistence.selected(widget,key); widget.sourceEdited=true
            setField(widget,key,source);changed(widget,true)
        end)
        if active then bind(field,active) end
    end
    local function stringField(label,key,dirty)
        local line=form.addLine(label,widget.configPanel)
        form.addTextField(line,nil,function() if currentForm() then return widget[key] end;return "" end,function(value) if not currentForm() then return end; widget[key]=(value or ""):sub(1,256)
            if dirty then widget[dirty]=true end
            changed(widget,true)
        end)
    end
    if widget.configError and widget.configError~="Model changed; reopen widget" then note(widget.configError) end
    local sourceNotice=SourcePersistence.notice(widget)
    if sourceNotice then note(sourceNotice) end
    -- Tuning fields are built only on request. Each field adds native callbacks,
    -- and ETHOS 26.1.2 keeps those after Configure closes.
    local advanced=widget.showAdvanced==true
    local advancedLine=form.addLine("Advanced settings",widget.configPanel)
    form.addBooleanField(advancedLine,nil,function() if currentForm() then return widget.showAdvanced==true end;return false end,
        function(value) if currentForm() then widget.showAdvanced=value==true end end)
    note("Change applies when Configure reopens.")
    group("Sensor setup")
    if type(system.getSources)=="function" then
        SourcePersistence.offer(widget,formModel,widget.configPanel,currentForm,note,function(selections)
            for key,source in pairs(selections) do setField(widget,key,source) end
            widget.fuelState=nil
            changed(widget,true)
            refreshFields()
        end)
    end
    local sensor,finish=SensorSetup.open(widget,widget.configPanel,currentForm,function(key)
        return SourcePersistence.value(widget,key,widget[key],formModel)
    end,function(changes,methods)
        widget.sourceEdited=true
        -- An explicit removal arrives as false.
        for key,source in pairs(changes) do setField(widget,key,source or nil) end
        for key,value in pairs(methods) do setField(widget,key,value) end
        changed(widget,true)
        refreshFields()
    end,{bind=bind,advanced=advanced,hint="ETHOS Telemetry: create Consumption from RxCurrent.",
        active=function(key)
            local index=tonumber(key:match("%d"))
            if key:sub(1,2)=="rx" then
                local method=widget["rx"..index.."Method"]
                if key:find("Used",1,true) then return method==1 or method==4 end
                return method==(key:find("Current",1,true) and 4 or 2)
            elseif key:sub(1,3)=="rpm" then return index<=widget.rpmCount
            elseif key:sub(1,4)=="temp" then return index<=widget.tempCount
            elseif key=="fuelUsedSource" then return widget.fuelMethod==1
            elseif key=="fuelRemainingSource" then return widget.fuelMethod==3 or widget.fuelMethod==4 end
            return index<=widget.rfCount
        end,
        need=function(key)
            if key:sub(1,3)=="rx2" then return rxConfigured(widget,"rx2") or nil
            elseif key=="flowSource" then return widget.fuelMethod==2 or nil end
            return key:match("^rx1") or key:match("^fuel") or key:match("^rpm") or key:match("^temp")
        end,
        choose=function(role)
            return role=="rpm" and (widget.rpmCount>1 or widget.engineCount>1)
                or role=="temperature" and (widget.tempCount>1 or widget.engineCount>1)
        end,
        review=function(found)
            if found.rx1 and found.rx2 and found.rxused and
                ((widget.rx1Method==1 and not widget.rx1UsedSource) or (widget.rx2Method==1 and not widget.rx2UsedSource)) then
                return "Apply can set RX batteries to Voltage estimate."
            end
        end,
        methods=function(sources,changes) return sensorMethods(widget,sources,changes) end})
    note("RX batteries")
    sensor("rx1Source","RX1 voltage","rx1")
    sensor("rx2Source","RX2 voltage","rx2")
    -- TD18 combined consumption belongs in the total field only.
    sensor("currentSource","RX total current","rxcurrent")
    sensor("consumptionSource","RX total mAh","rxused")
    note("Separate RX meters, open when the method uses them.")
    for index=1,2 do
        local key,label="rx"..index,"RX"..index
        sensor(key.."UsedSource",label.." consumed mAh","rxused","active own")
        sensor(key.."CurrentSource",label.." current","rxcurrent","active own")
        sensor(key.."PercentSource",label.." battery %","percent","active own")
    end
    note("Fuel")
    sensor("flowSource","Fuel flow","flow")
    sensor("fuelUsedSource","Fuel used","volume","active")
    sensor("fuelRemainingSource","Fuel remaining","remaining","active")
    note("Engine")
    for index=1,4 do sensor("rpm"..index.."Source","RPM "..index,"rpm","active") end
    for index=1,4 do sensor("temp"..index.."Source","Temperature "..index,"temperature","active") end
    note("RF and other")
    for index=1,3 do
        sensor("rssi"..index.."Source","RF"..index.." (RSSI / VFR)","rf",index>1 and "active own" or "active")
        if advanced then sensor("graph"..index.."Source","Log RF"..index,"rf","active own copy") end
    end
    sensor("txSource","TX voltage","custom")
    sensor("powerSource","Power loss source","custom","copy")
    finish()
    group("Appearance")
    choiceField(widget,"Display style","displayStyle",{{"Deck",1},{"Digital",2}},refreshFields)
    bindings[#bindings+1]={field=note(""),text=function()
        return widget.displayStyle==2 and "Instrument focus: Engine" or ""
    end}
    stringField("Engine brand","engineBrand")
    numberField(widget,"Displacement","engineCC",0,1000,"cc",1)
    numberField(widget,"Engine count","engineCount",1,4,nil,1)
    choiceField(widget,"Background","backgroundMode",{{"Radio theme",1},{"Black",2},{"Custom",3}})
    colorField(widget,"Background color","backgroundColor");colorField(widget,"Accent color","accentColor")
    if advanced then stringField("Font file","fontPath","fontDirty") end
    choiceField(widget,"Image source","imageMode",{{"Selected model",1},{"Image file",2},{"Hidden",3}})
    local line=form.addLine("Image file",widget.configPanel)
    form.addFileField(line,nil,"/bitmaps/models","image+ext",function() return currentForm() and widget.imageName or "" end,
        function(value) if not currentForm() then return end; widget.imageName=value or "";widget.imageDirty=true;changed(widget) end)
    local cells={{"--",0}}
    for count=1,8 do cells[#cells+1]={count.."S",count} end
    local sensorNote="Sensors are chosen in Sensor setup."
    for index=1,2 do
        local prefix="rx"..index
        group("RX battery "..index)
        if index==1 then note(sensorNote) end
        choiceField(widget,"Chemistry",prefix.."Chemistry",{{"--",0},{"LiPo",1},{"LiFe",2}},refreshFields)
        choiceField(widget,"Cells",prefix.."Cells",cells,refreshFields)
        local function smart() return widget[prefix.."Method"]==4 end
        local capacity=numberField(widget,"Capacity",prefix.."Capacity",0,20000,nil,50,refreshFields)
        if type(capacity.text)=="function" then
            capacity:text(function(v) return v==0 and "--" or tostring(v).." mAh" end)
        else capacity:suffix("mAh") end
        choiceField(widget,"Remaining from",prefix.."Method",{{"Consumed mAh",1},{"Percent sensor",2},{"Voltage estimate",3},{"Smart Fuel",4}},refreshFields)
        bindings[#bindings+1]={field=note(""),text=function()
            if not rxConfigured(widget,prefix) then return "Choose chemistry, cells and capacity for this pack." end
            if smart() then
                if widget[prefix.."Chemistry"]~=1 then return "Smart Fuel requires a LiPo pack." end
                return "Use pack voltage and separate A and mAh. No BEC or RX total."
            end
            return widget[prefix.."Method"]==3 and "Remaining % is a voltage estimate." or ""
        end}
    end
    group("Ignition")
    sourceField("Ignition status","ignitionSource")
    if advanced then numberField(widget,"Ignition ON above","ignitionThreshold",-2048,2048,nil,1) end
    group("RPM / temperature")
    note(sensorNote)
    numberField(widget,"RPM displays","rpmCount",0,4,nil,1,refreshFields)
    numberField(widget,"Temp displays","tempCount",0,4,nil,1,refreshFields)
    choiceField(widget,"RPM style","meterStyle",{{"Numeric",1},{"Retro LCD",2}})
    if advanced then
        numberField(widget,"RPM scale max","rpmMaximum",1000,100000,"rpm",500)
        numberField(widget,"RPM red zone","redZone",10,100,"%",1)
    end
    choiceField(widget,"Temperature unit","tempUnit",{{"Celsius",1},{"Fahrenheit",2}})
    group("Fuel / flowmeter")
    note(sensorNote)
    local function volumeFuel() return widget.fuelMethod==1 or widget.fuelMethod==3 end
    local function integratedFuel() return widget.fuelMethod==2 end
    choiceField(widget,"Tank value from","fuelMethod",{{"Capacity - consumed",1},{"Integrate flow",2},{"Remaining volume",3},{"Remaining percent",4}},refreshFields)
    numberField(widget,"Tank capacity","tankCapacity",10,20000,"ml",10)
    numberField(widget,"Refill amount","fuelLoaded",10,20000,"ml",10)
    if advanced then
        choiceField(widget,"Flow input units","flowUnit",{{"Auto",1},{"ml/min",2},{"L/min",3},{"ml/s",4}})
        bind(choiceField(widget,"Volume input units","volumeUnit",{{"Auto",1},{"ml",2},{"L",3}}),volumeFuel)
        bind(numberField(widget,"Flow calibration","flowCorrection",10,300,"%",1),integratedFuel)
        bind(numberField(widget,"Flow hold time","flowHoldSeconds",0,15,"s",1),integratedFuel)
    end
    line=form.addLine("Confirm refuel",widget.configPanel)
    form.addButton(line,nil,{text="Refuel...",press=function()
        if not currentForm() then return end
        askAction(widget,refuel,"Confirm fuel loaded?",tostring(widget.fuelLoaded).." ml. Use after filling the tank.",refuelAllowed)
    end})
    group("Alerts")
    boolean("Low RX battery alert","rxAlarm")
    boolean("Alert on estimate","alarmEstimate")
    numberField(widget,"RX battery reserve","rxReserve",1,90,"%",1)
    boolean("Low fuel alert","fuelAlarm")
    numberField(widget,"Fuel reserve","fuelWarning",1,50,"%",1)
    boolean("High temp alert","tempAlarm")
    -- The limits of a display added now appear when Configure reopens.
    for index=1,advanced and 4 or math.max(2,widget.tempCount) do
        local function active() return index<=widget.tempCount end
        local keys,label=TEMP_LIMITS[index],"Temp "..index
        bind(numberField(widget,label.." warning",keys[1],30,300,"C",1),active)
        bind(numberField(widget,label.." critical",keys[2],31,350,"C",1),active)
    end
    if advanced then
        numberField(widget,"Smart warning","smartWarn",2,100,"%",1)
        numberField(widget,"Smart critical","smartCritical",1,99,"%",1)
        numberField(widget,"Repeat interval","alertInterval",1,600,"s",1)
        stringField("Audio folder","audioFolder")
        for _,definition in ipairs({{"RX battery WAV","rxSound"},{"Fuel WAV","fuelSound"},{"Temperature WAV","tempSound"}}) do
            local label,key=definition[1],definition[2]
            line=form.addLine(label,widget.configPanel)
            local folder=normalizeAudioFolder(widget.audioFolder)
            form.addFileField(line,nil,folder,"audio+ext",function() return currentForm() and widget[key] or "" end,function(value) if not currentForm() then return end; widget[key]=audioPath(folder,value);changed(widget,true)
            end)
        end
    end
    group("RF limits")
    numberField(widget,"RF displays","rfCount",1,3,nil,1,refreshFields)
    if advanced then
        numberField(widget,"RSSI scale min","signalMinimum",-150,199,"dB",1)
        numberField(widget,"RSSI scale max","signalMaximum",-149,200,"dB",1)
    end
    for channel=1,3 do
        local prefix=channel==1 and "rf" or "rf"..channel
        if advanced then
            choiceField(widget,"RF"..channel.." profile","rf"..channel.."Profile",{{"ACCESS / TD / TW",1},{"ACCST",2},{"Custom",3}})
            numberField(widget,"RF"..channel.." low RSSI",prefix.."WarnDB",-149,200,"dB",1)
            numberField(widget,"RF"..channel.." critical RSSI",prefix.."CriticalDB",-150,199,"dB",1)
            numberField(widget,"RF"..channel.." early VFR",prefix.."WarnPercent",1,100,"%",1)
            numberField(widget,"RF"..channel.." low VFR",prefix.."CriticalPercent",0,99,"%",1)
        end
    end
    group("Flight log")
    boolean("Enable log","logEnabled")
    sourceField("Throttle source","throttleSource")
    sourceField("Airborne gate","airborneSource")
    if advanced then
        numberField(widget,"Throttle low (raw)","throttleMinimum",-2048,2047,nil,1)
        numberField(widget,"Throttle high (raw)","throttleMaximum",-2047,2048,nil,1)
        numberField(widget,"Flight minimum","flightMinimum",60,3600,"s",10)
        numberField(widget,"Throttle gate","throttleThreshold",10,100,"%",1)
        numberField(widget,"High throttle time","highThrottleSeconds",1,120,"s",1)
        numberField(widget,"Power loss delay","endDelay",3,120,"s",1)
    end
    boolean("Auto-open log","autoLogEnabled")
    if advanced then numberField(widget,"Extra log delay","autoLogDelay",0,120,"s",1) end
    choiceField(widget,"Flight time from","timerMode",{{"GasDeck flight session",1},{"ETHOS timer",2}})
    sourceField("ETHOS timer","timerSource")
    line=form.addLine("Reset live peaks",widget.configPanel)
    form.addButton(line,nil,{text="Reset...",press=function()
        if not currentForm() then return end
        widget.peakRPM,widget.peakTemp={},{}
        changed(widget)
    end})
    line=form.addLine("Reset flight count",widget.configPanel)
    form.addButton(line,nil,{text="Reset...",press=function()
        if not currentForm() then return end
        askAction(widget,function(w)
            local safe,problem=safeGroundAction(w)
            if not safe then return false,problem end
            local session=w.flightSession
            if not session or session.current then return false,"Wait for ignition OFF to end the session." end
            session.count=0;session.pending,session.attempts,session.retryAt=true,0,0
            w.refresh=true;return true
        end,"Reset model count?",widget.data.modelName or "Current model")
    end})
    group("Preview")
    boolean("Synthetic preview","preview")
    widget.configPanel=nil
    refreshFields()
end
local function configure(widget)
    if validWidget(widget) then ensureConfig(widget) end
    return FormLifecycle.configure(widget,configureFields,validWidget)
end
local function destroy(widget)
    if not validWidget(widget) then return end
    FormLifecycle.release(widget)
    widget.navigation = nil
    widget.displayControl = nil
    widget.sourceFallback, widget.sourceReadModel = nil, nil
    widget.destroyed = true
    widget.autoLogSession, widget.autoLogSeen, widget.autoLogDue = nil, nil, nil
    local heldResources = widget.modelImage ~= nil or widget.valueFont ~= nil
    widget.modelImage, widget.valueFont, widget.flightSession = nil, nil, nil
    widget.fuelState,widget.soundCache,widget.peakRPM,widget.peakTemp=nil,nil,nil,nil
    widget.metadata,widget.batteryStates,widget.alertStates,widget.limitStates=nil,nil,nil,nil
    widget.rx1Smart,widget.rx2Smart=nil,nil
    widget.focusRepaintAt = nil
    widget.rfGraphs, widget.rfGraphWork = nil, nil
    if FLIGHT_SESSION and FLIGHT_SESSION.owner == widget then
        FLIGHT_SESSION.owner, FLIGHT_SESSION.lastClock = nil, nil
        if FLIGHT_SESSION.current then FLIGHT_SESSION.current.running = false end
    end
    -- Release native bitmap/font memory promptly; nothing to release needs no full GC.
    if heldResources then collectResources() end
end


local function menu(widget)
    if not validWidget(widget) then return {} end
    ensureConfig(widget)
    widget.navigation = nil
    DisplayControl.hold(widget, os.clock())
    local rows = {
        {(widget.logVisible or widget.diagnosticsVisible) and "Dashboard" or "Flight log",function()
            if not validWidget(widget) then return end
            cancelAutoLog(widget)
            if widget.diagnosticsVisible then widget.logVisible=false else widget.logVisible=not widget.logVisible end
            widget.diagnosticsVisible,widget.refresh=false,true;lcd.invalidate()
        end},
        {"Refuel...",function()
            if not validWidget(widget) then return end
            askAction(widget,refuel,"Confirm fuel loaded?",tostring(widget.fuelLoaded).." ml. Use after filling the tank.",refuelAllowed) end},
    }
    local smart1,smart2=widget.rx1Method==4,widget.rx2Method==4
    if not (smart1 or smart2) or widget.rx1Method==1 or widget.rx2Method==1 then
        local name=smart1 and "RX2 battery" or smart2 and "RX1 battery" or "RX batteries"
        rows[#rows+1]={"Accept "..name.."...",function()
            if not validWidget(widget) then return end
            askAction(widget,acceptRxCounters,"Accept "..name.."?","Check battery charge and mAh. Ignition must be OFF.") end}
    end
    for index=1,2 do
        if widget["rx"..index.."Method"]==4 then
            rows[#rows+1]={"Accept RX"..index.." battery...",function() reviewSmart(widget,index) end}
        end
    end
    for _, row in ipairs(rows) do
        local action = row[2]
        row[2] = function(...)
            if not validWidget(widget) then return end
            DisplayControl.clear(widget)
            return action(...)
        end
    end
    return FormLifecycle.relay(rows, true)
end
-- The small loader calls this only after the last GasDeck widget is destroyed,
-- normally at a model switch. The flight count is already on the SD card; session
-- details and graphs exist only in RAM and are not kept for a model that is no
-- longer active. Finish an unsaved count first, then drop the RAM log. Keep this
-- file loaded only while that count still cannot be saved, so it is never lost.
local function keepLoaded()
    local session=FLIGHT_SESSION
    if session and session.pending==true then saveCounter(session) end
    if session and session.pending==true then return true end
    FLIGHT_SESSION=nil
    return false
end
-- Shared with the loader. Callbacks that ETHOS still holds reach these tables,
-- so the loader reuses this copy instead of compiling a second one.
local LOADER={keepLoaded=keepLoaded}
FormLifecycle.loader,DeckCore.loader=LOADER,LOADER
-- ETHOS calls init() without arguments. The small loader passes its own
-- register function so this complete file can also be loaded on demand.
local function init(register)
    local spec={key="gdeck",name="GasDeck",create=create,paint=paint,wakeup=wakeup,
        configure=configure,read=read,write=write,menu=menu,destroy=destroy,event=event,persistent=true,title=false}
    if type(register)=="function" then register(spec,LOADER) else system.registerWidget(spec) end
end
return {init=init}
