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
HttpServer:post("/agent/projects", function() -- 2303
	local root = Content.writablePath -- 2304
	local projects = { -- 2305
		{ -- 2305
			projectRoot = root, -- 2305
			title = Path:getFilename(root) -- 2305
		} -- 2305
	} -- 2305
	local visit -- 2306
	visit = function(node) -- 2306
		if node.key ~= root and node.dir then -- 2307
			local owner = getProjectRootFromPath(node.key, true) -- 2308
			if owner == node.key then -- 2309
				projects[#projects + 1] = { -- 2310
					projectRoot = owner, -- 2310
					title = node.title -- 2310
				} -- 2310
			end -- 2309
		end -- 2307
		local _list_0 = (node.children or { }) -- 2311
		for _index_0 = 1, #_list_0 do -- 2311
			local child = _list_0[_index_0] -- 2311
			if child.dir then -- 2312
				visit(child) -- 2312
			end -- 2312
		end -- 2311
	end -- 2306
	visit(visitAssets(root, true, nil, true)) -- 2313
	return { -- 2314
		success = true, -- 2314
		workingDirectory = root, -- 2314
		projects = projects -- 2314
	} -- 2314
end) -- 2303
HttpServer:post("/assets/children", function(req) -- 2316
	do -- 2317
		local _type_0 = type(req) -- 2317
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2317
		if _tab_0 then -- 2317
			local path -- 2317
			do -- 2317
				local _obj_0 = req.body -- 2317
				local _type_1 = type(_obj_0) -- 2317
				if "table" == _type_1 or "userdata" == _type_1 then -- 2317
					path = _obj_0.path -- 2317
				end -- 2317
			end -- 2317
			if path ~= nil then -- 2317
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2318
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2319
					return { -- 2319
						success = false -- 2319
					} -- 2319
				end -- 2319
				if workspace and isIDEWebViewProfilePath(path) then -- 2320
					return { -- 2320
						success = false -- 2320
					} -- 2320
				end -- 2320
				local node = visitAssets(path, workspace, builtin, false) -- 2321
				return { -- 2322
					success = true, -- 2322
					children = node.children or { } -- 2322
				} -- 2322
			end -- 2317
		end -- 2317
	end -- 2317
	return { -- 2316
		success = false -- 2316
	} -- 2316
end) -- 2316
HttpServer:post("/assets/files", function(req) -- 2324
	do -- 2325
		local _type_0 = type(req) -- 2325
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2325
		if _tab_0 then -- 2325
			local path -- 2325
			do -- 2325
				local _obj_0 = req.body -- 2325
				local _type_1 = type(_obj_0) -- 2325
				if "table" == _type_1 or "userdata" == _type_1 then -- 2325
					path = _obj_0.path -- 2325
				end -- 2325
			end -- 2325
			if path ~= nil then -- 2325
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2326
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2327
				if not (workspace or builtin) then -- 2328
					return { -- 2328
						success = false -- 2328
					} -- 2328
				end -- 2328
				if not (Content:exist(path) and Content:isdir(path)) then -- 2329
					return { -- 2329
						success = false -- 2329
					} -- 2329
				end -- 2329
				if workspace and isIDEWebViewProfilePath(path) then -- 2330
					return { -- 2330
						success = false -- 2330
					} -- 2330
				end -- 2330
				local globs = { -- 2331
					"**", -- 2331
					"!**/.DS_Store", -- 2331
					"!**/.godot/**" -- 2331
				} -- 2331
				if workspace then -- 2332
					globs = { -- 2334
						"**", -- 2334
						"!**/.DS_Store", -- 2334
						"!**/.upload/**", -- 2335
						"!**/.download/**", -- 2335
						"!**/.www/**", -- 2336
						"!**/.build/**", -- 2336
						"!**/.git/**", -- 2337
						"!**/.cache/**", -- 2337
						"!**/.godot/**", -- 2338
						"!**/node_modules/**" -- 2339
					} -- 2333
				end -- 2332
				local files -- 2341
				do -- 2341
					local _accum_0 = { } -- 2341
					local _len_0 = 1 -- 2341
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2341
					for _index_0 = 1, #_list_0 do -- 2341
						local file = _list_0[_index_0] -- 2341
						local fullPath = Path(path, file) -- 2342
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2343
							goto _continue_0 -- 2343
						end -- 2343
						_accum_0[_len_0] = fullPath -- 2344
						_len_0 = _len_0 + 1 -- 2342
						::_continue_0:: -- 2342
					end -- 2341
					files = _accum_0 -- 2341
				end -- 2341
				return { -- 2345
					success = true, -- 2345
					files = files -- 2345
				} -- 2345
			end -- 2325
		end -- 2325
	end -- 2325
	return { -- 2324
		success = false -- 2324
	} -- 2324
end) -- 2324
local _anon_func_6 = function(builtinChildren, workspace, zh) -- 2389
	local _tab_0 = { -- 2389
		{ -- 2390
			key = Path(Content.assetPath), -- 2390
			dir = true, -- 2391
			builtin = true, -- 2392
			title = zh and "内置资源" or "Built-in", -- 2393
			children = builtinChildren -- 2394
		} -- 2389
	} -- 2396
	local _obj_0 = workspace.children or { } -- 2396
	local _idx_0 = #_tab_0 + 1 -- 2396
	for _index_0 = 1, #_obj_0 do -- 2396
		local _value_0 = _obj_0[_index_0] -- 2396
		_tab_0[_idx_0] = _value_0 -- 2396
		_idx_0 = _idx_0 + 1 -- 2396
	end -- 2396
	return _tab_0 -- 2389
end -- 2389
HttpServer:post("/assets", function(req) -- 2347
	local Entry = require("Script.Dev.Entry") -- 2348
	local engineDev = Entry.getEngineDev() -- 2349
	local workspace -- 2350
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2350
		workspace = { } -- 2351
	else -- 2353
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2353
	end -- 2350
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2354
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2355
	readme.title = zh and "说明文档" or "Readme" -- 2356
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2357
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2358
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2359
	tools.title = zh and "开发工具" or "Tools" -- 2360
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2361
	font.title = zh and "字体" or "Font" -- 2362
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2363
	lib.title = zh and "程序库" or "Lib" -- 2364
	if engineDev then -- 2365
		local _list_0 = lib.children -- 2366
		for _index_0 = 1, #_list_0 do -- 2366
			local child = _list_0[_index_0] -- 2366
			if not (child.title == "Dora") then -- 2367
				goto _continue_0 -- 2367
			end -- 2367
			local title = zh and "zh-Hans" or "en" -- 2368
			do -- 2369
				local _accum_0 = { } -- 2369
				local _len_0 = 1 -- 2369
				local _list_1 = child.children -- 2369
				for _index_1 = 1, #_list_1 do -- 2369
					local c = _list_1[_index_1] -- 2369
					if c.title ~= title then -- 2369
						_accum_0[_len_0] = c -- 2369
						_len_0 = _len_0 + 1 -- 2369
					end -- 2369
				end -- 2369
				child.children = _accum_0 -- 2369
			end -- 2369
			break -- 2370
			::_continue_0:: -- 2367
		end -- 2366
	else -- 2372
		local _accum_0 = { } -- 2372
		local _len_0 = 1 -- 2372
		local _list_0 = lib.children -- 2372
		for _index_0 = 1, #_list_0 do -- 2372
			local child = _list_0[_index_0] -- 2372
			if child.title ~= "Dora" then -- 2372
				_accum_0[_len_0] = child -- 2372
				_len_0 = _len_0 + 1 -- 2372
			end -- 2372
		end -- 2372
		lib.children = _accum_0 -- 2372
	end -- 2365
	local builtinChildren = { -- 2373
		readme, -- 2373
		apiDoc, -- 2373
		tools, -- 2373
		font, -- 2373
		lib -- 2373
	} -- 2373
	if engineDev then -- 2374
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2375
		do -- 2376
			local _obj_0 = dev.children -- 2376
			_obj_0[#_obj_0 + 1] = { -- 2377
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2377
				dir = false, -- 2378
				builtin = true, -- 2379
				title = "init.yue" -- 2380
			} -- 2376
		end -- 2376
		builtinChildren[#builtinChildren + 1] = dev -- 2382
	end -- 2374
	return { -- 2384
		key = Content.writablePath, -- 2384
		dir = true, -- 2385
		root = true, -- 2386
		title = "Assets", -- 2387
		children = _anon_func_6(builtinChildren, workspace, zh) -- 2388
	} -- 2383
end) -- 2347
HttpServer:post("/entry/list", function(req) -- 2400
	local Entry = require("Script.Dev.Entry") -- 2401
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2402
	res.success = true -- 2403
	return res -- 2404
end) -- 2400
HttpServer:post("/run/status", function() -- 2406
	local Entry = require("Script.Dev.Entry") -- 2407
	return Entry.getCurrentEntryStatus() -- 2408
end) -- 2406
HttpServer:postSchedule("/run", function(req) -- 2410
	do -- 2411
		local _type_0 = type(req) -- 2411
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2411
		if _tab_0 then -- 2411
			local file -- 2411
			do -- 2411
				local _obj_0 = req.body -- 2411
				local _type_1 = type(_obj_0) -- 2411
				if "table" == _type_1 or "userdata" == _type_1 then -- 2411
					file = _obj_0.file -- 2411
				end -- 2411
			end -- 2411
			if file ~= nil then -- 2411
				if not (type(file) == "string" and file ~= "") then -- 2412
					return { -- 2412
						success = false -- 2412
					} -- 2412
				end -- 2412
				if not Content:isAbsolutePath(file) then -- 2413
					local devFile = Path(Content.writablePath, file) -- 2414
					if Content:exist(devFile) then -- 2415
						file = devFile -- 2415
					end -- 2415
				end -- 2413
				local asProj = req.body.asProj -- 2416
				local isDir = Content:exist(file) and Content:isdir(file) -- 2417
				if isDir and asProj == false then -- 2418
					return { -- 2418
						success = false -- 2418
					} -- 2418
				end -- 2418
				local Entry = require("Script.Dev.Entry") -- 2419
				local workDir -- 2420
				if asProj or (isDir and asProj == nil) then -- 2421
					local projectRoot = req.body.projectRoot -- 2422
					if isDir then -- 2423
						workDir = file -- 2424
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2425
						workDir = projectRoot -- 2426
					else -- 2428
						workDir = getProjectDirFromFile(file) -- 2428
					end -- 2423
					if not (workDir and isProjectRootDir(workDir)) then -- 2429
						return { -- 2429
							success = false, -- 2429
							err = "Project has no Dora init entry." -- 2429
						} -- 2429
					end -- 2429
					Entry.allClear() -- 2430
					local target = Path(workDir, "init") -- 2431
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2432
					local success, err = Entry.enterEntryAsync({ -- 2433
						entryName = "Project", -- 2433
						fileName = target, -- 2433
						workDir = workDir, -- 2433
						projectRoot = workDir, -- 2433
						runKind = "project" -- 2433
					}) -- 2433
					if success and not err and req.body.waitForFrame == true then -- 2434
						local RunTransition = require("Script.Dev.RunTransition") -- 2435
						success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2436
					end -- 2434
					return { -- 2437
						success = success, -- 2437
						target = Path:getName(workDir), -- 2437
						err = err -- 2437
					} -- 2437
				else -- 2439
					workDir = getProjectDirFromFile(file) -- 2439
					if not workDir and Path:getExt(file) == "wasm" then -- 2440
						local parent = Path:getPath(file) -- 2441
						if Content:exist(Path(parent, "wa.mod")) then -- 2442
							workDir = parent -- 2443
						end -- 2442
					end -- 2440
				end -- 2421
				Entry.allClear() -- 2444
				file = Path:replaceExt(file, "") -- 2445
				local entry = { -- 2447
					entryName = Path:getName(file), -- 2447
					fileName = file, -- 2448
					runKind = "file" -- 2449
				} -- 2446
				if workDir then -- 2450
					entry.workDir = workDir -- 2451
					entry.projectRoot = workDir -- 2452
				end -- 2450
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2453
				local success, err = Entry.enterEntryAsync(entry) -- 2454
				if success and not err and req.body.waitForFrame == true then -- 2455
					local RunTransition = require("Script.Dev.RunTransition") -- 2456
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2457
				end -- 2455
				return { -- 2458
					success = success, -- 2458
					err = err -- 2458
				} -- 2458
			end -- 2411
		end -- 2411
	end -- 2411
	return { -- 2410
		success = false -- 2410
	} -- 2410
end) -- 2410
local _anon_func_7 = function(result) -- 2500
	if result.success then -- 2500
		return nil -- 2500
	else -- 2500
		return "PREVIEW_FAILED" -- 2500
	end -- 2500
end -- 2500
HttpServer:postSchedule("/agent/preview", function(req) -- 2460
	local releaseAgent = AgentHost.acquire() -- 2461
	local _ <close> = setmetatable({ }, { -- 2462
		__close = function() -- 2462
			return releaseAgent() -- 2462
		end -- 2462
	}) -- 2462
	do -- 2463
		local _type_0 = type(req) -- 2463
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2463
		if _tab_0 then -- 2463
			local projectRoot -- 2463
			do -- 2463
				local _obj_0 = req.body -- 2463
				local _type_1 = type(_obj_0) -- 2463
				if "table" == _type_1 or "userdata" == _type_1 then -- 2463
					projectRoot = _obj_0.projectRoot -- 2463
				end -- 2463
			end -- 2463
			if projectRoot ~= nil then -- 2463
				if not getProjectSourceRoot(projectRoot) then -- 2464
					return { -- 2464
						success = false, -- 2464
						code = "INVALID_PROJECT", -- 2464
						message = "projectRoot must be an existing absolute directory" -- 2464
					} -- 2464
				end -- 2464
				local entryFile = req.body.entry or "init.lua" -- 2465
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2466
					return { -- 2466
						success = false, -- 2466
						code = "INVALID_ENTRY", -- 2466
						message = "entry must be a non-empty project-relative path" -- 2466
					} -- 2466
				end -- 2466
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2467
					0.5 -- 2467
				} -- 2467
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2468
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2469
					return { -- 2469
						success = false, -- 2469
						code = "INVALID_QUEUE_TIMEOUT", -- 2469
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2469
					} -- 2469
				end -- 2469
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2470
				local AgentOperation = require("Agent.Tool.Operation") -- 2471
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2472
				local requestId = AgentOperation.createOperationId() -- 2473
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2474
				if not enqueued.success then -- 2475
					return { -- 2475
						success = false, -- 2475
						code = "ENTRY_QUEUE_REJECTED", -- 2475
						message = enqueued.message -- 2475
					} -- 2475
				end -- 2475
				local queuedAt = App.runningTime -- 2476
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2477
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2478
						local state = agentEntryRunQueue:get(requestId) -- 2479
						agentEntryRunQueue:cancel(requestId) -- 2480
						return { -- 2482
							success = false, -- 2482
							code = "ENTRY_QUEUE_TIMEOUT", -- 2483
							message = "timed out waiting for the Dora entry runtime", -- 2484
							requestId = requestId, -- 2485
							queuePosition = state.position -- 2486
						} -- 2481
					end -- 2478
					sleep() -- 2487
				end -- 2477
				local queueWaitSeconds = App.runningTime - queuedAt -- 2488
				local _ <close> = setmetatable({ }, { -- 2489
					__close = function() -- 2489
						return agentEntryRunQueue:release(requestId) -- 2489
					end -- 2489
				}) -- 2489
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2490
				local Entry = require("Script.Dev.Entry") -- 2491
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2493
					workDir = projectRoot, -- 2493
					operationId = requestId, -- 2494
					print = function() end -- 2495
				}, Entry) -- 2492
				local result = preview({ -- 2497
					entry = entryFile, -- 2497
					captureAtSeconds = captureAtSeconds -- 2497
				}) -- 2497
				return { -- 2499
					success = result.success, -- 2499
					code = _anon_func_7(result), -- 2500
					message = result.message, -- 2501
					requestId = requestId, -- 2502
					queueWaitSeconds = queueWaitSeconds, -- 2503
					interruptedUserRun = result.interruptedUserRun, -- 2504
					files = result.files, -- 2505
					frames = result.frames -- 2506
				} -- 2498
			end -- 2463
		end -- 2463
	end -- 2463
	return { -- 2460
		success = false, -- 2460
		message = "invalid call" -- 2460
	} -- 2460
