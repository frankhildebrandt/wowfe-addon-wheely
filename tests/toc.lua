-- Read one "## Key: value" line from the TOC, as the client's addon list does.
local function Metadata(toc, key)
    return toc:match('\n## ' .. key .. ': ([^\r\n]+)')
end

-- Map a client texture path inside this addon to its file in the repository.
local function RepositoryFile(path)
    local relative = path:match('^Interface\\AddOns\\Wheely\\(.+)$')
    return relative and 'Wheely/' .. relative:gsub('\\', '/')
end

-- Without IconTexture the Forever addon list falls back to a question mark (AddonList.lua:393).
local function CheckIcon(tocPath)
    local toc = assert(io.open(tocPath, 'r'))
    local icon = Metadata(toc:read('*a'), 'IconTexture')
    toc:close()
    assert(icon, 'The addon list needs an icon')
    local file = assert(RepositoryFile(icon), 'The icon must ship inside the addon: ' .. icon)
    assert(file:match('%.tga$') or file:match('%.blp$'), 'The client only loads TGA or BLP icons: ' .. file)
    assert(io.open(file, 'rb'), 'The icon file is missing: ' .. file):close()
end

CheckIcon(...)
print('PASS: addon list icon ships with the addon')
