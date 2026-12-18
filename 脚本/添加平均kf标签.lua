script_name = "添加平均kf标签"
script_description = "给选中行添加平均kf标签"
script_author = "松坂さとう"
script_version = "1.2"

include("unicode.lua")

function add_kf(subs,sel)
	for _,i in ipairs(sel) do
		local l = subs[i]
		if not (string.find(l.text,"\\k%d+") or string.find(l.text,"\\kf%d+") or string.find(l.text,"\\ko%d+") or string.find(l.text,"\\K%d+")) then
			local text = ""
			local syl_n = unicode.len((string.gsub(l.text,"{[^}]*}","")))
			if syl_n > 0 then
				local duration = l.end_time - l.start_time
				local kf_value = math.floor(duration/10/syl_n)
				local pos = 1
				while pos <= #l.text do
					local tag_start,tag_end = string.find(l.text,"{[^}]*}",pos)
					local plain_end = tag_start and tag_start - 1 or #l.text
					for char in string.gmatch(string.sub(l.text,pos,plain_end),"[%z\1-\127\194-\244][\128-\191]*") do
						text = text..string.format("{\\kf%d}",kf_value)..char
					end
					if not tag_start then
						break
					end
					text = text..string.sub(l.text,tag_start,tag_end)
					pos = tag_end + 1
				end
				l.text = text
				subs[i] = l
			end
		end
	end
end

aegisub.register_macro(script_name,script_description,add_kf)