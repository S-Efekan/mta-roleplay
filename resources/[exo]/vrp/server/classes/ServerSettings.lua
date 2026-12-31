-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/ServerSettings.lua
-- *  PURPOSE:     ServerSettings from Database
-- *
-- ****************************************************************************
ServerSettings = inherit(Singleton)

function ServerSettings:constructor()
	self.m_Settings = {}

	local result = sql:queryFetch("SELECT * FROM ??_settings", sql:getPrefix())
	for index, row in pairs(result) do
		if row.Index == "ServerPassword" then
			-- Bossa mtaserver.conf icindeki sifre gecerli kalir
			if row.Value and row.Value ~= "" then
				setServerPassword(row.Value)
			end
		end

		if row.Index == "FPSLimit" then
			setFPSLimit(tonumber(row.Value) or 60)
		end

		if row.Index == "ServiceSync" then
			SERVICE_SYNC = toboolean(row.Value)
		end

		if row.Index == "JobPayMultiplicator" then
			JOB_PAY_MULTIPLICATOR = tonumber(row.Value)
		end

		if row.Index == "JobExtraPointFactor" then
			JOB_EXTRA_POINT_FACTOR = tonumber(row.Value)
		end

		self.m_Settings[row.Index] = row.Value
	end
end
