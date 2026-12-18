script_name = "平移位置"
script_description = "平移所选行在画面中的位置"
script_author = "松坂さとう"
script_version = "1.0"

include("karaskel.lua")

local function round3(num)
    return math.floor(num*1000+0.5)/1000
end

local function shift(v,d)
    return round3(tonumber(v)+d)
end

local function proc_pos(text,dx,dy)
    return text:gsub("\\ *pos *%( *([-.%d]+) *, *([-.%d]+) *%)",
    function(x,y)
        return string.format("\\pos(%s,%s)",shift(x,dx),shift(y,dy))
    end)
end

local function proc_move(text,dx,dy)
    return text:gsub("\\ *move *%( *([-.%d]+) *, *([-.%d]+) *, *([-.%d]+) *, *([-.%d]+) *([^%)]*)%)",
    function(x1,y1,x2,y2,time)
        return string.format("\\move(%s,%s,%s,%s%s)",shift(x1,dx),shift(y1,dy),shift(x2,dx),shift(y2,dy),time)
    end)
end

local function proc_org(text,dx,dy)
    return text:gsub("\\ *org *%( *([-.%d]+) *, *([-.%d]+) *%)",
    function(x,y)
        return string.format("\\org(%s,%s)",shift(x,dx),shift(y,dy))
    end)
end

local function proc_clip(text,dx,dy)
    local function handler(prefix,inner)
        local nums = {}
        for n in inner:gmatch("[-.%d]+") do
            nums[#nums+1] = n
        end
        local leftover = inner:gsub("[-.%d%s,]","")
        if leftover == "" and #nums == 4 then
            return string.format("%s(%s,%s,%s,%s)",prefix,shift(nums[1],dx),shift(nums[2],dy),shift(nums[3],dx),shift(nums[4],dy))
        else
            local scale_part = ""
            local body = inner
            if inner:find("^ *[-.%d]+ *,") then
                local s = inner:match("^ *([-.%d]+) *,")
                scale_part = s..","
                body = inner:sub(inner:find(",")+1)
            end
            local idx = 0
            local out = body:gsub("[-.%d]+",function(num)
                idx = idx + 1
                if idx % 2 == 1 then
                    return shift(num,dx)
                else
                    return shift(num,dy)
                end
            end)
            return string.format("%s(%s%s)",prefix,scale_part,out)
        end
    end
    text = text:gsub("(\\ *iclip) *%(([^%)]*)%)",handler)
    text = text:gsub("(\\ *clip) *%(([^%)]*)%)",handler)
    return text
end

local function default_pos(line,xres,yres,an,styleref)
    local m = line.text:match("\\ *an *(%d)")
    if m then
        an = tonumber(m)
    end
    local ml = line.margin_l ~= 0 and line.margin_l or styleref.margin_l
    local mr = line.margin_r ~= 0 and line.margin_r or styleref.margin_r
    local mv = line.margin_t ~= 0 and line.margin_t or styleref.margin_t
    local x
    if an % 3 == 1 then
        x = ml
    elseif an % 3 == 2 then
        x = ml+(xres-ml-mr)/2
    else
        x = xres-mr
    end
    if an <= 3 then
        return x,yres-mv
    elseif an <= 6 then
        return x,yres/2
    else
        return x,mv
    end
end

local function is_skippable(line)
    if line.comment then
        return true
    elseif line.effect:headtail():lower() == "code" or line.effect:headtail():lower() == "template" then
        return true
    end
    return false
end

function translate_position(subs,sel)
    if #sel == 0 then
        aegisub.cancel()
    end
    local dialog = {
        {class = "label",label = " x 偏移量：",x = 0,y = 0},
        {class = "intedit",name = "dx",value = 0,x = 1,y = 0},
        {class = "label",label = " y 偏移量：",x = 0,y = 1},
        {class = "intedit",name = "dy",value = 0,x = 1,y = 1}
    }
    local button,result = aegisub.dialog.display(
        dialog,
        {"确定","取消"},
        {ok = "确定",cancel = "取消"}
    )
    if button ~= "确定" then
        aegisub.cancel()
    end
    local dx,dy = result.dx,result.dy
    if dx == 0 and dy == 0 then
        aegisub.cancel()
    end
    for i,li in ipairs(sel) do
        aegisub.progress.set(i/#sel*100)
        local line = subs[li]
        if not is_skippable(line) then
            local text = line.text
            if not text:find("\\ *pos *%(") and not text:find("\\ *move *%(") then
                local meta,styles = karaskel.collect_head(subs)
                karaskel.preproc_line(subs,meta,styles,line)
                local px,py = default_pos(line,meta.res_x,meta.res_y,styles[line.style].align,line.styleref)
                px,py = round3(px),round3(py)
                local pos = "{\\pos("..px..","..py..")"
                if text:find("^{") then
                    text = pos..text:sub(2)
                else
                    text = pos.."}"..text
                end
            end
            text = proc_pos(text,dx,dy)
            text = proc_move(text,dx,dy)
            text = proc_org(text,dx,dy)
            text = proc_clip(text,dx,dy)
            line.text = text
            subs[li] = line
        end
    end
    aegisub.set_undo_point(script_name.."   x : "..dx.."   y : "..dy)
end

aegisub.register_macro(script_name,script_description,translate_position)