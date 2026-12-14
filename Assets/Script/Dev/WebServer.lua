-- [yue]: Script\Dev\WebServer.yue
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
local yue <const> = yue -- 10
local load <const> = load -- 10
local teal <const> = teal -- 10
local setmetatable <const> = setmetatable -- 10
local xml <const> = xml -- 10
local ipairs <const> = ipairs -- 10
local thread <const> = thread -- 10
local sleep <const> = sleep -- 10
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
HttpServer:post("/agent/session/list", function(req) -- 785
	do -- 786
		local _type_0 = type(req) -- 786
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 786
		if _tab_0 then -- 786
			local projectRoot -- 786
			do -- 786
				local _obj_0 = req.body -- 786
				local _type_1 = type(_obj_0) -- 786
				if "table" == _type_1 or "userdata" == _type_1 then -- 786
					projectRoot = _obj_0.projectRoot -- 786
				end -- 786
			end -- 786
			if projectRoot ~= nil then -- 786
				return AgentSession.listSessions(projectRoot) -- 787
			end -- 786
		end -- 786
	end -- 786
	return invalidArguments -- 785
end) -- 785
HttpServer:post("/agent/session/create-sub", function(req) -- 789
	do -- 790
		local _type_0 = type(req) -- 790
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 790
		if _tab_0 then -- 790
			local parentSessionId -- 790
			do -- 790
				local _obj_0 = req.body -- 790
				local _type_1 = type(_obj_0) -- 790
				if "table" == _type_1 or "userdata" == _type_1 then -- 790
					parentSessionId = _obj_0.parentSessionId -- 790
				end -- 790
			end -- 790
			local title -- 790
			do -- 790
				local _obj_0 = req.body -- 790
				local _type_1 = type(_obj_0) -- 790
				if "table" == _type_1 or "userdata" == _type_1 then -- 790
					title = _obj_0.title -- 790
				end -- 790
			end -- 790
			if parentSessionId ~= nil and title ~= nil then -- 790
				return AgentSession.createSubSession(parentSessionId, title) -- 791
			end -- 790
		end -- 790
	end -- 790
	return invalidArguments -- 789
end) -- 789
HttpServer:post("/agent/session/get", function(req) -- 793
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
				return AgentSession.getSession(sessionId) -- 795
			end -- 794
		end -- 794
	end -- 794
	return invalidArguments -- 793
end) -- 793
HttpServer:post("/agent/vision/asset", function(req) -- 797
	do -- 798
		local _type_0 = type(req) -- 798
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 798
		if _tab_0 then -- 798
			local sessionId -- 798
			do -- 798
				local _obj_0 = req.body -- 798
				local _type_1 = type(_obj_0) -- 798
				if "table" == _type_1 or "userdata" == _type_1 then -- 798
					sessionId = _obj_0.sessionId -- 798
				end -- 798
			end -- 798
			local path -- 798
			do -- 798
				local _obj_0 = req.body -- 798
				local _type_1 = type(_obj_0) -- 798
				if "table" == _type_1 or "userdata" == _type_1 then -- 798
					path = _obj_0.path -- 798
				end -- 798
			end -- 798
			if sessionId ~= nil and path ~= nil then -- 798
				return AgentVisionAssets.getSessionVisionImageFromPath(sessionId, path) -- 799
			end -- 798
		end -- 798
	end -- 798
	return invalidArguments -- 797
end) -- 797
HttpServer:post("/agent/session/mode", function(req) -- 801
	do -- 802
		local _type_0 = type(req) -- 802
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 802
		if _tab_0 then -- 802
			local sessionId -- 802
			do -- 802
				local _obj_0 = req.body -- 802
				local _type_1 = type(_obj_0) -- 802
				if "table" == _type_1 or "userdata" == _type_1 then -- 802
					sessionId = _obj_0.sessionId -- 802
				end -- 802
			end -- 802
			local workMode -- 802
			do -- 802
				local _obj_0 = req.body -- 802
				local _type_1 = type(_obj_0) -- 802
				if "table" == _type_1 or "userdata" == _type_1 then -- 802
					workMode = _obj_0.workMode -- 802
				end -- 802
			end -- 802
			if sessionId ~= nil and workMode ~= nil then -- 802
				return AgentSession.setWorkMode(sessionId, workMode) -- 803
			end -- 802
		end -- 802
	end -- 802
	return invalidArguments -- 801
end) -- 801
HttpServer:post("/agent/session/send", function(req) -- 805
	do -- 806
		local _type_0 = type(req) -- 806
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 806
		if _tab_0 then -- 806
			local sessionId -- 806
			do -- 806
				local _obj_0 = req.body -- 806
				local _type_1 = type(_obj_0) -- 806
				if "table" == _type_1 or "userdata" == _type_1 then -- 806
					sessionId = _obj_0.sessionId -- 806
				end -- 806
			end -- 806
			local prompt -- 806
			do -- 806
				local _obj_0 = req.body -- 806
				local _type_1 = type(_obj_0) -- 806
				if "table" == _type_1 or "userdata" == _type_1 then -- 806
					prompt = _obj_0.prompt -- 806
				end -- 806
			end -- 806
			if sessionId ~= nil and prompt ~= nil then -- 806
				return AgentSession.sendPrompt(sessionId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId, nil, nil, req.body.submission) -- 807
			end -- 806
		end -- 806
	end -- 806
	return invalidArguments -- 805
end) -- 805
HttpServer:post("/agent/session/send-local", function(req) -- 809
	do -- 810
		local _type_0 = type(req) -- 810
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 810
		if _tab_0 then -- 810
			local sessionId -- 810
			do -- 810
				local _obj_0 = req.body -- 810
				local _type_1 = type(_obj_0) -- 810
				if "table" == _type_1 or "userdata" == _type_1 then -- 810
					sessionId = _obj_0.sessionId -- 810
				end -- 810
			end -- 810
			local prompt -- 810
			do -- 810
				local _obj_0 = req.body -- 810
				local _type_1 = type(_obj_0) -- 810
				if "table" == _type_1 or "userdata" == _type_1 then -- 810
					prompt = _obj_0.prompt -- 810
				end -- 810
			end -- 810
			local localAgentConfigId -- 810
			do -- 810
				local _obj_0 = req.body -- 810
				local _type_1 = type(_obj_0) -- 810
				if "table" == _type_1 or "userdata" == _type_1 then -- 810
					localAgentConfigId = _obj_0.localAgentConfigId -- 810
				end -- 810
			end -- 810
			if sessionId ~= nil and prompt ~= nil and localAgentConfigId ~= nil then -- 810
				return AgentSession.sendLocalPrompt(sessionId, prompt, localAgentConfigId, req.body.submission) -- 811
			end -- 810
		end -- 810
	end -- 810
	return invalidArguments -- 809
end) -- 809
HttpServer:post("/agent/session/local/new", function(req) -- 813
	do -- 814
		local _type_0 = type(req) -- 814
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 814
		if _tab_0 then -- 814
			local sessionId -- 814
			do -- 814
				local _obj_0 = req.body -- 814
				local _type_1 = type(_obj_0) -- 814
				if "table" == _type_1 or "userdata" == _type_1 then -- 814
					sessionId = _obj_0.sessionId -- 814
				end -- 814
			end -- 814
			if sessionId ~= nil then -- 814
				return AgentLocalAgent.abandonSession(sessionId) -- 815
			end -- 814
		end -- 814
	end -- 814
	return invalidArguments -- 813
end) -- 813
HttpServer:post("/agent/session/local/info", function(req) -- 817
	do -- 818
		local _type_0 = type(req) -- 818
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 818
		if _tab_0 then -- 818
			local sessionId -- 818
			do -- 818
				local _obj_0 = req.body -- 818
				local _type_1 = type(_obj_0) -- 818
				if "table" == _type_1 or "userdata" == _type_1 then -- 818
					sessionId = _obj_0.sessionId -- 818
				end -- 818
			end -- 818
			if sessionId ~= nil then -- 818
				local info = AgentLocalAgent.getSessionInfo(sessionId) -- 819
				return { -- 820
					success = true, -- 820
					info = info -- 820
				} -- 820
			end -- 818
		end -- 818
	end -- 818
	return invalidArguments -- 817
end) -- 817
HttpServer:post("/agent/session/continue", function(req) -- 822
	do -- 823
		local _type_0 = type(req) -- 823
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 823
		if _tab_0 then -- 823
			local sessionId -- 823
			do -- 823
				local _obj_0 = req.body -- 823
				local _type_1 = type(_obj_0) -- 823
				if "table" == _type_1 or "userdata" == _type_1 then -- 823
					sessionId = _obj_0.sessionId -- 823
				end -- 823
			end -- 823
			if sessionId ~= nil then -- 823
				return AgentSession.continuePrompt(sessionId, req.body.disabledAgentTools, req.body.llmConfigId) -- 824
			end -- 823
		end -- 823
	end -- 823
	return invalidArguments -- 822
end) -- 822
HttpServer:post("/agent/session/finish-handoff", function(req) -- 826
	do -- 827
		local _type_0 = type(req) -- 827
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 827
		if _tab_0 then -- 827
			local sessionId -- 827
			do -- 827
				local _obj_0 = req.body -- 827
				local _type_1 = type(_obj_0) -- 827
				if "table" == _type_1 or "userdata" == _type_1 then -- 827
					sessionId = _obj_0.sessionId -- 827
				end -- 827
			end -- 827
			if sessionId ~= nil then -- 827
				return AgentSession.finishSubSessionHandoff(sessionId, req.body.llmConfigId) -- 828
			end -- 827
		end -- 827
	end -- 827
	return invalidArguments -- 826
end) -- 826
HttpServer:post("/agent/session/resend", function(req) -- 830
	do -- 831
		local _type_0 = type(req) -- 831
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 831
		if _tab_0 then -- 831
			local sessionId -- 831
			do -- 831
				local _obj_0 = req.body -- 831
				local _type_1 = type(_obj_0) -- 831
				if "table" == _type_1 or "userdata" == _type_1 then -- 831
					sessionId = _obj_0.sessionId -- 831
				end -- 831
			end -- 831
			local messageId -- 831
			do -- 831
				local _obj_0 = req.body -- 831
				local _type_1 = type(_obj_0) -- 831
				if "table" == _type_1 or "userdata" == _type_1 then -- 831
					messageId = _obj_0.messageId -- 831
				end -- 831
			end -- 831
			local prompt -- 831
			do -- 831
				local _obj_0 = req.body -- 831
				local _type_1 = type(_obj_0) -- 831
				if "table" == _type_1 or "userdata" == _type_1 then -- 831
					prompt = _obj_0.prompt -- 831
				end -- 831
			end -- 831
			if sessionId ~= nil and messageId ~= nil and prompt ~= nil then -- 831
				return AgentSession.resendPrompt(sessionId, messageId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId) -- 832
			end -- 831
		end -- 831
	end -- 831
	return invalidArguments -- 830
end) -- 830
HttpServer:post("/agent/session/questionnaire/respond", function(req) -- 834
	do -- 835
		local _type_0 = type(req) -- 835
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 835
		if _tab_0 then -- 835
			local sessionId -- 835
			do -- 835
				local _obj_0 = req.body -- 835
				local _type_1 = type(_obj_0) -- 835
				if "table" == _type_1 or "userdata" == _type_1 then -- 835
					sessionId = _obj_0.sessionId -- 835
				end -- 835
			end -- 835
			local questionnaireId -- 835
			do -- 835
				local _obj_0 = req.body -- 835
				local _type_1 = type(_obj_0) -- 835
				if "table" == _type_1 or "userdata" == _type_1 then -- 835
					questionnaireId = _obj_0.questionnaireId -- 835
				end -- 835
			end -- 835
			local answers -- 835
			do -- 835
				local _obj_0 = req.body -- 835
				local _type_1 = type(_obj_0) -- 835
				if "table" == _type_1 or "userdata" == _type_1 then -- 835
					answers = _obj_0.answers -- 835
				end -- 835
			end -- 835
			if sessionId ~= nil and questionnaireId ~= nil and answers ~= nil then -- 835
				return AgentSession.respondQuestionnaire(sessionId, questionnaireId, answers, req.body.llmConfigId) -- 836
			end -- 835
		end -- 835
	end -- 835
	return invalidArguments -- 834
end) -- 834
HttpServer:post("/agent/session/questionnaire/cancel", function(req) -- 838
	do -- 839
		local _type_0 = type(req) -- 839
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 839
		if _tab_0 then -- 839
			local sessionId -- 839
			do -- 839
				local _obj_0 = req.body -- 839
				local _type_1 = type(_obj_0) -- 839
				if "table" == _type_1 or "userdata" == _type_1 then -- 839
					sessionId = _obj_0.sessionId -- 839
				end -- 839
			end -- 839
			local questionnaireId -- 839
			do -- 839
				local _obj_0 = req.body -- 839
				local _type_1 = type(_obj_0) -- 839
				if "table" == _type_1 or "userdata" == _type_1 then -- 839
					questionnaireId = _obj_0.questionnaireId -- 839
				end -- 839
			end -- 839
			if sessionId ~= nil and questionnaireId ~= nil then -- 839
				return AgentSession.cancelQuestionnaire(sessionId, questionnaireId, req.body.llmConfigId) -- 840
			end -- 839
		end -- 839
	end -- 839
	return invalidArguments -- 838
end) -- 838
HttpServer:post("/agent/task/status", function(req) -- 842
	do -- 843
		local _type_0 = type(req) -- 843
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 843
		if _tab_0 then -- 843
			local sessionId -- 843
			do -- 843
				local _obj_0 = req.body -- 843
				local _type_1 = type(_obj_0) -- 843
				if "table" == _type_1 or "userdata" == _type_1 then -- 843
					sessionId = _obj_0.sessionId -- 843
				end -- 843
			end -- 843
			if sessionId ~= nil then -- 843
				local res = AgentSession.getSession(sessionId) -- 844
				if not res.success then -- 845
					return res -- 845
				end -- 845
				local taskId = res.session.currentTaskId -- 846
				local checkpoints -- 847
				if taskId then -- 847
					checkpoints = AgentTools.listCheckpoints(taskId) -- 847
				else -- 847
					checkpoints = { } -- 847
				end -- 847
				return { -- 849
					success = true, -- 849
					session = res.session, -- 850
					relatedSessions = res.relatedSessions, -- 851
					spawnInfo = res.spawnInfo, -- 852
					messages = res.messages, -- 853
					steps = res.steps, -- 854
					checkpoints = checkpoints, -- 855
					pendingQuestionnaire = res.pendingQuestionnaire, -- 856
					hasActivePlan = res.hasActivePlan -- 857
				} -- 848
			end -- 843
		end -- 843
	end -- 843
	return invalidArguments -- 842
end) -- 842
HttpServer:post("/agent/task/running", function() -- 859
	local res = AgentSession.listRunningSessions() -- 860
	if res.success and #res.sessions == 0 then -- 861
		res.sessions = nil -- 862
	end -- 861
	return res -- 863
end) -- 859
HttpServer:post("/agent/task/stop", function(req) -- 865
	do -- 866
		local _type_0 = type(req) -- 866
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 866
		if _tab_0 then -- 866
			local sessionId -- 866
			do -- 866
				local _obj_0 = req.body -- 866
				local _type_1 = type(_obj_0) -- 866
				if "table" == _type_1 or "userdata" == _type_1 then -- 866
					sessionId = _obj_0.sessionId -- 866
				end -- 866
			end -- 866
			if sessionId ~= nil then -- 866
				return AgentSession.stopSessionTask(sessionId) -- 867
			end -- 866
		end -- 866
	end -- 866
	return invalidArguments -- 865
end) -- 865
HttpServer:post("/agent/checkpoint/list", function(req) -- 869
	do -- 870
		local _type_0 = type(req) -- 870
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 870
		if _tab_0 then -- 870
			local taskId -- 870
			do -- 870
				local _obj_0 = req.body -- 870
				local _type_1 = type(_obj_0) -- 870
				if "table" == _type_1 or "userdata" == _type_1 then -- 870
					taskId = _obj_0.taskId -- 870
				end -- 870
			end -- 870
			local sessionId -- 870
			do -- 870
				local _obj_0 = req.body -- 870
				local _type_1 = type(_obj_0) -- 870
				if "table" == _type_1 or "userdata" == _type_1 then -- 870
					sessionId = _obj_0.sessionId -- 870
				end -- 870
			end -- 870
			if sessionId ~= nil then -- 870
				if not taskId and sessionId then -- 871
					taskId = AgentSession.getCurrentTaskId(sessionId) -- 872
				end -- 871
				if not taskId then -- 873
					return { -- 873
						success = false, -- 873
						message = "task not found" -- 873
					} -- 873
				end -- 873
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 874
				if not access.success then -- 875
					return access -- 875
				end -- 875
				return { -- 877
					success = true, -- 877
					taskId = taskId, -- 878
					checkpoints = AgentTools.listCheckpoints(taskId) -- 879
				} -- 876
			end -- 870
		end -- 870
	end -- 870
	return invalidArguments -- 869
end) -- 869
HttpServer:post("/agent/checkpoint/diff", function(req) -- 881
	do -- 882
		local _type_0 = type(req) -- 882
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 882
		if _tab_0 then -- 882
			local sessionId -- 882
			do -- 882
				local _obj_0 = req.body -- 882
				local _type_1 = type(_obj_0) -- 882
				if "table" == _type_1 or "userdata" == _type_1 then -- 882
					sessionId = _obj_0.sessionId -- 882
				end -- 882
			end -- 882
			local checkpointId -- 882
			do -- 882
				local _obj_0 = req.body -- 882
				local _type_1 = type(_obj_0) -- 882
				if "table" == _type_1 or "userdata" == _type_1 then -- 882
					checkpointId = _obj_0.checkpointId -- 882
				end -- 882
			end -- 882
			if sessionId ~= nil and checkpointId ~= nil then -- 882
				if not (checkpointId > 0) then -- 883
					return { -- 883
						success = false, -- 883
						message = "invalid checkpointId" -- 883
					} -- 883
				end -- 883
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 884
				if not access.success then -- 885
					return access -- 885
				end -- 885
				return AgentTools.getCheckpointDiff(checkpointId) -- 886
			end -- 882
		end -- 882
	end -- 882
	return invalidArguments -- 881
end) -- 881
HttpServer:post("/agent/task/diff", function(req) -- 888
	do -- 889
		local _type_0 = type(req) -- 889
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 889
		if _tab_0 then -- 889
			local sessionId -- 889
			do -- 889
				local _obj_0 = req.body -- 889
				local _type_1 = type(_obj_0) -- 889
				if "table" == _type_1 or "userdata" == _type_1 then -- 889
					sessionId = _obj_0.sessionId -- 889
				end -- 889
			end -- 889
			local taskId -- 889
			do -- 889
				local _obj_0 = req.body -- 889
				local _type_1 = type(_obj_0) -- 889
				if "table" == _type_1 or "userdata" == _type_1 then -- 889
					taskId = _obj_0.taskId -- 889
				end -- 889
			end -- 889
			if sessionId ~= nil and taskId ~= nil then -- 889
				if not (taskId > 0) then -- 890
					return { -- 890
						success = false, -- 890
						message = "invalid taskId" -- 890
					} -- 890
				end -- 890
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 891
				if not access.success then -- 892
					return access -- 892
				end -- 892
				return AgentTools.getTaskChangeSetDiff(taskId) -- 893
			end -- 889
		end -- 889
	end -- 889
	return invalidArguments -- 888
end) -- 888
HttpServer:post("/agent/checkpoint/rollback", function(req) -- 895
	do -- 896
		local _type_0 = type(req) -- 896
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 896
		if _tab_0 then -- 896
			local sessionId -- 896
			do -- 896
				local _obj_0 = req.body -- 896
				local _type_1 = type(_obj_0) -- 896
				if "table" == _type_1 or "userdata" == _type_1 then -- 896
					sessionId = _obj_0.sessionId -- 896
				end -- 896
			end -- 896
			local checkpointId -- 896
			do -- 896
				local _obj_0 = req.body -- 896
				local _type_1 = type(_obj_0) -- 896
				if "table" == _type_1 or "userdata" == _type_1 then -- 896
					checkpointId = _obj_0.checkpointId -- 896
				end -- 896
			end -- 896
			if sessionId ~= nil and checkpointId ~= nil then -- 896
				if not (checkpointId > 0) then -- 897
					return { -- 897
						success = false, -- 897
						message = "invalid checkpointId" -- 897
					} -- 897
				end -- 897
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 898
				if not access.success then -- 899
					return access -- 899
				end -- 899
				local rollbackRes = AgentTools.rollbackCheckpoint(checkpointId, access.session.projectRoot) -- 900
				if not rollbackRes.success then -- 901
					return rollbackRes -- 901
				end -- 901
				return { -- 903
					success = true, -- 903
					checkpointId = rollbackRes.checkpointId -- 904
				} -- 902
			end -- 896
		end -- 896
	end -- 896
	return invalidArguments -- 895
end) -- 895
HttpServer:post("/agent/task/rollback", function(req) -- 906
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
				local rollbackRes = AgentTools.rollbackTaskChangeSet(taskId, access.session.projectRoot) -- 911
				if not rollbackRes.success then -- 912
					return rollbackRes -- 912
				end -- 912
				return { -- 914
					success = true, -- 914
					taskId = rollbackRes.taskId, -- 915
					checkpointId = rollbackRes.checkpointId, -- 916
					checkpointCount = rollbackRes.checkpointCount -- 917
				} -- 913
			end -- 907
		end -- 907
	end -- 907
	return invalidArguments -- 906
end) -- 906
local getSearchPath -- 919
getSearchPath = function(file) -- 919
	do -- 920
		local dir = getProjectDirFromFile(file) -- 920
		if dir then -- 920
			return Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 921
		end -- 920
	end -- 920
	return "" -- 919
end -- 919
local getSearchFolders -- 923
getSearchFolders = function(file) -- 923
	do -- 924
		local dir = getProjectDirFromFile(file) -- 924
		if dir then -- 924
			return { -- 926
				Path(dir, "Script"), -- 926
				dir -- 927
			} -- 925
		end -- 924
	end -- 924
	return { } -- 923
end -- 923
local disabledCheckForLua = { -- 930
	"incompatible number of returns", -- 930
	"unknown", -- 931
	"cannot index", -- 932
	"module not found", -- 933
	"don't know how to resolve", -- 934
	"ContainerItem", -- 935
	"cannot resolve a type", -- 936
	"invalid key", -- 937
	"inconsistent index type", -- 938
	"cannot use operator", -- 939
	"attempting ipairs loop", -- 940
	"expects record or nominal", -- 941
	"variable is not being assigned", -- 942
	"<invalid type>", -- 943
	"<any type>", -- 944
	"using the '#' operator", -- 945
	"can't match a record", -- 946
	"redeclaration of variable", -- 947
	"cannot apply pairs", -- 948
	"not a function", -- 949
	"to%-be%-closed" -- 950
} -- 929
local yueCheck -- 952
yueCheck = function(file, content, lax) -- 952
	local isTIC80, tic80APIs = CheckTIC80Code(content) -- 953
	if isTIC80 then -- 954
		content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 955
	end -- 954
	local searchPath = getSearchPath(file) -- 956
	local checkResult, luaCodes = yue.checkAsync(content, searchPath, lax) -- 957
	local info = { } -- 958
	local globals = { } -- 959
	for _index_0 = 1, #checkResult do -- 960
		local _des_0 = checkResult[_index_0] -- 960
		local t, msg, line, col = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 960
		if "error" == t then -- 961
			info[#info + 1] = { -- 962
				"syntax", -- 962
				file, -- 962
				line, -- 962
				col, -- 962
				msg -- 962
			} -- 962
		elseif "global" == t then -- 963
			globals[#globals + 1] = { -- 964
				msg, -- 964
				line, -- 964
				col -- 964
			} -- 964
		end -- 961
	end -- 960
	if luaCodes then -- 965
		local success, lintResult = LintYueGlobals(luaCodes, globals, false) -- 966
		if success then -- 967
			luaCodes = luaCodes:gsub("%s*local%s*_ENV%s*=%s*Dora%([^%)]-%)[^\n\r]+[\n\r%s]*", "\n") -- 968
			if not (lintResult == "") then -- 969
				lintResult = lintResult .. "\n" -- 969
			end -- 969
			luaCodes = "-- [yue]: " .. tostring(file) .. "\n" .. tostring(lintResult) .. luaCodes -- 970
		else -- 971
			for _index_0 = 1, #lintResult do -- 971
				local _des_0 = lintResult[_index_0] -- 971
				local name, line, col = _des_0[1], _des_0[2], _des_0[3] -- 971
				if isTIC80 and tic80APIs[name] then -- 972
					goto _continue_0 -- 972
				end -- 972
				info[#info + 1] = { -- 973
					"syntax", -- 973
					file, -- 973
					line, -- 973
					col, -- 973
					"invalid global variable" -- 973
				} -- 973
				::_continue_0:: -- 972
			end -- 971
		end -- 967
	end -- 965
	return luaCodes, info -- 974
end -- 952
local luaCheck -- 976
luaCheck = function(file, content) -- 976
	local res, err = load(content, "check") -- 977
	if not res then -- 978
		local line, msg = err:match(".*:(%d+):%s*(.*)") -- 979
		return { -- 980
			success = false, -- 980
			info = { -- 980
				{ -- 980
					"syntax", -- 980
					file, -- 980
					tonumber(line), -- 980
					0, -- 980
					msg -- 980
				} -- 980
			} -- 980
		} -- 980
	end -- 978
	local success, info = teal.checkAsync(content, file, true, "") -- 981
	if info then -- 982
		do -- 983
			local _accum_0 = { } -- 983
			local _len_0 = 1 -- 983
			for _index_0 = 1, #info do -- 983
				local item = info[_index_0] -- 983
				local useCheck = true -- 984
				if item[1] == "global" and "string" == type(item[5]) and item[5]:match("^cannot create global variable '__TS__") then -- 987
					goto _continue_0 -- 987
				end -- 987
				if item[1] ~= "global" and not item[5]:match("unused") then -- 988
					for _index_1 = 1, #disabledCheckForLua do -- 989
						local check = disabledCheckForLua[_index_1] -- 989
						if item[5]:match(check) then -- 990
							useCheck = false -- 991
						end -- 990
					end -- 989
				end -- 988
				if not useCheck then -- 992
					goto _continue_0 -- 992
				end -- 992
				do -- 993
					local _exp_0 = item[1] -- 993
					if "global" == _exp_0 then -- 994
						item[1] = "syntax" -- 995
					elseif "type" == _exp_0 then -- 996
						item[1] = "warning" -- 997
					elseif "parsing" == _exp_0 or "syntax" == _exp_0 then -- 998
						goto _continue_0 -- 999
					end -- 993
				end -- 993
				_accum_0[_len_0] = item -- 1000
				_len_0 = _len_0 + 1 -- 984
				::_continue_0:: -- 984
			end -- 983
			info = _accum_0 -- 983
		end -- 983
		local hasHardError = false -- 1005
		for _index_0 = 1, #info do -- 1006
			local item = info[_index_0] -- 1006
			if item[1] ~= "warning" then -- 1007
				hasHardError = true -- 1008
				break -- 1009
			end -- 1007
		end -- 1006
		if not hasHardError then -- 1010
			info = nil -- 1011
			success = true -- 1012
		end -- 1010
	end -- 982
	return { -- 1013
		success = success, -- 1013
		info = info -- 1013
	} -- 1013