end) -- 2460
HttpServer:postSchedule("/agent/command", function(req) -- 2508
	local releaseAgent = AgentHost.acquire() -- 2509
	local _ <close> = setmetatable({ }, { -- 2510
		__close = function() -- 2510
			return releaseAgent() -- 2510
		end -- 2510
	}) -- 2510
	do -- 2511
		local _type_0 = type(req) -- 2511
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2511
		if _tab_0 then -- 2511
			local body = req.body -- 2511
			if body ~= nil then -- 2511
				local projectRoot = body.projectRoot -- 2512
				if not getProjectSourceRoot(projectRoot) then -- 2513
					return { -- 2513
						success = false, -- 2513
						code = "INVALID_PROJECT", -- 2513
						message = "projectRoot must be an existing absolute directory" -- 2513
					} -- 2513
				end -- 2513
				local AgentValidation = require("Agent.Tool.Validation") -- 2514
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2515
				if not validated.success then -- 2516
					return { -- 2516
						success = false, -- 2516
						code = "INVALID_COMMAND", -- 2516
						message = validated.message -- 2516
					} -- 2516
				end -- 2516
				local input = validated.value -- 2517
				local AgentCommand = require("Agent.Tool.Command") -- 2518
				local result = nil -- 2519
				local failure = nil -- 2520
				local promise = AgentCommand.executeCommand({ -- 2522
					workDir = projectRoot, -- 2522
					mode = input.mode, -- 2523
					code = input.code, -- 2524
					command = input.command, -- 2525
					cwd = input.cwd, -- 2526
					timeoutSeconds = input.timeoutSeconds -- 2527
				}) -- 2521
				promise:addCallbacks((function(_, value) -- 2528
					result = value -- 2528
				end), (function(_, err) -- 2528
					failure = tostring(err) -- 2528
				end)) -- 2528
				wait(function() -- 2529
					return result ~= nil or failure ~= nil -- 2529
				end) -- 2529
				if failure then -- 2530
					return { -- 2530
						success = false, -- 2530
						code = "COMMAND_BRIDGE_FAILED", -- 2530
						message = failure -- 2530
					} -- 2530
				end -- 2530
				if not result.success then -- 2531
					result.code = "COMMAND_FAILED" -- 2532
				end -- 2531
				return result -- 2533
			end -- 2511
		end -- 2511
	end -- 2511
	return { -- 2508
		success = false, -- 2508
		code = "INVALID_COMMAND", -- 2508
		message = "invalid call" -- 2508
	} -- 2508
end) -- 2508
HttpServer:postSchedule("/stop", function() -- 2535
	local Entry = require("Script.Dev.Entry") -- 2536
	return { -- 2537
		success = Entry.stop() -- 2537
	} -- 2537
end) -- 2535
local minifyAsync -- 2539
minifyAsync = function(sourcePath, minifyPath) -- 2539
	if not Content:exist(sourcePath) then -- 2540
		return -- 2540
	end -- 2540
	local Entry = require("Script.Dev.Entry") -- 2541
	local errors = { } -- 2542
	local files = Entry.getAllFiles(sourcePath, { -- 2543
		"lua" -- 2543
	}, true) -- 2543
	do -- 2544
		local _accum_0 = { } -- 2544
		local _len_0 = 1 -- 2544
		for _index_0 = 1, #files do -- 2544
			local file = files[_index_0] -- 2544
			if file:sub(1, 1) ~= '.' then -- 2544
				_accum_0[_len_0] = file -- 2544
				_len_0 = _len_0 + 1 -- 2544
			end -- 2544
		end -- 2544
		files = _accum_0 -- 2544
	end -- 2544
	local paths -- 2545
	do -- 2545
		local _tbl_0 = { } -- 2545
		for _index_0 = 1, #files do -- 2545
			local file = files[_index_0] -- 2545
			_tbl_0[Path:getPath(file)] = true -- 2545
		end -- 2545
		paths = _tbl_0 -- 2545
	end -- 2545
	for path in pairs(paths) do -- 2546
		Content:mkdir(Path(minifyPath, path)) -- 2546
	end -- 2546
	local _ <close> = setmetatable({ }, { -- 2547
		__close = function() -- 2547
			package.loaded["luaminify.FormatMini"] = nil -- 2548
			package.loaded["luaminify.ParseLua"] = nil -- 2549
			package.loaded["luaminify.Scope"] = nil -- 2550
			package.loaded["luaminify.Util"] = nil -- 2551
		end -- 2547
	}) -- 2547
	local FormatMini -- 2552
	do -- 2552
		local _obj_0 = require("luaminify") -- 2552
		FormatMini = _obj_0.FormatMini -- 2552
	end -- 2552
	local fileCount = #files -- 2553
	local count = 0 -- 2554
	for _index_0 = 1, #files do -- 2555
		local file = files[_index_0] -- 2555
		thread(function() -- 2556
			local _ <close> = setmetatable({ }, { -- 2557
				__close = function() -- 2557
					count = count + 1 -- 2557
				end -- 2557
			}) -- 2557
			local input = Path(sourcePath, file) -- 2558
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2559
			if Content:exist(input) then -- 2560
				local sourceCodes = Content:loadAsync(input) -- 2561
				local res, err = FormatMini(sourceCodes) -- 2562
				if res then -- 2563
					Content:saveAsync(output, res) -- 2564
					return print("Minify " .. tostring(file)) -- 2565
				else -- 2567
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2567
				end -- 2563
			else -- 2569
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2569
			end -- 2560
		end) -- 2556
		sleep() -- 2570
	end -- 2555
	wait(function() -- 2571
		return count == fileCount -- 2571
	end) -- 2571
	if #errors > 0 then -- 2572
		print(table.concat(errors, '\n')) -- 2573
	end -- 2572
	print("Obfuscation done.") -- 2574
	return files -- 2575
end -- 2539
local zipping = false -- 2577
HttpServer:postSchedule("/zip", function(req) -- 2578
	do -- 2579
		local _type_0 = type(req) -- 2579
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2579
		if _tab_0 then -- 2579
			local path -- 2579
			do -- 2579
				local _obj_0 = req.body -- 2579
				local _type_1 = type(_obj_0) -- 2579
				if "table" == _type_1 or "userdata" == _type_1 then -- 2579
					path = _obj_0.path -- 2579
				end -- 2579
			end -- 2579
			local zipFile -- 2579
			do -- 2579
				local _obj_0 = req.body -- 2579
				local _type_1 = type(_obj_0) -- 2579
				if "table" == _type_1 or "userdata" == _type_1 then -- 2579
					zipFile = _obj_0.zipFile -- 2579
				end -- 2579
			end -- 2579
			local obfuscated -- 2579
			do -- 2579
				local _obj_0 = req.body -- 2579
				local _type_1 = type(_obj_0) -- 2579
				if "table" == _type_1 or "userdata" == _type_1 then -- 2579
					obfuscated = _obj_0.obfuscated -- 2579
				end -- 2579
			end -- 2579
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2579
				if zipping then -- 2580
					goto failed -- 2580
				end -- 2580
				zipping = true -- 2581
				local _ <close> = setmetatable({ }, { -- 2582
					__close = function() -- 2582
						zipping = false -- 2582
					end -- 2582
				}) -- 2582
				if not Content:exist(path) then -- 2583
					goto failed -- 2583
				end -- 2583
				Content:mkdir(Path:getPath(zipFile)) -- 2584
				if obfuscated then -- 2585
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2586
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2587
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2588
					Content:remove(scriptPath) -- 2589
					Content:remove(obfuscatedPath) -- 2590
					Content:remove(tempPath) -- 2591
					Content:mkdir(scriptPath) -- 2592
					Content:mkdir(obfuscatedPath) -- 2593
					Content:mkdir(tempPath) -- 2594
					if not Content:copyAsync(path, tempPath) then -- 2595
						goto failed -- 2595
					end -- 2595
					local Entry = require("Script.Dev.Entry") -- 2596
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2597
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2598
						"tl", -- 2598
						"yue", -- 2598
						"lua", -- 2598
						"ts", -- 2598
						"tsx", -- 2598
						"vs", -- 2598
						"bl", -- 2598
						"xml", -- 2598
						"wa", -- 2598
						"mod" -- 2598
					}, true) -- 2598
					for _index_0 = 1, #scriptFiles do -- 2599
						local file = scriptFiles[_index_0] -- 2599
						Content:remove(Path(tempPath, file)) -- 2600
					end -- 2599
					for _index_0 = 1, #luaFiles do -- 2601
						local file = luaFiles[_index_0] -- 2601
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2602
					end -- 2601
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2603
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2604
					end) then -- 2603
						goto failed -- 2603
					end -- 2603
					return { -- 2605
						success = true -- 2605
					} -- 2605
				else -- 2607
					return { -- 2607
						success = Content:zipAsync(path, zipFile, function(file) -- 2607
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2608
						end) -- 2607
					} -- 2607
				end -- 2585
			end -- 2579
		end -- 2579
	end -- 2579
	::failed:: -- 2609
	return { -- 2578
		success = false -- 2578
	} -- 2578
