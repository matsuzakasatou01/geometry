script_name = "勾选取消注释"
script_description = "对选中的每一行的注释状态取反"
script_author = "松坂さとう"
script_version = "1.0"

function comment(subs,sel)
    for _,i in ipairs(sel) do
        local line = subs[i]
        if line.comment then
            line.comment = false
        else
            line.comment = true
        end
        subs[i] = line
    end
end

aegisub.register_macro(script_name,script_description,comment)