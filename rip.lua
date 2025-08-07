#!/usr/bin/env luajit

local inn = '/dev/sr0'
local out

local argn = 1
while argn <= #arg do
	if arg[argn] == '--device' then
		argn=argn+1
		inn=arg[argn]
	else
		out = arg[argn]
		print(out)
		break
	end
	argn=argn+1
end


local function printf(...) io.write(string.format(...)) end

local sec = 2048
local mb4=4*1024^2

local cd = assert(io.open(inn, 'rb'))
local en = cd:seek('end')
cd:seek('set', 0)
local iso = assert(io.open(out, 'ab'))

printf('%dMB, %d sectors\n', math.ceil(en/1024^2), en/sec)

local buffer = require'string.buffer'

local buf = buffer.new(4*1024^2)
local sectors = en/sec
local existing = iso:seek('end')
local exsec = existing/sec + 1
for i = exsec, sectors do
	local failed = true
	for try=1,10 do
		cd:seek('set', (i-1)*sec)
		local block = cd:read(sec)
		if block then
			buf:put(block)
			failed = false
			break
		else
			printf('failed to read sector %d, attempt(%d/10)\n', i, try)
		end
	end
	if failed then break end

	printf('\rread %d/%d', i*sec/1024^2, en/1024^2)
	if #buf >= mb4 then
		iso:write(buf)
		buf:reset()
	end
end
iso:write(buf)
print('done?')
