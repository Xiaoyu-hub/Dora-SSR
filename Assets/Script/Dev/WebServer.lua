-- [yue]: WebServer.yue
local _module_0 = nil -- 1
local _ENV = Dora -- 9
local HttpServer <const> = HttpServer -- 10
local Path <const> = Path -- 10
local Content <const> = Content -- 10
local table <const> = table -- 10
local string <const> = string -- 10
local math <const> = math -- 10
local require <const> = require -- 10
local os <const> = os -- 10
local type <const> = type -- 10
local tostring <const> = tostring -- 10
local App <const> = App -- 10
local pairs <const> = pairs -- 10
local Git <const> = Git -- 10
local DB <const> = DB -- 10
local tonumber <const> = tonumber -- 10
local json <const> = json -- 10
local pcall <const> = pcall -- 10
local wait <const> = wait -- 10
local setmetatable <const> = setmetatable -- 10
local sleep <const> = sleep -- 10
local yue <const> = yue -- 10
local load <const> = load -- 10
local teal <const> = teal -- 10
local xml <const> = xml -- 10
local ipairs <const> = ipairs -- 10
local thread <const> = thread -- 10
local emit <const> = emit -- 10
local Wasm <const> = Wasm -- 10
local package <const> = package -- 10
local print <const> = print -- 10
local _compilerRuntimeModules <const> = _compilerRuntimeModules -- 10
local _loveCompilerModules <const> = _loveCompilerModules -- 10
local Node <const> = Node -- 10
local Director <const> = Director -- 10
local next <const> = next -- 10
local Log <const> = Log -- 10
local yarncompile <const> = yarncompile -- 10
local once <const> = once -- 10
local error <const> = error -- 10
HttpServer:stop() -- 12
HttpServer.wwwPath = Path(Content.appPath, ".www") -- 14
HttpServer.authToken = "" -- 16
local authFailedCount = 0 -- 18
local authLockedUntil = 0.0 -- 19
local PendingTTL = 60 -- 21
local _anon_func_0 = function() -- 23
	local _accum_0 = { } -- 23
	local _len_0 = 1 -- 23
	for _ = 1, 4 do -- 23
		_accum_0[_len_0] = string.format("%08x", math.random(0, 0x7fffffff)) -- 24
		_len_0 = _len_0 + 1 -- 24
	end -- 23
	return _accum_0 -- 23
end -- 23
local genAuthToken -- 23
genAuthToken = function() -- 23
	return table.concat(_anon_func_0()) -- 23
end -- 23
local _anon_func_1 = function() -- 26
	local _accum_0 = { } -- 26
	local _len_0 = 1 -- 26
	for _ = 1, 2 do -- 26
		_accum_0[_len_0] = string.format("%08x", math.random(0, 0x7fffffff)) -- 27
		_len_0 = _len_0 + 1 -- 27
	end -- 26
	return _accum_0 -- 26
end -- 26
local genSessionId -- 26
genSessionId = function() -- 26
	return table.concat(_anon_func_1()) -- 26
end -- 26
local genConfirmCode -- 29
genConfirmCode = function() -- 29
	return string.format("%04d", math.random(0, 9999)) -- 29
end -- 29
HttpServer:post("/auth", function(req) -- 31
	local Entry = require("Script.Dev.Entry") -- 32
	local AuthSession = Entry.AuthSession -- 33
	local authCode = Entry.getAuthCode() -- 34
	local now = os.time() -- 35
	if now < authLockedUntil then -- 36
		return { -- 37
			success = false, -- 37
			message = "locked", -- 37
			retryAfter = authLockedUntil - now -- 37
		} -- 37
	end -- 36
	local code = nil -- 38
	do -- 40
		local _type_0 = type(req) -- 40
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 40
		if _tab_0 then -- 40
			do -- 40
				local _obj_0 = req.body -- 40
				local _type_1 = type(_obj_0) -- 40
				if "table" == _type_1 or "userdata" == _type_1 then -- 40
					code = _obj_0.code -- 40
				end -- 40
			end -- 40
			if code ~= nil then -- 40
				code = code -- 41
			end -- 40
		end -- 39
	end -- 39
	if code and tostring(code) == authCode then -- 42
		authFailedCount = 0 -- 43
		Entry.invalidateAuthCode() -- 44
		do -- 45
			local pending = AuthSession.getPending() -- 45
			if pending then -- 45
				if now < pending.expiresAt and not pending.approved then -- 46
					return { -- 47
						success = true, -- 47
						pending = true, -- 47
						sessionId = pending.sessionId, -- 47
						confirmCode = pending.confirmCode, -- 47
						expiresIn = pending.expiresAt - now -- 47
					} -- 47
				end -- 46
			end -- 45
		end -- 45
		local sessionId = genSessionId() -- 48
		local confirmCode = genConfirmCode() -- 49
		AuthSession.beginPending(sessionId, confirmCode, now + PendingTTL, PendingTTL) -- 50
		return { -- 51
			success = true, -- 51
			pending = true, -- 51
			sessionId = sessionId, -- 51
			confirmCode = confirmCode, -- 51
			expiresIn = PendingTTL -- 51
		} -- 51
	else -- 53
		authFailedCount = authFailedCount + 1 -- 53
		if authFailedCount >= 3 then -- 54
			authFailedCount = 0 -- 55
			authLockedUntil = now + 30 -- 56
			return { -- 57
				success = false, -- 57
				message = "locked", -- 57
				retryAfter = 30 -- 57
			} -- 57
		end -- 54
		return { -- 58
			success = false, -- 58
			message = "invalid code" -- 58
		} -- 58
	end -- 42
end) -- 31
HttpServer:post("/auth/confirm", function(req) -- 60
	local now = os.time() -- 61
	local sessionId = nil -- 62
	do -- 64
		local _type_0 = type(req) -- 64
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 64
		if _tab_0 then -- 64
			do -- 64
				local _obj_0 = req.body -- 64
				local _type_1 = type(_obj_0) -- 64
				if "table" == _type_1 or "userdata" == _type_1 then -- 64
					sessionId = _obj_0.sessionId -- 64
				end -- 64
			end -- 64
			if sessionId ~= nil then -- 64
				sessionId = sessionId -- 65
			end -- 64
		end -- 63
	end -- 63
	if not sessionId then -- 66
		return { -- 67
			success = false, -- 67
			message = "invalid session" -- 67
		} -- 67
	end -- 66
	local Entry = require("Script.Dev.Entry") -- 68
	local AuthSession = Entry.AuthSession -- 69
	do -- 70
		local pending = AuthSession.getPending() -- 70
		if pending then -- 70
			if pending.sessionId ~= sessionId then -- 71
				return { -- 72
					success = false, -- 72
					message = "invalid session" -- 72
				} -- 72
			end -- 71
			if now >= pending.expiresAt then -- 73
				AuthSession.clearPending() -- 74
				return { -- 75
					success = false, -- 75
					message = "expired" -- 75
				} -- 75
			end -- 73
			if pending.approved then -- 76
				local secret = genAuthToken() -- 77
				HttpServer.authToken = tostring(sessionId) .. ":" .. tostring(secret) -- 78
				AuthSession.setSession(sessionId, secret) -- 79
				AuthSession.clearPending() -- 80
				return { -- 81
					success = true, -- 81
					sessionId = sessionId, -- 81
					sessionSecret = secret -- 81
				} -- 81
			end -- 76
			return { -- 82
				success = false, -- 82
				message = "pending", -- 82
				retryAfter = 2 -- 82
			} -- 82
		end -- 70
	end -- 70
	return { -- 83
		success = false, -- 83
		message = "invalid session" -- 83
	} -- 83
end) -- 60
local LintYueGlobals, CheckTIC80Code, GetProjectSearchPaths, GetProjectScriptRoot -- 85
do -- 85
	local _obj_0 = require("Utils") -- 85
	LintYueGlobals, CheckTIC80Code, GetProjectSearchPaths, GetProjectScriptRoot = _obj_0.LintYueGlobals, _obj_0.CheckTIC80Code, _obj_0.GetProjectSearchPaths, _obj_0.GetProjectScriptRoot -- 85
