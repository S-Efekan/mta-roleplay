-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Inventory/ItemDrugs.lua
-- *  PURPOSE:     Drugs Super class
-- *
-- ****************************************************************************
ItemDrugs = inherit(Item)
ItemDrugs.Texts = {
	["Weed"] = "ot içiyor",
	["Shrooms"] = "sihirli mantar yiyor",
	["Heroin"] = "eroin alıyor",
	["Kokain"] = "kokain çekiyor",

}

function ItemDrugs:constructor()

end

function ItemDrugs:destructor()

end

function ItemDrugs:use( player )
	player:meChat(true, ItemDrugs.Texts[self:getName()].."!")

	player:giveAchievement(73)
end
