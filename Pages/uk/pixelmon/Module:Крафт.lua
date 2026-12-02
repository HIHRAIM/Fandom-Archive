local p = {}

local TEXT = {
	ru = { shapeless = 'Бесформенный рецепт: ингредиенты можно класть в любые ячейки' },
	uk = { shapeless = 'Безформний рецепт: інгредієнти можна класти в будь-які клітинки' },
}

local function pick(args, ...)
	for _, name in ipairs({ ... }) do
		local v = args[name]
		if v and mw.text.trim(v) ~= '' then
			return mw.text.trim(v)
		end
	end
	return nil
end

local function slot(value, large, count)
	local span = mw.html.create('span'):addClass('invslot')
	if large then
		span:addClass('invslot-large')
	end
	if not value then
		return span
	end
	local img, label, link = value:match('^([^;]*);([^;]*);?(.*)$')
	if not img then
		img, label, link = '', value, value
	end
	local item = span:tag('span'):addClass('invslot-item')
	local inner
	local pos = img:match('^inv:(%d+)$')
	if pos then
		pos = tonumber(pos) - 1
		local sprite = mw.html.create('span')
			:addClass('sprite inv-sprite')
			:attr('title', label)
			:css('background-position', string.format('-%dpx -%dpx', (pos % 32) * 32, math.floor(pos / 32) * 32))
		inner = tostring(sprite)
		if link ~= '' then
			inner = '[[' .. link .. '|' .. inner .. ']]'
		end
	elseif img ~= '' then
		inner = '[[Файл:' .. img .. '|32x32px|link=' .. link .. '|' .. label .. ']]'
	else
		local text = mw.html.create('span'):addClass('invslot-text'):attr('title', label):wikitext(label)
		inner = tostring(text)
		if link ~= '' then
			inner = '[[' .. link .. '|' .. inner .. ']]'
		end
	end
	item:wikitext(inner)
	if count and count ~= '1' then
		item:tag('span'):addClass('invslot-stacksize'):wikitext(count)
	end
	return span
end

function p.grid(frame)
	local args = frame:getParent().args
	local lang = mw.language.getContentLanguage():getCode()
	local text = TEXT[lang] or TEXT.ru
	local root = mw.html.create('div'):addClass('craft-gui')
	local input = root:tag('span'):addClass('mcui-input')
	for row = 1, 3 do
		local line = input:tag('span'):addClass('mcui-row')
		for _, col in ipairs({ 'A', 'B', 'C' }) do
			line:node(slot(pick(args, col .. row)))
		end
	end
	root:tag('span'):addClass('mcui-arrow')
	local out = pick(args, 'Выход', 'Вихід')
	local count = pick(args, 'Количество', 'Кількість')
	root:tag('span'):addClass('mcui-output'):node(slot(out, true, count))
	if pick(args, 'Бесформенный', 'Безформний') then
		root:tag('span'):addClass('mcui-shapeless'):attr('title', text.shapeless)
	end
	return tostring(root)
end

return p