end -- 85
local getProjectDirFromFile -- 87
getProjectDirFromFile = function(file) -- 87
	local writablePath, assetPath = Content.writablePath, Content.assetPath -- 88
	local parent, current -- 89
	if (".." ~= Path:getRelative(file, writablePath):sub(1, 2)) and writablePath == file:sub(1, #writablePath) then -- 89
		parent, current = writablePath, Path:getRelative(file, writablePath) -- 90
	elseif (".." ~= Path:getRelative(file, assetPath):sub(1, 2)) and assetPath == file:sub(1, #assetPath) then -- 91
		local dir = Path(assetPath, "Script") -- 92
		parent, current = dir, Path:getRelative(file, dir) -- 93
	else -- 95
		parent, current = nil, nil -- 95
	end -- 89
	if not current then -- 96
		return nil -- 96
	end -- 96
	repeat -- 97
		current = Path:getPath(current) -- 98
		if current == "" then -- 99
			break -- 99
		end -- 99
		local _list_0 = Content:getFiles(Path(parent, current)) -- 100
		for _index_0 = 1, #_list_0 do -- 100
			local f = _list_0[_index_0] -- 100
			if Path:getName(f):lower() == "init" then -- 101
				return Path(parent, current, Path:getPath(f)) -- 102
			end -- 101
		end -- 100
	until false -- 97
	return nil -- 104
end -- 87
local relativeToRoot -- 106
relativeToRoot = function(file, root) -- 106
	if not (file and file ~= "" and root and root ~= "") then -- 107
		return nil -- 107
	end -- 107
	local relative = Path:getRelative(file, root) -- 108
	if relative == "" or relative == ".." or relative:sub(1, 3) == "../" or relative:sub(1, 3) == "..\\" then -- 109
		return nil -- 109
	end -- 109
	if relative == "." then -- 110
		return "" -- 110
	end -- 110
	return relative -- 111
end -- 106
local isIDEWebViewProfilePath -- 113
isIDEWebViewProfilePath = function(path, includeParent) -- 113
	if includeParent == nil then -- 113
		includeParent = false -- 113
	end -- 113
	if not (App.platform == "Windows" and type(path) == "string" and path ~= "") then -- 114
		return false -- 114
	end -- 114
	local profile = Path(Content.appPath, ".ide-webview2") -- 115
	if not Content:isAbsolutePath(path) then -- 116
		path = Content:getFullPath(path) -- 116
	end -- 116
	local normalizedPath = Path(path, ""):lower() -- 117
	local normalizedProfile = profile:lower() -- 118
	if relativeToRoot(normalizedPath, normalizedProfile) ~= nil then -- 119
		return true -- 119
	end -- 119
	return includeParent and relativeToRoot(normalizedProfile, normalizedPath) ~= nil and Content:isdir(profile) -- 120
end -- 113
local getProjectSourceRoot -- 122
getProjectSourceRoot = function(projectRoot) -- 122
	if not (projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot)) then -- 123
		return nil -- 123
	end -- 123
	return projectRoot -- 124
end -- 122
local isProjectRootDir -- 126
isProjectRootDir = function(dir) -- 126
	if not (dir and dir ~= "" and Content:exist(dir) and Content:isdir(dir)) then -- 127
		return false -- 127
	end -- 127
	local _list_0 = Content:getFiles(dir) -- 128
	for _index_0 = 1, #_list_0 do -- 128
		local f = _list_0[_index_0] -- 128
		if Path:getName(f):lower() == "init" then -- 129
			return true -- 130
		end -- 129
	end -- 128
	return false -- 131
end -- 126
local getProjectRootFromPath -- 133
getProjectRootFromPath = function(target, isDir) -- 133
	if isDir == nil then -- 133
		isDir = false -- 133
	end -- 133
	if not (target and target ~= "" and Content:isAbsolutePath(target)) then -- 134
		return nil, "invalid path" -- 134
	end -- 134
	if relativeToRoot(target, Content.writablePath) ~= nil then -- 137
		local current -- 138
		if isDir then -- 138
			current = target -- 138
		else -- 138
			current = Path:getPath(target) -- 138
		end -- 138
		while relativeToRoot(current, Content.writablePath) ~= nil do -- 139
			if isProjectRootDir(current) then -- 140
				return current -- 140
			end -- 140
			if relativeToRoot(current, Content.writablePath) == "" then -- 141
				break -- 141
			end -- 141
			current = Path:getPath(current) -- 142
		end -- 139
		return Content.writablePath -- 143
	end -- 137
	if isDir then -- 144
		if target == Content.writablePath or isProjectRootDir(target) then -- 145
			return target -- 145
		end -- 145
		return getProjectDirFromFile(Path(target, "__dora_project_root_search__.lua"), "current directory does not belong to any project") -- 146
	end -- 144
	return getProjectDirFromFile(target, "current file does not belong to any project") -- 147
end -- 133
local invalidArguments = { -- 149
	success = false, -- 149
	message = "invalid arguments" -- 149
} -- 149
local nativeExportFormats, nativeExportInfo -- 150
HttpServer:post("/agent/project-root", function(req) -- 151
	do -- 152
		local _type_0 = type(req) -- 152
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 152
		if _tab_0 then -- 152
			local path -- 152
			do -- 152
				local _obj_0 = req.body -- 152
				local _type_1 = type(_obj_0) -- 152
				if "table" == _type_1 or "userdata" == _type_1 then -- 152
					path = _obj_0.path -- 152
				end -- 152
			end -- 152
			local isDir -- 152
			do -- 152
				local _obj_0 = req.body -- 152
				local _type_1 = type(_obj_0) -- 152
				if "table" == _type_1 or "userdata" == _type_1 then -- 152
					isDir = _obj_0.isDir -- 152
				end -- 152
			end -- 152
			if path ~= nil and isDir ~= nil then -- 152
				local projectRoot, err = getProjectRootFromPath(path, isDir) -- 153
				if projectRoot then -- 153
					return nativeExportInfo(projectRoot) -- 154
				else -- 156
					return { -- 156
						success = true, -- 156
						found = false, -- 156
						message = err -- 156
					} -- 156
				end -- 153
			end -- 152
		end -- 152
	end -- 152
	return invalidArguments -- 151
end) -- 151
local AgentHost = require("Script.Dev.AgentHost") -- 158
local AgentTools = AgentHost.proxy("Agent.Tools") -- 159
local AgentSession = AgentHost.proxy("Agent.Session") -- 160
local AgentStorage = AgentHost.proxy("Agent.Storage.Database") -- 161
local AgentLocalAgent = AgentHost.proxy("Agent.Runtime.LocalAgent") -- 162
local AgentVisionAssets = AgentHost.proxy("Agent.Tool.VisionAssets") -- 163
HttpServer:post("/agent/runtime/status", function() -- 165
	return AgentHost.status() -- 165
end) -- 165
HttpServer:post("/agent/runtime/reload", function() -- 166
	return AgentHost.reload() -- 166
end) -- 166
HttpServer:post("/agent/runtime/automatic", function(req) -- 167
	do -- 168
		local _type_0 = type(req) -- 168
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 168
		if _tab_0 then -- 168
			local enabled -- 168
			do -- 168
				local _obj_0 = req.body -- 168
				local _type_1 = type(_obj_0) -- 168
				if "table" == _type_1 or "userdata" == _type_1 then -- 168
					enabled = _obj_0.enabled -- 168
				end -- 168
			end -- 168
			if enabled ~= nil then -- 168
				if type(enabled) == "boolean" then -- 169
					return AgentHost.setAutomatic(enabled) -- 169
				end -- 169
			end -- 168
		end -- 168
	end -- 168
	return invalidArguments -- 167
end) -- 167
local GitJobs = { } -- 171
local gitTerminalState -- 173
gitTerminalState = function(status) -- 173
	if not (status and status.state) then -- 174
		return false -- 174
	end -- 174
	local _val_0 = status.state -- 175
	return "done" == _val_0 or "error" == _val_0 or "canceled" == _val_0 -- 175
end -- 173
local GIT_JOB_TTL = 600 -- 177
local gitPruneJobs -- 179
gitPruneJobs = function() -- 179
	local time = os.time() -- 180
	for id, job in pairs(GitJobs) do -- 181
		if gitTerminalState(job.status) and time - (job.updatedAt or time) > GIT_JOB_TTL then -- 182
			GitJobs[id] = nil -- 183
		end -- 182
	end -- 181
end -- 179
local gitInvalidRepoPath -- 185
gitInvalidRepoPath = function(repoPath) -- 185
	if not (type(repoPath) == "string" and repoPath ~= "") then -- 186
		return true -- 186
	end -- 186
	return not Git:isRepoPathAllowed(repoPath) -- 187
end -- 185
local gitShellSplit -- 189
gitShellSplit = function(command) -- 189
	local args = { } -- 190
	local current = { } -- 191
	local quote = nil -- 192
	local escape = false -- 193
	for i = 1, #command do -- 194
		local ch = command:sub(i, i) -- 195
		if escape then -- 196
			current[#current + 1] = ch -- 197
			escape = false -- 198
		elseif ch == "\\" and quote ~= "'" then -- 199
			escape = true -- 200
		elseif quote then -- 201
			if ch == quote then -- 202
				quote = nil -- 203
			else -- 205
				current[#current + 1] = ch -- 205
			end -- 202
		elseif ch == "'" or ch == '"' then -- 206
			quote = ch -- 207
		elseif ch == " " or ch == "\t" or ch == "\n" or ch == "\r" then -- 208
			if #current > 0 then -- 209
				args[#args + 1] = table.concat(current) -- 210
				current = { } -- 211
			end -- 209
		else -- 213
			current[#current + 1] = ch -- 213
		end -- 196
	end -- 194
	if #current > 0 then -- 214
		args[#args + 1] = table.concat(current) -- 215
	end -- 214
	if args[1] == "git" then -- 216
		table.remove(args, 1) -- 217
	end -- 216
	return args -- 218
end -- 189
local gitQuote -- 220
gitQuote = function(value) -- 220
	local text = tostring(value) -- 221
	if text:match("^[%w%._%-%/]+$") then -- 222
		return text -- 223
	end -- 222
	return "\"" .. text:gsub("\\", "\\\\"):gsub("\"", "\\\"") .. "\"" -- 224
end -- 220
local gitDirNonEmpty -- 226
gitDirNonEmpty = function(targetPath) -- 226
	if not Content:exist(targetPath) then -- 227
		return false -- 227
	end -- 227
	if not Content:isdir(targetPath) then -- 228
		return false -- 228
	end -- 228
	return #Content:getFiles(targetPath) > 0 or #Content:getDirs(targetPath) > 0 -- 229
end -- 226
local gitSafeChildPath -- 231
gitSafeChildPath = function(parentPath, childPath) -- 231
	if not (parentPath and childPath and childPath ~= "") then -- 232
		return nil -- 232
	end -- 232
	if childPath:sub(1, 1) == "/" or childPath:match("^%a:[/\\]") then -- 233
		return nil -- 233
	end -- 233
	if childPath == "." or childPath:match("^%.%.[/\\]?" or childPath:match("[/\\]%.%.[/\\]")) then -- 234
		return nil -- 234
	end -- 234
	local targetPath = Path(parentPath, childPath) -- 235
	local relative = Path:getRelative(targetPath, parentPath) -- 236
	if relative == ".." or relative:sub(1, 3) == "../" or relative:sub(1, 3) == "..\\" then -- 237
		return nil -- 237
	end -- 237
	return targetPath -- 238
end -- 231
local gitCloneDirFromURL -- 240
gitCloneDirFromURL = function(url) -- 240
	if not (url and url ~= "") then -- 241
		return nil -- 241
	end -- 241
	local text = tostring(url):gsub("/+$", "") -- 243
	text = text:match(".*:([^/]+)$") or text -- 244
	local name = Path:getFilename(text):gsub("%.git$", "") -- 245
	if name == "" or name == "." or name == ".." then -- 246
		return nil -- 246
	end -- 246
	return name -- 247
end -- 240
local gitCloneTargetPath -- 249
gitCloneTargetPath = function(repoPath, command) -- 249
	local args = gitShellSplit(command) -- 250
	if not (args[1] == "clone") then -- 251
		return nil -- 251
	end -- 251
	local url, target = nil, nil -- 252
	local index = 2 -- 253
	while index <= #args do -- 254
		local arg = args[index] -- 255
		if ("-b" == arg or "--branch" == arg or "--depth" == arg) then -- 256
			if not args[index + 1] then -- 257
				return nil -- 257
			end -- 257
			index = index + 2 -- 258
		else -- 260
			if arg:sub(1, 1) == "-" then -- 260
				return nil -- 260
			end -- 260
			if not url then -- 261
				url = arg -- 262
			elseif not target then -- 263
				target = arg -- 264
			else -- 266
				return nil -- 266
			end -- 261
			index = index + 1 -- 267
		end -- 256
	end -- 254
	if not url then -- 268
		return nil -- 268
	end -- 268
	target = target or gitCloneDirFromURL(url) -- 269
	return gitSafeChildPath(repoPath, target) -- 270
end -- 249
local gitPathInsideRepo -- 272
gitPathInsideRepo = function(repoPath, relPath) -- 272
	if not (repoPath and relPath and relPath ~= "") then -- 273
		return false -- 273
	end -- 273
	if relPath:sub(1, 1) == "/" or relPath:match("^%a:[/\\]") then -- 274
		return false -- 274
	end -- 274
	if relPath == "." or relPath:match("^%.%.[/\\]?" or relPath:match("[/\\]%.%.[/\\]")) then -- 275
		return false -- 275
	end -- 275
	local targetPath = Path(repoPath, relPath) -- 276
	local relative = Path:getRelative(targetPath, repoPath) -- 277
	return relative ~= ".." and relative:sub(1, 3) ~= "../" and relative:sub(1, 3) ~= "..\\" -- 278
end -- 272
local gitHostFromURL -- 280
gitHostFromURL = function(url) -- 280
	if not (url and url ~= "") then -- 281
		return nil -- 281
	end -- 281
	local text = tostring(url):match("^%s*(.-)%s*$") -- 282
	if text == "" then -- 283
		return nil -- 283
	end -- 283
	local host = text:match("^[%w_%-]+://([^/:]+)") -- 284
	if not host then -- 285
		host = text:match("@([^:/]+)[:/]") -- 285
	end -- 285
	if not host then -- 286
		host = text:match("^([^:/]+):[^/]") -- 286
	end -- 286
	if not (host and host ~= "") then -- 287
		return nil -- 287
	end -- 287
	return string.lower(host) -- 288
end -- 280
local ensureGitTables -- 290
ensureGitTables = function() -- 290
	DB:exec([[		CREATE TABLE IF NOT EXISTS GitCredential(
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			host TEXT NOT NULL,
			label TEXT NOT NULL,
			type TEXT NOT NULL,
			username TEXT NOT NULL DEFAULT '',
			secret TEXT NOT NULL DEFAULT '',
			created_at INTEGER,
			updated_at INTEGER,
			last_used_at INTEGER
		);
	]]) -- 291
	DB:exec("CREATE INDEX IF NOT EXISTS idx_git_credential_host ON GitCredential(host);") -- 304
	return DB:exec([[		CREATE TABLE IF NOT EXISTS GitProfile(
			id INTEGER PRIMARY KEY CHECK(id = 1),
			name TEXT NOT NULL DEFAULT '',
			email TEXT NOT NULL DEFAULT '',
			updated_at INTEGER
		);
	]]) -- 305
end -- 290
local gitCredentialToPublic -- 314
gitCredentialToPublic = function(row) -- 314
	local id, host, label, typeName, username, createdAt, updatedAt, lastUsedAt = row[1], row[2], row[3], row[4], row[5], row[6], row[7], row[8] -- 315
	return { -- 316
		id = id, -- 316
		host = host, -- 316
		label = label, -- 316
		type = typeName, -- 316
		username = username, -- 316
		createdAt = createdAt, -- 316
		updatedAt = updatedAt, -- 316
		lastUsedAt = lastUsedAt -- 316
	} -- 316
end -- 314
local gitLoadCredential -- 318
gitLoadCredential = function(id) -- 318
	ensureGitTables() -- 319
	local credentialId = tonumber(id) or 0 -- 320
	local rows = DB:query("select id, host, label, type, username, secret from GitCredential where id = ? limit 1", { -- 321
		credentialId -- 321
	}) -- 321
	if not (rows and rows[1]) then -- 322
		return nil -- 322
	end -- 322
	local row = rows[1] -- 323
	return { -- 324
		id = row[1], -- 324
		host = row[2], -- 324
		label = row[3], -- 324
		type = row[4], -- 324
		username = row[5], -- 324
		secret = row[6] -- 324
	} -- 324
end -- 318
local gitAuthOptionsJSON -- 326
gitAuthOptionsJSON = function(credential) -- 326
	if not credential then -- 327
		return nil -- 327
	end -- 327
	local auth -- 328
	if credential.type == "token" then -- 328
		auth = { -- 330
			type = "token", -- 330
			token = credential.secret, -- 331
			username = credential.username ~= "" and credential.username or "token" -- 332
		} -- 329
	else -- 335
		auth = { -- 336
			type = "basic", -- 336
			username = credential.username, -- 337
			password = credential.secret -- 338
		} -- 335
	end -- 328
	return json.encode({ -- 340
		auth = auth -- 340
	}) -- 340
end -- 326
local gitLoadProfile -- 342
gitLoadProfile = function() -- 342
	ensureGitTables() -- 343
	local rows = DB:query("select name, email from GitProfile where id = 1 limit 1") -- 344
	if not (rows and rows[1]) then -- 345
		return nil -- 345
	end -- 345
	local name = tostring(rows[1][1] or "") -- 346
	local email = tostring(rows[1][2] or "") -- 347
	if name == "" and email == "" then -- 348
		return nil -- 348
	end -- 348
	return { -- 349
		name = name, -- 349
		email = email -- 349
	} -- 349
end -- 342
local _anon_func_2 = function(args, gitQuote) -- 368
	local _accum_0 = { } -- 368
	local _len_0 = 1 -- 368
	for _index_0 = 1, #args do -- 368
		local arg = args[_index_0] -- 368
		_accum_0[_len_0] = gitQuote(arg) -- 368
		_len_0 = _len_0 + 1 -- 368
	end -- 368
	return _accum_0 -- 368
end -- 368
local gitApplyProfileToCommit -- 351
gitApplyProfileToCommit = function(command) -- 351
	local args = gitShellSplit(command) -- 352
	if not (args[1] == "commit") then -- 353
		return command -- 353
	end -- 353
	local hasName = false -- 354
	local hasEmail = false -- 355
	for _index_0 = 1, #args do -- 356
		local arg = args[_index_0] -- 356
		if arg == "--author-name" then -- 357
			hasName = true -- 357
		end -- 357
		if arg == "--author-email" then -- 358
			hasEmail = true -- 358
		end -- 358
	end -- 356
	if hasName and hasEmail then -- 359
		return command -- 359
	end -- 359
	local profile = gitLoadProfile() -- 360
	if not profile then -- 361
		return command -- 361
	end -- 361
	if not hasName and profile.name ~= "" then -- 362
		args[#args + 1] = "--author-name" -- 363
		args[#args + 1] = profile.name -- 364
	end -- 362
	if not hasEmail and profile.email ~= "" then -- 365
		args[#args + 1] = "--author-email" -- 366
		args[#args + 1] = profile.email -- 367
	end -- 365
	return table.concat(_anon_func_2(args, gitQuote), " ") -- 368
end -- 351
local gitStartJob -- 370
gitStartJob = function(repoPath, command, optionsJSON) -- 370
	if optionsJSON == nil then -- 370
		optionsJSON = nil -- 370
	end -- 370
	gitPruneJobs() -- 371
	if gitInvalidRepoPath(repoPath) then -- 372
		return nil, "invalid repoPath" -- 372
	end -- 372
	if not (command and command ~= "") then -- 373
		return nil, "invalid command" -- 373
	end -- 373
	if not optionsJSON then -- 374
		optionsJSON = "" -- 374
	end -- 374
	command = gitApplyProfileToCommit(command) -- 375
	do -- 376
		local targetPath = gitCloneTargetPath(repoPath, command) -- 376
		if targetPath then -- 376
			if gitInvalidRepoPath(targetPath) then -- 377
				return nil, "invalid clone target" -- 377
			end -- 377
			if gitDirNonEmpty(targetPath) then -- 378
				return nil, "clone target directory is not empty" -- 379
			end -- 378
		elseif (gitShellSplit(command))[1] == "clone" then -- 380
			return nil, "invalid clone target" -- 381
		end -- 376
	end -- 376
	local statusRef = nil -- 382
	local startGit -- 383
	startGit = function() -- 383
		return Git:run(repoPath, command, (function(status) -- 384
			statusRef = status -- 385
			GitJobs[status.id] = { -- 387
				command = command, -- 387
				status = status, -- 388
				updatedAt = os.time() -- 389
			} -- 386
		end), optionsJSON) -- 384
	end -- 383
	local success, jobId = pcall(startGit) -- 391
	if not success then -- 392
		return nil, tostring(jobId) -- 392
	end -- 392
	if not jobId then -- 393
		return nil, "Git.run did not return a job id" -- 393
	end -- 393
	GitJobs[jobId] = { -- 395
		command = command, -- 395
		status = statusRef or { -- 397
			id = jobId, -- 397
			state = "queued", -- 398
			kind = gitShellSplit(command)[1] or "status", -- 399
			repoPath = repoPath, -- 400
			progress = 0, -- 401
			message = "queued" -- 402
		}, -- 396
		updatedAt = os.time() -- 404
	} -- 394
	return jobId -- 405
end -- 370
local gitRunSync -- 407
gitRunSync = function(repoPath, command, optionsJSON, timeout) -- 407
	if optionsJSON == nil then -- 407
		optionsJSON = nil -- 407
	end -- 407
	if timeout == nil then -- 407
		timeout = 20 -- 407
	end -- 407
	local jobId, err = gitStartJob(repoPath, command, optionsJSON) -- 408
	if not jobId then -- 409
		return { -- 409
			success = false, -- 409
			message = err -- 409
		} -- 409
	end -- 409
	local startedAt = os.time() -- 410
	wait(function() -- 411
		local job = GitJobs[jobId] -- 412
		local status = job and job.status -- 413
		return gitTerminalState(status) or os.time() - startedAt >= timeout -- 414
	end) -- 411
	local status = GitJobs[jobId] and GitJobs[jobId].status -- 415
	if not gitTerminalState(status) then -- 416
		Git:cancel(jobId) -- 417
		return { -- 418
			success = false, -- 418
			message = "git command timed out", -- 418
			jobId = jobId, -- 418
			status = status -- 418
		} -- 418
	end -- 416
	return { -- 419
		success = status.state == "done", -- 419
		jobId = jobId, -- 419
		status = status, -- 419
		message = status.error or status.message -- 419
	} -- 419
end -- 407
local gitCredentialsForHost -- 421
gitCredentialsForHost = function(host) -- 421
	if not (host and host ~= "") then -- 422
		return { } -- 422
	end -- 422
	ensureGitTables() -- 423
	local rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential where host = ? order by last_used_at desc, label asc, id asc", { -- 424
		host -- 424
	}) -- 424
	if rows then -- 425
		local _accum_0 = { } -- 426
		local _len_0 = 1 -- 426
		for _index_0 = 1, #rows do -- 426
			local row = rows[_index_0] -- 426
			_accum_0[_len_0] = gitCredentialToPublic(row) -- 426
			_len_0 = _len_0 + 1 -- 426
		end -- 426
		return _accum_0 -- 426
	else -- 427
		return { } -- 427
	end -- 425
end -- 421
local gitFirstRemoteURL -- 429
gitFirstRemoteURL = function(repoPath, remoteName) -- 429
	if remoteName == nil then -- 429
		remoteName = nil -- 429
	end -- 429
	local remoteRes = gitRunSync(repoPath, "remote -v", nil, 10) -- 430
	local data = remoteRes.status and remoteRes.status.data -- 431
	if not (data and data.remotes) then -- 432
		return nil -- 432
	end -- 432
	local _list_0 = data.remotes -- 433
	for _index_0 = 1, #_list_0 do -- 433
		local remote = _list_0[_index_0] -- 433
		if (not remoteName or remote.name == remoteName) and remote.urls and remote.urls[1] then -- 434
			return remote.urls[1] -- 435
		end -- 434
	end -- 433
	return nil -- 436
end -- 429
local gitConfigRemoteURL -- 438
gitConfigRemoteURL = function(repoPath, remoteName) -- 438
	if remoteName == nil then -- 438
		remoteName = nil -- 438
	end -- 438
	if gitInvalidRepoPath(repoPath) then -- 439
		return nil -- 439
	end -- 439
	local configPath = Path(repoPath, ".git/config") -- 440
	if not Content:exist(configPath) then -- 441
		return nil -- 441
	end -- 441
	local content = Content:load(configPath) -- 442
	if not (content and content ~= "") then -- 443
		return nil -- 443
	end -- 443
	local currentRemote = nil -- 444
	for line in content:gmatch("[^\r\n]+") do -- 445
		local sectionRemote = line:match('^%s*%[remote%s+"([^"]+)"%]%s*$') -- 446
		if sectionRemote then -- 447
			currentRemote = sectionRemote -- 448
		elseif currentRemote and (not remoteName or currentRemote == remoteName) then -- 449
			local url = line:match("^%s*url%s*=%s*(.-)%s*$") -- 450
			if url and url ~= "" then -- 451
				return url -- 451
			end -- 451
		end -- 447
	end -- 445
	return nil -- 452
end -- 438
local gitCommandRemoteArg -- 454
gitCommandRemoteArg = function(args, startIndex) -- 454
	if startIndex == nil then -- 454
		startIndex = 2 -- 454
	end -- 454
	local index = startIndex -- 455
	while index <= #args do -- 456
		local arg = args[index] -- 457
		if ("-u" == arg or "--set-upstream" == arg or "-f" == arg or "--force" == arg or "--all" == arg or "--prune" == arg) then -- 458
			index = index + 1 -- 459
		elseif ("--depth" == arg or "-b" == arg or "--branch" == arg) then -- 460
			index = index + 2 -- 461
		elseif arg and arg:sub(1, 1) == "-" then -- 462
			index = index + 1 -- 463
		else -- 465
			return arg -- 465
		end -- 458
	end -- 456
	return nil -- 466
end -- 454
local gitCommandHost -- 468
gitCommandHost = function(repoPath, command) -- 468
	local args = gitShellSplit(command) -- 469
	if not args[1] then -- 470
		return nil -- 470
	end -- 470
	do -- 471
		local _exp_0 = args[1] -- 471
		if "clone" == _exp_0 or "ls-remote" == _exp_0 then -- 472
			return gitHostFromURL(args[2]) -- 473
		elseif "fetch" == _exp_0 or "pull" == _exp_0 or "push" == _exp_0 then -- 474
			local remoteArg = gitCommandRemoteArg(args, 2) -- 475
			if not remoteArg then -- 476
				return nil -- 476
			end -- 476
			local url = gitHostFromURL(remoteArg) -- 477
			if url then -- 478
				return url -- 478
			end -- 478
			return gitHostFromURL(gitConfigRemoteURL(repoPath, remoteArg)) -- 479
		end -- 471
	end -- 471
	return nil -- 480
end -- 468
local gitAuthSelectionForCommand -- 482
gitAuthSelectionForCommand = function(repoPath, command) -- 482
	local host = gitCommandHost(repoPath, command) -- 483
	if not host then -- 484
		return nil -- 484
	end -- 484
	local items = gitCredentialsForHost(host) -- 485
	if #items == 0 then -- 486
		return nil -- 486
	end -- 486
	return { -- 487
		host = host, -- 487
		items = items -- 487
	} -- 487
end -- 482
local gitDefaultRemote -- 489
gitDefaultRemote = function(remoteStatus) -- 489
	local data = remoteStatus and remoteStatus.data -- 490
	if not (data and data.remotes and data.remotes[1]) then -- 491
		return nil -- 491
	end -- 491
	return data.remotes[1] -- 492
end -- 489
local gitCurrentBranch -- 494
gitCurrentBranch = function(branchStatus) -- 494
	local data = branchStatus and branchStatus.data -- 495
	if data and data.current and data.current ~= "" then -- 496
		return data.current -- 497
	end -- 496
	if data and data.branches then -- 498
		local _list_0 = data.branches -- 499
		for _index_0 = 1, #_list_0 do -- 499
			local branch = _list_0[_index_0] -- 499
			if branch.current then -- 500
				return branch.name -- 500
			end -- 500
		end -- 499
	end -- 498
	return nil -- 501
end -- 494
local gitHeadBranch -- 503
gitHeadBranch = function(repoPath) -- 503
	if gitInvalidRepoPath(repoPath) then -- 504
		return nil -- 504
	end -- 504
	local headPath = Path(repoPath, ".git", "HEAD") -- 505
	if not Content:exist(headPath) then -- 506
		return nil -- 506
	end -- 506
	local head = Content:load(headPath) -- 507
	if not head then -- 508
		return nil -- 508
	end -- 508
	local branch = head:match("^ref:%s*refs/heads/(.-)%s*$") -- 509
	if branch and branch ~= "" then -- 510
		return branch -- 510
	end -- 510
	return nil -- 511
end -- 503
local gitBranchesWithHead -- 513
gitBranchesWithHead = function(branchStatus, currentBranch) -- 513
	local branches = branchStatus and branchStatus.data and branchStatus.data.branches or { } -- 514
	if not (currentBranch and currentBranch ~= "") then -- 515
		return branches -- 515
	end -- 515
	for _index_0 = 1, #branches do -- 516
		local branch = branches[_index_0] -- 516
		if branch.name == currentBranch then -- 517
			return branches -- 517
		end -- 517
	end -- 516
	local withHead -- 518
	do -- 518
		local _accum_0 = { } -- 518
		local _len_0 = 1 -- 518
		for _index_0 = 1, #branches do -- 518
			local branch = branches[_index_0] -- 518
			_accum_0[_len_0] = branch -- 518
			_len_0 = _len_0 + 1 -- 518
		end -- 518
		withHead = _accum_0 -- 518
	end -- 518
	withHead[#withHead + 1] = { -- 519
		name = currentBranch, -- 519
		current = true, -- 519
		unborn = true -- 519
	} -- 519
	return withHead -- 520
end -- 513
local gitStatusMeansNotRepo -- 522
gitStatusMeansNotRepo = function(statusRes) -- 522
	local message = statusRes and (statusRes.message or statusRes.status and (statusRes.status.error or statusRes.status.message)) or "" -- 523
	message = tostring(message):lower() -- 524
	return message:find("repository does not exist", 1, true) or message:find("not a git repository", 1, true) -- 525
end -- 522
local gitSummary -- 527
gitSummary = function(repoPath) -- 527
	local statusRes = gitRunSync(repoPath, "status", nil, 120) -- 528
	if not statusRes.success then -- 529
		if gitStatusMeansNotRepo(statusRes) then -- 530
			return { -- 531
				success = true, -- 531
				isRepo = false, -- 531
				message = statusRes.message, -- 531
				status = statusRes.status -- 531
			} -- 531
		end -- 530
		return { -- 532
			success = false, -- 532
			message = statusRes.message or statusRes.status and (statusRes.status.error or statusRes.status.message) or "failed to check Git repository", -- 532
			status = statusRes.status -- 532
		} -- 532
	end -- 529
	local branchRes = gitRunSync(repoPath, "branch", nil, 120) -- 533
	local remoteRes = gitRunSync(repoPath, "remote -v", nil, 120) -- 534
	local status = statusRes.status -- 535
	local branchStatus = branchRes.status -- 536
	local remoteStatus = remoteRes.status -- 537
	local currentBranch = gitCurrentBranch(branchStatus) or gitHeadBranch(repoPath) -- 538
	local branches = gitBranchesWithHead(branchStatus, currentBranch) -- 539
	local logRes = gitRunSync(repoPath, "log --metadata-only -n 100", nil, 120) -- 540
	local logStatus -- 541
	if logRes.success then -- 541
		logStatus = logRes.status -- 542
	else -- 544
		logStatus = { -- 545
			state = "done", -- 545
			kind = "log", -- 546
			repoPath = repoPath, -- 547
			progress = 1, -- 548
			message = "git log completed", -- 549
			data = { -- 550
				commits = { } -- 550
			} -- 550
		} -- 544
	end -- 541
	local hasCommit = logStatus and logStatus.data and logStatus.data.commits and logStatus.data.commits[1] ~= nil -- 552
	local tagStatus -- 553
	if hasCommit then -- 553
		tagStatus = (gitRunSync(repoPath, "tag", nil, 120)).status -- 554
	else -- 556
		tagStatus = { -- 557
			state = "done", -- 557
			kind = "tag", -- 558
			repoPath = repoPath, -- 559
			progress = 1, -- 560
			message = "git tag completed", -- 561
			data = { -- 562
				tags = { } -- 562
			} -- 562
		} -- 556
	end -- 553
	local defaultRemote = gitDefaultRemote(remoteStatus) -- 564
	local lastCommit = nil -- 565
	if logStatus and logStatus.data and logStatus.data.commits and logStatus.data.commits[1] then -- 566
		lastCommit = logStatus.data.commits[1] -- 567
	end -- 566
	return { -- 569
		success = true, -- 569
		isRepo = true, -- 570
		clean = status.data and status.data.clean or false, -- 571
		currentBranch = currentBranch, -- 572
		defaultRemote = defaultRemote, -- 573
		remotes = remoteStatus and remoteStatus.data and remoteStatus.data.remotes or { }, -- 574
		branches = branches, -- 575
		lastCommit = lastCommit, -- 576
		status = status, -- 577
		branchStatus = branchStatus, -- 578
		remoteStatus = remoteStatus, -- 579
		historyStatus = logStatus, -- 580
		tagStatus = tagStatus -- 581
	} -- 568
end -- 527
HttpServer:post("/git/run", function(req) -- 583
	do -- 584
		local _type_0 = type(req) -- 584
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 584
		if _tab_0 then -- 584
			local body = req.body -- 584
			if body ~= nil then -- 584
				local repoPath, command, authId, optionsJSON = body.repoPath, body.command, body.authId, body.optionsJSON -- 585
				if authId and not optionsJSON then -- 586
					local credential = gitLoadCredential(authId) -- 587
					if credential then -- 587
						optionsJSON = gitAuthOptionsJSON(credential) -- 588
						DB:exec("update GitCredential set last_used_at = ? where id = ?", { -- 589
							os.time(), -- 589
							credential.id -- 589
						}) -- 589
					end -- 587
				elseif not optionsJSON then -- 590
					local authOk, authSelection = pcall(gitAuthSelectionForCommand, repoPath, command) -- 591
					if not authOk then -- 592
						authSelection = nil -- 592
					end -- 592
					if authSelection then -- 593
						if #authSelection.items == 1 then -- 594
							local credential = gitLoadCredential(authSelection.items[1].id) -- 595
							optionsJSON = gitAuthOptionsJSON(credential) -- 596
							DB:exec("update GitCredential set last_used_at = ? where id = ?", { -- 597
								os.time(), -- 597
								credential.id -- 597
							}) -- 597
						else -- 599
							return { -- 599
								success = false, -- 599
								message = "select a Git credential", -- 599
								needsCredentialSelection = true, -- 599
								host = authSelection.host, -- 599
								credentials = authSelection.items -- 599
							} -- 599
						end -- 594
					end -- 593
				end -- 586
				local jobId, err = gitStartJob(repoPath, command, optionsJSON) -- 600
				if not jobId then -- 601
					return { -- 601
						success = false, -- 601
						message = err -- 601
					} -- 601
				end -- 601
				return { -- 602
					success = true, -- 602
					jobId = jobId -- 602
				} -- 602
			end -- 584
		end -- 584
	end -- 584
	return invalidArguments -- 583
end) -- 583
HttpServer:post("/git/status", function(req) -- 604
	do -- 605
		local _type_0 = type(req) -- 605
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 605
		if _tab_0 then -- 605
			local jobId -- 605
			do -- 605
				local _obj_0 = req.body -- 605
				local _type_1 = type(_obj_0) -- 605
				if "table" == _type_1 or "userdata" == _type_1 then -- 605
					jobId = _obj_0.jobId -- 605
				end -- 605
			end -- 605
			if jobId ~= nil then -- 605
				local job = GitJobs[tonumber(jobId) or 0] -- 606
				if not job then -- 607
					return { -- 607
						success = false, -- 607
						message = "git job not found" -- 607
					} -- 607
				end -- 607
				return { -- 608
					success = true, -- 608
					status = job.status, -- 608
					command = job.command -- 608
				} -- 608
			end -- 605
		end -- 605
	end -- 605
	return invalidArguments -- 604
end) -- 604
HttpServer:post("/git/cancel", function(req) -- 610
	do -- 611
		local _type_0 = type(req) -- 611
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 611
		if _tab_0 then -- 611
			local jobId -- 611
			do -- 611
				local _obj_0 = req.body -- 611
				local _type_1 = type(_obj_0) -- 611
				if "table" == _type_1 or "userdata" == _type_1 then -- 611
					jobId = _obj_0.jobId -- 611
				end -- 611
			end -- 611
			if jobId ~= nil then -- 611
				local id = tonumber(jobId) -- 612
				if not id then -- 613
					return { -- 613
						success = false, -- 613
						message = "invalid jobId" -- 613
					} -- 613
				end -- 613
				return { -- 614
					success = Git:cancel(id) -- 614
				} -- 614
			end -- 611
		end -- 611
	end -- 611
	return invalidArguments -- 610
end) -- 610
HttpServer:postSchedule("/git/summary", function(req) -- 616
	do -- 617
		local _type_0 = type(req) -- 617
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 617
		if _tab_0 then -- 617
			local repoPath -- 617
			do -- 617
				local _obj_0 = req.body -- 617
				local _type_1 = type(_obj_0) -- 617
				if "table" == _type_1 or "userdata" == _type_1 then -- 617
					repoPath = _obj_0.repoPath -- 617
				end -- 617
			end -- 617
			if repoPath ~= nil then -- 617
				if gitInvalidRepoPath(repoPath) then -- 618
					return { -- 618
						success = false, -- 618
						message = "invalid repoPath" -- 618
					} -- 618
				end -- 618
				return gitSummary(repoPath) -- 619
			end -- 617
		end -- 617
	end -- 617
	return invalidArguments -- 616
end) -- 616
HttpServer:postSchedule("/git/status-files", function(req) -- 621
	do -- 622
		local _type_0 = type(req) -- 622
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 622
		if _tab_0 then -- 622
			local repoPath -- 622
			do -- 622
				local _obj_0 = req.body -- 622
				local _type_1 = type(_obj_0) -- 622
				if "table" == _type_1 or "userdata" == _type_1 then -- 622
					repoPath = _obj_0.repoPath -- 622
				end -- 622
			end -- 622
			if repoPath ~= nil then -- 622
				return gitRunSync(repoPath, "status", nil, 120) -- 623
			end -- 622
		end -- 622
	end -- 622
	return invalidArguments -- 621
end) -- 621
HttpServer:postSchedule("/git/discard-untracked", function(req) -- 625
	do -- 626
		local _type_0 = type(req) -- 626
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 626
		if _tab_0 then -- 626
			local body = req.body -- 626
			if body ~= nil then -- 626
				local repoPath, paths = body.repoPath, body.paths -- 627
				if gitInvalidRepoPath(repoPath) then -- 628
					return { -- 628
						success = false, -- 628
						message = "invalid repoPath" -- 628
					} -- 628
				end -- 628
				if not (type(paths) == "table") then -- 629
					return { -- 629
						success = false, -- 629
						message = "invalid paths" -- 629
					} -- 629
				end -- 629
				local statusRes = gitRunSync(repoPath, "status", nil, 10) -- 630
				if not statusRes.success then -- 631
					return statusRes -- 631
				end -- 631
				local untracked = { } -- 632
				local _list_0 = (statusRes.status.data and statusRes.status.data.files or { }) -- 633
				for _index_0 = 1, #_list_0 do -- 633
					local file = _list_0[_index_0] -- 633
					if file.staging == "?" or file.worktree == "?" then -- 634
						untracked[file.path] = true -- 635
					end -- 634
				end -- 633
				local removed = { } -- 636
				for _index_0 = 1, #paths do -- 637
					local relPath = paths[_index_0] -- 637
					relPath = tostring(relPath) -- 638
					if not gitPathInsideRepo(repoPath, relPath) then -- 639
						return { -- 639
							success = false, -- 639
							message = "unsafe path: " .. tostring(relPath) -- 639
						} -- 639
					end -- 639
					if not untracked[relPath] then -- 640
						return { -- 640
							success = false, -- 640
							message = "path is not untracked: " .. tostring(relPath) -- 640
						} -- 640
					end -- 640
				end -- 637
				for _index_0 = 1, #paths do -- 641
					local relPath = paths[_index_0] -- 641
					local targetPath = Path(repoPath, tostring(relPath)) -- 642
					if Content:exist(targetPath) then -- 643
						Content:remove(targetPath) -- 644
						removed[#removed + 1] = tostring(relPath) -- 645
					end -- 643
				end -- 641
				return { -- 646
					success = true, -- 646
					removed = removed -- 646
				} -- 646
			end -- 626
		end -- 626
	end -- 626
	return invalidArguments -- 625
end) -- 625
HttpServer:postSchedule("/git/file-diff", function(req) -- 648
	do -- 649
		local _type_0 = type(req) -- 649
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 649
		if _tab_0 then -- 649
			local body = req.body -- 649
			if body ~= nil then -- 649
				local repoPath, path, staged = body.repoPath, body.path, body.staged -- 650
				if gitInvalidRepoPath(repoPath) then -- 651
					return { -- 651
						success = false, -- 651
						message = "invalid repoPath" -- 651
					} -- 651
				end -- 651
				if not gitPathInsideRepo(repoPath, tostring(path)) then -- 652
					return { -- 652
						success = false, -- 652
						message = "unsafe path" -- 652
					} -- 652
				end -- 652
				local command -- 653
				if staged == true then -- 653
					command = "diff --staged -- " .. tostring(gitQuote(path)) -- 654
				else -- 656
					command = "diff -- " .. tostring(gitQuote(path)) -- 656
				end -- 653
				local res = gitRunSync(repoPath, command, nil, 10) -- 657
				if not res.success then -- 658
					return res -- 658
				end -- 658
				return { -- 659
					success = true, -- 659
					status = res.status, -- 659
					data = res.status and res.status.data -- 659
				} -- 659
			end -- 649
		end -- 649
	end -- 649
	return invalidArguments -- 648
end) -- 648
HttpServer:postSchedule("/git/commit-file-diff", function(req) -- 661
	do -- 662
		local _type_0 = type(req) -- 662
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 662
		if _tab_0 then -- 662
			local body = req.body -- 662
			if body ~= nil then -- 662
				local repoPath, commit, path = body.repoPath, body.commit, body.path -- 663
				if gitInvalidRepoPath(repoPath) then -- 664
					return { -- 664
						success = false, -- 664
						message = "invalid repoPath" -- 664
					} -- 664
				end -- 664
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 665
					return { -- 665
						success = false, -- 665
						message = "invalid commit" -- 665
					} -- 665
				end -- 665
				if not gitPathInsideRepo(repoPath, tostring(path)) then -- 666
					return { -- 666
						success = false, -- 666
						message = "unsafe path" -- 666
					} -- 666
				end -- 666
				local res = gitRunSync(repoPath, "diff " .. tostring(gitQuote(commit)) .. " -- " .. tostring(gitQuote(path)), nil, 10) -- 667
				if not res.success then -- 668
					return res -- 668
				end -- 668
				return { -- 669
					success = true, -- 669
					status = res.status, -- 669
					data = res.status and res.status.data -- 669
				} -- 669
			end -- 662
		end -- 662
	end -- 662
	return invalidArguments -- 661
end) -- 661
HttpServer:postSchedule("/git/history", function(req) -- 671
	do -- 672
		local _type_0 = type(req) -- 672
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 672
		if _tab_0 then -- 672
			local body = req.body -- 672
			if body ~= nil then -- 672
				local repoPath, limit = body.repoPath, body.limit -- 673
				limit = math.max(1, math.min(100, tonumber(limit) or 20)) -- 674
				return gitRunSync(repoPath, "log --metadata-only -n " .. tostring(limit), nil, 10) -- 675
			end -- 672
		end -- 672
	end -- 672
	return invalidArguments -- 671
end) -- 671
HttpServer:postSchedule("/git/remotes", function(req) -- 677
	do -- 678
		local _type_0 = type(req) -- 678
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 678
		if _tab_0 then -- 678
			local body = req.body -- 678
			if body ~= nil then -- 678
				local repoPath, command = body.repoPath, body.command -- 679
				command = command or "remote -v" -- 680
				return gitRunSync(repoPath, command, nil, 10) -- 681
			end -- 678
		end -- 678
	end -- 678
	return invalidArguments -- 677
end) -- 677
HttpServer:postSchedule("/git/branches", function(req) -- 683
	do -- 684
		local _type_0 = type(req) -- 684
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 684
		if _tab_0 then -- 684
			local body = req.body -- 684
			if body ~= nil then -- 684
				local repoPath, command = body.repoPath, body.command -- 685
				command = command or "branch" -- 686
				return gitRunSync(repoPath, command, nil, 10) -- 687
			end -- 684
		end -- 684
	end -- 684
	return invalidArguments -- 683
end) -- 683
HttpServer:postSchedule("/git/tags", function(req) -- 689
	do -- 690
		local _type_0 = type(req) -- 690
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 690
		if _tab_0 then -- 690
			local body = req.body -- 690
			if body ~= nil then -- 690
				local repoPath, command = body.repoPath, body.command -- 691
				command = command or "tag" -- 692
				return gitRunSync(repoPath, command, nil, 10) -- 693
			end -- 690
		end -- 690
	end -- 690
	return invalidArguments -- 689
end) -- 689
HttpServer:post("/git/profile/get", function() -- 695
	ensureGitTables() -- 696
	local rows = DB:query("select name, email from GitProfile where id = 1 limit 1") -- 697
	local profile -- 698
	if rows and rows[1] then -- 698
		profile = { -- 699
			name = rows[1][1], -- 699
			email = rows[1][2] -- 699
		} -- 699
	else -- 701
		profile = { -- 701
			name = "", -- 701
			email = "" -- 701
		} -- 701
	end -- 698
	return { -- 702
		success = true, -- 702
		profile = profile -- 702
	} -- 702
end) -- 695
HttpServer:post("/git/profile/save", function(req) -- 704
	do -- 705
		local _type_0 = type(req) -- 705
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 705
		if _tab_0 then -- 705
			local name -- 705
			do -- 705
				local _obj_0 = req.body -- 705
				local _type_1 = type(_obj_0) -- 705
				if "table" == _type_1 or "userdata" == _type_1 then -- 705
					name = _obj_0.name -- 705
				end -- 705
			end -- 705
			local email -- 705
			do -- 705
				local _obj_0 = req.body -- 705
				local _type_1 = type(_obj_0) -- 705
				if "table" == _type_1 or "userdata" == _type_1 then -- 705
					email = _obj_0.email -- 705
				end -- 705
			end -- 705
			if name ~= nil and email ~= nil then -- 705
				ensureGitTables() -- 706
				DB:exec("insert into GitProfile(id, name, email, updated_at) values(1, ?, ?, ?) on conflict(id) do update set name = excluded.name, email = excluded.email, updated_at = excluded.updated_at", { -- 708
					tostring(name or ""), -- 708
					tostring(email or ""), -- 709
					os.time() -- 710
				}) -- 707
				return { -- 712
					success = true -- 712
				} -- 712
			end -- 705
		end -- 705
	end -- 705
	return invalidArguments -- 704
end) -- 704
HttpServer:post("/git/auth/list", function(req) -- 714
	ensureGitTables() -- 715
	local host = nil -- 716
	do -- 717
		local _type_0 = type(req) -- 717
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 717
		if _tab_0 then -- 717
			local body = req.body -- 717
			if body ~= nil then -- 717
				host = body.host -- 718
			end -- 717
		end -- 717
	end -- 717
	local rows -- 719
	if host and host ~= "" then -- 719
		rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential where host = ? order by host asc, label asc, id asc", { -- 720
			tostring(host):lower() -- 720
		}) -- 720
	else -- 722
		rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential order by host asc, label asc, id asc") -- 722
	end -- 719
	local items -- 723
	if rows then -- 723
		local _accum_0 = { } -- 723
		local _len_0 = 1 -- 723
		for _index_0 = 1, #rows do -- 723
			local row = rows[_index_0] -- 723
			_accum_0[_len_0] = gitCredentialToPublic(row) -- 723
			_len_0 = _len_0 + 1 -- 723
		end -- 723
		items = _accum_0 -- 723
	else -- 723
		items = { } -- 723
	end -- 723
	return { -- 724
		success = true, -- 724
		items = items -- 724
	} -- 724
end) -- 714
HttpServer:postSchedule("/git/auth/match", function(req) -- 726
	do -- 727
		local _type_0 = type(req) -- 727
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 727
		if _tab_0 then -- 727
			local body = req.body -- 727
			if body ~= nil then -- 727
				if not (type(body) == "table") then -- 728
					return invalidArguments -- 728
				end -- 728
				local repoPath, command, url = body.repoPath, body.command, body.url -- 729
				if url ~= nil and type(url) ~= "string" then -- 730
					return invalidArguments -- 730
				end -- 730
				if not (type(url) == "string" and url ~= "") then -- 731
					if not (type(repoPath) == "string" and type(command) == "string") then -- 732
						return invalidArguments -- 732
					end -- 732
				end -- 731
				local host -- 733
				if url and url ~= "" then -- 733
					host = gitHostFromURL(url) -- 733
				else -- 733
					host = gitCommandHost(repoPath, command) -- 733
				end -- 733
				if not host then -- 734
					return { -- 734
						success = false, -- 734
						message = "git host is required" -- 734
					} -- 734
				end -- 734
				local items = gitCredentialsForHost(host) -- 735
				return { -- 736
					success = true, -- 736
					host = host, -- 736
					items = items, -- 736
					needsSelection = #items > 1, -- 736
					authId = (#items == 1 and items[1].id or nil) -- 736
				} -- 736
			end -- 727
		end -- 727
	end -- 727
	return invalidArguments -- 726
end) -- 726
HttpServer:post("/git/auth/save", function(req) -- 738
	do -- 739
		local _type_0 = type(req) -- 739
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 739
		if _tab_0 then -- 739
			local body = req.body -- 739
			if body ~= nil then -- 739
				local id, host, label, username, password, token = body.id, body.host, body.label, body.username, body.password, body.token -- 740
				host = tostring(host or ""):lower():match("^%s*(.-)%s*$") -- 741
				label = tostring(label or ""):match("^%s*(.-)%s*$") -- 742
				local credentialType = tostring(body.type or "token") -- 743
				username = tostring(username or "") -- 744
				local secret -- 745
				if credentialType == "basic" then -- 745
					secret = tostring(password or "") -- 745
				else -- 745
					secret = tostring(token or password or "") -- 745
				end -- 745
				if host == "" then -- 746
					return { -- 746
						success = false, -- 746
						message = "host is required" -- 746
					} -- 746
				end -- 746
				if label == "" then -- 747
					return { -- 747
						success = false, -- 747
						message = "label is required" -- 747
					} -- 747
				end -- 747
				if secret == "" then -- 748
					return { -- 748
						success = false, -- 748
						message = "secret is required" -- 748
					} -- 748
				end -- 748
				if not (("basic" == credentialType or "token" == credentialType)) then -- 749
					return { -- 749
						success = false, -- 749
						message = "invalid type" -- 749
					} -- 749
				end -- 749
				ensureGitTables() -- 750
				local now = os.time() -- 751
				if id then -- 752
					DB:exec("update GitCredential set host = ?, label = ?, type = ?, username = ?, secret = ?, updated_at = ? where id = ?", { -- 754
						host, -- 754
						label, -- 754
						credentialType, -- 754
						username, -- 754
						secret, -- 754
						now, -- 754
						(tonumber(id) or 0) -- 754
					}) -- 753
					return { -- 756
						success = true, -- 756
						id = tonumber(id) -- 756
					} -- 756
				else -- 758
					DB:exec("insert into GitCredential(host, label, type, username, secret, created_at, updated_at) values(?, ?, ?, ?, ?, ?, ?)", { -- 759
						host, -- 759
						label, -- 759
						credentialType, -- 759
						username, -- 759
						secret, -- 759
						now, -- 759
						now -- 759
					}) -- 758
					local rows = DB:query("select last_insert_rowid()") -- 761
					return { -- 762
						success = true, -- 762
						id = rows and rows[1] and rows[1][1] -- 762
					} -- 762
				end -- 752
			end -- 739
		end -- 739
	end -- 739
	return invalidArguments -- 738
end) -- 738
HttpServer:post("/git/auth/delete", function(req) -- 764
	do -- 765
		local _type_0 = type(req) -- 765
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 765
		if _tab_0 then -- 765
			local id -- 765
			do -- 765
				local _obj_0 = req.body -- 765
				local _type_1 = type(_obj_0) -- 765
				if "table" == _type_1 or "userdata" == _type_1 then -- 765
					id = _obj_0.id -- 765
				end -- 765
			end -- 765
			if id ~= nil then -- 765
				ensureGitTables() -- 766
				local credentialId = tonumber(id) or 0 -- 767
				DB:exec("delete from GitCredential where id = ?", { -- 768
					credentialId -- 768
				}) -- 768
				return { -- 769
					success = true -- 769
				} -- 769
			end -- 765
		end -- 765
	end -- 765
	return invalidArguments -- 764
end) -- 764
HttpServer:postSchedule("/git/auth/test", function(req) -- 771
	do -- 772
		local _type_0 = type(req) -- 772
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 772
		if _tab_0 then -- 772
			local body = req.body -- 772
			if body ~= nil then -- 772
				local repoPath, url, authId = body.repoPath, body.url, body.authId -- 773
				local credential = gitLoadCredential(authId) -- 774
				local optionsJSON = gitAuthOptionsJSON(credential) -- 775
				return gitRunSync(repoPath, "ls-remote " .. tostring(gitQuote(url)), optionsJSON, 20) -- 776
			end -- 772
		end -- 772
	end -- 772
	return invalidArguments -- 771
end) -- 771
HttpServer:post("/agent/storage/usage", function() -- 779
	return AgentStorage.getStorageUsage() -- 779
end) -- 779
HttpServer:post("/agent/session/create", function(req) -- 781
	do -- 782
		local _type_0 = type(req) -- 782
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 782
		if _tab_0 then -- 782
			local projectRoot -- 782
			do -- 782
				local _obj_0 = req.body -- 782
				local _type_1 = type(_obj_0) -- 782
				if "table" == _type_1 or "userdata" == _type_1 then -- 782
					projectRoot = _obj_0.projectRoot -- 782
				end -- 782
			end -- 782
			local title -- 782
			do -- 782
				local _obj_0 = req.body -- 782
				local _type_1 = type(_obj_0) -- 782
				if "table" == _type_1 or "userdata" == _type_1 then -- 782
					title = _obj_0.title -- 782
				end -- 782
			end -- 782
			if projectRoot ~= nil and title ~= nil then -- 782
				return AgentSession.createSession(projectRoot, title, req.body.newSession == true) -- 783
			end -- 782
		end -- 782
	end -- 782
	return invalidArguments -- 781
end) -- 781
HttpServer:post("/agent/session/fork", function(req) -- 785
	do -- 786
		local _type_0 = type(req) -- 786
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 786
		if _tab_0 then -- 786
			local sessionId -- 786
			do -- 786
				local _obj_0 = req.body -- 786
				local _type_1 = type(_obj_0) -- 786
				if "table" == _type_1 or "userdata" == _type_1 then -- 786
					sessionId = _obj_0.sessionId -- 786
				end -- 786
			end -- 786
			local messageId -- 786
			do -- 786
				local _obj_0 = req.body -- 786
				local _type_1 = type(_obj_0) -- 786
				if "table" == _type_1 or "userdata" == _type_1 then -- 786
					messageId = _obj_0.messageId -- 786
				end -- 786
			end -- 786
			if sessionId ~= nil and messageId ~= nil then -- 786
				return AgentSession.forkSession(sessionId, messageId) -- 787
			end -- 786
		end -- 786
	end -- 786
	return invalidArguments -- 785
end) -- 785
HttpServer:post("/agent/session/list", function(req) -- 789
	do -- 790
		local _type_0 = type(req) -- 790
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 790
		if _tab_0 then -- 790
			local projectRoot -- 790
			do -- 790
				local _obj_0 = req.body -- 790
				local _type_1 = type(_obj_0) -- 790
				if "table" == _type_1 or "userdata" == _type_1 then -- 790
					projectRoot = _obj_0.projectRoot -- 790
				end -- 790
			end -- 790
			if projectRoot ~= nil then -- 790
				return AgentSession.listSessions(projectRoot) -- 791
			end -- 790
		end -- 790
	end -- 790
	return invalidArguments -- 789
end) -- 789
HttpServer:postSchedule("/agent/session/delete", function(req) -- 793
	do -- 794
		local _type_0 = type(req) -- 794
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 794
		if _tab_0 then -- 794
			local sessionId -- 794
			do -- 794
				local _obj_0 = req.body -- 794
				local _type_1 = type(_obj_0) -- 794
				if "table" == _type_1 or "userdata" == _type_1 then -- 794
					sessionId = _obj_0.sessionId -- 794
				end -- 794
			end -- 794
			if sessionId ~= nil then -- 794
				local operation = AgentSession.beginSessionDeletion(sessionId) -- 795
				if not operation.success then -- 796
					return operation -- 796
				end -- 796
				local _ <close> = setmetatable({ }, { -- 797
					__close = function() -- 797
						return operation.close() -- 797
					end -- 797
				}) -- 797
				local deadline = App.runningTime + 10 -- 798
				while true do -- 799
					local result = operation.poll() -- 800
					if not result.success then -- 801
						return result -- 801
					end -- 801
					if result.quiescent then -- 802
						return operation.finish() -- 802
					end -- 802
					if App.runningTime >= deadline then -- 803
						return { -- 804
							success = false, -- 804
							message = "session task tree did not stop before the deletion deadline; conversation retained" -- 804
						} -- 804
					end -- 803
					sleep(0.02) -- 805
				end -- 799
			end -- 794
		end -- 794
	end -- 794
	return invalidArguments -- 793
end) -- 793
HttpServer:post("/agent/session/create-sub", function(req) -- 807
	do -- 808
		local _type_0 = type(req) -- 808
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 808
		if _tab_0 then -- 808
			local parentSessionId -- 808
			do -- 808
				local _obj_0 = req.body -- 808
				local _type_1 = type(_obj_0) -- 808
				if "table" == _type_1 or "userdata" == _type_1 then -- 808
					parentSessionId = _obj_0.parentSessionId -- 808
				end -- 808
			end -- 808
			local title -- 808
			do -- 808
				local _obj_0 = req.body -- 808
				local _type_1 = type(_obj_0) -- 808
				if "table" == _type_1 or "userdata" == _type_1 then -- 808
					title = _obj_0.title -- 808
				end -- 808
			end -- 808
			if parentSessionId ~= nil and title ~= nil then -- 808
				return AgentSession.createSubSession(parentSessionId, title) -- 809
			end -- 808
		end -- 808
	end -- 808
	return invalidArguments -- 807
end) -- 807
HttpServer:post("/agent/session/get", function(req) -- 811
	do -- 812
		local _type_0 = type(req) -- 812
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 812
		if _tab_0 then -- 812
			local sessionId -- 812
			do -- 812
				local _obj_0 = req.body -- 812
				local _type_1 = type(_obj_0) -- 812
				if "table" == _type_1 or "userdata" == _type_1 then -- 812
					sessionId = _obj_0.sessionId -- 812
				end -- 812
			end -- 812
			if sessionId ~= nil then -- 812
				return AgentSession.getSession(sessionId) -- 813
			end -- 812
		end -- 812
	end -- 812
	return invalidArguments -- 811
end) -- 811
HttpServer:post("/agent/vision/asset", function(req) -- 815
	do -- 816
		local _type_0 = type(req) -- 816
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 816
		if _tab_0 then -- 816
			local sessionId -- 816
			do -- 816
				local _obj_0 = req.body -- 816
				local _type_1 = type(_obj_0) -- 816
				if "table" == _type_1 or "userdata" == _type_1 then -- 816
					sessionId = _obj_0.sessionId -- 816
				end -- 816
			end -- 816
			local path -- 816
			do -- 816
				local _obj_0 = req.body -- 816
				local _type_1 = type(_obj_0) -- 816
				if "table" == _type_1 or "userdata" == _type_1 then -- 816
					path = _obj_0.path -- 816
				end -- 816
			end -- 816
			if sessionId ~= nil and path ~= nil then -- 816
				return AgentVisionAssets.getSessionVisionImageFromPath(sessionId, path) -- 817
			end -- 816
		end -- 816
	end -- 816
	return invalidArguments -- 815
end) -- 815
HttpServer:post("/agent/session/mode", function(req) -- 819
	do -- 820
		local _type_0 = type(req) -- 820
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 820
		if _tab_0 then -- 820
			local sessionId -- 820
			do -- 820
				local _obj_0 = req.body -- 820
				local _type_1 = type(_obj_0) -- 820
				if "table" == _type_1 or "userdata" == _type_1 then -- 820
					sessionId = _obj_0.sessionId -- 820
				end -- 820
			end -- 820
			local workMode -- 820
			do -- 820
				local _obj_0 = req.body -- 820
				local _type_1 = type(_obj_0) -- 820
				if "table" == _type_1 or "userdata" == _type_1 then -- 820
					workMode = _obj_0.workMode -- 820
				end -- 820
			end -- 820
			if sessionId ~= nil and workMode ~= nil then -- 820
				return AgentSession.setWorkMode(sessionId, workMode) -- 821
			end -- 820
		end -- 820
	end -- 820
	return invalidArguments -- 819
end) -- 819
HttpServer:post("/agent/session/send", function(req) -- 823
	do -- 824
		local _type_0 = type(req) -- 824
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 824
		if _tab_0 then -- 824
			local sessionId -- 824
			do -- 824
				local _obj_0 = req.body -- 824
				local _type_1 = type(_obj_0) -- 824
				if "table" == _type_1 or "userdata" == _type_1 then -- 824
					sessionId = _obj_0.sessionId -- 824
				end -- 824
			end -- 824
			local prompt -- 824
			do -- 824
				local _obj_0 = req.body -- 824
				local _type_1 = type(_obj_0) -- 824
				if "table" == _type_1 or "userdata" == _type_1 then -- 824
					prompt = _obj_0.prompt -- 824
				end -- 824
			end -- 824
			if sessionId ~= nil and prompt ~= nil then -- 824
				return AgentSession.sendPrompt(sessionId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId, nil, nil, req.body.submission) -- 825
			end -- 824
		end -- 824
	end -- 824
	return invalidArguments -- 823
end) -- 823
HttpServer:post("/agent/session/send-local", function(req) -- 827
	do -- 828
		local _type_0 = type(req) -- 828
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 828
		if _tab_0 then -- 828
			local sessionId -- 828
			do -- 828
				local _obj_0 = req.body -- 828
				local _type_1 = type(_obj_0) -- 828
				if "table" == _type_1 or "userdata" == _type_1 then -- 828
					sessionId = _obj_0.sessionId -- 828
				end -- 828
			end -- 828
			local prompt -- 828
			do -- 828
				local _obj_0 = req.body -- 828
				local _type_1 = type(_obj_0) -- 828
				if "table" == _type_1 or "userdata" == _type_1 then -- 828
					prompt = _obj_0.prompt -- 828
				end -- 828
			end -- 828
			local localAgentConfigId -- 828
			do -- 828
				local _obj_0 = req.body -- 828
				local _type_1 = type(_obj_0) -- 828
				if "table" == _type_1 or "userdata" == _type_1 then -- 828
					localAgentConfigId = _obj_0.localAgentConfigId -- 828
				end -- 828
			end -- 828
			if sessionId ~= nil and prompt ~= nil and localAgentConfigId ~= nil then -- 828
				return AgentSession.sendLocalPrompt(sessionId, prompt, localAgentConfigId, req.body.submission) -- 829
			end -- 828
		end -- 828
	end -- 828
	return invalidArguments -- 827
end) -- 827
HttpServer:post("/agent/session/local/new", function(req) -- 831
	do -- 832
		local _type_0 = type(req) -- 832
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 832
		if _tab_0 then -- 832
			local sessionId -- 832
			do -- 832
				local _obj_0 = req.body -- 832
				local _type_1 = type(_obj_0) -- 832
				if "table" == _type_1 or "userdata" == _type_1 then -- 832
					sessionId = _obj_0.sessionId -- 832
				end -- 832
			end -- 832
			if sessionId ~= nil then -- 832
				return AgentLocalAgent.abandonSession(sessionId) -- 833
			end -- 832
		end -- 832
	end -- 832
	return invalidArguments -- 831
end) -- 831
HttpServer:post("/agent/session/local/info", function(req) -- 835
	do -- 836
		local _type_0 = type(req) -- 836
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 836
		if _tab_0 then -- 836
			local sessionId -- 836
			do -- 836
				local _obj_0 = req.body -- 836
				local _type_1 = type(_obj_0) -- 836
				if "table" == _type_1 or "userdata" == _type_1 then -- 836
					sessionId = _obj_0.sessionId -- 836
				end -- 836
			end -- 836
			if sessionId ~= nil then -- 836
				local info = AgentLocalAgent.getSessionInfo(sessionId) -- 837
				return { -- 838
					success = true, -- 838
					info = info -- 838
				} -- 838
			end -- 836
		end -- 836
	end -- 836
	return invalidArguments -- 835
end) -- 835
HttpServer:post("/agent/session/continue", function(req) -- 840
	do -- 841
		local _type_0 = type(req) -- 841
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 841
		if _tab_0 then -- 841
			local sessionId -- 841
			do -- 841
				local _obj_0 = req.body -- 841
				local _type_1 = type(_obj_0) -- 841
				if "table" == _type_1 or "userdata" == _type_1 then -- 841
					sessionId = _obj_0.sessionId -- 841
				end -- 841
			end -- 841
			if sessionId ~= nil then -- 841
				return AgentSession.continuePrompt(sessionId, req.body.disabledAgentTools, req.body.llmConfigId) -- 842
			end -- 841
		end -- 841
	end -- 841
	return invalidArguments -- 840
end) -- 840
HttpServer:post("/agent/session/finish-handoff", function(req) -- 844
	do -- 845
		local _type_0 = type(req) -- 845
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 845
		if _tab_0 then -- 845
			local sessionId -- 845
			do -- 845
				local _obj_0 = req.body -- 845
				local _type_1 = type(_obj_0) -- 845
				if "table" == _type_1 or "userdata" == _type_1 then -- 845
					sessionId = _obj_0.sessionId -- 845
				end -- 845
			end -- 845
			if sessionId ~= nil then -- 845
				return AgentSession.finishSubSessionHandoff(sessionId, req.body.llmConfigId) -- 846
			end -- 845
		end -- 845
	end -- 845
	return invalidArguments -- 844
end) -- 844
HttpServer:post("/agent/session/resend", function(req) -- 848
	do -- 849
		local _type_0 = type(req) -- 849
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 849
		if _tab_0 then -- 849
			local sessionId -- 849
			do -- 849
				local _obj_0 = req.body -- 849
				local _type_1 = type(_obj_0) -- 849
				if "table" == _type_1 or "userdata" == _type_1 then -- 849
					sessionId = _obj_0.sessionId -- 849
				end -- 849
			end -- 849
			local messageId -- 849
			do -- 849
				local _obj_0 = req.body -- 849
				local _type_1 = type(_obj_0) -- 849
				if "table" == _type_1 or "userdata" == _type_1 then -- 849
					messageId = _obj_0.messageId -- 849
				end -- 849
			end -- 849
			local prompt -- 849
			do -- 849
				local _obj_0 = req.body -- 849
				local _type_1 = type(_obj_0) -- 849
				if "table" == _type_1 or "userdata" == _type_1 then -- 849
					prompt = _obj_0.prompt -- 849
				end -- 849
			end -- 849
			if sessionId ~= nil and messageId ~= nil and prompt ~= nil then -- 849
				return AgentSession.resendPrompt(sessionId, messageId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId) -- 850
			end -- 849
		end -- 849
	end -- 849
	return invalidArguments -- 848
end) -- 848
HttpServer:post("/agent/session/questionnaire/respond", function(req) -- 852
	do -- 853
		local _type_0 = type(req) -- 853
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 853
		if _tab_0 then -- 853
			local sessionId -- 853
			do -- 853
				local _obj_0 = req.body -- 853
				local _type_1 = type(_obj_0) -- 853
				if "table" == _type_1 or "userdata" == _type_1 then -- 853
					sessionId = _obj_0.sessionId -- 853
				end -- 853
			end -- 853
			local questionnaireId -- 853
			do -- 853
				local _obj_0 = req.body -- 853
				local _type_1 = type(_obj_0) -- 853
				if "table" == _type_1 or "userdata" == _type_1 then -- 853
					questionnaireId = _obj_0.questionnaireId -- 853
				end -- 853
			end -- 853
			local answers -- 853
			do -- 853
				local _obj_0 = req.body -- 853
				local _type_1 = type(_obj_0) -- 853
				if "table" == _type_1 or "userdata" == _type_1 then -- 853
					answers = _obj_0.answers -- 853
				end -- 853
			end -- 853
			if sessionId ~= nil and questionnaireId ~= nil and answers ~= nil then -- 853
				return AgentSession.respondQuestionnaire(sessionId, questionnaireId, answers, req.body.llmConfigId) -- 854
			end -- 853
		end -- 853
	end -- 853
	return invalidArguments -- 852
end) -- 852
HttpServer:post("/agent/session/questionnaire/cancel", function(req) -- 856
	do -- 857
		local _type_0 = type(req) -- 857
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 857
		if _tab_0 then -- 857
			local sessionId -- 857
			do -- 857
				local _obj_0 = req.body -- 857
				local _type_1 = type(_obj_0) -- 857
				if "table" == _type_1 or "userdata" == _type_1 then -- 857
					sessionId = _obj_0.sessionId -- 857
				end -- 857
			end -- 857
			local questionnaireId -- 857
			do -- 857
				local _obj_0 = req.body -- 857
				local _type_1 = type(_obj_0) -- 857
				if "table" == _type_1 or "userdata" == _type_1 then -- 857
					questionnaireId = _obj_0.questionnaireId -- 857
				end -- 857
			end -- 857
			if sessionId ~= nil and questionnaireId ~= nil then -- 857
				return AgentSession.cancelQuestionnaire(sessionId, questionnaireId, req.body.llmConfigId) -- 858
			end -- 857
		end -- 857
	end -- 857
	return invalidArguments -- 856
end) -- 856
HttpServer:post("/agent/task/status", function(req) -- 860
	do -- 861
		local _type_0 = type(req) -- 861
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 861
		if _tab_0 then -- 861
			local sessionId -- 861
			do -- 861
				local _obj_0 = req.body -- 861
				local _type_1 = type(_obj_0) -- 861
				if "table" == _type_1 or "userdata" == _type_1 then -- 861
					sessionId = _obj_0.sessionId -- 861
				end -- 861
			end -- 861
			if sessionId ~= nil then -- 861
				local res = AgentSession.getSession(sessionId) -- 862
				if not res.success then -- 863
					return res -- 863
				end -- 863
				local taskId = res.session.currentTaskId -- 864
				local checkpoints -- 865
				if taskId then -- 865
					checkpoints = AgentTools.listCheckpoints(taskId) -- 865
				else -- 865
					checkpoints = { } -- 865
				end -- 865
				return { -- 867
					success = true, -- 867
					session = res.session, -- 868
					relatedSessions = res.relatedSessions, -- 869
					spawnInfo = res.spawnInfo, -- 870
					messages = res.messages, -- 871
					steps = res.steps, -- 872
					checkpoints = checkpoints, -- 873
					pendingQuestionnaire = res.pendingQuestionnaire, -- 874
					hasActivePlan = res.hasActivePlan -- 875
				} -- 866
			end -- 861
		end -- 861
	end -- 861
	return invalidArguments -- 860
end) -- 860
HttpServer:post("/agent/task/running", function() -- 877
	local res = AgentSession.listRunningSessions() -- 878
	if res.success and #res.sessions == 0 then -- 879
		res.sessions = nil -- 880
	end -- 879
	return res -- 881
end) -- 877
HttpServer:post("/agent/task/stop", function(req) -- 883
	do -- 884
		local _type_0 = type(req) -- 884
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 884
		if _tab_0 then -- 884
			local sessionId -- 884
			do -- 884
				local _obj_0 = req.body -- 884
				local _type_1 = type(_obj_0) -- 884
				if "table" == _type_1 or "userdata" == _type_1 then -- 884
					sessionId = _obj_0.sessionId -- 884
				end -- 884
			end -- 884
			if sessionId ~= nil then -- 884
				return AgentSession.stopSessionTask(sessionId) -- 885
			end -- 884
		end -- 884
	end -- 884
	return invalidArguments -- 883
end) -- 883
HttpServer:post("/agent/checkpoint/list", function(req) -- 887
	do -- 888
		local _type_0 = type(req) -- 888
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 888
		if _tab_0 then -- 888
			local taskId -- 888
			do -- 888
				local _obj_0 = req.body -- 888
				local _type_1 = type(_obj_0) -- 888
				if "table" == _type_1 or "userdata" == _type_1 then -- 888
					taskId = _obj_0.taskId -- 888
				end -- 888
			end -- 888
			local sessionId -- 888
			do -- 888
				local _obj_0 = req.body -- 888
				local _type_1 = type(_obj_0) -- 888
				if "table" == _type_1 or "userdata" == _type_1 then -- 888
					sessionId = _obj_0.sessionId -- 888
				end -- 888
			end -- 888
			if sessionId ~= nil then -- 888
				if not taskId and sessionId then -- 889
					taskId = AgentSession.getCurrentTaskId(sessionId) -- 890
				end -- 889
				if not taskId then -- 891
					return { -- 891
						success = false, -- 891
						message = "task not found" -- 891
					} -- 891
				end -- 891
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 892
				if not access.success then -- 893
					return access -- 893
				end -- 893
				return { -- 895
					success = true, -- 895
					taskId = taskId, -- 896
					checkpoints = AgentTools.listCheckpoints(taskId) -- 897
				} -- 894
			end -- 888
		end -- 888
	end -- 888
	return invalidArguments -- 887
end) -- 887
HttpServer:post("/agent/checkpoint/diff", function(req) -- 899
	do -- 900
		local _type_0 = type(req) -- 900
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 900
		if _tab_0 then -- 900
			local sessionId -- 900
			do -- 900
				local _obj_0 = req.body -- 900
				local _type_1 = type(_obj_0) -- 900
				if "table" == _type_1 or "userdata" == _type_1 then -- 900
					sessionId = _obj_0.sessionId -- 900
				end -- 900
			end -- 900
			local checkpointId -- 900
			do -- 900
				local _obj_0 = req.body -- 900
				local _type_1 = type(_obj_0) -- 900
				if "table" == _type_1 or "userdata" == _type_1 then -- 900
					checkpointId = _obj_0.checkpointId -- 900
				end -- 900
			end -- 900
			if sessionId ~= nil and checkpointId ~= nil then -- 900
				if not (checkpointId > 0) then -- 901
					return { -- 901
						success = false, -- 901
						message = "invalid checkpointId" -- 901
					} -- 901
				end -- 901
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 902
				if not access.success then -- 903
					return access -- 903
				end -- 903
				return AgentTools.getCheckpointDiff(checkpointId) -- 904
			end -- 900
		end -- 900
	end -- 900
	return invalidArguments -- 899
end) -- 899
HttpServer:post("/agent/task/diff", function(req) -- 906
	do -- 907
		local _type_0 = type(req) -- 907
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 907
		if _tab_0 then -- 907
			local sessionId -- 907
			do -- 907
				local _obj_0 = req.body -- 907
				local _type_1 = type(_obj_0) -- 907
				if "table" == _type_1 or "userdata" == _type_1 then -- 907
					sessionId = _obj_0.sessionId -- 907
				end -- 907
			end -- 907
			local taskId -- 907
			do -- 907
				local _obj_0 = req.body -- 907
				local _type_1 = type(_obj_0) -- 907
				if "table" == _type_1 or "userdata" == _type_1 then -- 907
					taskId = _obj_0.taskId -- 907
				end -- 907
			end -- 907
			if sessionId ~= nil and taskId ~= nil then -- 907
				if not (taskId > 0) then -- 908
					return { -- 908
						success = false, -- 908
						message = "invalid taskId" -- 908
					} -- 908
				end -- 908
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 909
				if not access.success then -- 910
					return access -- 910
				end -- 910
				return AgentTools.getTaskChangeSetDiff(taskId) -- 911
			end -- 907
		end -- 907
	end -- 907
	return invalidArguments -- 906
end) -- 906
HttpServer:post("/agent/checkpoint/rollback", function(req) -- 913
	do -- 914
		local _type_0 = type(req) -- 914
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 914
		if _tab_0 then -- 914
			local sessionId -- 914
			do -- 914
				local _obj_0 = req.body -- 914
				local _type_1 = type(_obj_0) -- 914
				if "table" == _type_1 or "userdata" == _type_1 then -- 914
					sessionId = _obj_0.sessionId -- 914
				end -- 914
			end -- 914
			local checkpointId -- 914
			do -- 914
				local _obj_0 = req.body -- 914
				local _type_1 = type(_obj_0) -- 914
				if "table" == _type_1 or "userdata" == _type_1 then -- 914
					checkpointId = _obj_0.checkpointId -- 914
				end -- 914
			end -- 914
			if sessionId ~= nil and checkpointId ~= nil then -- 914
				if not (checkpointId > 0) then -- 915
					return { -- 915
						success = false, -- 915
						message = "invalid checkpointId" -- 915
					} -- 915
				end -- 915
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 916
				if not access.success then -- 917
					return access -- 917
				end -- 917
				local rollbackRes = AgentTools.rollbackCheckpoint(checkpointId, access.session.projectRoot) -- 918
				if not rollbackRes.success then -- 919
					return rollbackRes -- 919
				end -- 919
				return { -- 921
					success = true, -- 921
					checkpointId = rollbackRes.checkpointId -- 922
				} -- 920
			end -- 914
		end -- 914
	end -- 914
	return invalidArguments -- 913
end) -- 913
HttpServer:post("/agent/task/rollback", function(req) -- 924
	do -- 925
		local _type_0 = type(req) -- 925
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 925
		if _tab_0 then -- 925
			local sessionId -- 925
			do -- 925
				local _obj_0 = req.body -- 925
				local _type_1 = type(_obj_0) -- 925
				if "table" == _type_1 or "userdata" == _type_1 then -- 925
					sessionId = _obj_0.sessionId -- 925
				end -- 925
			end -- 925
			local taskId -- 925
			do -- 925
				local _obj_0 = req.body -- 925
				local _type_1 = type(_obj_0) -- 925
				if "table" == _type_1 or "userdata" == _type_1 then -- 925
					taskId = _obj_0.taskId -- 925
				end -- 925
			end -- 925
			if sessionId ~= nil and taskId ~= nil then -- 925
				if not (taskId > 0) then -- 926
					return { -- 926
						success = false, -- 926
						message = "invalid taskId" -- 926
					} -- 926
				end -- 926
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 927
				if not access.success then -- 928
					return access -- 928
				end -- 928
				local rollbackRes = AgentTools.rollbackTaskChangeSet(taskId, access.session.projectRoot) -- 929
				if not rollbackRes.success then -- 930
					return rollbackRes -- 930
				end -- 930
				return { -- 932
					success = true, -- 932
					taskId = rollbackRes.taskId, -- 933
					checkpointId = rollbackRes.checkpointId, -- 934
					checkpointCount = rollbackRes.checkpointCount -- 935
				} -- 931
			end -- 925
		end -- 925
	end -- 925
	return invalidArguments -- 924
end) -- 924
local getSearchPath -- 937
getSearchPath = function(file) -- 937
	do -- 938
		local dir = getProjectDirFromFile(file) -- 938
		if dir then -- 938
			return Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 939
		end -- 938
	end -- 938
	return "" -- 937
end -- 937
local getSearchFolders -- 941
getSearchFolders = function(file) -- 941
	do -- 942
		local dir = getProjectDirFromFile(file) -- 942
		if dir then -- 942
			return { -- 944
				Path(dir, "Script"), -- 944
				dir -- 945
			} -- 943
		end -- 942
	end -- 942
	return { } -- 941
end -- 941
local disabledCheckForLua = { -- 948
	"incompatible number of returns", -- 948
	"unknown", -- 949
	"cannot index", -- 950
	"module not found", -- 951
	"don't know how to resolve", -- 952
	"ContainerItem", -- 953
	"cannot resolve a type", -- 954
	"invalid key", -- 955
	"inconsistent index type", -- 956
	"cannot use operator", -- 957
	"attempting ipairs loop", -- 958
	"expects record or nominal", -- 959
	"variable is not being assigned", -- 960
	"<invalid type>", -- 961
	"<any type>", -- 962
	"using the '#' operator", -- 963
	"can't match a record", -- 964
	"redeclaration of variable", -- 965
	"cannot apply pairs", -- 966
	"not a function", -- 967
	"to%-be%-closed" -- 968
} -- 947
local yueCheck -- 970
yueCheck = function(file, content, lax) -- 970
	local isTIC80, tic80APIs = CheckTIC80Code(content) -- 971
	if isTIC80 then -- 972
		content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 973
	end -- 972
	local searchPath = getSearchPath(file) -- 974
	local checkResult, luaCodes = yue.checkAsync(content, searchPath, lax) -- 975
	local info = { } -- 976
	local globals = { } -- 977
	for _index_0 = 1, #checkResult do -- 978
		local _des_0 = checkResult[_index_0] -- 978
		local t, msg, line, col = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 978
		if "error" == t then -- 979
			info[#info + 1] = { -- 980
				"syntax", -- 980
				file, -- 980
				line, -- 980
				col, -- 980
				msg -- 980
			} -- 980
		elseif "global" == t then -- 981
			globals[#globals + 1] = { -- 982
				msg, -- 982
				line, -- 982
				col -- 982
			} -- 982
		end -- 979
	end -- 978
	if luaCodes then -- 983
		local success, lintResult = LintYueGlobals(luaCodes, globals, false) -- 984
		if success then -- 985
			luaCodes = luaCodes:gsub("%s*local%s*_ENV%s*=%s*Dora%([^%)]-%)[^\n\r]+[\n\r%s]*", "\n") -- 986
			if not (lintResult == "") then -- 987
				lintResult = lintResult .. "\n" -- 987
			end -- 987
			luaCodes = "-- [yue]: " .. tostring(file) .. "\n" .. tostring(lintResult) .. luaCodes -- 988
		else -- 989
			for _index_0 = 1, #lintResult do -- 989
				local _des_0 = lintResult[_index_0] -- 989
				local name, line, col = _des_0[1], _des_0[2], _des_0[3] -- 989
				if isTIC80 and tic80APIs[name] then -- 990
					goto _continue_0 -- 990
				end -- 990
				info[#info + 1] = { -- 991
					"syntax", -- 991
					file, -- 991
					line, -- 991
					col, -- 991
					"invalid global variable" -- 991
				} -- 991
				::_continue_0:: -- 990
			end -- 989
		end -- 985
	end -- 983
	return luaCodes, info -- 992
end -- 970
local luaCheck -- 994
luaCheck = function(file, content) -- 994
	local res, err = load(content, "check") -- 995
	if not res then -- 996
		local line, msg = err:match(".*:(%d+):%s*(.*)") -- 997
		return { -- 998
			success = false, -- 998
			info = { -- 998
				{ -- 998
					"syntax", -- 998
					file, -- 998
					tonumber(line), -- 998
					0, -- 998
					msg -- 998
				} -- 998
			} -- 998
		} -- 998
	end -- 996
	local success, info = teal.checkAsync(content, file, true, "") -- 999
	if info then -- 1000
		do -- 1001
			local _accum_0 = { } -- 1001
			local _len_0 = 1 -- 1001
			for _index_0 = 1, #info do -- 1001
				local item = info[_index_0] -- 1001
				local useCheck = true -- 1002
				if item[1] == "global" and "string" == type(item[5]) and item[5]:match("^cannot create global variable '__TS__") then -- 1005
					goto _continue_0 -- 1005
				end -- 1005
				if item[1] ~= "global" and not item[5]:match("unused") then -- 1006
					for _index_1 = 1, #disabledCheckForLua do -- 1007
						local check = disabledCheckForLua[_index_1] -- 1007
						if item[5]:match(check) then -- 1008
							useCheck = false -- 1009
						end -- 1008
					end -- 1007
				end -- 1006
				if not useCheck then -- 1010
					goto _continue_0 -- 1010
				end -- 1010
				do -- 1011
					local _exp_0 = item[1] -- 1011
					if "global" == _exp_0 then -- 1012
						item[1] = "syntax" -- 1013
					elseif "type" == _exp_0 then -- 1014
						item[1] = "warning" -- 1015
					elseif "parsing" == _exp_0 or "syntax" == _exp_0 then -- 1016
						goto _continue_0 -- 1017
					end -- 1011
				end -- 1011
				_accum_0[_len_0] = item -- 1018
				_len_0 = _len_0 + 1 -- 1002
				::_continue_0:: -- 1002
			end -- 1001
			info = _accum_0 -- 1001
		end -- 1001
		local hasHardError = false -- 1023
		for _index_0 = 1, #info do -- 1024
			local item = info[_index_0] -- 1024
			if item[1] ~= "warning" then -- 1025
				hasHardError = true -- 1026
				break -- 1027
			end -- 1025
		end -- 1024
		if not hasHardError then -- 1028
			info = nil -- 1029
			success = true -- 1030
		end -- 1028
	end -- 1000
	return { -- 1031
		success = success, -- 1031
		info = info -- 1031
	} -- 1031
end -- 994
local luaCheckWithLineInfo -- 1033
luaCheckWithLineInfo = function(file, luaCodes) -- 1033
	local res = luaCheck(file, luaCodes) -- 1034
	local info = { } -- 1035
	if not res.success then -- 1036
		local current = 1 -- 1037
		local lastLine = 1 -- 1038
		local lineMap = { } -- 1039
		for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1040
			local num = lineCode:match("--%s*(%d+)%s*$") -- 1041
			if num then -- 1042
				lastLine = tonumber(num) -- 1043
			end -- 1042
			lineMap[current] = lastLine -- 1044
			current = current + 1 -- 1045
		end -- 1040
		local _list_0 = res.info -- 1046
		for _index_0 = 1, #_list_0 do -- 1046
			local item = _list_0[_index_0] -- 1046
			item[3] = lineMap[item[3]] or 0 -- 1047
			item[4] = 0 -- 1048
			info[#info + 1] = item -- 1049
		end -- 1046
		return false, info -- 1050
	end -- 1036
	return true, info -- 1051
end -- 1033
local getCompiledYueLine -- 1053
getCompiledYueLine = function(content, line, row, file, lax) -- 1053
	local luaCodes = yueCheck(file, content, lax) -- 1054
	if not luaCodes then -- 1055
		return nil -- 1055
	end -- 1055
	local current = 1 -- 1056
	local lastLine = 1 -- 1057
	local targetLine = line:gsub("::", "\\"):gsub(":", "="):gsub("\\", ":"):match("[%w_%.:]+$") -- 1058
	local targetRow = nil -- 1059
	local lineMap = { } -- 1060
	for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1061
		local num = lineCode:match("--%s*(%d+)%s*$") -- 1062
		if num then -- 1063
			lastLine = tonumber(num) -- 1063
		end -- 1063
		lineMap[current] = lastLine -- 1064
		if row <= lastLine and not targetRow then -- 1065
			targetRow = current -- 1066
			break -- 1067
		end -- 1065
		current = current + 1 -- 1068
	end -- 1061
	targetRow = current -- 1069
	if targetLine and targetRow then -- 1070
		return luaCodes, targetLine, targetRow, lineMap -- 1071
	else -- 1073
		return nil -- 1073
	end -- 1070
end -- 1053
local godotCheckAsync -- 1075
godotCheckAsync = function(file, content, coalesce) -- 1075
	if coalesce == nil then -- 1075
		coalesce = true -- 1075
	end -- 1075
	if not (type(file) == "string" and Content:isAbsolutePath(file) and type(content) == "string") then -- 1076
		return { -- 1076
			success = false, -- 1076
			info = { -- 1076
				{ -- 1076
					"syntax", -- 1076
					tostring(file), -- 1076
					1, -- 1076
					0, -- 1076
					"Invalid Godot check request" -- 1076
				} -- 1076
			} -- 1076
		} -- 1076
	end -- 1076
	local releaseAgent = AgentHost.acquire() -- 1077
	local _ <close> = setmetatable({ }, { -- 1078
		__close = function() -- 1078
			return releaseAgent() -- 1078
		end -- 1078
	}) -- 1078
	local GodotBuild = require("Agent.Tool.GodotBuild") -- 1079
	local project = GodotBuild.findGodotProject(Content.writablePath, file) or GodotBuild.findGodotProject(Content.assetPath, file) -- 1080
	if not project then -- 1081
		return { -- 1081
			success = false, -- 1081
			info = { -- 1081
				{ -- 1081
					"syntax", -- 1081
					file, -- 1081
					1, -- 1081
					0, -- 1081
					"Godot file does not belong to a project with project.godot" -- 1081
				} -- 1081
			} -- 1081
		} -- 1081
	end -- 1081
	local GodotCheck = require("Agent.Tool.GodotCheck") -- 1082
	local result -- 1083
	local onFulfilled -- 1084
	onFulfilled = function(_, value) -- 1084
		result = value -- 1084
	end -- 1084
	local onRejected -- 1085
	onRejected = function(_, err) -- 1085
		result = { -- 1085
			success = false, -- 1085
			info = { -- 1085
				{ -- 1085
					"tool", -- 1085
					file, -- 1085
					1, -- 1085
					0, -- 1085
					tostring(err) -- 1085
				} -- 1085
			} -- 1085
		} -- 1085
	end -- 1085
	local promise = GodotCheck.checkGodotFile(project, file, content, coalesce) -- 1086
	promise["then"](promise, onFulfilled, onRejected) -- 1087
	wait(function() -- 1088
		return result ~= nil -- 1088
	end) -- 1088
	return result -- 1089
end -- 1075
HttpServer:postSchedule("/check", function(req) -- 1091
	do -- 1092
		local _type_0 = type(req) -- 1092
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1092
		if _tab_0 then -- 1092
			local file -- 1092
			do -- 1092
				local _obj_0 = req.body -- 1092
				local _type_1 = type(_obj_0) -- 1092
				if "table" == _type_1 or "userdata" == _type_1 then -- 1092
					file = _obj_0.file -- 1092
				end -- 1092
			end -- 1092
			local content -- 1092
			do -- 1092
				local _obj_0 = req.body -- 1092
				local _type_1 = type(_obj_0) -- 1092
				if "table" == _type_1 or "userdata" == _type_1 then -- 1092
					content = _obj_0.content -- 1092
				end -- 1092
			end -- 1092
			if file ~= nil and content ~= nil then -- 1092
				local ext = Path:getExt(file) -- 1093
				if "gd" == ext or "tscn" == ext or "tres" == ext or "gdshader" == ext or "gdshaderinc" == ext then -- 1094
					return godotCheckAsync(file, content) -- 1095
				elseif "tl" == ext then -- 1096
					local searchPath = getSearchPath(file) -- 1097
					do -- 1098
						local isTIC80 = CheckTIC80Code(content) -- 1098
						if isTIC80 then -- 1098
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1099
						end -- 1098
					end -- 1098
					local success, info = teal.checkAsync(content, file, false, searchPath) -- 1100
					return { -- 1101
						success = success, -- 1101
						info = info -- 1101
					} -- 1101
				elseif "lua" == ext then -- 1102
					do -- 1103
						local isTIC80 = CheckTIC80Code(content) -- 1103
						if isTIC80 then -- 1103
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1104
						end -- 1103
					end -- 1103
					return luaCheck(file, content) -- 1105
				elseif "yue" == ext then -- 1106
					local luaCodes, info = yueCheck(file, content, false) -- 1107
					local success = luaCodes ~= nil -- 1108
					if luaCodes then -- 1109
						local luaSuccess, luaInfo = luaCheckWithLineInfo(file, luaCodes) -- 1110
						do -- 1111
							local _tab_1 = { } -- 1111
							local _idx_0 = #_tab_1 + 1 -- 1111
							for _index_0 = 1, #info do -- 1111
								local _value_0 = info[_index_0] -- 1111
								_tab_1[_idx_0] = _value_0 -- 1111
								_idx_0 = _idx_0 + 1 -- 1111
							end -- 1111
							local _idx_1 = #_tab_1 + 1 -- 1111
							for _index_0 = 1, #luaInfo do -- 1111
								local _value_0 = luaInfo[_index_0] -- 1111
								_tab_1[_idx_1] = _value_0 -- 1111
								_idx_1 = _idx_1 + 1 -- 1111
							end -- 1111
							info = _tab_1 -- 1111
						end -- 1111
						success = success and luaSuccess -- 1112
					end -- 1109
					if #info > 0 then -- 1113
						return { -- 1114
							success = success, -- 1114
							info = info -- 1114
						} -- 1114
					else -- 1116
						return { -- 1116
							success = success -- 1116
						} -- 1116
					end -- 1113
				elseif "xml" == ext then -- 1117
					local success, result = xml.check(content) -- 1118
					if success then -- 1119
						local info -- 1120
						success, info = luaCheckWithLineInfo(file, result) -- 1120
						if #info > 0 then -- 1121
							return { -- 1122
								success = success, -- 1122
								info = info -- 1122
							} -- 1122
						else -- 1124
							return { -- 1124
								success = success -- 1124
							} -- 1124
						end -- 1121
					else -- 1126
						local info -- 1126
						do -- 1126
							local _accum_0 = { } -- 1126
							local _len_0 = 1 -- 1126
							for _index_0 = 1, #result do -- 1126
								local _des_0 = result[_index_0] -- 1126
								local row, err = _des_0[1], _des_0[2] -- 1126
								_accum_0[_len_0] = { -- 1127
									"syntax", -- 1127
									file, -- 1127
									row, -- 1127
									0, -- 1127
									err -- 1127
								} -- 1127
								_len_0 = _len_0 + 1 -- 1127
							end -- 1126
							info = _accum_0 -- 1126
						end -- 1126
						return { -- 1128
							success = false, -- 1128
							info = info -- 1128
						} -- 1128
					end -- 1119
				end -- 1094
			end -- 1092
		end -- 1092
	end -- 1092
	return { -- 1091
		success = true -- 1091
	} -- 1091
end) -- 1091
HttpServer:post("/body/parse", function(req) -- 1130
	do -- 1131
		local _type_0 = type(req) -- 1131
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1131
		if _tab_0 then -- 1131
			local file -- 1131
			do -- 1131
				local _obj_0 = req.body -- 1131
				local _type_1 = type(_obj_0) -- 1131
				if "table" == _type_1 or "userdata" == _type_1 then -- 1131
					file = _obj_0.file -- 1131
				end -- 1131
			end -- 1131
			local content -- 1131
			do -- 1131
				local _obj_0 = req.body -- 1131
				local _type_1 = type(_obj_0) -- 1131
				if "table" == _type_1 or "userdata" == _type_1 then -- 1131
					content = _obj_0.content -- 1131
				end -- 1131
			end -- 1131
			if file ~= nil and content ~= nil then -- 1131
				if not (file:sub(-6) == ".b.lua") then -- 1132
					return { -- 1133
						success = false, -- 1133
						phase = "request", -- 1133
						message = "only .b.lua files can be converted" -- 1133
					} -- 1133
				end -- 1132
				local loader, err = load("_ENV = {}\n" .. content) -- 1134
				if not loader then -- 1135
					return { -- 1136
						success = false, -- 1136
						phase = "parse", -- 1136
						message = tostring(err) -- 1136
					} -- 1136
				end -- 1135
				local ok, data = pcall(loader) -- 1137
				if not ok then -- 1138
					return { -- 1139
						success = false, -- 1139
						phase = "execute", -- 1139
						message = tostring(data) -- 1139
					} -- 1139
				end -- 1138
				if not ("table" == type(data) and data[1] == "Array") then -- 1140
					return { -- 1141
						success = false, -- 1141
						phase = "validate", -- 1141
						message = "body lua root must be {\"Array\", ...}" -- 1141
					} -- 1141
				end -- 1140
				local text, jsonErr = json.encode(data, false, true) -- 1142
				if not text then -- 1143
					return { -- 1144
						success = false, -- 1144
						phase = "encode", -- 1144
						message = tostring(jsonErr) -- 1144
					} -- 1144
				end -- 1143
				return { -- 1145
					success = true, -- 1145
					json = text -- 1145
				} -- 1145
			end -- 1131
		end -- 1131
	end -- 1131
	return { -- 1130
		success = false, -- 1130
		phase = "request", -- 1130
		message = "invalid request" -- 1130
	} -- 1130
end) -- 1130
local updateInferedDesc -- 1147
updateInferedDesc = function(infered) -- 1147
	if not infered.key or infered.key == "" or infered.desc:match("^polymorphic function %(with types ") then -- 1148
		return -- 1148
	end -- 1148
	local key, row = infered.key, infered.row -- 1149
	local codes = Content:loadAsync(key) -- 1150
	if codes then -- 1150
		local comments = { } -- 1151
		local line = 0 -- 1152
		local skipping = false -- 1153
		for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1154
			line = line + 1 -- 1155
			if line >= row then -- 1156
				break -- 1156
			end -- 1156
			if lineCode:match("^%s*%-%- @") then -- 1157
				skipping = true -- 1158
				goto _continue_0 -- 1159
			end -- 1157
			local result = lineCode:match("^%s*%-%- (.+)") -- 1160
			if result then -- 1160
				if not skipping then -- 1161
					comments[#comments + 1] = result -- 1161
				end -- 1161
			elseif #comments > 0 then -- 1162
				comments = { } -- 1163
				skipping = false -- 1164
			end -- 1160
			::_continue_0:: -- 1155
		end -- 1154
		infered.doc = table.concat(comments, "\n") -- 1165
	end -- 1150
end -- 1147
HttpServer:postSchedule("/infer", function(req) -- 1167
	do -- 1168
		local _type_0 = type(req) -- 1168
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1168
		if _tab_0 then -- 1168
			local lang -- 1168
			do -- 1168
				local _obj_0 = req.body -- 1168
				local _type_1 = type(_obj_0) -- 1168
				if "table" == _type_1 or "userdata" == _type_1 then -- 1168
					lang = _obj_0.lang -- 1168
				end -- 1168
			end -- 1168
			local file -- 1168
			do -- 1168
				local _obj_0 = req.body -- 1168
				local _type_1 = type(_obj_0) -- 1168
				if "table" == _type_1 or "userdata" == _type_1 then -- 1168
					file = _obj_0.file -- 1168
				end -- 1168
			end -- 1168
			local content -- 1168
			do -- 1168
				local _obj_0 = req.body -- 1168
				local _type_1 = type(_obj_0) -- 1168
				if "table" == _type_1 or "userdata" == _type_1 then -- 1168
					content = _obj_0.content -- 1168
				end -- 1168
			end -- 1168
			local line -- 1168
			do -- 1168
				local _obj_0 = req.body -- 1168
				local _type_1 = type(_obj_0) -- 1168
				if "table" == _type_1 or "userdata" == _type_1 then -- 1168
					line = _obj_0.line -- 1168
				end -- 1168
			end -- 1168
			local row -- 1168
			do -- 1168
				local _obj_0 = req.body -- 1168
				local _type_1 = type(_obj_0) -- 1168
				if "table" == _type_1 or "userdata" == _type_1 then -- 1168
					row = _obj_0.row -- 1168
				end -- 1168
			end -- 1168
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1168
				local searchPath = getSearchPath(file) -- 1169
				if "tl" == lang or "lua" == lang then -- 1170
					if CheckTIC80Code(content) then -- 1171
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1172
					end -- 1171
					local infered = teal.inferAsync(content, line, row, searchPath) -- 1173
					if (infered ~= nil) then -- 1174
						updateInferedDesc(infered) -- 1175
						return { -- 1176
							success = true, -- 1176
							infered = infered -- 1176
						} -- 1176
					end -- 1174
				elseif "yue" == lang then -- 1177
					local luaCodes, targetLine, targetRow, lineMap = getCompiledYueLine(content, line, row, file, true) -- 1178
					if not luaCodes then -- 1179
						return { -- 1179
							success = false -- 1179
						} -- 1179
					end -- 1179
					local infered = teal.inferAsync(luaCodes, targetLine, targetRow, searchPath) -- 1180
					if (infered ~= nil) then -- 1181
						local col -- 1182
						file, row, col = infered.file, infered.row, infered.col -- 1182
						if file == "" and row > 0 and col > 0 then -- 1183
							infered.row = lineMap[row] or 0 -- 1184
							infered.col = 0 -- 1185
						end -- 1183
						updateInferedDesc(infered) -- 1186
						return { -- 1187
							success = true, -- 1187
							infered = infered -- 1187
						} -- 1187
					end -- 1181
				end -- 1170
			end -- 1168
		end -- 1168
	end -- 1168
	return { -- 1167
		success = false -- 1167
	} -- 1167
end) -- 1167
local _anon_func_3 = function(doc) -- 1248
	local _accum_0 = { } -- 1248
	local _len_0 = 1 -- 1248
	local _list_0 = doc.params -- 1248
	for _index_0 = 1, #_list_0 do -- 1248
		local param = _list_0[_index_0] -- 1248
		_accum_0[_len_0] = param.name -- 1248
		_len_0 = _len_0 + 1 -- 1248
	end -- 1248
	return _accum_0 -- 1248
end -- 1248
local getParamDocs -- 1189
getParamDocs = function(signatures) -- 1189
	if not (signatures and #signatures > 0) then -- 1190
		return nil -- 1190
	end -- 1190
	local docs = { } -- 1191
	do -- 1192
		local codes = Content:loadAsync(signatures[1].file) -- 1192
		if codes then -- 1192
			local comments = { } -- 1193
			local params = { } -- 1194
			local line = 0 -- 1195
			local returnType = nil -- 1196
			for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1197
				line = line + 1 -- 1198
				local needBreak = true -- 1199
				for i, _des_0 in ipairs(signatures) do -- 1200
					local row = _des_0.row -- 1200
					if line >= row and not (docs[i] ~= nil) then -- 1201
						if #comments > 0 or #params > 0 or returnType then -- 1202
							docs[i] = { -- 1204
								doc = table.concat(comments, "  \n"), -- 1204
								returnType = returnType -- 1205
							} -- 1203
							if #params > 0 then -- 1207
								docs[i].params = params -- 1207
							end -- 1207
						else -- 1209
							docs[i] = false -- 1209
						end -- 1202
					end -- 1201
					if not docs[i] then -- 1210
						needBreak = false -- 1210
					end -- 1210
				end -- 1200
				if needBreak then -- 1211
					break -- 1211
				end -- 1211
				local result = lineCode:match("%s*%-%- (.+)") -- 1212
				if result then -- 1212
					local name, typ, desc = result:match("^@param%s*([%w_]+)%s*%(([^%)]-)%)%s*(.+)") -- 1213
					if not name then -- 1214
						name, typ, desc = result:match("^@param%s*(%.%.%.)%s*%(([^%)]-)%)%s*(.+)") -- 1215
					end -- 1214
					if name then -- 1216
						local pname = name -- 1217
						if desc:match("%[optional%]") or desc:match("%[可选%]") then -- 1218
							pname = pname .. "?" -- 1218
						end -- 1218
						params[#params + 1] = { -- 1220
							name = tostring(pname) .. ": " .. tostring(typ), -- 1220
							desc = "**" .. tostring(name) .. "**: " .. tostring(desc) -- 1221
						} -- 1219
					else -- 1224
						typ = result:match("^@return%s*%(([^%)]-)%)") -- 1224
						if typ then -- 1224
							if returnType then -- 1225
								returnType = returnType .. ", " .. typ -- 1226
							else -- 1228
								returnType = typ -- 1228
							end -- 1225
							result = result:gsub("@return", "**return:**") -- 1229
						end -- 1224
						comments[#comments + 1] = result -- 1230
					end -- 1216
				elseif #comments > 0 then -- 1231
					comments = { } -- 1232
					params = { } -- 1233
					returnType = nil -- 1234
				end -- 1212
			end -- 1197
		end -- 1192
	end -- 1192
	local results = { } -- 1235
	for i, signature in ipairs(signatures) do -- 1236
		local item = { -- 1238
			desc = signature.desc, -- 1238
			doc = "", -- 1239
			file = signature.file, -- 1240
			row = signature.row, -- 1241
			col = signature.col -- 1242
		} -- 1237
		do -- 1244
			local doc = docs[i] -- 1244
			if doc then -- 1244
				item.doc = doc.doc -- 1245
				if doc.params then -- 1246
					item.params = doc.params -- 1247
					item.desc = "function(" .. tostring(table.concat(_anon_func_3(doc), ', ')) .. ")" -- 1248
				elseif doc.returnType then -- 1249
					item.desc = "function()" -- 1250
				end -- 1246
				if doc.returnType then -- 1251
					item.desc = item.desc .. ": " .. tostring(doc.returnType) -- 1251
				end -- 1251
			end -- 1244
		end -- 1244
		results[#results + 1] = item -- 1252
	end -- 1236
	return results -- 1253
end -- 1189
HttpServer:postSchedule("/signature", function(req) -- 1255
	do -- 1256
		local _type_0 = type(req) -- 1256
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1256
		if _tab_0 then -- 1256
			local lang -- 1256
			do -- 1256
				local _obj_0 = req.body -- 1256
				local _type_1 = type(_obj_0) -- 1256
				if "table" == _type_1 or "userdata" == _type_1 then -- 1256
					lang = _obj_0.lang -- 1256
				end -- 1256
			end -- 1256
			local file -- 1256
			do -- 1256
				local _obj_0 = req.body -- 1256
				local _type_1 = type(_obj_0) -- 1256
				if "table" == _type_1 or "userdata" == _type_1 then -- 1256
					file = _obj_0.file -- 1256
				end -- 1256
			end -- 1256
			local content -- 1256
			do -- 1256
				local _obj_0 = req.body -- 1256
				local _type_1 = type(_obj_0) -- 1256
				if "table" == _type_1 or "userdata" == _type_1 then -- 1256
					content = _obj_0.content -- 1256
				end -- 1256
			end -- 1256
			local line -- 1256
			do -- 1256
				local _obj_0 = req.body -- 1256
				local _type_1 = type(_obj_0) -- 1256
				if "table" == _type_1 or "userdata" == _type_1 then -- 1256
					line = _obj_0.line -- 1256
				end -- 1256
			end -- 1256
			local row -- 1256
			do -- 1256
				local _obj_0 = req.body -- 1256
				local _type_1 = type(_obj_0) -- 1256
				if "table" == _type_1 or "userdata" == _type_1 then -- 1256
					row = _obj_0.row -- 1256
				end -- 1256
			end -- 1256
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1256
				local searchPath = getSearchPath(file) -- 1257
				if "tl" == lang or "lua" == lang then -- 1258
					if CheckTIC80Code(content) then -- 1259
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1260
					end -- 1259
					local signatures = teal.getSignatureAsync(content, line, row, searchPath) -- 1261
					if signatures then -- 1261
						signatures = getParamDocs(signatures) -- 1262
						if signatures then -- 1262
							return { -- 1263
								success = true, -- 1263
								signatures = signatures -- 1263
							} -- 1263
						end -- 1262
					end -- 1261
				elseif "yue" == lang then -- 1264
					local luaCodes, targetLine, targetRow, _lineMap = getCompiledYueLine(content, line, row, file, true) -- 1265
					if not luaCodes then -- 1266
						return { -- 1266
							success = false -- 1266
						} -- 1266
					end -- 1266
					do -- 1267
						local chainOp, chainCall = line:match("[^%w_]([%.\\])([^%.\\]+)$") -- 1267
						if chainOp then -- 1267
							local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1268
							if withVar then -- 1268
								targetLine = withVar .. (chainOp == '\\' and ':' or '.') .. chainCall -- 1269
							end -- 1268
						end -- 1267
					end -- 1267
					local signatures = teal.getSignatureAsync(luaCodes, targetLine, targetRow, searchPath) -- 1270
					if signatures then -- 1270
						signatures = getParamDocs(signatures) -- 1271
						if signatures then -- 1271
							return { -- 1272
								success = true, -- 1272
								signatures = signatures -- 1272
							} -- 1272
						end -- 1271
					else -- 1273
						signatures = teal.getSignatureAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1273
						if signatures then -- 1273
							signatures = getParamDocs(signatures) -- 1274
							if signatures then -- 1274
								return { -- 1275
									success = true, -- 1275
									signatures = signatures -- 1275
								} -- 1275
							end -- 1274
						end -- 1273
					end -- 1270
				end -- 1258
			end -- 1256
		end -- 1256
	end -- 1256
	return { -- 1255
		success = false -- 1255
	} -- 1255
end) -- 1255
local luaKeywords = { -- 1278
	'and', -- 1278
	'break', -- 1279
	'do', -- 1280
	'else', -- 1281
	'elseif', -- 1282
	'end', -- 1283
	'false', -- 1284
	'for', -- 1285
	'function', -- 1286
	'goto', -- 1287
	'if', -- 1288
	'in', -- 1289
	'local', -- 1290
	'nil', -- 1291
	'not', -- 1292
	'or', -- 1293
	'repeat', -- 1294
	'return', -- 1295
	'then', -- 1296
	'true', -- 1297
	'until', -- 1298
	'while' -- 1299
} -- 1277
local tealKeywords = { -- 1303
	'record', -- 1303
	'as', -- 1304
	'is', -- 1305
	'type', -- 1306
	'embed', -- 1307
	'enum', -- 1308
	'global', -- 1309
	'any', -- 1310
	'boolean', -- 1311
	'integer', -- 1312
	'number', -- 1313
	'string', -- 1314
	'thread' -- 1315
} -- 1302
local yueKeywords = { -- 1319
	"and", -- 1319
	"break", -- 1320
	"do", -- 1321
	"else", -- 1322
	"elseif", -- 1323
	"false", -- 1324
	"for", -- 1325
	"goto", -- 1326
	"if", -- 1327
	"in", -- 1328
	"local", -- 1329
	"nil", -- 1330
	"not", -- 1331
	"or", -- 1332
	"repeat", -- 1333
	"return", -- 1334
	"then", -- 1335
	"true", -- 1336
	"until", -- 1337
	"while", -- 1338
	"as", -- 1339
	"class", -- 1340
	"continue", -- 1341
	"export", -- 1342
	"extends", -- 1343
	"from", -- 1344
	"global", -- 1345
	"import", -- 1346
	"macro", -- 1347
	"switch", -- 1348
	"try", -- 1349
	"unless", -- 1350
	"using", -- 1351
	"when", -- 1352
	"with" -- 1353
} -- 1318
local _anon_func_4 = function(f) -- 1389
	local _val_0 = Path:getExt(f) -- 1389
	return "ttf" == _val_0 or "otf" == _val_0 -- 1389
end -- 1389
local _anon_func_5 = function(suggestions) -- 1415
	local _tbl_0 = { } -- 1415
	for _index_0 = 1, #suggestions do -- 1415
		local item = suggestions[_index_0] -- 1415
		_tbl_0[item[1] .. item[2]] = item -- 1415
	end -- 1415
	return _tbl_0 -- 1415
end -- 1415
HttpServer:postSchedule("/complete", function(req) -- 1356
	do -- 1357
		local _type_0 = type(req) -- 1357
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1357
		if _tab_0 then -- 1357
			local lang -- 1357
			do -- 1357
				local _obj_0 = req.body -- 1357
				local _type_1 = type(_obj_0) -- 1357
				if "table" == _type_1 or "userdata" == _type_1 then -- 1357
					lang = _obj_0.lang -- 1357
				end -- 1357
			end -- 1357
			local file -- 1357
			do -- 1357
				local _obj_0 = req.body -- 1357
				local _type_1 = type(_obj_0) -- 1357
				if "table" == _type_1 or "userdata" == _type_1 then -- 1357
					file = _obj_0.file -- 1357
				end -- 1357
			end -- 1357
			local content -- 1357
			do -- 1357
				local _obj_0 = req.body -- 1357
				local _type_1 = type(_obj_0) -- 1357
				if "table" == _type_1 or "userdata" == _type_1 then -- 1357
					content = _obj_0.content -- 1357
				end -- 1357
			end -- 1357
			local line -- 1357
			do -- 1357
				local _obj_0 = req.body -- 1357
				local _type_1 = type(_obj_0) -- 1357
				if "table" == _type_1 or "userdata" == _type_1 then -- 1357
					line = _obj_0.line -- 1357
				end -- 1357
			end -- 1357
			local row -- 1357
			do -- 1357
				local _obj_0 = req.body -- 1357
				local _type_1 = type(_obj_0) -- 1357
				if "table" == _type_1 or "userdata" == _type_1 then -- 1357
					row = _obj_0.row -- 1357
				end -- 1357
			end -- 1357
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1357
				local searchPath = getSearchPath(file) -- 1358
				repeat -- 1359
					local item = line:match("require%s*%(%s*['\"]([%w%d-_%./ ]*)$") -- 1360
					if lang == "yue" then -- 1361
						if not item then -- 1362
							item = line:match("require%s*['\"]([%w%d-_%./ ]*)$") -- 1362
						end -- 1362
						if not item then -- 1363
							item = line:match("import%s*['\"]([%w%d-_%.]*)$") -- 1363
						end -- 1363
					end -- 1361
					local searchType = nil -- 1364
					if not item then -- 1365
						item = line:match("Sprite%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1366
						if lang == "yue" then -- 1367
							item = line:match("Sprite%s*['\"]([%w%d-_/ ]*)$") -- 1368
						end -- 1367
						if (item ~= nil) then -- 1369
							searchType = "Image" -- 1369
						end -- 1369
					end -- 1365
					if not item then -- 1370
						item = line:match("Label%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1371
						if lang == "yue" then -- 1372
							item = line:match("Label%s*['\"]([%w%d-_/ ]*)$") -- 1373
						end -- 1372
						if (item ~= nil) then -- 1374
							searchType = "Font" -- 1374
						end -- 1374
					end -- 1370
					if not item then -- 1375
						break -- 1375
					end -- 1375
					local searchPaths = Content.searchPaths -- 1376
					local _list_0 = getSearchFolders(file) -- 1377
					for _index_0 = 1, #_list_0 do -- 1377
						local folder = _list_0[_index_0] -- 1377
						searchPaths[#searchPaths + 1] = folder -- 1378
					end -- 1377
					if searchType then -- 1379
						searchPaths[#searchPaths + 1] = Content.assetPath -- 1379
					end -- 1379
					local tokens -- 1380
					do -- 1380
						local _accum_0 = { } -- 1380
						local _len_0 = 1 -- 1380
						for mod in item:gmatch("([%w%d-_ ]+)[%./]") do -- 1380
							_accum_0[_len_0] = mod -- 1380
							_len_0 = _len_0 + 1 -- 1380
						end -- 1380
						tokens = _accum_0 -- 1380
					end -- 1380
					local suggestions = { } -- 1381
					for _index_0 = 1, #searchPaths do -- 1382
						local path = searchPaths[_index_0] -- 1382
						local sPath = Path(path, table.unpack(tokens)) -- 1383
						if not Content:exist(sPath) then -- 1384
							goto _continue_0 -- 1384
						end -- 1384
						if searchType == "Font" then -- 1385
							local fontPath = Path(sPath, "Font") -- 1386
							if Content:exist(fontPath) then -- 1387
								local _list_1 = Content:getFiles(fontPath) -- 1388
								for _index_1 = 1, #_list_1 do -- 1388
									local f = _list_1[_index_1] -- 1388
									if _anon_func_4(f) then -- 1389
										if "." == f:sub(1, 1) then -- 1390
											goto _continue_1 -- 1390
										end -- 1390
										suggestions[#suggestions + 1] = { -- 1391
											Path:getName(f), -- 1391
											"font", -- 1391
											"field" -- 1391
										} -- 1391
									end -- 1389
									::_continue_1:: -- 1389
								end -- 1388
							end -- 1387
						end -- 1385
						local _list_1 = Content:getFiles(sPath) -- 1392
						for _index_1 = 1, #_list_1 do -- 1392
							local f = _list_1[_index_1] -- 1392
							if "Image" == searchType then -- 1393
								do -- 1394
									local _exp_0 = Path:getExt(f) -- 1394
									if "clip" == _exp_0 or "jpg" == _exp_0 or "png" == _exp_0 or "dds" == _exp_0 or "pvr" == _exp_0 or "ktx" == _exp_0 then -- 1394
										if "." == f:sub(1, 1) then -- 1395
											goto _continue_2 -- 1395
										end -- 1395
										suggestions[#suggestions + 1] = { -- 1396
											f, -- 1396
											"image", -- 1396
											"field" -- 1396
										} -- 1396
									end -- 1394
								end -- 1394
								goto _continue_2 -- 1397
							elseif "Font" == searchType then -- 1398
								do -- 1399
									local _exp_0 = Path:getExt(f) -- 1399
									if "ttf" == _exp_0 or "otf" == _exp_0 then -- 1399
										if "." == f:sub(1, 1) then -- 1400
											goto _continue_2 -- 1400
										end -- 1400
										suggestions[#suggestions + 1] = { -- 1401
											f, -- 1401
											"font", -- 1401
											"field" -- 1401
										} -- 1401
									end -- 1399
								end -- 1399
								goto _continue_2 -- 1402
							end -- 1393
							local _exp_0 = Path:getExt(f) -- 1403
							if "lua" == _exp_0 or "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 1403
								local name = Path:getName(f) -- 1404
								if "d" == Path:getExt(name) then -- 1405
									goto _continue_2 -- 1405
								end -- 1405
								if "." == name:sub(1, 1) then -- 1406
									goto _continue_2 -- 1406
								end -- 1406
								suggestions[#suggestions + 1] = { -- 1407
									name, -- 1407
									"module", -- 1407
									"field" -- 1407
								} -- 1407
							end -- 1403
							::_continue_2:: -- 1393
						end -- 1392
						local _list_2 = Content:getDirs(sPath) -- 1408
						for _index_1 = 1, #_list_2 do -- 1408
							local dir = _list_2[_index_1] -- 1408
							if "." == dir:sub(1, 1) then -- 1409
								goto _continue_3 -- 1409
							end -- 1409
							suggestions[#suggestions + 1] = { -- 1410
								dir, -- 1410
								"folder", -- 1410
								"variable" -- 1410
							} -- 1410
							::_continue_3:: -- 1409
						end -- 1408
						::_continue_0:: -- 1383
					end -- 1382
					if item == "" and not searchType then -- 1411
						local _list_1 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1412
						for _index_0 = 1, #_list_1 do -- 1412
							local _des_0 = _list_1[_index_0] -- 1412
							local name = _des_0[1] -- 1412
							suggestions[#suggestions + 1] = { -- 1413
								name, -- 1413
								"dora module", -- 1413
								"function" -- 1413
							} -- 1413
						end -- 1412
					end -- 1411
					if #suggestions > 0 then -- 1414
						do -- 1415
							local _accum_0 = { } -- 1415
							local _len_0 = 1 -- 1415
							for _, v in pairs(_anon_func_5(suggestions)) do -- 1415
								_accum_0[_len_0] = v -- 1415
								_len_0 = _len_0 + 1 -- 1415
							end -- 1415
							suggestions = _accum_0 -- 1415
						end -- 1415
						return { -- 1416
							success = true, -- 1416
							suggestions = suggestions -- 1416
						} -- 1416
					else -- 1418
						return { -- 1418
							success = false -- 1418
						} -- 1418
					end -- 1414
				until true -- 1359
				if "tl" == lang or "lua" == lang then -- 1420
					do -- 1421
						local isTIC80 = CheckTIC80Code(content) -- 1421
						if isTIC80 then -- 1421
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1422
						end -- 1421
					end -- 1421
					local suggestions = teal.completeAsync(content, line, row, searchPath) -- 1423
					if not line:match("[%.:]$") then -- 1424
						local checkSet -- 1425
						do -- 1425
							local _tbl_0 = { } -- 1425
							for _index_0 = 1, #suggestions do -- 1425
								local _des_0 = suggestions[_index_0] -- 1425
								local name = _des_0[1] -- 1425
								_tbl_0[name] = true -- 1425
							end -- 1425
							checkSet = _tbl_0 -- 1425
						end -- 1425
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1426
						for _index_0 = 1, #_list_0 do -- 1426
							local item = _list_0[_index_0] -- 1426
							if not checkSet[item[1]] then -- 1427
								suggestions[#suggestions + 1] = item -- 1427
							end -- 1427
						end -- 1426
						for _index_0 = 1, #luaKeywords do -- 1428
							local word = luaKeywords[_index_0] -- 1428
							suggestions[#suggestions + 1] = { -- 1429
								word, -- 1429
								"keyword", -- 1429
								"keyword" -- 1429
							} -- 1429
						end -- 1428
						if lang == "tl" then -- 1430
							for _index_0 = 1, #tealKeywords do -- 1431
								local word = tealKeywords[_index_0] -- 1431
								suggestions[#suggestions + 1] = { -- 1432
									word, -- 1432
									"keyword", -- 1432
									"keyword" -- 1432
								} -- 1432
							end -- 1431
						end -- 1430
					end -- 1424
					if #suggestions > 0 then -- 1433
						return { -- 1434
							success = true, -- 1434
							suggestions = suggestions -- 1434
						} -- 1434
					end -- 1433
				elseif "yue" == lang then -- 1435
					local suggestions = { } -- 1436
					local gotGlobals = false -- 1437
					do -- 1438
						local luaCodes, targetLine, targetRow = getCompiledYueLine(content, line, row, file, true) -- 1438
						if luaCodes then -- 1438
							gotGlobals = true -- 1439
							do -- 1440
								local chainOp = line:match("[^%w_]([%.\\])$") -- 1440
								if chainOp then -- 1440
									local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1441
									if not withVar then -- 1442
										return { -- 1442
											success = false -- 1442
										} -- 1442
									end -- 1442
									targetLine = tostring(withVar) .. tostring(chainOp == '\\' and ':' or '.') -- 1443
								elseif line:match("^([%.\\])$") then -- 1444
									return { -- 1445
										success = false -- 1445
									} -- 1445
								end -- 1440
							end -- 1440
							local _list_0 = teal.completeAsync(luaCodes, targetLine, targetRow, searchPath) -- 1446
							for _index_0 = 1, #_list_0 do -- 1446
								local item = _list_0[_index_0] -- 1446
								suggestions[#suggestions + 1] = item -- 1446
							end -- 1446
							if #suggestions == 0 then -- 1447
								local _list_1 = teal.completeAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1448
								for _index_0 = 1, #_list_1 do -- 1448
									local item = _list_1[_index_0] -- 1448
									suggestions[#suggestions + 1] = item -- 1448
								end -- 1448
							end -- 1447
						end -- 1438
					end -- 1438
					if not line:match("[%.:\\][%w_]+[%.\\]?$") and not line:match("[%.\\]$") then -- 1449
						local checkSet -- 1450
						do -- 1450
							local _tbl_0 = { } -- 1450
							for _index_0 = 1, #suggestions do -- 1450
								local _des_0 = suggestions[_index_0] -- 1450
								local name = _des_0[1] -- 1450
								_tbl_0[name] = true -- 1450
							end -- 1450
							checkSet = _tbl_0 -- 1450
						end -- 1450
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1451
						for _index_0 = 1, #_list_0 do -- 1451
							local item = _list_0[_index_0] -- 1451
							if not checkSet[item[1]] then -- 1452
								suggestions[#suggestions + 1] = item -- 1452
							end -- 1452
						end -- 1451
						if not gotGlobals then -- 1453
							local _list_1 = teal.completeAsync("", "x", 1, searchPath) -- 1454
							for _index_0 = 1, #_list_1 do -- 1454
								local item = _list_1[_index_0] -- 1454
								if not checkSet[item[1]] then -- 1455
									suggestions[#suggestions + 1] = item -- 1455
								end -- 1455
							end -- 1454
						end -- 1453
						for _index_0 = 1, #yueKeywords do -- 1456
							local word = yueKeywords[_index_0] -- 1456
							if not checkSet[word] then -- 1457
								suggestions[#suggestions + 1] = { -- 1458
									word, -- 1458
									"keyword", -- 1458
									"keyword" -- 1458
								} -- 1458
							end -- 1457
						end -- 1456
					end -- 1449
					if #suggestions > 0 then -- 1459
						return { -- 1460
							success = true, -- 1460
							suggestions = suggestions -- 1460
						} -- 1460
					end -- 1459
				elseif "xml" == lang then -- 1461
					local items = xml.complete(content) -- 1462
					if #items > 0 then -- 1463
						local suggestions -- 1464
						do -- 1464
							local _accum_0 = { } -- 1464
							local _len_0 = 1 -- 1464
							for _index_0 = 1, #items do -- 1464
								local _des_0 = items[_index_0] -- 1464
								local label, insertText = _des_0[1], _des_0[2] -- 1464
								_accum_0[_len_0] = { -- 1465
									label, -- 1465
									insertText, -- 1465
									"field" -- 1465
								} -- 1465
								_len_0 = _len_0 + 1 -- 1465
							end -- 1464
							suggestions = _accum_0 -- 1464
						end -- 1464
						return { -- 1466
							success = true, -- 1466
							suggestions = suggestions -- 1466
						} -- 1466
					end -- 1463
				end -- 1420
			end -- 1357
		end -- 1357
	end -- 1357
	return { -- 1356
		success = false -- 1356
	} -- 1356
end) -- 1356
local getUploadFilename -- 1468
getUploadFilename = function(req, multipartFilename) -- 1468
	local filename = req.params.name -- 1469
	if not (type(filename) == "string" and filename ~= "") then -- 1470
		filename = multipartFilename -- 1470
	end -- 1470
	if not (type(filename) == "string" and filename ~= "") then -- 1471
		return -- 1471
	end -- 1471
	if filename:sub(1, 1) == "/" or filename:sub(-1) == "/" or filename:find("//", 1, true) or filename:find("\\", 1, true) or filename:find(":", 1, true) or filename:find("\0", 1, true) then -- 1474
		return -- 1474
	end -- 1474
	local parts -- 1475
	do -- 1475
		local _accum_0 = { } -- 1475
		local _len_0 = 1 -- 1475
		for part in filename:gmatch("[^/]+") do -- 1475
			_accum_0[_len_0] = part -- 1475
			_len_0 = _len_0 + 1 -- 1475
		end -- 1475
		parts = _accum_0 -- 1475
	end -- 1475
	if #parts == 0 then -- 1476
		return -- 1476
	end -- 1476
	for _index_0 = 1, #parts do -- 1477
		local part = parts[_index_0] -- 1477
		if part == "." or part == ".." or part == "" then -- 1478
			return -- 1478
		end -- 1478
	end -- 1477
	return filename -- 1479
end -- 1468
HttpServer:upload("/upload", function(req, multipartFilename) -- 1483
	do -- 1484
		local _type_0 = type(req) -- 1484
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1484
		if _tab_0 then -- 1484
			local path -- 1484
			do -- 1484
				local _obj_0 = req.params -- 1484
				local _type_1 = type(_obj_0) -- 1484
				if "table" == _type_1 or "userdata" == _type_1 then -- 1484
					path = _obj_0.path -- 1484
				end -- 1484
			end -- 1484
			if path ~= nil then -- 1484
				local filename = getUploadFilename(req, multipartFilename) -- 1485
				if filename then -- 1485
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1486
					if not Content:exist(uploadPath) then -- 1487
						Content:mkdir(uploadPath) -- 1488
					end -- 1487
					local targetPath = Path(uploadPath, filename) -- 1489
					Content:mkdir(Path:getPath(targetPath)) -- 1490
					return targetPath -- 1491
				end -- 1485
			end -- 1484
		end -- 1484
	end -- 1484
	return nil -- 1483
end, function(req, file) -- 1492
	do -- 1493
		local _type_0 = type(req) -- 1493
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1493
		if _tab_0 then -- 1493
			local path -- 1493
			do -- 1493
				local _obj_0 = req.params -- 1493
				local _type_1 = type(_obj_0) -- 1493
				if "table" == _type_1 or "userdata" == _type_1 then -- 1493
					path = _obj_0.path -- 1493
				end -- 1493
			end -- 1493
			if path ~= nil then -- 1493
				path = Path(Content.writablePath, path) -- 1494
				if Content:exist(path) then -- 1495
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1496
					local targetPath = Path(path, Path:getRelative(file, uploadPath)) -- 1497
					Content:mkdir(Path:getPath(targetPath)) -- 1498
					if Content:move(file, targetPath) then -- 1499
						return true -- 1500
					end -- 1499
				end -- 1495
			end -- 1493
		end -- 1493
	end -- 1493
	return false -- 1492
end) -- 1481
HttpServer:post("/list", function(req) -- 1503
	do -- 1504
		local _type_0 = type(req) -- 1504
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1504
		if _tab_0 then -- 1504
			local path -- 1504
			do -- 1504
				local _obj_0 = req.body -- 1504
				local _type_1 = type(_obj_0) -- 1504
				if "table" == _type_1 or "userdata" == _type_1 then -- 1504
					path = _obj_0.path -- 1504
				end -- 1504
			end -- 1504
			if path ~= nil then -- 1504
				if Content:exist(path) then -- 1505
					local files = { } -- 1506
					local visitAssets -- 1507
					visitAssets = function(path, folder) -- 1507
						local dirs = Content:getDirs(path) -- 1508
						for _index_0 = 1, #dirs do -- 1509
							local dir = dirs[_index_0] -- 1509
							if dir:match("^%.") or dir == "node_modules" then -- 1510
								goto _continue_0 -- 1510
							end -- 1510
							local current -- 1511
							if folder == "" then -- 1511
								current = dir -- 1512
							else -- 1514
								current = Path(folder, dir) -- 1514
							end -- 1511
							files[#files + 1] = current -- 1515
							visitAssets(Path(path, dir), current) -- 1516
							::_continue_0:: -- 1510
						end -- 1509
						local fs = Content:getFiles(path) -- 1517
						for _index_0 = 1, #fs do -- 1518
							local f = fs[_index_0] -- 1518
							if (".DS_Store" == f) then -- 1519
								goto _continue_1 -- 1520
							end -- 1519
							if folder == "" then -- 1521
								files[#files + 1] = f -- 1522
							else -- 1524
								files[#files + 1] = Path(folder, f) -- 1524
							end -- 1521
							::_continue_1:: -- 1519
						end -- 1518
					end -- 1507
					visitAssets(path, "") -- 1525
					if #files == 0 then -- 1526
						files = nil -- 1526
					end -- 1526
					return { -- 1527
						success = true, -- 1527
						files = files -- 1527
					} -- 1527
				end -- 1505
			end -- 1504
		end -- 1504
	end -- 1504
	return { -- 1503
		success = false -- 1503
	} -- 1503
end) -- 1503
local updater = require("Tools.SelfUpdater.Service") -- 1530
HttpServer:post("/engine-update/state", function() -- 1531
	return require("Script.Dev.Entry").getUpdateState() -- 1531
end) -- 1531
HttpServer:post("/engine-update/check", function(req) -- 1532
	local source = req.body and req.body.source -- 1533
	if not (source == nil or ("AtomGit" == source or "GitHub" == source)) then -- 1534
		return { -- 1534
			success = false -- 1534
		} -- 1534
	end -- 1534
	return { -- 1535
		success = require("Script.Dev.Entry").checkForUpdates(true, source) -- 1535
	} -- 1535
end) -- 1532
HttpServer:post("/engine-update/download", function(req) -- 1536
	local target = req.body and req.body.platform -- 1537
	if target ~= nil then -- 1538
		if not (("windows-x64" == target or "windows-x64-opengl" == target or "windows-x64-msi" == target or "windows-x64-opengl-msi" == target)) then -- 1539
			return { -- 1539
				success = false -- 1539
			} -- 1539
		end -- 1539
	end -- 1538
	return { -- 1540
		success = updater.downloadUpdate(target) -- 1540
	} -- 1540
end) -- 1536
HttpServer:post("/engine-update/cancel", function() -- 1541
	return { -- 1541
		success = updater.cancelOperation() -- 1541
	} -- 1541
end) -- 1541
HttpServer:post("/engine-update/discard", function() -- 1542
	return { -- 1542
		success = updater.discardPrepared() -- 1542
	} -- 1542
end) -- 1542
HttpServer:post("/engine-update/ignore", function() -- 1543
	return { -- 1543
		success = updater.ignoreUpdate() -- 1543
	} -- 1543
end) -- 1543
HttpServer:post("/engine-update/install", function(req) -- 1544
	return { -- 1544
		success = updater.installUpdate(req.body and req.body.confirmed == true) -- 1544
	} -- 1544
end) -- 1544
HttpServer:post("/info", function(req) -- 1546
	local Entry = require("Script.Dev.Entry") -- 1547
	local config = Entry.getConfig() -- 1548
	do -- 1549
		local _type_0 = type(req) -- 1549
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1549
		if _tab_0 then -- 1549
			local webIDETourCompleted -- 1549
			do -- 1549
				local _obj_0 = req.body -- 1549
				local _type_1 = type(_obj_0) -- 1549
				if "table" == _type_1 or "userdata" == _type_1 then -- 1549
					webIDETourCompleted = _obj_0.webIDETourCompleted -- 1549
				end -- 1549
			end -- 1549
			if webIDETourCompleted ~= nil then -- 1549
				config.webIDETourCompleted = webIDETourCompleted == true -- 1550
			end -- 1549
		end -- 1549
	end -- 1549
	local webProfiler, drawerWidth, webIDETourCompleted = config.webProfiler, config.drawerWidth, config.webIDETourCompleted -- 1551
	local engineDev = Entry.getEngineDev() -- 1552
	Entry.connectWebIDE(req.body and req.body.embedded == true) -- 1553
	return { -- 1555
		platform = App.platform, -- 1555
		locale = App.locale, -- 1556
		version = App.version, -- 1557
		debugging = App.debugging, -- 1557
		localAccess = req.localAccess == true, -- 1557
		engineDev = engineDev, -- 1558
		webProfiler = webProfiler, -- 1559
		drawerWidth = drawerWidth, -- 1560
		webIDETourCompleted = webIDETourCompleted == true -- 1561
	} -- 1554
end) -- 1546
HttpServer:post("/workspace", function(req) -- 1563
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1564
		return { -- 1564
			success = false, -- 1564
			code = "UNSUPPORTED_PLATFORM" -- 1564
		} -- 1564
	end -- 1564
	local Entry = require("Script.Dev.Entry") -- 1565
	do -- 1566
		local _type_0 = type(req) -- 1566
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1566
		if _tab_0 then -- 1566
			local action -- 1566
			do -- 1566
				local _obj_0 = req.body -- 1566
				local _type_1 = type(_obj_0) -- 1566
				if "table" == _type_1 or "userdata" == _type_1 then -- 1566
					action = _obj_0.action -- 1566
				end -- 1566
			end -- 1566
			local requestId -- 1566
			do -- 1566
				local _obj_0 = req.body -- 1566
				local _type_1 = type(_obj_0) -- 1566
				if "table" == _type_1 or "userdata" == _type_1 then -- 1566
					requestId = _obj_0.requestId -- 1566
				end -- 1566
			end -- 1566
			if action ~= nil and requestId ~= nil then -- 1566
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1567
					return invalidArguments -- 1567
				end -- 1567
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1569
				thread(function() -- 1571
					sleep() -- 1572
					local finish -- 1573
					finish = function(result) -- 1573
						result.name = "WorkspaceResult" -- 1574
						result.requestId = requestId -- 1575
						return emit("AppWS", "Send", json.encode(result)) -- 1576
					end -- 1573
					if action == "choose" then -- 1577
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1578
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1579
						return finish({ -- 1580
							success = false, -- 1580
							code = "WEB_IDE_CONNECTED" -- 1580
						}) -- 1580
					else -- 1582
						Entry.setWorkspace(Content.appPath) -- 1582
						return finish({ -- 1583
							success = true -- 1583
						}) -- 1583
					end -- 1577
				end) -- 1571
				return { -- 1584
					success = true -- 1584
				} -- 1584
			end -- 1566
		end -- 1566
	end -- 1566
	return invalidArguments -- 1563
end) -- 1563
local ensureLLMConfigTable -- 1586
ensureLLMConfigTable = function() -- 1586
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1587
	if columns and #columns > 0 then -- 1588
		local expected = { -- 1590
			id = true, -- 1590
			name = true, -- 1591
			url = true, -- 1592
			model = true, -- 1593
			api_key = true, -- 1594
			context_window = true, -- 1595
			temperature = true, -- 1596
			max_tokens = true, -- 1597
			reasoning_effort = true, -- 1598
			custom_options = true, -- 1599
			supports_function_calling = true, -- 1600
			active = true, -- 1601
			created_at = true, -- 1602
			updated_at = true -- 1603
		} -- 1589
		local existing = { } -- 1605
		local valid = true -- 1606
		for _index_0 = 1, #columns do -- 1607
			local row = columns[_index_0] -- 1607
			local columnName = tostring(row[2]) -- 1608
			existing[columnName] = true -- 1609
			if not expected[columnName] then -- 1610
				valid = false -- 1611
				break -- 1612
			end -- 1610
		end -- 1607
		if valid then -- 1613
			if not existing.context_window then -- 1614
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1615
			end -- 1614
			if not existing.temperature then -- 1616
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1617
			end -- 1616
			if not existing.max_tokens then -- 1618
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1619
			end -- 1618
			if not existing.reasoning_effort then -- 1620
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1621
			end -- 1620
			if not existing.custom_options then -- 1622
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1623
			end -- 1622
		else -- 1625
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1625
		end -- 1613
	end -- 1588
	DB:exec([[		CREATE TABLE IF NOT EXISTS LLMConfig(
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			name TEXT NOT NULL,
			url TEXT NOT NULL,
			model TEXT NOT NULL,
			api_key TEXT NOT NULL,
			context_window INTEGER NOT NULL DEFAULT 64000,
			temperature REAL NOT NULL DEFAULT 0.1,
			max_tokens INTEGER NOT NULL DEFAULT 64000,
			reasoning_effort TEXT NOT NULL DEFAULT '',
			custom_options TEXT NOT NULL DEFAULT '',
			supports_function_calling INTEGER NOT NULL DEFAULT 1,
			active INTEGER NOT NULL DEFAULT 1,
			created_at INTEGER,
			updated_at INTEGER
		);
	]]) -- 1626
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1645
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1646
end -- 1586
local normalizeContextWindow -- 1648
normalizeContextWindow = function(value) -- 1648
	local contextWindow = tonumber(value) -- 1649
	if contextWindow == nil or contextWindow < 64000 then -- 1650
		return 64000 -- 1651
	end -- 1650
	return math.max(64000, math.floor(contextWindow)) -- 1652
end -- 1648
local normalizeTemperature -- 1654
normalizeTemperature = function(value) -- 1654
	local temperature = tonumber(value) -- 1655
	if temperature == nil then -- 1656
		return 0.1 -- 1657
	end -- 1656
	return math.max(0, math.min(2, temperature)) -- 1658
end -- 1654
local normalizeMaxTokens -- 1660
normalizeMaxTokens = function(value) -- 1660
	local maxTokens = tonumber(value) -- 1661
	if maxTokens == nil or maxTokens < 1 then -- 1662
		return 64000 -- 1663
	end -- 1662
	return math.max(1, math.floor(maxTokens)) -- 1664
end -- 1660
local normalizeReasoningEffort -- 1666
normalizeReasoningEffort = function(value) -- 1666
	if value == nil then -- 1667
		return "" -- 1668
	end -- 1667
	local effort = tostring(value) -- 1669
	return effort:match("^%s*(.-)%s*$") or "" -- 1670
end -- 1666
local normalizeCustomOptions -- 1672
normalizeCustomOptions = function(value) -- 1672
	if value == nil then -- 1673
		return "" -- 1674
	end -- 1673
	local options = tostring(value) -- 1675
	options = options:match("^%s*(.-)%s*$") or "" -- 1676
	return options -- 1677
end -- 1672
local validateCustomOptions -- 1679
validateCustomOptions = function(value) -- 1679
	local options = normalizeCustomOptions(value) -- 1680
	if options == "" then -- 1681
		return true -- 1681
	end -- 1681
	if not options:match("^%s*{") then -- 1682
		return false -- 1682
	end -- 1682
	local decoded = json.decode(options) -- 1683
	return type(decoded) == "table" -- 1684
end -- 1679
HttpServer:post("/llm/list", function() -- 1686
	ensureLLMConfigTable() -- 1687
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1688
	local items -- 1692
	if rows and #rows > 0 then -- 1692
		local _accum_0 = { } -- 1693
		local _len_0 = 1 -- 1693
		for _index_0 = 1, #rows do -- 1693
			local _des_0 = rows[_index_0] -- 1693
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1693
			_accum_0[_len_0] = { -- 1694
				id = id, -- 1694
				name = name, -- 1694
				url = url, -- 1694
				model = model, -- 1694
				key = key, -- 1694
				contextWindow = normalizeContextWindow(contextWindow), -- 1694
				temperature = normalizeTemperature(temperature), -- 1694
				maxTokens = normalizeMaxTokens(maxTokens), -- 1694
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1694
				customOptions = normalizeCustomOptions(customOptions) -- 1694
			} -- 1694
			_len_0 = _len_0 + 1 -- 1694
		end -- 1693
		items = _accum_0 -- 1692
	end -- 1692
	return { -- 1695
		success = true, -- 1695
		items = items -- 1695
	} -- 1695
end) -- 1686
HttpServer:post("/llm/create", function(req) -- 1697
	ensureLLMConfigTable() -- 1698
	do -- 1699
		local _type_0 = type(req) -- 1699
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1699
		if _tab_0 then -- 1699
			local body = req.body -- 1699
			if body ~= nil then -- 1699
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1700
				local now = os.time() -- 1701
				if name == nil or url == nil or model == nil or key == nil then -- 1702
					return invalidArguments -- 1703
				end -- 1702
				local names = require("Agent.Config.LLMConfigNames") -- 1704
				name = names.normalizeLLMConfigName(name) -- 1705
				if not name then -- 1706
					return { -- 1706
						success = false, -- 1706
						code = "INVALID_LLM_CONFIG_NAME", -- 1706
						message = "LLM configuration name must be a non-empty string" -- 1706
					} -- 1706
				end -- 1706
				local nameCheck = names.checkLLMConfigName(name) -- 1707
				if not nameCheck.success then -- 1708
					return nameCheck -- 1708
				end -- 1708
				contextWindow = normalizeContextWindow(contextWindow) -- 1709
				temperature = normalizeTemperature(temperature) -- 1710
				maxTokens = normalizeMaxTokens(maxTokens) -- 1711
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1712
				customOptions = normalizeCustomOptions(customOptions) -- 1713
				if not validateCustomOptions(customOptions) then -- 1714
					return { -- 1714
						success = false, -- 1714
						message = "customOptions must be a JSON object" -- 1714
					} -- 1714
				end -- 1714
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1721
					tostring(name), -- 1721
					tostring(url), -- 1722
					tostring(model), -- 1723
					tostring(key), -- 1724
					contextWindow, -- 1725
					temperature, -- 1726
					maxTokens, -- 1727
					reasoningEffort, -- 1728
					customOptions, -- 1729
					1, -- 1730
					now, -- 1731
					now -- 1732
				}) -- 1715
				if affected < 0 then -- 1734
					nameCheck = names.checkLLMConfigName(name) -- 1735
					if not nameCheck.success then -- 1736
						return nameCheck -- 1736
					end -- 1736
				end -- 1734
				return { -- 1737
					success = affected > 0 -- 1737
				} -- 1737
			end -- 1699
		end -- 1699
	end -- 1699
	return invalidArguments -- 1697
end) -- 1697
HttpServer:post("/llm/update", function(req) -- 1739
	ensureLLMConfigTable() -- 1740
	do -- 1741
		local _type_0 = type(req) -- 1741
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1741
		if _tab_0 then -- 1741
			local body = req.body -- 1741
			if body ~= nil then -- 1741
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1742
				local now = os.time() -- 1743
				id = tonumber(id) -- 1744
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1745
					return invalidArguments -- 1745
				end -- 1745
				local names = require("Agent.Config.LLMConfigNames") -- 1746
				name = names.normalizeLLMConfigName(name) -- 1747
				if not name then -- 1748
					return { -- 1748
						success = false, -- 1748
						code = "INVALID_LLM_CONFIG_NAME", -- 1748
						message = "LLM configuration name must be a non-empty string" -- 1748
					} -- 1748
				end -- 1748
				local nameCheck = names.checkLLMConfigName(name, id) -- 1749
				if not nameCheck.success then -- 1750
					return nameCheck -- 1750
				end -- 1750
				contextWindow = normalizeContextWindow(contextWindow) -- 1751
				temperature = normalizeTemperature(temperature) -- 1752
				maxTokens = normalizeMaxTokens(maxTokens) -- 1753
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1754
				customOptions = normalizeCustomOptions(customOptions) -- 1755
				if not validateCustomOptions(customOptions) then -- 1756
					return { -- 1756
						success = false, -- 1756
						message = "customOptions must be a JSON object" -- 1756
					} -- 1756
				end -- 1756
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1761
					tostring(name), -- 1761
					tostring(url), -- 1762
					tostring(model), -- 1763
					tostring(key), -- 1764
					contextWindow, -- 1765
					temperature, -- 1766
					maxTokens, -- 1767
					reasoningEffort, -- 1768
					customOptions, -- 1769
					now, -- 1770
					id -- 1771
				}) -- 1757
				if affected < 0 then -- 1773
					nameCheck = names.checkLLMConfigName(name, id) -- 1774
					if not nameCheck.success then -- 1775
						return nameCheck -- 1775
					end -- 1775
				end -- 1773
				return { -- 1776
					success = affected > 0 -- 1776
				} -- 1776
			end -- 1741
		end -- 1741
	end -- 1741
	return invalidArguments -- 1739
end) -- 1739
HttpServer:post("/llm/delete", function(req) -- 1778
	ensureLLMConfigTable() -- 1779
	do -- 1780
		local _type_0 = type(req) -- 1780
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1780
		if _tab_0 then -- 1780
			local id -- 1780
			do -- 1780
				local _obj_0 = req.body -- 1780
				local _type_1 = type(_obj_0) -- 1780
				if "table" == _type_1 or "userdata" == _type_1 then -- 1780
					id = _obj_0.id -- 1780
				end -- 1780
			end -- 1780
			if id ~= nil then -- 1780
				id = tonumber(id) -- 1781
				if id == nil then -- 1782
					return invalidArguments -- 1782
				end -- 1782
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1783
					id -- 1783
				}) -- 1783
				return { -- 1784
					success = affected >= 0 -- 1784
				} -- 1784
			end -- 1780
		end -- 1780
	end -- 1780
	return invalidArguments -- 1778
end) -- 1778
HttpServer:post("/local-agent/list", function() -- 1786
	return { -- 1787
		success = true, -- 1787
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1787
		items = AgentLocalAgent.listConfigs() -- 1787
	} -- 1787
end) -- 1786
HttpServer:post("/local-agent/save", function(req) -- 1789
	do -- 1790
		local _type_0 = type(req) -- 1790
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1790
		if _tab_0 then -- 1790
			local body = req.body -- 1790
			if body ~= nil then -- 1790
				return AgentLocalAgent.saveConfig(body) -- 1791
			end -- 1790
		end -- 1790
	end -- 1790
	return invalidArguments -- 1789
end) -- 1789
HttpServer:post("/local-agent/delete", function(req) -- 1793
	do -- 1794
		local _type_0 = type(req) -- 1794
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1794
		if _tab_0 then -- 1794
			local id -- 1794
			do -- 1794
				local _obj_0 = req.body -- 1794
				local _type_1 = type(_obj_0) -- 1794
				if "table" == _type_1 or "userdata" == _type_1 then -- 1794
					id = _obj_0.id -- 1794
				end -- 1794
			end -- 1794
			if id ~= nil then -- 1794
				return AgentLocalAgent.deleteConfig(id) -- 1795
			end -- 1794
		end -- 1794
	end -- 1794
	return invalidArguments -- 1793
end) -- 1793
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1797
	do -- 1798
		local _type_0 = type(req) -- 1798
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1798
		if _tab_0 then -- 1798
			local id -- 1798
			do -- 1798
				local _obj_0 = req.body -- 1798
				local _type_1 = type(_obj_0) -- 1798
				if "table" == _type_1 or "userdata" == _type_1 then -- 1798
					id = _obj_0.id -- 1798
				end -- 1798
			end -- 1798
			if id ~= nil then -- 1798
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1799
			end -- 1798
		end -- 1798
	end -- 1798
	return invalidArguments -- 1797
end) -- 1797
HttpServer:post("/stat", function(req) -- 1801
	do -- 1802
		local _type_0 = type(req) -- 1802
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1802
		if _tab_0 then -- 1802
			local path -- 1802
			do -- 1802
				local _obj_0 = req.body -- 1802
				local _type_1 = type(_obj_0) -- 1802
				if "table" == _type_1 or "userdata" == _type_1 then -- 1802
					path = _obj_0.path -- 1802
				end -- 1802
			end -- 1802
			if path ~= nil then -- 1802
				if not Content:exist(path) then -- 1803
					return { -- 1804
						success = false, -- 1804
						message = "target not existed" -- 1804
					} -- 1804
				end -- 1803
				if Content:isdir(path) then -- 1805
					return { -- 1806
						success = false, -- 1806
						message = "failed to stat a directory" -- 1806
					} -- 1806
				end -- 1805
				local size, isBinary = Content:getAttr(path) -- 1807
				if size then -- 1807
					return { -- 1808
						success = true, -- 1808
						size = size, -- 1808
						isBinary = isBinary -- 1808
					} -- 1808
				end -- 1807
			end -- 1802
		end -- 1802
	end -- 1802
	return { -- 1801
		success = false, -- 1801
		message = "failed to stat" -- 1801
	} -- 1801
end) -- 1801
HttpServer:post("/new", function(req) -- 1810
	do -- 1811
		local _type_0 = type(req) -- 1811
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1811
		if _tab_0 then -- 1811
			local path -- 1811
			do -- 1811
				local _obj_0 = req.body -- 1811
				local _type_1 = type(_obj_0) -- 1811
				if "table" == _type_1 or "userdata" == _type_1 then -- 1811
					path = _obj_0.path -- 1811
				end -- 1811
			end -- 1811
			local content -- 1811
			do -- 1811
				local _obj_0 = req.body -- 1811
				local _type_1 = type(_obj_0) -- 1811
				if "table" == _type_1 or "userdata" == _type_1 then -- 1811
					content = _obj_0.content -- 1811
				end -- 1811
			end -- 1811
			local folder -- 1811
			do -- 1811
				local _obj_0 = req.body -- 1811
				local _type_1 = type(_obj_0) -- 1811
				if "table" == _type_1 or "userdata" == _type_1 then -- 1811
					folder = _obj_0.folder -- 1811
				end -- 1811
			end -- 1811
			if path ~= nil and content ~= nil and folder ~= nil then -- 1811
				if Content:exist(path) then -- 1812
					return { -- 1813
						success = false, -- 1813
						message = "TargetExisted" -- 1813
					} -- 1813
				end -- 1812
				local parent = Path:getPath(path) -- 1814
				local files = Content:getFiles(parent) -- 1815
				if folder then -- 1816
					local name = Path:getFilename(path):lower() -- 1817
					for _index_0 = 1, #files do -- 1818
						local file = files[_index_0] -- 1818
						if name == Path:getFilename(file):lower() then -- 1819
							return { -- 1820
								success = false, -- 1820
								message = "TargetExisted" -- 1820
							} -- 1820
						end -- 1819
					end -- 1818
					if Content:mkdir(path) then -- 1821
						return { -- 1822
							success = true -- 1822
						} -- 1822
					end -- 1821
				else -- 1824
					local name = Path:getName(path):lower() -- 1824
					local targetExt = Path:getExt(path) -- 1825
					for _index_0 = 1, #files do -- 1826
						local file = files[_index_0] -- 1826
						if name == Path:getName(file):lower() then -- 1827
							local ext = Path:getExt(file) -- 1828
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1829
								goto _continue_0 -- 1830
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1831
								goto _continue_0 -- 1832
							end -- 1829
							return { -- 1833
								success = false, -- 1833
								message = "SourceExisted" -- 1833
							} -- 1833
						end -- 1827
						::_continue_0:: -- 1827
					end -- 1826
					if Content:save(path, content) then -- 1834
						return { -- 1835
							success = true -- 1835
						} -- 1835
					end -- 1834
				end -- 1816
			end -- 1811
		end -- 1811
	end -- 1811
	return { -- 1810
		success = false, -- 1810
		message = "Failed" -- 1810
	} -- 1810
end) -- 1810
local deleteAsset -- 1837
deleteAsset = function(path) -- 1837
	if not Content:exist(path) then -- 1838
		return false -- 1838
	end -- 1838
	local projectRoot -- 1839
	if Content:isdir(path) and isProjectRootDir(path) then -- 1839
		projectRoot = path -- 1839
	else -- 1839
		projectRoot = nil -- 1839
	end -- 1839
	local parent = Path:getPath(path) -- 1840
	local files = Content:getFiles(parent) -- 1841
	local name = Path:getName(path):lower() -- 1842
	local ext = Path:getExt(path) -- 1843
	for _index_0 = 1, #files do -- 1844
		local file = files[_index_0] -- 1844
		if name == Path:getName(file):lower() then -- 1845
			local _exp_0 = Path:getExt(file) -- 1846
			if "tl" == _exp_0 then -- 1846
				if ("vs" == ext) then -- 1846
					Content:remove(Path(parent, file)) -- 1847
				end -- 1846
			elseif "lua" == _exp_0 then -- 1848
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1848
					Content:remove(Path(parent, file)) -- 1849
				end -- 1848
			end -- 1846
		end -- 1845
	end -- 1844
	if Content:remove(path) then -- 1850
		if projectRoot then -- 1851
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1852
		end -- 1851
		return true -- 1853
	end -- 1850
	return false -- 1854
end -- 1837
local moveAsset -- 1856
moveAsset = function(old, new) -- 1856
	if not (Content:exist(old) and not Content:exist(new)) then -- 1857
		return false -- 1857
	end -- 1857
	local renamedDir = Content:isdir(old) -- 1858
	local parent = Path:getPath(new) -- 1859
	local files = Content:getFiles(parent) -- 1860
	if renamedDir then -- 1861
		local name = Path:getFilename(new):lower() -- 1862
		for _index_0 = 1, #files do -- 1863
			local file = files[_index_0] -- 1863
			if name == Path:getFilename(file):lower() then -- 1864
				return false -- 1865
			end -- 1864
		end -- 1863
	else -- 1867
		local name = Path:getName(new):lower() -- 1867
		local ext = Path:getExt(new) -- 1868
		for _index_0 = 1, #files do -- 1869
			local file = files[_index_0] -- 1869
			if name == Path:getName(file):lower() then -- 1870
				local fileExt = Path:getExt(file) -- 1871
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1872
					goto _continue_0 -- 1873
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1874
					goto _continue_0 -- 1875
				end -- 1872
				return false -- 1876
			end -- 1870
			::_continue_0:: -- 1870
		end -- 1869
	end -- 1861
	if not Content:move(old, new) then -- 1877
		return false -- 1877
	end -- 1877
	if renamedDir then -- 1878
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1879
	end -- 1878
	local newParent = Path:getPath(new) -- 1880
	parent = Path:getPath(old) -- 1881
	files = Content:getFiles(parent) -- 1882
	local newName = Path:getName(new) -- 1883
	local oldName = Path:getName(old) -- 1884
	local name = oldName:lower() -- 1885
	local ext = Path:getExt(old) -- 1886
	for _index_0 = 1, #files do -- 1887
		local file = files[_index_0] -- 1887
		if name == Path:getName(file):lower() then -- 1888
			local _exp_0 = Path:getExt(file) -- 1889
			if "tl" == _exp_0 then -- 1889
				if ("vs" == ext) then -- 1889
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1890
				end -- 1889
			elseif "lua" == _exp_0 then -- 1891
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1891
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1892
				end -- 1891
			end -- 1889
		end -- 1888
	end -- 1887
	return true -- 1893
end -- 1856
HttpServer:post("/delete", function(req) -- 1895
	do -- 1896
		local _type_0 = type(req) -- 1896
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1896
		if _tab_0 then -- 1896
			local path -- 1896
			do -- 1896
				local _obj_0 = req.body -- 1896
				local _type_1 = type(_obj_0) -- 1896
				if "table" == _type_1 or "userdata" == _type_1 then -- 1896
					path = _obj_0.path -- 1896
				end -- 1896
			end -- 1896
			if path ~= nil then -- 1896
				if isIDEWebViewProfilePath(path, true) then -- 1897
					return { -- 1897
						success = false, -- 1897
						message = "Cannot delete the IDE WebView2 data directory" -- 1897
					} -- 1897
				end -- 1897
				if deleteAsset(path) then -- 1898
					return { -- 1898
						success = true -- 1898
					} -- 1898
				end -- 1898
			end -- 1896
		end -- 1896
	end -- 1896
	return { -- 1895
		success = false -- 1895
	} -- 1895
end) -- 1895
HttpServer:post("/rename", function(req) -- 1900
	do -- 1901
		local _type_0 = type(req) -- 1901
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1901
		if _tab_0 then -- 1901
			local old -- 1901
			do -- 1901
				local _obj_0 = req.body -- 1901
				local _type_1 = type(_obj_0) -- 1901
				if "table" == _type_1 or "userdata" == _type_1 then -- 1901
					old = _obj_0.old -- 1901
				end -- 1901
			end -- 1901
			local new -- 1901
			do -- 1901
				local _obj_0 = req.body -- 1901
				local _type_1 = type(_obj_0) -- 1901
				if "table" == _type_1 or "userdata" == _type_1 then -- 1901
					new = _obj_0.new -- 1901
				end -- 1901
			end -- 1901
			if old ~= nil and new ~= nil then -- 1901
				if moveAsset(old, new) then -- 1902
					return { -- 1902
						success = true -- 1902
					} -- 1902
				end -- 1902
			end -- 1901
		end -- 1901
	end -- 1901
	return { -- 1900
		success = false -- 1900
	} -- 1900
end) -- 1900
local normalizeAssetPaths -- 1904
normalizeAssetPaths = function(paths) -- 1904
	if not (type(paths) == "table") then -- 1905
		return nil -- 1905
	end -- 1905
	local unique = { } -- 1906
	local candidates = { } -- 1907
	for _index_0 = 1, #paths do -- 1908
		local path = paths[_index_0] -- 1908
		if not (type(path) == "string") then -- 1909
			return nil -- 1909
		end -- 1909
		local relative = relativeToRoot(path, Content.writablePath) -- 1910
		if relative == nil or relative == "" or not Content:exist(path) then -- 1911
			return nil -- 1911
		end -- 1911
		if not unique[path] then -- 1912
			unique[path] = true -- 1913
			candidates[#candidates + 1] = path -- 1914
		end -- 1912
	end -- 1908
	table.sort(candidates, function(a, b) -- 1915
		return #a < #b -- 1915
	end) -- 1915
	local result = { } -- 1916
	for _index_0 = 1, #candidates do -- 1917
		local path = candidates[_index_0] -- 1917
		local contained = false -- 1918
		for _index_1 = 1, #result do -- 1919
			local parent = result[_index_1] -- 1919
			if relativeToRoot(path, parent) ~= nil then -- 1920
				contained = true -- 1921
				break -- 1922
			end -- 1920
		end -- 1919
		if not contained then -- 1923
			result[#result + 1] = path -- 1923
		end -- 1923
	end -- 1917
	return result -- 1924
end -- 1904
HttpServer:postSchedule("/assets/batch", function(req) -- 1926
	do -- 1927
		local _type_0 = type(req) -- 1927
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1927
		if _tab_0 then -- 1927
			local operation -- 1927
			do -- 1927
				local _obj_0 = req.body -- 1927
				local _type_1 = type(_obj_0) -- 1927
				if "table" == _type_1 or "userdata" == _type_1 then -- 1927
					operation = _obj_0.operation -- 1927
				end -- 1927
			end -- 1927
			local sources -- 1927
			do -- 1927
				local _obj_0 = req.body -- 1927
				local _type_1 = type(_obj_0) -- 1927
				if "table" == _type_1 or "userdata" == _type_1 then -- 1927
					sources = _obj_0.sources -- 1927
				end -- 1927
			end -- 1927
			if operation ~= nil and sources ~= nil then -- 1927
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1928
					return { -- 1928
						success = false, -- 1928
						message = "invalid operation" -- 1928
					} -- 1928
				end -- 1928
				sources = normalizeAssetPaths(sources) -- 1929
				if not (sources and #sources > 0) then -- 1930
					return { -- 1930
						success = false, -- 1930
						message = "invalid sources" -- 1930
					} -- 1930
				end -- 1930
				if operation == "delete" then -- 1931
					for _index_0 = 1, #sources do -- 1932
						local source = sources[_index_0] -- 1932
						if isIDEWebViewProfilePath(source, true) then -- 1933
							return { -- 1933
								success = false, -- 1933
								message = "Cannot delete the IDE WebView2 data directory" -- 1933
							} -- 1933
						end -- 1933
					end -- 1932
				end -- 1931
				local target = req.body.target -- 1934
				local destinations = { } -- 1935
				if operation ~= "delete" then -- 1936
					if not (type(target) == "string") then -- 1937
						return { -- 1937
							success = false, -- 1937
							message = "invalid target" -- 1937
						} -- 1937
					end -- 1937
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1938
					if targetRelative == nil then -- 1939
						return { -- 1939
							success = false, -- 1939
							message = "invalid target" -- 1939
						} -- 1939
					end -- 1939
					if not (Content:exist(target) and Content:isdir(target)) then -- 1940
						return { -- 1940
							success = false, -- 1940
							message = "invalid target" -- 1940
						} -- 1940
					end -- 1940
					for _index_0 = 1, #sources do -- 1941
						local source = sources[_index_0] -- 1941
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1942
							return { -- 1943
								success = false, -- 1943
								message = "target inside source" -- 1943
							} -- 1943
						end -- 1942
						local destination = Path(target, Path:getFilename(source)) -- 1944
						if Content:exist(destination) then -- 1945
							return { -- 1945
								success = false, -- 1945
								message = "target existed" -- 1945
							} -- 1945
						end -- 1945
						if destinations[destination] then -- 1946
							return { -- 1946
								success = false, -- 1946
								message = "duplicate target" -- 1946
							} -- 1946
						end -- 1946
						destinations[destination] = true -- 1947
					end -- 1941
				end -- 1936
				local changes = { } -- 1948
				local affectedSet = { } -- 1949
				local affectedDirectories = { } -- 1950
				local addAffected -- 1951
				addAffected = function(dir) -- 1951
					if affectedSet[dir] then -- 1952
						return -- 1952
					end -- 1952
					affectedSet[dir] = true -- 1953
					affectedDirectories[#affectedDirectories + 1] = dir -- 1954
				end -- 1951
				if operation ~= "delete" then -- 1955
					addAffected(target) -- 1955
				end -- 1955
				for _index_0 = 1, #sources do -- 1956
					local source = sources[_index_0] -- 1956
					addAffected(Path:getPath(source)) -- 1957
					if operation == "delete" then -- 1958
						if not deleteAsset(source) then -- 1959
							return { -- 1959
								success = false, -- 1959
								message = "delete failed", -- 1959
								changes = changes, -- 1959
								affectedDirectories = affectedDirectories -- 1959
							} -- 1959
						end -- 1959
						changes[#changes + 1] = { -- 1960
							old = source -- 1960
						} -- 1960
					else -- 1962
						local destination = Path(target, Path:getFilename(source)) -- 1962
						local ok -- 1963
						if operation == "copy" then -- 1963
							ok = Content:copyAsync(source, destination) -- 1964
						else -- 1966
							ok = moveAsset(source, destination) -- 1966
						end -- 1963
						if not ok then -- 1967
							return { -- 1967
								success = false, -- 1967
								message = operation .. " failed", -- 1967
								changes = changes, -- 1967
								affectedDirectories = affectedDirectories -- 1967
							} -- 1967
						end -- 1967
						changes[#changes + 1] = { -- 1968
							old = source, -- 1968
							new = destination -- 1968
						} -- 1968
					end -- 1958
				end -- 1956
				return { -- 1969
					success = true, -- 1969
					changes = changes, -- 1969
					affectedDirectories = affectedDirectories -- 1969
				} -- 1969
			end -- 1927
		end -- 1927
	end -- 1927
	return { -- 1926
		success = false, -- 1926
		message = "invalid request" -- 1926
	} -- 1926
end) -- 1926
local projectFallbackPaths -- 1971
projectFallbackPaths = function(projectRoot, projFile) -- 1971
	local paths, seen = { }, { } -- 1972
	local add -- 1973
	add = function(dir) -- 1973
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1974
			seen[dir] = true -- 1975
			paths[#paths + 1] = dir -- 1976
		end -- 1974
	end -- 1973
	local addRoot -- 1977
	addRoot = function(root) -- 1977
		local roots = GetProjectSearchPaths(root) -- 1978
		for index = #roots, 1, -1 do -- 1979
			add(roots[index]) -- 1980
		end -- 1979
	end -- 1977
	addRoot(projectRoot) -- 1981
	if projFile and projFile ~= "" then -- 1982
		local projDir = getProjectDirFromFile(projFile) -- 1983
		if projDir then -- 1983
			addRoot(projDir) -- 1984
		else -- 1986
			add(Path:getPath(projFile)) -- 1986
		end -- 1983
	end -- 1982
	return paths -- 1987
end -- 1971
local withProjectSearchPaths -- 1989
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1989
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1990
	if not (#fallbackPaths > 0) then -- 1991
		return fn() -- 1991
	end -- 1991
	local searchPaths = Content.searchPaths -- 1992
	for _index_0 = 1, #fallbackPaths do -- 1993
		local dir = fallbackPaths[_index_0] -- 1993
		Content:addSearchPath(dir) -- 1993
	end -- 1993
	local _ <close> = setmetatable({ }, { -- 1994
		__close = function() -- 1994
			Content.searchPaths = searchPaths -- 1994
		end -- 1994
	}) -- 1994
	return fn() -- 1995
end -- 1989
HttpServer:post("/exist", function(req) -- 1996
	do -- 1997
		local _type_0 = type(req) -- 1997
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1997
		if _tab_0 then -- 1997
			local file -- 1997
			do -- 1997
				local _obj_0 = req.body -- 1997
				local _type_1 = type(_obj_0) -- 1997
				if "table" == _type_1 or "userdata" == _type_1 then -- 1997
					file = _obj_0.file -- 1997
				end -- 1997
			end -- 1997
			if file ~= nil then -- 1997
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1998
					return { -- 1999
						success = Content:exist(file) -- 1999
					} -- 1999
				end) -- 1998
			end -- 1997
		end -- 1997
	end -- 1997
	return { -- 1996
		success = false -- 1996
	} -- 1996
end) -- 1996
HttpServer:postSchedule("/read", function(req) -- 2000
	do -- 2001
		local _type_0 = type(req) -- 2001
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2001
		if _tab_0 then -- 2001
			local path -- 2001
			do -- 2001
				local _obj_0 = req.body -- 2001
				local _type_1 = type(_obj_0) -- 2001
				if "table" == _type_1 or "userdata" == _type_1 then -- 2001
					path = _obj_0.path -- 2001
				end -- 2001
			end -- 2001
			if path ~= nil then -- 2001
				local readFile -- 2002
				readFile = function() -- 2002
					if Content:exist(path) and not Content:isdir(path) then -- 2003
						local content = Content:loadAsync(path) -- 2004
						if content then -- 2004
							return { -- 2005
								content = content, -- 2005
								success = true, -- 2005
								fullPath = Content:getFullPath(path) -- 2005
							} -- 2005
						end -- 2004
					end -- 2003
					return nil -- 2002
				end -- 2002
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 2006
				if result then -- 2006
					return result -- 2006
				end -- 2006
			end -- 2001
		end -- 2001
	end -- 2001
	return { -- 2000
		success = false -- 2000
	} -- 2000
end) -- 2000
local agentDocLanguage -- 2008
agentDocLanguage = function(language) -- 2008
	if language == "zh-Hans" then -- 2009
		return "zh" -- 2009
	else -- 2009
		return "en" -- 2009
	end -- 2009
end -- 2008
HttpServer:postSchedule("/doc/search", function(req) -- 2011
	local body = req.body or { } -- 2012
	local language = body.docLanguage -- 2013
	if not (("en" == language or "zh-Hans" == language)) then -- 2014
		return { -- 2014
			success = false, -- 2014
			message = "unsupported doc language" -- 2014
		} -- 2014
	end -- 2014
	local docType = body.docType -- 2015
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 2016
		return { -- 2016
			success = false, -- 2016
			message = "unsupported doc type" -- 2016
		} -- 2016
	end -- 2016
	local codeLanguage = body.programmingLanguage -- 2017
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2018
		return { -- 2018
			success = false, -- 2018
			message = "unsupported programming language" -- 2018
		} -- 2018
	end -- 2018
	if not body.pattern then -- 2019
		return { -- 2019
			success = false, -- 2019
			message = "missing pattern" -- 2019
		} -- 2019
	end -- 2019
	local result = nil -- 2020
	AgentTools.searchDoraDocHttp({ -- 2022
		pattern = body.pattern, -- 2022
		docLanguage = agentDocLanguage(language), -- 2023
		docType = docType, -- 2024
		programmingLanguage = codeLanguage, -- 2025
		limit = body.limit, -- 2026
		useRegex = body.useRegex, -- 2027
		caseSensitive = body.caseSensitive, -- 2028
		includeContent = body.includeContent, -- 2029
		contentWindow = body.contentWindow -- 2030
	}, function(res) -- 2031
		result = res -- 2032
	end) -- 2021
	wait(function() -- 2033
		return result ~= nil -- 2033
	end) -- 2033
	if result and result.success then -- 2034
		result.docLanguage = language -- 2035
	end -- 2034
	if result then -- 2036
		return result -- 2037
	else -- 2039
		return { -- 2039
			success = false, -- 2039
			message = "doc search failed" -- 2039
		} -- 2039
	end -- 2036
	return { -- 2011
		success = false, -- 2011
		message = "invalid call" -- 2011
	} -- 2011
end) -- 2011
HttpServer:postSchedule("/doc/read", function(req) -- 2041
	local body = req.body or { } -- 2042
	local language = body.docLanguage -- 2043
	if not (("en" == language or "zh-Hans" == language)) then -- 2044
		return { -- 2044
			success = false, -- 2044
			message = "unsupported doc language" -- 2044
		} -- 2044
	end -- 2044
	if not body.file then -- 2045
		return { -- 2045
			success = false, -- 2045
			message = "missing file" -- 2045
		} -- 2045
	end -- 2045
	local result = AgentTools.readDoraDoc({ -- 2047
		docLanguage = agentDocLanguage(language), -- 2047
		file = body.file, -- 2048
		startLine = body.startLine, -- 2049
		endLine = body.endLine -- 2050
	}) -- 2046
	if result and result.success then -- 2051
		result.docLanguage = language -- 2052
	end -- 2051
	return result -- 2053
end) -- 2041
local readSyncFile -- 2055
readSyncFile = function(req) -- 2055
	do -- 2056
		local _type_0 = type(req) -- 2056
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2056
		if _tab_0 then -- 2056
			local params = req.params -- 2056
			if params ~= nil then -- 2056
				local path = params.path -- 2057
				if not (type(path) == "string" and path ~= "") then -- 2058
					return { -- 2058
						success = false, -- 2058
						message = "invalid path" -- 2058
					} -- 2058
				end -- 2058
				local exts -- 2059
				if params.exts then -- 2059
					local _accum_0 = { } -- 2060
					local _len_0 = 1 -- 2060
					for ext in params.exts:gmatch("[^|]*") do -- 2060
						_accum_0[_len_0] = ext -- 2060
						_len_0 = _len_0 + 1 -- 2060
					end -- 2060
					exts = _accum_0 -- 2060
				else -- 2061
					exts = { -- 2061
						"" -- 2061
					} -- 2061
				end -- 2059
				local readFileAt -- 2062
				readFileAt = function(targetPath) -- 2062
					if Content:exist(targetPath) then -- 2063
						local content = Content:load(targetPath) -- 2064
						if content then -- 2064
							return { -- 2065
								content = content, -- 2065
								success = true, -- 2065
								fullPath = Content:getFullPath(targetPath) -- 2065
							} -- 2065
						end -- 2064
					end -- 2063
					return nil -- 2062
				end -- 2062
				local readFile -- 2066
				readFile = function(fallbackPaths) -- 2066
					for _index_0 = 1, #exts do -- 2067
						local ext = exts[_index_0] -- 2067
						local targetPath = path .. ext -- 2068
						if not Content:isAbsolutePath(targetPath) then -- 2069
							for _index_1 = 1, #fallbackPaths do -- 2070
								local fallback = fallbackPaths[_index_1] -- 2070
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2071
								if fallbackResult then -- 2071
									return fallbackResult -- 2072
								end -- 2071
							end -- 2070
						end -- 2069
						local fileResult = readFileAt(targetPath) -- 2073
						if fileResult then -- 2073
							return fileResult -- 2074
						end -- 2073
					end -- 2067
					return nil -- 2066
				end -- 2066
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2075
				if readResult then -- 2075
					return readResult -- 2076
				end -- 2075
			end -- 2056
		end -- 2056
	end -- 2056
	return { -- 2055
		success = false -- 2055
	} -- 2055
end -- 2055
HttpServer:get("/read-sync", readSyncFile) -- 2078
HttpServer:post("/read-sync", function(req) -- 2079
	return readSyncFile({ -- 2079
		params = req.body -- 2079
	}) -- 2079
end) -- 2079
local addGeneratedSourceHeader -- 2081
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2081
	if preserveTIC80 == nil then -- 2081
		preserveTIC80 = false -- 2081
	end -- 2081
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2082
	if preserveTIC80 then -- 2083
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2084
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2085
		end -- 2084
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2086
	end -- 2083
	return tostring(header) .. "\n" .. tostring(codes) -- 2087
end -- 2081
local compileFileAsync -- 2089
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2089
	if projectRoot == nil then -- 2089
		projectRoot = nil -- 2089
	end -- 2089
	local file = inputFile -- 2090
	local searchPath -- 2091
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2091
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2092
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2095
	elseif not Content:isAbsolutePath(inputFile) then -- 2096
		searchPath = "" -- 2097
	else -- 2098
		local dir = getProjectDirFromFile(inputFile) -- 2098
		if dir then -- 2098
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2099
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2103
		else -- 2105
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2105
			searchPath = "" -- 2108
		end -- 2098
	end -- 2091
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2109
	local yueext = yue.options.extension -- 2110
	local resultCodes = nil -- 2111
	local resultError = nil -- 2112
	do -- 2113
		local _exp_0 = Path:getExt(inputFile) -- 2113
		if yueext == _exp_0 then -- 2113
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2114
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2115
				if not codes then -- 2116
					resultError = err -- 2117
					return -- 2118
				end -- 2116
				local extraGlobal -- 2119
				if isTIC80 then -- 2119
					extraGlobal = tic80APIs -- 2119
				else -- 2119
					extraGlobal = nil -- 2119
				end -- 2119
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2120
				if not success then -- 2121
					local diagnostics -- 2122
					do -- 2122
						local _accum_0 = { } -- 2122
						local _len_0 = 1 -- 2122
						for _index_0 = 1, #message do -- 2122
							local _des_0 = message[_index_0] -- 2122
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2122
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2123
							_len_0 = _len_0 + 1 -- 2123
						end -- 2122
						diagnostics = _accum_0 -- 2122
					end -- 2122
					resultError = table.concat(diagnostics, "\n") -- 2124
					return -- 2125
				end -- 2121
				if codes == "" then -- 2126
					resultCodes = "" -- 2127
					return nil -- 2128
				end -- 2126
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2129
				return resultCodes -- 2130
			end, function(success) -- 2115
				if not success then -- 2131
					if resultCodes == nil then -- 2132
						resultCodes = false -- 2133
					elseif resultCodes ~= "" then -- 2134
						resultCodes = false -- 2135
						resultError = "failed to save " .. tostring(outputFile) -- 2136
					end -- 2132
				end -- 2131
			end) -- 2115
		elseif "tl" == _exp_0 then -- 2137
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2138
			if isTIC80 then -- 2139
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2140
			end -- 2139
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2141
			if codes then -- 2142
				if isTIC80 then -- 2143
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2144
				end -- 2143
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2145
				if not Content:saveAsync(outputFile, resultCodes) then -- 2146
					resultCodes = false -- 2147
					resultError = "failed to save " .. tostring(outputFile) -- 2148
				end -- 2146
			else -- 2150
				resultCodes = false -- 2150
				resultError = err -- 2151
			end -- 2142
		elseif "xml" == _exp_0 then -- 2152
			local codes, err = xml.tolua(sourceCodes) -- 2153
			if codes then -- 2154
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2155
				if not Content:saveAsync(outputFile, resultCodes) then -- 2156
					resultCodes = false -- 2157
					resultError = "failed to save " .. tostring(outputFile) -- 2158
				end -- 2156
			else -- 2160
				resultCodes = false -- 2160
				resultError = err -- 2161
			end -- 2154
		end -- 2113
	end -- 2113
	wait(function() -- 2162
		return resultCodes ~= nil -- 2162
	end) -- 2162
	if resultCodes then -- 2163
		return resultCodes -- 2164
	else -- 2166
		return nil, resultError -- 2166
	end -- 2163
	return nil -- 2089
end -- 2089
HttpServer:postSchedule("/write", function(req) -- 2168
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2169
	local buildSucceeded = false -- 2170
	local _ <close> = setmetatable({ }, { -- 2171
		__close = function() -- 2171
			return finishUpdate(buildSucceeded) -- 2171
		end -- 2171
	}) -- 2171
	do -- 2172
		local _type_0 = type(req) -- 2172
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2172
		if _tab_0 then -- 2172
			local path -- 2172
			do -- 2172
				local _obj_0 = req.body -- 2172
				local _type_1 = type(_obj_0) -- 2172
				if "table" == _type_1 or "userdata" == _type_1 then -- 2172
					path = _obj_0.path -- 2172
				end -- 2172
			end -- 2172
			local content -- 2172
			do -- 2172
				local _obj_0 = req.body -- 2172
				local _type_1 = type(_obj_0) -- 2172
				if "table" == _type_1 or "userdata" == _type_1 then -- 2172
					content = _obj_0.content -- 2172
				end -- 2172
			end -- 2172
			if path ~= nil and content ~= nil then -- 2172
				if Content:saveAsync(path, content) then -- 2173
					do -- 2174
						local _exp_0 = Path:getExt(path) -- 2174
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2174
							if '' == Path:getExt(Path:getName(path)) then -- 2175
								local resultCodes = compileFileAsync(path, content) -- 2176
								buildSucceeded = resultCodes ~= nil -- 2177
								return { -- 2178
									success = true, -- 2178
									resultCodes = resultCodes -- 2178
								} -- 2178
							end -- 2175
						end -- 2174
					end -- 2174
					buildSucceeded = true -- 2179
					return { -- 2180
						success = true -- 2180
					} -- 2180
				end -- 2173
			end -- 2172
		end -- 2172
	end -- 2172
	return { -- 2168
		success = false -- 2168
	} -- 2168
end) -- 2168
local getWaProjectDirFromFile = nil -- 2182
HttpServer:postSchedule("/build", function(req) -- 2184
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2185
	local buildSucceeded = false -- 2186
	local _ <close> = setmetatable({ }, { -- 2187
		__close = function() -- 2187
			return finishUpdate(buildSucceeded) -- 2187
		end -- 2187
	}) -- 2187
	do -- 2188
		local _type_0 = type(req) -- 2188
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2188
		if _tab_0 then -- 2188
			local path -- 2188
			do -- 2188
				local _obj_0 = req.body -- 2188
				local _type_1 = type(_obj_0) -- 2188
				if "table" == _type_1 or "userdata" == _type_1 then -- 2188
					path = _obj_0.path -- 2188
				end -- 2188
			end -- 2188
			if path ~= nil then -- 2188
				local projectRoot = req.body.projectRoot -- 2189
				if Content:isdir(path) then -- 2190
					local projDir = getWaProjectDirFromFile(path) -- 2191
					if projDir then -- 2191
						local message = Wasm:buildWaAsync(projDir) -- 2192
						if message == "" then -- 2193
							return { -- 2194
								success = true -- 2194
							} -- 2194
						else -- 2196
							return { -- 2196
								success = false, -- 2196
								message = message -- 2196
							} -- 2196
						end -- 2193
					end -- 2191
				end -- 2190
				local _exp_0 = Path:getExt(path) -- 2197
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2198
					local content = Content:loadAsync(path) -- 2199
					if content then -- 2199
						local result = godotCheckAsync(path, content, false) -- 2200
						buildSucceeded = result.success and not result.skipped -- 2201
						return { -- 2202
							success = buildSucceeded, -- 2202
							resultCodes = "", -- 2202
							info = result.info -- 2202
						} -- 2202
					end -- 2199
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2203
					if '' == Path:getExt(Path:getName(path)) then -- 2204
						local content = Content:loadAsync(path) -- 2205
						if content then -- 2205
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2206
							if resultCodes then -- 2207
								buildSucceeded = true -- 2208
								return { -- 2209
									success = true, -- 2209
									resultCodes = resultCodes -- 2209
								} -- 2209
							end -- 2207
							return { -- 2210
								success = false, -- 2210
								message = compileError or "Compilation failed" -- 2210
							} -- 2210
						end -- 2205
					end -- 2204
				elseif "wa" == _exp_0 then -- 2211
					local projDir = getWaProjectDirFromFile(path) -- 2212
					if projDir then -- 2212
						local message = Wasm:buildWaAsync(projDir) -- 2213
						if message == "" then -- 2214
							return { -- 2215
								success = true -- 2215
							} -- 2215
						else -- 2217
							return { -- 2217
								success = false, -- 2217
								message = message -- 2217
							} -- 2217
						end -- 2214
					else -- 2219
						return { -- 2219
							success = false, -- 2219
							message = 'Wa file needs a project' -- 2219
						} -- 2219
					end -- 2212
				end -- 2197
			end -- 2188
		end -- 2188
	end -- 2188
	return { -- 2184
		success = false -- 2184
	} -- 2184
end) -- 2184
local extentionLevels = { -- 2222
	vs = 2, -- 2222
	bl = 2, -- 2223
	ts = 1, -- 2224
	tsx = 1, -- 2225
	tl = 1, -- 2226
	yue = 1, -- 2227
	xml = 1, -- 2228
	lua = 0 -- 2229
} -- 2221
local visitAssets -- 2231
visitAssets = function(path, workspace, builtin, recursive) -- 2231
	if recursive == nil then -- 2231
		recursive = true -- 2231
	end -- 2231
	local children = nil -- 2232
	local dirs = Content:getDirs(path) -- 2233
	for _index_0 = 1, #dirs do -- 2234
		local dir = dirs[_index_0] -- 2234
		local dirPath = Path(path, dir) -- 2235
		if workspace then -- 2236
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2237
				goto _continue_0 -- 2238
			end -- 2237
			if isIDEWebViewProfilePath(dirPath) then -- 2239
				goto _continue_0 -- 2239
			end -- 2239
		elseif dir == ".git" or dir == ".godot" then -- 2240
			goto _continue_0 -- 2241
		end -- 2236
		if not children then -- 2242
			children = { } -- 2242
		end -- 2242
		if recursive then -- 2243
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2244
		else -- 2246
			children[#children + 1] = { -- 2247
				key = dirPath, -- 2247
				dir = true, -- 2248
				title = dir, -- 2249
				builtin = builtin, -- 2250
				isLeaf = false -- 2251
			} -- 2246
		end -- 2243
		::_continue_0:: -- 2235
	end -- 2234
	local files = Content:getFiles(path) -- 2253
	local names = { } -- 2254
	for _index_0 = 1, #files do -- 2255
		local file = files[_index_0] -- 2255
		if (".DS_Store" == file) then -- 2256
			goto _continue_1 -- 2257
		end -- 2256
		local ext = Path:getExt(file) -- 2258
		if not extentionLevels[ext] then -- 2259
			names[file] = "" -- 2260
			goto _continue_1 -- 2261
		end -- 2259
		local name = Path:getName(file) -- 2262
		ext = names[name] -- 2263
		if ext then -- 2263
			local lv1 -- 2264
			do -- 2264
				local _exp_0 = extentionLevels[ext] -- 2264
				if _exp_0 ~= nil then -- 2264
					lv1 = _exp_0 -- 2264
				else -- 2264
					lv1 = -1 -- 2264
				end -- 2264
			end -- 2264
			ext = Path:getExt(file) -- 2265
			local lv2 -- 2266
			do -- 2266
				local _exp_0 = extentionLevels[ext] -- 2266
				if _exp_0 ~= nil then -- 2266
					lv2 = _exp_0 -- 2266
				else -- 2266
					lv2 = -1 -- 2266
				end -- 2266
			end -- 2266
			if lv2 > lv1 then -- 2267
				names[name] = ext -- 2268
			elseif lv2 == lv1 then -- 2269
				names[name .. '.' .. ext] = "" -- 2270
			end -- 2267
		else -- 2272
			ext = Path:getExt(file) -- 2272
			if not extentionLevels[ext] then -- 2273
				names[file] = "" -- 2274
			else -- 2276
				names[name] = ext -- 2276
			end -- 2273
		end -- 2263
		::_continue_1:: -- 2256
	end -- 2255
	do -- 2277
		local _accum_0 = { } -- 2277
		local _len_0 = 1 -- 2277
		for name, ext in pairs(names) do -- 2277
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2277
			_len_0 = _len_0 + 1 -- 2277
		end -- 2277
		files = _accum_0 -- 2277
	end -- 2277
	for _index_0 = 1, #files do -- 2278
		local file = files[_index_0] -- 2278
		if not children then -- 2279
			children = { } -- 2279
		end -- 2279
		children[#children + 1] = { -- 2281
			key = Path(path, file), -- 2281
			dir = false, -- 2282
			title = file, -- 2283
			builtin = builtin -- 2284
		} -- 2280
	end -- 2278
	if children then -- 2286
		table.sort(children, function(a, b) -- 2287
			if a.dir == b.dir then -- 2288
				return a.title < b.title -- 2289
			else -- 2291
				return a.dir -- 2291
			end -- 2288
		end) -- 2287
	end -- 2286
	return { -- 2293
		key = path, -- 2293
		dir = true, -- 2294
		title = Path:getFilename(path), -- 2295
		builtin = builtin, -- 2296
		isLeaf = not children, -- 2297
		children = children -- 2298
	} -- 2292
end -- 2231
HttpServer:post("/agent/projects", function() -- 2302
	local root = Content.writablePath -- 2303
	local projects = { -- 2304
		{ -- 2304
			projectRoot = root, -- 2304
			title = Path:getFilename(root) -- 2304
		} -- 2304
	} -- 2304
	local visit -- 2305
	visit = function(path) -- 2305
		local dirs = Content:getDirs(path) -- 2306
		table.sort(dirs) -- 2307
		for _index_0 = 1, #dirs do -- 2308
			local dir = dirs[_index_0] -- 2308
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2309
				goto _continue_0 -- 2310
			end -- 2309
			local dirPath = Path(path, dir) -- 2311
			if isIDEWebViewProfilePath(dirPath) then -- 2312
				goto _continue_0 -- 2312
			end -- 2312
			if isProjectRootDir(dirPath) then -- 2313
				projects[#projects + 1] = { -- 2314
					projectRoot = dirPath, -- 2314
					title = dir -- 2314
				} -- 2314
			end -- 2313
			visit(dirPath) -- 2315
			::_continue_0:: -- 2309
		end -- 2308
	end -- 2305
	visit(root) -- 2316
	return { -- 2317
		success = true, -- 2317
		workingDirectory = root, -- 2317
		projects = projects -- 2317
	} -- 2317
end) -- 2302
HttpServer:post("/assets/children", function(req) -- 2319
	do -- 2320
		local _type_0 = type(req) -- 2320
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2320
		if _tab_0 then -- 2320
			local path -- 2320
			do -- 2320
				local _obj_0 = req.body -- 2320
				local _type_1 = type(_obj_0) -- 2320
				if "table" == _type_1 or "userdata" == _type_1 then -- 2320
					path = _obj_0.path -- 2320
				end -- 2320
			end -- 2320
			if path ~= nil then -- 2320
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2321
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2322
					return { -- 2322
						success = false -- 2322
					} -- 2322
				end -- 2322
				if workspace and isIDEWebViewProfilePath(path) then -- 2323
					return { -- 2323
						success = false -- 2323
					} -- 2323
				end -- 2323
				local node = visitAssets(path, workspace, builtin, false) -- 2324
				return { -- 2325
					success = true, -- 2325
					children = node.children or { } -- 2325
				} -- 2325
			end -- 2320
		end -- 2320
	end -- 2320
	return { -- 2319
		success = false -- 2319
	} -- 2319
end) -- 2319
HttpServer:post("/assets/files", function(req) -- 2327
	do -- 2328
		local _type_0 = type(req) -- 2328
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2328
		if _tab_0 then -- 2328
			local path -- 2328
			do -- 2328
				local _obj_0 = req.body -- 2328
				local _type_1 = type(_obj_0) -- 2328
				if "table" == _type_1 or "userdata" == _type_1 then -- 2328
					path = _obj_0.path -- 2328
				end -- 2328
			end -- 2328
			if path ~= nil then -- 2328
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2329
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2330
				if not (workspace or builtin) then -- 2331
					return { -- 2331
						success = false -- 2331
					} -- 2331
				end -- 2331
				if not (Content:exist(path) and Content:isdir(path)) then -- 2332
					return { -- 2332
						success = false -- 2332
					} -- 2332
				end -- 2332
				if workspace and isIDEWebViewProfilePath(path) then -- 2333
					return { -- 2333
						success = false -- 2333
					} -- 2333
				end -- 2333
				local globs = { -- 2334
					"**", -- 2334
					"!**/.DS_Store", -- 2334
					"!**/.godot/**" -- 2334
				} -- 2334
				if workspace then -- 2335
					globs = { -- 2337
						"**", -- 2337
						"!**/.DS_Store", -- 2337
						"!**/.upload/**", -- 2338
						"!**/.download/**", -- 2338
						"!**/.www/**", -- 2339
						"!**/.build/**", -- 2339
						"!**/.git/**", -- 2340
						"!**/.cache/**", -- 2340
						"!**/.godot/**", -- 2341
						"!**/node_modules/**" -- 2342
					} -- 2336
				end -- 2335
				local files -- 2344
				do -- 2344
					local _accum_0 = { } -- 2344
					local _len_0 = 1 -- 2344
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2344
					for _index_0 = 1, #_list_0 do -- 2344
						local file = _list_0[_index_0] -- 2344
						local fullPath = Path(path, file) -- 2345
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2346
							goto _continue_0 -- 2346
						end -- 2346
						_accum_0[_len_0] = fullPath -- 2347
						_len_0 = _len_0 + 1 -- 2345
						::_continue_0:: -- 2345
					end -- 2344
					files = _accum_0 -- 2344
				end -- 2344
				return { -- 2348
					success = true, -- 2348
					files = files -- 2348
				} -- 2348
			end -- 2328
		end -- 2328
	end -- 2328
	return { -- 2327
		success = false -- 2327
	} -- 2327
end) -- 2327
local _anon_func_6 = function(builtinChildren, workspace, zh) -- 2392
	local _tab_0 = { -- 2392
		{ -- 2393
			key = Path(Content.assetPath), -- 2393
			dir = true, -- 2394
			builtin = true, -- 2395
			title = zh and "内置资源" or "Built-in", -- 2396
			children = builtinChildren -- 2397
		} -- 2392
	} -- 2399
	local _obj_0 = workspace.children or { } -- 2399
	local _idx_0 = #_tab_0 + 1 -- 2399
	for _index_0 = 1, #_obj_0 do -- 2399
		local _value_0 = _obj_0[_index_0] -- 2399
		_tab_0[_idx_0] = _value_0 -- 2399
		_idx_0 = _idx_0 + 1 -- 2399
	end -- 2399
	return _tab_0 -- 2392
end -- 2392
HttpServer:post("/assets", function(req) -- 2350
	local Entry = require("Script.Dev.Entry") -- 2351
	local engineDev = Entry.getEngineDev() -- 2352
	local workspace -- 2353
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2353
		workspace = { } -- 2354
	else -- 2356
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2356
	end -- 2353
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2357
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2358
	readme.title = zh and "说明文档" or "Readme" -- 2359
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2360
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2361
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2362
	tools.title = zh and "开发工具" or "Tools" -- 2363
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2364
	font.title = zh and "字体" or "Font" -- 2365
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2366
	lib.title = zh and "程序库" or "Lib" -- 2367
	if engineDev then -- 2368
		local _list_0 = lib.children -- 2369
		for _index_0 = 1, #_list_0 do -- 2369
			local child = _list_0[_index_0] -- 2369
			if not (child.title == "Dora") then -- 2370
				goto _continue_0 -- 2370
			end -- 2370
			local title = zh and "zh-Hans" or "en" -- 2371
			do -- 2372
				local _accum_0 = { } -- 2372
				local _len_0 = 1 -- 2372
				local _list_1 = child.children -- 2372
				for _index_1 = 1, #_list_1 do -- 2372
					local c = _list_1[_index_1] -- 2372
					if c.title ~= title then -- 2372
						_accum_0[_len_0] = c -- 2372
						_len_0 = _len_0 + 1 -- 2372
					end -- 2372
				end -- 2372
				child.children = _accum_0 -- 2372
			end -- 2372
			break -- 2373
			::_continue_0:: -- 2370
		end -- 2369
	else -- 2375
		local _accum_0 = { } -- 2375
		local _len_0 = 1 -- 2375
		local _list_0 = lib.children -- 2375
		for _index_0 = 1, #_list_0 do -- 2375
			local child = _list_0[_index_0] -- 2375
			if child.title ~= "Dora" then -- 2375
				_accum_0[_len_0] = child -- 2375
				_len_0 = _len_0 + 1 -- 2375
			end -- 2375
		end -- 2375
		lib.children = _accum_0 -- 2375
	end -- 2368
	local builtinChildren = { -- 2376
		readme, -- 2376
		apiDoc, -- 2376
		tools, -- 2376
		font, -- 2376
		lib -- 2376
	} -- 2376
	if engineDev then -- 2377
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2378
		do -- 2379
			local _obj_0 = dev.children -- 2379
			_obj_0[#_obj_0 + 1] = { -- 2380
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2380
				dir = false, -- 2381
				builtin = true, -- 2382
				title = "init.yue" -- 2383
			} -- 2379
		end -- 2379
		builtinChildren[#builtinChildren + 1] = dev -- 2385
	end -- 2377
	return { -- 2387
		key = Content.writablePath, -- 2387
		dir = true, -- 2388
		root = true, -- 2389
		title = "Assets", -- 2390
		children = _anon_func_6(builtinChildren, workspace, zh) -- 2391
	} -- 2386
end) -- 2350
HttpServer:post("/entry/list", function(req) -- 2403
	local Entry = require("Script.Dev.Entry") -- 2404
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2405
	res.success = true -- 2406
	return res -- 2407
end) -- 2403
HttpServer:post("/run/status", function() -- 2409
	local Entry = require("Script.Dev.Entry") -- 2410
	return Entry.getCurrentEntryStatus() -- 2411
end) -- 2409
HttpServer:postSchedule("/run", function(req) -- 2413
	do -- 2414
		local _type_0 = type(req) -- 2414
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2414
		if _tab_0 then -- 2414
			local file -- 2414
			do -- 2414
				local _obj_0 = req.body -- 2414
				local _type_1 = type(_obj_0) -- 2414
				if "table" == _type_1 or "userdata" == _type_1 then -- 2414
					file = _obj_0.file -- 2414
				end -- 2414
			end -- 2414
			if file ~= nil then -- 2414
				if not (type(file) == "string" and file ~= "") then -- 2415
					return { -- 2415
						success = false -- 2415
					} -- 2415
				end -- 2415
				if not Content:isAbsolutePath(file) then -- 2416
					local devFile = Path(Content.writablePath, file) -- 2417
					if Content:exist(devFile) then -- 2418
						file = devFile -- 2418
					end -- 2418
				end -- 2416
				local asProj = req.body.asProj -- 2419
				local isDir = Content:exist(file) and Content:isdir(file) -- 2420
				if isDir and asProj == false then -- 2421
					return { -- 2421
						success = false -- 2421
					} -- 2421
				end -- 2421
				local Entry = require("Script.Dev.Entry") -- 2422
				local workDir -- 2423
				if asProj or (isDir and asProj == nil) then -- 2424
					local projectRoot = req.body.projectRoot -- 2425
					if isDir then -- 2426
						workDir = file -- 2427
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2428
						workDir = projectRoot -- 2429
					else -- 2431
						workDir = getProjectDirFromFile(file) -- 2431
					end -- 2426
					if not (workDir and isProjectRootDir(workDir)) then -- 2432
						return { -- 2432
							success = false, -- 2432
							err = "Project has no Dora init entry." -- 2432
						} -- 2432
					end -- 2432
					Entry.allClear() -- 2433
					local target = Path(workDir, "init") -- 2434
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2435
					local success, err = Entry.enterEntryAsync({ -- 2436
						entryName = "Project", -- 2436
						fileName = target, -- 2436
						workDir = workDir, -- 2436
						projectRoot = workDir, -- 2436
						runKind = "project" -- 2436
					}) -- 2436
					if success and not err and req.body.waitForFrame == true then -- 2437
						local RunTransition = require("Script.Dev.RunTransition") -- 2438
						success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2439
					end -- 2437
					return { -- 2440
						success = success, -- 2440
						target = Path:getName(workDir), -- 2440
						err = err, -- 2440
						runId = runId -- 2440
					} -- 2440
				else -- 2442
					workDir = getProjectDirFromFile(file) -- 2442
					if not workDir and Path:getExt(file) == "wasm" then -- 2443
						local parent = Path:getPath(file) -- 2444
						if Content:exist(Path(parent, "wa.mod")) then -- 2445
							workDir = parent -- 2446
						end -- 2445
					end -- 2443
				end -- 2424
				Entry.allClear() -- 2447
				file = Path:replaceExt(file, "") -- 2448
				local entry = { -- 2450
					entryName = Path:getName(file), -- 2450
					fileName = file, -- 2451
					runKind = "file" -- 2452
				} -- 2449
				if workDir then -- 2453
					entry.workDir = workDir -- 2454
					entry.projectRoot = workDir -- 2455
				end -- 2453
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2456
				local success, err = Entry.enterEntryAsync(entry) -- 2457
				if success and not err and req.body.waitForFrame == true then -- 2458
					local RunTransition = require("Script.Dev.RunTransition") -- 2459
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2460
				end -- 2458
				return { -- 2461
					success = success, -- 2461
					err = err, -- 2461
					runId = runId -- 2461
				} -- 2461
			end -- 2414
		end -- 2414
	end -- 2414
	return { -- 2413
		success = false -- 2413
	} -- 2413
end) -- 2413
local _anon_func_7 = function(result) -- 2503
	if result.success then -- 2503
		return nil -- 2503
	else -- 2503
		return "PREVIEW_FAILED" -- 2503
	end -- 2503
end -- 2503
HttpServer:postSchedule("/agent/preview", function(req) -- 2463
	local releaseAgent = AgentHost.acquire() -- 2464
	local _ <close> = setmetatable({ }, { -- 2465
		__close = function() -- 2465
			return releaseAgent() -- 2465
		end -- 2465
	}) -- 2465
	do -- 2466
		local _type_0 = type(req) -- 2466
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2466
		if _tab_0 then -- 2466
			local projectRoot -- 2466
			do -- 2466
				local _obj_0 = req.body -- 2466
				local _type_1 = type(_obj_0) -- 2466
				if "table" == _type_1 or "userdata" == _type_1 then -- 2466
					projectRoot = _obj_0.projectRoot -- 2466
				end -- 2466
			end -- 2466
			if projectRoot ~= nil then -- 2466
				if not getProjectSourceRoot(projectRoot) then -- 2467
					return { -- 2467
						success = false, -- 2467
						code = "INVALID_PROJECT", -- 2467
						message = "projectRoot must be an existing absolute directory" -- 2467
					} -- 2467
				end -- 2467
				local entryFile = req.body.entry or "init.lua" -- 2468
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2469
					return { -- 2469
						success = false, -- 2469
						code = "INVALID_ENTRY", -- 2469
						message = "entry must be a non-empty project-relative path" -- 2469
					} -- 2469
				end -- 2469
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2470
					0.5 -- 2470
				} -- 2470
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2471
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2472
					return { -- 2472
						success = false, -- 2472
						code = "INVALID_QUEUE_TIMEOUT", -- 2472
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2472
					} -- 2472
				end -- 2472
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2473
				local AgentOperation = require("Agent.Tool.Operation") -- 2474
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2475
				local requestId = AgentOperation.createOperationId() -- 2476
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2477
				if not enqueued.success then -- 2478
					return { -- 2478
						success = false, -- 2478
						code = "ENTRY_QUEUE_REJECTED", -- 2478
						message = enqueued.message -- 2478
					} -- 2478
				end -- 2478
				local queuedAt = App.runningTime -- 2479
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2480
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2481
						local state = agentEntryRunQueue:get(requestId) -- 2482
						agentEntryRunQueue:cancel(requestId) -- 2483
						return { -- 2485
							success = false, -- 2485
							code = "ENTRY_QUEUE_TIMEOUT", -- 2486
							message = "timed out waiting for the Dora entry runtime", -- 2487
							requestId = requestId, -- 2488
							queuePosition = state.position -- 2489
						} -- 2484
					end -- 2481
					sleep() -- 2490
				end -- 2480
				local queueWaitSeconds = App.runningTime - queuedAt -- 2491
				local _ <close> = setmetatable({ }, { -- 2492
					__close = function() -- 2492
						return agentEntryRunQueue:release(requestId) -- 2492
					end -- 2492
				}) -- 2492
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2493
				local Entry = require("Script.Dev.Entry") -- 2494
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2496
					workDir = projectRoot, -- 2496
					operationId = requestId, -- 2497
					print = function() end -- 2498
				}, Entry) -- 2495
				local result = preview({ -- 2500
					entry = entryFile, -- 2500
					captureAtSeconds = captureAtSeconds -- 2500
				}) -- 2500
				return { -- 2502
					success = result.success, -- 2502
					code = _anon_func_7(result), -- 2503
					message = result.message, -- 2504
					requestId = requestId, -- 2505
					queueWaitSeconds = queueWaitSeconds, -- 2506
					interruptedUserRun = result.interruptedUserRun, -- 2507
					files = result.files, -- 2508
					frames = result.frames -- 2509
				} -- 2501
			end -- 2466
		end -- 2466
	end -- 2466
	return { -- 2463
		success = false, -- 2463
		message = "invalid call" -- 2463
	} -- 2463
end) -- 2463
HttpServer:postSchedule("/agent/command", function(req) -- 2511
	local releaseAgent = AgentHost.acquire() -- 2512
	local _ <close> = setmetatable({ }, { -- 2513
		__close = function() -- 2513
			return releaseAgent() -- 2513
		end -- 2513
	}) -- 2513
	do -- 2514
		local _type_0 = type(req) -- 2514
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2514
		if _tab_0 then -- 2514
			local body = req.body -- 2514
			if body ~= nil then -- 2514
				local projectRoot = body.projectRoot -- 2515
				if not getProjectSourceRoot(projectRoot) then -- 2516
					return { -- 2516
						success = false, -- 2516
						code = "INVALID_PROJECT", -- 2516
						message = "projectRoot must be an existing absolute directory" -- 2516
					} -- 2516
				end -- 2516
				local AgentValidation = require("Agent.Tool.Validation") -- 2517
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2518
				if not validated.success then -- 2519
					return { -- 2519
						success = false, -- 2519
						code = "INVALID_COMMAND", -- 2519
						message = validated.message -- 2519
					} -- 2519
				end -- 2519
				local input = validated.value -- 2520
				local AgentCommand = require("Agent.Tool.Command") -- 2521
				local result = nil -- 2522
				local failure = nil -- 2523
				local promise = AgentCommand.executeCommand({ -- 2525
					workDir = projectRoot, -- 2525
					mode = input.mode, -- 2526
					code = input.code, -- 2527
					command = input.command, -- 2528
					cwd = input.cwd, -- 2529
					timeoutSeconds = input.timeoutSeconds -- 2530
				}) -- 2524
				promise:addCallbacks((function(_, value) -- 2531
					result = value -- 2531
				end), (function(_, err) -- 2531
					failure = tostring(err) -- 2531
				end)) -- 2531
				wait(function() -- 2532
					return result ~= nil or failure ~= nil -- 2532
				end) -- 2532
				if failure then -- 2533
					return { -- 2533
						success = false, -- 2533
						code = "COMMAND_BRIDGE_FAILED", -- 2533
						message = failure -- 2533
					} -- 2533
				end -- 2533
				if not result.success then -- 2534
					result.code = "COMMAND_FAILED" -- 2535
				end -- 2534
				return result -- 2536
			end -- 2514
		end -- 2514
	end -- 2514
	return { -- 2511
		success = false, -- 2511
		code = "INVALID_COMMAND", -- 2511
		message = "invalid call" -- 2511
	} -- 2511
end) -- 2511
HttpServer:postSchedule("/stop", function(req) -- 2538
	local Entry = require("Script.Dev.Entry") -- 2539
	local body = req and req.body -- 2540
	local runId -- 2541
	if type(body) == "table" then -- 2541
		runId = body.runId -- 2541
	end -- 2541
	if runId ~= nil then -- 2542
		local status = Entry.getCurrentEntryStatus() -- 2543
		if not (status.running and status.runId == runId) then -- 2544
			return { -- 2544
				success = false -- 2544
			} -- 2544
		end -- 2544
	end -- 2542
	return { -- 2545
		success = Entry.stop() -- 2545
	} -- 2545
end) -- 2538
local minifyAsync -- 2547
minifyAsync = function(sourcePath, minifyPath) -- 2547
	if not Content:exist(sourcePath) then -- 2548
		return -- 2548
	end -- 2548
	local Entry = require("Script.Dev.Entry") -- 2549
	local errors = { } -- 2550
	local files = Entry.getAllFiles(sourcePath, { -- 2551
		"lua" -- 2551
	}, true) -- 2551
	do -- 2552
		local _accum_0 = { } -- 2552
		local _len_0 = 1 -- 2552
		for _index_0 = 1, #files do -- 2552
			local file = files[_index_0] -- 2552
			if file:sub(1, 1) ~= '.' then -- 2552
				_accum_0[_len_0] = file -- 2552
				_len_0 = _len_0 + 1 -- 2552
			end -- 2552
		end -- 2552
		files = _accum_0 -- 2552
	end -- 2552
	local paths -- 2553
	do -- 2553
		local _tbl_0 = { } -- 2553
		for _index_0 = 1, #files do -- 2553
			local file = files[_index_0] -- 2553
			_tbl_0[Path:getPath(file)] = true -- 2553
		end -- 2553
		paths = _tbl_0 -- 2553
	end -- 2553
	for path in pairs(paths) do -- 2554
		Content:mkdir(Path(minifyPath, path)) -- 2554
	end -- 2554
	local _ <close> = setmetatable({ }, { -- 2555
		__close = function() -- 2555
			package.loaded["luaminify.FormatMini"] = nil -- 2556
			package.loaded["luaminify.ParseLua"] = nil -- 2557
			package.loaded["luaminify.Scope"] = nil -- 2558
			package.loaded["luaminify.Util"] = nil -- 2559
		end -- 2555
	}) -- 2555
	local FormatMini -- 2560
	do -- 2560
		local _obj_0 = require("luaminify") -- 2560
		FormatMini = _obj_0.FormatMini -- 2560
	end -- 2560
	local fileCount = #files -- 2561
	local count = 0 -- 2562
	for _index_0 = 1, #files do -- 2563
		local file = files[_index_0] -- 2563
		thread(function() -- 2564
			local _ <close> = setmetatable({ }, { -- 2565
				__close = function() -- 2565
					count = count + 1 -- 2565
				end -- 2565
			}) -- 2565
			local input = Path(sourcePath, file) -- 2566
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2567
			if Content:exist(input) then -- 2568
				local sourceCodes = Content:loadAsync(input) -- 2569
				local res, err = FormatMini(sourceCodes) -- 2570
				if res then -- 2571
					Content:saveAsync(output, res) -- 2572
					return print("Minify " .. tostring(file)) -- 2573
				else -- 2575
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2575
				end -- 2571
			else -- 2577
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2577
			end -- 2568
		end) -- 2564
		sleep() -- 2578
	end -- 2563
	wait(function() -- 2579
		return count == fileCount -- 2579
	end) -- 2579
	if #errors > 0 then -- 2580
		print(table.concat(errors, '\n')) -- 2581
	end -- 2580
	print("Obfuscation done.") -- 2582
	return files -- 2583
end -- 2547
local zipping = false -- 2585
HttpServer:postSchedule("/zip", function(req) -- 2586
	do -- 2587
		local _type_0 = type(req) -- 2587
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2587
		if _tab_0 then -- 2587
			local path -- 2587
			do -- 2587
				local _obj_0 = req.body -- 2587
				local _type_1 = type(_obj_0) -- 2587
				if "table" == _type_1 or "userdata" == _type_1 then -- 2587
					path = _obj_0.path -- 2587
				end -- 2587
			end -- 2587
			local zipFile -- 2587
			do -- 2587
				local _obj_0 = req.body -- 2587
				local _type_1 = type(_obj_0) -- 2587
				if "table" == _type_1 or "userdata" == _type_1 then -- 2587
					zipFile = _obj_0.zipFile -- 2587
				end -- 2587
			end -- 2587
			local obfuscated -- 2587
			do -- 2587
				local _obj_0 = req.body -- 2587
				local _type_1 = type(_obj_0) -- 2587
				if "table" == _type_1 or "userdata" == _type_1 then -- 2587
					obfuscated = _obj_0.obfuscated -- 2587
				end -- 2587
			end -- 2587
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2587
				if zipping then -- 2588
					goto failed -- 2588
				end -- 2588
				zipping = true -- 2589
				local _ <close> = setmetatable({ }, { -- 2590
					__close = function() -- 2590
						zipping = false -- 2590
					end -- 2590
				}) -- 2590
				if not Content:exist(path) then -- 2591
					goto failed -- 2591
				end -- 2591
				Content:mkdir(Path:getPath(zipFile)) -- 2592
				if obfuscated then -- 2593
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2594
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2595
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2596
					Content:remove(scriptPath) -- 2597
					Content:remove(obfuscatedPath) -- 2598
					Content:remove(tempPath) -- 2599
					Content:mkdir(scriptPath) -- 2600
					Content:mkdir(obfuscatedPath) -- 2601
					Content:mkdir(tempPath) -- 2602
					if not Content:copyAsync(path, tempPath) then -- 2603
						goto failed -- 2603
					end -- 2603
					local Entry = require("Script.Dev.Entry") -- 2604
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2605
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2606
						"tl", -- 2606
						"yue", -- 2606
						"lua", -- 2606
						"ts", -- 2606
						"tsx", -- 2606
						"vs", -- 2606
						"bl", -- 2606
						"xml", -- 2606
						"wa", -- 2606
						"mod" -- 2606
					}, true) -- 2606
					for _index_0 = 1, #scriptFiles do -- 2607
						local file = scriptFiles[_index_0] -- 2607
						Content:remove(Path(tempPath, file)) -- 2608
					end -- 2607
					for _index_0 = 1, #luaFiles do -- 2609
						local file = luaFiles[_index_0] -- 2609
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2610
					end -- 2609
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2611
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2612
					end) then -- 2611
						goto failed -- 2611
					end -- 2611
					return { -- 2613
						success = true -- 2613
					} -- 2613
				else -- 2615
					return { -- 2615
						success = Content:zipAsync(path, zipFile, function(file) -- 2615
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2616
						end) -- 2615
					} -- 2615
				end -- 2593
			end -- 2587
		end -- 2587
	end -- 2587
	::failed:: -- 2617
	return { -- 2586
		success = false -- 2586
	} -- 2586
end) -- 2586
HttpServer:postSchedule("/unzip", function(req) -- 2619
	do -- 2620
		local _type_0 = type(req) -- 2620
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2620
		if _tab_0 then -- 2620
			local zipFile -- 2620
			do -- 2620
				local _obj_0 = req.body -- 2620
				local _type_1 = type(_obj_0) -- 2620
				if "table" == _type_1 or "userdata" == _type_1 then -- 2620
					zipFile = _obj_0.zipFile -- 2620
				end -- 2620
			end -- 2620
			local path -- 2620
			do -- 2620
				local _obj_0 = req.body -- 2620
				local _type_1 = type(_obj_0) -- 2620
				if "table" == _type_1 or "userdata" == _type_1 then -- 2620
					path = _obj_0.path -- 2620
				end -- 2620
			end -- 2620
			if zipFile ~= nil and path ~= nil then -- 2620
				return { -- 2621
					success = Content:unzipAsync(zipFile, path, function(file) -- 2621
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2622
					end) -- 2621
				} -- 2621
			end -- 2620
		end -- 2620
	end -- 2620
	return { -- 2619
		success = false -- 2619
	} -- 2619
end) -- 2619
HttpServer:post("/editing-info", function(req) -- 2624
	local Entry = require("Script.Dev.Entry") -- 2625
	local config = Entry.getConfig() -- 2626
	local _type_0 = type(req) -- 2627
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2627
	local _match_0 = false -- 2627
	if _tab_0 then -- 2627
		local editingInfo -- 2627
		do -- 2627
			local _obj_0 = req.body -- 2627
			local _type_1 = type(_obj_0) -- 2627
			if "table" == _type_1 or "userdata" == _type_1 then -- 2627
				editingInfo = _obj_0.editingInfo -- 2627
			end -- 2627
		end -- 2627
		if editingInfo ~= nil then -- 2627
			_match_0 = true -- 2627
			config.editingInfo = editingInfo -- 2628
			return { -- 2629
				success = true -- 2629
			} -- 2629
		end -- 2627
	end -- 2627
	if not _match_0 then -- 2627
		if not (config.editingInfo ~= nil) then -- 2631
			local folder -- 2632
			if App.locale:match('^zh') then -- 2632
				folder = 'zh-Hans' -- 2632
			else -- 2632
				folder = 'en' -- 2632
			end -- 2632
			config.editingInfo = json.encode({ -- 2634
				index = 0, -- 2634
				files = { -- 2636
					{ -- 2637
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2637
						title = "welcome.md" -- 2638
					} -- 2636
				} -- 2635
			}) -- 2633
		end -- 2631
		return { -- 2642
			success = true, -- 2642
			editingInfo = config.editingInfo -- 2642
		} -- 2642
	end -- 2627
end) -- 2624
HttpServer:post("/command", function(req) -- 2644
	do -- 2645
		local _type_0 = type(req) -- 2645
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2645
		if _tab_0 then -- 2645
			local code -- 2645
			do -- 2645
				local _obj_0 = req.body -- 2645
				local _type_1 = type(_obj_0) -- 2645
				if "table" == _type_1 or "userdata" == _type_1 then -- 2645
					code = _obj_0.code -- 2645
				end -- 2645
			end -- 2645
			local log -- 2645
			do -- 2645
				local _obj_0 = req.body -- 2645
				local _type_1 = type(_obj_0) -- 2645
				if "table" == _type_1 or "userdata" == _type_1 then -- 2645
					log = _obj_0.log -- 2645
				end -- 2645
			end -- 2645
			if code ~= nil and log ~= nil then -- 2645
				emit("AppCommand", code, log) -- 2646
				return { -- 2647
					success = true -- 2647
				} -- 2647
			end -- 2645
		end -- 2645
	end -- 2645
	return { -- 2644
		success = false -- 2644
	} -- 2644
end) -- 2644
HttpServer:post("/log/save", function() -- 2649
	local folder = ".download" -- 2650
	local fullLogFile = "dora_full_logs.txt" -- 2651
	local fullFolder = Path(Content.writablePath, folder) -- 2652
	Content:mkdir(fullFolder) -- 2653
	local logPath = Path(fullFolder, fullLogFile) -- 2654
	if App:saveLog(logPath) then -- 2655
		return { -- 2656
			success = true, -- 2656
			path = Path(folder, fullLogFile) -- 2656
		} -- 2656
	end -- 2655
	return { -- 2649
		success = false -- 2649
	} -- 2649
end) -- 2649
local tailLines -- 2658
tailLines = function(text, count) -- 2658
	local lines = { } -- 2659
	text = text:gsub("\r\n", "\n") -- 2660
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2661
		lines[#lines + 1] = line -- 2662
	end -- 2661
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2663
		table.remove(lines) -- 2664
	end -- 2663
	local start = math.max(1, #lines - count + 1) -- 2665
	local out = { } -- 2666
	for i = start, #lines do -- 2667
		out[#out + 1] = lines[i] -- 2668
	end -- 2667
	return table.concat(out, "\n") -- 2669
end -- 2658
HttpServer:post("/log", function(req) -- 2671
	local count = 100 -- 2672
	if req and req.body and req.body.count ~= nil then -- 2673
		count = req.body.count -- 2674
	end -- 2673
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2675
		return { -- 2676
			success = false, -- 2676
			message = "count must be a positive integer" -- 2676
		} -- 2676
	end -- 2675
	local folder = ".download" -- 2677
	local fullLogFile = "dora_full_logs.txt" -- 2678
	local fullFolder = Path(Content.writablePath, folder) -- 2679
	Content:mkdir(fullFolder) -- 2680
	local logPath = Path(fullFolder, fullLogFile) -- 2681
	if App:saveLog(logPath) then -- 2682
		local text = Content:load(logPath) -- 2683
		if text then -- 2684
			return { -- 2685
				success = true, -- 2685
				log = tailLines(text, count) -- 2685
			} -- 2685
		else -- 2687
			return { -- 2687
				success = false, -- 2687
				message = "failed to read log" -- 2687
			} -- 2687
		end -- 2684
	else -- 2689
		return { -- 2689
			success = false, -- 2689
			message = "failed to save log" -- 2689
		} -- 2689
	end -- 2682
	return { -- 2671
		success = false -- 2671
	} -- 2671
end) -- 2671
HttpServer:post("/yarn/check", function(req) -- 2691
	local yarncompile = require("yarncompile") -- 2692
	do -- 2693
		local _type_0 = type(req) -- 2693
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2693
		if _tab_0 then -- 2693
			local code -- 2693
			do -- 2693
				local _obj_0 = req.body -- 2693
				local _type_1 = type(_obj_0) -- 2693
				if "table" == _type_1 or "userdata" == _type_1 then -- 2693
					code = _obj_0.code -- 2693
				end -- 2693
			end -- 2693
			if code ~= nil then -- 2693
				local jsonObject = json.decode(code) -- 2694
				if jsonObject then -- 2694
					local errors = { } -- 2695
					local _list_0 = jsonObject.nodes -- 2696
					for _index_0 = 1, #_list_0 do -- 2696
						local node = _list_0[_index_0] -- 2696
						local title, body = node.title, node.body -- 2697
						local luaCode, err = yarncompile(body) -- 2698
						if not luaCode then -- 2698
							errors[#errors + 1] = title .. ":" .. err -- 2699
						end -- 2698
					end -- 2696
					return { -- 2700
						success = true, -- 2700
						syntaxError = table.concat(errors, "\n\n") -- 2700
					} -- 2700
				end -- 2694
			end -- 2693
		end -- 2693
	end -- 2693
	return { -- 2691
		success = false -- 2691
	} -- 2691
end) -- 2691
HttpServer:post("/yarn/check-file", function(req) -- 2702
	local yarncompile = require("yarncompile") -- 2703
	do -- 2704
		local _type_0 = type(req) -- 2704
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2704
		if _tab_0 then -- 2704
			local code -- 2704
			do -- 2704
				local _obj_0 = req.body -- 2704
				local _type_1 = type(_obj_0) -- 2704
				if "table" == _type_1 or "userdata" == _type_1 then -- 2704
					code = _obj_0.code -- 2704
				end -- 2704
			end -- 2704
			if code ~= nil then -- 2704
				local res, _, err = yarncompile(code, true) -- 2705
				if not res then -- 2705
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2706
					return { -- 2707
						success = false, -- 2707
						message = message, -- 2707
						line = line, -- 2707
						column = column, -- 2707
						node = node -- 2707
					} -- 2707
				end -- 2705
			end -- 2704
		end -- 2704
	end -- 2704
	return { -- 2702
		success = true -- 2702
	} -- 2702
end) -- 2702
getWaProjectDirFromFile = function(file) -- 2709
	local current -- 2710
	if Content:isdir(file) then -- 2710
		current = file -- 2710
	else -- 2710
		current = Path:getPath(file) -- 2710
	end -- 2710
	if current == "" then -- 2711
		return nil -- 2711
	end -- 2711
	repeat -- 2712
		local modPath = Path(current, "wa.mod") -- 2713
		if Content:exist(modPath) then -- 2714
			return current, modPath -- 2715
		end -- 2714
		local parent = Path:getPath(current) -- 2716
		if parent == "" or parent == current then -- 2717
			break -- 2717
		end -- 2717
		current = parent -- 2718
	until false -- 2712
	return nil -- 2720
end -- 2709
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2722
	do -- 2723
		local _type_0 = type(req) -- 2723
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2723
		if _tab_0 then -- 2723
			local path -- 2723
			do -- 2723
				local _obj_0 = req.body -- 2723
				local _type_1 = type(_obj_0) -- 2723
				if "table" == _type_1 or "userdata" == _type_1 then -- 2723
					path = _obj_0.path -- 2723
				end -- 2723
			end -- 2723
			if path ~= nil then -- 2723
				local projDir = getWaProjectDirFromFile(path) -- 2724
				if projDir then -- 2724
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2725
					if not Content:exist(sourceDoraPath) then -- 2726
						return { -- 2727
							success = false, -- 2727
							message = "missing dora template" -- 2727
						} -- 2727
					end -- 2726
					local targetVendorPath = Path(projDir, "vendor") -- 2728
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2729
					if not Content:exist(targetVendorPath) then -- 2730
						if not Content:mkdir(targetVendorPath) then -- 2731
							return { -- 2732
								success = false, -- 2732
								message = "failed to create vendor folder" -- 2732
							} -- 2732
						end -- 2731
					elseif not Content:isdir(targetVendorPath) then -- 2733
						return { -- 2734
							success = false, -- 2734
							message = "vendor path is not a folder" -- 2734
						} -- 2734
					end -- 2730
					if Content:exist(targetDoraPath) then -- 2735
						if not Content:remove(targetDoraPath) then -- 2736
							return { -- 2737
								success = false, -- 2737
								message = "failed to remove old dora" -- 2737
							} -- 2737
						end -- 2736
					end -- 2735
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2738
						return { -- 2739
							success = false, -- 2739
							message = "failed to copy dora" -- 2739
						} -- 2739
					end -- 2738
					return { -- 2740
						success = true -- 2740
					} -- 2740
				else -- 2742
					return { -- 2742
						success = false, -- 2742
						message = 'Wa file needs a project' -- 2742
					} -- 2742
				end -- 2724
			end -- 2723
		end -- 2723
	end -- 2723
	return { -- 2722
		success = false, -- 2722
		message = "invalid call" -- 2722
	} -- 2722
end) -- 2722
HttpServer:postSchedule("/wa/build", function(req) -- 2744
	do -- 2745
		local _type_0 = type(req) -- 2745
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2745
		if _tab_0 then -- 2745
			local path -- 2745
			do -- 2745
				local _obj_0 = req.body -- 2745
				local _type_1 = type(_obj_0) -- 2745
				if "table" == _type_1 or "userdata" == _type_1 then -- 2745
					path = _obj_0.path -- 2745
				end -- 2745
			end -- 2745
			if path ~= nil then -- 2745
				local projDir = getWaProjectDirFromFile(path) -- 2746
				if projDir then -- 2746
					local message = Wasm:buildWaAsync(projDir) -- 2747
					if message == "" then -- 2748
						return { -- 2749
							success = true -- 2749
						} -- 2749
					else -- 2751
						return { -- 2751
							success = false, -- 2751
							message = message -- 2751
						} -- 2751
					end -- 2748
				else -- 2753
					return { -- 2753
						success = false, -- 2753
						message = 'Wa file needs a project' -- 2753
					} -- 2753
				end -- 2746
			end -- 2745
		end -- 2745
	end -- 2745
	return { -- 2754
		success = false, -- 2754
		message = 'failed to build' -- 2754
	} -- 2754
end) -- 2744
HttpServer:postSchedule("/wa/format", function(req) -- 2756
	do -- 2757
		local _type_0 = type(req) -- 2757
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2757
		if _tab_0 then -- 2757
			local file -- 2757
			do -- 2757
				local _obj_0 = req.body -- 2757
				local _type_1 = type(_obj_0) -- 2757
				if "table" == _type_1 or "userdata" == _type_1 then -- 2757
					file = _obj_0.file -- 2757
				end -- 2757
			end -- 2757
			if file ~= nil then -- 2757
				local code = Wasm:formatWaAsync(file) -- 2758
				if code == "" then -- 2759
					return { -- 2760
						success = false -- 2760
					} -- 2760
				else -- 2762
					return { -- 2762
						success = true, -- 2762
						code = code -- 2762
					} -- 2762
				end -- 2759
			end -- 2757
		end -- 2757
	end -- 2757
	return { -- 2763
		success = false -- 2763
	} -- 2763
end) -- 2756
HttpServer:postSchedule("/wa/create", function(req) -- 2765
	do -- 2766
		local _type_0 = type(req) -- 2766
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2766
		if _tab_0 then -- 2766
			local path -- 2766
			do -- 2766
				local _obj_0 = req.body -- 2766
				local _type_1 = type(_obj_0) -- 2766
				if "table" == _type_1 or "userdata" == _type_1 then -- 2766
					path = _obj_0.path -- 2766
				end -- 2766
			end -- 2766
			if path ~= nil then -- 2766
				if not Content:exist(Path:getPath(path)) then -- 2767
					return { -- 2768
						success = false, -- 2768
						message = "target path not existed" -- 2768
					} -- 2768
				end -- 2767
				if Content:exist(path) then -- 2769
					return { -- 2770
						success = false, -- 2770
						message = "target project folder existed" -- 2770
					} -- 2770
				end -- 2769
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2771
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2772
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2773
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2774
					return { -- 2777
						success = false, -- 2777
						message = "missing template project" -- 2777
					} -- 2777
				end -- 2774
				if not Content:mkdir(path) then -- 2778
					return { -- 2779
						success = false, -- 2779
						message = "failed to create project folder" -- 2779
					} -- 2779
				end -- 2778
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2780
					Content:remove(path) -- 2781
					return { -- 2782
						success = false, -- 2782
						message = "failed to copy template" -- 2782
					} -- 2782
				end -- 2780
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2783
					Content:remove(path) -- 2784
					return { -- 2785
						success = false, -- 2785
						message = "failed to copy template" -- 2785
					} -- 2785
				end -- 2783
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2786
					Content:remove(path) -- 2787
					return { -- 2788
						success = false, -- 2788
						message = "failed to copy template" -- 2788
					} -- 2788
				end -- 2786
				return { -- 2789
					success = true -- 2789
				} -- 2789
			end -- 2766
		end -- 2766
	end -- 2766
	return { -- 2765
		success = false, -- 2765
		message = "invalid call" -- 2765
	} -- 2765
end) -- 2765
local tsSnapshotGlobs = { -- 2792
	"**/*.ts", -- 2792
	"**/*.tsx", -- 2793
	"**/*.lua", -- 2794
	"!**/.*/**", -- 2795
	"!**/node_modules/**", -- 2796
	"!**/CMakeFiles/**" -- 2797
} -- 2791
local luaRuntimeModules -- 2799
do -- 2799
	local modules = { } -- 2800
	for name in pairs(_compilerRuntimeModules or { }) do -- 2801
		modules[#modules + 1] = name -- 2802
	end -- 2801
	local _list_0 = (_loveCompilerModules and _loveCompilerModules() or { }) -- 2803
	for _index_0 = 1, #_list_0 do -- 2803
		local name = _list_0[_index_0] -- 2803
		modules[#modules + 1] = name -- 2804
	end -- 2803
	table.sort(modules) -- 2805
	luaRuntimeModules = modules -- 2806
end -- 2799
HttpServer:post("/ts/runtime-modules", function() -- 2808
	return { -- 2808
		success = true, -- 2808
		luaRuntimeModules = luaRuntimeModules, -- 2808
		assetPath = Content.assetPath -- 2808
	} -- 2808
end) -- 2808
local compilerDeclarationRoot -- 2810
compilerDeclarationRoot = function() -- 2810
	local locale -- 2811
	if App.locale:match('^zh') then -- 2811
		locale = 'zh-Hans' -- 2811
	else -- 2811
		locale = 'en' -- 2811
	end -- 2811
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2812
end -- 2810
local compilerDefaultLib -- 2814
compilerDefaultLib = function() -- 2814
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2814
end -- 2814
local _anon_func_8 = function(file) -- 2851
	local _val_0 = Path:getExt(file) -- 2851
	return "ts" == _val_0 or "tsx" == _val_0 -- 2851
end -- 2851
local collectTSVirtualFiles -- 2816
collectTSVirtualFiles = function(sourceRoot) -- 2816
	local files = { } -- 2817
	local seen = { } -- 2818
	local loaded = { } -- 2819
	local sliceStarted = App.runningTime -- 2822
	local addFile -- 2823
	addFile = function(file, moduleName, virtualFile) -- 2823
		if moduleName == nil then -- 2823
			moduleName = nil -- 2823
		end -- 2823
		if virtualFile == nil then -- 2823
			virtualFile = nil -- 2823
		end -- 2823
		local targetFile = virtualFile or file -- 2824
		do -- 2825
			local entry = seen[targetFile] -- 2825
			if entry then -- 2825
				if moduleName and moduleName ~= "" then -- 2826
					entry.moduleName = moduleName -- 2826
				end -- 2826
				return -- 2827
			end -- 2825
		end -- 2825
		if App.runningTime - sliceStarted >= 0.004 then -- 2828
			sleep() -- 2829
			sliceStarted = App.runningTime -- 2830
		end -- 2828
		if loaded[file] == nil then -- 2831
			loaded[file] = Content:load(file) or false -- 2832
		end -- 2831
		local content = loaded[file] -- 2833
		if content then -- 2833
			local entry = { -- 2834
				file = targetFile, -- 2834
				content = content -- 2834
			} -- 2834
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2835
				entry.sourcePath = file -- 2835
			end -- 2835
			if moduleName and moduleName ~= "" then -- 2836
				entry.moduleName = moduleName -- 2836
			end -- 2836
			seen[targetFile] = entry -- 2837
			files[#files + 1] = entry -- 2838
		end -- 2833
	end -- 2823
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2839
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2840
		local builtinPrefix -- 2842
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2842
			builtinPrefix = "Script/" -- 2843
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2844
			builtinPrefix = "" -- 2845
		else -- 2847
			builtinPrefix = nil -- 2847
		end -- 2842
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2848
		for _index_0 = 1, #_list_0 do -- 2848
			local subFile = _list_0[_index_0] -- 2848
			local file = Path(sourceRoot, subFile) -- 2849
			local moduleName = nil -- 2850
			if builtinPrefix and _anon_func_8(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2851
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2852
				if relative then -- 2852
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2853
				end -- 2852
			end -- 2851
			addFile(file, moduleName) -- 2854
		end -- 2848
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2855
		if Content:isdir(libraryRoot) then -- 2856
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2857
			for _index_0 = 1, #_list_1 do -- 2857
				local subFile = _list_1[_index_0] -- 2857
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2858
			end -- 2857
		end -- 2856
	end -- 2839
	local _list_0 = { -- 2859
		"Dev", -- 2859
		"Tools" -- 2859
	} -- 2859
	for _index_0 = 1, #_list_0 do -- 2859
		local namespace = _list_0[_index_0] -- 2859
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2860
		if Content:isdir(builtinRoot) then -- 2861
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2862
			for _index_1 = 1, #_list_1 do -- 2862
				local subFile = _list_1[_index_1] -- 2862
				local file = Path(builtinRoot, subFile) -- 2863
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2864
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2865
			end -- 2862
		end -- 2861
	end -- 2859
	local declarationRoot = compilerDeclarationRoot() -- 2866
	local _list_1 = Content:getFiles(declarationRoot) -- 2867
	for _index_0 = 1, #_list_1 do -- 2867
		local file = _list_1[_index_0] -- 2867
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2868
			local fullPath = Path(declarationRoot, file) -- 2869
			local moduleName = Path:getName(Path:getName(file)) -- 2870
			addFile(fullPath, moduleName) -- 2871
		end -- 2868
	end -- 2867
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2872
	local lualibBundleTarget -- 2873
	if sourceRoot then -- 2873
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2873
	else -- 2873
		lualibBundleTarget = "lualib_bundle.lua" -- 2873
	end -- 2873
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2874
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2875
	local _list_2 = Content:getFiles(lualibRoot) -- 2876
	for _index_0 = 1, #_list_2 do -- 2876
		local file = _list_2[_index_0] -- 2876
		if Path:getExt(file) == "lua" then -- 2877
			local virtualFile -- 2878
			if sourceRoot then -- 2878
				virtualFile = Path(sourceRoot, "lualib", file) -- 2878
			else -- 2878
				virtualFile = Path("lualib", file) -- 2878
			end -- 2878
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2879
		end -- 2877
	end -- 2876
	return files -- 2880
end -- 2816
local supportsCompilerWebView -- 2882
supportsCompilerWebView = function() -- 2882
	local _val_0 = App.platform -- 2882
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2882
end -- 2882
local projectCompilerScriptRoot -- 2883
projectCompilerScriptRoot = function(sourceRoot) -- 2883
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2884
		return nil -- 2884
	end -- 2884
	return GetProjectScriptRoot(sourceRoot) -- 2885
end -- 2883
local _anon_func_9 = function(file) -- 2889
	local _val_0 = Path:getExt(file) -- 2889
	return "ts" == _val_0 or "tsx" == _val_0 -- 2889
end -- 2889
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2887
	do -- 2888
		local _type_0 = type(req) -- 2888
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2888
		if _tab_0 then -- 2888
			local file -- 2888
			do -- 2888
				local _obj_0 = req.body -- 2888
				local _type_1 = type(_obj_0) -- 2888
				if "table" == _type_1 or "userdata" == _type_1 then -- 2888
					file = _obj_0.file -- 2888
				end -- 2888
			end -- 2888
			if file ~= nil then -- 2888
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_9(file)) then -- 2889
					return invalidArguments -- 2889
				end -- 2889
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2890
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2891
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2892
					return invalidArguments -- 2892
				end -- 2892
				return { -- 2894
					success = true, -- 2894
					projectRoot = snapshotRoot, -- 2895
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2896
					files = collectTSVirtualFiles(snapshotRoot), -- 2897
					luaRuntimeModules = luaRuntimeModules, -- 2898
					assetPath = Content.assetPath, -- 2899
					defaultLibFileName = compilerDefaultLib() -- 2900
				} -- 2893
			end -- 2888
		end -- 2888
	end -- 2888
	return invalidArguments -- 2887
end) -- 2887
local webIDECompilerReady = false -- 2902
local webIDEConnectionGeneration = 0 -- 2903
local tsProbeId = 0 -- 2904
local probeWebIDECompiler -- 2906
probeWebIDECompiler = function(isCancelled) -- 2906
	if HttpServer.wsConnectionCount == 0 then -- 2907
		return false -- 2907
	end -- 2907
	tsProbeId = tsProbeId + 1 -- 2908
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2909
	local generation = webIDEConnectionGeneration -- 2910
	local done, ready = false, false -- 2911
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2912
	local listener = Node() -- 2913
	listener:gslot("AppWS", function(event) -- 2914
		if event.type == "Receive" then -- 2915
			local res = json.decode(event.msg) -- 2916
			if res then -- 2916
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2917
					responses = responses + 1 -- 2918
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2919
					done = ready or responses >= expectedResponses -- 2920
				end -- 2917
			end -- 2916
		end -- 2915
	end) -- 2914
	emit("AppWS", "Send", json.encode({ -- 2921
		name = "TranspileTSProbe", -- 2921
		id = requestId -- 2921
	})) -- 2921
	local deadline = App.runningTime + 5 -- 2922
	wait(function() -- 2923
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2923
	end) -- 2923
	listener:removeFromParent() -- 2924
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2925
	if generation == webIDEConnectionGeneration then -- 2926
		webIDECompilerReady = ready -- 2926
	end -- 2926
	return ready -- 2927
end -- 2906
local compilerConnectionListener = Node() -- 2929
compilerConnectionListener:addTo(Director.systemUI) -- 2931
local _anon_func_10 = function(event) -- 2933
	local _val_0 = event.type -- 2933
	return "Open" == _val_0 or "Close" == _val_0 -- 2933
end -- 2933
compilerConnectionListener:gslot("AppWS", function(event) -- 2932
	if _anon_func_10(event) then -- 2933
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2934
		webIDECompilerReady = false -- 2935
		if HttpServer.wsConnectionCount > 0 then -- 2936
			return thread(function() -- 2937
				return probeWebIDECompiler() -- 2937
			end) -- 2937
		end -- 2936
	end -- 2933
end) -- 2932
local _anon_func_11 = function(res) -- 3005
	if res.success then -- 3005
		return "tool" -- 3005
	else -- 3005
		return res.failureKind -- 3005
	end -- 3005
end -- 3005
local transpileTSFileWithWebIDE -- 2939
do -- 2939
	local tsBuildRequestId = 0 -- 2940
	local webIDECompilerJobs = { } -- 2941
	local snapshotIds = setmetatable({ }, { -- 2942
		__mode = "k" -- 2942
	}) -- 2942
	local previousSnapshot = nil -- 2943
	local packFiles -- 2944
	packFiles = function(files, base) -- 2944
		local contents, contentIds, entries = { }, { }, { } -- 2945
		for _index_0 = 1, #files do -- 2946
			local entry = files[_index_0] -- 2946
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2947
			if base and base[file] == content then -- 2948
				entries[#entries + 1] = { -- 2949
					file = file, -- 2949
					moduleName = moduleName, -- 2949
					sourcePath = sourcePath, -- 2949
					unchanged = true -- 2949
				} -- 2949
				goto _continue_0 -- 2950
			end -- 2948
			local index = contentIds[content] -- 2951
			if not index then -- 2952
				index = #contents + 1 -- 2953
				contents[index] = content -- 2954
				contentIds[content] = index -- 2955
			end -- 2952
			entries[#entries + 1] = { -- 2956
				file = file, -- 2956
				moduleName = moduleName, -- 2956
				sourcePath = sourcePath, -- 2956
				index = index -- 2956
			} -- 2956
			::_continue_0:: -- 2947
		end -- 2946
		return { -- 2957
			contents = contents, -- 2957
			entries = entries -- 2957
		} -- 2957
	end -- 2944
	HttpServer:post("/ts/compiler-job", function(req) -- 2959
		do -- 2960
			local _type_0 = type(req) -- 2960
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2960
			if _tab_0 then -- 2960
				local id -- 2960
				do -- 2960
					local _obj_0 = req.body -- 2960
					local _type_1 = type(_obj_0) -- 2960
					if "table" == _type_1 or "userdata" == _type_1 then -- 2960
						id = _obj_0.id -- 2960
					end -- 2960
				end -- 2960
				if id ~= nil then -- 2960
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2961
					if job then -- 2961
						if not (req.body.packed == true) then -- 2962
							return job -- 2962
						end -- 2962
						local response = { } -- 2963
						for key, value in pairs(job) do -- 2964
							if not (key == "files") then -- 2965
								response[key] = value -- 2965
							end -- 2965
						end -- 2964
						local base = nil -- 2966
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2967
							base = previousSnapshot -- 2968
						end -- 2967
						response.packedFiles = packFiles(job.files, base and base.files) -- 2969
						response.packedFiles.baseId = base and base.id -- 2970
						local byPath = { } -- 2971
						local _list_0 = job.files -- 2972
						for _index_0 = 1, #_list_0 do -- 2972
							local entry = _list_0[_index_0] -- 2972
							byPath[entry.file] = entry.content -- 2973
						end -- 2972
						previousSnapshot = { -- 2974
							id = snapshotIds[job.files], -- 2974
							root = job.projectRoot, -- 2974
							files = byPath -- 2974
						} -- 2974
						return response -- 2975
					end -- 2961
				end -- 2960
			end -- 2960
		end -- 2960
		return { -- 2959
			success = false, -- 2959
			message = "TypeScript compiler job expired" -- 2959
		} -- 2959
	end) -- 2959
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2976
		if not probeWebIDECompiler(isCancelled) then -- 2977
			if isCancelled and isCancelled() then -- 2978
				return { -- 2979
					success = false, -- 2979
					file = file, -- 2979
					message = "build canceled", -- 2979
					interrupted = true -- 2979
				} -- 2979
			end -- 2978
			return { -- 2980
				success = false, -- 2980
				file = file, -- 2980
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2980
				failureKind = "tool" -- 2980
			} -- 2980
		end -- 2977
		tsBuildRequestId = tsBuildRequestId + 1 -- 2981
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2982
		snapshotIds[files] = snapshotIds[files] or requestId -- 2983
		local done = false -- 2984
		local result = nil -- 2985
		local phase = "receiving the source snapshot" -- 2986
		local deadline = App.runningTime + 90 -- 2987
		webIDECompilerJobs[requestId] = { -- 2988
			success = true, -- 2988
			file = file, -- 2988
			content = content, -- 2988
			projectRoot = sourceRoot, -- 2988
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2988
			files = files, -- 2988
			luaRuntimeModules = luaRuntimeModules, -- 2988
			assetPath = Content.assetPath, -- 2988
			defaultLibFileName = compilerDefaultLib() -- 2988
		} -- 2988
		local _ <close> = setmetatable({ }, { -- 2989
			__close = function() -- 2989
				webIDECompilerJobs[requestId] = nil -- 2989
			end -- 2989
		}) -- 2989
		local listener = Node() -- 2990
		listener:gslot("AppWS", function(event) -- 2991
			if event.type == "Receive" then -- 2992
				local res = json.decode(event.msg) -- 2993
				if res then -- 2993
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2994
						phase = "compiling TypeScript" -- 2995
						deadline = App.runningTime + 30 -- 2996
					end -- 2994
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 2997
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2998
							local luaFile = Path:replaceExt(file, "lua") -- 2999
							if Content:save(luaFile, res.luaCode) then -- 3000
								result = { -- 3001
									success = true, -- 3001
									file = file -- 3001
								} -- 3001
							else -- 3003
								result = { -- 3003
									success = false, -- 3003
									file = file, -- 3003
									message = "failed to save " .. tostring(luaFile) -- 3003
								} -- 3003
							end -- 3000
						else -- 3005
							result = { -- 3005
								success = false, -- 3005
								file = file, -- 3005
								message = res.message or "Compiler returned no Lua output", -- 3005
								failureKind = _anon_func_11(res) -- 3005
							} -- 3005
						end -- 2998
						done = true -- 3006
					end -- 2997
				end -- 2993
			end -- 2992
		end) -- 2991
		emit("AppWS", "Send", json.encode({ -- 3007
			name = "TranspileTS", -- 3007
			id = requestId, -- 3007
			snapshotViaHttp = true, -- 3007
			snapshotId = snapshotIds[files], -- 3007
			file = file -- 3007
		})) -- 3007
		wait(function() -- 3008
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3008
		end) -- 3008
		listener:removeFromParent() -- 3009
		if not done then -- 3010
			webIDECompilerReady = false -- 3011
			if isCancelled and isCancelled() then -- 3012
				return { -- 3013
					success = false, -- 3013
					file = file, -- 3013
					message = "build canceled", -- 3013
					interrupted = true -- 3013
				} -- 3013
			end -- 3012
			local message -- 3014
			if HttpServer.wsConnectionCount == 0 then -- 3014
				message = "Web IDE disconnected during TypeScript build" -- 3015
			else -- 3017
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 3017
			end -- 3014
			return { -- 3018
				success = false, -- 3018
				file = file, -- 3018
				message = message, -- 3018
				failureKind = "tool" -- 3018
			} -- 3018
		end -- 3010
		return result -- 3019
	end -- 2976
end -- 2939
local compilerReadyTimeout <const> = 15 -- 3021
local compilerBuildTimeout <const> = 30 -- 3022
local compilerIdleCloseSeconds <const> = 8 -- 3023
local compilerReady = false -- 3024
local compilerRequested = false -- 3025
local compilerFailure = nil -- 3026
local compilerUsers = 0 -- 3027
local compilerCloseGeneration = 0 -- 3028
local compilerJobId = 0 -- 3029
local compilerJobs = { } -- 3030
local compilerResults = { } -- 3031
local compilerInFlight = { } -- 3032
HttpServer:post("/compiler/ready", function() -- 3034
	if not compilerRequested then -- 3035
		return { -- 3035
			success = false -- 3035
		} -- 3035
	end -- 3035
	compilerReady = true -- 3036
	return { -- 3037
		success = true -- 3037
	} -- 3037
end) -- 3034
HttpServer:post("/compiler/failure", function(req) -- 3039
	if not compilerRequested then -- 3040
		return { -- 3040
			success = false -- 3040
		} -- 3040
	end -- 3040
	do -- 3041
		local _type_0 = type(req) -- 3041
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3041
		if _tab_0 then -- 3041
			local message -- 3041
			do -- 3041
				local _obj_0 = req.body -- 3041
				local _type_1 = type(_obj_0) -- 3041
				if "table" == _type_1 or "userdata" == _type_1 then -- 3041
					message = _obj_0.message -- 3041
				end -- 3041
			end -- 3041
			if message ~= nil then -- 3041
				if type(message) == "string" then -- 3042
					compilerFailure = message -- 3043
					compilerReady = false -- 3044
					return { -- 3045
						success = true -- 3045
					} -- 3045
				end -- 3042
			end -- 3041
		end -- 3041
	end -- 3041
	return { -- 3039
		success = false -- 3039
	} -- 3039
end) -- 3039
HttpServer:postSchedule("/compiler/poll", function() -- 3047
	if not compilerRequested then -- 3048
		return { -- 3048
			success = false -- 3048
		} -- 3048
	end -- 3048
	compilerReady = true -- 3049
	local deadline = App.runningTime + 5 -- 3050
	wait(function() -- 3051
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3051
	end) -- 3051
	if not (compilerRequested and not compilerFailure) then -- 3052
		return { -- 3052
			success = false -- 3052
		} -- 3052
	end -- 3052
	local job = table.remove(compilerJobs, 1) -- 3053
	if job then -- 3054
		compilerInFlight[job.id] = true -- 3055
	end -- 3054
	return { -- 3056
		success = true, -- 3056
		job = job -- 3056
	} -- 3056
end) -- 3047
HttpServer:post("/compiler/result", function(req) -- 3058
	do -- 3059
		local _type_0 = type(req) -- 3059
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3059
		if _tab_0 then -- 3059
			local body = req.body -- 3059
			if body ~= nil then -- 3059
				local id = body.id -- 3060
				if not (id and compilerInFlight[id]) then -- 3061
					return { -- 3061
						success = false, -- 3061
						message = "invalid compiler job" -- 3061
					} -- 3061
				end -- 3061
				compilerInFlight[id] = nil -- 3062
				compilerResults[id] = body -- 3063
				return { -- 3064
					success = true -- 3064
				} -- 3064
			end -- 3059
		end -- 3059
	end -- 3059
	return { -- 3058
		success = false -- 3058
	} -- 3058
end) -- 3058
local acquireCompiler -- 3066
acquireCompiler = function() -- 3066
	compilerUsers = compilerUsers + 1 -- 3067
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3068
	if not compilerRequested then -- 3069
		compilerRequested = true -- 3070
		compilerReady = false -- 3071
		compilerFailure = nil -- 3072
		return emit("AppWebView", "/compiler.html", true) -- 3073
	end -- 3069
end -- 3066
local releaseCompiler -- 3075
releaseCompiler = function() -- 3075
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3076
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3077
	if not (compilerUsers == 0) then -- 3078
		return -- 3078
	end -- 3078
	local closeGeneration = compilerCloseGeneration -- 3079
	return thread(function() -- 3080
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3081
		wait(function() -- 3082
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3083
		end) -- 3082
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3088
			compilerRequested = false -- 3089
			compilerReady = false -- 3090
			return emit("AppWebView", "/compiler.html", false) -- 3091
		end -- 3088
	end) -- 3080
end -- 3075
local removeCompilerJob -- 3093
removeCompilerJob = function(id) -- 3093
	for index = #compilerJobs, 1, -1 do -- 3094
		if compilerJobs[index].id == id then -- 3095
			table.remove(compilerJobs, index) -- 3096
		end -- 3095
	end -- 3094
	compilerInFlight[id] = nil -- 3097
	compilerResults[id] = nil -- 3098
end -- 3093
local transpileTSFileWithCompiler -- 3100
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3100
	acquireCompiler() -- 3101
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3102
	wait(function() -- 3103
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3103
	end) -- 3103
	if not compilerReady then -- 3104
		releaseCompiler() -- 3105
		if isCancelled and isCancelled() then -- 3106
			return { -- 3107
				success = false, -- 3107
				file = file, -- 3107
				message = "build canceled", -- 3107
				interrupted = true -- 3107
			} -- 3107
		end -- 3106
		return { -- 3108
			success = false, -- 3108
			file = file, -- 3108
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3108
			failureKind = "tool" -- 3108
		} -- 3108
	end -- 3104
	compilerJobId = compilerJobId + 1 -- 3109
	local jobId = compilerJobId -- 3110
	compilerJobs[#compilerJobs + 1] = { -- 3112
		id = jobId, -- 3112
		file = file, -- 3113
		content = content, -- 3114
		projectRoot = sourceRoot, -- 3115
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3116
		files = files, -- 3117
		luaRuntimeModules = luaRuntimeModules, -- 3118
		assetPath = Content.assetPath, -- 3119
		defaultLibFileName = compilerDefaultLib() -- 3120
	} -- 3111
	local deadline = App.runningTime + compilerBuildTimeout -- 3121
	wait(function() -- 3122
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3122
	end) -- 3122
	local response = compilerResults[jobId] -- 3123
	removeCompilerJob(jobId) -- 3124
	releaseCompiler() -- 3125
	if not response then -- 3126
		if isCancelled and isCancelled() then -- 3127
			return { -- 3128
				success = false, -- 3128
				file = file, -- 3128
				message = "build canceled", -- 3128
				interrupted = true -- 3128
			} -- 3128
		end -- 3127
		return { -- 3129
			success = false, -- 3129
			file = file, -- 3129
			message = compilerFailure or "TypeScript transpile timed out", -- 3129
			failureKind = "tool" -- 3129
		} -- 3129
	end -- 3126
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3130
		local luaFile = Path:replaceExt(file, "lua") -- 3131
		if Content:save(luaFile, response.luaCode) then -- 3132
			return { -- 3133
				success = true, -- 3133
				file = file -- 3133
			} -- 3133
		end -- 3132
		return { -- 3134
			success = false, -- 3134
			file = file, -- 3134
			message = "failed to save " .. tostring(luaFile) -- 3134
		} -- 3134
	end -- 3130
	return { -- 3135
		success = false, -- 3135
		file = file, -- 3135
		message = response.message or "TypeScript transpile failed" -- 3135
	} -- 3135
end -- 3100
local compilerFailureListener = Node() -- 3137
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3138
	compilerFailure = message -- 3139
	compilerReady = false -- 3140
end) -- 3138
local transpileTSFile -- 3142
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3142
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3143
	files = files or collectTSVirtualFiles(sourceRoot) -- 3144
	if HttpServer.wsConnectionCount > 0 then -- 3145
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3146
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3147
			return result -- 3147
		end -- 3147
		webIDECompilerReady = false -- 3148
	end -- 3145
	if supportsCompilerWebView() then -- 3149
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3150
	end -- 3149
	return { -- 3151
		success = false, -- 3151
		file = file, -- 3151
		message = "Web IDE compiler not connected", -- 3151
		failureKind = "tool" -- 3151
	} -- 3151
end -- 3142
local buildTypeScriptFiles -- 3153
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3153
	local messages = { } -- 3154
	local recordResult -- 3155
	recordResult = function(result) -- 3155
		messages[#messages + 1] = result -- 3156
		if onResult then -- 3157
			return onResult(result) -- 3157
		end -- 3157
	end -- 3155
	local fileData = { } -- 3158
	for _index_0 = 1, #files do -- 3159
		local file = files[_index_0] -- 3159
		if "d" == Path:getExt(Path:getName(file)) then -- 3160
			goto _continue_0 -- 3160
		end -- 3160
		local content = Content:load(file) -- 3161
		if content then -- 3161
			if content:match("^%s*<%?xml") then -- 3162
				goto _continue_0 -- 3162
			end -- 3162
			fileData[file] = content -- 3163
			emit("AppWS", "Send", json.encode({ -- 3164
				name = "UpdateFile", -- 3164
				file = file, -- 3164
				exists = true, -- 3164
				content = content, -- 3164
				projectRoot = sourceRoot -- 3164
			})) -- 3164
		else -- 3166
			recordResult({ -- 3166
				success = false, -- 3166
				file = file, -- 3166
				message = "failed to read file" -- 3166
			}) -- 3166
		end -- 3161
		::_continue_0:: -- 3160
	end -- 3159
	if next(fileData) then -- 3167
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3168
		for file, content in pairs(fileData) do -- 3169
			if isCancelled and isCancelled() then -- 3170
				break -- 3170
			end -- 3170
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3171
		end -- 3169
	end -- 3167
	return messages -- 3172
end -- 3153
local _anon_func_12 = function(message, title) -- 3181
	if message then -- 3181
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3181
	else -- 3181
		return "Failed to build " .. tostring(title) -- 3181
	end -- 3181
end -- 3181
local logTypeScriptBuildResult -- 3174
logTypeScriptBuildResult = function(result) -- 3174
	local file = result.file -- 3175
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3176
	if result.success then -- 3177
		return Log("Info", "Built " .. tostring(title)) -- 3178
	else -- 3180
		local message = result.message -- 3180
		return Log("Error", _anon_func_12(message, title)) -- 3181
	end -- 3177
end -- 3174
local buildTypeScriptBatchWithLog -- 3183
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3183
	if #files == 0 then -- 3184
		return { } -- 3184
	end -- 3184
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3185
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3186
end -- 3183
local _anon_func_13 = function(getProjectDirFromFile, isDir, path) -- 3200
	if isDir then -- 3200
		return path -- 3200
	else -- 3200
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3200
	end -- 3200
end -- 3200
local _anon_func_14 = function(path) -- 3203
	local _val_0 = Path:getExt(path) -- 3203
	return "ts" == _val_0 or "tsx" == _val_0 -- 3203
end -- 3203
local _anon_func_15 = function(file) -- 3208
	local _val_0 = Path:getExt(file) -- 3208
	return "ts" == _val_0 or "tsx" == _val_0 -- 3208
end -- 3208
local _anon_func_16 = function(file) -- 3214
	local _val_0 = Path:getExt(file) -- 3214
	return "ts" == _val_0 or "tsx" == _val_0 -- 3214
end -- 3214
HttpServer:postSchedule("/ts/build", function(req) -- 3188
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3189
	local buildSucceeded = false -- 3190
	local _ <close> = setmetatable({ }, { -- 3191
		__close = function() -- 3191
			return finishUpdate(buildSucceeded) -- 3191
		end -- 3191
	}) -- 3191
	do -- 3192
		local _type_0 = type(req) -- 3192
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3192
		if _tab_0 then -- 3192
			local path -- 3192
			do -- 3192
				local _obj_0 = req.body -- 3192
				local _type_1 = type(_obj_0) -- 3192
				if "table" == _type_1 or "userdata" == _type_1 then -- 3192
					path = _obj_0.path -- 3192
				end -- 3192
			end -- 3192
			if path ~= nil then -- 3192
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3193
					return { -- 3194
						success = false, -- 3194
						message = "Web IDE not connected" -- 3194
					} -- 3194
				end -- 3193
				local projectRoot = req.body.projectRoot -- 3195
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3196
				if not Content:exist(path) then -- 3197
					return { -- 3198
						success = false, -- 3198
						message = "path not existed" -- 3198
					} -- 3198
				end -- 3197
				local isDir = Content:isdir(path) -- 3199
				sourceRoot = sourceRoot or _anon_func_13(getProjectDirFromFile, isDir, path) -- 3200
				local messages = { } -- 3201
				if not isDir then -- 3202
					if not (_anon_func_14(path)) then -- 3203
						return { -- 3203
							success = false, -- 3203
							message = "expecting a TypeScript file" -- 3203
						} -- 3203
					end -- 3203
					messages = buildTypeScriptFiles({ -- 3204
						path -- 3204
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3204
				else -- 3205
					local selected = req.body.files -- 3205
					if selected then -- 3205
						if not (type(selected) == "table") then -- 3206
							return { -- 3206
								success = false, -- 3206
								message = "invalid TypeScript targets" -- 3206
							} -- 3206
						end -- 3206
						for _index_0 = 1, #selected do -- 3207
							local file = selected[_index_0] -- 3207
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_15(file)) then -- 3208
								return { -- 3209
									success = false, -- 3209
									message = "TypeScript target must be inside the build directory" -- 3209
								} -- 3209
							end -- 3208
						end -- 3207
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3210
					else -- 3212
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3212
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3213
							"!**/.*/**" -- 3213
						}) -- 3213
						for _index_0 = 1, #_list_0 do -- 3213
							local unit = _list_0[_index_0] -- 3213
							local files -- 3214
							do -- 3214
								local _accum_0 = { } -- 3214
								local _len_0 = 1 -- 3214
								local _list_1 = unit.files -- 3214
								for _index_1 = 1, #_list_1 do -- 3214
									local file = _list_1[_index_1] -- 3214
									if _anon_func_16(file) then -- 3214
										_accum_0[_len_0] = file -- 3214
										_len_0 = _len_0 + 1 -- 3214
									end -- 3214
								end -- 3214
								files = _accum_0 -- 3214
							end -- 3214
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3215
							for _index_1 = 1, #_list_1 do -- 3215
								local result = _list_1[_index_1] -- 3215
								messages[#messages + 1] = result -- 3216
							end -- 3215
						end -- 3213
					end -- 3205
				end -- 3202
				local success = true -- 3217
				for _index_0 = 1, #messages do -- 3218
					local item = messages[_index_0] -- 3218
					if not item.success then -- 3219
						success = false -- 3220
					end -- 3219
				end -- 3218
				local message = nil -- 3221
				if not success then -- 3222
					message = "TypeScript compilation failed" -- 3222
				end -- 3222
				buildSucceeded = success -- 3223
				return { -- 3224
					success = success, -- 3224
					messages = messages, -- 3224
					message = message -- 3224
				} -- 3224
			end -- 3192
		end -- 3192
	end -- 3192
	return { -- 3188
		success = false -- 3188
	} -- 3188
end) -- 3188
HttpServer:post("/download", function(req) -- 3226
	do -- 3227
		local _type_0 = type(req) -- 3227
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3227
		if _tab_0 then -- 3227
			local url -- 3227
			do -- 3227
				local _obj_0 = req.body -- 3227
				local _type_1 = type(_obj_0) -- 3227
				if "table" == _type_1 or "userdata" == _type_1 then -- 3227
					url = _obj_0.url -- 3227
				end -- 3227
			end -- 3227
			local target -- 3227
			do -- 3227
				local _obj_0 = req.body -- 3227
				local _type_1 = type(_obj_0) -- 3227
				if "table" == _type_1 or "userdata" == _type_1 then -- 3227
					target = _obj_0.target -- 3227
				end -- 3227
			end -- 3227
			if url ~= nil and target ~= nil then -- 3227
				local Entry = require("Script.Dev.Entry") -- 3228
				Entry.downloadFile(url, target) -- 3229
				return { -- 3230
					success = true -- 3230
				} -- 3230
			end -- 3227
		end -- 3227
	end -- 3227
	return { -- 3226
		success = false -- 3226
	} -- 3226
end) -- 3226
local isDesktopPlatform -- 3232
isDesktopPlatform = function() -- 3232
	local _val_0 = App.platform -- 3233
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3233
end -- 3232
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3235
local nativeIDEListener = Node() -- 3236
nativeIDEListener:addTo(Director.systemUI) -- 3237
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3238
	nativeIDEState, nativeIDEMessage = state, message -- 3239
end) -- 3238
local _anon_func_17 = function() -- 3242
	local _val_0 = App.platform -- 3242
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3242
end -- 3242
HttpServer:post("/ide", function(req) -- 3241
	if not (_anon_func_17()) then -- 3242
		return { -- 3242
			success = false, -- 3242
			message = "Native IDE is unavailable" -- 3242
		} -- 3242
	end -- 3242
	if not App.webIDEEnabled then -- 3243
		return { -- 3243
			success = false, -- 3243
			message = "Embedded Web IDE is disabled" -- 3243
		} -- 3243
	end -- 3243
	do -- 3244
		local _type_0 = type(req) -- 3244
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3244
		if _tab_0 then -- 3244
			local action -- 3244
			do -- 3244
				local _obj_0 = req.body -- 3244
				local _type_1 = type(_obj_0) -- 3244
				if "table" == _type_1 or "userdata" == _type_1 then -- 3244
					action = _obj_0.action -- 3244
				end -- 3244
			end -- 3244
			if action ~= nil then -- 3244
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3245
					emit("AppWebView", "/ide/" .. action, true) -- 3246
					return { -- 3247
						success = true -- 3247
					} -- 3247
				end -- 3245
			end -- 3244
		end -- 3244
	end -- 3244
	return { -- 3241
		success = false, -- 3241
		message = "invalid IDE action" -- 3241
	} -- 3241
end) -- 3241
local _anon_func_18 = function() -- 3263
	local _val_0 = App.platform -- 3263
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3263
end -- 3263
local getServerStatus -- 3249
getServerStatus = function() -- 3249
	local Entry = require("Script.Dev.Entry") -- 3250
	local running = Entry.getCurrentEntryStatus() -- 3251
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3252
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3253
	return { -- 3255
		success = true, -- 3255
		platform = App.platform, -- 3256
		locale = App.locale, -- 3257
		version = App.version, -- 3258
		url = "http://localhost:8866", -- 3259
		wsConnectionCount = wsConnectionCount, -- 3260
		webIDEConnected = wsConnectionCount > 0, -- 3261
		nativeIDE = { -- 3263
			supported = _anon_func_18(), -- 3263
			enabled = App.webIDEEnabled, -- 3264
			state = nativeIDEState, -- 3265
			message = nativeIDEMessage -- 3266
		}, -- 3262
		typescriptCompiler = { -- 3268
			webIDEReady = webIDECompilerReady, -- 3268
			webIDEGeneration = webIDEConnectionGeneration, -- 3269
			embeddedSupported = supportsCompilerWebView(), -- 3270
			embeddedRequested = compilerRequested, -- 3271
			embeddedReady = compilerReady, -- 3272
			users = compilerUsers, -- 3273
			queuedJobs = #compilerJobs, -- 3274
			failure = compilerFailure -- 3275
		}, -- 3267
		assetPath = Content.assetPath, -- 3276
		writablePath = Content.writablePath, -- 3277
		appPath = Content.appPath, -- 3278
		waTemplateReady = waTemplateReady, -- 3279
		running = running -- 3280
	} -- 3254
end -- 3249
HttpServer:post("/status", function() -- 3283
	return getServerStatus() -- 3284
end) -- 3283
HttpServer:postSchedule("/doctor/fix", function(req) -- 3286
	do -- 3287
		local _type_0 = type(req) -- 3287
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3287
		if _tab_0 then -- 3287
			local openWebIDE -- 3287
			do -- 3287
				local _obj_0 = req.body -- 3287
				local _type_1 = type(_obj_0) -- 3287
				if "table" == _type_1 or "userdata" == _type_1 then -- 3287
					openWebIDE = _obj_0.openWebIDE -- 3287
				end -- 3287
			end -- 3287
			if openWebIDE ~= nil then -- 3287
				if not openWebIDE then -- 3288
					return { -- 3289
						success = false, -- 3289
						message = "nothing to fix" -- 3289
					} -- 3289
				end -- 3288
				local status = getServerStatus() -- 3290
				if status.webIDEConnected then -- 3291
					return { -- 3292
						success = true, -- 3292
						fixed = false, -- 3292
						message = "Web IDE already connected.", -- 3292
						status = status -- 3292
					} -- 3292
				end -- 3291
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3293
				if waitSeconds > 0 then -- 3294
					local deadline = os.time() + waitSeconds -- 3295
					repeat -- 3296
						sleep(0.2) -- 3297
						status = getServerStatus() -- 3298
						if status.webIDEConnected then -- 3299
							return { -- 3300
								success = true, -- 3300
								fixed = false, -- 3300
								reconnected = true, -- 3300
								message = "Web IDE reconnected.", -- 3300
								status = status -- 3300
							} -- 3300
						end -- 3299
					until os.time() >= deadline -- 3296
				end -- 3294
				if not isDesktopPlatform() then -- 3302
					return { -- 3303
						success = false, -- 3303
						message = "opening Web IDE is only supported on desktop platforms", -- 3303
						status = status -- 3303
					} -- 3303
				end -- 3302
				local url = "http://localhost:8866" -- 3304
				App:openURL(url) -- 3305
				status.openedURL = url -- 3306
				return { -- 3307
					success = true, -- 3307
					fixed = true, -- 3307
					message = "Opened Web IDE in the local browser.", -- 3307
					url = url, -- 3307
					status = status -- 3307
				} -- 3307
			end -- 3287
		end -- 3287
	end -- 3287
	return { -- 3286
		success = false, -- 3286
		message = "invalid call" -- 3286
	} -- 3286
end) -- 3286
local status = { } -- 3309
_module_0 = status -- 3310
status.transpileTSFile = transpileTSFile -- 3312
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3313
HttpServer:post("/build/plan", function(req) -- 3315
	do -- 3316
		local _type_0 = type(req) -- 3316
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3316
		if _tab_0 then -- 3316
			local path -- 3316
			do -- 3316
				local _obj_0 = req.body -- 3316
				local _type_1 = type(_obj_0) -- 3316
				if "table" == _type_1 or "userdata" == _type_1 then -- 3316
					path = _obj_0.path -- 3316
				end -- 3316
			end -- 3316
			if path ~= nil then -- 3316
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3317
					return invalidArguments -- 3317
				end -- 3317
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3318
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3319
				do -- 3320
					local _exp_0 = req.body.mode -- 3320
					if "editor" == _exp_0 then -- 3321
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3322
							return invalidArguments -- 3322
						end -- 3322
						return { -- 3323
							success = true, -- 3323
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3323
						} -- 3323
					elseif "cli" == _exp_0 then -- 3324
						return { -- 3325
							success = true, -- 3325
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3325
								"!**/API/**", -- 3325
								"!**/build/**", -- 3325
								"!**/dist/**", -- 3325
								"!**/target/**", -- 3325
								"!**/vendor/**" -- 3325
							}) -- 3325
						} -- 3325
					end -- 3320
				end -- 3320
				return { -- 3326
					success = true, -- 3326
					units = BuildPlan.planDirectoryBuild(path, project) -- 3326
				} -- 3326
			end -- 3316
		end -- 3316
	end -- 3316
	return invalidArguments -- 3315
end) -- 3315
HttpServer:postSchedule("/godot/project", function(req) -- 3329
	do -- 3330
		local _type_0 = type(req) -- 3330
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3330
		if _tab_0 then -- 3330
			local path -- 3330
			do -- 3330
				local _obj_0 = req.body -- 3330
				local _type_1 = type(_obj_0) -- 3330
				if "table" == _type_1 or "userdata" == _type_1 then -- 3330
					path = _obj_0.path -- 3330
				end -- 3330
			end -- 3330
			if path ~= nil then -- 3330
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3331
					return invalidArguments -- 3331
				end -- 3331
				local releaseAgent = AgentHost.acquire() -- 3332
				local _ <close> = setmetatable({ }, { -- 3333
					__close = function() -- 3333
						return releaseAgent() -- 3333
					end -- 3333
				}) -- 3333
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3334
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3335
				if not project then -- 3336
					return { -- 3336
						success = true, -- 3336
						found = false -- 3336
					} -- 3336
				end -- 3336
				if not (req.body.build == true) then -- 3337
					return { -- 3337
						success = true, -- 3337
						found = true, -- 3337
						projectRoot = project -- 3337
					} -- 3337
				end -- 3337
				local result -- 3338
				local promise = GodotBuild.buildGodotProject(project) -- 3339
				local onFulfilled -- 3340
				onFulfilled = function(_, value) -- 3340
					result = value -- 3341
				end -- 3340
				local onRejected -- 3342
				onRejected = function(_, err) -- 3342
					result = { -- 3343
						success = false, -- 3343
						message = tostring(err) -- 3343
					} -- 3343
				end -- 3342
				promise["then"](promise, onFulfilled, onRejected) -- 3344
				wait(function() -- 3345
					return result ~= nil -- 3345
				end) -- 3345
				result.found = true -- 3346
				result.projectRoot = project -- 3347
				return result -- 3348
			end -- 3330
		end -- 3330
	end -- 3330
	return invalidArguments -- 3329
end) -- 3329
status.buildAsync = function(path, projectRoot) -- 3350
	if projectRoot == nil then -- 3350
		projectRoot = nil -- 3350
	end -- 3350
	if not Content:exist(path) then -- 3351
		return { -- 3352
			success = false, -- 3352
			file = path, -- 3352
			message = "file not existed" -- 3352
		} -- 3352
	end -- 3351
	do -- 3353
		local _exp_0 = Path:getExt(path) -- 3353
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3353
			if '' == Path:getExt(Path:getName(path)) then -- 3354
				local content = Content:loadAsync(path) -- 3355
				if content then -- 3355
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3356
					if resultCodes then -- 3357
						return { -- 3358
							success = true, -- 3358
							file = path -- 3358
						} -- 3358
					else -- 3360
						return { -- 3360
							success = false, -- 3360
							file = path, -- 3360
							message = err -- 3360
						} -- 3360
					end -- 3357
				end -- 3355
			end -- 3354
		elseif "lua" == _exp_0 then -- 3361
			local content = Content:loadAsync(path) -- 3362
			if content then -- 3362
				do -- 3363
					local isTIC80 = CheckTIC80Code(content) -- 3363
					if isTIC80 then -- 3363
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3364
					end -- 3363
				end -- 3363
				local success, info -- 3365
				do -- 3365
					local _obj_0 = luaCheck(path, content) -- 3365
					success, info = _obj_0.success, _obj_0.info -- 3365
				end -- 3365
				if success then -- 3366
					return { -- 3367
						success = true, -- 3367
						file = path -- 3367
					} -- 3367
				elseif info and #info > 0 then -- 3368
					local messages = { } -- 3369
					for _index_0 = 1, #info do -- 3370
						local _des_0 = info[_index_0] -- 3370
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3370
						local lineText = "" -- 3371
						if line then -- 3372
							local currentLine = 1 -- 3373
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3374
								if currentLine == line then -- 3375
									lineText = text -- 3376
									break -- 3377
								end -- 3375
								currentLine = currentLine + 1 -- 3378
							end -- 3374
						end -- 3372
						if line then -- 3379
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3380
						else -- 3382
							messages[#messages + 1] = message -- 3382
						end -- 3379
					end -- 3370
					return { -- 3383
						success = false, -- 3383
						file = path, -- 3383
						message = table.concat(messages, "\n") -- 3383
					} -- 3383
				else -- 3385
					return { -- 3385
						success = false, -- 3385
						file = path, -- 3385
						message = "lua check failed" -- 3385
					} -- 3385
				end -- 3366
			end -- 3362
		elseif "yarn" == _exp_0 then -- 3386
			local content = Content:loadAsync(path) -- 3387
			if content then -- 3387
				local res, _, err = yarncompile(content, true) -- 3388
				if res then -- 3388
					return { -- 3389
						success = true, -- 3389
						file = path -- 3389
					} -- 3389
				else -- 3391
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3391
					local lineText = "" -- 3392
					if line then -- 3393
						local currentLine = 1 -- 3394
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3395
							if currentLine == line then -- 3396
								lineText = text -- 3397
								break -- 3398
							end -- 3396
							currentLine = currentLine + 1 -- 3399
						end -- 3395
					end -- 3393
					if node ~= "" then -- 3400
						node = "node: " .. tostring(node) .. ", " -- 3401
					else -- 3402
						node = "" -- 3402
					end -- 3400
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3403
					return { -- 3404
						success = false, -- 3404
						file = path, -- 3404
						message = message -- 3404
					} -- 3404
				end -- 3388
			end -- 3387
		end -- 3353
	end -- 3353
	return { -- 3405
		success = false, -- 3405
		file = path, -- 3405
		message = "invalid file to build" -- 3405
	} -- 3405
end -- 3350
HttpServer:postSchedule("/git/commit-files", function(req) -- 3407
	do -- 3408
		local _type_0 = type(req) -- 3408
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3408
		if _tab_0 then -- 3408
			local body = req.body -- 3408
			if body ~= nil then -- 3408
				local repoPath, commit = body.repoPath, body.commit -- 3409
				if gitInvalidRepoPath(repoPath) then -- 3410
					return { -- 3410
						success = false, -- 3410
						message = "invalid repoPath" -- 3410
					} -- 3410
				end -- 3410
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3411
					return { -- 3411
						success = false, -- 3411
						message = "invalid commit" -- 3411
					} -- 3411
				end -- 3411
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3412
				if not res.success then -- 3413
					return res -- 3413
				end -- 3413
				return { -- 3414
					success = true, -- 3414
					status = res.status, -- 3414
					data = res.status and res.status.data -- 3414
				} -- 3414
			end -- 3408
		end -- 3408
	end -- 3408
	return invalidArguments -- 3407
end) -- 3407
Director.systemScheduler:schedule(once(function() -- 3418
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3419
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3420
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3421
		local storedAsset -- 3424
		storedAsset = function(file) -- 3424
			if Content:exist(file) then -- 3425
				return Content:load(file) -- 3426
			elseif Content:exist(file .. ".gz") then -- 3427
				return Content:load(file .. ".gz") -- 3428
			else -- 3429
				return "" -- 3429
			end -- 3425
		end -- 3424
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3430
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3431
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3432
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3433
		local readyContent = table.concat({ -- 3435
			App.version, -- 3435
			storedAsset(doraWeb), -- 3436
			storedAsset(heavyAssets), -- 3437
			storedAsset(runtimeIndex), -- 3438
			storedAsset(compilerIndex), -- 3439
			storedAsset(manifest) -- 3440
		}, "\n") -- 3434
		local needReload -- 3442
		if Content:exist(doraReady) then -- 3442
			needReload = readyContent ~= Content:load(doraReady) -- 3443
		else -- 3444
			needReload = true -- 3444
		end -- 3442
		if needReload then -- 3445
			Content:remove(Path(Content.appPath, ".www")) -- 3446
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3447
			Content:save(doraReady, readyContent) -- 3451
			print("Dora Dora is ready!") -- 3452
		end -- 3445
	end -- 3421
	if App.platform == "Emscripten" then -- 3453
		status.url = nil -- 3454
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3455
	end -- 3453
	HttpServer:clearStaticCacheControls() -- 3456
	HttpServer:setStaticCacheControl("no-cache") -- 3457
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3458
	if HttpServer:start(8866) then -- 3462
		local localIP = HttpServer.localIP -- 3463
		if localIP == "" then -- 3464
			localIP = "localhost" -- 3464
		end -- 3464
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3465
		return HttpServer:startWS(8868) -- 3466
	else -- 3468
		status.url = nil -- 3468
		return print("8866 Port not available!") -- 3469
	end -- 3462
end)) -- 3418
nativeExportFormats = function(root, cli) -- 3471
	if App.platform == "Web" then -- 3472
		return nil -- 3472
	end -- 3472
	root = Path(root, "") -- 3473
	local relative = relativeToRoot(root, Content.writablePath) -- 3474
	if relative == "" then -- 3475
		return nil -- 3476
	end -- 3475
	if relative then -- 3477
		for part in relative:gmatch("[^/\\]+") do -- 3479
			if part:sub(1, 1) == "." then -- 3480
				return nil -- 3480
			end -- 3480
		end -- 3479
	elseif not cli then -- 3481
		return nil -- 3482
	end -- 3477
	return { -- 3483
		"windows", -- 3483
		"android" -- 3483
	} -- 3483
end -- 3471
nativeExportInfo = function(projectRoot) -- 3485
	local formats = nativeExportFormats(projectRoot) -- 3486
	local legacy -- 3487
	if formats then -- 3487
		local _exp_0 = App.platform -- 3488
		if "Windows" == _exp_0 then -- 3489
			legacy = "windows" -- 3489
		elseif "Android" == _exp_0 then -- 3490
			legacy = "android" -- 3490
		end -- 3488
	end -- 3487
	return { -- 3491
		success = true, -- 3491
		found = true, -- 3491
		projectRoot = projectRoot, -- 3491
		title = Path:getFilename(projectRoot), -- 3491
		nativeExports = formats, -- 3491
		nativeExport = legacy, -- 3491
		androidExportOnDevice = App.platform == "Android" -- 3491
	} -- 3491
end -- 3485
local nativeExporting = false -- 3494
local exportTemplateJobs = { } -- 3495
local _anon_func_19 = function(format, formats) -- 3502
	for _index_0 = 1, #formats do -- 3502
		if formats[_index_0] == format then -- 3502
			return true -- 3502
		end -- 3502
	end -- 3502
	return false -- 3502
end -- 3502
local _anon_func_20 = function() -- 3504
	local _val_0 = App.platform -- 3504
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3504
end -- 3504
local _anon_func_21 = function(file) -- 3514
	local _val_0 = Path:getExt(file) -- 3514
	return "lua" == _val_0 or "yue" == _val_0 or "tl" == _val_0 or "xml" == _val_0 or "wasm" == _val_0 -- 3514
end -- 3514
local exportGame -- 3497
exportGame = function(req, signing, job) -- 3497
	do -- 3498
		local _type_0 = type(req) -- 3498
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3498
		if _tab_0 then -- 3498
			local path -- 3498
			do -- 3498
				local _obj_0 = req.body -- 3498
				local _type_1 = type(_obj_0) -- 3498
				if "table" == _type_1 or "userdata" == _type_1 then -- 3498
					path = _obj_0.path -- 3498
				end -- 3498
			end -- 3498
			local format -- 3498
			do -- 3498
				local _obj_0 = req.body -- 3498
				local _type_1 = type(_obj_0) -- 3498
				if "table" == _type_1 or "userdata" == _type_1 then -- 3498
					format = _obj_0.format -- 3498
				end -- 3498
			end -- 3498
			if path ~= nil and format ~= nil then -- 3498
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3499
					return invalidArguments -- 3499
				end -- 3499
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3500
				local web -- 3501
				web = ("html" == format or "http" == format) -- 3501
				if not (formats and (web or (#formats > 0 and _anon_func_19(format, formats))) and isProjectRootDir(path)) then -- 3502
					return invalidArguments -- 3502
				end -- 3502
				if signing then -- 3503
					if not (format == "android" and _anon_func_20()) then -- 3504
						return invalidArguments -- 3504
					end -- 3504
					local android = req.body.android -- 3505
					if not (type(android) == "table" and type(android.game) == "table") then -- 3506
						return invalidArguments -- 3506
					end -- 3506
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3507
						return invalidArguments -- 3507
					end -- 3507
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3508
						return invalidArguments -- 3508
					end -- 3508
				elseif format == "android" and App.platform ~= "Android" then -- 3509
					return { -- 3510
						success = false, -- 3510
						message = "Use the local APK signing endpoint" -- 3510
					} -- 3510
				end -- 3503
				local zh = App.locale:match("^zh") -- 3511
				local entry -- 3512
				local _list_0 = Content:getFiles(path) -- 3513
				for _index_0 = 1, #_list_0 do -- 3513
					local file = _list_0[_index_0] -- 3513
					if Path:getName(file):lower() == "init" and _anon_func_21(file) then -- 3514
						entry = Path(path, Path:replaceExt(file, "")) -- 3515
						break -- 3516
					end -- 3514
				end -- 3513
				if not entry then -- 3517
					return { -- 3518
						success = false, -- 3518
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3518
					} -- 3518
				end -- 3517
				local template -- 3519
				if job then -- 3520
					template = { -- 3522
						chooseSource = function(target, message) -- 3522
							job.target = target -- 3523
							job.attempt = (job.attempt or 0) + 1 -- 3524
							job.message = message -- 3525
							job.source = nil -- 3526
							job.progress = 0 -- 3527
							local expires = App.runningTime + 180 -- 3528
							wait(function() -- 3529
								return job.source or job.canceled or App.runningTime >= expires -- 3529
							end) -- 3529
							if not (job.source or job.canceled) then -- 3530
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3531
							end -- 3530
							return job.source -- 3532
						end, -- 3522
						onProgress = function(status) -- 3533
							job.progress = status.progress -- 3534
							if status.progress >= 1 then -- 3535
								job.target = nil -- 3535
							end -- 3535
						end -- 3533
					} -- 3521
				end -- 3520
				local title = Path:getFilename(path) -- 3537
				local exporter = require("Script.Dev.NativeGameExport") -- 3538
				if format == "android" and not signing then -- 3539
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3540
					if ok then -- 3541
						return { -- 3541
							success = true -- 3541
						} -- 3541
					end -- 3541
					return { -- 3542
						success = false, -- 3542
						canceled = job and job.canceled, -- 3542
						message = tostring(result) -- 3542
					} -- 3542
				end -- 3539
				local newId = require("dora.new_game_id") -- 3543
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3544
				if not Content:mkdir(destination) then -- 3545
					return { -- 3546
						success = false, -- 3546
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3546
					} -- 3546
				end -- 3545
				local ok, result = pcall(function() -- 3547
					if format == "windows" then -- 3548
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3549
						return { -- 3550
							success = true, -- 3550
							archive = archive -- 3550
						} -- 3550
					end -- 3548
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3551
					return { -- 3552
						success = true, -- 3552
						archive = archive, -- 3552
						signingKey = signingKey -- 3552
					} -- 3552
				end) -- 3547
				if ok then -- 3553
					return result -- 3553
				end -- 3553
				Content:remove(destination) -- 3554
				return { -- 3555
					success = false, -- 3555
					canceled = job and job.canceled, -- 3555
					message = tostring(result) -- 3555
				} -- 3555
			end -- 3498
		end -- 3498
	end -- 3498
	return invalidArguments -- 3556
end -- 3497
local releaseExportJob -- 3558
releaseExportJob = function(job, removeArchive) -- 3558
	exportTemplateJobs[job.id] = nil -- 3559
	if removeArchive and job.result.archive then -- 3560
		Content:remove(Path:getPath(job.result.archive)) -- 3561
	end -- 3560
	job.result = nil -- 3562
end -- 3558
local handleNativeExport -- 3564
handleNativeExport = function(req, signing) -- 3564
	if signing == nil then -- 3564
		signing = false -- 3564
	end -- 3564
	local body = req.body -- 3565
	if not (type(body) == "table") then -- 3566
		return invalidArguments -- 3566
	end -- 3566
	local id = body.templateJob -- 3567
	if id ~= nil then -- 3568
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3569
			return invalidArguments -- 3569
		end -- 3569
	end -- 3568
	do -- 3570
		local action = body.templateAction -- 3570
		if action then -- 3570
			local job = exportTemplateJobs[id] -- 3571
			if not (job and job.signing == signing) then -- 3572
				return invalidArguments -- 3572
			end -- 3572
			if action == "status" then -- 3573
				local result = job.result -- 3574
				if result then -- 3574
					if body.retainResult == true then -- 3575
						if not job.read then -- 3577
							job.read = true -- 3578
							job.expires = App.runningTime + 21 * 60 -- 3579
						end -- 3577
					else -- 3581
						releaseExportJob(job, false) -- 3582
					end -- 3575
					return { -- 3583
						success = true, -- 3583
						result = result, -- 3583
						retained = body.retainResult == true -- 3583
					} -- 3583
				end -- 3574
			elseif action == "finish" then -- 3584
				if not (job.result and job.read) then -- 3585
					return invalidArguments -- 3585
				end -- 3585
				releaseExportJob(job, true) -- 3586
				return { -- 3587
					success = true -- 3587
				} -- 3587
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3588
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3589
					return invalidArguments -- 3589
				end -- 3589
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3590
					return invalidArguments -- 3590
				end -- 3590
				if action == "cancel" then -- 3591
					job.canceled = true -- 3592
				else -- 3594
					job.source = action -- 3594
					job.message = nil -- 3595
				end -- 3591
			else -- 3597
				return invalidArguments -- 3597
			end -- 3573
			return { -- 3598
				success = true, -- 3598
				target = job.target, -- 3598
				source = job.source, -- 3598
				progress = job.progress, -- 3598
				canceled = job.canceled, -- 3598
				attempt = job.attempt, -- 3598
				message = job.message -- 3598
			} -- 3598
		end -- 3570
	end -- 3570
	do -- 3599
		local existing = exportTemplateJobs[id] -- 3599
		if existing then -- 3599
			if not (existing.signing == signing) then -- 3600
				return invalidArguments -- 3600
			end -- 3600
			return { -- 3601
				success = true, -- 3601
				pending = true -- 3601
			} -- 3601
		end -- 3599
	end -- 3599
	if nativeExporting then -- 3602
		local zh = App.locale:match("^zh") -- 3603
		return { -- 3604
			success = false, -- 3604
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3604
		} -- 3604
	end -- 3602
	nativeExporting = true -- 3605
	if not id then -- 3606
		local _ <close> = setmetatable({ }, { -- 3607
			__close = function() -- 3607
				nativeExporting = false -- 3607
			end -- 3607
		}) -- 3607
		return exportGame(req, signing) -- 3608
	end -- 3606
	local job = { -- 3609
		id = id, -- 3609
		signing = signing -- 3609
	} -- 3609
	exportTemplateJobs[id] = job -- 3610
	Director.systemScheduler:schedule(once(function() -- 3613
		local ok, result = pcall(exportGame, req, signing, job) -- 3614
		req = nil -- 3615
		job.result = ok and result or { -- 3616
			success = false, -- 3616
			message = tostring(result) -- 3616
		} -- 3616
		result = nil -- 3617
		nativeExporting = false -- 3618
		job.expires = App.runningTime + 120 -- 3619
		while exportTemplateJobs[id] == job do -- 3620
			local remaining = job.expires - App.runningTime -- 3621
			if remaining <= 0 then -- 3622
				releaseExportJob(job, true) -- 3623
				break -- 3624
			end -- 3622
			sleep(remaining) -- 3625
		end -- 3620
	end)) -- 3613
	return { -- 3626
		success = true, -- 3626
		pending = true -- 3626
	} -- 3626
end -- 3564
HttpServer:postSchedule("/native-game/export", function(req) -- 3628
	return handleNativeExport(req) -- 3628
end) -- 3628
HttpServer:postSchedule("/native-game/sign", function(req) -- 3629
	return handleNativeExport(req, true) -- 3629
end) -- 3629
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3631
return _module_0 -- 1
