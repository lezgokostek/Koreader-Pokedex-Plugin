local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local InfoMessage = require("ui/widget/infomessage")
local Menu = require("ui/widget/menu")
local InputDialog = require("ui/widget/inputdialog")
local Dispatcher = require("dispatcher")
local Screen = require("device").screen
local _ = require("gettext")

local Pokedex = WidgetContainer:extend{
    name = "pokedex",
    is_doc_only = false,
}

local TYPES = {
    "All", "Normal", "Fire", "Water", "Grass", "Electric", "Ice",
    "Fighting", "Poison", "Ground", "Flying", "Psychic", "Bug",
    "Rock", "Ghost", "Dragon", "Dark", "Steel", "Fairy"
}

function Pokedex:init()
    self.ui.menu:registerToMainMenu(self)
    self:onDispatcherRegisterActions()
    self.plugin_dir = debug.getinfo(1, "S").source:match("@(.*/)")
    self.pokedex_data = dofile(self.plugin_dir .. "data.lua")
    self.selected_gen = 0
    self.selected_type = "All"
    self.search_query = ""
end

function Pokedex:onDispatcherRegisterActions()
    Dispatcher:registerAction("open_pokedex", {
        category = "none",
        event = "OpenPokedex",
        title = _("Open Pokédex"),
        general = true,
    })
end

function Pokedex:onOpenPokedex()
    self:showList()
end

function Pokedex:addToMainMenu(menu_items)
    menu_items.pokedex = {
        text = _("Pokédex"),
        sorting_hint = "tools",
        callback = function()
            self:showList()
        end,
    }
end

function Pokedex:getFilteredEntries()
    local filtered = {}
    local q = self.search_query:lower()
    for _, pkmn in ipairs(self.pokedex_data) do
        local gen_ok = (self.selected_gen == 0) or (pkmn.gen == self.selected_gen)
        local type_ok = (self.selected_type == "All") or pkmn.type:find(self.selected_type, 1, true)
        local query_ok = (q == "")
            or pkmn.name:lower():find(q, 1, true)
            or tostring(pkmn.id):find(q, 1, true)

        if gen_ok and type_ok and query_ok then
            table.insert(filtered, pkmn)
        end
    end
    return filtered
end

function Pokedex:showList()
    if self.current_menu then
        UIManager:close(self.current_menu)
        self.current_menu = nil
    end

    local gen_label = (self.selected_gen == 0) and "All" or ("Gen " .. self.selected_gen)
    local search_label = (self.search_query == "") and "None" or ('"' .. self.search_query .. '"')

    local item_table = {
        {
            text = string.format(_("Filter Generation: [%s]"), gen_label),
            callback = function()
                self:pickGeneration()
            end,
        },
        {
            text = string.format(_("Filter Type: [%s]"), self.selected_type),
            callback = function()
                self:pickType()
            end,
        },
        {
            text = string.format(_("Search Name/ID: [%s]"), search_label),
            callback = function()
                self:openSearch()
            end,
        },
    }

    if self.selected_gen ~= 0 or self.selected_type ~= "All" or self.search_query ~= "" then
        table.insert(item_table, {
            text = _("Reset All Filters"),
            callback = function()
                self.selected_gen = 0
                self.selected_type = "All"
                self.search_query = ""
                self:showList()
            end,
        })
    end

    local entries = self:getFilteredEntries()
    for _, pkmn in ipairs(entries) do
        table.insert(item_table, {
            text = string.format("#%04d  %s  (%s)", pkmn.id, pkmn.name, pkmn.type),
            callback = function()
                self:showCard(pkmn)
            end,
        })
    end

    self.current_menu = Menu:new{
        title = string.format(_("Pokédex (%d)"), #entries),
        item_table = item_table,
        width = Screen:getWidth(),
        height = Screen:getHeight(),
    }
    UIManager:show(self.current_menu)
end

function Pokedex:pickGeneration()
    local gen_items = {
        {
            text = _("All Generations (1–9)"),
            callback = function()
                local m = self.sub_menu
                self.sub_menu = nil
                UIManager:close(m)
                self.selected_gen = 0
                self:showList()
            end,
        }
    }
    for g = 1, 9 do
        local chosen_gen = g
        table.insert(gen_items, {
            text = string.format(_("Generation %d"), chosen_gen),
            callback = function()
                local m = self.sub_menu
                self.sub_menu = nil
                UIManager:close(m)
                self.selected_gen = chosen_gen
                self:showList()
            end,
        })
    end

    self.sub_menu = Menu:new{
        title = _("Select Generation"),
        item_table = gen_items,
        width = Screen:getWidth(),
        height = Screen:getHeight(),
    }
    UIManager:show(self.sub_menu)
end

function Pokedex:pickType()
    local type_items = {}
    for _, t in ipairs(TYPES) do
        local chosen_type = t
        table.insert(type_items, {
            text = chosen_type,
            callback = function()
                local m = self.sub_menu
                self.sub_menu = nil
                UIManager:close(m)
                self.selected_type = chosen_type
                self:showList()
            end,
        })
    end

    self.sub_menu = Menu:new{
        title = _("Select Type"),
        item_table = type_items,
        width = Screen:getWidth(),
        height = Screen:getHeight(),
    }
    UIManager:show(self.sub_menu)
end

function Pokedex:openSearch()
    local dialog
    dialog = InputDialog:new{
        title = _("Search Name or Dex #"),
        input = self.search_query,
        buttons = {
            {
                {
                    text = _("Clear"),
                    callback = function()
                        UIManager:close(dialog)
                        self.search_query = ""
                        self:showList()
                    end,
                },
                {
                    text = _("Search"),
                    is_enter_default = true,
                    callback = function()
                        self.search_query = dialog:getInputText()
                        UIManager:close(dialog)
                        self:showList()
                    end,
                },
            }
        },
    }
    UIManager:show(dialog)
    dialog:onShowKeyboard()
end

function Pokedex:showCard(pkmn)
    local sprite_path = string.format("%ssprites/%04d.png", self.plugin_dir, pkmn.id)
    local f = io.open(sprite_path, "r")
    if f then
        f:close()
    else
        sprite_path = nil
    end

    local details = string.format(
        "#%04d %s (Gen %d)\nType: %s\n\nHP: %d  |  ATK: %d  |  DEF: %d\nSPA: %d  |  SPD: %d  |  SPE: %d\n\nEvolution: %s\n\n%s",
        pkmn.id, pkmn.name, pkmn.gen, pkmn.type,
        pkmn.hp, pkmn.atk, pkmn.def, pkmn.spa, pkmn.spd, pkmn.spe,
        pkmn.evo, pkmn.desc
    )

    UIManager:show(InfoMessage:new{
        text = details,
        image = sprite_path,
        image_width = Screen:scaleBySize(220),
        image_height = Screen:scaleBySize(220),
        show_icon = (sprite_path ~= nil),
    })
end

return Pokedex