end) -- 2578
HttpServer:postSchedule("/unzip", function(req) -- 2611
	do -- 2612
		local _type_0 = type(req) -- 2612
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2612
		if _tab_0 then -- 2612
			local zipFile -- 2612
			do -- 2612
				local _obj_0 = req.body -- 2612
				local _type_1 = type(_obj_0) -- 2612
				if "table" == _type_1 or "userdata" == _type_1 then -- 2612
					zipFile = _obj_0.zipFile -- 2612
				end -- 2612
			end -- 2612
			local path -- 2612
			do -- 2612
				local _obj_0 = req.body -- 2612
				local _type_1 = type(_obj_0) -- 2612
				if "table" == _type_1 or "userdata" == _type_1 then -- 2612
					path = _obj_0.path -- 2612
				end -- 2612
			end -- 2612
			if zipFile ~= nil and path ~= nil then -- 2612
				return { -- 2613
					success = Content:unzipAsync(zipFile, path, function(file) -- 2613
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2614
					end) -- 2613
				} -- 2613
			end -- 2612
		end -- 2612
	end -- 2612
	return { -- 2611
		success = false -- 2611
	} -- 2611
end) -- 2611
HttpServer:post("/editing-info", function(req) -- 2616
	local Entry = require("Script.Dev.Entry") -- 2617
	local config = Entry.getConfig() -- 2618
	local _type_0 = type(req) -- 2619
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2619
	local _match_0 = false -- 2619
	if _tab_0 then -- 2619
		local editingInfo -- 2619
		do -- 2619
			local _obj_0 = req.body -- 2619
			local _type_1 = type(_obj_0) -- 2619
			if "table" == _type_1 or "userdata" == _type_1 then -- 2619
				editingInfo = _obj_0.editingInfo -- 2619
			end -- 2619
		end -- 2619
		if editingInfo ~= nil then -- 2619
			_match_0 = true -- 2619
			config.editingInfo = editingInfo -- 2620
			return { -- 2621
				success = true -- 2621
			} -- 2621
		end -- 2619
	end -- 2619
	if not _match_0 then -- 2619
		if not (config.editingInfo ~= nil) then -- 2623
			local folder -- 2624
			if App.locale:match('^zh') then -- 2624
				folder = 'zh-Hans' -- 2624
			else -- 2624
				folder = 'en' -- 2624
			end -- 2624
			config.editingInfo = json.encode({ -- 2626
				index = 0, -- 2626
				files = { -- 2628
					{ -- 2629
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2629
						title = "welcome.md" -- 2630
					} -- 2628
				} -- 2627
			}) -- 2625
		end -- 2623
		return { -- 2634
			success = true, -- 2634
			editingInfo = config.editingInfo -- 2634
		} -- 2634
	end -- 2619
end) -- 2616
HttpServer:post("/command", function(req) -- 2636
	do -- 2637
		local _type_0 = type(req) -- 2637
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2637
		if _tab_0 then -- 2637
			local code -- 2637
			do -- 2637
				local _obj_0 = req.body -- 2637
				local _type_1 = type(_obj_0) -- 2637
				if "table" == _type_1 or "userdata" == _type_1 then -- 2637
					code = _obj_0.code -- 2637
				end -- 2637
			end -- 2637
			local log -- 2637
			do -- 2637
				local _obj_0 = req.body -- 2637
				local _type_1 = type(_obj_0) -- 2637
				if "table" == _type_1 or "userdata" == _type_1 then -- 2637
					log = _obj_0.log -- 2637
				end -- 2637
			end -- 2637
			if code ~= nil and log ~= nil then -- 2637
				emit("AppCommand", code, log) -- 2638
				return { -- 2639
					success = true -- 2639
				} -- 2639
			end -- 2637
		end -- 2637
	end -- 2637
	return { -- 2636
		success = false -- 2636
	} -- 2636
end) -- 2636
HttpServer:post("/log/save", function() -- 2641
	local folder = ".download" -- 2642
	local fullLogFile = "dora_full_logs.txt" -- 2643
	local fullFolder = Path(Content.writablePath, folder) -- 2644
	Content:mkdir(fullFolder) -- 2645
	local logPath = Path(fullFolder, fullLogFile) -- 2646
	if App:saveLog(logPath) then -- 2647
		return { -- 2648
			success = true, -- 2648
			path = Path(folder, fullLogFile) -- 2648
		} -- 2648
	end -- 2647
	return { -- 2641
		success = false -- 2641
	} -- 2641
end) -- 2641
local tailLines -- 2650
tailLines = function(text, count) -- 2650
	local lines = { } -- 2651
	text = text:gsub("\r\n", "\n") -- 2652
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2653
		lines[#lines + 1] = line -- 2654
	end -- 2653
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2655
		table.remove(lines) -- 2656
	end -- 2655
	local start = math.max(1, #lines - count + 1) -- 2657
	local out = { } -- 2658
	for i = start, #lines do -- 2659
		out[#out + 1] = lines[i] -- 2660
	end -- 2659
	return table.concat(out, "\n") -- 2661
end -- 2650
HttpServer:post("/log", function(req) -- 2663
	local count = 100 -- 2664
	if req and req.body and req.body.count ~= nil then -- 2665
		count = req.body.count -- 2666
	end -- 2665
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2667
		return { -- 2668
			success = false, -- 2668
			message = "count must be a positive integer" -- 2668
		} -- 2668
	end -- 2667
	local folder = ".download" -- 2669
	local fullLogFile = "dora_full_logs.txt" -- 2670
	local fullFolder = Path(Content.writablePath, folder) -- 2671
	Content:mkdir(fullFolder) -- 2672
	local logPath = Path(fullFolder, fullLogFile) -- 2673
	if App:saveLog(logPath) then -- 2674
		local text = Content:load(logPath) -- 2675
		if text then -- 2676
			return { -- 2677
				success = true, -- 2677
				log = tailLines(text, count) -- 2677
			} -- 2677
		else -- 2679
			return { -- 2679
				success = false, -- 2679
				message = "failed to read log" -- 2679
			} -- 2679
		end -- 2676
	else -- 2681
		return { -- 2681
			success = false, -- 2681
			message = "failed to save log" -- 2681
		} -- 2681
	end -- 2674
	return { -- 2663
		success = false -- 2663
	} -- 2663
end) -- 2663
HttpServer:post("/yarn/check", function(req) -- 2683
	local yarncompile = require("yarncompile") -- 2684
	do -- 2685
		local _type_0 = type(req) -- 2685
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2685
		if _tab_0 then -- 2685
			local code -- 2685
			do -- 2685
				local _obj_0 = req.body -- 2685
				local _type_1 = type(_obj_0) -- 2685
				if "table" == _type_1 or "userdata" == _type_1 then -- 2685
					code = _obj_0.code -- 2685
				end -- 2685
			end -- 2685
			if code ~= nil then -- 2685
				local jsonObject = json.decode(code) -- 2686
				if jsonObject then -- 2686
					local errors = { } -- 2687
					local _list_0 = jsonObject.nodes -- 2688
					for _index_0 = 1, #_list_0 do -- 2688
						local node = _list_0[_index_0] -- 2688
						local title, body = node.title, node.body -- 2689
						local luaCode, err = yarncompile(body) -- 2690
						if not luaCode then -- 2690
							errors[#errors + 1] = title .. ":" .. err -- 2691
						end -- 2690
					end -- 2688
					return { -- 2692
						success = true, -- 2692
						syntaxError = table.concat(errors, "\n\n") -- 2692
					} -- 2692
				end -- 2686
			end -- 2685
		end -- 2685
	end -- 2685
	return { -- 2683
		success = false -- 2683
	} -- 2683
end) -- 2683
HttpServer:post("/yarn/check-file", function(req) -- 2694
	local yarncompile = require("yarncompile") -- 2695
	do -- 2696
		local _type_0 = type(req) -- 2696
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2696
		if _tab_0 then -- 2696
			local code -- 2696
			do -- 2696
				local _obj_0 = req.body -- 2696
				local _type_1 = type(_obj_0) -- 2696
				if "table" == _type_1 or "userdata" == _type_1 then -- 2696
					code = _obj_0.code -- 2696
				end -- 2696
			end -- 2696
			if code ~= nil then -- 2696
				local res, _, err = yarncompile(code, true) -- 2697
				if not res then -- 2697
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2698
					return { -- 2699
						success = false, -- 2699
						message = message, -- 2699
						line = line, -- 2699
						column = column, -- 2699
						node = node -- 2699
					} -- 2699
				end -- 2697
			end -- 2696
		end -- 2696
	end -- 2696
	return { -- 2694
		success = true -- 2694
	} -- 2694
end) -- 2694
getWaProjectDirFromFile = function(file) -- 2701
	local current -- 2702
	if Content:isdir(file) then -- 2702
		current = file -- 2702
	else -- 2702
		current = Path:getPath(file) -- 2702
	end -- 2702
	if current == "" then -- 2703
		return nil -- 2703
	end -- 2703
	repeat -- 2704
		local modPath = Path(current, "wa.mod") -- 2705
		if Content:exist(modPath) then -- 2706
			return current, modPath -- 2707
		end -- 2706
		local parent = Path:getPath(current) -- 2708
		if parent == "" or parent == current then -- 2709
			break -- 2709
		end -- 2709
		current = parent -- 2710
	until false -- 2704
	return nil -- 2712
end -- 2701
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2714
	do -- 2715
		local _type_0 = type(req) -- 2715
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2715
		if _tab_0 then -- 2715
			local path -- 2715
			do -- 2715
				local _obj_0 = req.body -- 2715
				local _type_1 = type(_obj_0) -- 2715
				if "table" == _type_1 or "userdata" == _type_1 then -- 2715
					path = _obj_0.path -- 2715
				end -- 2715
			end -- 2715
			if path ~= nil then -- 2715
				local projDir = getWaProjectDirFromFile(path) -- 2716
				if projDir then -- 2716
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2717
					if not Content:exist(sourceDoraPath) then -- 2718
						return { -- 2719
							success = false, -- 2719
							message = "missing dora template" -- 2719
						} -- 2719
					end -- 2718
					local targetVendorPath = Path(projDir, "vendor") -- 2720
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2721
					if not Content:exist(targetVendorPath) then -- 2722
						if not Content:mkdir(targetVendorPath) then -- 2723
							return { -- 2724
								success = false, -- 2724
								message = "failed to create vendor folder" -- 2724
							} -- 2724
						end -- 2723
					elseif not Content:isdir(targetVendorPath) then -- 2725
						return { -- 2726
							success = false, -- 2726
							message = "vendor path is not a folder" -- 2726
						} -- 2726
					end -- 2722
					if Content:exist(targetDoraPath) then -- 2727
						if not Content:remove(targetDoraPath) then -- 2728
							return { -- 2729
								success = false, -- 2729
								message = "failed to remove old dora" -- 2729
							} -- 2729
						end -- 2728
					end -- 2727
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2730
						return { -- 2731
							success = false, -- 2731
							message = "failed to copy dora" -- 2731
						} -- 2731
					end -- 2730
					return { -- 2732
						success = true -- 2732
					} -- 2732
				else -- 2734
					return { -- 2734
						success = false, -- 2734
						message = 'Wa file needs a project' -- 2734
					} -- 2734
				end -- 2716
			end -- 2715
		end -- 2715
	end -- 2715
	return { -- 2714
		success = false, -- 2714
		message = "invalid call" -- 2714
	} -- 2714
end) -- 2714
HttpServer:postSchedule("/wa/build", function(req) -- 2736
	do -- 2737
		local _type_0 = type(req) -- 2737
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2737
		if _tab_0 then -- 2737
			local path -- 2737
			do -- 2737
				local _obj_0 = req.body -- 2737
				local _type_1 = type(_obj_0) -- 2737
				if "table" == _type_1 or "userdata" == _type_1 then -- 2737
					path = _obj_0.path -- 2737
				end -- 2737
			end -- 2737
			if path ~= nil then -- 2737
				local projDir = getWaProjectDirFromFile(path) -- 2738
				if projDir then -- 2738
					local message = Wasm:buildWaAsync(projDir) -- 2739
					if message == "" then -- 2740
						return { -- 2741
							success = true -- 2741
						} -- 2741
					else -- 2743
						return { -- 2743
							success = false, -- 2743
							message = message -- 2743
						} -- 2743
					end -- 2740
				else -- 2745
					return { -- 2745
						success = false, -- 2745
						message = 'Wa file needs a project' -- 2745
					} -- 2745
				end -- 2738
			end -- 2737
		end -- 2737
	end -- 2737
	return { -- 2746
		success = false, -- 2746
		message = 'failed to build' -- 2746
	} -- 2746
end) -- 2736
HttpServer:postSchedule("/wa/format", function(req) -- 2748
	do -- 2749
		local _type_0 = type(req) -- 2749
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2749
		if _tab_0 then -- 2749
			local file -- 2749
			do -- 2749
				local _obj_0 = req.body -- 2749
				local _type_1 = type(_obj_0) -- 2749
				if "table" == _type_1 or "userdata" == _type_1 then -- 2749
					file = _obj_0.file -- 2749
				end -- 2749
			end -- 2749
			if file ~= nil then -- 2749
				local code = Wasm:formatWaAsync(file) -- 2750
				if code == "" then -- 2751
					return { -- 2752
						success = false -- 2752
					} -- 2752
				else -- 2754
					return { -- 2754
						success = true, -- 2754
						code = code -- 2754
					} -- 2754
				end -- 2751
			end -- 2749
		end -- 2749
	end -- 2749
	return { -- 2755
		success = false -- 2755
	} -- 2755
end) -- 2748
HttpServer:postSchedule("/wa/create", function(req) -- 2757
	do -- 2758
		local _type_0 = type(req) -- 2758
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2758
		if _tab_0 then -- 2758
			local path -- 2758
			do -- 2758
				local _obj_0 = req.body -- 2758
				local _type_1 = type(_obj_0) -- 2758
				if "table" == _type_1 or "userdata" == _type_1 then -- 2758
					path = _obj_0.path -- 2758
				end -- 2758
			end -- 2758
			if path ~= nil then -- 2758
				if not Content:exist(Path:getPath(path)) then -- 2759
					return { -- 2760
						success = false, -- 2760
						message = "target path not existed" -- 2760
					} -- 2760
				end -- 2759
				if Content:exist(path) then -- 2761
					return { -- 2762
						success = false, -- 2762
						message = "target project folder existed" -- 2762
					} -- 2762
				end -- 2761
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2763
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2764
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2765
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2766
					return { -- 2769
						success = false, -- 2769
						message = "missing template project" -- 2769
					} -- 2769
				end -- 2766
				if not Content:mkdir(path) then -- 2770
					return { -- 2771
						success = false, -- 2771
						message = "failed to create project folder" -- 2771
					} -- 2771
				end -- 2770
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2772
					Content:remove(path) -- 2773
					return { -- 2774
						success = false, -- 2774
						message = "failed to copy template" -- 2774
					} -- 2774
				end -- 2772
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2775
					Content:remove(path) -- 2776
					return { -- 2777
						success = false, -- 2777
						message = "failed to copy template" -- 2777
					} -- 2777
				end -- 2775
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2778
					Content:remove(path) -- 2779
					return { -- 2780
						success = false, -- 2780
						message = "failed to copy template" -- 2780
					} -- 2780
				end -- 2778
				return { -- 2781
					success = true -- 2781
				} -- 2781
			end -- 2758
		end -- 2758
	end -- 2758
	return { -- 2757
		success = false, -- 2757
		message = "invalid call" -- 2757
	} -- 2757
end) -- 2757
local tsSnapshotGlobs = { -- 2784
	"**/*.ts", -- 2784
	"**/*.tsx", -- 2785
	"**/*.lua", -- 2786
	"!**/.*/**", -- 2787
	"!**/node_modules/**", -- 2788
	"!**/CMakeFiles/**" -- 2789
} -- 2783
local luaRuntimeModules -- 2791
do -- 2791
	local modules = { } -- 2792
	for name in pairs(_compilerRuntimeModules or { }) do -- 2793
		modules[#modules + 1] = name -- 2794
	end -- 2793
	local _list_0 = (_loveCompilerModules and _loveCompilerModules() or { }) -- 2795
	for _index_0 = 1, #_list_0 do -- 2795
		local name = _list_0[_index_0] -- 2795
		modules[#modules + 1] = name -- 2796
	end -- 2795
	table.sort(modules) -- 2797
	luaRuntimeModules = modules -- 2798
end -- 2791
HttpServer:post("/ts/runtime-modules", function() -- 2800
	return { -- 2800
		success = true, -- 2800
		luaRuntimeModules = luaRuntimeModules, -- 2800
		assetPath = Content.assetPath -- 2800
	} -- 2800
end) -- 2800
local compilerDeclarationRoot -- 2802
compilerDeclarationRoot = function() -- 2802
	local locale -- 2803
	if App.locale:match('^zh') then -- 2803
		locale = 'zh-Hans' -- 2803
	else -- 2803
		locale = 'en' -- 2803
	end -- 2803
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2804
end -- 2802
local compilerDefaultLib -- 2806
compilerDefaultLib = function() -- 2806
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2806
end -- 2806
local _anon_func_8 = function(file) -- 2843
	local _val_0 = Path:getExt(file) -- 2843
	return "ts" == _val_0 or "tsx" == _val_0 -- 2843
end -- 2843
local collectTSVirtualFiles -- 2808
collectTSVirtualFiles = function(sourceRoot) -- 2808
	local files = { } -- 2809
	local seen = { } -- 2810
	local loaded = { } -- 2811
	local sliceStarted = App.runningTime -- 2814
	local addFile -- 2815
	addFile = function(file, moduleName, virtualFile) -- 2815
		if moduleName == nil then -- 2815
			moduleName = nil -- 2815
		end -- 2815
		if virtualFile == nil then -- 2815
			virtualFile = nil -- 2815
		end -- 2815
		local targetFile = virtualFile or file -- 2816
		do -- 2817
			local entry = seen[targetFile] -- 2817
			if entry then -- 2817
				if moduleName and moduleName ~= "" then -- 2818
					entry.moduleName = moduleName -- 2818
				end -- 2818
				return -- 2819
			end -- 2817
		end -- 2817
		if App.runningTime - sliceStarted >= 0.004 then -- 2820
			sleep() -- 2821
			sliceStarted = App.runningTime -- 2822
		end -- 2820
		if loaded[file] == nil then -- 2823
			loaded[file] = Content:load(file) or false -- 2824
		end -- 2823
		local content = loaded[file] -- 2825
		if content then -- 2825
			local entry = { -- 2826
				file = targetFile, -- 2826
				content = content -- 2826
			} -- 2826
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2827
				entry.sourcePath = file -- 2827
			end -- 2827
			if moduleName and moduleName ~= "" then -- 2828
				entry.moduleName = moduleName -- 2828
			end -- 2828
			seen[targetFile] = entry -- 2829
			files[#files + 1] = entry -- 2830
		end -- 2825
	end -- 2815
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2831
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2832
		local builtinPrefix -- 2834
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2834
			builtinPrefix = "Script/" -- 2835
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2836
			builtinPrefix = "" -- 2837
		else -- 2839
			builtinPrefix = nil -- 2839
		end -- 2834
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2840
		for _index_0 = 1, #_list_0 do -- 2840
			local subFile = _list_0[_index_0] -- 2840
			local file = Path(sourceRoot, subFile) -- 2841
			local moduleName = nil -- 2842
			if builtinPrefix and _anon_func_8(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2843
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2844
				if relative then -- 2844
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2845
				end -- 2844
			end -- 2843
			addFile(file, moduleName) -- 2846
		end -- 2840
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2847
		if Content:isdir(libraryRoot) then -- 2848
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2849
			for _index_0 = 1, #_list_1 do -- 2849
				local subFile = _list_1[_index_0] -- 2849
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2850
			end -- 2849
		end -- 2848
	end -- 2831
	local _list_0 = { -- 2851
		"Dev", -- 2851
		"Tools" -- 2851
	} -- 2851
	for _index_0 = 1, #_list_0 do -- 2851
		local namespace = _list_0[_index_0] -- 2851
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2852
		if Content:isdir(builtinRoot) then -- 2853
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2854
			for _index_1 = 1, #_list_1 do -- 2854
				local subFile = _list_1[_index_1] -- 2854
				local file = Path(builtinRoot, subFile) -- 2855
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2856
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2857
			end -- 2854
		end -- 2853
	end -- 2851
	local declarationRoot = compilerDeclarationRoot() -- 2858
	local _list_1 = Content:getFiles(declarationRoot) -- 2859
	for _index_0 = 1, #_list_1 do -- 2859
		local file = _list_1[_index_0] -- 2859
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2860
			local fullPath = Path(declarationRoot, file) -- 2861
			local moduleName = Path:getName(Path:getName(file)) -- 2862
			addFile(fullPath, moduleName) -- 2863
		end -- 2860
	end -- 2859
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2864
	local lualibBundleTarget -- 2865
	if sourceRoot then -- 2865
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2865
	else -- 2865
		lualibBundleTarget = "lualib_bundle.lua" -- 2865
	end -- 2865
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2866
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2867
	local _list_2 = Content:getFiles(lualibRoot) -- 2868
	for _index_0 = 1, #_list_2 do -- 2868
		local file = _list_2[_index_0] -- 2868
		if Path:getExt(file) == "lua" then -- 2869
			local virtualFile -- 2870
			if sourceRoot then -- 2870
				virtualFile = Path(sourceRoot, "lualib", file) -- 2870
			else -- 2870
				virtualFile = Path("lualib", file) -- 2870
			end -- 2870
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2871
		end -- 2869
	end -- 2868
	return files -- 2872
end -- 2808
local supportsCompilerWebView -- 2874
supportsCompilerWebView = function() -- 2874
	local _val_0 = App.platform -- 2874
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2874
end -- 2874
local projectCompilerScriptRoot -- 2875
projectCompilerScriptRoot = function(sourceRoot) -- 2875
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2876
		return nil -- 2876
	end -- 2876
	return GetProjectScriptRoot(sourceRoot) -- 2877
end -- 2875
local _anon_func_9 = function(file) -- 2881
	local _val_0 = Path:getExt(file) -- 2881
	return "ts" == _val_0 or "tsx" == _val_0 -- 2881
end -- 2881
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2879
	do -- 2880
		local _type_0 = type(req) -- 2880
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2880
		if _tab_0 then -- 2880
			local file -- 2880
			do -- 2880
				local _obj_0 = req.body -- 2880
				local _type_1 = type(_obj_0) -- 2880
				if "table" == _type_1 or "userdata" == _type_1 then -- 2880
					file = _obj_0.file -- 2880
				end -- 2880
			end -- 2880
			if file ~= nil then -- 2880
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_9(file)) then -- 2881
					return invalidArguments -- 2881
				end -- 2881
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2882
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2883
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2884
					return invalidArguments -- 2884
				end -- 2884
				return { -- 2886
					success = true, -- 2886
					projectRoot = snapshotRoot, -- 2887
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2888
					files = collectTSVirtualFiles(snapshotRoot), -- 2889
					luaRuntimeModules = luaRuntimeModules, -- 2890
					assetPath = Content.assetPath, -- 2891
					defaultLibFileName = compilerDefaultLib() -- 2892
				} -- 2885
			end -- 2880
		end -- 2880
	end -- 2880
	return invalidArguments -- 2879
end) -- 2879
local webIDECompilerReady = false -- 2894
local webIDEConnectionGeneration = 0 -- 2895
local tsProbeId = 0 -- 2896
local probeWebIDECompiler -- 2898
probeWebIDECompiler = function(isCancelled) -- 2898
	if HttpServer.wsConnectionCount == 0 then -- 2899
		return false -- 2899
	end -- 2899
	tsProbeId = tsProbeId + 1 -- 2900
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2901
	local generation = webIDEConnectionGeneration -- 2902
	local done, ready = false, false -- 2903
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2904
	local listener = Node() -- 2905
	listener:gslot("AppWS", function(event) -- 2906
		if event.type == "Receive" then -- 2907
			local res = json.decode(event.msg) -- 2908
			if res then -- 2908
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2909
					responses = responses + 1 -- 2910
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2911
					done = ready or responses >= expectedResponses -- 2912
				end -- 2909
			end -- 2908
		end -- 2907
	end) -- 2906
	emit("AppWS", "Send", json.encode({ -- 2913
		name = "TranspileTSProbe", -- 2913
		id = requestId -- 2913
	})) -- 2913
	local deadline = App.runningTime + 5 -- 2914
	wait(function() -- 2915
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2915
	end) -- 2915
	listener:removeFromParent() -- 2916
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2917
	if generation == webIDEConnectionGeneration then -- 2918
		webIDECompilerReady = ready -- 2918
	end -- 2918
	return ready -- 2919
end -- 2898
local compilerConnectionListener = Node() -- 2921
compilerConnectionListener:addTo(Director.systemUI) -- 2923
local _anon_func_10 = function(event) -- 2925
	local _val_0 = event.type -- 2925
	return "Open" == _val_0 or "Close" == _val_0 -- 2925
end -- 2925
compilerConnectionListener:gslot("AppWS", function(event) -- 2924
	if _anon_func_10(event) then -- 2925
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2926
		webIDECompilerReady = false -- 2927
		if HttpServer.wsConnectionCount > 0 then -- 2928
			return thread(function() -- 2929
				return probeWebIDECompiler() -- 2929
			end) -- 2929
		end -- 2928
	end -- 2925
end) -- 2924
local _anon_func_11 = function(res) -- 2997
	if res.success then -- 2997
		return "tool" -- 2997
	else -- 2997
		return res.failureKind -- 2997
	end -- 2997
end -- 2997
local transpileTSFileWithWebIDE -- 2931
do -- 2931
	local tsBuildRequestId = 0 -- 2932
	local webIDECompilerJobs = { } -- 2933
	local snapshotIds = setmetatable({ }, { -- 2934
		__mode = "k" -- 2934
	}) -- 2934
	local previousSnapshot = nil -- 2935
	local packFiles -- 2936
	packFiles = function(files, base) -- 2936
		local contents, contentIds, entries = { }, { }, { } -- 2937
		for _index_0 = 1, #files do -- 2938
			local entry = files[_index_0] -- 2938
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2939
			if base and base[file] == content then -- 2940
				entries[#entries + 1] = { -- 2941
					file = file, -- 2941
					moduleName = moduleName, -- 2941
					sourcePath = sourcePath, -- 2941
					unchanged = true -- 2941
				} -- 2941
				goto _continue_0 -- 2942
			end -- 2940
			local index = contentIds[content] -- 2943
			if not index then -- 2944
				index = #contents + 1 -- 2945
				contents[index] = content -- 2946
				contentIds[content] = index -- 2947
			end -- 2944
			entries[#entries + 1] = { -- 2948
				file = file, -- 2948
				moduleName = moduleName, -- 2948
				sourcePath = sourcePath, -- 2948
				index = index -- 2948
			} -- 2948
			::_continue_0:: -- 2939
		end -- 2938
		return { -- 2949
			contents = contents, -- 2949
			entries = entries -- 2949
		} -- 2949
	end -- 2936
	HttpServer:post("/ts/compiler-job", function(req) -- 2951
		do -- 2952
			local _type_0 = type(req) -- 2952
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2952
			if _tab_0 then -- 2952
				local id -- 2952
				do -- 2952
					local _obj_0 = req.body -- 2952
					local _type_1 = type(_obj_0) -- 2952
					if "table" == _type_1 or "userdata" == _type_1 then -- 2952
						id = _obj_0.id -- 2952
					end -- 2952
				end -- 2952
				if id ~= nil then -- 2952
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2953
					if job then -- 2953
						if not (req.body.packed == true) then -- 2954
							return job -- 2954
						end -- 2954
						local response = { } -- 2955
						for key, value in pairs(job) do -- 2956
							if not (key == "files") then -- 2957
								response[key] = value -- 2957
							end -- 2957
						end -- 2956
						local base = nil -- 2958
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2959
							base = previousSnapshot -- 2960
						end -- 2959
						response.packedFiles = packFiles(job.files, base and base.files) -- 2961
						response.packedFiles.baseId = base and base.id -- 2962
						local byPath = { } -- 2963
						local _list_0 = job.files -- 2964
						for _index_0 = 1, #_list_0 do -- 2964
							local entry = _list_0[_index_0] -- 2964
							byPath[entry.file] = entry.content -- 2965
						end -- 2964
						previousSnapshot = { -- 2966
							id = snapshotIds[job.files], -- 2966
							root = job.projectRoot, -- 2966
							files = byPath -- 2966
						} -- 2966
						return response -- 2967
					end -- 2953
				end -- 2952
			end -- 2952
		end -- 2952
		return { -- 2951
			success = false, -- 2951
			message = "TypeScript compiler job expired" -- 2951
		} -- 2951
	end) -- 2951
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2968
		if not probeWebIDECompiler(isCancelled) then -- 2969
			if isCancelled and isCancelled() then -- 2970
				return { -- 2971
					success = false, -- 2971
					file = file, -- 2971
					message = "build canceled", -- 2971
					interrupted = true -- 2971
				} -- 2971
			end -- 2970
			return { -- 2972
				success = false, -- 2972
				file = file, -- 2972
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2972
				failureKind = "tool" -- 2972
			} -- 2972
		end -- 2969
		tsBuildRequestId = tsBuildRequestId + 1 -- 2973
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2974
		snapshotIds[files] = snapshotIds[files] or requestId -- 2975
		local done = false -- 2976
		local result = nil -- 2977
		local phase = "receiving the source snapshot" -- 2978
		local deadline = App.runningTime + 90 -- 2979
		webIDECompilerJobs[requestId] = { -- 2980
			success = true, -- 2980
			file = file, -- 2980
			content = content, -- 2980
			projectRoot = sourceRoot, -- 2980
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2980
			files = files, -- 2980
			luaRuntimeModules = luaRuntimeModules, -- 2980
			assetPath = Content.assetPath, -- 2980
			defaultLibFileName = compilerDefaultLib() -- 2980
		} -- 2980
		local _ <close> = setmetatable({ }, { -- 2981
			__close = function() -- 2981
				webIDECompilerJobs[requestId] = nil -- 2981
			end -- 2981
		}) -- 2981
		local listener = Node() -- 2982
		listener:gslot("AppWS", function(event) -- 2983
			if event.type == "Receive" then -- 2984
				local res = json.decode(event.msg) -- 2985
				if res then -- 2985
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2986
						phase = "compiling TypeScript" -- 2987
						deadline = App.runningTime + 30 -- 2988
					end -- 2986
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 2989
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2990
							local luaFile = Path:replaceExt(file, "lua") -- 2991
							if Content:save(luaFile, res.luaCode) then -- 2992
								result = { -- 2993
									success = true, -- 2993
									file = file -- 2993
								} -- 2993
							else -- 2995
								result = { -- 2995
									success = false, -- 2995
									file = file, -- 2995
									message = "failed to save " .. tostring(luaFile) -- 2995
								} -- 2995
							end -- 2992
						else -- 2997
							result = { -- 2997
								success = false, -- 2997
								file = file, -- 2997
								message = res.message or "Compiler returned no Lua output", -- 2997
								failureKind = _anon_func_11(res) -- 2997
							} -- 2997
						end -- 2990
						done = true -- 2998
					end -- 2989
				end -- 2985
			end -- 2984
		end) -- 2983
		emit("AppWS", "Send", json.encode({ -- 2999
			name = "TranspileTS", -- 2999
			id = requestId, -- 2999
			snapshotViaHttp = true, -- 2999
			snapshotId = snapshotIds[files], -- 2999
			file = file -- 2999
		})) -- 2999
		wait(function() -- 3000
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3000
		end) -- 3000
		listener:removeFromParent() -- 3001
		if not done then -- 3002
			webIDECompilerReady = false -- 3003
			if isCancelled and isCancelled() then -- 3004
				return { -- 3005
					success = false, -- 3005
					file = file, -- 3005
					message = "build canceled", -- 3005
					interrupted = true -- 3005
				} -- 3005
			end -- 3004
			local message -- 3006
			if HttpServer.wsConnectionCount == 0 then -- 3006
				message = "Web IDE disconnected during TypeScript build" -- 3007
			else -- 3009
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 3009
			end -- 3006
			return { -- 3010
				success = false, -- 3010
				file = file, -- 3010
				message = message, -- 3010
				failureKind = "tool" -- 3010
			} -- 3010
		end -- 3002
		return result -- 3011
	end -- 2968
end -- 2931
local compilerReadyTimeout <const> = 15 -- 3013
local compilerBuildTimeout <const> = 30 -- 3014
local compilerIdleCloseSeconds <const> = 8 -- 3015
local compilerReady = false -- 3016
local compilerRequested = false -- 3017
local compilerFailure = nil -- 3018
local compilerUsers = 0 -- 3019
local compilerCloseGeneration = 0 -- 3020
local compilerJobId = 0 -- 3021
local compilerJobs = { } -- 3022
local compilerResults = { } -- 3023
local compilerInFlight = { } -- 3024
HttpServer:post("/compiler/ready", function() -- 3026
	if not compilerRequested then -- 3027
		return { -- 3027
			success = false -- 3027
		} -- 3027
	end -- 3027
	compilerReady = true -- 3028
	return { -- 3029
		success = true -- 3029
	} -- 3029
end) -- 3026
HttpServer:post("/compiler/failure", function(req) -- 3031
	if not compilerRequested then -- 3032
		return { -- 3032
			success = false -- 3032
		} -- 3032
	end -- 3032
	do -- 3033
		local _type_0 = type(req) -- 3033
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3033
		if _tab_0 then -- 3033
			local message -- 3033
			do -- 3033
				local _obj_0 = req.body -- 3033
				local _type_1 = type(_obj_0) -- 3033
				if "table" == _type_1 or "userdata" == _type_1 then -- 3033
					message = _obj_0.message -- 3033
				end -- 3033
			end -- 3033
			if message ~= nil then -- 3033
				if type(message) == "string" then -- 3034
					compilerFailure = message -- 3035
					compilerReady = false -- 3036
					return { -- 3037
						success = true -- 3037
					} -- 3037
				end -- 3034
			end -- 3033
		end -- 3033
	end -- 3033
	return { -- 3031
		success = false -- 3031
	} -- 3031
end) -- 3031
HttpServer:postSchedule("/compiler/poll", function() -- 3039
	if not compilerRequested then -- 3040
		return { -- 3040
			success = false -- 3040
		} -- 3040
	end -- 3040
	compilerReady = true -- 3041
	local deadline = App.runningTime + 5 -- 3042
	wait(function() -- 3043
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3043
	end) -- 3043
	if not (compilerRequested and not compilerFailure) then -- 3044
		return { -- 3044
			success = false -- 3044
		} -- 3044
	end -- 3044
	local job = table.remove(compilerJobs, 1) -- 3045
	if job then -- 3046
		compilerInFlight[job.id] = true -- 3047
	end -- 3046
	return { -- 3048
		success = true, -- 3048
		job = job -- 3048
	} -- 3048
end) -- 3039
HttpServer:post("/compiler/result", function(req) -- 3050
	do -- 3051
		local _type_0 = type(req) -- 3051
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3051
		if _tab_0 then -- 3051
			local body = req.body -- 3051
			if body ~= nil then -- 3051
				local id = body.id -- 3052
				if not (id and compilerInFlight[id]) then -- 3053
					return { -- 3053
						success = false, -- 3053
						message = "invalid compiler job" -- 3053
					} -- 3053
				end -- 3053
				compilerInFlight[id] = nil -- 3054
				compilerResults[id] = body -- 3055
				return { -- 3056
					success = true -- 3056
				} -- 3056
			end -- 3051
		end -- 3051
	end -- 3051
	return { -- 3050
		success = false -- 3050
	} -- 3050
end) -- 3050
local acquireCompiler -- 3058
acquireCompiler = function() -- 3058
	compilerUsers = compilerUsers + 1 -- 3059
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3060
	if not compilerRequested then -- 3061
		compilerRequested = true -- 3062
		compilerReady = false -- 3063
		compilerFailure = nil -- 3064
		return emit("AppWebView", "/compiler.html", true) -- 3065
	end -- 3061
end -- 3058
local releaseCompiler -- 3067
releaseCompiler = function() -- 3067
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3068
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3069
	if not (compilerUsers == 0) then -- 3070
		return -- 3070
	end -- 3070
	local closeGeneration = compilerCloseGeneration -- 3071
	return thread(function() -- 3072
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3073
		wait(function() -- 3074
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3075
		end) -- 3074
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3080
			compilerRequested = false -- 3081
			compilerReady = false -- 3082
			return emit("AppWebView", "/compiler.html", false) -- 3083
		end -- 3080
	end) -- 3072
end -- 3067
local removeCompilerJob -- 3085
removeCompilerJob = function(id) -- 3085
	for index = #compilerJobs, 1, -1 do -- 3086
		if compilerJobs[index].id == id then -- 3087
			table.remove(compilerJobs, index) -- 3088
		end -- 3087
	end -- 3086
	compilerInFlight[id] = nil -- 3089
	compilerResults[id] = nil -- 3090
end -- 3085
local transpileTSFileWithCompiler -- 3092
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3092
	acquireCompiler() -- 3093
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3094
	wait(function() -- 3095
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3095
	end) -- 3095
	if not compilerReady then -- 3096
		releaseCompiler() -- 3097
		if isCancelled and isCancelled() then -- 3098
			return { -- 3099
				success = false, -- 3099
				file = file, -- 3099
				message = "build canceled", -- 3099
				interrupted = true -- 3099
			} -- 3099
		end -- 3098
		return { -- 3100
			success = false, -- 3100
			file = file, -- 3100
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3100
			failureKind = "tool" -- 3100
		} -- 3100
	end -- 3096
	compilerJobId = compilerJobId + 1 -- 3101
	local jobId = compilerJobId -- 3102
	compilerJobs[#compilerJobs + 1] = { -- 3104
		id = jobId, -- 3104
		file = file, -- 3105
		content = content, -- 3106
		projectRoot = sourceRoot, -- 3107
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3108
		files = files, -- 3109
		luaRuntimeModules = luaRuntimeModules, -- 3110
		assetPath = Content.assetPath, -- 3111
		defaultLibFileName = compilerDefaultLib() -- 3112
	} -- 3103
	local deadline = App.runningTime + compilerBuildTimeout -- 3113
	wait(function() -- 3114
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3114
	end) -- 3114
	local response = compilerResults[jobId] -- 3115
	removeCompilerJob(jobId) -- 3116
	releaseCompiler() -- 3117
	if not response then -- 3118
		if isCancelled and isCancelled() then -- 3119
			return { -- 3120
				success = false, -- 3120
				file = file, -- 3120
				message = "build canceled", -- 3120
				interrupted = true -- 3120
			} -- 3120
		end -- 3119
		return { -- 3121
			success = false, -- 3121
			file = file, -- 3121
			message = compilerFailure or "TypeScript transpile timed out", -- 3121
			failureKind = "tool" -- 3121
		} -- 3121
	end -- 3118
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3122
		local luaFile = Path:replaceExt(file, "lua") -- 3123
		if Content:save(luaFile, response.luaCode) then -- 3124
			return { -- 3125
				success = true, -- 3125
				file = file -- 3125
			} -- 3125
		end -- 3124
		return { -- 3126
			success = false, -- 3126
			file = file, -- 3126
			message = "failed to save " .. tostring(luaFile) -- 3126
		} -- 3126
	end -- 3122
	return { -- 3127
		success = false, -- 3127
		file = file, -- 3127
		message = response.message or "TypeScript transpile failed" -- 3127
	} -- 3127
end -- 3092
local compilerFailureListener = Node() -- 3129
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3130
	compilerFailure = message -- 3131
	compilerReady = false -- 3132
end) -- 3130
local transpileTSFile -- 3134
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3134
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3135
	files = files or collectTSVirtualFiles(sourceRoot) -- 3136
	if HttpServer.wsConnectionCount > 0 then -- 3137
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3138
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3139
			return result -- 3139
		end -- 3139
		webIDECompilerReady = false -- 3140
	end -- 3137
	if supportsCompilerWebView() then -- 3141
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3142
	end -- 3141
	return { -- 3143
		success = false, -- 3143
		file = file, -- 3143
		message = "Web IDE compiler not connected", -- 3143
		failureKind = "tool" -- 3143
	} -- 3143
end -- 3134
local buildTypeScriptFiles -- 3145
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3145
	local messages = { } -- 3146
	local recordResult -- 3147
	recordResult = function(result) -- 3147
		messages[#messages + 1] = result -- 3148
		if onResult then -- 3149
			return onResult(result) -- 3149
		end -- 3149
	end -- 3147
	local fileData = { } -- 3150
	for _index_0 = 1, #files do -- 3151
		local file = files[_index_0] -- 3151
		if "d" == Path:getExt(Path:getName(file)) then -- 3152
			goto _continue_0 -- 3152
		end -- 3152
		local content = Content:load(file) -- 3153
		if content then -- 3153
			if content:match("^%s*<%?xml") then -- 3154
				goto _continue_0 -- 3154
			end -- 3154
			fileData[file] = content -- 3155
			emit("AppWS", "Send", json.encode({ -- 3156
				name = "UpdateFile", -- 3156
				file = file, -- 3156
				exists = true, -- 3156
				content = content, -- 3156
				projectRoot = sourceRoot -- 3156
			})) -- 3156
		else -- 3158
			recordResult({ -- 3158
				success = false, -- 3158
				file = file, -- 3158
				message = "failed to read file" -- 3158
			}) -- 3158
		end -- 3153
		::_continue_0:: -- 3152
	end -- 3151
	if next(fileData) then -- 3159
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3160
		for file, content in pairs(fileData) do -- 3161
			if isCancelled and isCancelled() then -- 3162
				break -- 3162
			end -- 3162
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3163
		end -- 3161
	end -- 3159
	return messages -- 3164
end -- 3145
local _anon_func_12 = function(message, title) -- 3173
	if message then -- 3173
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3173
	else -- 3173
		return "Failed to build " .. tostring(title) -- 3173
	end -- 3173
end -- 3173
local logTypeScriptBuildResult -- 3166
logTypeScriptBuildResult = function(result) -- 3166
	local file = result.file -- 3167
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3168
	if result.success then -- 3169
		return Log("Info", "Built " .. tostring(title)) -- 3170
	else -- 3172
		local message = result.message -- 3172
		return Log("Error", _anon_func_12(message, title)) -- 3173
	end -- 3169
end -- 3166
local buildTypeScriptBatchWithLog -- 3175
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3175
	if #files == 0 then -- 3176
		return { } -- 3176
	end -- 3176
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3177
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3178
end -- 3175
local _anon_func_13 = function(getProjectDirFromFile, isDir, path) -- 3192
	if isDir then -- 3192
		return path -- 3192
	else -- 3192
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3192
	end -- 3192
end -- 3192
local _anon_func_14 = function(path) -- 3195
	local _val_0 = Path:getExt(path) -- 3195
	return "ts" == _val_0 or "tsx" == _val_0 -- 3195
end -- 3195
local _anon_func_15 = function(file) -- 3200
	local _val_0 = Path:getExt(file) -- 3200
	return "ts" == _val_0 or "tsx" == _val_0 -- 3200
end -- 3200
local _anon_func_16 = function(file) -- 3206
	local _val_0 = Path:getExt(file) -- 3206
	return "ts" == _val_0 or "tsx" == _val_0 -- 3206
end -- 3206
HttpServer:postSchedule("/ts/build", function(req) -- 3180
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3181
	local buildSucceeded = false -- 3182
	local _ <close> = setmetatable({ }, { -- 3183
		__close = function() -- 3183
			return finishUpdate(buildSucceeded) -- 3183
		end -- 3183
	}) -- 3183
	do -- 3184
		local _type_0 = type(req) -- 3184
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3184
		if _tab_0 then -- 3184
			local path -- 3184
			do -- 3184
				local _obj_0 = req.body -- 3184
				local _type_1 = type(_obj_0) -- 3184
				if "table" == _type_1 or "userdata" == _type_1 then -- 3184
					path = _obj_0.path -- 3184
				end -- 3184
			end -- 3184
			if path ~= nil then -- 3184
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3185
					return { -- 3186
						success = false, -- 3186
						message = "Web IDE not connected" -- 3186
					} -- 3186
				end -- 3185
				local projectRoot = req.body.projectRoot -- 3187
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3188
				if not Content:exist(path) then -- 3189
					return { -- 3190
						success = false, -- 3190
						message = "path not existed" -- 3190
					} -- 3190
				end -- 3189
				local isDir = Content:isdir(path) -- 3191
				sourceRoot = sourceRoot or _anon_func_13(getProjectDirFromFile, isDir, path) -- 3192
				local messages = { } -- 3193
				if not isDir then -- 3194
					if not (_anon_func_14(path)) then -- 3195
						return { -- 3195
							success = false, -- 3195
							message = "expecting a TypeScript file" -- 3195
						} -- 3195
					end -- 3195
					messages = buildTypeScriptFiles({ -- 3196
						path -- 3196
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3196
				else -- 3197
					local selected = req.body.files -- 3197
					if selected then -- 3197
						if not (type(selected) == "table") then -- 3198
							return { -- 3198
								success = false, -- 3198
								message = "invalid TypeScript targets" -- 3198
							} -- 3198
						end -- 3198
						for _index_0 = 1, #selected do -- 3199
							local file = selected[_index_0] -- 3199
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_15(file)) then -- 3200
								return { -- 3201
									success = false, -- 3201
									message = "TypeScript target must be inside the build directory" -- 3201
								} -- 3201
							end -- 3200
						end -- 3199
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3202
					else -- 3204
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3204
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3205
							"!**/.*/**" -- 3205
						}) -- 3205
						for _index_0 = 1, #_list_0 do -- 3205
							local unit = _list_0[_index_0] -- 3205
							local files -- 3206
							do -- 3206
								local _accum_0 = { } -- 3206
								local _len_0 = 1 -- 3206
								local _list_1 = unit.files -- 3206
								for _index_1 = 1, #_list_1 do -- 3206
									local file = _list_1[_index_1] -- 3206
									if _anon_func_16(file) then -- 3206
										_accum_0[_len_0] = file -- 3206
										_len_0 = _len_0 + 1 -- 3206
									end -- 3206
								end -- 3206
								files = _accum_0 -- 3206
							end -- 3206
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3207
							for _index_1 = 1, #_list_1 do -- 3207
								local result = _list_1[_index_1] -- 3207
								messages[#messages + 1] = result -- 3208
							end -- 3207
						end -- 3205
					end -- 3197
				end -- 3194
				local success = true -- 3209
				for _index_0 = 1, #messages do -- 3210
					local item = messages[_index_0] -- 3210
					if not item.success then -- 3211
						success = false -- 3212
					end -- 3211
				end -- 3210
				local message = nil -- 3213
				if not success then -- 3214
					message = "TypeScript compilation failed" -- 3214
				end -- 3214
				buildSucceeded = success -- 3215
				return { -- 3216
					success = success, -- 3216
					messages = messages, -- 3216
					message = message -- 3216
				} -- 3216
			end -- 3184
		end -- 3184
	end -- 3184
	return { -- 3180
		success = false -- 3180
	} -- 3180
end) -- 3180
HttpServer:post("/download", function(req) -- 3218
	do -- 3219
		local _type_0 = type(req) -- 3219
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3219
		if _tab_0 then -- 3219
			local url -- 3219
			do -- 3219
				local _obj_0 = req.body -- 3219
				local _type_1 = type(_obj_0) -- 3219
				if "table" == _type_1 or "userdata" == _type_1 then -- 3219
					url = _obj_0.url -- 3219
				end -- 3219
			end -- 3219
			local target -- 3219
			do -- 3219
				local _obj_0 = req.body -- 3219
				local _type_1 = type(_obj_0) -- 3219
				if "table" == _type_1 or "userdata" == _type_1 then -- 3219
					target = _obj_0.target -- 3219
				end -- 3219
			end -- 3219
			if url ~= nil and target ~= nil then -- 3219
				local Entry = require("Script.Dev.Entry") -- 3220
				Entry.downloadFile(url, target) -- 3221
				return { -- 3222
					success = true -- 3222
				} -- 3222
			end -- 3219
		end -- 3219
	end -- 3219
	return { -- 3218
		success = false -- 3218
	} -- 3218
end) -- 3218
local isDesktopPlatform -- 3224
isDesktopPlatform = function() -- 3224
	local _val_0 = App.platform -- 3225
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3225
end -- 3224
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3227
local nativeIDEListener = Node() -- 3228
nativeIDEListener:addTo(Director.systemUI) -- 3229
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3230
	nativeIDEState, nativeIDEMessage = state, message -- 3231
end) -- 3230
local _anon_func_17 = function() -- 3234
	local _val_0 = App.platform -- 3234
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3234
end -- 3234
HttpServer:post("/ide", function(req) -- 3233
	if not (_anon_func_17()) then -- 3234
		return { -- 3234
			success = false, -- 3234
			message = "Native IDE is unavailable" -- 3234
		} -- 3234
	end -- 3234
	if not App.webIDEEnabled then -- 3235
		return { -- 3235
			success = false, -- 3235
			message = "Embedded Web IDE is disabled" -- 3235
		} -- 3235
	end -- 3235
	do -- 3236
		local _type_0 = type(req) -- 3236
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3236
		if _tab_0 then -- 3236
			local action -- 3236
			do -- 3236
				local _obj_0 = req.body -- 3236
				local _type_1 = type(_obj_0) -- 3236
				if "table" == _type_1 or "userdata" == _type_1 then -- 3236
					action = _obj_0.action -- 3236
				end -- 3236
			end -- 3236
			if action ~= nil then -- 3236
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3237
					emit("AppWebView", "/ide/" .. action, true) -- 3238
					return { -- 3239
						success = true -- 3239
					} -- 3239
				end -- 3237
			end -- 3236
		end -- 3236
	end -- 3236
	return { -- 3233
		success = false, -- 3233
		message = "invalid IDE action" -- 3233
	} -- 3233
end) -- 3233
local _anon_func_18 = function() -- 3255
	local _val_0 = App.platform -- 3255
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3255
end -- 3255
local getServerStatus -- 3241
getServerStatus = function() -- 3241
	local Entry = require("Script.Dev.Entry") -- 3242
	local running = Entry.getCurrentEntryStatus() -- 3243
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3244
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3245
	return { -- 3247
		success = true, -- 3247
		platform = App.platform, -- 3248
		locale = App.locale, -- 3249
		version = App.version, -- 3250
		url = "http://localhost:8866", -- 3251
		wsConnectionCount = wsConnectionCount, -- 3252
		webIDEConnected = wsConnectionCount > 0, -- 3253
		nativeIDE = { -- 3255
			supported = _anon_func_18(), -- 3255
			enabled = App.webIDEEnabled, -- 3256
			state = nativeIDEState, -- 3257
			message = nativeIDEMessage -- 3258
		}, -- 3254
		typescriptCompiler = { -- 3260
			webIDEReady = webIDECompilerReady, -- 3260
			webIDEGeneration = webIDEConnectionGeneration, -- 3261
			embeddedSupported = supportsCompilerWebView(), -- 3262
			embeddedRequested = compilerRequested, -- 3263
			embeddedReady = compilerReady, -- 3264
			users = compilerUsers, -- 3265
			queuedJobs = #compilerJobs, -- 3266
			failure = compilerFailure -- 3267
		}, -- 3259
		assetPath = Content.assetPath, -- 3268
		writablePath = Content.writablePath, -- 3269
		appPath = Content.appPath, -- 3270
		waTemplateReady = waTemplateReady, -- 3271
		running = running -- 3272
	} -- 3246
end -- 3241
HttpServer:post("/status", function() -- 3275
	return getServerStatus() -- 3276
end) -- 3275
HttpServer:postSchedule("/doctor/fix", function(req) -- 3278
	do -- 3279
		local _type_0 = type(req) -- 3279
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3279
		if _tab_0 then -- 3279
			local openWebIDE -- 3279
			do -- 3279
				local _obj_0 = req.body -- 3279
				local _type_1 = type(_obj_0) -- 3279
				if "table" == _type_1 or "userdata" == _type_1 then -- 3279
					openWebIDE = _obj_0.openWebIDE -- 3279
				end -- 3279
			end -- 3279
			if openWebIDE ~= nil then -- 3279
				if not openWebIDE then -- 3280
					return { -- 3281
						success = false, -- 3281
						message = "nothing to fix" -- 3281
					} -- 3281
				end -- 3280
				local status = getServerStatus() -- 3282
				if status.webIDEConnected then -- 3283
					return { -- 3284
						success = true, -- 3284
						fixed = false, -- 3284
						message = "Web IDE already connected.", -- 3284
						status = status -- 3284
					} -- 3284
				end -- 3283
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3285
				if waitSeconds > 0 then -- 3286
					local deadline = os.time() + waitSeconds -- 3287
					repeat -- 3288
						sleep(0.2) -- 3289
						status = getServerStatus() -- 3290
						if status.webIDEConnected then -- 3291
							return { -- 3292
								success = true, -- 3292
								fixed = false, -- 3292
								reconnected = true, -- 3292
								message = "Web IDE reconnected.", -- 3292
								status = status -- 3292
							} -- 3292
						end -- 3291
					until os.time() >= deadline -- 3288
				end -- 3286
				if not isDesktopPlatform() then -- 3294
					return { -- 3295
						success = false, -- 3295
						message = "opening Web IDE is only supported on desktop platforms", -- 3295
						status = status -- 3295
					} -- 3295
				end -- 3294
				local url = "http://localhost:8866" -- 3296
				App:openURL(url) -- 3297
				status.openedURL = url -- 3298
				return { -- 3299
					success = true, -- 3299
					fixed = true, -- 3299
					message = "Opened Web IDE in the local browser.", -- 3299
					url = url, -- 3299
					status = status -- 3299
				} -- 3299
			end -- 3279
		end -- 3279
	end -- 3279
	return { -- 3278
		success = false, -- 3278
		message = "invalid call" -- 3278
	} -- 3278
end) -- 3278
local status = { } -- 3301
_module_0 = status -- 3302
status.transpileTSFile = transpileTSFile -- 3304
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3305
HttpServer:post("/build/plan", function(req) -- 3307
	do -- 3308
		local _type_0 = type(req) -- 3308
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3308
		if _tab_0 then -- 3308
			local path -- 3308
			do -- 3308
				local _obj_0 = req.body -- 3308
				local _type_1 = type(_obj_0) -- 3308
				if "table" == _type_1 or "userdata" == _type_1 then -- 3308
					path = _obj_0.path -- 3308
				end -- 3308
			end -- 3308
			if path ~= nil then -- 3308
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3309
					return invalidArguments -- 3309
				end -- 3309
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3310
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3311
				do -- 3312
					local _exp_0 = req.body.mode -- 3312
					if "editor" == _exp_0 then -- 3313
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3314
							return invalidArguments -- 3314
						end -- 3314
						return { -- 3315
							success = true, -- 3315
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3315
						} -- 3315
					elseif "cli" == _exp_0 then -- 3316
						return { -- 3317
							success = true, -- 3317
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3317
								"!**/API/**", -- 3317
								"!**/build/**", -- 3317
								"!**/dist/**", -- 3317
								"!**/target/**", -- 3317
								"!**/vendor/**" -- 3317
							}) -- 3317
						} -- 3317
					end -- 3312
				end -- 3312
				return { -- 3318
					success = true, -- 3318
					units = BuildPlan.planDirectoryBuild(path, project) -- 3318
				} -- 3318
			end -- 3308
		end -- 3308
	end -- 3308
	return invalidArguments -- 3307
end) -- 3307
HttpServer:postSchedule("/godot/project", function(req) -- 3321
	do -- 3322
		local _type_0 = type(req) -- 3322
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3322
		if _tab_0 then -- 3322
			local path -- 3322
			do -- 3322
				local _obj_0 = req.body -- 3322
				local _type_1 = type(_obj_0) -- 3322
				if "table" == _type_1 or "userdata" == _type_1 then -- 3322
					path = _obj_0.path -- 3322
				end -- 3322
			end -- 3322
			if path ~= nil then -- 3322
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3323
					return invalidArguments -- 3323
				end -- 3323
				local releaseAgent = AgentHost.acquire() -- 3324
				local _ <close> = setmetatable({ }, { -- 3325
					__close = function() -- 3325
						return releaseAgent() -- 3325
					end -- 3325
				}) -- 3325
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3326
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3327
				if not project then -- 3328
					return { -- 3328
						success = true, -- 3328
						found = false -- 3328
					} -- 3328
				end -- 3328
				if not (req.body.build == true) then -- 3329
					return { -- 3329
						success = true, -- 3329
						found = true, -- 3329
						projectRoot = project -- 3329
					} -- 3329
				end -- 3329
				local result -- 3330
				local promise = GodotBuild.buildGodotProject(project) -- 3331
				local onFulfilled -- 3332
				onFulfilled = function(_, value) -- 3332
					result = value -- 3333
				end -- 3332
				local onRejected -- 3334
				onRejected = function(_, err) -- 3334
					result = { -- 3335
						success = false, -- 3335
						message = tostring(err) -- 3335
					} -- 3335
				end -- 3334
				promise["then"](promise, onFulfilled, onRejected) -- 3336
				wait(function() -- 3337
					return result ~= nil -- 3337
				end) -- 3337
				result.found = true -- 3338
				result.projectRoot = project -- 3339
				return result -- 3340
			end -- 3322
		end -- 3322
	end -- 3322
	return invalidArguments -- 3321
end) -- 3321
status.buildAsync = function(path, projectRoot) -- 3342
	if projectRoot == nil then -- 3342
		projectRoot = nil -- 3342
	end -- 3342
	if not Content:exist(path) then -- 3343
		return { -- 3344
			success = false, -- 3344
			file = path, -- 3344
			message = "file not existed" -- 3344
		} -- 3344
	end -- 3343
	do -- 3345
		local _exp_0 = Path:getExt(path) -- 3345
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3345
			if '' == Path:getExt(Path:getName(path)) then -- 3346
				local content = Content:loadAsync(path) -- 3347
				if content then -- 3347
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3348
					if resultCodes then -- 3349
						return { -- 3350
							success = true, -- 3350
							file = path -- 3350
						} -- 3350
					else -- 3352
						return { -- 3352
							success = false, -- 3352
							file = path, -- 3352
							message = err -- 3352
						} -- 3352
					end -- 3349
				end -- 3347
			end -- 3346
		elseif "lua" == _exp_0 then -- 3353
			local content = Content:loadAsync(path) -- 3354
			if content then -- 3354
				do -- 3355
					local isTIC80 = CheckTIC80Code(content) -- 3355
					if isTIC80 then -- 3355
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3356
					end -- 3355
				end -- 3355
				local success, info -- 3357
				do -- 3357
					local _obj_0 = luaCheck(path, content) -- 3357
					success, info = _obj_0.success, _obj_0.info -- 3357
				end -- 3357
				if success then -- 3358
					return { -- 3359
						success = true, -- 3359
						file = path -- 3359
					} -- 3359
				elseif info and #info > 0 then -- 3360
					local messages = { } -- 3361
					for _index_0 = 1, #info do -- 3362
						local _des_0 = info[_index_0] -- 3362
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3362
						local lineText = "" -- 3363
						if line then -- 3364
							local currentLine = 1 -- 3365
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3366
								if currentLine == line then -- 3367
									lineText = text -- 3368
									break -- 3369
								end -- 3367
								currentLine = currentLine + 1 -- 3370
							end -- 3366
						end -- 3364
						if line then -- 3371
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3372
						else -- 3374
							messages[#messages + 1] = message -- 3374
						end -- 3371
					end -- 3362
					return { -- 3375
						success = false, -- 3375
						file = path, -- 3375
						message = table.concat(messages, "\n") -- 3375
					} -- 3375
				else -- 3377
					return { -- 3377
						success = false, -- 3377
						file = path, -- 3377
						message = "lua check failed" -- 3377
					} -- 3377
				end -- 3358
			end -- 3354
		elseif "yarn" == _exp_0 then -- 3378
			local content = Content:loadAsync(path) -- 3379
			if content then -- 3379
				local res, _, err = yarncompile(content, true) -- 3380
				if res then -- 3380
					return { -- 3381
						success = true, -- 3381
						file = path -- 3381
					} -- 3381
				else -- 3383
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3383
					local lineText = "" -- 3384
					if line then -- 3385
						local currentLine = 1 -- 3386
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3387
							if currentLine == line then -- 3388
								lineText = text -- 3389
								break -- 3390
							end -- 3388
							currentLine = currentLine + 1 -- 3391
						end -- 3387
					end -- 3385
					if node ~= "" then -- 3392
						node = "node: " .. tostring(node) .. ", " -- 3393
					else -- 3394
						node = "" -- 3394
					end -- 3392
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3395
					return { -- 3396
						success = false, -- 3396
						file = path, -- 3396
						message = message -- 3396
					} -- 3396
				end -- 3380
			end -- 3379
		end -- 3345
	end -- 3345
	return { -- 3397
		success = false, -- 3397
		file = path, -- 3397
		message = "invalid file to build" -- 3397
	} -- 3397
end -- 3342
HttpServer:postSchedule("/git/commit-files", function(req) -- 3399
	do -- 3400
		local _type_0 = type(req) -- 3400
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3400
		if _tab_0 then -- 3400
			local body = req.body -- 3400
			if body ~= nil then -- 3400
				local repoPath, commit = body.repoPath, body.commit -- 3401
				if gitInvalidRepoPath(repoPath) then -- 3402
					return { -- 3402
						success = false, -- 3402
						message = "invalid repoPath" -- 3402
					} -- 3402
				end -- 3402
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3403
					return { -- 3403
						success = false, -- 3403
						message = "invalid commit" -- 3403
					} -- 3403
				end -- 3403
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3404
				if not res.success then -- 3405
					return res -- 3405
				end -- 3405
				return { -- 3406
					success = true, -- 3406
					status = res.status, -- 3406
					data = res.status and res.status.data -- 3406
				} -- 3406
			end -- 3400
		end -- 3400
	end -- 3400
	return invalidArguments -- 3399
end) -- 3399
Director.systemScheduler:schedule(once(function() -- 3410
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3411
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3412
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3413
		local storedAsset -- 3416
		storedAsset = function(file) -- 3416
			if Content:exist(file) then -- 3417
				return Content:load(file) -- 3418
			elseif Content:exist(file .. ".gz") then -- 3419
				return Content:load(file .. ".gz") -- 3420
			else -- 3421
				return "" -- 3421
			end -- 3417
		end -- 3416
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3422
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3423
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3424
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3425
		local readyContent = table.concat({ -- 3427
			App.version, -- 3427
			storedAsset(doraWeb), -- 3428
			storedAsset(heavyAssets), -- 3429
			storedAsset(runtimeIndex), -- 3430
			storedAsset(compilerIndex), -- 3431
			storedAsset(manifest) -- 3432
		}, "\n") -- 3426
		local needReload -- 3434
		if Content:exist(doraReady) then -- 3434
			needReload = readyContent ~= Content:load(doraReady) -- 3435
		else -- 3436
			needReload = true -- 3436
		end -- 3434
		if needReload then -- 3437
			Content:remove(Path(Content.appPath, ".www")) -- 3438
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3439
			Content:save(doraReady, readyContent) -- 3443
			print("Dora Dora is ready!") -- 3444
		end -- 3437
	end -- 3413
	if App.platform == "Emscripten" then -- 3445
		status.url = nil -- 3446
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3447
	end -- 3445
	HttpServer:clearStaticCacheControls() -- 3448
	HttpServer:setStaticCacheControl("no-cache") -- 3449
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3450
	if HttpServer:start(8866) then -- 3454
		local localIP = HttpServer.localIP -- 3455
		if localIP == "" then -- 3456
			localIP = "localhost" -- 3456
		end -- 3456
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3457
		return HttpServer:startWS(8868) -- 3458
	else -- 3460
		status.url = nil -- 3460
		return print("8866 Port not available!") -- 3461
	end -- 3454
end)) -- 3410
nativeExportFormats = function(root, cli) -- 3463
	if App.platform == "Web" then -- 3464
		return nil -- 3464
	end -- 3464
	root = Path(root, "") -- 3465
	local relative = relativeToRoot(root, Content.writablePath) -- 3466
	if relative == "" then -- 3467
		return nil -- 3468
	end -- 3467
	if relative then -- 3469
		for part in relative:gmatch("[^/\\]+") do -- 3471
			if part:sub(1, 1) == "." then -- 3472
				return nil -- 3472
			end -- 3472
		end -- 3471
	elseif not cli then -- 3473
		return nil -- 3474
	end -- 3469
	return { -- 3475
		"windows", -- 3475
		"android" -- 3475
	} -- 3475
end -- 3463
nativeExportInfo = function(projectRoot) -- 3477
	local formats = nativeExportFormats(projectRoot) -- 3478
	local legacy -- 3479
	if formats then -- 3479
		local _exp_0 = App.platform -- 3480
		if "Windows" == _exp_0 then -- 3481
			legacy = "windows" -- 3481
		elseif "Android" == _exp_0 then -- 3482
			legacy = "android" -- 3482
		end -- 3480
	end -- 3479
	return { -- 3483
		success = true, -- 3483
		found = true, -- 3483
		projectRoot = projectRoot, -- 3483
		title = Path:getFilename(projectRoot), -- 3483
		nativeExports = formats, -- 3483
		nativeExport = legacy, -- 3483
		androidExportOnDevice = App.platform == "Android" -- 3483
	} -- 3483
end -- 3477
local nativeExporting = false -- 3486
local exportTemplateJobs = { } -- 3487
local _anon_func_19 = function(format, formats) -- 3494
	for _index_0 = 1, #formats do -- 3494
		if formats[_index_0] == format then -- 3494
			return true -- 3494
		end -- 3494
	end -- 3494
	return false -- 3494
end -- 3494
local _anon_func_20 = function() -- 3496
	local _val_0 = App.platform -- 3496
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3496
end -- 3496
local _anon_func_21 = function(file) -- 3506
	local _val_0 = Path:getExt(file) -- 3506
	return "lua" == _val_0 or "yue" == _val_0 or "tl" == _val_0 or "xml" == _val_0 or "wasm" == _val_0 -- 3506
end -- 3506
local exportGame -- 3489
exportGame = function(req, signing, job) -- 3489
	do -- 3490
		local _type_0 = type(req) -- 3490
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3490
		if _tab_0 then -- 3490
			local path -- 3490
			do -- 3490
				local _obj_0 = req.body -- 3490
				local _type_1 = type(_obj_0) -- 3490
				if "table" == _type_1 or "userdata" == _type_1 then -- 3490
					path = _obj_0.path -- 3490
				end -- 3490
			end -- 3490
			local format -- 3490
			do -- 3490
				local _obj_0 = req.body -- 3490
				local _type_1 = type(_obj_0) -- 3490
				if "table" == _type_1 or "userdata" == _type_1 then -- 3490
					format = _obj_0.format -- 3490
				end -- 3490
			end -- 3490
			if path ~= nil and format ~= nil then -- 3490
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3491
					return invalidArguments -- 3491
				end -- 3491
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3492
				local web -- 3493
				web = ("html" == format or "http" == format) -- 3493
				if not (formats and (web or (#formats > 0 and _anon_func_19(format, formats))) and isProjectRootDir(path)) then -- 3494
					return invalidArguments -- 3494
				end -- 3494
				if signing then -- 3495
					if not (format == "android" and _anon_func_20()) then -- 3496
						return invalidArguments -- 3496
					end -- 3496
					local android = req.body.android -- 3497
					if not (type(android) == "table" and type(android.game) == "table") then -- 3498
						return invalidArguments -- 3498
					end -- 3498
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3499
						return invalidArguments -- 3499
					end -- 3499
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3500
						return invalidArguments -- 3500
					end -- 3500
				elseif format == "android" and App.platform ~= "Android" then -- 3501
					return { -- 3502
						success = false, -- 3502
						message = "Use the local APK signing endpoint" -- 3502
					} -- 3502
				end -- 3495
				local zh = App.locale:match("^zh") -- 3503
				local entry -- 3504
				local _list_0 = Content:getFiles(path) -- 3505
				for _index_0 = 1, #_list_0 do -- 3505
					local file = _list_0[_index_0] -- 3505
					if Path:getName(file):lower() == "init" and _anon_func_21(file) then -- 3506
						entry = Path(path, Path:replaceExt(file, "")) -- 3507
						break -- 3508
					end -- 3506
				end -- 3505
				if not entry then -- 3509
					return { -- 3510
						success = false, -- 3510
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3510
					} -- 3510
				end -- 3509
				local template -- 3511
				if job then -- 3512
					template = { -- 3514
						chooseSource = function(target, message) -- 3514
							job.target = target -- 3515
							job.attempt = (job.attempt or 0) + 1 -- 3516
							job.message = message -- 3517
							job.source = nil -- 3518
							job.progress = 0 -- 3519
							local expires = App.runningTime + 180 -- 3520
							wait(function() -- 3521
								return job.source or job.canceled or App.runningTime >= expires -- 3521
							end) -- 3521
							if not (job.source or job.canceled) then -- 3522
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3523
							end -- 3522
							return job.source -- 3524
						end, -- 3514
						onProgress = function(status) -- 3525
							job.progress = status.progress -- 3526
							if status.progress >= 1 then -- 3527
								job.target = nil -- 3527
							end -- 3527
						end -- 3525
					} -- 3513
				end -- 3512
				local title = Path:getFilename(path) -- 3529
				local exporter = require("Script.Dev.NativeGameExport") -- 3530
				if format == "android" and not signing then -- 3531
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3532
					if ok then -- 3533
						return { -- 3533
							success = true -- 3533
						} -- 3533
					end -- 3533
					return { -- 3534
						success = false, -- 3534
						canceled = job and job.canceled, -- 3534
						message = tostring(result) -- 3534
					} -- 3534
				end -- 3531
				local newId = require("dora.new_game_id") -- 3535
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3536
				if not Content:mkdir(destination) then -- 3537
					return { -- 3538
						success = false, -- 3538
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3538
					} -- 3538
				end -- 3537
				local ok, result = pcall(function() -- 3539
					if format == "windows" then -- 3540
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3541
						return { -- 3542
							success = true, -- 3542
							archive = archive -- 3542
						} -- 3542
					end -- 3540
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3543
					return { -- 3544
						success = true, -- 3544
						archive = archive, -- 3544
						signingKey = signingKey -- 3544
					} -- 3544
				end) -- 3539
				if ok then -- 3545
					return result -- 3545
				end -- 3545
				Content:remove(destination) -- 3546
				return { -- 3547
					success = false, -- 3547
					canceled = job and job.canceled, -- 3547
					message = tostring(result) -- 3547
				} -- 3547
			end -- 3490
		end -- 3490
	end -- 3490
	return invalidArguments -- 3548
end -- 3489
local releaseExportJob -- 3550
releaseExportJob = function(job, removeArchive) -- 3550
	exportTemplateJobs[job.id] = nil -- 3551
	if removeArchive and job.result.archive then -- 3552
		Content:remove(Path:getPath(job.result.archive)) -- 3553
	end -- 3552
	job.result = nil -- 3554
end -- 3550
local handleNativeExport -- 3556
handleNativeExport = function(req, signing) -- 3556
	if signing == nil then -- 3556
		signing = false -- 3556
	end -- 3556
	local body = req.body -- 3557
	if not (type(body) == "table") then -- 3558
		return invalidArguments -- 3558
	end -- 3558
	local id = body.templateJob -- 3559
	if id ~= nil then -- 3560
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3561
			return invalidArguments -- 3561
		end -- 3561
	end -- 3560
	do -- 3562
		local action = body.templateAction -- 3562
		if action then -- 3562
			local job = exportTemplateJobs[id] -- 3563
			if not (job and job.signing == signing) then -- 3564
				return invalidArguments -- 3564
			end -- 3564
			if action == "status" then -- 3565
				local result = job.result -- 3566
				if result then -- 3566
					if body.retainResult == true then -- 3567
						if not job.read then -- 3569
							job.read = true -- 3570
							job.expires = App.runningTime + 21 * 60 -- 3571
						end -- 3569
					else -- 3573
						releaseExportJob(job, false) -- 3574
					end -- 3567
					return { -- 3575
						success = true, -- 3575
						result = result, -- 3575
						retained = body.retainResult == true -- 3575
					} -- 3575
				end -- 3566
			elseif action == "finish" then -- 3576
				if not (job.result and job.read) then -- 3577
					return invalidArguments -- 3577
				end -- 3577
				releaseExportJob(job, true) -- 3578
				return { -- 3579
					success = true -- 3579
				} -- 3579
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3580
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3581
					return invalidArguments -- 3581
				end -- 3581
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3582
					return invalidArguments -- 3582
				end -- 3582
				if action == "cancel" then -- 3583
					job.canceled = true -- 3584
				else -- 3586
					job.source = action -- 3586
					job.message = nil -- 3587
				end -- 3583
			else -- 3589
				return invalidArguments -- 3589
			end -- 3565
			return { -- 3590
				success = true, -- 3590
				target = job.target, -- 3590
				source = job.source, -- 3590
				progress = job.progress, -- 3590
				canceled = job.canceled, -- 3590
				attempt = job.attempt, -- 3590
				message = job.message -- 3590
			} -- 3590
		end -- 3562
	end -- 3562
	do -- 3591
		local existing = exportTemplateJobs[id] -- 3591
		if existing then -- 3591
			if not (existing.signing == signing) then -- 3592
				return invalidArguments -- 3592
			end -- 3592
			return { -- 3593
				success = true, -- 3593
				pending = true -- 3593
			} -- 3593
		end -- 3591
	end -- 3591
	if nativeExporting then -- 3594
		local zh = App.locale:match("^zh") -- 3595
		return { -- 3596
			success = false, -- 3596
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3596
		} -- 3596
	end -- 3594
	nativeExporting = true -- 3597
	if not id then -- 3598
		local _ <close> = setmetatable({ }, { -- 3599
			__close = function() -- 3599
				nativeExporting = false -- 3599
			end -- 3599
		}) -- 3599
		return exportGame(req, signing) -- 3600
	end -- 3598
	local job = { -- 3601
		id = id, -- 3601
		signing = signing -- 3601
	} -- 3601
	exportTemplateJobs[id] = job -- 3602
	Director.systemScheduler:schedule(once(function() -- 3605
		local ok, result = pcall(exportGame, req, signing, job) -- 3606
		req = nil -- 3607
		job.result = ok and result or { -- 3608
			success = false, -- 3608
			message = tostring(result) -- 3608
		} -- 3608
		result = nil -- 3609
		nativeExporting = false -- 3610
		job.expires = App.runningTime + 120 -- 3611
		while exportTemplateJobs[id] == job do -- 3612
			local remaining = job.expires - App.runningTime -- 3613
			if remaining <= 0 then -- 3614
				releaseExportJob(job, true) -- 3615
				break -- 3616
			end -- 3614
			sleep(remaining) -- 3617
		end -- 3612
	end)) -- 3605
	return { -- 3618
		success = true, -- 3618
		pending = true -- 3618
	} -- 3618
end -- 3556
HttpServer:postSchedule("/native-game/export", function(req) -- 3620
	return handleNativeExport(req) -- 3620
end) -- 3620
HttpServer:postSchedule("/native-game/sign", function(req) -- 3621
	return handleNativeExport(req, true) -- 3621
end) -- 3621
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3623
return _module_0 -- 1
