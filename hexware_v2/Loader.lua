local importPath = 'importAssets/hexware_v2'

local gameFolderDirectory = loadfile(importPath .. '/directory.lua')()

local finalLoadStr = ''

local placeId = game.PlaceId
local gameFolderName = gameFolderDirectory[placeId]

local basePath = importPath .. '/games/universal/base.lua'

if isfile(basePath) then
    finalLoadStr = readfile(basePath)
end

local gameFolderPath = importPath .. '/games/' .. (gameFolderName or 'universal')
local excludePath = gameFolderPath .. '/exclude'
local excludedModules = {}

local loadedPaths = {}
local loadedContents = {}

if not isfolder(gameFolderPath) then
    gameFolderPath = importPath .. '/games/universal'
elseif isfolder(gameFolderPath) and isfile(gameFolderPath .. '/base.lua') then
    finalLoadStr = readfile(gameFolderPath .. '/base.lua')
end

if isfile(excludePath) then
    for line in readfile(excludePath):gmatch('[^\r\n]+') do
        line = line:match('^%s*(.-)%s*$')

        if line ~= '' then
            excludedModules[line:lower()] = true
        end
    end
end

local function getName(path)
    return path:match('[^/\\]+$') or path
end

local function getSerial(path)
    local name = getName(path)

    return tonumber(name:match('^(%d+)_')) or 999
end

-- Sort category folders
local function sortCategories(a, b)
    local nameA = getName(a)
    local nameB = getName(b)

    local serialA = getSerial(a)
    local serialB = getSerial(b)

    if serialA == serialB then
        return nameA:lower() < nameB:lower()
    end

    return serialA < serialB
end

-- Sort folders directly inside categories
local function sortCategoryFolders(a, b)
    local nameA = getName(a)
    local nameB = getName(b)

    local serialA = getSerial(a)
    local serialB = getSerial(b)

    if serialA == serialB then
        return nameA:lower() < nameB:lower()
    end

    return serialA < serialB
end

-- Sort files directly inside folders/categories
local function sortFolderFiles(a, b)
    local nameA = getName(a)
    local nameB = getName(b)

    local serialA = getSerial(a)
    local serialB = getSerial(b)

    if serialA == serialB then
        return nameA:lower() < nameB:lower()
    end

    return serialA < serialB
end

local function normalizePath(path)
    return path:gsub('\\', '/'):lower()
end

local function canLoadFile(moduleFile, useExcludes)
    if not isfile(moduleFile) then
        return false
    end

    local normalizedPath = normalizePath(moduleFile)

    if loadedPaths[normalizedPath] then
        return false
    end

    if moduleFile:lower():find('base%.lua$') then
        return false
    end

    local fileName = getName(moduleFile)

    if useExcludes then
        local excludeName = fileName:lower():gsub('%.lua$', '')

        if excludedModules[excludeName] then
            return false
        end
    end

    local contents = readfile(moduleFile)

    -- Prevent the same src code from being appended
    if loadedContents[contents] then
        loadedPaths[normalizedPath] = true
        return false
    end

    loadedPaths[normalizedPath] = true
    loadedContents[contents] = true

    return contents
end

local function loadFolder(folderPath, useExcludes)
    local folderCode = ''

    local files = {}

    for _, entry in ipairs(listfiles(folderPath)) do
        if isfile(entry) then
            table.insert(files, entry)
        end
    end

    table.sort(files, sortFolderFiles)

    for _, moduleFile in ipairs(files) do
        local contents = canLoadFile(moduleFile, useExcludes)

        if contents then
            folderCode = folderCode .. '\n\n' .. contents
        end
    end

    return folderCode
end

local function loadCategory(categoryPath, useExcludes)
    local categoryCode = ''

    local folders = {}
    local directFiles = {}

    for _, entry in ipairs(listfiles(categoryPath)) do
        if isfolder(entry) then
            table.insert(folders, entry)
        elseif isfile(entry) then
            table.insert(directFiles, entry)
        end
    end

    -- Sort folder from files
    table.sort(folders, sortCategoryFolders)

    -- Sort direct category files
    table.sort(directFiles, sortFolderFiles)

    -- Append folders files inside this category
    for _, folderPath in ipairs(folders) do
        local folderCode = loadFolder(folderPath, useExcludes)

        if folderCode ~= '' then
            categoryCode = categoryCode .. '\n\n' .. folderCode
        end
    end

    -- Append module files directly inside category
    for _, moduleFile in ipairs(directFiles) do
        local contents = canLoadFile(moduleFile, useExcludes)

        if contents then
            categoryCode = categoryCode .. '\n\n' .. contents
        end
    end

    return categoryCode
end

--// Game Specific Category Folders
if isfolder(gameFolderPath)
    and not gameFolderPath:lower():find('universal') then

    local categories = {}

    for _, entry in ipairs(listfiles(gameFolderPath)) do
        if isfolder(entry) then
            table.insert(categories, entry)
        end
    end

    table.sort(categories, sortCategories)

    for _, categoryPath in ipairs(categories) do
        local categoryCode = loadCategory(categoryPath, false)

        if categoryCode ~= '' then
            finalLoadStr = finalLoadStr .. '\n\nrun(function()\n' .. categoryCode .. '\nend)'
        end
    end
end

--// Universal Category Folders
if isfolder(importPath .. '/games/universal') then
    local categories = {}

    for _, entry in ipairs(listfiles(importPath .. '/games/universal')) do
        if isfolder(entry) then
            table.insert(categories, entry)
        end
    end

    table.sort(categories, sortCategories)

    for _, categoryPath in ipairs(categories) do
        local categoryCode = loadCategory(categoryPath, true)

        if categoryCode ~= '' then
            finalLoadStr = finalLoadStr .. '\n\nrun(function()\n' .. categoryCode .. '\nend)'
        end
    end
end

--// Load final script
if finalLoadStr and finalLoadStr ~= '' then
    local env = getgenv and getgenv() or shared

    local asciiArt = [[.________._______.___     ._______.______  .___ .____     ._____.___ .___    ._______  .___
|    ___/: .____/|   |   : .____/:      \ : __||    |___ :         ||   |   : .___  \ |   |
|___    \| : _/\ |   |   | : _/\ |       || : ||    |   ||   \  /  ||   |   | :   |  ||   |
|       /|   /  \|   |/\ |   /  \|   |   ||   ||    :   ||   |\/   ||   |/\ |     :  ||   |/\
|__:___/ |_.: __/|   /  \|_.: __/|___|   ||   ||        ||___| |   ||   /  \ \_. ___/ |   /  \
   :        :/   |______/   :/       |___||___||. _____/       |___||______/   :     |______/
                                              :           :]]

    local watermark = '--[[\n' ..
        asciiArt ..
        '\nGame: ' .. (gameFolderName or 'Universal') ..
        '\nGame Folder Path: ' .. (gameFolderPath or 'Unknown') ..
        '\n]]\n\n'

    loadstring(watermark .. finalLoadStr)()

    writefile(
        importPath .. '/debug.lua',
        watermark .. finalLoadStr
    )
else
    error('[\tSELENIUM.LOL\t]:\t Loader error, finalLoadStr is nil or blank')
end