end -- 976
local luaCheckWithLineInfo -- 1015
luaCheckWithLineInfo = function(file, luaCodes) -- 1015
	local res = luaCheck(file, luaCodes) -- 1016
	local info = { } -- 1017
	if not res.success then -- 1018
		local current = 1 -- 1019
		local lastLine = 1 -- 1020
		local lineMap = { } -- 1021
		for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1022
			local num = lineCode:match("--%s*(%d+)%s*$") -- 1023
			if num then -- 1024
				lastLine = tonumber(num) -- 1025
			end -- 1024
			lineMap[current] = lastLine -- 1026
			current = current + 1 -- 1027
		end -- 1022
		local _list_0 = res.info -- 1028
		for _index_0 = 1, #_list_0 do -- 1028
			local item = _list_0[_index_0] -- 1028
			item[3] = lineMap[item[3]] or 0 -- 1029
			item[4] = 0 -- 1030
			info[#info + 1] = item -- 1031
		end -- 1028
		return false, info -- 1032
	end -- 1018
	return true, info -- 1033
end -- 1015
local getCompiledYueLine -- 1035
getCompiledYueLine = function(content, line, row, file, lax) -- 1035
	local luaCodes = yueCheck(file, content, lax) -- 1036
	if not luaCodes then -- 1037
		return nil -- 1037
	end -- 1037
	local current = 1 -- 1038
	local lastLine = 1 -- 1039
	local targetLine = line:gsub("::", "\\"):gsub(":", "="):gsub("\\", ":"):match("[%w_%.:]+$") -- 1040
	local targetRow = nil -- 1041
	local lineMap = { } -- 1042
	for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1043
		local num = lineCode:match("--%s*(%d+)%s*$") -- 1044
		if num then -- 1045
			lastLine = tonumber(num) -- 1045
		end -- 1045
		lineMap[current] = lastLine -- 1046
		if row <= lastLine and not targetRow then -- 1047
			targetRow = current -- 1048
			break -- 1049
		end -- 1047
		current = current + 1 -- 1050
	end -- 1043
	targetRow = current -- 1051
	if targetLine and targetRow then -- 1052
		return luaCodes, targetLine, targetRow, lineMap -- 1053
	else -- 1055
		return nil -- 1055
	end -- 1052
end -- 1035
local godotCheckAsync -- 1057
godotCheckAsync = function(file, content, coalesce) -- 1057
	if coalesce == nil then -- 1057
		coalesce = true -- 1057
	end -- 1057
	if not (type(file) == "string" and Content:isAbsolutePath(file) and type(content) == "string") then -- 1058
		return { -- 1058
			success = false, -- 1058
			info = { -- 1058
				{ -- 1058
					"syntax", -- 1058
					tostring(file), -- 1058
					1, -- 1058
					0, -- 1058
					"Invalid Godot check request" -- 1058
				} -- 1058
			} -- 1058
		} -- 1058
	end -- 1058
	local releaseAgent = AgentHost.acquire() -- 1059
	local _ <close> = setmetatable({ }, { -- 1060
		__close = function() -- 1060
			return releaseAgent() -- 1060
		end -- 1060
	}) -- 1060
	local GodotBuild = require("Agent.Tool.GodotBuild") -- 1061
	local project = GodotBuild.findGodotProject(Content.writablePath, file) or GodotBuild.findGodotProject(Content.assetPath, file) -- 1062
	if not project then -- 1063
		return { -- 1063
			success = false, -- 1063
			info = { -- 1063
				{ -- 1063
					"syntax", -- 1063
					file, -- 1063
					1, -- 1063
					0, -- 1063
					"Godot file does not belong to a project with project.godot" -- 1063
				} -- 1063
			} -- 1063
		} -- 1063
	end -- 1063
	local GodotCheck = require("Agent.Tool.GodotCheck") -- 1064
	local result -- 1065
	local onFulfilled -- 1066
	onFulfilled = function(_, value) -- 1066
		result = value -- 1066
	end -- 1066
	local onRejected -- 1067
	onRejected = function(_, err) -- 1067
		result = { -- 1067
			success = false, -- 1067
			info = { -- 1067
				{ -- 1067
					"tool", -- 1067
					file, -- 1067
					1, -- 1067
					0, -- 1067
					tostring(err) -- 1067
				} -- 1067
			} -- 1067
		} -- 1067
	end -- 1067
	local promise = GodotCheck.checkGodotFile(project, file, content, coalesce) -- 1068
	promise["then"](promise, onFulfilled, onRejected) -- 1069
	wait(function() -- 1070
		return result ~= nil -- 1070
	end) -- 1070
	return result -- 1071
end -- 1057
HttpServer:postSchedule("/check", function(req) -- 1073
	do -- 1074
		local _type_0 = type(req) -- 1074
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1074
		if _tab_0 then -- 1074
			local file -- 1074
			do -- 1074
				local _obj_0 = req.body -- 1074
				local _type_1 = type(_obj_0) -- 1074
				if "table" == _type_1 or "userdata" == _type_1 then -- 1074
					file = _obj_0.file -- 1074
				end -- 1074
			end -- 1074
			local content -- 1074
			do -- 1074
				local _obj_0 = req.body -- 1074
				local _type_1 = type(_obj_0) -- 1074
				if "table" == _type_1 or "userdata" == _type_1 then -- 1074
					content = _obj_0.content -- 1074
				end -- 1074
			end -- 1074
			if file ~= nil and content ~= nil then -- 1074
				local ext = Path:getExt(file) -- 1075
				if "gd" == ext or "tscn" == ext or "tres" == ext or "gdshader" == ext or "gdshaderinc" == ext then -- 1076
					return godotCheckAsync(file, content) -- 1077
				elseif "tl" == ext then -- 1078
					local searchPath = getSearchPath(file) -- 1079
					do -- 1080
						local isTIC80 = CheckTIC80Code(content) -- 1080
						if isTIC80 then -- 1080
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1081
						end -- 1080
					end -- 1080
					local success, info = teal.checkAsync(content, file, false, searchPath) -- 1082
					return { -- 1083
						success = success, -- 1083
						info = info -- 1083
					} -- 1083
				elseif "lua" == ext then -- 1084
					do -- 1085
						local isTIC80 = CheckTIC80Code(content) -- 1085
						if isTIC80 then -- 1085
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1086
						end -- 1085
					end -- 1085
					return luaCheck(file, content) -- 1087
				elseif "yue" == ext then -- 1088
					local luaCodes, info = yueCheck(file, content, false) -- 1089
					local success = luaCodes ~= nil -- 1090
					if luaCodes then -- 1091
						local luaSuccess, luaInfo = luaCheckWithLineInfo(file, luaCodes) -- 1092
						do -- 1093
							local _tab_1 = { } -- 1093
							local _idx_0 = #_tab_1 + 1 -- 1093
							for _index_0 = 1, #info do -- 1093
								local _value_0 = info[_index_0] -- 1093
								_tab_1[_idx_0] = _value_0 -- 1093
								_idx_0 = _idx_0 + 1 -- 1093
							end -- 1093
							local _idx_1 = #_tab_1 + 1 -- 1093
							for _index_0 = 1, #luaInfo do -- 1093
								local _value_0 = luaInfo[_index_0] -- 1093
								_tab_1[_idx_1] = _value_0 -- 1093
								_idx_1 = _idx_1 + 1 -- 1093
							end -- 1093
							info = _tab_1 -- 1093
						end -- 1093
						success = success and luaSuccess -- 1094
					end -- 1091
					if #info > 0 then -- 1095
						return { -- 1096
							success = success, -- 1096
							info = info -- 1096
						} -- 1096
					else -- 1098
						return { -- 1098
							success = success -- 1098
						} -- 1098
					end -- 1095
				elseif "xml" == ext then -- 1099
					local success, result = xml.check(content) -- 1100
					if success then -- 1101
						local info -- 1102
						success, info = luaCheckWithLineInfo(file, result) -- 1102
						if #info > 0 then -- 1103
							return { -- 1104
								success = success, -- 1104
								info = info -- 1104
							} -- 1104
						else -- 1106
							return { -- 1106
								success = success -- 1106
							} -- 1106
						end -- 1103
					else -- 1108
						local info -- 1108
						do -- 1108
							local _accum_0 = { } -- 1108
							local _len_0 = 1 -- 1108
							for _index_0 = 1, #result do -- 1108
								local _des_0 = result[_index_0] -- 1108
								local row, err = _des_0[1], _des_0[2] -- 1108
								_accum_0[_len_0] = { -- 1109
									"syntax", -- 1109
									file, -- 1109
									row, -- 1109
									0, -- 1109
									err -- 1109
								} -- 1109
								_len_0 = _len_0 + 1 -- 1109
							end -- 1108
							info = _accum_0 -- 1108
						end -- 1108
						return { -- 1110
							success = false, -- 1110
							info = info -- 1110
						} -- 1110
					end -- 1101
				end -- 1076
			end -- 1074
		end -- 1074
	end -- 1074
	return { -- 1073
		success = true -- 1073
	} -- 1073
end) -- 1073
HttpServer:post("/body/parse", function(req) -- 1112
	do -- 1113
		local _type_0 = type(req) -- 1113
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1113
		if _tab_0 then -- 1113
			local file -- 1113
			do -- 1113
				local _obj_0 = req.body -- 1113
				local _type_1 = type(_obj_0) -- 1113
				if "table" == _type_1 or "userdata" == _type_1 then -- 1113
					file = _obj_0.file -- 1113
				end -- 1113
			end -- 1113
			local content -- 1113
			do -- 1113
				local _obj_0 = req.body -- 1113
				local _type_1 = type(_obj_0) -- 1113
				if "table" == _type_1 or "userdata" == _type_1 then -- 1113
					content = _obj_0.content -- 1113
				end -- 1113
			end -- 1113
			if file ~= nil and content ~= nil then -- 1113
				if not (file:sub(-6) == ".b.lua") then -- 1114
					return { -- 1115
						success = false, -- 1115
						phase = "request", -- 1115
						message = "only .b.lua files can be converted" -- 1115
					} -- 1115
				end -- 1114
				local loader, err = load("_ENV = {}\n" .. content) -- 1116
				if not loader then -- 1117
					return { -- 1118
						success = false, -- 1118
						phase = "parse", -- 1118
						message = tostring(err) -- 1118
					} -- 1118
				end -- 1117
				local ok, data = pcall(loader) -- 1119
				if not ok then -- 1120
					return { -- 1121
						success = false, -- 1121
						phase = "execute", -- 1121
						message = tostring(data) -- 1121
					} -- 1121
				end -- 1120
				if not ("table" == type(data) and data[1] == "Array") then -- 1122
					return { -- 1123
						success = false, -- 1123
						phase = "validate", -- 1123
						message = "body lua root must be {\"Array\", ...}" -- 1123
					} -- 1123
				end -- 1122
				local text, jsonErr = json.encode(data, false, true) -- 1124
				if not text then -- 1125
					return { -- 1126
						success = false, -- 1126
						phase = "encode", -- 1126
						message = tostring(jsonErr) -- 1126
					} -- 1126
				end -- 1125
				return { -- 1127
					success = true, -- 1127
					json = text -- 1127
				} -- 1127
			end -- 1113
		end -- 1113
	end -- 1113
	return { -- 1112
		success = false, -- 1112
		phase = "request", -- 1112
		message = "invalid request" -- 1112
	} -- 1112
end) -- 1112
local updateInferedDesc -- 1129
updateInferedDesc = function(infered) -- 1129
	if not infered.key or infered.key == "" or infered.desc:match("^polymorphic function %(with types ") then -- 1130
		return -- 1130
	end -- 1130
	local key, row = infered.key, infered.row -- 1131
	local codes = Content:loadAsync(key) -- 1132
	if codes then -- 1132
		local comments = { } -- 1133
		local line = 0 -- 1134
		local skipping = false -- 1135
		for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1136
			line = line + 1 -- 1137
			if line >= row then -- 1138
				break -- 1138
			end -- 1138
			if lineCode:match("^%s*%-%- @") then -- 1139
				skipping = true -- 1140
				goto _continue_0 -- 1141
			end -- 1139
			local result = lineCode:match("^%s*%-%- (.+)") -- 1142
			if result then -- 1142
				if not skipping then -- 1143
					comments[#comments + 1] = result -- 1143
				end -- 1143
			elseif #comments > 0 then -- 1144
				comments = { } -- 1145
				skipping = false -- 1146
			end -- 1142
			::_continue_0:: -- 1137
		end -- 1136
		infered.doc = table.concat(comments, "\n") -- 1147
	end -- 1132
end -- 1129
HttpServer:postSchedule("/infer", function(req) -- 1149
	do -- 1150
		local _type_0 = type(req) -- 1150
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1150
		if _tab_0 then -- 1150
			local lang -- 1150
			do -- 1150
				local _obj_0 = req.body -- 1150
				local _type_1 = type(_obj_0) -- 1150
				if "table" == _type_1 or "userdata" == _type_1 then -- 1150
					lang = _obj_0.lang -- 1150
				end -- 1150
			end -- 1150
			local file -- 1150
			do -- 1150
				local _obj_0 = req.body -- 1150
				local _type_1 = type(_obj_0) -- 1150
				if "table" == _type_1 or "userdata" == _type_1 then -- 1150
					file = _obj_0.file -- 1150
				end -- 1150
			end -- 1150
			local content -- 1150
			do -- 1150
				local _obj_0 = req.body -- 1150
				local _type_1 = type(_obj_0) -- 1150
				if "table" == _type_1 or "userdata" == _type_1 then -- 1150
					content = _obj_0.content -- 1150
				end -- 1150
			end -- 1150
			local line -- 1150
			do -- 1150
				local _obj_0 = req.body -- 1150
				local _type_1 = type(_obj_0) -- 1150
				if "table" == _type_1 or "userdata" == _type_1 then -- 1150
					line = _obj_0.line -- 1150
				end -- 1150
			end -- 1150
			local row -- 1150
			do -- 1150
				local _obj_0 = req.body -- 1150
				local _type_1 = type(_obj_0) -- 1150
				if "table" == _type_1 or "userdata" == _type_1 then -- 1150
					row = _obj_0.row -- 1150
				end -- 1150
			end -- 1150
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1150
				local searchPath = getSearchPath(file) -- 1151
				if "tl" == lang or "lua" == lang then -- 1152
					if CheckTIC80Code(content) then -- 1153
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1154
					end -- 1153
					local infered = teal.inferAsync(content, line, row, searchPath) -- 1155
					if (infered ~= nil) then -- 1156
						updateInferedDesc(infered) -- 1157
						return { -- 1158
							success = true, -- 1158
							infered = infered -- 1158
						} -- 1158
					end -- 1156
				elseif "yue" == lang then -- 1159
					local luaCodes, targetLine, targetRow, lineMap = getCompiledYueLine(content, line, row, file, true) -- 1160
					if not luaCodes then -- 1161
						return { -- 1161
							success = false -- 1161
						} -- 1161
					end -- 1161
					local infered = teal.inferAsync(luaCodes, targetLine, targetRow, searchPath) -- 1162
					if (infered ~= nil) then -- 1163
						local col -- 1164
						file, row, col = infered.file, infered.row, infered.col -- 1164
						if file == "" and row > 0 and col > 0 then -- 1165
							infered.row = lineMap[row] or 0 -- 1166
							infered.col = 0 -- 1167
						end -- 1165
						updateInferedDesc(infered) -- 1168
						return { -- 1169
							success = true, -- 1169
							infered = infered -- 1169
						} -- 1169
					end -- 1163
				end -- 1152
			end -- 1150
		end -- 1150
	end -- 1150
	return { -- 1149
		success = false -- 1149
	} -- 1149
end) -- 1149
local _anon_func_3 = function(doc) -- 1230
	local _accum_0 = { } -- 1230
	local _len_0 = 1 -- 1230
	local _list_0 = doc.params -- 1230
	for _index_0 = 1, #_list_0 do -- 1230
		local param = _list_0[_index_0] -- 1230
		_accum_0[_len_0] = param.name -- 1230
		_len_0 = _len_0 + 1 -- 1230
	end -- 1230
	return _accum_0 -- 1230
end -- 1230
local getParamDocs -- 1171
getParamDocs = function(signatures) -- 1171
	if not (signatures and #signatures > 0) then -- 1172
		return nil -- 1172
	end -- 1172
	local docs = { } -- 1173
	do -- 1174
		local codes = Content:loadAsync(signatures[1].file) -- 1174
		if codes then -- 1174
			local comments = { } -- 1175
			local params = { } -- 1176
			local line = 0 -- 1177
			local returnType = nil -- 1178
			for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1179
				line = line + 1 -- 1180
				local needBreak = true -- 1181
				for i, _des_0 in ipairs(signatures) do -- 1182
					local row = _des_0.row -- 1182
					if line >= row and not (docs[i] ~= nil) then -- 1183
						if #comments > 0 or #params > 0 or returnType then -- 1184
							docs[i] = { -- 1186
								doc = table.concat(comments, "  \n"), -- 1186
								returnType = returnType -- 1187
							} -- 1185
							if #params > 0 then -- 1189
								docs[i].params = params -- 1189
							end -- 1189
						else -- 1191
							docs[i] = false -- 1191
						end -- 1184
					end -- 1183
					if not docs[i] then -- 1192
						needBreak = false -- 1192
					end -- 1192
				end -- 1182
				if needBreak then -- 1193
					break -- 1193
				end -- 1193
				local result = lineCode:match("%s*%-%- (.+)") -- 1194
				if result then -- 1194
					local name, typ, desc = result:match("^@param%s*([%w_]+)%s*%(([^%)]-)%)%s*(.+)") -- 1195
					if not name then -- 1196
						name, typ, desc = result:match("^@param%s*(%.%.%.)%s*%(([^%)]-)%)%s*(.+)") -- 1197
					end -- 1196
					if name then -- 1198
						local pname = name -- 1199
						if desc:match("%[optional%]") or desc:match("%[可选%]") then -- 1200
							pname = pname .. "?" -- 1200
						end -- 1200
						params[#params + 1] = { -- 1202
							name = tostring(pname) .. ": " .. tostring(typ), -- 1202
							desc = "**" .. tostring(name) .. "**: " .. tostring(desc) -- 1203
						} -- 1201
					else -- 1206
						typ = result:match("^@return%s*%(([^%)]-)%)") -- 1206
						if typ then -- 1206
							if returnType then -- 1207
								returnType = returnType .. ", " .. typ -- 1208
							else -- 1210
								returnType = typ -- 1210
							end -- 1207
							result = result:gsub("@return", "**return:**") -- 1211
						end -- 1206
						comments[#comments + 1] = result -- 1212
					end -- 1198
				elseif #comments > 0 then -- 1213
					comments = { } -- 1214
					params = { } -- 1215
					returnType = nil -- 1216
				end -- 1194
			end -- 1179
		end -- 1174
	end -- 1174
	local results = { } -- 1217
	for i, signature in ipairs(signatures) do -- 1218
		local item = { -- 1220
			desc = signature.desc, -- 1220
			doc = "", -- 1221
			file = signature.file, -- 1222
			row = signature.row, -- 1223
			col = signature.col -- 1224
		} -- 1219
		do -- 1226
			local doc = docs[i] -- 1226
			if doc then -- 1226
				item.doc = doc.doc -- 1227
				if doc.params then -- 1228
					item.params = doc.params -- 1229
					item.desc = "function(" .. tostring(table.concat(_anon_func_3(doc), ', ')) .. ")" -- 1230
				elseif doc.returnType then -- 1231
					item.desc = "function()" -- 1232
				end -- 1228
				if doc.returnType then -- 1233
					item.desc = item.desc .. ": " .. tostring(doc.returnType) -- 1233
				end -- 1233
			end -- 1226
		end -- 1226
		results[#results + 1] = item -- 1234
	end -- 1218
	return results -- 1235
end -- 1171
HttpServer:postSchedule("/signature", function(req) -- 1237
	do -- 1238
		local _type_0 = type(req) -- 1238
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1238
		if _tab_0 then -- 1238
			local lang -- 1238
			do -- 1238
				local _obj_0 = req.body -- 1238
				local _type_1 = type(_obj_0) -- 1238
				if "table" == _type_1 or "userdata" == _type_1 then -- 1238
					lang = _obj_0.lang -- 1238
				end -- 1238
			end -- 1238
			local file -- 1238
			do -- 1238
				local _obj_0 = req.body -- 1238
				local _type_1 = type(_obj_0) -- 1238
				if "table" == _type_1 or "userdata" == _type_1 then -- 1238
					file = _obj_0.file -- 1238
				end -- 1238
			end -- 1238
			local content -- 1238
			do -- 1238
				local _obj_0 = req.body -- 1238
				local _type_1 = type(_obj_0) -- 1238
				if "table" == _type_1 or "userdata" == _type_1 then -- 1238
					content = _obj_0.content -- 1238
				end -- 1238
			end -- 1238
			local line -- 1238
			do -- 1238
				local _obj_0 = req.body -- 1238
				local _type_1 = type(_obj_0) -- 1238
				if "table" == _type_1 or "userdata" == _type_1 then -- 1238
					line = _obj_0.line -- 1238
				end -- 1238
			end -- 1238
			local row -- 1238
			do -- 1238
				local _obj_0 = req.body -- 1238
				local _type_1 = type(_obj_0) -- 1238
				if "table" == _type_1 or "userdata" == _type_1 then -- 1238
					row = _obj_0.row -- 1238
				end -- 1238
			end -- 1238
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1238
				local searchPath = getSearchPath(file) -- 1239
				if "tl" == lang or "lua" == lang then -- 1240
					if CheckTIC80Code(content) then -- 1241
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1242
					end -- 1241
					local signatures = teal.getSignatureAsync(content, line, row, searchPath) -- 1243
					if signatures then -- 1243
						signatures = getParamDocs(signatures) -- 1244
						if signatures then -- 1244
							return { -- 1245
								success = true, -- 1245
								signatures = signatures -- 1245
							} -- 1245
						end -- 1244
					end -- 1243
				elseif "yue" == lang then -- 1246
					local luaCodes, targetLine, targetRow, _lineMap = getCompiledYueLine(content, line, row, file, true) -- 1247
					if not luaCodes then -- 1248
						return { -- 1248
							success = false -- 1248
						} -- 1248
					end -- 1248
					do -- 1249
						local chainOp, chainCall = line:match("[^%w_]([%.\\])([^%.\\]+)$") -- 1249
						if chainOp then -- 1249
							local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1250
							if withVar then -- 1250
								targetLine = withVar .. (chainOp == '\\' and ':' or '.') .. chainCall -- 1251
							end -- 1250
						end -- 1249
					end -- 1249
					local signatures = teal.getSignatureAsync(luaCodes, targetLine, targetRow, searchPath) -- 1252
					if signatures then -- 1252
						signatures = getParamDocs(signatures) -- 1253
						if signatures then -- 1253
							return { -- 1254
								success = true, -- 1254
								signatures = signatures -- 1254
							} -- 1254
						end -- 1253
					else -- 1255
						signatures = teal.getSignatureAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1255
						if signatures then -- 1255
							signatures = getParamDocs(signatures) -- 1256
							if signatures then -- 1256
								return { -- 1257
									success = true, -- 1257
									signatures = signatures -- 1257
								} -- 1257
							end -- 1256
						end -- 1255
					end -- 1252
				end -- 1240
			end -- 1238
		end -- 1238
	end -- 1238
	return { -- 1237
		success = false -- 1237
	} -- 1237
end) -- 1237
local luaKeywords = { -- 1260
	'and', -- 1260
	'break', -- 1261
	'do', -- 1262
	'else', -- 1263
	'elseif', -- 1264
	'end', -- 1265
	'false', -- 1266
	'for', -- 1267
	'function', -- 1268
	'goto', -- 1269
	'if', -- 1270
	'in', -- 1271
	'local', -- 1272
	'nil', -- 1273
	'not', -- 1274
	'or', -- 1275
	'repeat', -- 1276
	'return', -- 1277
	'then', -- 1278
	'true', -- 1279
	'until', -- 1280
	'while' -- 1281
} -- 1259
local tealKeywords = { -- 1285
	'record', -- 1285
	'as', -- 1286
	'is', -- 1287
	'type', -- 1288
	'embed', -- 1289
	'enum', -- 1290
	'global', -- 1291
	'any', -- 1292
	'boolean', -- 1293
	'integer', -- 1294
	'number', -- 1295
	'string', -- 1296
	'thread' -- 1297
} -- 1284
local yueKeywords = { -- 1301
	"and", -- 1301
	"break", -- 1302
	"do", -- 1303
	"else", -- 1304
	"elseif", -- 1305
	"false", -- 1306
	"for", -- 1307
	"goto", -- 1308
	"if", -- 1309
	"in", -- 1310
	"local", -- 1311
	"nil", -- 1312
	"not", -- 1313
	"or", -- 1314
	"repeat", -- 1315
	"return", -- 1316
	"then", -- 1317
	"true", -- 1318
	"until", -- 1319
	"while", -- 1320
	"as", -- 1321
	"class", -- 1322
	"continue", -- 1323
	"export", -- 1324
	"extends", -- 1325
	"from", -- 1326
	"global", -- 1327
	"import", -- 1328
	"macro", -- 1329
	"switch", -- 1330
	"try", -- 1331
	"unless", -- 1332
	"using", -- 1333
	"when", -- 1334
	"with" -- 1335
} -- 1300
local _anon_func_4 = function(f) -- 1371
	local _val_0 = Path:getExt(f) -- 1371
	return "ttf" == _val_0 or "otf" == _val_0 -- 1371
end -- 1371
local _anon_func_5 = function(suggestions) -- 1397
	local _tbl_0 = { } -- 1397
	for _index_0 = 1, #suggestions do -- 1397
		local item = suggestions[_index_0] -- 1397
		_tbl_0[item[1] .. item[2]] = item -- 1397
	end -- 1397
	return _tbl_0 -- 1397
end -- 1397
HttpServer:postSchedule("/complete", function(req) -- 1338
	do -- 1339
		local _type_0 = type(req) -- 1339
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1339
		if _tab_0 then -- 1339
			local lang -- 1339
			do -- 1339
				local _obj_0 = req.body -- 1339
				local _type_1 = type(_obj_0) -- 1339
				if "table" == _type_1 or "userdata" == _type_1 then -- 1339
					lang = _obj_0.lang -- 1339
				end -- 1339
			end -- 1339
			local file -- 1339
			do -- 1339
				local _obj_0 = req.body -- 1339
				local _type_1 = type(_obj_0) -- 1339
				if "table" == _type_1 or "userdata" == _type_1 then -- 1339
					file = _obj_0.file -- 1339
				end -- 1339
			end -- 1339
			local content -- 1339
			do -- 1339
				local _obj_0 = req.body -- 1339
				local _type_1 = type(_obj_0) -- 1339
				if "table" == _type_1 or "userdata" == _type_1 then -- 1339
					content = _obj_0.content -- 1339
				end -- 1339
			end -- 1339
			local line -- 1339
			do -- 1339
				local _obj_0 = req.body -- 1339
				local _type_1 = type(_obj_0) -- 1339
				if "table" == _type_1 or "userdata" == _type_1 then -- 1339
					line = _obj_0.line -- 1339
				end -- 1339
			end -- 1339
			local row -- 1339
			do -- 1339
				local _obj_0 = req.body -- 1339
				local _type_1 = type(_obj_0) -- 1339
				if "table" == _type_1 or "userdata" == _type_1 then -- 1339
					row = _obj_0.row -- 1339
				end -- 1339
			end -- 1339
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1339
				local searchPath = getSearchPath(file) -- 1340
				repeat -- 1341
					local item = line:match("require%s*%(%s*['\"]([%w%d-_%./ ]*)$") -- 1342
					if lang == "yue" then -- 1343
						if not item then -- 1344
							item = line:match("require%s*['\"]([%w%d-_%./ ]*)$") -- 1344
						end -- 1344
						if not item then -- 1345
							item = line:match("import%s*['\"]([%w%d-_%.]*)$") -- 1345
						end -- 1345
					end -- 1343
					local searchType = nil -- 1346
					if not item then -- 1347
						item = line:match("Sprite%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1348
						if lang == "yue" then -- 1349
							item = line:match("Sprite%s*['\"]([%w%d-_/ ]*)$") -- 1350
						end -- 1349
						if (item ~= nil) then -- 1351
							searchType = "Image" -- 1351
						end -- 1351
					end -- 1347
					if not item then -- 1352
						item = line:match("Label%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1353
						if lang == "yue" then -- 1354
							item = line:match("Label%s*['\"]([%w%d-_/ ]*)$") -- 1355
						end -- 1354
						if (item ~= nil) then -- 1356
							searchType = "Font" -- 1356
						end -- 1356
					end -- 1352
					if not item then -- 1357
						break -- 1357
					end -- 1357
					local searchPaths = Content.searchPaths -- 1358
					local _list_0 = getSearchFolders(file) -- 1359
					for _index_0 = 1, #_list_0 do -- 1359
						local folder = _list_0[_index_0] -- 1359
						searchPaths[#searchPaths + 1] = folder -- 1360
					end -- 1359
					if searchType then -- 1361
						searchPaths[#searchPaths + 1] = Content.assetPath -- 1361
					end -- 1361
					local tokens -- 1362
					do -- 1362
						local _accum_0 = { } -- 1362
						local _len_0 = 1 -- 1362
						for mod in item:gmatch("([%w%d-_ ]+)[%./]") do -- 1362
							_accum_0[_len_0] = mod -- 1362
							_len_0 = _len_0 + 1 -- 1362
						end -- 1362
						tokens = _accum_0 -- 1362
					end -- 1362
					local suggestions = { } -- 1363
					for _index_0 = 1, #searchPaths do -- 1364
						local path = searchPaths[_index_0] -- 1364
						local sPath = Path(path, table.unpack(tokens)) -- 1365
						if not Content:exist(sPath) then -- 1366
							goto _continue_0 -- 1366
						end -- 1366
						if searchType == "Font" then -- 1367
							local fontPath = Path(sPath, "Font") -- 1368
							if Content:exist(fontPath) then -- 1369
								local _list_1 = Content:getFiles(fontPath) -- 1370
								for _index_1 = 1, #_list_1 do -- 1370
									local f = _list_1[_index_1] -- 1370
									if _anon_func_4(f) then -- 1371
										if "." == f:sub(1, 1) then -- 1372
											goto _continue_1 -- 1372
										end -- 1372
										suggestions[#suggestions + 1] = { -- 1373
											Path:getName(f), -- 1373
											"font", -- 1373
											"field" -- 1373
										} -- 1373
									end -- 1371
									::_continue_1:: -- 1371
								end -- 1370
							end -- 1369
						end -- 1367
						local _list_1 = Content:getFiles(sPath) -- 1374
						for _index_1 = 1, #_list_1 do -- 1374
							local f = _list_1[_index_1] -- 1374
							if "Image" == searchType then -- 1375
								do -- 1376
									local _exp_0 = Path:getExt(f) -- 1376
									if "clip" == _exp_0 or "jpg" == _exp_0 or "png" == _exp_0 or "dds" == _exp_0 or "pvr" == _exp_0 or "ktx" == _exp_0 then -- 1376
										if "." == f:sub(1, 1) then -- 1377
											goto _continue_2 -- 1377
										end -- 1377
										suggestions[#suggestions + 1] = { -- 1378
											f, -- 1378
											"image", -- 1378
											"field" -- 1378
										} -- 1378
									end -- 1376
								end -- 1376
								goto _continue_2 -- 1379
							elseif "Font" == searchType then -- 1380
								do -- 1381
									local _exp_0 = Path:getExt(f) -- 1381
									if "ttf" == _exp_0 or "otf" == _exp_0 then -- 1381
										if "." == f:sub(1, 1) then -- 1382
											goto _continue_2 -- 1382
										end -- 1382
										suggestions[#suggestions + 1] = { -- 1383
											f, -- 1383
											"font", -- 1383
											"field" -- 1383
										} -- 1383
									end -- 1381
								end -- 1381
								goto _continue_2 -- 1384
							end -- 1375
							local _exp_0 = Path:getExt(f) -- 1385
							if "lua" == _exp_0 or "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 1385
								local name = Path:getName(f) -- 1386
								if "d" == Path:getExt(name) then -- 1387
									goto _continue_2 -- 1387
								end -- 1387
								if "." == name:sub(1, 1) then -- 1388
									goto _continue_2 -- 1388
								end -- 1388
								suggestions[#suggestions + 1] = { -- 1389
									name, -- 1389
									"module", -- 1389
									"field" -- 1389
								} -- 1389
							end -- 1385
							::_continue_2:: -- 1375
						end -- 1374
						local _list_2 = Content:getDirs(sPath) -- 1390
						for _index_1 = 1, #_list_2 do -- 1390
							local dir = _list_2[_index_1] -- 1390
							if "." == dir:sub(1, 1) then -- 1391
								goto _continue_3 -- 1391
							end -- 1391
							suggestions[#suggestions + 1] = { -- 1392
								dir, -- 1392
								"folder", -- 1392
								"variable" -- 1392
							} -- 1392
							::_continue_3:: -- 1391
						end -- 1390
						::_continue_0:: -- 1365
					end -- 1364
					if item == "" and not searchType then -- 1393
						local _list_1 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1394
						for _index_0 = 1, #_list_1 do -- 1394
							local _des_0 = _list_1[_index_0] -- 1394
							local name = _des_0[1] -- 1394
							suggestions[#suggestions + 1] = { -- 1395
								name, -- 1395
								"dora module", -- 1395
								"function" -- 1395
							} -- 1395
						end -- 1394
					end -- 1393
					if #suggestions > 0 then -- 1396
						do -- 1397
							local _accum_0 = { } -- 1397
							local _len_0 = 1 -- 1397
							for _, v in pairs(_anon_func_5(suggestions)) do -- 1397
								_accum_0[_len_0] = v -- 1397
								_len_0 = _len_0 + 1 -- 1397
							end -- 1397
							suggestions = _accum_0 -- 1397
						end -- 1397
						return { -- 1398
							success = true, -- 1398
							suggestions = suggestions -- 1398
						} -- 1398
					else -- 1400
						return { -- 1400
							success = false -- 1400
						} -- 1400
					end -- 1396
				until true -- 1341
				if "tl" == lang or "lua" == lang then -- 1402
					do -- 1403
						local isTIC80 = CheckTIC80Code(content) -- 1403
						if isTIC80 then -- 1403
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1404
						end -- 1403
					end -- 1403
					local suggestions = teal.completeAsync(content, line, row, searchPath) -- 1405
					if not line:match("[%.:]$") then -- 1406
						local checkSet -- 1407
						do -- 1407
							local _tbl_0 = { } -- 1407
							for _index_0 = 1, #suggestions do -- 1407
								local _des_0 = suggestions[_index_0] -- 1407
								local name = _des_0[1] -- 1407
								_tbl_0[name] = true -- 1407
							end -- 1407
							checkSet = _tbl_0 -- 1407
						end -- 1407
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1408
						for _index_0 = 1, #_list_0 do -- 1408
							local item = _list_0[_index_0] -- 1408
							if not checkSet[item[1]] then -- 1409
								suggestions[#suggestions + 1] = item -- 1409
							end -- 1409
						end -- 1408
						for _index_0 = 1, #luaKeywords do -- 1410
							local word = luaKeywords[_index_0] -- 1410
							suggestions[#suggestions + 1] = { -- 1411
								word, -- 1411
								"keyword", -- 1411
								"keyword" -- 1411
							} -- 1411
						end -- 1410
						if lang == "tl" then -- 1412
							for _index_0 = 1, #tealKeywords do -- 1413
								local word = tealKeywords[_index_0] -- 1413
								suggestions[#suggestions + 1] = { -- 1414
									word, -- 1414
									"keyword", -- 1414
									"keyword" -- 1414
								} -- 1414
							end -- 1413
						end -- 1412
					end -- 1406
					if #suggestions > 0 then -- 1415
						return { -- 1416
							success = true, -- 1416
							suggestions = suggestions -- 1416
						} -- 1416
					end -- 1415
				elseif "yue" == lang then -- 1417
					local suggestions = { } -- 1418
					local gotGlobals = false -- 1419
					do -- 1420
						local luaCodes, targetLine, targetRow = getCompiledYueLine(content, line, row, file, true) -- 1420
						if luaCodes then -- 1420
							gotGlobals = true -- 1421
							do -- 1422
								local chainOp = line:match("[^%w_]([%.\\])$") -- 1422
								if chainOp then -- 1422
									local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1423
									if not withVar then -- 1424
										return { -- 1424
											success = false -- 1424
										} -- 1424
									end -- 1424
									targetLine = tostring(withVar) .. tostring(chainOp == '\\' and ':' or '.') -- 1425
								elseif line:match("^([%.\\])$") then -- 1426
									return { -- 1427
										success = false -- 1427
									} -- 1427
								end -- 1422
							end -- 1422
							local _list_0 = teal.completeAsync(luaCodes, targetLine, targetRow, searchPath) -- 1428
							for _index_0 = 1, #_list_0 do -- 1428
								local item = _list_0[_index_0] -- 1428
								suggestions[#suggestions + 1] = item -- 1428
							end -- 1428
							if #suggestions == 0 then -- 1429
								local _list_1 = teal.completeAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1430
								for _index_0 = 1, #_list_1 do -- 1430
									local item = _list_1[_index_0] -- 1430
									suggestions[#suggestions + 1] = item -- 1430
								end -- 1430
							end -- 1429
						end -- 1420
					end -- 1420
					if not line:match("[%.:\\][%w_]+[%.\\]?$") and not line:match("[%.\\]$") then -- 1431
						local checkSet -- 1432
						do -- 1432
							local _tbl_0 = { } -- 1432
							for _index_0 = 1, #suggestions do -- 1432
								local _des_0 = suggestions[_index_0] -- 1432
								local name = _des_0[1] -- 1432
								_tbl_0[name] = true -- 1432
							end -- 1432
							checkSet = _tbl_0 -- 1432
						end -- 1432
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1433
						for _index_0 = 1, #_list_0 do -- 1433
							local item = _list_0[_index_0] -- 1433
							if not checkSet[item[1]] then -- 1434
								suggestions[#suggestions + 1] = item -- 1434
							end -- 1434
						end -- 1433
						if not gotGlobals then -- 1435
							local _list_1 = teal.completeAsync("", "x", 1, searchPath) -- 1436
							for _index_0 = 1, #_list_1 do -- 1436
								local item = _list_1[_index_0] -- 1436
								if not checkSet[item[1]] then -- 1437
									suggestions[#suggestions + 1] = item -- 1437
								end -- 1437
							end -- 1436
						end -- 1435
						for _index_0 = 1, #yueKeywords do -- 1438
							local word = yueKeywords[_index_0] -- 1438
							if not checkSet[word] then -- 1439
								suggestions[#suggestions + 1] = { -- 1440
									word, -- 1440
									"keyword", -- 1440
									"keyword" -- 1440
								} -- 1440
							end -- 1439
						end -- 1438
					end -- 1431
					if #suggestions > 0 then -- 1441
						return { -- 1442
							success = true, -- 1442
							suggestions = suggestions -- 1442
						} -- 1442
					end -- 1441
				elseif "xml" == lang then -- 1443
					local items = xml.complete(content) -- 1444
					if #items > 0 then -- 1445
						local suggestions -- 1446
						do -- 1446
							local _accum_0 = { } -- 1446
							local _len_0 = 1 -- 1446
							for _index_0 = 1, #items do -- 1446
								local _des_0 = items[_index_0] -- 1446
								local label, insertText = _des_0[1], _des_0[2] -- 1446
								_accum_0[_len_0] = { -- 1447
									label, -- 1447
									insertText, -- 1447
									"field" -- 1447
								} -- 1447
								_len_0 = _len_0 + 1 -- 1447
							end -- 1446
							suggestions = _accum_0 -- 1446
						end -- 1446
						return { -- 1448
							success = true, -- 1448
							suggestions = suggestions -- 1448
						} -- 1448
					end -- 1445
				end -- 1402
			end -- 1339
		end -- 1339
	end -- 1339
	return { -- 1338
		success = false -- 1338
	} -- 1338
end) -- 1338
local getUploadFilename -- 1450
getUploadFilename = function(req, multipartFilename) -- 1450
	local filename = req.params.name -- 1451
	if not (type(filename) == "string" and filename ~= "") then -- 1452
		filename = multipartFilename -- 1452
	end -- 1452
	if not (type(filename) == "string" and filename ~= "") then -- 1453
		return -- 1453
	end -- 1453
	if filename:sub(1, 1) == "/" or filename:sub(-1) == "/" or filename:find("//", 1, true) or filename:find("\\", 1, true) or filename:find(":", 1, true) or filename:find("\0", 1, true) then -- 1456
		return -- 1456
	end -- 1456
	local parts -- 1457
	do -- 1457
		local _accum_0 = { } -- 1457
		local _len_0 = 1 -- 1457
		for part in filename:gmatch("[^/]+") do -- 1457
			_accum_0[_len_0] = part -- 1457
			_len_0 = _len_0 + 1 -- 1457
		end -- 1457
		parts = _accum_0 -- 1457
	end -- 1457
	if #parts == 0 then -- 1458
		return -- 1458
	end -- 1458
	for _index_0 = 1, #parts do -- 1459
		local part = parts[_index_0] -- 1459
		if part == "." or part == ".." or part == "" then -- 1460
			return -- 1460
		end -- 1460
	end -- 1459
	return filename -- 1461
end -- 1450
HttpServer:upload("/upload", function(req, multipartFilename) -- 1465
	do -- 1466
		local _type_0 = type(req) -- 1466
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1466
		if _tab_0 then -- 1466
			local path -- 1466
			do -- 1466
				local _obj_0 = req.params -- 1466
				local _type_1 = type(_obj_0) -- 1466
				if "table" == _type_1 or "userdata" == _type_1 then -- 1466
					path = _obj_0.path -- 1466
				end -- 1466
			end -- 1466
			if path ~= nil then -- 1466
				local filename = getUploadFilename(req, multipartFilename) -- 1467
				if filename then -- 1467
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1468
					if not Content:exist(uploadPath) then -- 1469
						Content:mkdir(uploadPath) -- 1470
					end -- 1469
					local targetPath = Path(uploadPath, filename) -- 1471
					Content:mkdir(Path:getPath(targetPath)) -- 1472
					return targetPath -- 1473
				end -- 1467
			end -- 1466
		end -- 1466
	end -- 1466
	return nil -- 1465
end, function(req, file) -- 1474
	do -- 1475
		local _type_0 = type(req) -- 1475
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1475
		if _tab_0 then -- 1475
			local path -- 1475
			do -- 1475
				local _obj_0 = req.params -- 1475
				local _type_1 = type(_obj_0) -- 1475
				if "table" == _type_1 or "userdata" == _type_1 then -- 1475
					path = _obj_0.path -- 1475
				end -- 1475
			end -- 1475
			if path ~= nil then -- 1475
				path = Path(Content.writablePath, path) -- 1476
				if Content:exist(path) then -- 1477
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1478
					local targetPath = Path(path, Path:getRelative(file, uploadPath)) -- 1479
					Content:mkdir(Path:getPath(targetPath)) -- 1480
					if Content:move(file, targetPath) then -- 1481
						return true -- 1482
					end -- 1481
				end -- 1477
			end -- 1475
		end -- 1475
	end -- 1475
	return false -- 1474
end) -- 1463
HttpServer:post("/list", function(req) -- 1485
	do -- 1486
		local _type_0 = type(req) -- 1486
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1486
		if _tab_0 then -- 1486
			local path -- 1486
			do -- 1486
				local _obj_0 = req.body -- 1486
				local _type_1 = type(_obj_0) -- 1486
				if "table" == _type_1 or "userdata" == _type_1 then -- 1486
					path = _obj_0.path -- 1486
				end -- 1486
			end -- 1486
			if path ~= nil then -- 1486
				if Content:exist(path) then -- 1487
					local files = { } -- 1488
					local visitAssets -- 1489
					visitAssets = function(path, folder) -- 1489
						local dirs = Content:getDirs(path) -- 1490
						for _index_0 = 1, #dirs do -- 1491
							local dir = dirs[_index_0] -- 1491
							if dir:match("^%.") or dir == "node_modules" then -- 1492
								goto _continue_0 -- 1492
							end -- 1492
							local current -- 1493
							if folder == "" then -- 1493
								current = dir -- 1494
							else -- 1496
								current = Path(folder, dir) -- 1496
							end -- 1493
							files[#files + 1] = current -- 1497
							visitAssets(Path(path, dir), current) -- 1498
							::_continue_0:: -- 1492
						end -- 1491
						local fs = Content:getFiles(path) -- 1499
						for _index_0 = 1, #fs do -- 1500
							local f = fs[_index_0] -- 1500
							if (".DS_Store" == f) then -- 1501
								goto _continue_1 -- 1502
							end -- 1501
							if folder == "" then -- 1503
								files[#files + 1] = f -- 1504
							else -- 1506
								files[#files + 1] = Path(folder, f) -- 1506
							end -- 1503
							::_continue_1:: -- 1501
						end -- 1500
					end -- 1489
					visitAssets(path, "") -- 1507
					if #files == 0 then -- 1508
						files = nil -- 1508
					end -- 1508
					return { -- 1509
						success = true, -- 1509
						files = files -- 1509
					} -- 1509
				end -- 1487
			end -- 1486
		end -- 1486
	end -- 1486
	return { -- 1485
		success = false -- 1485
	} -- 1485
end) -- 1485
local updater = require("Tools.SelfUpdater.Service") -- 1512
HttpServer:post("/engine-update/state", function() -- 1513
	return require("Script.Dev.Entry").getUpdateState() -- 1513
end) -- 1513
HttpServer:post("/engine-update/check", function(req) -- 1514
	local source = req.body and req.body.source -- 1515
	if not (source == nil or ("AtomGit" == source or "GitHub" == source)) then -- 1516
		return { -- 1516
			success = false -- 1516
		} -- 1516
	end -- 1516
	return { -- 1517
		success = require("Script.Dev.Entry").checkForUpdates(true, source) -- 1517
	} -- 1517
end) -- 1514
HttpServer:post("/engine-update/download", function(req) -- 1518
	local target = req.body and req.body.platform -- 1519
	if target ~= nil then -- 1520
		if not (("windows-x64" == target or "windows-x64-opengl" == target or "windows-x64-msi" == target or "windows-x64-opengl-msi" == target)) then -- 1521
			return { -- 1521
				success = false -- 1521
			} -- 1521
		end -- 1521
	end -- 1520
	return { -- 1522
		success = updater.downloadUpdate(target) -- 1522
	} -- 1522
end) -- 1518
HttpServer:post("/engine-update/cancel", function() -- 1523
	return { -- 1523
		success = updater.cancelOperation() -- 1523
	} -- 1523
end) -- 1523
HttpServer:post("/engine-update/discard", function() -- 1524
	return { -- 1524
		success = updater.discardPrepared() -- 1524
	} -- 1524
end) -- 1524
HttpServer:post("/engine-update/ignore", function() -- 1525
	return { -- 1525
		success = updater.ignoreUpdate() -- 1525
	} -- 1525
end) -- 1525
HttpServer:post("/engine-update/install", function(req) -- 1526
	return { -- 1526
		success = updater.installUpdate(req.body and req.body.confirmed == true) -- 1526
	} -- 1526
end) -- 1526
HttpServer:post("/info", function(req) -- 1528
	local Entry = require("Script.Dev.Entry") -- 1529
	local config = Entry.getConfig() -- 1530
	do -- 1531
		local _type_0 = type(req) -- 1531
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1531
		if _tab_0 then -- 1531
			local webIDETourCompleted -- 1531
			do -- 1531
				local _obj_0 = req.body -- 1531
				local _type_1 = type(_obj_0) -- 1531
				if "table" == _type_1 or "userdata" == _type_1 then -- 1531
					webIDETourCompleted = _obj_0.webIDETourCompleted -- 1531
				end -- 1531
			end -- 1531
			if webIDETourCompleted ~= nil then -- 1531
				config.webIDETourCompleted = webIDETourCompleted == true -- 1532
			end -- 1531
		end -- 1531
	end -- 1531
	local webProfiler, drawerWidth, webIDETourCompleted = config.webProfiler, config.drawerWidth, config.webIDETourCompleted -- 1533
	local engineDev = Entry.getEngineDev() -- 1534
	Entry.connectWebIDE(req.body and req.body.embedded == true) -- 1535
	return { -- 1537
		platform = App.platform, -- 1537
		locale = App.locale, -- 1538
		version = App.version, -- 1539
		debugging = App.debugging, -- 1539
		localAccess = req.localAccess == true, -- 1539
		engineDev = engineDev, -- 1540
		webProfiler = webProfiler, -- 1541
		drawerWidth = drawerWidth, -- 1542
		webIDETourCompleted = webIDETourCompleted == true -- 1543
	} -- 1536
end) -- 1528
HttpServer:post("/workspace", function(req) -- 1545
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1546
		return { -- 1546
			success = false, -- 1546
			code = "UNSUPPORTED_PLATFORM" -- 1546
		} -- 1546
	end -- 1546
	local Entry = require("Script.Dev.Entry") -- 1547
	do -- 1548
		local _type_0 = type(req) -- 1548
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1548
		if _tab_0 then -- 1548
			local action -- 1548
			do -- 1548
				local _obj_0 = req.body -- 1548
				local _type_1 = type(_obj_0) -- 1548
				if "table" == _type_1 or "userdata" == _type_1 then -- 1548
					action = _obj_0.action -- 1548
				end -- 1548
			end -- 1548
			local requestId -- 1548
			do -- 1548
				local _obj_0 = req.body -- 1548
				local _type_1 = type(_obj_0) -- 1548
				if "table" == _type_1 or "userdata" == _type_1 then -- 1548
					requestId = _obj_0.requestId -- 1548
				end -- 1548
			end -- 1548
			if action ~= nil and requestId ~= nil then -- 1548
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1549
					return invalidArguments -- 1549
				end -- 1549
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1551
				thread(function() -- 1553
					sleep() -- 1554
					local finish -- 1555
					finish = function(result) -- 1555
						result.name = "WorkspaceResult" -- 1556
						result.requestId = requestId -- 1557
						return emit("AppWS", "Send", json.encode(result)) -- 1558
					end -- 1555
					if action == "choose" then -- 1559
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1560
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1561
						return finish({ -- 1562
							success = false, -- 1562
							code = "WEB_IDE_CONNECTED" -- 1562
						}) -- 1562
					else -- 1564
						Entry.setWorkspace(Content.appPath) -- 1564
						return finish({ -- 1565
							success = true -- 1565
						}) -- 1565
					end -- 1559
				end) -- 1553
				return { -- 1566
					success = true -- 1566
				} -- 1566
			end -- 1548
		end -- 1548
	end -- 1548
	return invalidArguments -- 1545
end) -- 1545
local ensureLLMConfigTable -- 1568
ensureLLMConfigTable = function() -- 1568
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1569
	if columns and #columns > 0 then -- 1570
		local expected = { -- 1572
			id = true, -- 1572
			name = true, -- 1573
			url = true, -- 1574
			model = true, -- 1575
			api_key = true, -- 1576
			context_window = true, -- 1577
			temperature = true, -- 1578
			max_tokens = true, -- 1579
			reasoning_effort = true, -- 1580
			custom_options = true, -- 1581
			supports_function_calling = true, -- 1582
			active = true, -- 1583
			created_at = true, -- 1584
			updated_at = true -- 1585
		} -- 1571
		local existing = { } -- 1587
		local valid = true -- 1588
		for _index_0 = 1, #columns do -- 1589
			local row = columns[_index_0] -- 1589
			local columnName = tostring(row[2]) -- 1590
			existing[columnName] = true -- 1591
			if not expected[columnName] then -- 1592
				valid = false -- 1593
				break -- 1594
			end -- 1592
		end -- 1589
		if valid then -- 1595
			if not existing.context_window then -- 1596
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1597
			end -- 1596
			if not existing.temperature then -- 1598
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1599
			end -- 1598
			if not existing.max_tokens then -- 1600
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1601
			end -- 1600
			if not existing.reasoning_effort then -- 1602
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1603
			end -- 1602
			if not existing.custom_options then -- 1604
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1605
			end -- 1604
		else -- 1607
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1607
		end -- 1595
	end -- 1570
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
	]]) -- 1608
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1627
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1628
end -- 1568
local normalizeContextWindow -- 1630
normalizeContextWindow = function(value) -- 1630
	local contextWindow = tonumber(value) -- 1631
	if contextWindow == nil or contextWindow < 64000 then -- 1632
		return 64000 -- 1633
	end -- 1632
	return math.max(64000, math.floor(contextWindow)) -- 1634
end -- 1630
local normalizeTemperature -- 1636
normalizeTemperature = function(value) -- 1636
	local temperature = tonumber(value) -- 1637
	if temperature == nil then -- 1638
		return 0.1 -- 1639
	end -- 1638
	return math.max(0, math.min(2, temperature)) -- 1640
end -- 1636
local normalizeMaxTokens -- 1642
normalizeMaxTokens = function(value) -- 1642
	local maxTokens = tonumber(value) -- 1643
	if maxTokens == nil or maxTokens < 1 then -- 1644
		return 64000 -- 1645
	end -- 1644
	return math.max(1, math.floor(maxTokens)) -- 1646
end -- 1642
local normalizeReasoningEffort -- 1648
normalizeReasoningEffort = function(value) -- 1648
	if value == nil then -- 1649
		return "" -- 1650
	end -- 1649
	local effort = tostring(value) -- 1651
	return effort:match("^%s*(.-)%s*$") or "" -- 1652
end -- 1648
local normalizeCustomOptions -- 1654
normalizeCustomOptions = function(value) -- 1654
	if value == nil then -- 1655
		return "" -- 1656
	end -- 1655
	local options = tostring(value) -- 1657
	options = options:match("^%s*(.-)%s*$") or "" -- 1658
	return options -- 1659
end -- 1654
local validateCustomOptions -- 1661
validateCustomOptions = function(value) -- 1661
	local options = normalizeCustomOptions(value) -- 1662
	if options == "" then -- 1663
		return true -- 1663
	end -- 1663
	if not options:match("^%s*{") then -- 1664
		return false -- 1664
	end -- 1664
	local decoded = json.decode(options) -- 1665
	return type(decoded) == "table" -- 1666
end -- 1661
HttpServer:post("/llm/list", function() -- 1668
	ensureLLMConfigTable() -- 1669
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1670
	local items -- 1674
	if rows and #rows > 0 then -- 1674
		local _accum_0 = { } -- 1675
		local _len_0 = 1 -- 1675
		for _index_0 = 1, #rows do -- 1675
			local _des_0 = rows[_index_0] -- 1675
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1675
			_accum_0[_len_0] = { -- 1676
				id = id, -- 1676
				name = name, -- 1676
				url = url, -- 1676
				model = model, -- 1676
				key = key, -- 1676
				contextWindow = normalizeContextWindow(contextWindow), -- 1676
				temperature = normalizeTemperature(temperature), -- 1676
				maxTokens = normalizeMaxTokens(maxTokens), -- 1676
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1676
				customOptions = normalizeCustomOptions(customOptions) -- 1676
			} -- 1676
			_len_0 = _len_0 + 1 -- 1676
		end -- 1675
		items = _accum_0 -- 1674
	end -- 1674
	return { -- 1677
		success = true, -- 1677
		items = items -- 1677
	} -- 1677
end) -- 1668
HttpServer:post("/llm/create", function(req) -- 1679
	ensureLLMConfigTable() -- 1680
	do -- 1681
		local _type_0 = type(req) -- 1681
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1681
		if _tab_0 then -- 1681
			local body = req.body -- 1681
			if body ~= nil then -- 1681
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1682
				local now = os.time() -- 1683
				if name == nil or url == nil or model == nil or key == nil then -- 1684
					return invalidArguments -- 1685
				end -- 1684
				local names = require("Agent.Config.LLMConfigNames") -- 1686
				name = names.normalizeLLMConfigName(name) -- 1687
				if not name then -- 1688
					return { -- 1688
						success = false, -- 1688
						code = "INVALID_LLM_CONFIG_NAME", -- 1688
						message = "LLM configuration name must be a non-empty string" -- 1688
					} -- 1688
				end -- 1688
				local nameCheck = names.checkLLMConfigName(name) -- 1689
				if not nameCheck.success then -- 1690
					return nameCheck -- 1690
				end -- 1690
				contextWindow = normalizeContextWindow(contextWindow) -- 1691
				temperature = normalizeTemperature(temperature) -- 1692
				maxTokens = normalizeMaxTokens(maxTokens) -- 1693
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1694
				customOptions = normalizeCustomOptions(customOptions) -- 1695
				if not validateCustomOptions(customOptions) then -- 1696
					return { -- 1696
						success = false, -- 1696
						message = "customOptions must be a JSON object" -- 1696
					} -- 1696
				end -- 1696
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1703
					tostring(name), -- 1703
					tostring(url), -- 1704
					tostring(model), -- 1705
					tostring(key), -- 1706
					contextWindow, -- 1707
					temperature, -- 1708
					maxTokens, -- 1709
					reasoningEffort, -- 1710
					customOptions, -- 1711
					1, -- 1712
					now, -- 1713
					now -- 1714
				}) -- 1697
				if affected < 0 then -- 1716
					nameCheck = names.checkLLMConfigName(name) -- 1717
					if not nameCheck.success then -- 1718
						return nameCheck -- 1718
					end -- 1718
				end -- 1716
				return { -- 1719
					success = affected > 0 -- 1719
				} -- 1719
			end -- 1681
		end -- 1681
	end -- 1681
	return invalidArguments -- 1679
end) -- 1679
HttpServer:post("/llm/update", function(req) -- 1721
	ensureLLMConfigTable() -- 1722
	do -- 1723
		local _type_0 = type(req) -- 1723
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1723
		if _tab_0 then -- 1723
			local body = req.body -- 1723
			if body ~= nil then -- 1723
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1724
				local now = os.time() -- 1725
				id = tonumber(id) -- 1726
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1727
					return invalidArguments -- 1727
				end -- 1727
				local names = require("Agent.Config.LLMConfigNames") -- 1728
				name = names.normalizeLLMConfigName(name) -- 1729
				if not name then -- 1730
					return { -- 1730
						success = false, -- 1730
						code = "INVALID_LLM_CONFIG_NAME", -- 1730
						message = "LLM configuration name must be a non-empty string" -- 1730
					} -- 1730
				end -- 1730
				local nameCheck = names.checkLLMConfigName(name, id) -- 1731
				if not nameCheck.success then -- 1732
					return nameCheck -- 1732
				end -- 1732
				contextWindow = normalizeContextWindow(contextWindow) -- 1733
				temperature = normalizeTemperature(temperature) -- 1734
				maxTokens = normalizeMaxTokens(maxTokens) -- 1735
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1736
				customOptions = normalizeCustomOptions(customOptions) -- 1737
				if not validateCustomOptions(customOptions) then -- 1738
					return { -- 1738
						success = false, -- 1738
						message = "customOptions must be a JSON object" -- 1738
					} -- 1738
				end -- 1738
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1743
					tostring(name), -- 1743
					tostring(url), -- 1744
					tostring(model), -- 1745
					tostring(key), -- 1746
					contextWindow, -- 1747
					temperature, -- 1748
					maxTokens, -- 1749
					reasoningEffort, -- 1750
					customOptions, -- 1751
					now, -- 1752
					id -- 1753
				}) -- 1739
				if affected < 0 then -- 1755
					nameCheck = names.checkLLMConfigName(name, id) -- 1756
					if not nameCheck.success then -- 1757
						return nameCheck -- 1757
					end -- 1757
				end -- 1755
				return { -- 1758
					success = affected > 0 -- 1758
				} -- 1758
			end -- 1723
		end -- 1723
	end -- 1723
	return invalidArguments -- 1721
end) -- 1721
HttpServer:post("/llm/delete", function(req) -- 1760
	ensureLLMConfigTable() -- 1761
	do -- 1762
		local _type_0 = type(req) -- 1762
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1762
		if _tab_0 then -- 1762
			local id -- 1762
			do -- 1762
				local _obj_0 = req.body -- 1762
				local _type_1 = type(_obj_0) -- 1762
				if "table" == _type_1 or "userdata" == _type_1 then -- 1762
					id = _obj_0.id -- 1762
				end -- 1762
			end -- 1762
			if id ~= nil then -- 1762
				id = tonumber(id) -- 1763
				if id == nil then -- 1764
					return invalidArguments -- 1764
				end -- 1764
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1765
					id -- 1765
				}) -- 1765
				return { -- 1766
					success = affected >= 0 -- 1766
				} -- 1766
			end -- 1762
		end -- 1762
	end -- 1762
	return invalidArguments -- 1760
end) -- 1760
HttpServer:post("/local-agent/list", function() -- 1768
	return { -- 1769
		success = true, -- 1769
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1769
		items = AgentLocalAgent.listConfigs() -- 1769
	} -- 1769
end) -- 1768
HttpServer:post("/local-agent/save", function(req) -- 1771
	do -- 1772
		local _type_0 = type(req) -- 1772
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1772
		if _tab_0 then -- 1772
			local body = req.body -- 1772
			if body ~= nil then -- 1772
				return AgentLocalAgent.saveConfig(body) -- 1773
			end -- 1772
		end -- 1772
	end -- 1772
	return invalidArguments -- 1771
end) -- 1771
HttpServer:post("/local-agent/delete", function(req) -- 1775
	do -- 1776
		local _type_0 = type(req) -- 1776
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1776
		if _tab_0 then -- 1776
			local id -- 1776
			do -- 1776
				local _obj_0 = req.body -- 1776
				local _type_1 = type(_obj_0) -- 1776
				if "table" == _type_1 or "userdata" == _type_1 then -- 1776
					id = _obj_0.id -- 1776
				end -- 1776
			end -- 1776
			if id ~= nil then -- 1776
				return AgentLocalAgent.deleteConfig(id) -- 1777
			end -- 1776
		end -- 1776
	end -- 1776
	return invalidArguments -- 1775
end) -- 1775
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1779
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
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1781
			end -- 1780
		end -- 1780
	end -- 1780
	return invalidArguments -- 1779
end) -- 1779
HttpServer:post("/stat", function(req) -- 1783
	do -- 1784
		local _type_0 = type(req) -- 1784
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1784
		if _tab_0 then -- 1784
			local path -- 1784
			do -- 1784
				local _obj_0 = req.body -- 1784
				local _type_1 = type(_obj_0) -- 1784
				if "table" == _type_1 or "userdata" == _type_1 then -- 1784
					path = _obj_0.path -- 1784
				end -- 1784
			end -- 1784
			if path ~= nil then -- 1784
				if not Content:exist(path) then -- 1785
					return { -- 1786
						success = false, -- 1786
						message = "target not existed" -- 1786
					} -- 1786
				end -- 1785
				if Content:isdir(path) then -- 1787
					return { -- 1788
						success = false, -- 1788
						message = "failed to stat a directory" -- 1788
					} -- 1788
				end -- 1787
				local size, isBinary = Content:getAttr(path) -- 1789
				if size then -- 1789
					return { -- 1790
						success = true, -- 1790
						size = size, -- 1790
						isBinary = isBinary -- 1790
					} -- 1790
				end -- 1789
			end -- 1784
		end -- 1784
	end -- 1784
	return { -- 1783
		success = false, -- 1783
		message = "failed to stat" -- 1783
	} -- 1783
end) -- 1783
HttpServer:post("/new", function(req) -- 1792
	do -- 1793
		local _type_0 = type(req) -- 1793
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1793
		if _tab_0 then -- 1793
			local path -- 1793
			do -- 1793
				local _obj_0 = req.body -- 1793
				local _type_1 = type(_obj_0) -- 1793
				if "table" == _type_1 or "userdata" == _type_1 then -- 1793
					path = _obj_0.path -- 1793
				end -- 1793
			end -- 1793
			local content -- 1793
			do -- 1793
				local _obj_0 = req.body -- 1793
				local _type_1 = type(_obj_0) -- 1793
				if "table" == _type_1 or "userdata" == _type_1 then -- 1793
					content = _obj_0.content -- 1793
				end -- 1793
			end -- 1793
			local folder -- 1793
			do -- 1793
				local _obj_0 = req.body -- 1793
				local _type_1 = type(_obj_0) -- 1793
				if "table" == _type_1 or "userdata" == _type_1 then -- 1793
					folder = _obj_0.folder -- 1793
				end -- 1793
			end -- 1793
			if path ~= nil and content ~= nil and folder ~= nil then -- 1793
				if Content:exist(path) then -- 1794
					return { -- 1795
						success = false, -- 1795
						message = "TargetExisted" -- 1795
					} -- 1795
				end -- 1794
				local parent = Path:getPath(path) -- 1796
				local files = Content:getFiles(parent) -- 1797
				if folder then -- 1798
					local name = Path:getFilename(path):lower() -- 1799
					for _index_0 = 1, #files do -- 1800
						local file = files[_index_0] -- 1800
						if name == Path:getFilename(file):lower() then -- 1801
							return { -- 1802
								success = false, -- 1802
								message = "TargetExisted" -- 1802
							} -- 1802
						end -- 1801
					end -- 1800
					if Content:mkdir(path) then -- 1803
						return { -- 1804
							success = true -- 1804
						} -- 1804
					end -- 1803
				else -- 1806
					local name = Path:getName(path):lower() -- 1806
					local targetExt = Path:getExt(path) -- 1807
					for _index_0 = 1, #files do -- 1808
						local file = files[_index_0] -- 1808
						if name == Path:getName(file):lower() then -- 1809
							local ext = Path:getExt(file) -- 1810
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1811
								goto _continue_0 -- 1812
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1813
								goto _continue_0 -- 1814
							end -- 1811
							return { -- 1815
								success = false, -- 1815
								message = "SourceExisted" -- 1815
							} -- 1815
						end -- 1809
						::_continue_0:: -- 1809
					end -- 1808
					if Content:save(path, content) then -- 1816
						return { -- 1817
							success = true -- 1817
						} -- 1817
					end -- 1816
				end -- 1798
			end -- 1793
		end -- 1793
	end -- 1793
	return { -- 1792
		success = false, -- 1792
		message = "Failed" -- 1792
	} -- 1792
end) -- 1792
local deleteAsset -- 1819
deleteAsset = function(path) -- 1819
	if not Content:exist(path) then -- 1820
		return false -- 1820
	end -- 1820
	local projectRoot -- 1821
	if Content:isdir(path) and isProjectRootDir(path) then -- 1821
		projectRoot = path -- 1821
	else -- 1821
		projectRoot = nil -- 1821
	end -- 1821
	local parent = Path:getPath(path) -- 1822
	local files = Content:getFiles(parent) -- 1823
	local name = Path:getName(path):lower() -- 1824
	local ext = Path:getExt(path) -- 1825
	for _index_0 = 1, #files do -- 1826
		local file = files[_index_0] -- 1826
		if name == Path:getName(file):lower() then -- 1827
			local _exp_0 = Path:getExt(file) -- 1828
			if "tl" == _exp_0 then -- 1828
				if ("vs" == ext) then -- 1828
					Content:remove(Path(parent, file)) -- 1829
				end -- 1828
			elseif "lua" == _exp_0 then -- 1830
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1830
					Content:remove(Path(parent, file)) -- 1831
				end -- 1830
			end -- 1828
		end -- 1827
	end -- 1826
	if Content:remove(path) then -- 1832
		if projectRoot then -- 1833
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1834
		end -- 1833
		return true -- 1835
	end -- 1832
	return false -- 1836
end -- 1819
local moveAsset -- 1838
moveAsset = function(old, new) -- 1838
	if not (Content:exist(old) and not Content:exist(new)) then -- 1839
		return false -- 1839
	end -- 1839
	local renamedDir = Content:isdir(old) -- 1840
	local parent = Path:getPath(new) -- 1841
	local files = Content:getFiles(parent) -- 1842
	if renamedDir then -- 1843
		local name = Path:getFilename(new):lower() -- 1844
		for _index_0 = 1, #files do -- 1845
			local file = files[_index_0] -- 1845
			if name == Path:getFilename(file):lower() then -- 1846
				return false -- 1847
			end -- 1846
		end -- 1845
	else -- 1849
		local name = Path:getName(new):lower() -- 1849
		local ext = Path:getExt(new) -- 1850
		for _index_0 = 1, #files do -- 1851
			local file = files[_index_0] -- 1851
			if name == Path:getName(file):lower() then -- 1852
				local fileExt = Path:getExt(file) -- 1853
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1854
					goto _continue_0 -- 1855
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1856
					goto _continue_0 -- 1857
				end -- 1854
				return false -- 1858
			end -- 1852
			::_continue_0:: -- 1852
		end -- 1851
	end -- 1843
	if not Content:move(old, new) then -- 1859
		return false -- 1859
	end -- 1859
	if renamedDir then -- 1860
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1861
	end -- 1860
	local newParent = Path:getPath(new) -- 1862
	parent = Path:getPath(old) -- 1863
	files = Content:getFiles(parent) -- 1864
	local newName = Path:getName(new) -- 1865
	local oldName = Path:getName(old) -- 1866
	local name = oldName:lower() -- 1867
	local ext = Path:getExt(old) -- 1868
	for _index_0 = 1, #files do -- 1869
		local file = files[_index_0] -- 1869
		if name == Path:getName(file):lower() then -- 1870
			local _exp_0 = Path:getExt(file) -- 1871
			if "tl" == _exp_0 then -- 1871
				if ("vs" == ext) then -- 1871
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1872
				end -- 1871
			elseif "lua" == _exp_0 then -- 1873
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1873
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1874
				end -- 1873
			end -- 1871
		end -- 1870
	end -- 1869
	return true -- 1875
end -- 1838
HttpServer:post("/delete", function(req) -- 1877
	do -- 1878
		local _type_0 = type(req) -- 1878
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1878
		if _tab_0 then -- 1878
			local path -- 1878
			do -- 1878
				local _obj_0 = req.body -- 1878
				local _type_1 = type(_obj_0) -- 1878
				if "table" == _type_1 or "userdata" == _type_1 then -- 1878
					path = _obj_0.path -- 1878
				end -- 1878
			end -- 1878
			if path ~= nil then -- 1878
				if isIDEWebViewProfilePath(path, true) then -- 1879
					return { -- 1879
						success = false, -- 1879
						message = "Cannot delete the IDE WebView2 data directory" -- 1879
					} -- 1879
				end -- 1879
				if deleteAsset(path) then -- 1880
					return { -- 1880
						success = true -- 1880
					} -- 1880
				end -- 1880
			end -- 1878
		end -- 1878
	end -- 1878
	return { -- 1877
		success = false -- 1877
	} -- 1877
end) -- 1877
HttpServer:post("/rename", function(req) -- 1882
	do -- 1883
		local _type_0 = type(req) -- 1883
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1883
		if _tab_0 then -- 1883
			local old -- 1883
			do -- 1883
				local _obj_0 = req.body -- 1883
				local _type_1 = type(_obj_0) -- 1883
				if "table" == _type_1 or "userdata" == _type_1 then -- 1883
					old = _obj_0.old -- 1883
				end -- 1883
			end -- 1883
			local new -- 1883
			do -- 1883
				local _obj_0 = req.body -- 1883
				local _type_1 = type(_obj_0) -- 1883
				if "table" == _type_1 or "userdata" == _type_1 then -- 1883
					new = _obj_0.new -- 1883
				end -- 1883
			end -- 1883
			if old ~= nil and new ~= nil then -- 1883
				if moveAsset(old, new) then -- 1884
					return { -- 1884
						success = true -- 1884
					} -- 1884
				end -- 1884
			end -- 1883
		end -- 1883
	end -- 1883
	return { -- 1882
		success = false -- 1882
	} -- 1882
end) -- 1882
local normalizeAssetPaths -- 1886
normalizeAssetPaths = function(paths) -- 1886
	if not (type(paths) == "table") then -- 1887
		return nil -- 1887
	end -- 1887
	local unique = { } -- 1888
	local candidates = { } -- 1889
	for _index_0 = 1, #paths do -- 1890
		local path = paths[_index_0] -- 1890
		if not (type(path) == "string") then -- 1891
			return nil -- 1891
		end -- 1891
		local relative = relativeToRoot(path, Content.writablePath) -- 1892
		if relative == nil or relative == "" or not Content:exist(path) then -- 1893
			return nil -- 1893
		end -- 1893
		if not unique[path] then -- 1894
			unique[path] = true -- 1895
			candidates[#candidates + 1] = path -- 1896
		end -- 1894
	end -- 1890
	table.sort(candidates, function(a, b) -- 1897
		return #a < #b -- 1897
	end) -- 1897
	local result = { } -- 1898
	for _index_0 = 1, #candidates do -- 1899
		local path = candidates[_index_0] -- 1899
		local contained = false -- 1900
		for _index_1 = 1, #result do -- 1901
			local parent = result[_index_1] -- 1901
			if relativeToRoot(path, parent) ~= nil then -- 1902
				contained = true -- 1903
				break -- 1904
			end -- 1902
		end -- 1901
		if not contained then -- 1905
			result[#result + 1] = path -- 1905
		end -- 1905
	end -- 1899
	return result -- 1906
end -- 1886
HttpServer:postSchedule("/assets/batch", function(req) -- 1908
	do -- 1909
		local _type_0 = type(req) -- 1909
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1909
		if _tab_0 then -- 1909
			local operation -- 1909
			do -- 1909
				local _obj_0 = req.body -- 1909
				local _type_1 = type(_obj_0) -- 1909
				if "table" == _type_1 or "userdata" == _type_1 then -- 1909
					operation = _obj_0.operation -- 1909
				end -- 1909
			end -- 1909
			local sources -- 1909
			do -- 1909
				local _obj_0 = req.body -- 1909
				local _type_1 = type(_obj_0) -- 1909
				if "table" == _type_1 or "userdata" == _type_1 then -- 1909
					sources = _obj_0.sources -- 1909
				end -- 1909
			end -- 1909
			if operation ~= nil and sources ~= nil then -- 1909
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1910
					return { -- 1910
						success = false, -- 1910
						message = "invalid operation" -- 1910
					} -- 1910
				end -- 1910
				sources = normalizeAssetPaths(sources) -- 1911
				if not (sources and #sources > 0) then -- 1912
					return { -- 1912
						success = false, -- 1912
						message = "invalid sources" -- 1912
					} -- 1912
				end -- 1912
				if operation == "delete" then -- 1913
					for _index_0 = 1, #sources do -- 1914
						local source = sources[_index_0] -- 1914
						if isIDEWebViewProfilePath(source, true) then -- 1915
							return { -- 1915
								success = false, -- 1915
								message = "Cannot delete the IDE WebView2 data directory" -- 1915
							} -- 1915
						end -- 1915
					end -- 1914
				end -- 1913
				local target = req.body.target -- 1916
				local destinations = { } -- 1917
				if operation ~= "delete" then -- 1918
					if not (type(target) == "string") then -- 1919
						return { -- 1919
							success = false, -- 1919
							message = "invalid target" -- 1919
						} -- 1919
					end -- 1919
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1920
					if targetRelative == nil then -- 1921
						return { -- 1921
							success = false, -- 1921
							message = "invalid target" -- 1921
						} -- 1921
					end -- 1921
					if not (Content:exist(target) and Content:isdir(target)) then -- 1922
						return { -- 1922
							success = false, -- 1922
							message = "invalid target" -- 1922
						} -- 1922
					end -- 1922
					for _index_0 = 1, #sources do -- 1923
						local source = sources[_index_0] -- 1923
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1924
							return { -- 1925
								success = false, -- 1925
								message = "target inside source" -- 1925
							} -- 1925
						end -- 1924
						local destination = Path(target, Path:getFilename(source)) -- 1926
						if Content:exist(destination) then -- 1927
							return { -- 1927
								success = false, -- 1927
								message = "target existed" -- 1927
							} -- 1927
						end -- 1927
						if destinations[destination] then -- 1928
							return { -- 1928
								success = false, -- 1928
								message = "duplicate target" -- 1928
							} -- 1928
						end -- 1928
						destinations[destination] = true -- 1929
					end -- 1923
				end -- 1918
				local changes = { } -- 1930
				local affectedSet = { } -- 1931
				local affectedDirectories = { } -- 1932
				local addAffected -- 1933
				addAffected = function(dir) -- 1933
					if affectedSet[dir] then -- 1934
						return -- 1934
					end -- 1934
					affectedSet[dir] = true -- 1935
					affectedDirectories[#affectedDirectories + 1] = dir -- 1936
				end -- 1933
				if operation ~= "delete" then -- 1937
					addAffected(target) -- 1937
				end -- 1937
				for _index_0 = 1, #sources do -- 1938
					local source = sources[_index_0] -- 1938
					addAffected(Path:getPath(source)) -- 1939
					if operation == "delete" then -- 1940
						if not deleteAsset(source) then -- 1941
							return { -- 1941
								success = false, -- 1941
								message = "delete failed", -- 1941
								changes = changes, -- 1941
								affectedDirectories = affectedDirectories -- 1941
							} -- 1941
						end -- 1941
						changes[#changes + 1] = { -- 1942
							old = source -- 1942
						} -- 1942
					else -- 1944
						local destination = Path(target, Path:getFilename(source)) -- 1944
						local ok -- 1945
						if operation == "copy" then -- 1945
							ok = Content:copyAsync(source, destination) -- 1946
						else -- 1948
							ok = moveAsset(source, destination) -- 1948
						end -- 1945
						if not ok then -- 1949
							return { -- 1949
								success = false, -- 1949
								message = operation .. " failed", -- 1949
								changes = changes, -- 1949
								affectedDirectories = affectedDirectories -- 1949
							} -- 1949
						end -- 1949
						changes[#changes + 1] = { -- 1950
							old = source, -- 1950
							new = destination -- 1950
						} -- 1950
					end -- 1940
				end -- 1938
				return { -- 1951
					success = true, -- 1951
					changes = changes, -- 1951
					affectedDirectories = affectedDirectories -- 1951
				} -- 1951
			end -- 1909
		end -- 1909
	end -- 1909
	return { -- 1908
		success = false, -- 1908
		message = "invalid request" -- 1908
	} -- 1908
end) -- 1908
local projectFallbackPaths -- 1953
projectFallbackPaths = function(projectRoot, projFile) -- 1953
	local paths, seen = { }, { } -- 1954
	local add -- 1955
	add = function(dir) -- 1955
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1956
			seen[dir] = true -- 1957
			paths[#paths + 1] = dir -- 1958
		end -- 1956
	end -- 1955
	local addRoot -- 1959
	addRoot = function(root) -- 1959
		local roots = GetProjectSearchPaths(root) -- 1960
		for index = #roots, 1, -1 do -- 1961
			add(roots[index]) -- 1962
		end -- 1961
	end -- 1959
	addRoot(projectRoot) -- 1963
	if projFile and projFile ~= "" then -- 1964
		local projDir = getProjectDirFromFile(projFile) -- 1965
		if projDir then -- 1965
			addRoot(projDir) -- 1966
		else -- 1968
			add(Path:getPath(projFile)) -- 1968
		end -- 1965
	end -- 1964
	return paths -- 1969
end -- 1953
local withProjectSearchPaths -- 1971
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1971
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1972
	if not (#fallbackPaths > 0) then -- 1973
		return fn() -- 1973
	end -- 1973
	local searchPaths = Content.searchPaths -- 1974
	for _index_0 = 1, #fallbackPaths do -- 1975
		local dir = fallbackPaths[_index_0] -- 1975
		Content:addSearchPath(dir) -- 1975
	end -- 1975
	local _ <close> = setmetatable({ }, { -- 1976
		__close = function() -- 1976
			Content.searchPaths = searchPaths -- 1976
		end -- 1976
	}) -- 1976
	return fn() -- 1977
end -- 1971
HttpServer:post("/exist", function(req) -- 1978
	do -- 1979
		local _type_0 = type(req) -- 1979
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1979
		if _tab_0 then -- 1979
			local file -- 1979
			do -- 1979
				local _obj_0 = req.body -- 1979
				local _type_1 = type(_obj_0) -- 1979
				if "table" == _type_1 or "userdata" == _type_1 then -- 1979
					file = _obj_0.file -- 1979
				end -- 1979
			end -- 1979
			if file ~= nil then -- 1979
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1980
					return { -- 1981
						success = Content:exist(file) -- 1981
					} -- 1981
				end) -- 1980
			end -- 1979
		end -- 1979
	end -- 1979
	return { -- 1978
		success = false -- 1978
	} -- 1978
end) -- 1978
HttpServer:postSchedule("/read", function(req) -- 1982
	do -- 1983
		local _type_0 = type(req) -- 1983
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1983
		if _tab_0 then -- 1983
			local path -- 1983
			do -- 1983
				local _obj_0 = req.body -- 1983
				local _type_1 = type(_obj_0) -- 1983
				if "table" == _type_1 or "userdata" == _type_1 then -- 1983
					path = _obj_0.path -- 1983
				end -- 1983
			end -- 1983
			if path ~= nil then -- 1983
				local readFile -- 1984
				readFile = function() -- 1984
					if Content:exist(path) and not Content:isdir(path) then -- 1985
						local content = Content:loadAsync(path) -- 1986
						if content then -- 1986
							return { -- 1987
								content = content, -- 1987
								success = true, -- 1987
								fullPath = Content:getFullPath(path) -- 1987
							} -- 1987
						end -- 1986
					end -- 1985
					return nil -- 1984
				end -- 1984
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 1988
				if result then -- 1988
					return result -- 1988
				end -- 1988
			end -- 1983
		end -- 1983
	end -- 1983
	return { -- 1982
		success = false -- 1982
	} -- 1982
end) -- 1982
local agentDocLanguage -- 1990
agentDocLanguage = function(language) -- 1990
	if language == "zh-Hans" then -- 1991
		return "zh" -- 1991
	else -- 1991
		return "en" -- 1991
	end -- 1991
end -- 1990
HttpServer:postSchedule("/doc/search", function(req) -- 1993
	local body = req.body or { } -- 1994
	local language = body.docLanguage -- 1995
	if not (("en" == language or "zh-Hans" == language)) then -- 1996
		return { -- 1996
			success = false, -- 1996
			message = "unsupported doc language" -- 1996
		} -- 1996
	end -- 1996
	local docType = body.docType -- 1997
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 1998
		return { -- 1998
			success = false, -- 1998
			message = "unsupported doc type" -- 1998
		} -- 1998
	end -- 1998
	local codeLanguage = body.programmingLanguage -- 1999
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2000
		return { -- 2000
			success = false, -- 2000
			message = "unsupported programming language" -- 2000
		} -- 2000
	end -- 2000
	if not body.pattern then -- 2001
		return { -- 2001
			success = false, -- 2001
			message = "missing pattern" -- 2001
		} -- 2001
	end -- 2001
	local result = nil -- 2002
	AgentTools.searchDoraDocHttp({ -- 2004
		pattern = body.pattern, -- 2004
		docLanguage = agentDocLanguage(language), -- 2005
		docType = docType, -- 2006
		programmingLanguage = codeLanguage, -- 2007
		limit = body.limit, -- 2008
		useRegex = body.useRegex, -- 2009
		caseSensitive = body.caseSensitive, -- 2010
		includeContent = body.includeContent, -- 2011
		contentWindow = body.contentWindow -- 2012
	}, function(res) -- 2013
		result = res -- 2014
	end) -- 2003
	wait(function() -- 2015
		return result ~= nil -- 2015
	end) -- 2015
	if result and result.success then -- 2016
		result.docLanguage = language -- 2017
	end -- 2016
	if result then -- 2018
		return result -- 2019
	else -- 2021
		return { -- 2021
			success = false, -- 2021
			message = "doc search failed" -- 2021
		} -- 2021
	end -- 2018
	return { -- 1993
		success = false, -- 1993
		message = "invalid call" -- 1993
	} -- 1993
end) -- 1993
HttpServer:postSchedule("/doc/read", function(req) -- 2023
	local body = req.body or { } -- 2024
	local language = body.docLanguage -- 2025
	if not (("en" == language or "zh-Hans" == language)) then -- 2026
		return { -- 2026
			success = false, -- 2026
			message = "unsupported doc language" -- 2026
		} -- 2026
	end -- 2026
	if not body.file then -- 2027
		return { -- 2027
			success = false, -- 2027
			message = "missing file" -- 2027
		} -- 2027
	end -- 2027
	local result = AgentTools.readDoraDoc({ -- 2029
		docLanguage = agentDocLanguage(language), -- 2029
		file = body.file, -- 2030
		startLine = body.startLine, -- 2031
		endLine = body.endLine -- 2032
	}) -- 2028
	if result and result.success then -- 2033
		result.docLanguage = language -- 2034
	end -- 2033
	return result -- 2035
end) -- 2023
local readSyncFile -- 2037
readSyncFile = function(req) -- 2037
	do -- 2038
		local _type_0 = type(req) -- 2038
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2038
		if _tab_0 then -- 2038
			local params = req.params -- 2038
			if params ~= nil then -- 2038
				local path = params.path -- 2039
				if not (type(path) == "string" and path ~= "") then -- 2040
					return { -- 2040
						success = false, -- 2040
						message = "invalid path" -- 2040
					} -- 2040
				end -- 2040
				local exts -- 2041
				if params.exts then -- 2041
					local _accum_0 = { } -- 2042
					local _len_0 = 1 -- 2042
					for ext in params.exts:gmatch("[^|]*") do -- 2042
						_accum_0[_len_0] = ext -- 2042
						_len_0 = _len_0 + 1 -- 2042
					end -- 2042
					exts = _accum_0 -- 2042
				else -- 2043
					exts = { -- 2043
						"" -- 2043
					} -- 2043
				end -- 2041
				local readFileAt -- 2044
				readFileAt = function(targetPath) -- 2044
					if Content:exist(targetPath) then -- 2045
						local content = Content:load(targetPath) -- 2046
						if content then -- 2046
							return { -- 2047
								content = content, -- 2047
								success = true, -- 2047
								fullPath = Content:getFullPath(targetPath) -- 2047
							} -- 2047
						end -- 2046
					end -- 2045
					return nil -- 2044
				end -- 2044
				local readFile -- 2048
				readFile = function(fallbackPaths) -- 2048
					for _index_0 = 1, #exts do -- 2049
						local ext = exts[_index_0] -- 2049
						local targetPath = path .. ext -- 2050
						if not Content:isAbsolutePath(targetPath) then -- 2051
							for _index_1 = 1, #fallbackPaths do -- 2052
								local fallback = fallbackPaths[_index_1] -- 2052
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2053
								if fallbackResult then -- 2053
									return fallbackResult -- 2054
								end -- 2053
							end -- 2052
						end -- 2051
						local fileResult = readFileAt(targetPath) -- 2055
						if fileResult then -- 2055
							return fileResult -- 2056
						end -- 2055
					end -- 2049
					return nil -- 2048
				end -- 2048
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2057
				if readResult then -- 2057
					return readResult -- 2058
				end -- 2057
			end -- 2038
		end -- 2038
	end -- 2038
	return { -- 2037
		success = false -- 2037
	} -- 2037
end -- 2037
HttpServer:get("/read-sync", readSyncFile) -- 2060
HttpServer:post("/read-sync", function(req) -- 2061
	return readSyncFile({ -- 2061
		params = req.body -- 2061
	}) -- 2061
end) -- 2061
local addGeneratedSourceHeader -- 2063
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2063
	if preserveTIC80 == nil then -- 2063
		preserveTIC80 = false -- 2063
	end -- 2063
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2064
	if preserveTIC80 then -- 2065
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2066
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2067
		end -- 2066
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2068
	end -- 2065
	return tostring(header) .. "\n" .. tostring(codes) -- 2069
end -- 2063
local compileFileAsync -- 2071
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2071
	if projectRoot == nil then -- 2071
		projectRoot = nil -- 2071
	end -- 2071
	local file = inputFile -- 2072
	local searchPath -- 2073
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2073
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2074
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2077
	elseif not Content:isAbsolutePath(inputFile) then -- 2078
		searchPath = "" -- 2079
	else -- 2080
		local dir = getProjectDirFromFile(inputFile) -- 2080
		if dir then -- 2080
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2081
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2085
		else -- 2087
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2087
			searchPath = "" -- 2090
		end -- 2080
	end -- 2073
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2091
	local yueext = yue.options.extension -- 2092
	local resultCodes = nil -- 2093
	local resultError = nil -- 2094
	do -- 2095
		local _exp_0 = Path:getExt(inputFile) -- 2095
		if yueext == _exp_0 then -- 2095
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2096
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2097
				if not codes then -- 2098
					resultError = err -- 2099
					return -- 2100
				end -- 2098
				local extraGlobal -- 2101
				if isTIC80 then -- 2101
					extraGlobal = tic80APIs -- 2101
				else -- 2101
					extraGlobal = nil -- 2101
				end -- 2101
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2102
				if not success then -- 2103
					local diagnostics -- 2104
					do -- 2104
						local _accum_0 = { } -- 2104
						local _len_0 = 1 -- 2104
						for _index_0 = 1, #message do -- 2104
							local _des_0 = message[_index_0] -- 2104
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2104
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2105
							_len_0 = _len_0 + 1 -- 2105
						end -- 2104
						diagnostics = _accum_0 -- 2104
					end -- 2104
					resultError = table.concat(diagnostics, "\n") -- 2106
					return -- 2107
				end -- 2103
				if codes == "" then -- 2108
					resultCodes = "" -- 2109
					return nil -- 2110
				end -- 2108
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2111
				return resultCodes -- 2112
			end, function(success) -- 2097
				if not success then -- 2113
					if resultCodes == nil then -- 2114
						resultCodes = false -- 2115
					elseif resultCodes ~= "" then -- 2116
						resultCodes = false -- 2117
						resultError = "failed to save " .. tostring(outputFile) -- 2118
					end -- 2114
				end -- 2113
			end) -- 2097
		elseif "tl" == _exp_0 then -- 2119
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2120
			if isTIC80 then -- 2121
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2122
			end -- 2121
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2123
			if codes then -- 2124
				if isTIC80 then -- 2125
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2126
				end -- 2125
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2127
				if not Content:saveAsync(outputFile, resultCodes) then -- 2128
					resultCodes = false -- 2129
					resultError = "failed to save " .. tostring(outputFile) -- 2130
				end -- 2128
			else -- 2132
				resultCodes = false -- 2132
				resultError = err -- 2133
			end -- 2124
		elseif "xml" == _exp_0 then -- 2134
			local codes, err = xml.tolua(sourceCodes) -- 2135
			if codes then -- 2136
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2137
				if not Content:saveAsync(outputFile, resultCodes) then -- 2138
					resultCodes = false -- 2139
					resultError = "failed to save " .. tostring(outputFile) -- 2140
				end -- 2138
			else -- 2142
				resultCodes = false -- 2142
				resultError = err -- 2143
			end -- 2136
		end -- 2095
	end -- 2095
	wait(function() -- 2144
		return resultCodes ~= nil -- 2144
	end) -- 2144
	if resultCodes then -- 2145
		return resultCodes -- 2146
	else -- 2148
		return nil, resultError -- 2148
	end -- 2145
	return nil -- 2071
end -- 2071
HttpServer:postSchedule("/write", function(req) -- 2150
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2151
	local buildSucceeded = false -- 2152
	local _ <close> = setmetatable({ }, { -- 2153
		__close = function() -- 2153
			return finishUpdate(buildSucceeded) -- 2153
		end -- 2153
	}) -- 2153
	do -- 2154
		local _type_0 = type(req) -- 2154
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2154
		if _tab_0 then -- 2154
			local path -- 2154
			do -- 2154
				local _obj_0 = req.body -- 2154
				local _type_1 = type(_obj_0) -- 2154
				if "table" == _type_1 or "userdata" == _type_1 then -- 2154
					path = _obj_0.path -- 2154
				end -- 2154
			end -- 2154
			local content -- 2154
			do -- 2154
				local _obj_0 = req.body -- 2154
				local _type_1 = type(_obj_0) -- 2154
				if "table" == _type_1 or "userdata" == _type_1 then -- 2154
					content = _obj_0.content -- 2154
				end -- 2154
			end -- 2154
			if path ~= nil and content ~= nil then -- 2154
				if Content:saveAsync(path, content) then -- 2155
					do -- 2156
						local _exp_0 = Path:getExt(path) -- 2156
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2156
							if '' == Path:getExt(Path:getName(path)) then -- 2157
								local resultCodes = compileFileAsync(path, content) -- 2158
								buildSucceeded = resultCodes ~= nil -- 2159
								return { -- 2160
									success = true, -- 2160
									resultCodes = resultCodes -- 2160
								} -- 2160
							end -- 2157
						end -- 2156
					end -- 2156
					buildSucceeded = true -- 2161
					return { -- 2162
						success = true -- 2162
					} -- 2162
				end -- 2155
			end -- 2154
		end -- 2154
	end -- 2154
	return { -- 2150
		success = false -- 2150
	} -- 2150
end) -- 2150
local getWaProjectDirFromFile = nil -- 2164
HttpServer:postSchedule("/build", function(req) -- 2166
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2167
	local buildSucceeded = false -- 2168
	local _ <close> = setmetatable({ }, { -- 2169
		__close = function() -- 2169
			return finishUpdate(buildSucceeded) -- 2169
		end -- 2169
	}) -- 2169
	do -- 2170
		local _type_0 = type(req) -- 2170
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2170
		if _tab_0 then -- 2170
			local path -- 2170
			do -- 2170
				local _obj_0 = req.body -- 2170
				local _type_1 = type(_obj_0) -- 2170
				if "table" == _type_1 or "userdata" == _type_1 then -- 2170
					path = _obj_0.path -- 2170
				end -- 2170
			end -- 2170
			if path ~= nil then -- 2170
				local projectRoot = req.body.projectRoot -- 2171
				if Content:isdir(path) then -- 2172
					local projDir = getWaProjectDirFromFile(path) -- 2173
					if projDir then -- 2173
						local message = Wasm:buildWaAsync(projDir) -- 2174
						if message == "" then -- 2175
							return { -- 2176
								success = true -- 2176
							} -- 2176
						else -- 2178
							return { -- 2178
								success = false, -- 2178
								message = message -- 2178
							} -- 2178
						end -- 2175
					end -- 2173
				end -- 2172
				local _exp_0 = Path:getExt(path) -- 2179
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2180
					local content = Content:loadAsync(path) -- 2181
					if content then -- 2181
						local result = godotCheckAsync(path, content, false) -- 2182
						buildSucceeded = result.success and not result.skipped -- 2183
						return { -- 2184
							success = buildSucceeded, -- 2184
							resultCodes = "", -- 2184
							info = result.info -- 2184
						} -- 2184
					end -- 2181
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2185
					if '' == Path:getExt(Path:getName(path)) then -- 2186
						local content = Content:loadAsync(path) -- 2187
						if content then -- 2187
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2188
							if resultCodes then -- 2189
								buildSucceeded = true -- 2190
								return { -- 2191
									success = true, -- 2191
									resultCodes = resultCodes -- 2191
								} -- 2191
							end -- 2189
							return { -- 2192
								success = false, -- 2192
								message = compileError or "Compilation failed" -- 2192
							} -- 2192
						end -- 2187
					end -- 2186
				elseif "wa" == _exp_0 then -- 2193
					local projDir = getWaProjectDirFromFile(path) -- 2194
					if projDir then -- 2194
						local message = Wasm:buildWaAsync(projDir) -- 2195
						if message == "" then -- 2196
							return { -- 2197
								success = true -- 2197
							} -- 2197
						else -- 2199
							return { -- 2199
								success = false, -- 2199
								message = message -- 2199
							} -- 2199
						end -- 2196
					else -- 2201
						return { -- 2201
							success = false, -- 2201
							message = 'Wa file needs a project' -- 2201
						} -- 2201
					end -- 2194
				end -- 2179
			end -- 2170
		end -- 2170
	end -- 2170
	return { -- 2166
		success = false -- 2166
	} -- 2166
end) -- 2166
local extentionLevels = { -- 2204
	vs = 2, -- 2204
	bl = 2, -- 2205
	ts = 1, -- 2206
	tsx = 1, -- 2207
	tl = 1, -- 2208
	yue = 1, -- 2209
	xml = 1, -- 2210
	lua = 0 -- 2211
} -- 2203
local visitAssets -- 2213
visitAssets = function(path, workspace, builtin, recursive) -- 2213
	if recursive == nil then -- 2213
		recursive = true -- 2213
	end -- 2213
	local children = nil -- 2214
	local dirs = Content:getDirs(path) -- 2215
	for _index_0 = 1, #dirs do -- 2216
		local dir = dirs[_index_0] -- 2216
		local dirPath = Path(path, dir) -- 2217
		if workspace then -- 2218
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2219
				goto _continue_0 -- 2220
			end -- 2219
			if isIDEWebViewProfilePath(dirPath) then -- 2221
				goto _continue_0 -- 2221
			end -- 2221
		elseif dir == ".git" or dir == ".godot" then -- 2222
			goto _continue_0 -- 2223
		end -- 2218
		if not children then -- 2224
			children = { } -- 2224
		end -- 2224
		if recursive then -- 2225
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2226
		else -- 2228
			children[#children + 1] = { -- 2229
				key = dirPath, -- 2229
				dir = true, -- 2230
				title = dir, -- 2231
				builtin = builtin, -- 2232
				isLeaf = false -- 2233
			} -- 2228
		end -- 2225
		::_continue_0:: -- 2217
	end -- 2216
	local files = Content:getFiles(path) -- 2235
	local names = { } -- 2236
	for _index_0 = 1, #files do -- 2237
		local file = files[_index_0] -- 2237
		if (".DS_Store" == file) then -- 2238
			goto _continue_1 -- 2239
		end -- 2238
		local ext = Path:getExt(file) -- 2240
		if not extentionLevels[ext] then -- 2241
			names[file] = "" -- 2242
			goto _continue_1 -- 2243
		end -- 2241
		local name = Path:getName(file) -- 2244
		ext = names[name] -- 2245
		if ext then -- 2245
			local lv1 -- 2246
			do -- 2246
				local _exp_0 = extentionLevels[ext] -- 2246
				if _exp_0 ~= nil then -- 2246
					lv1 = _exp_0 -- 2246
				else -- 2246
					lv1 = -1 -- 2246
				end -- 2246
			end -- 2246
			ext = Path:getExt(file) -- 2247
			local lv2 -- 2248
			do -- 2248
				local _exp_0 = extentionLevels[ext] -- 2248
				if _exp_0 ~= nil then -- 2248
					lv2 = _exp_0 -- 2248
				else -- 2248
					lv2 = -1 -- 2248
				end -- 2248
			end -- 2248
			if lv2 > lv1 then -- 2249
				names[name] = ext -- 2250
			elseif lv2 == lv1 then -- 2251
				names[name .. '.' .. ext] = "" -- 2252
			end -- 2249
		else -- 2254
			ext = Path:getExt(file) -- 2254
			if not extentionLevels[ext] then -- 2255
				names[file] = "" -- 2256
			else -- 2258
				names[name] = ext -- 2258
			end -- 2255
		end -- 2245
		::_continue_1:: -- 2238
	end -- 2237
	do -- 2259
		local _accum_0 = { } -- 2259
		local _len_0 = 1 -- 2259
		for name, ext in pairs(names) do -- 2259
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2259
			_len_0 = _len_0 + 1 -- 2259
		end -- 2259
		files = _accum_0 -- 2259
	end -- 2259
	for _index_0 = 1, #files do -- 2260
		local file = files[_index_0] -- 2260
		if not children then -- 2261
			children = { } -- 2261
		end -- 2261
		children[#children + 1] = { -- 2263
			key = Path(path, file), -- 2263
			dir = false, -- 2264
			title = file, -- 2265
			builtin = builtin -- 2266
		} -- 2262
	end -- 2260
	if children then -- 2268
		table.sort(children, function(a, b) -- 2269
			if a.dir == b.dir then -- 2270
				return a.title < b.title -- 2271
			else -- 2273
				return a.dir -- 2273
			end -- 2270
		end) -- 2269
	end -- 2268
	return { -- 2275
		key = path, -- 2275
		dir = true, -- 2276
		title = Path:getFilename(path), -- 2277
		builtin = builtin, -- 2278
		isLeaf = not children, -- 2279
		children = children -- 2280
	} -- 2274
end -- 2213
HttpServer:post("/agent/projects", function() -- 2285
	local root = Content.writablePath -- 2286
	local projects = { -- 2287
		{ -- 2287
			projectRoot = root, -- 2287
			title = Path:getFilename(root) -- 2287
		} -- 2287
	} -- 2287
	local visit -- 2288
	visit = function(node) -- 2288
		if node.key ~= root and node.dir then -- 2289
			local owner = getProjectRootFromPath(node.key, true) -- 2290
			if owner == node.key then -- 2291
				projects[#projects + 1] = { -- 2292
					projectRoot = owner, -- 2292
					title = node.title -- 2292
				} -- 2292
			end -- 2291
		end -- 2289
		local _list_0 = (node.children or { }) -- 2293
		for _index_0 = 1, #_list_0 do -- 2293
			local child = _list_0[_index_0] -- 2293
			if child.dir then -- 2294
				visit(child) -- 2294
			end -- 2294
		end -- 2293
	end -- 2288
	visit(visitAssets(root, true, nil, true)) -- 2295
	return { -- 2296
		success = true, -- 2296
		workingDirectory = root, -- 2296
		projects = projects -- 2296
	} -- 2296
end) -- 2285
HttpServer:post("/assets/children", function(req) -- 2298
	do -- 2299
		local _type_0 = type(req) -- 2299
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2299
		if _tab_0 then -- 2299
			local path -- 2299
			do -- 2299
				local _obj_0 = req.body -- 2299
				local _type_1 = type(_obj_0) -- 2299
				if "table" == _type_1 or "userdata" == _type_1 then -- 2299
					path = _obj_0.path -- 2299
				end -- 2299
			end -- 2299
			if path ~= nil then -- 2299
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2300
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2301
					return { -- 2301
						success = false -- 2301
					} -- 2301
				end -- 2301
				if workspace and isIDEWebViewProfilePath(path) then -- 2302
					return { -- 2302
						success = false -- 2302
					} -- 2302
				end -- 2302
				local node = visitAssets(path, workspace, builtin, false) -- 2303
				return { -- 2304
					success = true, -- 2304
					children = node.children or { } -- 2304
				} -- 2304
			end -- 2299
		end -- 2299
	end -- 2299
	return { -- 2298
		success = false -- 2298
	} -- 2298
end) -- 2298
HttpServer:post("/assets/files", function(req) -- 2306
	do -- 2307
		local _type_0 = type(req) -- 2307
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2307
		if _tab_0 then -- 2307
			local path -- 2307
			do -- 2307
				local _obj_0 = req.body -- 2307
				local _type_1 = type(_obj_0) -- 2307
				if "table" == _type_1 or "userdata" == _type_1 then -- 2307
					path = _obj_0.path -- 2307
				end -- 2307
			end -- 2307
			if path ~= nil then -- 2307
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2308
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2309
				if not (workspace or builtin) then -- 2310
					return { -- 2310
						success = false -- 2310
					} -- 2310
				end -- 2310
				if not (Content:exist(path) and Content:isdir(path)) then -- 2311
					return { -- 2311
						success = false -- 2311
					} -- 2311
				end -- 2311
				if workspace and isIDEWebViewProfilePath(path) then -- 2312
					return { -- 2312
						success = false -- 2312
					} -- 2312
				end -- 2312
				local globs = { -- 2313
					"**", -- 2313
					"!**/.DS_Store", -- 2313
					"!**/.godot/**" -- 2313
				} -- 2313
				if workspace then -- 2314
					globs = { -- 2316
						"**", -- 2316
						"!**/.DS_Store", -- 2316
						"!**/.upload/**", -- 2317
						"!**/.download/**", -- 2317
						"!**/.www/**", -- 2318
						"!**/.build/**", -- 2318
						"!**/.git/**", -- 2319
						"!**/.cache/**", -- 2319
						"!**/.godot/**", -- 2320
						"!**/node_modules/**" -- 2321
					} -- 2315
				end -- 2314
				local files -- 2323
				do -- 2323
					local _accum_0 = { } -- 2323
					local _len_0 = 1 -- 2323
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2323
					for _index_0 = 1, #_list_0 do -- 2323
						local file = _list_0[_index_0] -- 2323
						local fullPath = Path(path, file) -- 2324
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2325
							goto _continue_0 -- 2325
						end -- 2325
						_accum_0[_len_0] = fullPath -- 2326
						_len_0 = _len_0 + 1 -- 2324
						::_continue_0:: -- 2324
					end -- 2323
					files = _accum_0 -- 2323
				end -- 2323
				return { -- 2327
					success = true, -- 2327
					files = files -- 2327
				} -- 2327
			end -- 2307
		end -- 2307
	end -- 2307
	return { -- 2306
		success = false -- 2306
	} -- 2306
end) -- 2306
local _anon_func_6 = function(builtinChildren, workspace, zh) -- 2371
	local _tab_0 = { -- 2371
		{ -- 2372
			key = Path(Content.assetPath), -- 2372
			dir = true, -- 2373
			builtin = true, -- 2374
			title = zh and "内置资源" or "Built-in", -- 2375
			children = builtinChildren -- 2376
		} -- 2371
	} -- 2378
	local _obj_0 = workspace.children or { } -- 2378
	local _idx_0 = #_tab_0 + 1 -- 2378
	for _index_0 = 1, #_obj_0 do -- 2378
		local _value_0 = _obj_0[_index_0] -- 2378
		_tab_0[_idx_0] = _value_0 -- 2378
		_idx_0 = _idx_0 + 1 -- 2378
	end -- 2378
	return _tab_0 -- 2371
end -- 2371
HttpServer:post("/assets", function(req) -- 2329
	local Entry = require("Script.Dev.Entry") -- 2330
	local engineDev = Entry.getEngineDev() -- 2331
	local workspace -- 2332
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2332
		workspace = { } -- 2333
	else -- 2335
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2335
	end -- 2332
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2336
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2337
	readme.title = zh and "说明文档" or "Readme" -- 2338
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2339
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2340
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2341
	tools.title = zh and "开发工具" or "Tools" -- 2342
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2343
	font.title = zh and "字体" or "Font" -- 2344
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2345
	lib.title = zh and "程序库" or "Lib" -- 2346
	if engineDev then -- 2347
		local _list_0 = lib.children -- 2348
		for _index_0 = 1, #_list_0 do -- 2348
			local child = _list_0[_index_0] -- 2348
			if not (child.title == "Dora") then -- 2349
				goto _continue_0 -- 2349
			end -- 2349
			local title = zh and "zh-Hans" or "en" -- 2350
			do -- 2351
				local _accum_0 = { } -- 2351
				local _len_0 = 1 -- 2351
				local _list_1 = child.children -- 2351
				for _index_1 = 1, #_list_1 do -- 2351
					local c = _list_1[_index_1] -- 2351
					if c.title ~= title then -- 2351
						_accum_0[_len_0] = c -- 2351
						_len_0 = _len_0 + 1 -- 2351
					end -- 2351
				end -- 2351
				child.children = _accum_0 -- 2351
			end -- 2351
			break -- 2352
			::_continue_0:: -- 2349
		end -- 2348
	else -- 2354
		local _accum_0 = { } -- 2354
		local _len_0 = 1 -- 2354
		local _list_0 = lib.children -- 2354
		for _index_0 = 1, #_list_0 do -- 2354
			local child = _list_0[_index_0] -- 2354
			if child.title ~= "Dora" then -- 2354
				_accum_0[_len_0] = child -- 2354
				_len_0 = _len_0 + 1 -- 2354
			end -- 2354
		end -- 2354
		lib.children = _accum_0 -- 2354
	end -- 2347
	local builtinChildren = { -- 2355
		readme, -- 2355
		apiDoc, -- 2355
		tools, -- 2355
		font, -- 2355
		lib -- 2355
	} -- 2355
	if engineDev then -- 2356
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2357
		do -- 2358
			local _obj_0 = dev.children -- 2358
			_obj_0[#_obj_0 + 1] = { -- 2359
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2359
				dir = false, -- 2360
				builtin = true, -- 2361
				title = "init.yue" -- 2362
			} -- 2358
		end -- 2358
		builtinChildren[#builtinChildren + 1] = dev -- 2364
	end -- 2356
	return { -- 2366
		key = Content.writablePath, -- 2366
		dir = true, -- 2367
		root = true, -- 2368
		title = "Assets", -- 2369
		children = _anon_func_6(builtinChildren, workspace, zh) -- 2370
	} -- 2365
end) -- 2329
HttpServer:post("/entry/list", function(req) -- 2382
	local Entry = require("Script.Dev.Entry") -- 2383
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2384
	res.success = true -- 2385
	return res -- 2386
end) -- 2382
HttpServer:post("/run/status", function() -- 2388
	local Entry = require("Script.Dev.Entry") -- 2389
	return Entry.getCurrentEntryStatus() -- 2390
end) -- 2388
HttpServer:postSchedule("/run", function(req) -- 2392
	do -- 2393
		local _type_0 = type(req) -- 2393
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2393
		if _tab_0 then -- 2393
			local file -- 2393
			do -- 2393
				local _obj_0 = req.body -- 2393
				local _type_1 = type(_obj_0) -- 2393
				if "table" == _type_1 or "userdata" == _type_1 then -- 2393
					file = _obj_0.file -- 2393
				end -- 2393
			end -- 2393
			if file ~= nil then -- 2393
				if not (type(file) == "string" and file ~= "") then -- 2394
					return { -- 2394
						success = false -- 2394
					} -- 2394
				end -- 2394
				if not Content:isAbsolutePath(file) then -- 2395
					local devFile = Path(Content.writablePath, file) -- 2396
					if Content:exist(devFile) then -- 2397
						file = devFile -- 2397
					end -- 2397
				end -- 2395
				local asProj = req.body.asProj -- 2398
				local isDir = Content:exist(file) and Content:isdir(file) -- 2399
				if isDir and asProj == false then -- 2400
					return { -- 2400
						success = false -- 2400
					} -- 2400
				end -- 2400
				local Entry = require("Script.Dev.Entry") -- 2401
				local workDir -- 2402
				if asProj or (isDir and asProj == nil) then -- 2403
					local projectRoot = req.body.projectRoot -- 2404
					if isDir then -- 2405
						workDir = file -- 2406
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2407
						workDir = projectRoot -- 2408
					else -- 2410
						workDir = getProjectDirFromFile(file) -- 2410
					end -- 2405
					if not (workDir and isProjectRootDir(workDir)) then -- 2411
						return { -- 2411
							success = false, -- 2411
							err = "Project has no Dora init entry." -- 2411
						} -- 2411
					end -- 2411
					Entry.allClear() -- 2412
					local target = Path(workDir, "init") -- 2413
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2414
					local success, err = Entry.enterEntryAsync({ -- 2415
						entryName = "Project", -- 2415
						fileName = target, -- 2415
						workDir = workDir, -- 2415
						projectRoot = workDir, -- 2415
						runKind = "project" -- 2415
					}) -- 2415
					if success and not err and req.body.waitForFrame == true then -- 2416
						local RunTransition = require("Script.Dev.RunTransition") -- 2417
						success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2418
					end -- 2416
					return { -- 2419
						success = success, -- 2419
						target = Path:getName(workDir), -- 2419
						err = err -- 2419
					} -- 2419
				else -- 2421
					workDir = getProjectDirFromFile(file) -- 2421
					if not workDir and Path:getExt(file) == "wasm" then -- 2422
						local parent = Path:getPath(file) -- 2423
						if Content:exist(Path(parent, "wa.mod")) then -- 2424
							workDir = parent -- 2425
						end -- 2424
					end -- 2422
				end -- 2403
				Entry.allClear() -- 2426
				file = Path:replaceExt(file, "") -- 2427
				local entry = { -- 2429
					entryName = Path:getName(file), -- 2429
					fileName = file, -- 2430
					runKind = "file" -- 2431
				} -- 2428
				if workDir then -- 2432
					entry.workDir = workDir -- 2433
					entry.projectRoot = workDir -- 2434
				end -- 2432
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2435
				local success, err = Entry.enterEntryAsync(entry) -- 2436
				if success and not err and req.body.waitForFrame == true then -- 2437
					local RunTransition = require("Script.Dev.RunTransition") -- 2438
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2439
				end -- 2437
				return { -- 2440
					success = success, -- 2440
					err = err -- 2440
				} -- 2440
			end -- 2393
		end -- 2393
	end -- 2393
	return { -- 2392
		success = false -- 2392
	} -- 2392
end) -- 2392
local _anon_func_7 = function(result) -- 2482
	if result.success then -- 2482
		return nil -- 2482
	else -- 2482
		return "PREVIEW_FAILED" -- 2482
	end -- 2482
end -- 2482
HttpServer:postSchedule("/agent/preview", function(req) -- 2442
	local releaseAgent = AgentHost.acquire() -- 2443
	local _ <close> = setmetatable({ }, { -- 2444
		__close = function() -- 2444
			return releaseAgent() -- 2444
		end -- 2444
	}) -- 2444
	do -- 2445
		local _type_0 = type(req) -- 2445
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2445
		if _tab_0 then -- 2445
			local projectRoot -- 2445
			do -- 2445
				local _obj_0 = req.body -- 2445
				local _type_1 = type(_obj_0) -- 2445
				if "table" == _type_1 or "userdata" == _type_1 then -- 2445
					projectRoot = _obj_0.projectRoot -- 2445
				end -- 2445
			end -- 2445
			if projectRoot ~= nil then -- 2445
				if not getProjectSourceRoot(projectRoot) then -- 2446
					return { -- 2446
						success = false, -- 2446
						code = "INVALID_PROJECT", -- 2446
						message = "projectRoot must be an existing absolute directory" -- 2446
					} -- 2446
				end -- 2446
				local entryFile = req.body.entry or "init.lua" -- 2447
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2448
					return { -- 2448
						success = false, -- 2448
						code = "INVALID_ENTRY", -- 2448
						message = "entry must be a non-empty project-relative path" -- 2448
					} -- 2448
				end -- 2448
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2449
					0.5 -- 2449
				} -- 2449
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2450
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2451
					return { -- 2451
						success = false, -- 2451
						code = "INVALID_QUEUE_TIMEOUT", -- 2451
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2451
					} -- 2451
				end -- 2451
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2452
				local AgentOperation = require("Agent.Tool.Operation") -- 2453
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2454
				local requestId = AgentOperation.createOperationId() -- 2455
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2456
				if not enqueued.success then -- 2457
					return { -- 2457
						success = false, -- 2457
						code = "ENTRY_QUEUE_REJECTED", -- 2457
						message = enqueued.message -- 2457
					} -- 2457
				end -- 2457
				local queuedAt = App.runningTime -- 2458
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2459
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2460
						local state = agentEntryRunQueue:get(requestId) -- 2461
						agentEntryRunQueue:cancel(requestId) -- 2462
						return { -- 2464
							success = false, -- 2464
							code = "ENTRY_QUEUE_TIMEOUT", -- 2465
							message = "timed out waiting for the Dora entry runtime", -- 2466
							requestId = requestId, -- 2467
							queuePosition = state.position -- 2468
						} -- 2463
					end -- 2460
					sleep() -- 2469
				end -- 2459
				local queueWaitSeconds = App.runningTime - queuedAt -- 2470
				local _ <close> = setmetatable({ }, { -- 2471
					__close = function() -- 2471
						return agentEntryRunQueue:release(requestId) -- 2471
					end -- 2471
				}) -- 2471
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2472
				local Entry = require("Script.Dev.Entry") -- 2473
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2475
					workDir = projectRoot, -- 2475
					operationId = requestId, -- 2476
					print = function() end -- 2477
				}, Entry) -- 2474
				local result = preview({ -- 2479
					entry = entryFile, -- 2479
					captureAtSeconds = captureAtSeconds -- 2479
				}) -- 2479
				return { -- 2481
					success = result.success, -- 2481
					code = _anon_func_7(result), -- 2482
					message = result.message, -- 2483
					requestId = requestId, -- 2484
					queueWaitSeconds = queueWaitSeconds, -- 2485
					interruptedUserRun = result.interruptedUserRun, -- 2486
					files = result.files, -- 2487
					frames = result.frames -- 2488
				} -- 2480
			end -- 2445
		end -- 2445
	end -- 2445
	return { -- 2442
		success = false, -- 2442
		message = "invalid call" -- 2442
	} -- 2442
end) -- 2442
HttpServer:postSchedule("/agent/command", function(req) -- 2490
	local releaseAgent = AgentHost.acquire() -- 2491
	local _ <close> = setmetatable({ }, { -- 2492
		__close = function() -- 2492
			return releaseAgent() -- 2492
		end -- 2492
	}) -- 2492
	do -- 2493
		local _type_0 = type(req) -- 2493
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2493
		if _tab_0 then -- 2493
			local body = req.body -- 2493
			if body ~= nil then -- 2493
				local projectRoot = body.projectRoot -- 2494
				if not getProjectSourceRoot(projectRoot) then -- 2495
					return { -- 2495
						success = false, -- 2495
						code = "INVALID_PROJECT", -- 2495
						message = "projectRoot must be an existing absolute directory" -- 2495
					} -- 2495
				end -- 2495
				local AgentValidation = require("Agent.Tool.Validation") -- 2496
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2497
				if not validated.success then -- 2498
					return { -- 2498
						success = false, -- 2498
						code = "INVALID_COMMAND", -- 2498
						message = validated.message -- 2498
					} -- 2498
				end -- 2498
				local input = validated.value -- 2499
				local AgentCommand = require("Agent.Tool.Command") -- 2500
				local result = nil -- 2501
				local failure = nil -- 2502
				local promise = AgentCommand.executeCommand({ -- 2504
					workDir = projectRoot, -- 2504
					mode = input.mode, -- 2505
					code = input.code, -- 2506
					command = input.command, -- 2507
					cwd = input.cwd, -- 2508
					timeoutSeconds = input.timeoutSeconds -- 2509
				}) -- 2503
				promise:addCallbacks((function(_, value) -- 2510
					result = value -- 2510
				end), (function(_, err) -- 2510
					failure = tostring(err) -- 2510
				end)) -- 2510
				wait(function() -- 2511
					return result ~= nil or failure ~= nil -- 2511
				end) -- 2511
				if failure then -- 2512
					return { -- 2512
						success = false, -- 2512
						code = "COMMAND_BRIDGE_FAILED", -- 2512
						message = failure -- 2512
					} -- 2512
				end -- 2512
				if not result.success then -- 2513
					result.code = "COMMAND_FAILED" -- 2514
				end -- 2513
				return result -- 2515
			end -- 2493
		end -- 2493
	end -- 2493
	return { -- 2490
		success = false, -- 2490
		code = "INVALID_COMMAND", -- 2490
		message = "invalid call" -- 2490
	} -- 2490
end) -- 2490
HttpServer:postSchedule("/stop", function() -- 2517
	local Entry = require("Script.Dev.Entry") -- 2518
	return { -- 2519
		success = Entry.stop() -- 2519
	} -- 2519
end) -- 2517
local minifyAsync -- 2521
minifyAsync = function(sourcePath, minifyPath) -- 2521
	if not Content:exist(sourcePath) then -- 2522
		return -- 2522
	end -- 2522
	local Entry = require("Script.Dev.Entry") -- 2523
	local errors = { } -- 2524
	local files = Entry.getAllFiles(sourcePath, { -- 2525
		"lua" -- 2525
	}, true) -- 2525
	do -- 2526
		local _accum_0 = { } -- 2526
		local _len_0 = 1 -- 2526
		for _index_0 = 1, #files do -- 2526
			local file = files[_index_0] -- 2526
			if file:sub(1, 1) ~= '.' then -- 2526
				_accum_0[_len_0] = file -- 2526
				_len_0 = _len_0 + 1 -- 2526
			end -- 2526
		end -- 2526
		files = _accum_0 -- 2526
	end -- 2526
	local paths -- 2527
	do -- 2527
		local _tbl_0 = { } -- 2527
		for _index_0 = 1, #files do -- 2527
			local file = files[_index_0] -- 2527
			_tbl_0[Path:getPath(file)] = true -- 2527
		end -- 2527
		paths = _tbl_0 -- 2527
	end -- 2527
	for path in pairs(paths) do -- 2528
		Content:mkdir(Path(minifyPath, path)) -- 2528
	end -- 2528
	local _ <close> = setmetatable({ }, { -- 2529
		__close = function() -- 2529
			package.loaded["luaminify.FormatMini"] = nil -- 2530
			package.loaded["luaminify.ParseLua"] = nil -- 2531
			package.loaded["luaminify.Scope"] = nil -- 2532
			package.loaded["luaminify.Util"] = nil -- 2533
		end -- 2529
	}) -- 2529
	local FormatMini -- 2534
	do -- 2534
		local _obj_0 = require("luaminify") -- 2534
		FormatMini = _obj_0.FormatMini -- 2534
	end -- 2534
	local fileCount = #files -- 2535
	local count = 0 -- 2536
	for _index_0 = 1, #files do -- 2537
		local file = files[_index_0] -- 2537
		thread(function() -- 2538
			local _ <close> = setmetatable({ }, { -- 2539
				__close = function() -- 2539
					count = count + 1 -- 2539
				end -- 2539
			}) -- 2539
			local input = Path(sourcePath, file) -- 2540
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2541
			if Content:exist(input) then -- 2542
				local sourceCodes = Content:loadAsync(input) -- 2543
				local res, err = FormatMini(sourceCodes) -- 2544
				if res then -- 2545
					Content:saveAsync(output, res) -- 2546
					return print("Minify " .. tostring(file)) -- 2547
				else -- 2549
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2549
				end -- 2545
			else -- 2551
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2551
			end -- 2542
		end) -- 2538
		sleep() -- 2552
	end -- 2537
	wait(function() -- 2553
		return count == fileCount -- 2553
	end) -- 2553
	if #errors > 0 then -- 2554
		print(table.concat(errors, '\n')) -- 2555
	end -- 2554
	print("Obfuscation done.") -- 2556
	return files -- 2557
end -- 2521
local zipping = false -- 2559
HttpServer:postSchedule("/zip", function(req) -- 2560
	do -- 2561
		local _type_0 = type(req) -- 2561
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2561
		if _tab_0 then -- 2561
			local path -- 2561
			do -- 2561
				local _obj_0 = req.body -- 2561
				local _type_1 = type(_obj_0) -- 2561
				if "table" == _type_1 or "userdata" == _type_1 then -- 2561
					path = _obj_0.path -- 2561
				end -- 2561
			end -- 2561
			local zipFile -- 2561
			do -- 2561
				local _obj_0 = req.body -- 2561
				local _type_1 = type(_obj_0) -- 2561
				if "table" == _type_1 or "userdata" == _type_1 then -- 2561
					zipFile = _obj_0.zipFile -- 2561
				end -- 2561
			end -- 2561
			local obfuscated -- 2561
			do -- 2561
				local _obj_0 = req.body -- 2561
				local _type_1 = type(_obj_0) -- 2561
				if "table" == _type_1 or "userdata" == _type_1 then -- 2561
					obfuscated = _obj_0.obfuscated -- 2561
				end -- 2561
			end -- 2561
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2561
				if zipping then -- 2562
					goto failed -- 2562
				end -- 2562
				zipping = true -- 2563
				local _ <close> = setmetatable({ }, { -- 2564
					__close = function() -- 2564
						zipping = false -- 2564
					end -- 2564
				}) -- 2564
				if not Content:exist(path) then -- 2565
					goto failed -- 2565
				end -- 2565
				Content:mkdir(Path:getPath(zipFile)) -- 2566
				if obfuscated then -- 2567
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2568
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2569
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2570
					Content:remove(scriptPath) -- 2571
					Content:remove(obfuscatedPath) -- 2572
					Content:remove(tempPath) -- 2573
					Content:mkdir(scriptPath) -- 2574
					Content:mkdir(obfuscatedPath) -- 2575
					Content:mkdir(tempPath) -- 2576
					if not Content:copyAsync(path, tempPath) then -- 2577
						goto failed -- 2577
					end -- 2577
					local Entry = require("Script.Dev.Entry") -- 2578
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2579
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2580
						"tl", -- 2580
						"yue", -- 2580
						"lua", -- 2580
						"ts", -- 2580
						"tsx", -- 2580
						"vs", -- 2580
						"bl", -- 2580
						"xml", -- 2580
						"wa", -- 2580
						"mod" -- 2580
					}, true) -- 2580
					for _index_0 = 1, #scriptFiles do -- 2581
						local file = scriptFiles[_index_0] -- 2581
						Content:remove(Path(tempPath, file)) -- 2582
					end -- 2581
					for _index_0 = 1, #luaFiles do -- 2583
						local file = luaFiles[_index_0] -- 2583
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2584
					end -- 2583
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2585
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2586
					end) then -- 2585
						goto failed -- 2585
					end -- 2585
					return { -- 2587
						success = true -- 2587
					} -- 2587
				else -- 2589
					return { -- 2589
						success = Content:zipAsync(path, zipFile, function(file) -- 2589
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2590
						end) -- 2589
					} -- 2589
				end -- 2567
			end -- 2561
		end -- 2561
	end -- 2561
	::failed:: -- 2591
	return { -- 2560
		success = false -- 2560
	} -- 2560
end) -- 2560
HttpServer:postSchedule("/unzip", function(req) -- 2593
	do -- 2594
		local _type_0 = type(req) -- 2594
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2594
		if _tab_0 then -- 2594
			local zipFile -- 2594
			do -- 2594
				local _obj_0 = req.body -- 2594
				local _type_1 = type(_obj_0) -- 2594
				if "table" == _type_1 or "userdata" == _type_1 then -- 2594
					zipFile = _obj_0.zipFile -- 2594
				end -- 2594
			end -- 2594
			local path -- 2594
			do -- 2594
				local _obj_0 = req.body -- 2594
				local _type_1 = type(_obj_0) -- 2594
				if "table" == _type_1 or "userdata" == _type_1 then -- 2594
					path = _obj_0.path -- 2594
				end -- 2594
			end -- 2594
			if zipFile ~= nil and path ~= nil then -- 2594
				return { -- 2595
					success = Content:unzipAsync(zipFile, path, function(file) -- 2595
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2596
					end) -- 2595
				} -- 2595
			end -- 2594
		end -- 2594
	end -- 2594
	return { -- 2593
		success = false -- 2593
	} -- 2593
end) -- 2593
HttpServer:post("/editing-info", function(req) -- 2598
	local Entry = require("Script.Dev.Entry") -- 2599
	local config = Entry.getConfig() -- 2600
	local _type_0 = type(req) -- 2601
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2601
	local _match_0 = false -- 2601
	if _tab_0 then -- 2601
		local editingInfo -- 2601
		do -- 2601
			local _obj_0 = req.body -- 2601
			local _type_1 = type(_obj_0) -- 2601
			if "table" == _type_1 or "userdata" == _type_1 then -- 2601
				editingInfo = _obj_0.editingInfo -- 2601
			end -- 2601
		end -- 2601
		if editingInfo ~= nil then -- 2601
			_match_0 = true -- 2601
			config.editingInfo = editingInfo -- 2602
			return { -- 2603
				success = true -- 2603
			} -- 2603
		end -- 2601
	end -- 2601
	if not _match_0 then -- 2601
		if not (config.editingInfo ~= nil) then -- 2605
			local folder -- 2606
			if App.locale:match('^zh') then -- 2606
				folder = 'zh-Hans' -- 2606
			else -- 2606
				folder = 'en' -- 2606
			end -- 2606
			config.editingInfo = json.encode({ -- 2608
				index = 0, -- 2608
				files = { -- 2610
					{ -- 2611
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2611
						title = "welcome.md" -- 2612
					} -- 2610
				} -- 2609
			}) -- 2607
		end -- 2605
		return { -- 2616
			success = true, -- 2616
			editingInfo = config.editingInfo -- 2616
		} -- 2616
	end -- 2601
end) -- 2598
HttpServer:post("/command", function(req) -- 2618
	do -- 2619
		local _type_0 = type(req) -- 2619
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2619
		if _tab_0 then -- 2619
			local code -- 2619
			do -- 2619
				local _obj_0 = req.body -- 2619
				local _type_1 = type(_obj_0) -- 2619
				if "table" == _type_1 or "userdata" == _type_1 then -- 2619
					code = _obj_0.code -- 2619
				end -- 2619
			end -- 2619
			local log -- 2619
			do -- 2619
				local _obj_0 = req.body -- 2619
				local _type_1 = type(_obj_0) -- 2619
				if "table" == _type_1 or "userdata" == _type_1 then -- 2619
					log = _obj_0.log -- 2619
				end -- 2619
			end -- 2619
			if code ~= nil and log ~= nil then -- 2619
				emit("AppCommand", code, log) -- 2620
				return { -- 2621
					success = true -- 2621
				} -- 2621
			end -- 2619
		end -- 2619
	end -- 2619
	return { -- 2618
		success = false -- 2618
	} -- 2618
end) -- 2618
HttpServer:post("/log/save", function() -- 2623
	local folder = ".download" -- 2624
	local fullLogFile = "dora_full_logs.txt" -- 2625
	local fullFolder = Path(Content.writablePath, folder) -- 2626
	Content:mkdir(fullFolder) -- 2627
	local logPath = Path(fullFolder, fullLogFile) -- 2628
	if App:saveLog(logPath) then -- 2629
		return { -- 2630
			success = true, -- 2630
			path = Path(folder, fullLogFile) -- 2630
		} -- 2630
	end -- 2629
	return { -- 2623
		success = false -- 2623
	} -- 2623
end) -- 2623
local tailLines -- 2632
tailLines = function(text, count) -- 2632
	local lines = { } -- 2633
	text = text:gsub("\r\n", "\n") -- 2634
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2635
		lines[#lines + 1] = line -- 2636
	end -- 2635
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2637
		table.remove(lines) -- 2638
	end -- 2637
	local start = math.max(1, #lines - count + 1) -- 2639
	local out = { } -- 2640
	for i = start, #lines do -- 2641
		out[#out + 1] = lines[i] -- 2642
	end -- 2641
	return table.concat(out, "\n") -- 2643
end -- 2632
HttpServer:post("/log", function(req) -- 2645
	local count = 100 -- 2646
	if req and req.body and req.body.count ~= nil then -- 2647
		count = req.body.count -- 2648
	end -- 2647
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2649
		return { -- 2650
			success = false, -- 2650
			message = "count must be a positive integer" -- 2650
		} -- 2650
	end -- 2649
	local folder = ".download" -- 2651
	local fullLogFile = "dora_full_logs.txt" -- 2652
	local fullFolder = Path(Content.writablePath, folder) -- 2653
	Content:mkdir(fullFolder) -- 2654
	local logPath = Path(fullFolder, fullLogFile) -- 2655
	if App:saveLog(logPath) then -- 2656
		local text = Content:load(logPath) -- 2657
		if text then -- 2658
			return { -- 2659
				success = true, -- 2659
				log = tailLines(text, count) -- 2659
			} -- 2659
		else -- 2661
			return { -- 2661
				success = false, -- 2661
				message = "failed to read log" -- 2661
			} -- 2661
		end -- 2658
	else -- 2663
		return { -- 2663
			success = false, -- 2663
			message = "failed to save log" -- 2663
		} -- 2663
	end -- 2656
	return { -- 2645
		success = false -- 2645
	} -- 2645
end) -- 2645
HttpServer:post("/yarn/check", function(req) -- 2665
	local yarncompile = require("yarncompile") -- 2666
	do -- 2667
		local _type_0 = type(req) -- 2667
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2667
		if _tab_0 then -- 2667
			local code -- 2667
			do -- 2667
				local _obj_0 = req.body -- 2667
				local _type_1 = type(_obj_0) -- 2667
				if "table" == _type_1 or "userdata" == _type_1 then -- 2667
					code = _obj_0.code -- 2667
				end -- 2667
			end -- 2667
			if code ~= nil then -- 2667
				local jsonObject = json.decode(code) -- 2668
				if jsonObject then -- 2668
					local errors = { } -- 2669
					local _list_0 = jsonObject.nodes -- 2670
					for _index_0 = 1, #_list_0 do -- 2670
						local node = _list_0[_index_0] -- 2670
						local title, body = node.title, node.body -- 2671
						local luaCode, err = yarncompile(body) -- 2672
						if not luaCode then -- 2672
							errors[#errors + 1] = title .. ":" .. err -- 2673
						end -- 2672
					end -- 2670
					return { -- 2674
						success = true, -- 2674
						syntaxError = table.concat(errors, "\n\n") -- 2674
					} -- 2674
				end -- 2668
			end -- 2667
		end -- 2667
	end -- 2667
	return { -- 2665
		success = false -- 2665
	} -- 2665
end) -- 2665
HttpServer:post("/yarn/check-file", function(req) -- 2676
	local yarncompile = require("yarncompile") -- 2677
	do -- 2678
		local _type_0 = type(req) -- 2678
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2678
		if _tab_0 then -- 2678
			local code -- 2678
			do -- 2678
				local _obj_0 = req.body -- 2678
				local _type_1 = type(_obj_0) -- 2678
				if "table" == _type_1 or "userdata" == _type_1 then -- 2678
					code = _obj_0.code -- 2678
				end -- 2678
			end -- 2678
			if code ~= nil then -- 2678
				local res, _, err = yarncompile(code, true) -- 2679
				if not res then -- 2679
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2680
					return { -- 2681
						success = false, -- 2681
						message = message, -- 2681
						line = line, -- 2681
						column = column, -- 2681
						node = node -- 2681
					} -- 2681
				end -- 2679
			end -- 2678
		end -- 2678
	end -- 2678
	return { -- 2676
		success = true -- 2676
	} -- 2676
end) -- 2676
getWaProjectDirFromFile = function(file) -- 2683
	local current -- 2684
	if Content:isdir(file) then -- 2684
		current = file -- 2684
	else -- 2684
		current = Path:getPath(file) -- 2684
	end -- 2684
	if current == "" then -- 2685
		return nil -- 2685
	end -- 2685
	repeat -- 2686
		local modPath = Path(current, "wa.mod") -- 2687
		if Content:exist(modPath) then -- 2688
			return current, modPath -- 2689
		end -- 2688
		local parent = Path:getPath(current) -- 2690
		if parent == "" or parent == current then -- 2691
			break -- 2691
		end -- 2691
		current = parent -- 2692
	until false -- 2686
	return nil -- 2694
end -- 2683
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2696
	do -- 2697
		local _type_0 = type(req) -- 2697
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2697
		if _tab_0 then -- 2697
			local path -- 2697
			do -- 2697
				local _obj_0 = req.body -- 2697
				local _type_1 = type(_obj_0) -- 2697
				if "table" == _type_1 or "userdata" == _type_1 then -- 2697
					path = _obj_0.path -- 2697
				end -- 2697
			end -- 2697
			if path ~= nil then -- 2697
				local projDir = getWaProjectDirFromFile(path) -- 2698
				if projDir then -- 2698
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2699
					if not Content:exist(sourceDoraPath) then -- 2700
						return { -- 2701
							success = false, -- 2701
							message = "missing dora template" -- 2701
						} -- 2701
					end -- 2700
					local targetVendorPath = Path(projDir, "vendor") -- 2702
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2703
					if not Content:exist(targetVendorPath) then -- 2704
						if not Content:mkdir(targetVendorPath) then -- 2705
							return { -- 2706
								success = false, -- 2706
								message = "failed to create vendor folder" -- 2706
							} -- 2706
						end -- 2705
					elseif not Content:isdir(targetVendorPath) then -- 2707
						return { -- 2708
							success = false, -- 2708
							message = "vendor path is not a folder" -- 2708
						} -- 2708
					end -- 2704
					if Content:exist(targetDoraPath) then -- 2709
						if not Content:remove(targetDoraPath) then -- 2710
							return { -- 2711
								success = false, -- 2711
								message = "failed to remove old dora" -- 2711
							} -- 2711
						end -- 2710
					end -- 2709
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2712
						return { -- 2713
							success = false, -- 2713
							message = "failed to copy dora" -- 2713
						} -- 2713
					end -- 2712
					return { -- 2714
						success = true -- 2714
					} -- 2714
				else -- 2716
					return { -- 2716
						success = false, -- 2716
						message = 'Wa file needs a project' -- 2716
					} -- 2716
				end -- 2698
			end -- 2697
		end -- 2697
	end -- 2697
	return { -- 2696
		success = false, -- 2696
		message = "invalid call" -- 2696
	} -- 2696
end) -- 2696
HttpServer:postSchedule("/wa/build", function(req) -- 2718
	do -- 2719
		local _type_0 = type(req) -- 2719
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2719
		if _tab_0 then -- 2719
			local path -- 2719
			do -- 2719
				local _obj_0 = req.body -- 2719
				local _type_1 = type(_obj_0) -- 2719
				if "table" == _type_1 or "userdata" == _type_1 then -- 2719
					path = _obj_0.path -- 2719
				end -- 2719
			end -- 2719
			if path ~= nil then -- 2719
				local projDir = getWaProjectDirFromFile(path) -- 2720
				if projDir then -- 2720
					local message = Wasm:buildWaAsync(projDir) -- 2721
					if message == "" then -- 2722
						return { -- 2723
							success = true -- 2723
						} -- 2723
					else -- 2725
						return { -- 2725
							success = false, -- 2725
							message = message -- 2725
						} -- 2725
					end -- 2722
				else -- 2727
					return { -- 2727
						success = false, -- 2727
						message = 'Wa file needs a project' -- 2727
					} -- 2727
				end -- 2720
			end -- 2719
		end -- 2719
	end -- 2719
	return { -- 2728
		success = false, -- 2728
		message = 'failed to build' -- 2728
	} -- 2728
end) -- 2718
HttpServer:postSchedule("/wa/format", function(req) -- 2730
	do -- 2731
		local _type_0 = type(req) -- 2731
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2731
		if _tab_0 then -- 2731
			local file -- 2731
			do -- 2731
				local _obj_0 = req.body -- 2731
				local _type_1 = type(_obj_0) -- 2731
				if "table" == _type_1 or "userdata" == _type_1 then -- 2731
					file = _obj_0.file -- 2731
				end -- 2731
			end -- 2731
			if file ~= nil then -- 2731
				local code = Wasm:formatWaAsync(file) -- 2732
				if code == "" then -- 2733
					return { -- 2734
						success = false -- 2734
					} -- 2734
				else -- 2736
					return { -- 2736
						success = true, -- 2736
						code = code -- 2736
					} -- 2736
				end -- 2733
			end -- 2731
		end -- 2731
	end -- 2731
	return { -- 2737
		success = false -- 2737
	} -- 2737
end) -- 2730
HttpServer:postSchedule("/wa/create", function(req) -- 2739
	do -- 2740
		local _type_0 = type(req) -- 2740
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2740
		if _tab_0 then -- 2740
			local path -- 2740
			do -- 2740
				local _obj_0 = req.body -- 2740
				local _type_1 = type(_obj_0) -- 2740
				if "table" == _type_1 or "userdata" == _type_1 then -- 2740
					path = _obj_0.path -- 2740
				end -- 2740
			end -- 2740
			if path ~= nil then -- 2740
				if not Content:exist(Path:getPath(path)) then -- 2741
					return { -- 2742
						success = false, -- 2742
						message = "target path not existed" -- 2742
					} -- 2742
				end -- 2741
				if Content:exist(path) then -- 2743
					return { -- 2744
						success = false, -- 2744
						message = "target project folder existed" -- 2744
					} -- 2744
				end -- 2743
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2745
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2746
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2747
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2748
					return { -- 2751
						success = false, -- 2751
						message = "missing template project" -- 2751
					} -- 2751
				end -- 2748
				if not Content:mkdir(path) then -- 2752
					return { -- 2753
						success = false, -- 2753
						message = "failed to create project folder" -- 2753
					} -- 2753
				end -- 2752
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2754
					Content:remove(path) -- 2755
					return { -- 2756
						success = false, -- 2756
						message = "failed to copy template" -- 2756
					} -- 2756
				end -- 2754
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2757
					Content:remove(path) -- 2758
					return { -- 2759
						success = false, -- 2759
						message = "failed to copy template" -- 2759
					} -- 2759
				end -- 2757
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2760
					Content:remove(path) -- 2761
					return { -- 2762
						success = false, -- 2762
						message = "failed to copy template" -- 2762
					} -- 2762
				end -- 2760
				return { -- 2763
					success = true -- 2763
				} -- 2763
			end -- 2740
		end -- 2740
	end -- 2740
	return { -- 2739
		success = false, -- 2739
		message = "invalid call" -- 2739
	} -- 2739
end) -- 2739
local tsSnapshotGlobs = { -- 2766
	"**/*.ts", -- 2766
	"**/*.tsx", -- 2767
	"**/*.lua", -- 2768
	"!**/.*/**", -- 2769
	"!**/node_modules/**", -- 2770
	"!**/CMakeFiles/**" -- 2771
} -- 2765
local luaRuntimeModules -- 2773
do -- 2773
	local modules = { } -- 2774
	for name in pairs(_compilerRuntimeModules or { }) do -- 2775
		modules[#modules + 1] = name -- 2776
	end -- 2775
	local _list_0 = (_loveCompilerModules and _loveCompilerModules() or { }) -- 2777
	for _index_0 = 1, #_list_0 do -- 2777
		local name = _list_0[_index_0] -- 2777
		modules[#modules + 1] = name -- 2778
	end -- 2777
	table.sort(modules) -- 2779
	luaRuntimeModules = modules -- 2780
end -- 2773
HttpServer:post("/ts/runtime-modules", function() -- 2782
	return { -- 2782
		success = true, -- 2782
		luaRuntimeModules = luaRuntimeModules, -- 2782
		assetPath = Content.assetPath -- 2782
	} -- 2782
end) -- 2782
local compilerDeclarationRoot -- 2784
compilerDeclarationRoot = function() -- 2784
	local locale -- 2785
	if App.locale:match('^zh') then -- 2785
		locale = 'zh-Hans' -- 2785
	else -- 2785
		locale = 'en' -- 2785
	end -- 2785
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2786
end -- 2784
local compilerDefaultLib -- 2788
compilerDefaultLib = function() -- 2788
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2788
end -- 2788
local _anon_func_8 = function(file) -- 2825
	local _val_0 = Path:getExt(file) -- 2825
	return "ts" == _val_0 or "tsx" == _val_0 -- 2825
end -- 2825
local collectTSVirtualFiles -- 2790
collectTSVirtualFiles = function(sourceRoot) -- 2790
	local files = { } -- 2791
	local seen = { } -- 2792
	local loaded = { } -- 2793
	local sliceStarted = App.runningTime -- 2796
	local addFile -- 2797
	addFile = function(file, moduleName, virtualFile) -- 2797
		if moduleName == nil then -- 2797
			moduleName = nil -- 2797
		end -- 2797
		if virtualFile == nil then -- 2797
			virtualFile = nil -- 2797
		end -- 2797
		local targetFile = virtualFile or file -- 2798
		do -- 2799
			local entry = seen[targetFile] -- 2799
			if entry then -- 2799
				if moduleName and moduleName ~= "" then -- 2800
					entry.moduleName = moduleName -- 2800
				end -- 2800
				return -- 2801
			end -- 2799
		end -- 2799
		if App.runningTime - sliceStarted >= 0.004 then -- 2802
			sleep() -- 2803
			sliceStarted = App.runningTime -- 2804
		end -- 2802
		if loaded[file] == nil then -- 2805
			loaded[file] = Content:load(file) or false -- 2806
		end -- 2805
		local content = loaded[file] -- 2807
		if content then -- 2807
			local entry = { -- 2808
				file = targetFile, -- 2808
				content = content -- 2808
			} -- 2808
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2809
				entry.sourcePath = file -- 2809
			end -- 2809
			if moduleName and moduleName ~= "" then -- 2810
				entry.moduleName = moduleName -- 2810
			end -- 2810
			seen[targetFile] = entry -- 2811
			files[#files + 1] = entry -- 2812
		end -- 2807
	end -- 2797
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2813
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2814
		local builtinPrefix -- 2816
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2816
			builtinPrefix = "Script/" -- 2817
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2818
			builtinPrefix = "" -- 2819
		else -- 2821
			builtinPrefix = nil -- 2821
		end -- 2816
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2822
		for _index_0 = 1, #_list_0 do -- 2822
			local subFile = _list_0[_index_0] -- 2822
			local file = Path(sourceRoot, subFile) -- 2823
			local moduleName = nil -- 2824
			if builtinPrefix and _anon_func_8(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2825
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2826
				if relative then -- 2826
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2827
				end -- 2826
			end -- 2825
			addFile(file, moduleName) -- 2828
		end -- 2822
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2829
		if Content:isdir(libraryRoot) then -- 2830
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2831
			for _index_0 = 1, #_list_1 do -- 2831
				local subFile = _list_1[_index_0] -- 2831
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2832
			end -- 2831
		end -- 2830
	end -- 2813
	local _list_0 = { -- 2833
		"Dev", -- 2833
		"Tools" -- 2833
	} -- 2833
	for _index_0 = 1, #_list_0 do -- 2833
		local namespace = _list_0[_index_0] -- 2833
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2834
		if Content:isdir(builtinRoot) then -- 2835
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2836
			for _index_1 = 1, #_list_1 do -- 2836
				local subFile = _list_1[_index_1] -- 2836
				local file = Path(builtinRoot, subFile) -- 2837
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2838
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2839
			end -- 2836
		end -- 2835
	end -- 2833
	local declarationRoot = compilerDeclarationRoot() -- 2840
	local _list_1 = Content:getFiles(declarationRoot) -- 2841
	for _index_0 = 1, #_list_1 do -- 2841
		local file = _list_1[_index_0] -- 2841
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2842
			local fullPath = Path(declarationRoot, file) -- 2843
			local moduleName = Path:getName(Path:getName(file)) -- 2844
			addFile(fullPath, moduleName) -- 2845
		end -- 2842
	end -- 2841
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2846
	local lualibBundleTarget -- 2847
	if sourceRoot then -- 2847
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2847
	else -- 2847
		lualibBundleTarget = "lualib_bundle.lua" -- 2847
	end -- 2847
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2848
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2849
	local _list_2 = Content:getFiles(lualibRoot) -- 2850
	for _index_0 = 1, #_list_2 do -- 2850
		local file = _list_2[_index_0] -- 2850
		if Path:getExt(file) == "lua" then -- 2851
			local virtualFile -- 2852
			if sourceRoot then -- 2852
				virtualFile = Path(sourceRoot, "lualib", file) -- 2852
			else -- 2852
				virtualFile = Path("lualib", file) -- 2852
			end -- 2852
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2853
		end -- 2851
	end -- 2850
	return files -- 2854
end -- 2790
local supportsCompilerWebView -- 2856
supportsCompilerWebView = function() -- 2856
	local _val_0 = App.platform -- 2856
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2856
end -- 2856
local projectCompilerScriptRoot -- 2857
projectCompilerScriptRoot = function(sourceRoot) -- 2857
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2858
		return nil -- 2858
	end -- 2858
	return GetProjectScriptRoot(sourceRoot) -- 2859
end -- 2857
local _anon_func_9 = function(file) -- 2863
	local _val_0 = Path:getExt(file) -- 2863
	return "ts" == _val_0 or "tsx" == _val_0 -- 2863
end -- 2863
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2861
	do -- 2862
		local _type_0 = type(req) -- 2862
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2862
		if _tab_0 then -- 2862
			local file -- 2862
			do -- 2862
				local _obj_0 = req.body -- 2862
				local _type_1 = type(_obj_0) -- 2862
				if "table" == _type_1 or "userdata" == _type_1 then -- 2862
					file = _obj_0.file -- 2862
				end -- 2862
			end -- 2862
			if file ~= nil then -- 2862
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_9(file)) then -- 2863
					return invalidArguments -- 2863
				end -- 2863
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2864
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2865
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2866
					return invalidArguments -- 2866
				end -- 2866
				return { -- 2868
					success = true, -- 2868
					projectRoot = snapshotRoot, -- 2869
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2870
					files = collectTSVirtualFiles(snapshotRoot), -- 2871
					luaRuntimeModules = luaRuntimeModules, -- 2872
					assetPath = Content.assetPath, -- 2873
					defaultLibFileName = compilerDefaultLib() -- 2874
				} -- 2867
			end -- 2862
		end -- 2862
	end -- 2862
	return invalidArguments -- 2861
end) -- 2861
local webIDECompilerReady = false -- 2876
local webIDEConnectionGeneration = 0 -- 2877
local tsProbeId = 0 -- 2878
local probeWebIDECompiler -- 2880
probeWebIDECompiler = function(isCancelled) -- 2880
	if HttpServer.wsConnectionCount == 0 then -- 2881
		return false -- 2881
	end -- 2881
	tsProbeId = tsProbeId + 1 -- 2882
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2883
	local generation = webIDEConnectionGeneration -- 2884
	local done, ready = false, false -- 2885
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2886
	local listener = Node() -- 2887
	listener:gslot("AppWS", function(event) -- 2888
		if event.type == "Receive" then -- 2889
			local res = json.decode(event.msg) -- 2890
			if res then -- 2890
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2891
					responses = responses + 1 -- 2892
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2893
					done = ready or responses >= expectedResponses -- 2894
				end -- 2891
			end -- 2890
		end -- 2889
	end) -- 2888
	emit("AppWS", "Send", json.encode({ -- 2895
		name = "TranspileTSProbe", -- 2895
		id = requestId -- 2895
	})) -- 2895
	local deadline = App.runningTime + 5 -- 2896
	wait(function() -- 2897
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2897
	end) -- 2897
	listener:removeFromParent() -- 2898
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2899
	if generation == webIDEConnectionGeneration then -- 2900
		webIDECompilerReady = ready -- 2900
	end -- 2900
	return ready -- 2901
end -- 2880
local compilerConnectionListener = Node() -- 2903
compilerConnectionListener:addTo(Director.systemUI) -- 2905
local _anon_func_10 = function(event) -- 2907
	local _val_0 = event.type -- 2907
	return "Open" == _val_0 or "Close" == _val_0 -- 2907
end -- 2907
compilerConnectionListener:gslot("AppWS", function(event) -- 2906
	if _anon_func_10(event) then -- 2907
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2908
		webIDECompilerReady = false -- 2909
		if HttpServer.wsConnectionCount > 0 then -- 2910
			return thread(function() -- 2911
				return probeWebIDECompiler() -- 2911
			end) -- 2911
		end -- 2910
	end -- 2907
end) -- 2906
local _anon_func_11 = function(res) -- 2979
	if res.success then -- 2979
		return "tool" -- 2979
	else -- 2979
		return res.failureKind -- 2979
	end -- 2979
end -- 2979
local transpileTSFileWithWebIDE -- 2913
do -- 2913
	local tsBuildRequestId = 0 -- 2914
	local webIDECompilerJobs = { } -- 2915
	local snapshotIds = setmetatable({ }, { -- 2916
		__mode = "k" -- 2916
	}) -- 2916
	local previousSnapshot = nil -- 2917
	local packFiles -- 2918
	packFiles = function(files, base) -- 2918
		local contents, contentIds, entries = { }, { }, { } -- 2919
		for _index_0 = 1, #files do -- 2920
			local entry = files[_index_0] -- 2920
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2921
			if base and base[file] == content then -- 2922
				entries[#entries + 1] = { -- 2923
					file = file, -- 2923
					moduleName = moduleName, -- 2923
					sourcePath = sourcePath, -- 2923
					unchanged = true -- 2923
				} -- 2923
				goto _continue_0 -- 2924
			end -- 2922
			local index = contentIds[content] -- 2925
			if not index then -- 2926
				index = #contents + 1 -- 2927
				contents[index] = content -- 2928
				contentIds[content] = index -- 2929
			end -- 2926
			entries[#entries + 1] = { -- 2930
				file = file, -- 2930
				moduleName = moduleName, -- 2930
				sourcePath = sourcePath, -- 2930
				index = index -- 2930
			} -- 2930
			::_continue_0:: -- 2921
		end -- 2920
		return { -- 2931
			contents = contents, -- 2931
			entries = entries -- 2931
		} -- 2931
	end -- 2918
	HttpServer:post("/ts/compiler-job", function(req) -- 2933
		do -- 2934
			local _type_0 = type(req) -- 2934
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2934
			if _tab_0 then -- 2934
				local id -- 2934
				do -- 2934
					local _obj_0 = req.body -- 2934
					local _type_1 = type(_obj_0) -- 2934
					if "table" == _type_1 or "userdata" == _type_1 then -- 2934
						id = _obj_0.id -- 2934
					end -- 2934
				end -- 2934
				if id ~= nil then -- 2934
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2935
					if job then -- 2935
						if not (req.body.packed == true) then -- 2936
							return job -- 2936
						end -- 2936
						local response = { } -- 2937
						for key, value in pairs(job) do -- 2938
							if not (key == "files") then -- 2939
								response[key] = value -- 2939
							end -- 2939
						end -- 2938
						local base = nil -- 2940
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2941
							base = previousSnapshot -- 2942
						end -- 2941
						response.packedFiles = packFiles(job.files, base and base.files) -- 2943
						response.packedFiles.baseId = base and base.id -- 2944
						local byPath = { } -- 2945
						local _list_0 = job.files -- 2946
						for _index_0 = 1, #_list_0 do -- 2946
							local entry = _list_0[_index_0] -- 2946
							byPath[entry.file] = entry.content -- 2947
						end -- 2946
						previousSnapshot = { -- 2948
							id = snapshotIds[job.files], -- 2948
							root = job.projectRoot, -- 2948
							files = byPath -- 2948
						} -- 2948
						return response -- 2949
					end -- 2935
				end -- 2934
			end -- 2934
		end -- 2934
		return { -- 2933
			success = false, -- 2933
			message = "TypeScript compiler job expired" -- 2933
		} -- 2933
	end) -- 2933
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2950
		if not probeWebIDECompiler(isCancelled) then -- 2951
			if isCancelled and isCancelled() then -- 2952
				return { -- 2953
					success = false, -- 2953
					file = file, -- 2953
					message = "build canceled", -- 2953
					interrupted = true -- 2953
				} -- 2953
			end -- 2952
			return { -- 2954
				success = false, -- 2954
				file = file, -- 2954
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2954
				failureKind = "tool" -- 2954
			} -- 2954
		end -- 2951
		tsBuildRequestId = tsBuildRequestId + 1 -- 2955
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2956
		snapshotIds[files] = snapshotIds[files] or requestId -- 2957
		local done = false -- 2958
		local result = nil -- 2959
		local phase = "receiving the source snapshot" -- 2960
		local deadline = App.runningTime + 90 -- 2961
		webIDECompilerJobs[requestId] = { -- 2962
			success = true, -- 2962
			file = file, -- 2962
			content = content, -- 2962
			projectRoot = sourceRoot, -- 2962
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2962
			files = files, -- 2962
			luaRuntimeModules = luaRuntimeModules, -- 2962
			assetPath = Content.assetPath, -- 2962
			defaultLibFileName = compilerDefaultLib() -- 2962
		} -- 2962
		local _ <close> = setmetatable({ }, { -- 2963
			__close = function() -- 2963
				webIDECompilerJobs[requestId] = nil -- 2963
			end -- 2963
		}) -- 2963
		local listener = Node() -- 2964
		listener:gslot("AppWS", function(event) -- 2965
			if event.type == "Receive" then -- 2966
				local res = json.decode(event.msg) -- 2967
				if res then -- 2967
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2968
						phase = "compiling TypeScript" -- 2969
						deadline = App.runningTime + 30 -- 2970
					end -- 2968
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 2971
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2972
							local luaFile = Path:replaceExt(file, "lua") -- 2973
							if Content:save(luaFile, res.luaCode) then -- 2974
								result = { -- 2975
									success = true, -- 2975
									file = file -- 2975
								} -- 2975
							else -- 2977
								result = { -- 2977
									success = false, -- 2977
									file = file, -- 2977
									message = "failed to save " .. tostring(luaFile) -- 2977
								} -- 2977
							end -- 2974
						else -- 2979
							result = { -- 2979
								success = false, -- 2979
								file = file, -- 2979
								message = res.message or "Compiler returned no Lua output", -- 2979
								failureKind = _anon_func_11(res) -- 2979
							} -- 2979
						end -- 2972
						done = true -- 2980
					end -- 2971
				end -- 2967
			end -- 2966
		end) -- 2965
		emit("AppWS", "Send", json.encode({ -- 2981
			name = "TranspileTS", -- 2981
			id = requestId, -- 2981
			snapshotViaHttp = true, -- 2981
			snapshotId = snapshotIds[files], -- 2981
			file = file -- 2981
		})) -- 2981
		wait(function() -- 2982
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2982
		end) -- 2982
		listener:removeFromParent() -- 2983
		if not done then -- 2984
			webIDECompilerReady = false -- 2985
			if isCancelled and isCancelled() then -- 2986
				return { -- 2987
					success = false, -- 2987
					file = file, -- 2987
					message = "build canceled", -- 2987
					interrupted = true -- 2987
				} -- 2987
			end -- 2986
			local message -- 2988
			if HttpServer.wsConnectionCount == 0 then -- 2988
				message = "Web IDE disconnected during TypeScript build" -- 2989
			else -- 2991
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 2991
			end -- 2988
			return { -- 2992
				success = false, -- 2992
				file = file, -- 2992
				message = message, -- 2992
				failureKind = "tool" -- 2992
			} -- 2992
		end -- 2984
		return result -- 2993
	end -- 2950
end -- 2913
local compilerReadyTimeout <const> = 15 -- 2995
local compilerBuildTimeout <const> = 30 -- 2996
local compilerIdleCloseSeconds <const> = 8 -- 2997
local compilerReady = false -- 2998
local compilerRequested = false -- 2999
local compilerFailure = nil -- 3000
local compilerUsers = 0 -- 3001
local compilerCloseGeneration = 0 -- 3002
local compilerJobId = 0 -- 3003
local compilerJobs = { } -- 3004
local compilerResults = { } -- 3005
local compilerInFlight = { } -- 3006
HttpServer:post("/compiler/ready", function() -- 3008
	if not compilerRequested then -- 3009
		return { -- 3009
			success = false -- 3009
		} -- 3009
	end -- 3009
	compilerReady = true -- 3010
	return { -- 3011
		success = true -- 3011
	} -- 3011
end) -- 3008
HttpServer:post("/compiler/failure", function(req) -- 3013
	if not compilerRequested then -- 3014
		return { -- 3014
			success = false -- 3014
		} -- 3014
	end -- 3014
	do -- 3015
		local _type_0 = type(req) -- 3015
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3015
		if _tab_0 then -- 3015
			local message -- 3015
			do -- 3015
				local _obj_0 = req.body -- 3015
				local _type_1 = type(_obj_0) -- 3015
				if "table" == _type_1 or "userdata" == _type_1 then -- 3015
					message = _obj_0.message -- 3015
				end -- 3015
			end -- 3015
			if message ~= nil then -- 3015
				if type(message) == "string" then -- 3016
					compilerFailure = message -- 3017
					compilerReady = false -- 3018
					return { -- 3019
						success = true -- 3019
					} -- 3019
				end -- 3016
			end -- 3015
		end -- 3015
	end -- 3015
	return { -- 3013
		success = false -- 3013
	} -- 3013
end) -- 3013
HttpServer:postSchedule("/compiler/poll", function() -- 3021
	if not compilerRequested then -- 3022
		return { -- 3022
			success = false -- 3022
		} -- 3022
	end -- 3022
	compilerReady = true -- 3023
	local deadline = App.runningTime + 5 -- 3024
	wait(function() -- 3025
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3025
	end) -- 3025
	if not (compilerRequested and not compilerFailure) then -- 3026
		return { -- 3026
			success = false -- 3026
		} -- 3026
	end -- 3026
	local job = table.remove(compilerJobs, 1) -- 3027
	if job then -- 3028
		compilerInFlight[job.id] = true -- 3029
	end -- 3028
	return { -- 3030
		success = true, -- 3030
		job = job -- 3030
	} -- 3030
end) -- 3021
HttpServer:post("/compiler/result", function(req) -- 3032
	do -- 3033
		local _type_0 = type(req) -- 3033
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3033
		if _tab_0 then -- 3033
			local body = req.body -- 3033
			if body ~= nil then -- 3033
				local id = body.id -- 3034
				if not (id and compilerInFlight[id]) then -- 3035
					return { -- 3035
						success = false, -- 3035
						message = "invalid compiler job" -- 3035
					} -- 3035
				end -- 3035
				compilerInFlight[id] = nil -- 3036
				compilerResults[id] = body -- 3037
				return { -- 3038
					success = true -- 3038
				} -- 3038
			end -- 3033
		end -- 3033
	end -- 3033
	return { -- 3032
		success = false -- 3032
	} -- 3032
end) -- 3032
local acquireCompiler -- 3040
acquireCompiler = function() -- 3040
	compilerUsers = compilerUsers + 1 -- 3041
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3042
	if not compilerRequested then -- 3043
		compilerRequested = true -- 3044
		compilerReady = false -- 3045
		compilerFailure = nil -- 3046
		return emit("AppWebView", "/compiler.html", true) -- 3047
	end -- 3043
end -- 3040
local releaseCompiler -- 3049
releaseCompiler = function() -- 3049
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3050
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3051
	if not (compilerUsers == 0) then -- 3052
		return -- 3052
	end -- 3052
	local closeGeneration = compilerCloseGeneration -- 3053
	return thread(function() -- 3054
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3055
		wait(function() -- 3056
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3057
		end) -- 3056
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3062
			compilerRequested = false -- 3063
			compilerReady = false -- 3064
			return emit("AppWebView", "/compiler.html", false) -- 3065
		end -- 3062
	end) -- 3054
end -- 3049
local removeCompilerJob -- 3067
removeCompilerJob = function(id) -- 3067
	for index = #compilerJobs, 1, -1 do -- 3068
		if compilerJobs[index].id == id then -- 3069
			table.remove(compilerJobs, index) -- 3070
		end -- 3069
	end -- 3068
	compilerInFlight[id] = nil -- 3071
	compilerResults[id] = nil -- 3072
end -- 3067
local transpileTSFileWithCompiler -- 3074
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3074
	acquireCompiler() -- 3075
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3076
	wait(function() -- 3077
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3077
	end) -- 3077
	if not compilerReady then -- 3078
		releaseCompiler() -- 3079
		if isCancelled and isCancelled() then -- 3080
			return { -- 3081
				success = false, -- 3081
				file = file, -- 3081
				message = "build canceled", -- 3081
				interrupted = true -- 3081
			} -- 3081
		end -- 3080
		return { -- 3082
			success = false, -- 3082
			file = file, -- 3082
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3082
			failureKind = "tool" -- 3082
		} -- 3082
	end -- 3078
	compilerJobId = compilerJobId + 1 -- 3083
	local jobId = compilerJobId -- 3084
	compilerJobs[#compilerJobs + 1] = { -- 3086
		id = jobId, -- 3086
		file = file, -- 3087
		content = content, -- 3088
		projectRoot = sourceRoot, -- 3089
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3090
		files = files, -- 3091
		luaRuntimeModules = luaRuntimeModules, -- 3092
		assetPath = Content.assetPath, -- 3093
		defaultLibFileName = compilerDefaultLib() -- 3094
	} -- 3085
	local deadline = App.runningTime + compilerBuildTimeout -- 3095
	wait(function() -- 3096
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3096
	end) -- 3096
	local response = compilerResults[jobId] -- 3097
	removeCompilerJob(jobId) -- 3098
	releaseCompiler() -- 3099
	if not response then -- 3100
		if isCancelled and isCancelled() then -- 3101
			return { -- 3102
				success = false, -- 3102
				file = file, -- 3102
				message = "build canceled", -- 3102
				interrupted = true -- 3102
			} -- 3102
		end -- 3101
		return { -- 3103
			success = false, -- 3103
			file = file, -- 3103
			message = compilerFailure or "TypeScript transpile timed out", -- 3103
			failureKind = "tool" -- 3103
		} -- 3103
	end -- 3100
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3104
		local luaFile = Path:replaceExt(file, "lua") -- 3105
		if Content:save(luaFile, response.luaCode) then -- 3106
			return { -- 3107
				success = true, -- 3107
				file = file -- 3107
			} -- 3107
		end -- 3106
		return { -- 3108
			success = false, -- 3108
			file = file, -- 3108
			message = "failed to save " .. tostring(luaFile) -- 3108
		} -- 3108
	end -- 3104
	return { -- 3109
		success = false, -- 3109
		file = file, -- 3109
		message = response.message or "TypeScript transpile failed" -- 3109
	} -- 3109
end -- 3074
local compilerFailureListener = Node() -- 3111
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3112
	compilerFailure = message -- 3113
	compilerReady = false -- 3114
end) -- 3112
local transpileTSFile -- 3116
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3116
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3117
	files = files or collectTSVirtualFiles(sourceRoot) -- 3118
	if HttpServer.wsConnectionCount > 0 then -- 3119
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3120
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3121
			return result -- 3121
		end -- 3121
		webIDECompilerReady = false -- 3122
	end -- 3119
	if supportsCompilerWebView() then -- 3123
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3124
	end -- 3123
	return { -- 3125
		success = false, -- 3125
		file = file, -- 3125
		message = "Web IDE compiler not connected", -- 3125
		failureKind = "tool" -- 3125
	} -- 3125
end -- 3116
local buildTypeScriptFiles -- 3127
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3127
	local messages = { } -- 3128
	local recordResult -- 3129
	recordResult = function(result) -- 3129
		messages[#messages + 1] = result -- 3130
		if onResult then -- 3131
			return onResult(result) -- 3131
		end -- 3131
	end -- 3129
	local fileData = { } -- 3132
	for _index_0 = 1, #files do -- 3133
		local file = files[_index_0] -- 3133
		if "d" == Path:getExt(Path:getName(file)) then -- 3134
			goto _continue_0 -- 3134
		end -- 3134
		local content = Content:load(file) -- 3135
		if content then -- 3135
			if content:match("^%s*<%?xml") then -- 3136
				goto _continue_0 -- 3136
			end -- 3136
			fileData[file] = content -- 3137
			emit("AppWS", "Send", json.encode({ -- 3138
				name = "UpdateFile", -- 3138
				file = file, -- 3138
				exists = true, -- 3138
				content = content, -- 3138
				projectRoot = sourceRoot -- 3138
			})) -- 3138
		else -- 3140
			recordResult({ -- 3140
				success = false, -- 3140
				file = file, -- 3140
				message = "failed to read file" -- 3140
			}) -- 3140
		end -- 3135
		::_continue_0:: -- 3134
	end -- 3133
	if next(fileData) then -- 3141
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3142
		for file, content in pairs(fileData) do -- 3143
			if isCancelled and isCancelled() then -- 3144
				break -- 3144
			end -- 3144
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3145
		end -- 3143
	end -- 3141
	return messages -- 3146
end -- 3127
local _anon_func_12 = function(message, title) -- 3155
	if message then -- 3155
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3155
	else -- 3155
		return "Failed to build " .. tostring(title) -- 3155
	end -- 3155
end -- 3155
local logTypeScriptBuildResult -- 3148
logTypeScriptBuildResult = function(result) -- 3148
	local file = result.file -- 3149
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3150
	if result.success then -- 3151
		return Log("Info", "Built " .. tostring(title)) -- 3152
	else -- 3154
		local message = result.message -- 3154
		return Log("Error", _anon_func_12(message, title)) -- 3155
	end -- 3151
end -- 3148
local buildTypeScriptBatchWithLog -- 3157
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3157
	if #files == 0 then -- 3158
		return { } -- 3158
	end -- 3158
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3159
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3160
end -- 3157
local _anon_func_13 = function(getProjectDirFromFile, isDir, path) -- 3174
	if isDir then -- 3174
		return path -- 3174
	else -- 3174
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3174
	end -- 3174
end -- 3174
local _anon_func_14 = function(path) -- 3177
	local _val_0 = Path:getExt(path) -- 3177
	return "ts" == _val_0 or "tsx" == _val_0 -- 3177
end -- 3177
local _anon_func_15 = function(file) -- 3182
	local _val_0 = Path:getExt(file) -- 3182
	return "ts" == _val_0 or "tsx" == _val_0 -- 3182
end -- 3182
local _anon_func_16 = function(file) -- 3188
	local _val_0 = Path:getExt(file) -- 3188
	return "ts" == _val_0 or "tsx" == _val_0 -- 3188
end -- 3188
HttpServer:postSchedule("/ts/build", function(req) -- 3162
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3163
	local buildSucceeded = false -- 3164
	local _ <close> = setmetatable({ }, { -- 3165
		__close = function() -- 3165
			return finishUpdate(buildSucceeded) -- 3165
		end -- 3165
	}) -- 3165
	do -- 3166
		local _type_0 = type(req) -- 3166
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3166
		if _tab_0 then -- 3166
			local path -- 3166
			do -- 3166
				local _obj_0 = req.body -- 3166
				local _type_1 = type(_obj_0) -- 3166
				if "table" == _type_1 or "userdata" == _type_1 then -- 3166
					path = _obj_0.path -- 3166
				end -- 3166
			end -- 3166
			if path ~= nil then -- 3166
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3167
					return { -- 3168
						success = false, -- 3168
						message = "Web IDE not connected" -- 3168
					} -- 3168
				end -- 3167
				local projectRoot = req.body.projectRoot -- 3169
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3170
				if not Content:exist(path) then -- 3171
					return { -- 3172
						success = false, -- 3172
						message = "path not existed" -- 3172
					} -- 3172
				end -- 3171
				local isDir = Content:isdir(path) -- 3173
				sourceRoot = sourceRoot or _anon_func_13(getProjectDirFromFile, isDir, path) -- 3174
				local messages = { } -- 3175
				if not isDir then -- 3176
					if not (_anon_func_14(path)) then -- 3177
						return { -- 3177
							success = false, -- 3177
							message = "expecting a TypeScript file" -- 3177
						} -- 3177
					end -- 3177
					messages = buildTypeScriptFiles({ -- 3178
						path -- 3178
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3178
				else -- 3179
					local selected = req.body.files -- 3179
					if selected then -- 3179
						if not (type(selected) == "table") then -- 3180
							return { -- 3180
								success = false, -- 3180
								message = "invalid TypeScript targets" -- 3180
							} -- 3180
						end -- 3180
						for _index_0 = 1, #selected do -- 3181
							local file = selected[_index_0] -- 3181
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_15(file)) then -- 3182
								return { -- 3183
									success = false, -- 3183
									message = "TypeScript target must be inside the build directory" -- 3183
								} -- 3183
							end -- 3182
						end -- 3181
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3184
					else -- 3186
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3186
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3187
							"!**/.*/**" -- 3187
						}) -- 3187
						for _index_0 = 1, #_list_0 do -- 3187
							local unit = _list_0[_index_0] -- 3187
							local files -- 3188
							do -- 3188
								local _accum_0 = { } -- 3188
								local _len_0 = 1 -- 3188
								local _list_1 = unit.files -- 3188
								for _index_1 = 1, #_list_1 do -- 3188
									local file = _list_1[_index_1] -- 3188
									if _anon_func_16(file) then -- 3188
										_accum_0[_len_0] = file -- 3188
										_len_0 = _len_0 + 1 -- 3188
									end -- 3188
								end -- 3188
								files = _accum_0 -- 3188
							end -- 3188
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3189
							for _index_1 = 1, #_list_1 do -- 3189
								local result = _list_1[_index_1] -- 3189
								messages[#messages + 1] = result -- 3190
							end -- 3189
						end -- 3187
					end -- 3179
				end -- 3176
				local success = true -- 3191
				for _index_0 = 1, #messages do -- 3192
					local item = messages[_index_0] -- 3192
					if not item.success then -- 3193
						success = false -- 3194
					end -- 3193
				end -- 3192
				local message = nil -- 3195
				if not success then -- 3196
					message = "TypeScript compilation failed" -- 3196
				end -- 3196
				buildSucceeded = success -- 3197
				return { -- 3198
					success = success, -- 3198
					messages = messages, -- 3198
					message = message -- 3198
				} -- 3198
			end -- 3166
		end -- 3166
	end -- 3166
	return { -- 3162
		success = false -- 3162
	} -- 3162
end) -- 3162
HttpServer:post("/download", function(req) -- 3200
	do -- 3201
		local _type_0 = type(req) -- 3201
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3201
		if _tab_0 then -- 3201
			local url -- 3201
			do -- 3201
				local _obj_0 = req.body -- 3201
				local _type_1 = type(_obj_0) -- 3201
				if "table" == _type_1 or "userdata" == _type_1 then -- 3201
					url = _obj_0.url -- 3201
				end -- 3201
			end -- 3201
			local target -- 3201
			do -- 3201
				local _obj_0 = req.body -- 3201
				local _type_1 = type(_obj_0) -- 3201
				if "table" == _type_1 or "userdata" == _type_1 then -- 3201
					target = _obj_0.target -- 3201
				end -- 3201
			end -- 3201
			if url ~= nil and target ~= nil then -- 3201
				local Entry = require("Script.Dev.Entry") -- 3202
				Entry.downloadFile(url, target) -- 3203
				return { -- 3204
					success = true -- 3204
				} -- 3204
			end -- 3201
		end -- 3201
	end -- 3201
	return { -- 3200
		success = false -- 3200
	} -- 3200
end) -- 3200
local isDesktopPlatform -- 3206
isDesktopPlatform = function() -- 3206
	local _val_0 = App.platform -- 3207
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3207
end -- 3206
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3209
local nativeIDEListener = Node() -- 3210
nativeIDEListener:addTo(Director.systemUI) -- 3211
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3212
	nativeIDEState, nativeIDEMessage = state, message -- 3213
end) -- 3212
local _anon_func_17 = function() -- 3216
	local _val_0 = App.platform -- 3216
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3216
end -- 3216
HttpServer:post("/ide", function(req) -- 3215
	if not (_anon_func_17()) then -- 3216
		return { -- 3216
			success = false, -- 3216
			message = "Native IDE is unavailable" -- 3216
		} -- 3216
	end -- 3216
	if not App.webIDEEnabled then -- 3217
		return { -- 3217
			success = false, -- 3217
			message = "Embedded Web IDE is disabled" -- 3217
		} -- 3217
	end -- 3217
	do -- 3218
		local _type_0 = type(req) -- 3218
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3218
		if _tab_0 then -- 3218
			local action -- 3218
			do -- 3218
				local _obj_0 = req.body -- 3218
				local _type_1 = type(_obj_0) -- 3218
				if "table" == _type_1 or "userdata" == _type_1 then -- 3218
					action = _obj_0.action -- 3218
				end -- 3218
			end -- 3218
			if action ~= nil then -- 3218
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3219
					emit("AppWebView", "/ide/" .. action, true) -- 3220
					return { -- 3221
						success = true -- 3221
					} -- 3221
				end -- 3219
			end -- 3218
		end -- 3218
	end -- 3218
	return { -- 3215
		success = false, -- 3215
		message = "invalid IDE action" -- 3215
	} -- 3215
end) -- 3215
local _anon_func_18 = function() -- 3237
	local _val_0 = App.platform -- 3237
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3237
end -- 3237
local getServerStatus -- 3223
getServerStatus = function() -- 3223
	local Entry = require("Script.Dev.Entry") -- 3224
	local running = Entry.getCurrentEntryStatus() -- 3225
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3226
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3227
	return { -- 3229
		success = true, -- 3229
		platform = App.platform, -- 3230
		locale = App.locale, -- 3231
		version = App.version, -- 3232
		url = "http://localhost:8866", -- 3233
		wsConnectionCount = wsConnectionCount, -- 3234
		webIDEConnected = wsConnectionCount > 0, -- 3235
		nativeIDE = { -- 3237
			supported = _anon_func_18(), -- 3237
			enabled = App.webIDEEnabled, -- 3238
			state = nativeIDEState, -- 3239
			message = nativeIDEMessage -- 3240
		}, -- 3236
		typescriptCompiler = { -- 3242
			webIDEReady = webIDECompilerReady, -- 3242
			webIDEGeneration = webIDEConnectionGeneration, -- 3243
			embeddedSupported = supportsCompilerWebView(), -- 3244
			embeddedRequested = compilerRequested, -- 3245
			embeddedReady = compilerReady, -- 3246
			users = compilerUsers, -- 3247
			queuedJobs = #compilerJobs, -- 3248
			failure = compilerFailure -- 3249
		}, -- 3241
		assetPath = Content.assetPath, -- 3250
		writablePath = Content.writablePath, -- 3251
		appPath = Content.appPath, -- 3252
		waTemplateReady = waTemplateReady, -- 3253
		running = running -- 3254
	} -- 3228
end -- 3223
HttpServer:post("/status", function() -- 3257
	return getServerStatus() -- 3258
end) -- 3257
HttpServer:postSchedule("/doctor/fix", function(req) -- 3260
	do -- 3261
		local _type_0 = type(req) -- 3261
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3261
		if _tab_0 then -- 3261
			local openWebIDE -- 3261
			do -- 3261
				local _obj_0 = req.body -- 3261
				local _type_1 = type(_obj_0) -- 3261
				if "table" == _type_1 or "userdata" == _type_1 then -- 3261
					openWebIDE = _obj_0.openWebIDE -- 3261
				end -- 3261
			end -- 3261
			if openWebIDE ~= nil then -- 3261
				if not openWebIDE then -- 3262
					return { -- 3263
						success = false, -- 3263
						message = "nothing to fix" -- 3263
					} -- 3263
				end -- 3262
				local status = getServerStatus() -- 3264
				if status.webIDEConnected then -- 3265
					return { -- 3266
						success = true, -- 3266
						fixed = false, -- 3266
						message = "Web IDE already connected.", -- 3266
						status = status -- 3266
					} -- 3266
				end -- 3265
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3267
				if waitSeconds > 0 then -- 3268
					local deadline = os.time() + waitSeconds -- 3269
					repeat -- 3270
						sleep(0.2) -- 3271
						status = getServerStatus() -- 3272
						if status.webIDEConnected then -- 3273
							return { -- 3274
								success = true, -- 3274
								fixed = false, -- 3274
								reconnected = true, -- 3274
								message = "Web IDE reconnected.", -- 3274
								status = status -- 3274
							} -- 3274
						end -- 3273
					until os.time() >= deadline -- 3270
				end -- 3268
				if not isDesktopPlatform() then -- 3276
					return { -- 3277
						success = false, -- 3277
						message = "opening Web IDE is only supported on desktop platforms", -- 3277
						status = status -- 3277
					} -- 3277
				end -- 3276
				local url = "http://localhost:8866" -- 3278
				App:openURL(url) -- 3279
				status.openedURL = url -- 3280
				return { -- 3281
					success = true, -- 3281
					fixed = true, -- 3281
					message = "Opened Web IDE in the local browser.", -- 3281
					url = url, -- 3281
					status = status -- 3281
				} -- 3281
			end -- 3261
		end -- 3261
	end -- 3261
	return { -- 3260
		success = false, -- 3260
		message = "invalid call" -- 3260
	} -- 3260
end) -- 3260
local status = { } -- 3283
_module_0 = status -- 3284
status.transpileTSFile = transpileTSFile -- 3286
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3287
HttpServer:post("/build/plan", function(req) -- 3289
	do -- 3290
		local _type_0 = type(req) -- 3290
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3290
		if _tab_0 then -- 3290
			local path -- 3290
			do -- 3290
				local _obj_0 = req.body -- 3290
				local _type_1 = type(_obj_0) -- 3290
				if "table" == _type_1 or "userdata" == _type_1 then -- 3290
					path = _obj_0.path -- 3290
				end -- 3290
			end -- 3290
			if path ~= nil then -- 3290
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3291
					return invalidArguments -- 3291
				end -- 3291
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3292
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3293
				do -- 3294
					local _exp_0 = req.body.mode -- 3294
					if "editor" == _exp_0 then -- 3295
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3296
							return invalidArguments -- 3296
						end -- 3296
						return { -- 3297
							success = true, -- 3297
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3297
						} -- 3297
					elseif "cli" == _exp_0 then -- 3298
						return { -- 3299
							success = true, -- 3299
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3299
								"!**/API/**", -- 3299
								"!**/build/**", -- 3299
								"!**/dist/**", -- 3299
								"!**/target/**", -- 3299
								"!**/vendor/**" -- 3299
							}) -- 3299
						} -- 3299
					end -- 3294
				end -- 3294
				return { -- 3300
					success = true, -- 3300
					units = BuildPlan.planDirectoryBuild(path, project) -- 3300
				} -- 3300
			end -- 3290
		end -- 3290
	end -- 3290
	return invalidArguments -- 3289
end) -- 3289
HttpServer:postSchedule("/godot/project", function(req) -- 3303
	do -- 3304
		local _type_0 = type(req) -- 3304
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3304
		if _tab_0 then -- 3304
			local path -- 3304
			do -- 3304
				local _obj_0 = req.body -- 3304
				local _type_1 = type(_obj_0) -- 3304
				if "table" == _type_1 or "userdata" == _type_1 then -- 3304
					path = _obj_0.path -- 3304
				end -- 3304
			end -- 3304
			if path ~= nil then -- 3304
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3305
					return invalidArguments -- 3305
				end -- 3305
				local releaseAgent = AgentHost.acquire() -- 3306
				local _ <close> = setmetatable({ }, { -- 3307
					__close = function() -- 3307
						return releaseAgent() -- 3307
					end -- 3307
				}) -- 3307
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3308
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3309
				if not project then -- 3310
					return { -- 3310
						success = true, -- 3310
						found = false -- 3310
					} -- 3310
				end -- 3310
				if not (req.body.build == true) then -- 3311
					return { -- 3311
						success = true, -- 3311
						found = true, -- 3311
						projectRoot = project -- 3311
					} -- 3311
				end -- 3311
				local result -- 3312
				local promise = GodotBuild.buildGodotProject(project) -- 3313
				local onFulfilled -- 3314
				onFulfilled = function(_, value) -- 3314
					result = value -- 3315
				end -- 3314
				local onRejected -- 3316
				onRejected = function(_, err) -- 3316
					result = { -- 3317
						success = false, -- 3317
						message = tostring(err) -- 3317
					} -- 3317
				end -- 3316
				promise["then"](promise, onFulfilled, onRejected) -- 3318
				wait(function() -- 3319
					return result ~= nil -- 3319
				end) -- 3319
				result.found = true -- 3320
				result.projectRoot = project -- 3321
				return result -- 3322
			end -- 3304
		end -- 3304
	end -- 3304
	return invalidArguments -- 3303
end) -- 3303
status.buildAsync = function(path, projectRoot) -- 3324
	if projectRoot == nil then -- 3324
		projectRoot = nil -- 3324
	end -- 3324
	if not Content:exist(path) then -- 3325
		return { -- 3326
			success = false, -- 3326
			file = path, -- 3326
			message = "file not existed" -- 3326
		} -- 3326
	end -- 3325
	do -- 3327
		local _exp_0 = Path:getExt(path) -- 3327
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3327
			if '' == Path:getExt(Path:getName(path)) then -- 3328
				local content = Content:loadAsync(path) -- 3329
				if content then -- 3329
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3330
					if resultCodes then -- 3331
						return { -- 3332
							success = true, -- 3332
							file = path -- 3332
						} -- 3332
					else -- 3334
						return { -- 3334
							success = false, -- 3334
							file = path, -- 3334
							message = err -- 3334
						} -- 3334
					end -- 3331
				end -- 3329
			end -- 3328
		elseif "lua" == _exp_0 then -- 3335
			local content = Content:loadAsync(path) -- 3336
			if content then -- 3336
				do -- 3337
					local isTIC80 = CheckTIC80Code(content) -- 3337
					if isTIC80 then -- 3337
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3338
					end -- 3337
				end -- 3337
				local success, info -- 3339
				do -- 3339
					local _obj_0 = luaCheck(path, content) -- 3339
					success, info = _obj_0.success, _obj_0.info -- 3339
				end -- 3339
				if success then -- 3340
					return { -- 3341
						success = true, -- 3341
						file = path -- 3341
					} -- 3341
				elseif info and #info > 0 then -- 3342
					local messages = { } -- 3343
					for _index_0 = 1, #info do -- 3344
						local _des_0 = info[_index_0] -- 3344
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3344
						local lineText = "" -- 3345
						if line then -- 3346
							local currentLine = 1 -- 3347
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3348
								if currentLine == line then -- 3349
									lineText = text -- 3350
									break -- 3351
								end -- 3349
								currentLine = currentLine + 1 -- 3352
							end -- 3348
						end -- 3346
						if line then -- 3353
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3354
						else -- 3356
							messages[#messages + 1] = message -- 3356
						end -- 3353
					end -- 3344
					return { -- 3357
						success = false, -- 3357
						file = path, -- 3357
						message = table.concat(messages, "\n") -- 3357
					} -- 3357
				else -- 3359
					return { -- 3359
						success = false, -- 3359
						file = path, -- 3359
						message = "lua check failed" -- 3359
					} -- 3359
				end -- 3340
			end -- 3336
		elseif "yarn" == _exp_0 then -- 3360
			local content = Content:loadAsync(path) -- 3361
			if content then -- 3361
				local res, _, err = yarncompile(content, true) -- 3362
				if res then -- 3362
					return { -- 3363
						success = true, -- 3363
						file = path -- 3363
					} -- 3363
				else -- 3365
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3365
					local lineText = "" -- 3366
					if line then -- 3367
						local currentLine = 1 -- 3368
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3369
							if currentLine == line then -- 3370
								lineText = text -- 3371
								break -- 3372
							end -- 3370
							currentLine = currentLine + 1 -- 3373
						end -- 3369
					end -- 3367
					if node ~= "" then -- 3374
						node = "node: " .. tostring(node) .. ", " -- 3375
					else -- 3376
						node = "" -- 3376
					end -- 3374
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3377
					return { -- 3378
						success = false, -- 3378
						file = path, -- 3378
						message = message -- 3378
					} -- 3378
				end -- 3362
			end -- 3361
		end -- 3327
	end -- 3327
	return { -- 3379
		success = false, -- 3379
		file = path, -- 3379
		message = "invalid file to build" -- 3379
	} -- 3379
end -- 3324
HttpServer:postSchedule("/git/commit-files", function(req) -- 3381
	do -- 3382
		local _type_0 = type(req) -- 3382
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3382
		if _tab_0 then -- 3382
			local body = req.body -- 3382
			if body ~= nil then -- 3382
				local repoPath, commit = body.repoPath, body.commit -- 3383
				if gitInvalidRepoPath(repoPath) then -- 3384
					return { -- 3384
						success = false, -- 3384
						message = "invalid repoPath" -- 3384
					} -- 3384
				end -- 3384
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3385
					return { -- 3385
						success = false, -- 3385
						message = "invalid commit" -- 3385
					} -- 3385
				end -- 3385
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3386
				if not res.success then -- 3387
					return res -- 3387
				end -- 3387
				return { -- 3388
					success = true, -- 3388
					status = res.status, -- 3388
					data = res.status and res.status.data -- 3388
				} -- 3388
			end -- 3382
		end -- 3382
	end -- 3382
	return invalidArguments -- 3381
end) -- 3381
Director.systemScheduler:schedule(once(function() -- 3392
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3393
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3394
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3395
		local storedAsset -- 3398
		storedAsset = function(file) -- 3398
			if Content:exist(file) then -- 3399
				return Content:load(file) -- 3400
			elseif Content:exist(file .. ".gz") then -- 3401
				return Content:load(file .. ".gz") -- 3402
			else -- 3403
				return "" -- 3403
			end -- 3399
		end -- 3398
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3404
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3405
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3406
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3407
		local readyContent = table.concat({ -- 3409
			App.version, -- 3409
			storedAsset(doraWeb), -- 3410
			storedAsset(heavyAssets), -- 3411
			storedAsset(runtimeIndex), -- 3412
			storedAsset(compilerIndex), -- 3413
			storedAsset(manifest) -- 3414
		}, "\n") -- 3408
		local needReload -- 3416
		if Content:exist(doraReady) then -- 3416
			needReload = readyContent ~= Content:load(doraReady) -- 3417
		else -- 3418
			needReload = true -- 3418
		end -- 3416
		if needReload then -- 3419
			Content:remove(Path(Content.appPath, ".www")) -- 3420
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3421
			Content:save(doraReady, readyContent) -- 3425
			print("Dora Dora is ready!") -- 3426
		end -- 3419
	end -- 3395
	if App.platform == "Emscripten" then -- 3427
		status.url = nil -- 3428
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3429
	end -- 3427
	HttpServer:clearStaticCacheControls() -- 3430
	HttpServer:setStaticCacheControl("no-cache") -- 3431
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3432
	if HttpServer:start(8866) then -- 3436
		local localIP = HttpServer.localIP -- 3437
		if localIP == "" then -- 3438
			localIP = "localhost" -- 3438
		end -- 3438
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3439
		return HttpServer:startWS(8868) -- 3440
	else -- 3442
		status.url = nil -- 3442
		return print("8866 Port not available!") -- 3443
	end -- 3436
end)) -- 3392
nativeExportFormats = function(root, cli) -- 3445
	if App.platform == "Web" then -- 3446
		return nil -- 3446
	end -- 3446
	root = Path(root, "") -- 3447
	local relative = relativeToRoot(root, Content.writablePath) -- 3448
	if relative == "" then -- 3449
		return nil -- 3450
	end -- 3449
	if relative then -- 3451
		for part in relative:gmatch("[^/\\]+") do -- 3453
			if part:sub(1, 1) == "." then -- 3454
				return nil -- 3454
			end -- 3454
		end -- 3453
	elseif not cli then -- 3455
		return nil -- 3456
	end -- 3451
	return { -- 3457
		"windows", -- 3457
		"android" -- 3457
	} -- 3457
end -- 3445
nativeExportInfo = function(projectRoot) -- 3459
	local formats = nativeExportFormats(projectRoot) -- 3460
	local legacy -- 3461
	if formats then -- 3461
		local _exp_0 = App.platform -- 3462
		if "Windows" == _exp_0 then -- 3463
			legacy = "windows" -- 3463
		elseif "Android" == _exp_0 then -- 3464
			legacy = "android" -- 3464
		end -- 3462
	end -- 3461
	return { -- 3465
		success = true, -- 3465
		found = true, -- 3465
		projectRoot = projectRoot, -- 3465
		title = Path:getFilename(projectRoot), -- 3465
		nativeExports = formats, -- 3465
		nativeExport = legacy, -- 3465
		androidExportOnDevice = App.platform == "Android" -- 3465
	} -- 3465
end -- 3459
local nativeExporting = false -- 3468
local exportTemplateJobs = { } -- 3469
local _anon_func_19 = function(format, formats) -- 3476
	for _index_0 = 1, #formats do -- 3476
		if formats[_index_0] == format then -- 3476
			return true -- 3476
		end -- 3476
	end -- 3476
	return false -- 3476
end -- 3476
local _anon_func_20 = function() -- 3478
	local _val_0 = App.platform -- 3478
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3478
end -- 3478
local _anon_func_21 = function(file) -- 3488
	local _val_0 = Path:getExt(file) -- 3488
	return "lua" == _val_0 or "yue" == _val_0 or "tl" == _val_0 or "xml" == _val_0 or "wasm" == _val_0 -- 3488
end -- 3488
local exportGame -- 3471
exportGame = function(req, signing, job) -- 3471
	do -- 3472
		local _type_0 = type(req) -- 3472
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3472
		if _tab_0 then -- 3472
			local path -- 3472
			do -- 3472
				local _obj_0 = req.body -- 3472
				local _type_1 = type(_obj_0) -- 3472
				if "table" == _type_1 or "userdata" == _type_1 then -- 3472
					path = _obj_0.path -- 3472
				end -- 3472
			end -- 3472
			local format -- 3472
			do -- 3472
				local _obj_0 = req.body -- 3472
				local _type_1 = type(_obj_0) -- 3472
				if "table" == _type_1 or "userdata" == _type_1 then -- 3472
					format = _obj_0.format -- 3472
				end -- 3472
			end -- 3472
			if path ~= nil and format ~= nil then -- 3472
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3473
					return invalidArguments -- 3473
				end -- 3473
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3474
				local web -- 3475
				web = ("html" == format or "http" == format) -- 3475
				if not (formats and (web or (#formats > 0 and _anon_func_19(format, formats))) and isProjectRootDir(path)) then -- 3476
					return invalidArguments -- 3476
				end -- 3476
				if signing then -- 3477
					if not (format == "android" and _anon_func_20()) then -- 3478
						return invalidArguments -- 3478
					end -- 3478
					local android = req.body.android -- 3479
					if not (type(android) == "table" and type(android.game) == "table") then -- 3480
						return invalidArguments -- 3480
					end -- 3480
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3481
						return invalidArguments -- 3481
					end -- 3481
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3482
						return invalidArguments -- 3482
					end -- 3482
				elseif format == "android" and App.platform ~= "Android" then -- 3483
					return { -- 3484
						success = false, -- 3484
						message = "Use the local APK signing endpoint" -- 3484
					} -- 3484
				end -- 3477
				local zh = App.locale:match("^zh") -- 3485
				local entry -- 3486
				local _list_0 = Content:getFiles(path) -- 3487
				for _index_0 = 1, #_list_0 do -- 3487
					local file = _list_0[_index_0] -- 3487
					if Path:getName(file):lower() == "init" and _anon_func_21(file) then -- 3488
						entry = Path(path, Path:replaceExt(file, "")) -- 3489
						break -- 3490
					end -- 3488
				end -- 3487
				if not entry then -- 3491
					return { -- 3492
						success = false, -- 3492
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3492
					} -- 3492
				end -- 3491
				local template -- 3493
				if job then -- 3494
					template = { -- 3496
						chooseSource = function(target, message) -- 3496
							job.target = target -- 3497
							job.attempt = (job.attempt or 0) + 1 -- 3498
							job.message = message -- 3499
							job.source = nil -- 3500
							job.progress = 0 -- 3501
							local expires = App.runningTime + 180 -- 3502
							wait(function() -- 3503
								return job.source or job.canceled or App.runningTime >= expires -- 3503
							end) -- 3503
							if not (job.source or job.canceled) then -- 3504
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3505
							end -- 3504
							return job.source -- 3506
						end, -- 3496
						onProgress = function(status) -- 3507
							job.progress = status.progress -- 3508
							if status.progress >= 1 then -- 3509
								job.target = nil -- 3509
							end -- 3509
						end -- 3507
					} -- 3495
				end -- 3494
				local title = Path:getFilename(path) -- 3511
				local exporter = require("Script.Dev.NativeGameExport") -- 3512
				if format == "android" and not signing then -- 3513
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3514
					if ok then -- 3515
						return { -- 3515
							success = true -- 3515
						} -- 3515
					end -- 3515
					return { -- 3516
						success = false, -- 3516
						canceled = job and job.canceled, -- 3516
						message = tostring(result) -- 3516
					} -- 3516
				end -- 3513
				local newId = require("dora.new_game_id") -- 3517
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3518
				if not Content:mkdir(destination) then -- 3519
					return { -- 3520
						success = false, -- 3520
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3520
					} -- 3520
				end -- 3519
				local ok, result = pcall(function() -- 3521
					if format == "windows" then -- 3522
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3523
						return { -- 3524
							success = true, -- 3524
							archive = archive -- 3524
						} -- 3524
					end -- 3522
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3525
					return { -- 3526
						success = true, -- 3526
						archive = archive, -- 3526
						signingKey = signingKey -- 3526
					} -- 3526
				end) -- 3521
				if ok then -- 3527
					return result -- 3527
				end -- 3527
				Content:remove(destination) -- 3528
				return { -- 3529
					success = false, -- 3529
					canceled = job and job.canceled, -- 3529
					message = tostring(result) -- 3529
				} -- 3529
			end -- 3472
		end -- 3472
	end -- 3472
	return invalidArguments -- 3530
end -- 3471
local releaseExportJob -- 3532
releaseExportJob = function(job, removeArchive) -- 3532
	exportTemplateJobs[job.id] = nil -- 3533
	if removeArchive and job.result.archive then -- 3534
		Content:remove(Path:getPath(job.result.archive)) -- 3535
	end -- 3534
	job.result = nil -- 3536
end -- 3532
local handleNativeExport -- 3538
handleNativeExport = function(req, signing) -- 3538
	if signing == nil then -- 3538
		signing = false -- 3538
	end -- 3538
	local body = req.body -- 3539
	if not (type(body) == "table") then -- 3540
		return invalidArguments -- 3540
	end -- 3540
	local id = body.templateJob -- 3541
	if id ~= nil then -- 3542
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3543
			return invalidArguments -- 3543
		end -- 3543
	end -- 3542
	do -- 3544
		local action = body.templateAction -- 3544
		if action then -- 3544
			local job = exportTemplateJobs[id] -- 3545
			if not (job and job.signing == signing) then -- 3546
				return invalidArguments -- 3546
			end -- 3546
			if action == "status" then -- 3547
				local result = job.result -- 3548
				if result then -- 3548
					if body.retainResult == true then -- 3549
						if not job.read then -- 3551
							job.read = true -- 3552
							job.expires = App.runningTime + 21 * 60 -- 3553
						end -- 3551
					else -- 3555
						releaseExportJob(job, false) -- 3556
					end -- 3549
					return { -- 3557
						success = true, -- 3557
						result = result, -- 3557
						retained = body.retainResult == true -- 3557
					} -- 3557
				end -- 3548
			elseif action == "finish" then -- 3558
				if not (job.result and job.read) then -- 3559
					return invalidArguments -- 3559
				end -- 3559
				releaseExportJob(job, true) -- 3560
				return { -- 3561
					success = true -- 3561
				} -- 3561
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3562
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3563
					return invalidArguments -- 3563
				end -- 3563
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3564
					return invalidArguments -- 3564
				end -- 3564
				if action == "cancel" then -- 3565
					job.canceled = true -- 3566
				else -- 3568
					job.source = action -- 3568
					job.message = nil -- 3569
				end -- 3565
			else -- 3571
				return invalidArguments -- 3571
			end -- 3547
			return { -- 3572
				success = true, -- 3572
				target = job.target, -- 3572
				source = job.source, -- 3572
				progress = job.progress, -- 3572
				canceled = job.canceled, -- 3572
				attempt = job.attempt, -- 3572
				message = job.message -- 3572
			} -- 3572
		end -- 3544
	end -- 3544
	do -- 3573
		local existing = exportTemplateJobs[id] -- 3573
		if existing then -- 3573
			if not (existing.signing == signing) then -- 3574
				return invalidArguments -- 3574
			end -- 3574
			return { -- 3575
				success = true, -- 3575
				pending = true -- 3575
			} -- 3575
		end -- 3573
	end -- 3573
	if nativeExporting then -- 3576
		local zh = App.locale:match("^zh") -- 3577
		return { -- 3578
			success = false, -- 3578
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3578
		} -- 3578
	end -- 3576
	nativeExporting = true -- 3579
	if not id then -- 3580
		local _ <close> = setmetatable({ }, { -- 3581
			__close = function() -- 3581
				nativeExporting = false -- 3581
			end -- 3581
		}) -- 3581
		return exportGame(req, signing) -- 3582
	end -- 3580
	local job = { -- 3583
		id = id, -- 3583
		signing = signing -- 3583
	} -- 3583
	exportTemplateJobs[id] = job -- 3584
	Director.systemScheduler:schedule(once(function() -- 3587
		local ok, result = pcall(exportGame, req, signing, job) -- 3588
		req = nil -- 3589
		job.result = ok and result or { -- 3590
			success = false, -- 3590
			message = tostring(result) -- 3590
		} -- 3590
		result = nil -- 3591
		nativeExporting = false -- 3592
		job.expires = App.runningTime + 120 -- 3593
		while exportTemplateJobs[id] == job do -- 3594
			local remaining = job.expires - App.runningTime -- 3595
			if remaining <= 0 then -- 3596
				releaseExportJob(job, true) -- 3597
				break -- 3598
			end -- 3596
			sleep(remaining) -- 3599
		end -- 3594
	end)) -- 3587
	return { -- 3600
		success = true, -- 3600
		pending = true -- 3600
	} -- 3600
end -- 3538
HttpServer:postSchedule("/native-game/export", function(req) -- 3602
	return handleNativeExport(req) -- 3602
end) -- 3602
HttpServer:postSchedule("/native-game/sign", function(req) -- 3603
	return handleNativeExport(req, true) -- 3603
end) -- 3603
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3605
return _module_0 -- 1
