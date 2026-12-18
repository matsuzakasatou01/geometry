script_name = "替换选中行的换行符和空格"
script_description = "把换行符和各种类型的空格都替换成半角空格"
script_author = "松坂さとう"
script_version = "1.0"

function replace_space(subs,sel)
    for _,i in ipairs(sel) do
        local line = subs[i]
        if not string.find(line.text,"\\\\N") then
            line.text = string.gsub(line.text,"\\N"," ")
        end
        line.text = string.gsub(line.text,"　"," ")
        line.text = string.gsub(line.text," +"," ")
        line.text = string.match(line.text,"^ *(.-) *$")
        subs[i] = line
    end
end

aegisub.register_macro(script_name,script_description,replace_space)