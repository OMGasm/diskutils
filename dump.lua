#!/usr/bin/env luajit

local function printf(...) print(string.format(...)) end

local function help(defs, code)
	printf('Usage: %s [args...] [images...]', arg[0])
	local maxlen = 0
	for i = 1, #defs do
		local def = defs[i]
		local long = #def.long + (def.args and #def.args.name or 1)
		maxlen = math.max(maxlen, long)
	end
	for i=1, #defs do
		local def = defs[i]
		local long = #def.long + (def.args and #def.args.name or -1)
		local padding = string.rep(' ', maxlen-long)
		local arg = def.args and ' '..def.args.name or ''
		printf('  -%s, --%s%s %s%s', def.short, def.long, arg, padding, def.text)
	end
	os.exit(code)
end

local function find(t, f) for k, v in pairs(t) do if f(k, v) then return k, v end end end

local function foo(defs, opts, v, files, arg2, m, n)
	if v == nil then		  help(defs, 2)
	elseif v.long == 'help' then	  help(defs, 0)
	elseif v.long == 'noeject' then	  opts.noeject = true
	elseif v.long == 'noclose' then	  opts.noclose = true
	elseif v.long == 'dryrun' then	  opts.dryrun = true
	elseif v.long == 'file' then
		if m == 2 and n == 0 then
			table.insert(files, arg2)
			return true
		else
			io.stderr:write('file must be last flag in short args\n')
			os.exit(3)
		end
	elseif v.long == 'blocksize' then
		if m == 2 and n ~= 0 then
			io.stderr:write('block size must be last flag in short args\n')
			os.exit(3)
		end
		local sn, u = string.match(arg2, v.args.pat)
		if sn then
			opts.blocksize = {sn=sn, u=u}
			return true
		else
			io.stderr:write('invalid size\n')
			os.exit(4)
		end
	end
end

local function argparse()
	local defs = {
		{	long='help', short='h', text='show this help' },
		{	long='noeject', short='E',
			text="don't automatically eject cd tray (implies noclose)"
		},
		{	long='noclose', short='C', text="don't automaticallu close cd tray" },
		{	long='dryrun', short='n',
			text="don't do anything other than printing steps to be taken"
		},
		{	long='file', short='f', args={name='<file>'},
			text="read image names from <file>"
		},
		{	long='blocksize', short='b',
			args={name='<size>', pat='^(%d+)([KMGTPEZYRQkmgtpezyrq]?[Bb]?)$'},
			text='block size to read/write, ie. 4M, 2KB, 3; refer to dd(1)'
		}
	}
	local names, files, opts = {}, {}, {}
	if #arg < 1 then
		help(defs, 1)
	end
	local i = 1
	while i <= #arg do
		local m = string.match(arg[i], '^-[-]?().+')
		if m == 3 then
			local _, v = find(defs, function(_, v)
				return string.sub(arg[i], m) == v.long
			end)
			if foo(defs, opts, v, files, arg[i+1], m) then
				i = i + 1
			end
		elseif m == 2 then
			for j=2, #arg[i] do
				local _, v = find(defs, function(_, v)
					return string.sub(arg[i], j, j) == v.short
				end)
				if foo(defs, opts, v, files, arg[i+1], m, #arg[i] - j) then
					i=i+1
				end
			end
		else
			table.insert(names, arg[i])
		end

		i=i+1
	end

	for n, t in pairs{names=names, files=files, opts=opts} do
		for k,v in pairs(t) do print(n,k,v) end
	end
end



function Main()
end

Main(argparse())

