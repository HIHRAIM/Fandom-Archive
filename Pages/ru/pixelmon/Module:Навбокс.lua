local p = {}

local NAMES = {
	section = 'Раздел',
	sub = 'Подраздел',
	row = 'Строка',
	title = 'Заголовок',
	collapsed = {'Свёрнут', 'Свернут'},
	template = 'Шаблон',
	default = 'Навигация',
}

local function clean(value)
	if value == nil then
		return nil
	end
	value = mw.text.trim(tostring(value))
	if value == '' then
		return nil
	end
	return value
end

local function section(store, index)
	index = tonumber(index)
	store[index] = store[index] or {subs = {}, order = {}}
	return store[index], index
end

local function collect(args)
	local store, order = {}, {}
	for key, value in pairs(args) do
		if type(key) == 'string' then
			local one = mw.ustring.match(key, '^' .. NAMES.section .. '%s+(%d+)$')
			if one then
				section(store, one).label = clean(value)
			end
			local subIndex, subPart = mw.ustring.match(key, '^' .. NAMES.sub .. '%s+(%d+)%.(%d+)$')
			if subIndex then
				local item = section(store, subIndex)
				subPart = tonumber(subPart)
				item.subs[subPart] = item.subs[subPart] or {}
				item.subs[subPart].label = clean(value)
			end
			local rowIndex, rowPart = mw.ustring.match(key, '^' .. NAMES.row .. '%s+(%d+)%.(%d+)$')
			if rowIndex then
				local item = section(store, rowIndex)
				rowPart = tonumber(rowPart)
				item.subs[rowPart] = item.subs[rowPart] or {}
				item.subs[rowPart].items = clean(value)
			end
			local plain = mw.ustring.match(key, '^' .. NAMES.row .. '%s+(%d+)$')
			if plain then
				section(store, plain).items = clean(value)
			end
		end
	end
	for index in pairs(store) do
		table.insert(order, index)
	end
	table.sort(order)
	for _, index in ipairs(order) do
		local item = store[index]
		for sub in pairs(item.subs) do
			table.insert(item.order, sub)
		end
		table.sort(item.order)
	end
	return store, order
end

local function arguments(frame)
	local args = {}
	for key, value in pairs(frame.args) do
		args[key] = value
	end
	local parent = frame:getParent()
	if parent then
		for key, value in pairs(parent.args) do
			args[key] = value
		end
	end
	return args
end

local function templateLink(frame, args)
	local source = clean(args[NAMES.template])
	if source then
		return source
	end
	local parent = frame:getParent()
	local name = parent and parent:getTitle() or nil
	if not name then
		return nil
	end
	local title = mw.title.new(name)
	if title and title.namespace == 10 then
		return title.fullText
	end
	return nil
end

local function isCollapsed(args)
	for _, name in ipairs(NAMES.collapsed) do
		if clean(args[name]) then
			return true
		end
	end
	return false
end

function p.navbox(frame)
	local args = arguments(frame)
	local store, order = collect(args)
	local root = mw.html.create('table'):addClass('pedia-nbox mw-collapsible')
	if isCollapsed(args) then
		root:addClass('mw-collapsed')
	end

	local head = root:tag('tr'):tag('th'):addClass('pedia-nbox__head'):attr('colspan', 3)
	local source = templateLink(frame, args)
	if source then
		head:tag('span'):addClass('pedia-nbox__src')
			:wikitext('[[' .. source .. '|<span class="ph-bold ph-brackets-curly"></span>]]')
	end
	head:tag('span'):addClass('pedia-nbox__title'):wikitext(clean(args[NAMES.title]) or NAMES.default)

	for _, index in ipairs(order) do
		local item = store[index]
		local rows = #item.order + (item.items and 1 or 0)
		if rows > 0 then
			local pending = item.label and rows or 0
			local function label(row)
				if pending > 0 then
					row:tag('td'):addClass('pedia-nbox__label'):attr('rowspan', pending)
						:wikitext(item.label)
					pending = 0
				end
			end
			if item.items then
				local row = root:tag('tr')
				label(row)
				row:tag('td'):addClass('pedia-nbox__items')
					:attr('colspan', item.label and 2 or 3):wikitext(item.items)
			end
			for _, sub in ipairs(item.order) do
				local entry = item.subs[sub]
				local row = root:tag('tr')
				label(row)
				if entry.label then
					row:tag('td'):addClass('pedia-nbox__sub'):wikitext(entry.label)
					row:tag('td'):addClass('pedia-nbox__items'):wikitext(entry.items or '')
				else
					row:tag('td'):addClass('pedia-nbox__items')
						:attr('colspan', item.label and 2 or 3):wikitext(entry.items or '')
				end
			end
		end
	end

	return tostring(root)
end

return p