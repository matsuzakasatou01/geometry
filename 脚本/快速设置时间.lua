script_name = "快速设置时间"
script_description = "给所有非注释对话行按样式设置时间，一般用于测试"
script_author = "松坂さとう"
script_version = "1.0"

function fake_timeline(subs)
    local counters = {}
    for i = 1,#subs do
        local line = subs[i]
        if line.class == "dialogue" and not line.comment then
            local count = counters[line.style] or 0
            line.start_time = count * 5000
            line.end_time = (count + 1) * 5000
            counters[line.style] = count + 1
            subs[i] = line
        end
    end
    aegisub.set_undo_point(script_name)
end

aegisub.register_macro(script_name,script_description,fake_timeline)