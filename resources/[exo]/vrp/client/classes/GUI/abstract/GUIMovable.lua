-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUI/GUIMoveable.lua
-- *  PURPOSE:     GUI moveable super class
-- *
-- ****************************************************************************
GUIMovable = {}

function GUIMovable:virtual_constructor()
	self.m_CursorMoveHandler = bind(GUIMovable.Event_CursorMove, self)
end

function GUIMovable:startMoving()
	local cursorX, cursorY = getCursorPosition()
	cursorX, cursorY = cursorX * screenWidth, cursorY * screenHeight
	local element = self.m_CacheArea or self

	local ex, ey = element.m_AbsoluteX, element.m_AbsoluteY
	if element.m_Olceklenir then local _s _s, ex, ey = element:ekranYeri() end
	self.m_CursorOffsetX, self.m_CursorOffsetY = cursorX - ex, cursorY - ey
	removeEventHandler("onClientCursorMove", root, self.m_CursorMoveHandler)
	addEventHandler("onClientCursorMove", root, self.m_CursorMoveHandler)
end

function GUIMovable:stopMoving()
	removeEventHandler("onClientCursorMove", root, self.m_CursorMoveHandler)
end

function GUIMovable:Event_CursorMove(cursorX, cursorY, absoluteX, absoluteY)
	if isCursorShowing() then
		local moveElement = self.m_CacheArea or self
		if moveElement == GUIRenderer.cacheroot then
			--moveElement = self
			-- TODO: Move self instead of window
			return
		end

		-- TODO: Fix moving for noncached windows (disable moving in a hacky way)
		if self.m_Parent and instanceof(self.m_Parent, CacheArea) and not self.m_Parent:isCachingEnabled() then
			return
		end
		local x, y = absoluteX - self.m_CursorOffsetX, absoluteY - self.m_CursorOffsetY
		if moveElement.m_Olceklenir then
			local s, w, h = moveElement:ekranYeri(), moveElement:getSize()
			if s ~= 1 then x, y = x * (screenWidth - w) / (screenWidth - w * s), y * (screenHeight - h) / (screenHeight - h * s) end
		end
		moveElement:setAbsolutePosition(x, y)
	end
end
