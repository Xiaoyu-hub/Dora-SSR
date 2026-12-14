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
HttpServer:postSchedule("/agent/session/delete", function(req) -- 789
	do -- 790
		local _type_0 = type(req) -- 790
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 790
		if _tab_0 then -- 790
			local sessionId -- 790
			do -- 790
				local _obj_0 = req.body -- 790
				local _type_1 = type(_obj_0) -- 790
				if "table" == _type_1 or "userdata" == _type_1 then -- 790
					sessionId = _obj_0.sessionId -- 790
				end -- 790
			end -- 790
			if sessionId ~= nil then -- 790
				local operation = AgentSession.beginSessionDeletion(sessionId) -- 791
				if not operation.success then -- 792
					return operation -- 792
				end -- 792
				local _ <close> = setmetatable({ }, { -- 793
					__close = function() -- 793
						return operation.close() -- 793
					end -- 793
				}) -- 793
				local deadline = App.runningTime + 10 -- 794
				while true do -- 795
					local result = operation.poll() -- 796
					if not result.success then -- 797
						return result -- 797
					end -- 797
					if result.quiescent then -- 798
						return operation.finish() -- 798
					end -- 798
					if App.runningTime >= deadline then -- 799
						return { -- 800
							success = false, -- 800
							message = "session task tree did not stop before the deletion deadline; conversation retained" -- 800
						} -- 800
					end -- 799
					sleep(0.02) -- 801
				end -- 795
			end -- 790
		end -- 790
	end -- 790
	return invalidArguments -- 789
end) -- 789
HttpServer:post("/agent/session/create-sub", function(req) -- 803
	do -- 804
		local _type_0 = type(req) -- 804
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 804
		if _tab_0 then -- 804
			local parentSessionId -- 804
			do -- 804
				local _obj_0 = req.body -- 804
				local _type_1 = type(_obj_0) -- 804
				if "table" == _type_1 or "userdata" == _type_1 then -- 804
					parentSessionId = _obj_0.parentSessionId -- 804
				end -- 804
			end -- 804
			local title -- 804
			do -- 804
				local _obj_0 = req.body -- 804
				local _type_1 = type(_obj_0) -- 804
				if "table" == _type_1 or "userdata" == _type_1 then -- 804
					title = _obj_0.title -- 804
				end -- 804
			end -- 804
			if parentSessionId ~= nil and title ~= nil then -- 804
				return AgentSession.createSubSession(parentSessionId, title) -- 805
			end -- 804
		end -- 804
	end -- 804
	return invalidArguments -- 803
end) -- 803
HttpServer:post("/agent/session/get", function(req) -- 807
	do -- 808
		local _type_0 = type(req) -- 808
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 808
		if _tab_0 then -- 808
			local sessionId -- 808
			do -- 808
				local _obj_0 = req.body -- 808
				local _type_1 = type(_obj_0) -- 808
				if "table" == _type_1 or "userdata" == _type_1 then -- 808
					sessionId = _obj_0.sessionId -- 808
				end -- 808
			end -- 808
			if sessionId ~= nil then -- 808
				return AgentSession.getSession(sessionId) -- 809
			end -- 808
		end -- 808
	end -- 808
	return invalidArguments -- 807
end) -- 807
HttpServer:post("/agent/vision/asset", function(req) -- 811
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
			local path -- 812
			do -- 812
				local _obj_0 = req.body -- 812
				local _type_1 = type(_obj_0) -- 812
				if "table" == _type_1 or "userdata" == _type_1 then -- 812
					path = _obj_0.path -- 812
				end -- 812
			end -- 812
			if sessionId ~= nil and path ~= nil then -- 812
				return AgentVisionAssets.getSessionVisionImageFromPath(sessionId, path) -- 813
			end -- 812
		end -- 812
	end -- 812
	return invalidArguments -- 811
end) -- 811
HttpServer:post("/agent/session/mode", function(req) -- 815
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
			local workMode -- 816
			do -- 816
				local _obj_0 = req.body -- 816
				local _type_1 = type(_obj_0) -- 816
				if "table" == _type_1 or "userdata" == _type_1 then -- 816
					workMode = _obj_0.workMode -- 816
				end -- 816
			end -- 816
			if sessionId ~= nil and workMode ~= nil then -- 816
				return AgentSession.setWorkMode(sessionId, workMode) -- 817
			end -- 816
		end -- 816
	end -- 816
	return invalidArguments -- 815
end) -- 815
HttpServer:post("/agent/session/send", function(req) -- 819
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
			local prompt -- 820
			do -- 820
				local _obj_0 = req.body -- 820
				local _type_1 = type(_obj_0) -- 820
				if "table" == _type_1 or "userdata" == _type_1 then -- 820
					prompt = _obj_0.prompt -- 820
				end -- 820
			end -- 820
			if sessionId ~= nil and prompt ~= nil then -- 820
				return AgentSession.sendPrompt(sessionId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId, nil, nil, req.body.submission) -- 821
			end -- 820
		end -- 820
	end -- 820
	return invalidArguments -- 819
end) -- 819
HttpServer:post("/agent/session/send-local", function(req) -- 823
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
			local localAgentConfigId -- 824
			do -- 824
				local _obj_0 = req.body -- 824
				local _type_1 = type(_obj_0) -- 824
				if "table" == _type_1 or "userdata" == _type_1 then -- 824
					localAgentConfigId = _obj_0.localAgentConfigId -- 824
				end -- 824
			end -- 824
			if sessionId ~= nil and prompt ~= nil and localAgentConfigId ~= nil then -- 824
				return AgentSession.sendLocalPrompt(sessionId, prompt, localAgentConfigId, req.body.submission) -- 825
			end -- 824
		end -- 824
	end -- 824
	return invalidArguments -- 823
end) -- 823
HttpServer:post("/agent/session/local/new", function(req) -- 827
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
			if sessionId ~= nil then -- 828
				return AgentLocalAgent.abandonSession(sessionId) -- 829
			end -- 828
		end -- 828
	end -- 828
	return invalidArguments -- 827
end) -- 827
HttpServer:post("/agent/session/local/info", function(req) -- 831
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
				local info = AgentLocalAgent.getSessionInfo(sessionId) -- 833
				return { -- 834
					success = true, -- 834
					info = info -- 834
				} -- 834
			end -- 832
		end -- 832
	end -- 832
	return invalidArguments -- 831
end) -- 831
HttpServer:post("/agent/session/continue", function(req) -- 836
	do -- 837
		local _type_0 = type(req) -- 837
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 837
		if _tab_0 then -- 837
			local sessionId -- 837
			do -- 837
				local _obj_0 = req.body -- 837
				local _type_1 = type(_obj_0) -- 837
				if "table" == _type_1 or "userdata" == _type_1 then -- 837
					sessionId = _obj_0.sessionId -- 837
				end -- 837
			end -- 837
			if sessionId ~= nil then -- 837
				return AgentSession.continuePrompt(sessionId, req.body.disabledAgentTools, req.body.llmConfigId) -- 838
			end -- 837
		end -- 837
	end -- 837
	return invalidArguments -- 836
end) -- 836
HttpServer:post("/agent/session/finish-handoff", function(req) -- 840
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
				return AgentSession.finishSubSessionHandoff(sessionId, req.body.llmConfigId) -- 842
			end -- 841
		end -- 841
	end -- 841
	return invalidArguments -- 840
end) -- 840
HttpServer:post("/agent/session/resend", function(req) -- 844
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
			local messageId -- 845
			do -- 845
				local _obj_0 = req.body -- 845
				local _type_1 = type(_obj_0) -- 845
				if "table" == _type_1 or "userdata" == _type_1 then -- 845
					messageId = _obj_0.messageId -- 845
				end -- 845
			end -- 845
			local prompt -- 845
			do -- 845
				local _obj_0 = req.body -- 845
				local _type_1 = type(_obj_0) -- 845
				if "table" == _type_1 or "userdata" == _type_1 then -- 845
					prompt = _obj_0.prompt -- 845
				end -- 845
			end -- 845
			if sessionId ~= nil and messageId ~= nil and prompt ~= nil then -- 845
				return AgentSession.resendPrompt(sessionId, messageId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId) -- 846
			end -- 845
		end -- 845
	end -- 845
	return invalidArguments -- 844
end) -- 844
HttpServer:post("/agent/session/questionnaire/respond", function(req) -- 848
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
			local questionnaireId -- 849
			do -- 849
				local _obj_0 = req.body -- 849
				local _type_1 = type(_obj_0) -- 849
				if "table" == _type_1 or "userdata" == _type_1 then -- 849
					questionnaireId = _obj_0.questionnaireId -- 849
				end -- 849
			end -- 849
			local answers -- 849
			do -- 849
				local _obj_0 = req.body -- 849
				local _type_1 = type(_obj_0) -- 849
				if "table" == _type_1 or "userdata" == _type_1 then -- 849
					answers = _obj_0.answers -- 849
				end -- 849
			end -- 849
			if sessionId ~= nil and questionnaireId ~= nil and answers ~= nil then -- 849
				return AgentSession.respondQuestionnaire(sessionId, questionnaireId, answers, req.body.llmConfigId) -- 850
			end -- 849
		end -- 849
	end -- 849
	return invalidArguments -- 848
end) -- 848
HttpServer:post("/agent/session/questionnaire/cancel", function(req) -- 852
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
			if sessionId ~= nil and questionnaireId ~= nil then -- 853
				return AgentSession.cancelQuestionnaire(sessionId, questionnaireId, req.body.llmConfigId) -- 854
			end -- 853
		end -- 853
	end -- 853
	return invalidArguments -- 852
end) -- 852
HttpServer:post("/agent/task/status", function(req) -- 856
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
			if sessionId ~= nil then -- 857
				local res = AgentSession.getSession(sessionId) -- 858
				if not res.success then -- 859
					return res -- 859
				end -- 859
				local taskId = res.session.currentTaskId -- 860
				local checkpoints -- 861
				if taskId then -- 861
					checkpoints = AgentTools.listCheckpoints(taskId) -- 861
				else -- 861
					checkpoints = { } -- 861
				end -- 861
				return { -- 863
					success = true, -- 863
					session = res.session, -- 864
					relatedSessions = res.relatedSessions, -- 865
					spawnInfo = res.spawnInfo, -- 866
					messages = res.messages, -- 867
					steps = res.steps, -- 868
					checkpoints = checkpoints, -- 869
					pendingQuestionnaire = res.pendingQuestionnaire, -- 870
					hasActivePlan = res.hasActivePlan -- 871
				} -- 862
			end -- 857
		end -- 857
	end -- 857
	return invalidArguments -- 856
end) -- 856
HttpServer:post("/agent/task/running", function() -- 873
	local res = AgentSession.listRunningSessions() -- 874
	if res.success and #res.sessions == 0 then -- 875
		res.sessions = nil -- 876
	end -- 875
	return res -- 877
end) -- 873
HttpServer:post("/agent/task/stop", function(req) -- 879
	do -- 880
		local _type_0 = type(req) -- 880
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 880
		if _tab_0 then -- 880
			local sessionId -- 880
			do -- 880
				local _obj_0 = req.body -- 880
				local _type_1 = type(_obj_0) -- 880
				if "table" == _type_1 or "userdata" == _type_1 then -- 880
					sessionId = _obj_0.sessionId -- 880
				end -- 880
			end -- 880
			if sessionId ~= nil then -- 880
				return AgentSession.stopSessionTask(sessionId) -- 881
			end -- 880
		end -- 880
	end -- 880
	return invalidArguments -- 879
end) -- 879
HttpServer:post("/agent/checkpoint/list", function(req) -- 883
	do -- 884
		local _type_0 = type(req) -- 884
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 884
		if _tab_0 then -- 884
			local taskId -- 884
			do -- 884
				local _obj_0 = req.body -- 884
				local _type_1 = type(_obj_0) -- 884
				if "table" == _type_1 or "userdata" == _type_1 then -- 884
					taskId = _obj_0.taskId -- 884
				end -- 884
			end -- 884
			local sessionId -- 884
			do -- 884
				local _obj_0 = req.body -- 884
				local _type_1 = type(_obj_0) -- 884
				if "table" == _type_1 or "userdata" == _type_1 then -- 884
					sessionId = _obj_0.sessionId -- 884
				end -- 884
			end -- 884
			if sessionId ~= nil then -- 884
				if not taskId and sessionId then -- 885
					taskId = AgentSession.getCurrentTaskId(sessionId) -- 886
				end -- 885
				if not taskId then -- 887
					return { -- 887
						success = false, -- 887
						message = "task not found" -- 887
					} -- 887
				end -- 887
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 888
				if not access.success then -- 889
					return access -- 889
				end -- 889
				return { -- 891
					success = true, -- 891
					taskId = taskId, -- 892
					checkpoints = AgentTools.listCheckpoints(taskId) -- 893
				} -- 890
			end -- 884
		end -- 884
	end -- 884
	return invalidArguments -- 883
end) -- 883
HttpServer:post("/agent/checkpoint/diff", function(req) -- 895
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
				return AgentTools.getCheckpointDiff(checkpointId) -- 900
			end -- 896
		end -- 896
	end -- 896
	return invalidArguments -- 895
end) -- 895
HttpServer:post("/agent/task/diff", function(req) -- 902
	do -- 903
		local _type_0 = type(req) -- 903
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 903
		if _tab_0 then -- 903
			local sessionId -- 903
			do -- 903
				local _obj_0 = req.body -- 903
				local _type_1 = type(_obj_0) -- 903
				if "table" == _type_1 or "userdata" == _type_1 then -- 903
					sessionId = _obj_0.sessionId -- 903
				end -- 903
			end -- 903
			local taskId -- 903
			do -- 903
				local _obj_0 = req.body -- 903
				local _type_1 = type(_obj_0) -- 903
				if "table" == _type_1 or "userdata" == _type_1 then -- 903
					taskId = _obj_0.taskId -- 903
				end -- 903
			end -- 903
			if sessionId ~= nil and taskId ~= nil then -- 903
				if not (taskId > 0) then -- 904
					return { -- 904
						success = false, -- 904
						message = "invalid taskId" -- 904
					} -- 904
				end -- 904
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 905
				if not access.success then -- 906
					return access -- 906
				end -- 906
				return AgentTools.getTaskChangeSetDiff(taskId) -- 907
			end -- 903
		end -- 903
	end -- 903
	return invalidArguments -- 902
end) -- 902
HttpServer:post("/agent/checkpoint/rollback", function(req) -- 909
	do -- 910
		local _type_0 = type(req) -- 910
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 910
		if _tab_0 then -- 910
			local sessionId -- 910
			do -- 910
				local _obj_0 = req.body -- 910
				local _type_1 = type(_obj_0) -- 910
				if "table" == _type_1 or "userdata" == _type_1 then -- 910
					sessionId = _obj_0.sessionId -- 910
				end -- 910
			end -- 910
			local checkpointId -- 910
			do -- 910
				local _obj_0 = req.body -- 910
				local _type_1 = type(_obj_0) -- 910
				if "table" == _type_1 or "userdata" == _type_1 then -- 910
					checkpointId = _obj_0.checkpointId -- 910
				end -- 910
			end -- 910
			if sessionId ~= nil and checkpointId ~= nil then -- 910
				if not (checkpointId > 0) then -- 911
					return { -- 911
						success = false, -- 911
						message = "invalid checkpointId" -- 911
					} -- 911
				end -- 911
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 912
				if not access.success then -- 913
					return access -- 913
				end -- 913
				local rollbackRes = AgentTools.rollbackCheckpoint(checkpointId, access.session.projectRoot) -- 914
				if not rollbackRes.success then -- 915
					return rollbackRes -- 915
				end -- 915
				return { -- 917
					success = true, -- 917
					checkpointId = rollbackRes.checkpointId -- 918
				} -- 916
			end -- 910
		end -- 910
	end -- 910
	return invalidArguments -- 909
end) -- 909
HttpServer:post("/agent/task/rollback", function(req) -- 920
	do -- 921
		local _type_0 = type(req) -- 921
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 921
		if _tab_0 then -- 921
			local sessionId -- 921
			do -- 921
				local _obj_0 = req.body -- 921
				local _type_1 = type(_obj_0) -- 921
				if "table" == _type_1 or "userdata" == _type_1 then -- 921
					sessionId = _obj_0.sessionId -- 921
				end -- 921
			end -- 921
			local taskId -- 921
			do -- 921
				local _obj_0 = req.body -- 921
				local _type_1 = type(_obj_0) -- 921
				if "table" == _type_1 or "userdata" == _type_1 then -- 921
					taskId = _obj_0.taskId -- 921
				end -- 921
			end -- 921
			if sessionId ~= nil and taskId ~= nil then -- 921
				if not (taskId > 0) then -- 922
					return { -- 922
						success = false, -- 922
						message = "invalid taskId" -- 922
					} -- 922
				end -- 922
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 923
				if not access.success then -- 924
					return access -- 924
				end -- 924
				local rollbackRes = AgentTools.rollbackTaskChangeSet(taskId, access.session.projectRoot) -- 925
				if not rollbackRes.success then -- 926
					return rollbackRes -- 926
				end -- 926
				return { -- 928
					success = true, -- 928
					taskId = rollbackRes.taskId, -- 929
					checkpointId = rollbackRes.checkpointId, -- 930
					checkpointCount = rollbackRes.checkpointCount -- 931
				} -- 927
			end -- 921
		end -- 921
	end -- 921
	return invalidArguments -- 920
end) -- 920
local getSearchPath -- 933
getSearchPath = function(file) -- 933
	do -- 934
		local dir = getProjectDirFromFile(file) -- 934
		if dir then -- 934
			return Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 935
		end -- 934
	end -- 934
	return "" -- 933
end -- 933
local getSearchFolders -- 937
getSearchFolders = function(file) -- 937
	do -- 938
		local dir = getProjectDirFromFile(file) -- 938
		if dir then -- 938
			return { -- 940
				Path(dir, "Script"), -- 940
				dir -- 941
			} -- 939
		end -- 938
	end -- 938
	return { } -- 937
end -- 937
local disabledCheckForLua = { -- 944
	"incompatible number of returns", -- 944
	"unknown", -- 945
	"cannot index", -- 946
	"module not found", -- 947
	"don't know how to resolve", -- 948
	"ContainerItem", -- 949
	"cannot resolve a type", -- 950
	"invalid key", -- 951
	"inconsistent index type", -- 952
	"cannot use operator", -- 953
	"attempting ipairs loop", -- 954
	"expects record or nominal", -- 955
	"variable is not being assigned", -- 956
	"<invalid type>", -- 957
	"<any type>", -- 958
	"using the '#' operator", -- 959
	"can't match a record", -- 960
	"redeclaration of variable", -- 961
	"cannot apply pairs", -- 962
	"not a function", -- 963
	"to%-be%-closed" -- 964
} -- 943
local yueCheck -- 966
yueCheck = function(file, content, lax) -- 966
	local isTIC80, tic80APIs = CheckTIC80Code(content) -- 967
	if isTIC80 then -- 968
		content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 969
	end -- 968
	local searchPath = getSearchPath(file) -- 970
	local checkResult, luaCodes = yue.checkAsync(content, searchPath, lax) -- 971
	local info = { } -- 972
	local globals = { } -- 973
	for _index_0 = 1, #checkResult do -- 974
		local _des_0 = checkResult[_index_0] -- 974
		local t, msg, line, col = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 974
		if "error" == t then -- 975
			info[#info + 1] = { -- 976
				"syntax", -- 976
				file, -- 976
				line, -- 976
				col, -- 976
				msg -- 976
			} -- 976
		elseif "global" == t then -- 977
			globals[#globals + 1] = { -- 978
				msg, -- 978
				line, -- 978
				col -- 978
			} -- 978
		end -- 975
	end -- 974
	if luaCodes then -- 979
		local success, lintResult = LintYueGlobals(luaCodes, globals, false) -- 980
		if success then -- 981
			luaCodes = luaCodes:gsub("%s*local%s*_ENV%s*=%s*Dora%([^%)]-%)[^\n\r]+[\n\r%s]*", "\n") -- 982
			if not (lintResult == "") then -- 983
				lintResult = lintResult .. "\n" -- 983
			end -- 983
			luaCodes = "-- [yue]: " .. tostring(file) .. "\n" .. tostring(lintResult) .. luaCodes -- 984
		else -- 985
			for _index_0 = 1, #lintResult do -- 985
				local _des_0 = lintResult[_index_0] -- 985
				local name, line, col = _des_0[1], _des_0[2], _des_0[3] -- 985
				if isTIC80 and tic80APIs[name] then -- 986
					goto _continue_0 -- 986
				end -- 986
				info[#info + 1] = { -- 987
					"syntax", -- 987
					file, -- 987
					line, -- 987
					col, -- 987
					"invalid global variable" -- 987
				} -- 987
				::_continue_0:: -- 986
			end -- 985
		end -- 981
	end -- 979
	return luaCodes, info -- 988
end -- 966
local luaCheck -- 990
luaCheck = function(file, content) -- 990
	local res, err = load(content, "check") -- 991
	if not res then -- 992
		local line, msg = err:match(".*:(%d+):%s*(.*)") -- 993
		return { -- 994
			success = false, -- 994
			info = { -- 994
				{ -- 994
					"syntax", -- 994
					file, -- 994
					tonumber(line), -- 994
					0, -- 994
					msg -- 994
				} -- 994
			} -- 994
		} -- 994
	end -- 992
	local success, info = teal.checkAsync(content, file, true, "") -- 995
	if info then -- 996
		do -- 997
			local _accum_0 = { } -- 997
			local _len_0 = 1 -- 997
			for _index_0 = 1, #info do -- 997
				local item = info[_index_0] -- 997
				local useCheck = true -- 998
				if item[1] == "global" and "string" == type(item[5]) and item[5]:match("^cannot create global variable '__TS__") then -- 1001
					goto _continue_0 -- 1001
				end -- 1001
				if item[1] ~= "global" and not item[5]:match("unused") then -- 1002
					for _index_1 = 1, #disabledCheckForLua do -- 1003
						local check = disabledCheckForLua[_index_1] -- 1003
						if item[5]:match(check) then -- 1004
							useCheck = false -- 1005
						end -- 1004
					end -- 1003
				end -- 1002
				if not useCheck then -- 1006
					goto _continue_0 -- 1006
				end -- 1006
				do -- 1007
					local _exp_0 = item[1] -- 1007
					if "global" == _exp_0 then -- 1008
						item[1] = "syntax" -- 1009
					elseif "type" == _exp_0 then -- 1010
						item[1] = "warning" -- 1011
					elseif "parsing" == _exp_0 or "syntax" == _exp_0 then -- 1012
						goto _continue_0 -- 1013
					end -- 1007
				end -- 1007
				_accum_0[_len_0] = item -- 1014
				_len_0 = _len_0 + 1 -- 998
				::_continue_0:: -- 998
			end -- 997
			info = _accum_0 -- 997
		end -- 997
		local hasHardError = false -- 1019
		for _index_0 = 1, #info do -- 1020
			local item = info[_index_0] -- 1020
			if item[1] ~= "warning" then -- 1021
				hasHardError = true -- 1022
				break -- 1023
			end -- 1021
		end -- 1020
		if not hasHardError then -- 1024
			info = nil -- 1025
			success = true -- 1026
		end -- 1024
	end -- 996
	return { -- 1027
		success = success, -- 1027
		info = info -- 1027
	} -- 1027
end -- 990
local luaCheckWithLineInfo -- 1029
luaCheckWithLineInfo = function(file, luaCodes) -- 1029
	local res = luaCheck(file, luaCodes) -- 1030
	local info = { } -- 1031
	if not res.success then -- 1032
		local current = 1 -- 1033
		local lastLine = 1 -- 1034
		local lineMap = { } -- 1035
		for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1036
			local num = lineCode:match("--%s*(%d+)%s*$") -- 1037
			if num then -- 1038
				lastLine = tonumber(num) -- 1039
			end -- 1038
			lineMap[current] = lastLine -- 1040
			current = current + 1 -- 1041
		end -- 1036
		local _list_0 = res.info -- 1042
		for _index_0 = 1, #_list_0 do -- 1042
			local item = _list_0[_index_0] -- 1042
			item[3] = lineMap[item[3]] or 0 -- 1043
			item[4] = 0 -- 1044
			info[#info + 1] = item -- 1045
		end -- 1042
		return false, info -- 1046
	end -- 1032
	return true, info -- 1047
end -- 1029
local getCompiledYueLine -- 1049
getCompiledYueLine = function(content, line, row, file, lax) -- 1049
	local luaCodes = yueCheck(file, content, lax) -- 1050
	if not luaCodes then -- 1051
		return nil -- 1051
	end -- 1051
	local current = 1 -- 1052
	local lastLine = 1 -- 1053
	local targetLine = line:gsub("::", "\\"):gsub(":", "="):gsub("\\", ":"):match("[%w_%.:]+$") -- 1054
	local targetRow = nil -- 1055
	local lineMap = { } -- 1056
	for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1057
		local num = lineCode:match("--%s*(%d+)%s*$") -- 1058
		if num then -- 1059
			lastLine = tonumber(num) -- 1059
		end -- 1059
		lineMap[current] = lastLine -- 1060
		if row <= lastLine and not targetRow then -- 1061
			targetRow = current -- 1062
			break -- 1063
		end -- 1061
		current = current + 1 -- 1064
	end -- 1057
	targetRow = current -- 1065
	if targetLine and targetRow then -- 1066
		return luaCodes, targetLine, targetRow, lineMap -- 1067
	else -- 1069
		return nil -- 1069
	end -- 1066
end -- 1049
local godotCheckAsync -- 1071
godotCheckAsync = function(file, content, coalesce) -- 1071
	if coalesce == nil then -- 1071
		coalesce = true -- 1071
	end -- 1071
	if not (type(file) == "string" and Content:isAbsolutePath(file) and type(content) == "string") then -- 1072
		return { -- 1072
			success = false, -- 1072
			info = { -- 1072
				{ -- 1072
					"syntax", -- 1072
					tostring(file), -- 1072
					1, -- 1072
					0, -- 1072
					"Invalid Godot check request" -- 1072
				} -- 1072
			} -- 1072
		} -- 1072
	end -- 1072
	local releaseAgent = AgentHost.acquire() -- 1073
	local _ <close> = setmetatable({ }, { -- 1074
		__close = function() -- 1074
			return releaseAgent() -- 1074
		end -- 1074
	}) -- 1074
	local GodotBuild = require("Agent.Tool.GodotBuild") -- 1075
	local project = GodotBuild.findGodotProject(Content.writablePath, file) or GodotBuild.findGodotProject(Content.assetPath, file) -- 1076
	if not project then -- 1077
		return { -- 1077
			success = false, -- 1077
			info = { -- 1077
				{ -- 1077
					"syntax", -- 1077
					file, -- 1077
					1, -- 1077
					0, -- 1077
					"Godot file does not belong to a project with project.godot" -- 1077
				} -- 1077
			} -- 1077
		} -- 1077
	end -- 1077
	local GodotCheck = require("Agent.Tool.GodotCheck") -- 1078
	local result -- 1079
	local onFulfilled -- 1080
	onFulfilled = function(_, value) -- 1080
		result = value -- 1080
	end -- 1080
	local onRejected -- 1081
	onRejected = function(_, err) -- 1081
		result = { -- 1081
			success = false, -- 1081
			info = { -- 1081
				{ -- 1081
					"tool", -- 1081
					file, -- 1081
					1, -- 1081
					0, -- 1081
					tostring(err) -- 1081
				} -- 1081
			} -- 1081
		} -- 1081
	end -- 1081
	local promise = GodotCheck.checkGodotFile(project, file, content, coalesce) -- 1082
	promise["then"](promise, onFulfilled, onRejected) -- 1083
	wait(function() -- 1084
		return result ~= nil -- 1084
	end) -- 1084
	return result -- 1085
end -- 1071
HttpServer:postSchedule("/check", function(req) -- 1087
	do -- 1088
		local _type_0 = type(req) -- 1088
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1088
		if _tab_0 then -- 1088
			local file -- 1088
			do -- 1088
				local _obj_0 = req.body -- 1088
				local _type_1 = type(_obj_0) -- 1088
				if "table" == _type_1 or "userdata" == _type_1 then -- 1088
					file = _obj_0.file -- 1088
				end -- 1088
			end -- 1088
			local content -- 1088
			do -- 1088
				local _obj_0 = req.body -- 1088
				local _type_1 = type(_obj_0) -- 1088
				if "table" == _type_1 or "userdata" == _type_1 then -- 1088
					content = _obj_0.content -- 1088
				end -- 1088
			end -- 1088
			if file ~= nil and content ~= nil then -- 1088
				local ext = Path:getExt(file) -- 1089
				if "gd" == ext or "tscn" == ext or "tres" == ext or "gdshader" == ext or "gdshaderinc" == ext then -- 1090
					return godotCheckAsync(file, content) -- 1091
				elseif "tl" == ext then -- 1092
					local searchPath = getSearchPath(file) -- 1093
					do -- 1094
						local isTIC80 = CheckTIC80Code(content) -- 1094
						if isTIC80 then -- 1094
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1095
						end -- 1094
					end -- 1094
					local success, info = teal.checkAsync(content, file, false, searchPath) -- 1096
					return { -- 1097
						success = success, -- 1097
						info = info -- 1097
					} -- 1097
				elseif "lua" == ext then -- 1098
					do -- 1099
						local isTIC80 = CheckTIC80Code(content) -- 1099
						if isTIC80 then -- 1099
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1100
						end -- 1099
					end -- 1099
					return luaCheck(file, content) -- 1101
				elseif "yue" == ext then -- 1102
					local luaCodes, info = yueCheck(file, content, false) -- 1103
					local success = luaCodes ~= nil -- 1104
					if luaCodes then -- 1105
						local luaSuccess, luaInfo = luaCheckWithLineInfo(file, luaCodes) -- 1106
						do -- 1107
							local _tab_1 = { } -- 1107
							local _idx_0 = #_tab_1 + 1 -- 1107
							for _index_0 = 1, #info do -- 1107
								local _value_0 = info[_index_0] -- 1107
								_tab_1[_idx_0] = _value_0 -- 1107
								_idx_0 = _idx_0 + 1 -- 1107
							end -- 1107
							local _idx_1 = #_tab_1 + 1 -- 1107
							for _index_0 = 1, #luaInfo do -- 1107
								local _value_0 = luaInfo[_index_0] -- 1107
								_tab_1[_idx_1] = _value_0 -- 1107
								_idx_1 = _idx_1 + 1 -- 1107
							end -- 1107
							info = _tab_1 -- 1107
						end -- 1107
						success = success and luaSuccess -- 1108
					end -- 1105
					if #info > 0 then -- 1109
						return { -- 1110
							success = success, -- 1110
							info = info -- 1110
						} -- 1110
					else -- 1112
						return { -- 1112
							success = success -- 1112
						} -- 1112
					end -- 1109
				elseif "xml" == ext then -- 1113
					local success, result = xml.check(content) -- 1114
					if success then -- 1115
						local info -- 1116
						success, info = luaCheckWithLineInfo(file, result) -- 1116
						if #info > 0 then -- 1117
							return { -- 1118
								success = success, -- 1118
								info = info -- 1118
							} -- 1118
						else -- 1120
							return { -- 1120
								success = success -- 1120
							} -- 1120
						end -- 1117
					else -- 1122
						local info -- 1122
						do -- 1122
							local _accum_0 = { } -- 1122
							local _len_0 = 1 -- 1122
							for _index_0 = 1, #result do -- 1122
								local _des_0 = result[_index_0] -- 1122
								local row, err = _des_0[1], _des_0[2] -- 1122
								_accum_0[_len_0] = { -- 1123
									"syntax", -- 1123
									file, -- 1123
									row, -- 1123
									0, -- 1123
									err -- 1123
								} -- 1123
								_len_0 = _len_0 + 1 -- 1123
							end -- 1122
							info = _accum_0 -- 1122
						end -- 1122
						return { -- 1124
							success = false, -- 1124
							info = info -- 1124
						} -- 1124
					end -- 1115
				end -- 1090
			end -- 1088
		end -- 1088
	end -- 1088
	return { -- 1087
		success = true -- 1087
	} -- 1087
end) -- 1087
HttpServer:post("/body/parse", function(req) -- 1126
	do -- 1127
		local _type_0 = type(req) -- 1127
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1127
		if _tab_0 then -- 1127
			local file -- 1127
			do -- 1127
				local _obj_0 = req.body -- 1127
				local _type_1 = type(_obj_0) -- 1127
				if "table" == _type_1 or "userdata" == _type_1 then -- 1127
					file = _obj_0.file -- 1127
				end -- 1127
			end -- 1127
			local content -- 1127
			do -- 1127
				local _obj_0 = req.body -- 1127
				local _type_1 = type(_obj_0) -- 1127
				if "table" == _type_1 or "userdata" == _type_1 then -- 1127
					content = _obj_0.content -- 1127
				end -- 1127
			end -- 1127
			if file ~= nil and content ~= nil then -- 1127
				if not (file:sub(-6) == ".b.lua") then -- 1128
					return { -- 1129
						success = false, -- 1129
						phase = "request", -- 1129
						message = "only .b.lua files can be converted" -- 1129
					} -- 1129
				end -- 1128
				local loader, err = load("_ENV = {}\n" .. content) -- 1130
				if not loader then -- 1131
					return { -- 1132
						success = false, -- 1132
						phase = "parse", -- 1132
						message = tostring(err) -- 1132
					} -- 1132
				end -- 1131
				local ok, data = pcall(loader) -- 1133
				if not ok then -- 1134
					return { -- 1135
						success = false, -- 1135
						phase = "execute", -- 1135
						message = tostring(data) -- 1135
					} -- 1135
				end -- 1134
				if not ("table" == type(data) and data[1] == "Array") then -- 1136
					return { -- 1137
						success = false, -- 1137
						phase = "validate", -- 1137
						message = "body lua root must be {\"Array\", ...}" -- 1137
					} -- 1137
				end -- 1136
				local text, jsonErr = json.encode(data, false, true) -- 1138
				if not text then -- 1139
					return { -- 1140
						success = false, -- 1140
						phase = "encode", -- 1140
						message = tostring(jsonErr) -- 1140
					} -- 1140
				end -- 1139
				return { -- 1141
					success = true, -- 1141
					json = text -- 1141
				} -- 1141
			end -- 1127
		end -- 1127
	end -- 1127
	return { -- 1126
		success = false, -- 1126
		phase = "request", -- 1126
		message = "invalid request" -- 1126
	} -- 1126
end) -- 1126
local updateInferedDesc -- 1143
updateInferedDesc = function(infered) -- 1143
	if not infered.key or infered.key == "" or infered.desc:match("^polymorphic function %(with types ") then -- 1144
		return -- 1144
	end -- 1144
	local key, row = infered.key, infered.row -- 1145
	local codes = Content:loadAsync(key) -- 1146
	if codes then -- 1146
		local comments = { } -- 1147
		local line = 0 -- 1148
		local skipping = false -- 1149
		for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1150
			line = line + 1 -- 1151
			if line >= row then -- 1152
				break -- 1152
			end -- 1152
			if lineCode:match("^%s*%-%- @") then -- 1153
				skipping = true -- 1154
				goto _continue_0 -- 1155
			end -- 1153
			local result = lineCode:match("^%s*%-%- (.+)") -- 1156
			if result then -- 1156
				if not skipping then -- 1157
					comments[#comments + 1] = result -- 1157
				end -- 1157
			elseif #comments > 0 then -- 1158
				comments = { } -- 1159
				skipping = false -- 1160
			end -- 1156
			::_continue_0:: -- 1151
		end -- 1150
		infered.doc = table.concat(comments, "\n") -- 1161
	end -- 1146
end -- 1143
HttpServer:postSchedule("/infer", function(req) -- 1163
	do -- 1164
		local _type_0 = type(req) -- 1164
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1164
		if _tab_0 then -- 1164
			local lang -- 1164
			do -- 1164
				local _obj_0 = req.body -- 1164
				local _type_1 = type(_obj_0) -- 1164
				if "table" == _type_1 or "userdata" == _type_1 then -- 1164
					lang = _obj_0.lang -- 1164
				end -- 1164
			end -- 1164
			local file -- 1164
			do -- 1164
				local _obj_0 = req.body -- 1164
				local _type_1 = type(_obj_0) -- 1164
				if "table" == _type_1 or "userdata" == _type_1 then -- 1164
					file = _obj_0.file -- 1164
				end -- 1164
			end -- 1164
			local content -- 1164
			do -- 1164
				local _obj_0 = req.body -- 1164
				local _type_1 = type(_obj_0) -- 1164
				if "table" == _type_1 or "userdata" == _type_1 then -- 1164
					content = _obj_0.content -- 1164
				end -- 1164
			end -- 1164
			local line -- 1164
			do -- 1164
				local _obj_0 = req.body -- 1164
				local _type_1 = type(_obj_0) -- 1164
				if "table" == _type_1 or "userdata" == _type_1 then -- 1164
					line = _obj_0.line -- 1164
				end -- 1164
			end -- 1164
			local row -- 1164
			do -- 1164
				local _obj_0 = req.body -- 1164
				local _type_1 = type(_obj_0) -- 1164
				if "table" == _type_1 or "userdata" == _type_1 then -- 1164
					row = _obj_0.row -- 1164
				end -- 1164
			end -- 1164
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1164
				local searchPath = getSearchPath(file) -- 1165
				if "tl" == lang or "lua" == lang then -- 1166
					if CheckTIC80Code(content) then -- 1167
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1168
					end -- 1167
					local infered = teal.inferAsync(content, line, row, searchPath) -- 1169
					if (infered ~= nil) then -- 1170
						updateInferedDesc(infered) -- 1171
						return { -- 1172
							success = true, -- 1172
							infered = infered -- 1172
						} -- 1172
					end -- 1170
				elseif "yue" == lang then -- 1173
					local luaCodes, targetLine, targetRow, lineMap = getCompiledYueLine(content, line, row, file, true) -- 1174
					if not luaCodes then -- 1175
						return { -- 1175
							success = false -- 1175
						} -- 1175
					end -- 1175
					local infered = teal.inferAsync(luaCodes, targetLine, targetRow, searchPath) -- 1176
					if (infered ~= nil) then -- 1177
						local col -- 1178
						file, row, col = infered.file, infered.row, infered.col -- 1178
						if file == "" and row > 0 and col > 0 then -- 1179
							infered.row = lineMap[row] or 0 -- 1180
							infered.col = 0 -- 1181
						end -- 1179
						updateInferedDesc(infered) -- 1182
						return { -- 1183
							success = true, -- 1183
							infered = infered -- 1183
						} -- 1183
					end -- 1177
				end -- 1166
			end -- 1164
		end -- 1164
	end -- 1164
	return { -- 1163
		success = false -- 1163
	} -- 1163
end) -- 1163
local _anon_func_3 = function(doc) -- 1244
	local _accum_0 = { } -- 1244
	local _len_0 = 1 -- 1244
	local _list_0 = doc.params -- 1244
	for _index_0 = 1, #_list_0 do -- 1244
		local param = _list_0[_index_0] -- 1244
		_accum_0[_len_0] = param.name -- 1244
		_len_0 = _len_0 + 1 -- 1244
	end -- 1244
	return _accum_0 -- 1244
end -- 1244
local getParamDocs -- 1185
getParamDocs = function(signatures) -- 1185
	if not (signatures and #signatures > 0) then -- 1186
		return nil -- 1186
	end -- 1186
	local docs = { } -- 1187
	do -- 1188
		local codes = Content:loadAsync(signatures[1].file) -- 1188
		if codes then -- 1188
			local comments = { } -- 1189
			local params = { } -- 1190
			local line = 0 -- 1191
			local returnType = nil -- 1192
			for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1193
				line = line + 1 -- 1194
				local needBreak = true -- 1195
				for i, _des_0 in ipairs(signatures) do -- 1196
					local row = _des_0.row -- 1196
					if line >= row and not (docs[i] ~= nil) then -- 1197
						if #comments > 0 or #params > 0 or returnType then -- 1198
							docs[i] = { -- 1200
								doc = table.concat(comments, "  \n"), -- 1200
								returnType = returnType -- 1201
							} -- 1199
							if #params > 0 then -- 1203
								docs[i].params = params -- 1203
							end -- 1203
						else -- 1205
							docs[i] = false -- 1205
						end -- 1198
					end -- 1197
					if not docs[i] then -- 1206
						needBreak = false -- 1206
					end -- 1206
				end -- 1196
				if needBreak then -- 1207
					break -- 1207
				end -- 1207
				local result = lineCode:match("%s*%-%- (.+)") -- 1208
				if result then -- 1208
					local name, typ, desc = result:match("^@param%s*([%w_]+)%s*%(([^%)]-)%)%s*(.+)") -- 1209
					if not name then -- 1210
						name, typ, desc = result:match("^@param%s*(%.%.%.)%s*%(([^%)]-)%)%s*(.+)") -- 1211
					end -- 1210
					if name then -- 1212
						local pname = name -- 1213
						if desc:match("%[optional%]") or desc:match("%[可选%]") then -- 1214
							pname = pname .. "?" -- 1214
						end -- 1214
						params[#params + 1] = { -- 1216
							name = tostring(pname) .. ": " .. tostring(typ), -- 1216
							desc = "**" .. tostring(name) .. "**: " .. tostring(desc) -- 1217
						} -- 1215
					else -- 1220
						typ = result:match("^@return%s*%(([^%)]-)%)") -- 1220
						if typ then -- 1220
							if returnType then -- 1221
								returnType = returnType .. ", " .. typ -- 1222
							else -- 1224
								returnType = typ -- 1224
							end -- 1221
							result = result:gsub("@return", "**return:**") -- 1225
						end -- 1220
						comments[#comments + 1] = result -- 1226
					end -- 1212
				elseif #comments > 0 then -- 1227
					comments = { } -- 1228
					params = { } -- 1229
					returnType = nil -- 1230
				end -- 1208
			end -- 1193
		end -- 1188
	end -- 1188
	local results = { } -- 1231
	for i, signature in ipairs(signatures) do -- 1232
		local item = { -- 1234
			desc = signature.desc, -- 1234
			doc = "", -- 1235
			file = signature.file, -- 1236
			row = signature.row, -- 1237
			col = signature.col -- 1238
		} -- 1233
		do -- 1240
			local doc = docs[i] -- 1240
			if doc then -- 1240
				item.doc = doc.doc -- 1241
				if doc.params then -- 1242
					item.params = doc.params -- 1243
					item.desc = "function(" .. tostring(table.concat(_anon_func_3(doc), ', ')) .. ")" -- 1244
				elseif doc.returnType then -- 1245
					item.desc = "function()" -- 1246
				end -- 1242
				if doc.returnType then -- 1247
					item.desc = item.desc .. ": " .. tostring(doc.returnType) -- 1247
				end -- 1247
			end -- 1240
		end -- 1240
		results[#results + 1] = item -- 1248
	end -- 1232
	return results -- 1249
end -- 1185
HttpServer:postSchedule("/signature", function(req) -- 1251
	do -- 1252
		local _type_0 = type(req) -- 1252
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1252
		if _tab_0 then -- 1252
			local lang -- 1252
			do -- 1252
				local _obj_0 = req.body -- 1252
				local _type_1 = type(_obj_0) -- 1252
				if "table" == _type_1 or "userdata" == _type_1 then -- 1252
					lang = _obj_0.lang -- 1252
				end -- 1252
			end -- 1252
			local file -- 1252
			do -- 1252
				local _obj_0 = req.body -- 1252
				local _type_1 = type(_obj_0) -- 1252
				if "table" == _type_1 or "userdata" == _type_1 then -- 1252
					file = _obj_0.file -- 1252
				end -- 1252
			end -- 1252
			local content -- 1252
			do -- 1252
				local _obj_0 = req.body -- 1252
				local _type_1 = type(_obj_0) -- 1252
				if "table" == _type_1 or "userdata" == _type_1 then -- 1252
					content = _obj_0.content -- 1252
				end -- 1252
			end -- 1252
			local line -- 1252
			do -- 1252
				local _obj_0 = req.body -- 1252
				local _type_1 = type(_obj_0) -- 1252
				if "table" == _type_1 or "userdata" == _type_1 then -- 1252
					line = _obj_0.line -- 1252
				end -- 1252
			end -- 1252
			local row -- 1252
			do -- 1252
				local _obj_0 = req.body -- 1252
				local _type_1 = type(_obj_0) -- 1252
				if "table" == _type_1 or "userdata" == _type_1 then -- 1252
					row = _obj_0.row -- 1252
				end -- 1252
			end -- 1252
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1252
				local searchPath = getSearchPath(file) -- 1253
				if "tl" == lang or "lua" == lang then -- 1254
					if CheckTIC80Code(content) then -- 1255
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1256
					end -- 1255
					local signatures = teal.getSignatureAsync(content, line, row, searchPath) -- 1257
					if signatures then -- 1257
						signatures = getParamDocs(signatures) -- 1258
						if signatures then -- 1258
							return { -- 1259
								success = true, -- 1259
								signatures = signatures -- 1259
							} -- 1259
						end -- 1258
					end -- 1257
				elseif "yue" == lang then -- 1260
					local luaCodes, targetLine, targetRow, _lineMap = getCompiledYueLine(content, line, row, file, true) -- 1261
					if not luaCodes then -- 1262
						return { -- 1262
							success = false -- 1262
						} -- 1262
					end -- 1262
					do -- 1263
						local chainOp, chainCall = line:match("[^%w_]([%.\\])([^%.\\]+)$") -- 1263
						if chainOp then -- 1263
							local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1264
							if withVar then -- 1264
								targetLine = withVar .. (chainOp == '\\' and ':' or '.') .. chainCall -- 1265
							end -- 1264
						end -- 1263
					end -- 1263
					local signatures = teal.getSignatureAsync(luaCodes, targetLine, targetRow, searchPath) -- 1266
					if signatures then -- 1266
						signatures = getParamDocs(signatures) -- 1267
						if signatures then -- 1267
							return { -- 1268
								success = true, -- 1268
								signatures = signatures -- 1268
							} -- 1268
						end -- 1267
					else -- 1269
						signatures = teal.getSignatureAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1269
						if signatures then -- 1269
							signatures = getParamDocs(signatures) -- 1270
							if signatures then -- 1270
								return { -- 1271
									success = true, -- 1271
									signatures = signatures -- 1271
								} -- 1271
							end -- 1270
						end -- 1269
					end -- 1266
				end -- 1254
			end -- 1252
		end -- 1252
	end -- 1252
	return { -- 1251
		success = false -- 1251
	} -- 1251
end) -- 1251
local luaKeywords = { -- 1274
	'and', -- 1274
	'break', -- 1275
	'do', -- 1276
	'else', -- 1277
	'elseif', -- 1278
	'end', -- 1279
	'false', -- 1280
	'for', -- 1281
	'function', -- 1282
	'goto', -- 1283
	'if', -- 1284
	'in', -- 1285
	'local', -- 1286
	'nil', -- 1287
	'not', -- 1288
	'or', -- 1289
	'repeat', -- 1290
	'return', -- 1291
	'then', -- 1292
	'true', -- 1293
	'until', -- 1294
	'while' -- 1295
} -- 1273
local tealKeywords = { -- 1299
	'record', -- 1299
	'as', -- 1300
	'is', -- 1301
	'type', -- 1302
	'embed', -- 1303
	'enum', -- 1304
	'global', -- 1305
	'any', -- 1306
	'boolean', -- 1307
	'integer', -- 1308
	'number', -- 1309
	'string', -- 1310
	'thread' -- 1311
} -- 1298
local yueKeywords = { -- 1315
	"and", -- 1315
	"break", -- 1316
	"do", -- 1317
	"else", -- 1318
	"elseif", -- 1319
	"false", -- 1320
	"for", -- 1321
	"goto", -- 1322
	"if", -- 1323
	"in", -- 1324
	"local", -- 1325
	"nil", -- 1326
	"not", -- 1327
	"or", -- 1328
	"repeat", -- 1329
	"return", -- 1330
	"then", -- 1331
	"true", -- 1332
	"until", -- 1333
	"while", -- 1334
	"as", -- 1335
	"class", -- 1336
	"continue", -- 1337
	"export", -- 1338
	"extends", -- 1339
	"from", -- 1340
	"global", -- 1341
	"import", -- 1342
	"macro", -- 1343
	"switch", -- 1344
	"try", -- 1345
	"unless", -- 1346
	"using", -- 1347
	"when", -- 1348
	"with" -- 1349
} -- 1314
local _anon_func_4 = function(f) -- 1385
	local _val_0 = Path:getExt(f) -- 1385
	return "ttf" == _val_0 or "otf" == _val_0 -- 1385
end -- 1385
local _anon_func_5 = function(suggestions) -- 1411
	local _tbl_0 = { } -- 1411
	for _index_0 = 1, #suggestions do -- 1411
		local item = suggestions[_index_0] -- 1411
		_tbl_0[item[1] .. item[2]] = item -- 1411
	end -- 1411
	return _tbl_0 -- 1411
end -- 1411
HttpServer:postSchedule("/complete", function(req) -- 1352
	do -- 1353
		local _type_0 = type(req) -- 1353
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1353
		if _tab_0 then -- 1353
			local lang -- 1353
			do -- 1353
				local _obj_0 = req.body -- 1353
				local _type_1 = type(_obj_0) -- 1353
				if "table" == _type_1 or "userdata" == _type_1 then -- 1353
					lang = _obj_0.lang -- 1353
				end -- 1353
			end -- 1353
			local file -- 1353
			do -- 1353
				local _obj_0 = req.body -- 1353
				local _type_1 = type(_obj_0) -- 1353
				if "table" == _type_1 or "userdata" == _type_1 then -- 1353
					file = _obj_0.file -- 1353
				end -- 1353
			end -- 1353
			local content -- 1353
			do -- 1353
				local _obj_0 = req.body -- 1353
				local _type_1 = type(_obj_0) -- 1353
				if "table" == _type_1 or "userdata" == _type_1 then -- 1353
					content = _obj_0.content -- 1353
				end -- 1353
			end -- 1353
			local line -- 1353
			do -- 1353
				local _obj_0 = req.body -- 1353
				local _type_1 = type(_obj_0) -- 1353
				if "table" == _type_1 or "userdata" == _type_1 then -- 1353
					line = _obj_0.line -- 1353
				end -- 1353
			end -- 1353
			local row -- 1353
			do -- 1353
				local _obj_0 = req.body -- 1353
				local _type_1 = type(_obj_0) -- 1353
				if "table" == _type_1 or "userdata" == _type_1 then -- 1353
					row = _obj_0.row -- 1353
				end -- 1353
			end -- 1353
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1353
				local searchPath = getSearchPath(file) -- 1354
				repeat -- 1355
					local item = line:match("require%s*%(%s*['\"]([%w%d-_%./ ]*)$") -- 1356
					if lang == "yue" then -- 1357
						if not item then -- 1358
							item = line:match("require%s*['\"]([%w%d-_%./ ]*)$") -- 1358
						end -- 1358
						if not item then -- 1359
							item = line:match("import%s*['\"]([%w%d-_%.]*)$") -- 1359
						end -- 1359
					end -- 1357
					local searchType = nil -- 1360
					if not item then -- 1361
						item = line:match("Sprite%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1362
						if lang == "yue" then -- 1363
							item = line:match("Sprite%s*['\"]([%w%d-_/ ]*)$") -- 1364
						end -- 1363
						if (item ~= nil) then -- 1365
							searchType = "Image" -- 1365
						end -- 1365
					end -- 1361
					if not item then -- 1366
						item = line:match("Label%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1367
						if lang == "yue" then -- 1368
							item = line:match("Label%s*['\"]([%w%d-_/ ]*)$") -- 1369
						end -- 1368
						if (item ~= nil) then -- 1370
							searchType = "Font" -- 1370
						end -- 1370
					end -- 1366
					if not item then -- 1371
						break -- 1371
					end -- 1371
					local searchPaths = Content.searchPaths -- 1372
					local _list_0 = getSearchFolders(file) -- 1373
					for _index_0 = 1, #_list_0 do -- 1373
						local folder = _list_0[_index_0] -- 1373
						searchPaths[#searchPaths + 1] = folder -- 1374
					end -- 1373
					if searchType then -- 1375
						searchPaths[#searchPaths + 1] = Content.assetPath -- 1375
					end -- 1375
					local tokens -- 1376
					do -- 1376
						local _accum_0 = { } -- 1376
						local _len_0 = 1 -- 1376
						for mod in item:gmatch("([%w%d-_ ]+)[%./]") do -- 1376
							_accum_0[_len_0] = mod -- 1376
							_len_0 = _len_0 + 1 -- 1376
						end -- 1376
						tokens = _accum_0 -- 1376
					end -- 1376
					local suggestions = { } -- 1377
					for _index_0 = 1, #searchPaths do -- 1378
						local path = searchPaths[_index_0] -- 1378
						local sPath = Path(path, table.unpack(tokens)) -- 1379
						if not Content:exist(sPath) then -- 1380
							goto _continue_0 -- 1380
						end -- 1380
						if searchType == "Font" then -- 1381
							local fontPath = Path(sPath, "Font") -- 1382
							if Content:exist(fontPath) then -- 1383
								local _list_1 = Content:getFiles(fontPath) -- 1384
								for _index_1 = 1, #_list_1 do -- 1384
									local f = _list_1[_index_1] -- 1384
									if _anon_func_4(f) then -- 1385
										if "." == f:sub(1, 1) then -- 1386
											goto _continue_1 -- 1386
										end -- 1386
										suggestions[#suggestions + 1] = { -- 1387
											Path:getName(f), -- 1387
											"font", -- 1387
											"field" -- 1387
										} -- 1387
									end -- 1385
									::_continue_1:: -- 1385
								end -- 1384
							end -- 1383
						end -- 1381
						local _list_1 = Content:getFiles(sPath) -- 1388
						for _index_1 = 1, #_list_1 do -- 1388
							local f = _list_1[_index_1] -- 1388
							if "Image" == searchType then -- 1389
								do -- 1390
									local _exp_0 = Path:getExt(f) -- 1390
									if "clip" == _exp_0 or "jpg" == _exp_0 or "png" == _exp_0 or "dds" == _exp_0 or "pvr" == _exp_0 or "ktx" == _exp_0 then -- 1390
										if "." == f:sub(1, 1) then -- 1391
											goto _continue_2 -- 1391
										end -- 1391
										suggestions[#suggestions + 1] = { -- 1392
											f, -- 1392
											"image", -- 1392
											"field" -- 1392
										} -- 1392
									end -- 1390
								end -- 1390
								goto _continue_2 -- 1393
							elseif "Font" == searchType then -- 1394
								do -- 1395
									local _exp_0 = Path:getExt(f) -- 1395
									if "ttf" == _exp_0 or "otf" == _exp_0 then -- 1395
										if "." == f:sub(1, 1) then -- 1396
											goto _continue_2 -- 1396
										end -- 1396
										suggestions[#suggestions + 1] = { -- 1397
											f, -- 1397
											"font", -- 1397
											"field" -- 1397
										} -- 1397
									end -- 1395
								end -- 1395
								goto _continue_2 -- 1398
							end -- 1389
							local _exp_0 = Path:getExt(f) -- 1399
							if "lua" == _exp_0 or "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 1399
								local name = Path:getName(f) -- 1400
								if "d" == Path:getExt(name) then -- 1401
									goto _continue_2 -- 1401
								end -- 1401
								if "." == name:sub(1, 1) then -- 1402
									goto _continue_2 -- 1402
								end -- 1402
								suggestions[#suggestions + 1] = { -- 1403
									name, -- 1403
									"module", -- 1403
									"field" -- 1403
								} -- 1403
							end -- 1399
							::_continue_2:: -- 1389
						end -- 1388
						local _list_2 = Content:getDirs(sPath) -- 1404
						for _index_1 = 1, #_list_2 do -- 1404
							local dir = _list_2[_index_1] -- 1404
							if "." == dir:sub(1, 1) then -- 1405
								goto _continue_3 -- 1405
							end -- 1405
							suggestions[#suggestions + 1] = { -- 1406
								dir, -- 1406
								"folder", -- 1406
								"variable" -- 1406
							} -- 1406
							::_continue_3:: -- 1405
						end -- 1404
						::_continue_0:: -- 1379
					end -- 1378
					if item == "" and not searchType then -- 1407
						local _list_1 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1408
						for _index_0 = 1, #_list_1 do -- 1408
							local _des_0 = _list_1[_index_0] -- 1408
							local name = _des_0[1] -- 1408
							suggestions[#suggestions + 1] = { -- 1409
								name, -- 1409
								"dora module", -- 1409
								"function" -- 1409
							} -- 1409
						end -- 1408
					end -- 1407
					if #suggestions > 0 then -- 1410
						do -- 1411
							local _accum_0 = { } -- 1411
							local _len_0 = 1 -- 1411
							for _, v in pairs(_anon_func_5(suggestions)) do -- 1411
								_accum_0[_len_0] = v -- 1411
								_len_0 = _len_0 + 1 -- 1411
							end -- 1411
							suggestions = _accum_0 -- 1411
						end -- 1411
						return { -- 1412
							success = true, -- 1412
							suggestions = suggestions -- 1412
						} -- 1412
					else -- 1414
						return { -- 1414
							success = false -- 1414
						} -- 1414
					end -- 1410
				until true -- 1355
				if "tl" == lang or "lua" == lang then -- 1416
					do -- 1417
						local isTIC80 = CheckTIC80Code(content) -- 1417
						if isTIC80 then -- 1417
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1418
						end -- 1417
					end -- 1417
					local suggestions = teal.completeAsync(content, line, row, searchPath) -- 1419
					if not line:match("[%.:]$") then -- 1420
						local checkSet -- 1421
						do -- 1421
							local _tbl_0 = { } -- 1421
							for _index_0 = 1, #suggestions do -- 1421
								local _des_0 = suggestions[_index_0] -- 1421
								local name = _des_0[1] -- 1421
								_tbl_0[name] = true -- 1421
							end -- 1421
							checkSet = _tbl_0 -- 1421
						end -- 1421
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1422
						for _index_0 = 1, #_list_0 do -- 1422
							local item = _list_0[_index_0] -- 1422
							if not checkSet[item[1]] then -- 1423
								suggestions[#suggestions + 1] = item -- 1423
							end -- 1423
						end -- 1422
						for _index_0 = 1, #luaKeywords do -- 1424
							local word = luaKeywords[_index_0] -- 1424
							suggestions[#suggestions + 1] = { -- 1425
								word, -- 1425
								"keyword", -- 1425
								"keyword" -- 1425
							} -- 1425
						end -- 1424
						if lang == "tl" then -- 1426
							for _index_0 = 1, #tealKeywords do -- 1427
								local word = tealKeywords[_index_0] -- 1427
								suggestions[#suggestions + 1] = { -- 1428
									word, -- 1428
									"keyword", -- 1428
									"keyword" -- 1428
								} -- 1428
							end -- 1427
						end -- 1426
					end -- 1420
					if #suggestions > 0 then -- 1429
						return { -- 1430
							success = true, -- 1430
							suggestions = suggestions -- 1430
						} -- 1430
					end -- 1429
				elseif "yue" == lang then -- 1431
					local suggestions = { } -- 1432
					local gotGlobals = false -- 1433
					do -- 1434
						local luaCodes, targetLine, targetRow = getCompiledYueLine(content, line, row, file, true) -- 1434
						if luaCodes then -- 1434
							gotGlobals = true -- 1435
							do -- 1436
								local chainOp = line:match("[^%w_]([%.\\])$") -- 1436
								if chainOp then -- 1436
									local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1437
									if not withVar then -- 1438
										return { -- 1438
											success = false -- 1438
										} -- 1438
									end -- 1438
									targetLine = tostring(withVar) .. tostring(chainOp == '\\' and ':' or '.') -- 1439
								elseif line:match("^([%.\\])$") then -- 1440
									return { -- 1441
										success = false -- 1441
									} -- 1441
								end -- 1436
							end -- 1436
							local _list_0 = teal.completeAsync(luaCodes, targetLine, targetRow, searchPath) -- 1442
							for _index_0 = 1, #_list_0 do -- 1442
								local item = _list_0[_index_0] -- 1442
								suggestions[#suggestions + 1] = item -- 1442
							end -- 1442
							if #suggestions == 0 then -- 1443
								local _list_1 = teal.completeAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1444
								for _index_0 = 1, #_list_1 do -- 1444
									local item = _list_1[_index_0] -- 1444
									suggestions[#suggestions + 1] = item -- 1444
								end -- 1444
							end -- 1443
						end -- 1434
					end -- 1434
					if not line:match("[%.:\\][%w_]+[%.\\]?$") and not line:match("[%.\\]$") then -- 1445
						local checkSet -- 1446
						do -- 1446
							local _tbl_0 = { } -- 1446
							for _index_0 = 1, #suggestions do -- 1446
								local _des_0 = suggestions[_index_0] -- 1446
								local name = _des_0[1] -- 1446
								_tbl_0[name] = true -- 1446
							end -- 1446
							checkSet = _tbl_0 -- 1446
						end -- 1446
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1447
						for _index_0 = 1, #_list_0 do -- 1447
							local item = _list_0[_index_0] -- 1447
							if not checkSet[item[1]] then -- 1448
								suggestions[#suggestions + 1] = item -- 1448
							end -- 1448
						end -- 1447
						if not gotGlobals then -- 1449
							local _list_1 = teal.completeAsync("", "x", 1, searchPath) -- 1450
							for _index_0 = 1, #_list_1 do -- 1450
								local item = _list_1[_index_0] -- 1450
								if not checkSet[item[1]] then -- 1451
									suggestions[#suggestions + 1] = item -- 1451
								end -- 1451
							end -- 1450
						end -- 1449
						for _index_0 = 1, #yueKeywords do -- 1452
							local word = yueKeywords[_index_0] -- 1452
							if not checkSet[word] then -- 1453
								suggestions[#suggestions + 1] = { -- 1454
									word, -- 1454
									"keyword", -- 1454
									"keyword" -- 1454
								} -- 1454
							end -- 1453
						end -- 1452
					end -- 1445
					if #suggestions > 0 then -- 1455
						return { -- 1456
							success = true, -- 1456
							suggestions = suggestions -- 1456
						} -- 1456
					end -- 1455
				elseif "xml" == lang then -- 1457
					local items = xml.complete(content) -- 1458
					if #items > 0 then -- 1459
						local suggestions -- 1460
						do -- 1460
							local _accum_0 = { } -- 1460
							local _len_0 = 1 -- 1460
							for _index_0 = 1, #items do -- 1460
								local _des_0 = items[_index_0] -- 1460
								local label, insertText = _des_0[1], _des_0[2] -- 1460
								_accum_0[_len_0] = { -- 1461
									label, -- 1461
									insertText, -- 1461
									"field" -- 1461
								} -- 1461
								_len_0 = _len_0 + 1 -- 1461
							end -- 1460
							suggestions = _accum_0 -- 1460
						end -- 1460
						return { -- 1462
							success = true, -- 1462
							suggestions = suggestions -- 1462
						} -- 1462
					end -- 1459
				end -- 1416
			end -- 1353
		end -- 1353
	end -- 1353
	return { -- 1352
		success = false -- 1352
	} -- 1352
end) -- 1352
local getUploadFilename -- 1464
getUploadFilename = function(req, multipartFilename) -- 1464
	local filename = req.params.name -- 1465
	if not (type(filename) == "string" and filename ~= "") then -- 1466
		filename = multipartFilename -- 1466
	end -- 1466
	if not (type(filename) == "string" and filename ~= "") then -- 1467
		return -- 1467
	end -- 1467
	if filename:sub(1, 1) == "/" or filename:sub(-1) == "/" or filename:find("//", 1, true) or filename:find("\\", 1, true) or filename:find(":", 1, true) or filename:find("\0", 1, true) then -- 1470
		return -- 1470
	end -- 1470
	local parts -- 1471
	do -- 1471
		local _accum_0 = { } -- 1471
		local _len_0 = 1 -- 1471
		for part in filename:gmatch("[^/]+") do -- 1471
			_accum_0[_len_0] = part -- 1471
			_len_0 = _len_0 + 1 -- 1471
		end -- 1471
		parts = _accum_0 -- 1471
	end -- 1471
	if #parts == 0 then -- 1472
		return -- 1472
	end -- 1472
	for _index_0 = 1, #parts do -- 1473
		local part = parts[_index_0] -- 1473
		if part == "." or part == ".." or part == "" then -- 1474
			return -- 1474
		end -- 1474
	end -- 1473
	return filename -- 1475
end -- 1464
HttpServer:upload("/upload", function(req, multipartFilename) -- 1479
	do -- 1480
		local _type_0 = type(req) -- 1480
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1480
		if _tab_0 then -- 1480
			local path -- 1480
			do -- 1480
				local _obj_0 = req.params -- 1480
				local _type_1 = type(_obj_0) -- 1480
				if "table" == _type_1 or "userdata" == _type_1 then -- 1480
					path = _obj_0.path -- 1480
				end -- 1480
			end -- 1480
			if path ~= nil then -- 1480
				local filename = getUploadFilename(req, multipartFilename) -- 1481
				if filename then -- 1481
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1482
					if not Content:exist(uploadPath) then -- 1483
						Content:mkdir(uploadPath) -- 1484
					end -- 1483
					local targetPath = Path(uploadPath, filename) -- 1485
					Content:mkdir(Path:getPath(targetPath)) -- 1486
					return targetPath -- 1487
				end -- 1481
			end -- 1480
		end -- 1480
	end -- 1480
	return nil -- 1479
end, function(req, file) -- 1488
	do -- 1489
		local _type_0 = type(req) -- 1489
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1489
		if _tab_0 then -- 1489
			local path -- 1489
			do -- 1489
				local _obj_0 = req.params -- 1489
				local _type_1 = type(_obj_0) -- 1489
				if "table" == _type_1 or "userdata" == _type_1 then -- 1489
					path = _obj_0.path -- 1489
				end -- 1489
			end -- 1489
			if path ~= nil then -- 1489
				path = Path(Content.writablePath, path) -- 1490
				if Content:exist(path) then -- 1491
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1492
					local targetPath = Path(path, Path:getRelative(file, uploadPath)) -- 1493
					Content:mkdir(Path:getPath(targetPath)) -- 1494
					if Content:move(file, targetPath) then -- 1495
						return true -- 1496
					end -- 1495
				end -- 1491
			end -- 1489
		end -- 1489
	end -- 1489
	return false -- 1488
end) -- 1477
HttpServer:post("/list", function(req) -- 1499
	do -- 1500
		local _type_0 = type(req) -- 1500
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1500
		if _tab_0 then -- 1500
			local path -- 1500
			do -- 1500
				local _obj_0 = req.body -- 1500
				local _type_1 = type(_obj_0) -- 1500
				if "table" == _type_1 or "userdata" == _type_1 then -- 1500
					path = _obj_0.path -- 1500
				end -- 1500
			end -- 1500
			if path ~= nil then -- 1500
				if Content:exist(path) then -- 1501
					local files = { } -- 1502
					local visitAssets -- 1503
					visitAssets = function(path, folder) -- 1503
						local dirs = Content:getDirs(path) -- 1504
						for _index_0 = 1, #dirs do -- 1505
							local dir = dirs[_index_0] -- 1505
							if dir:match("^%.") or dir == "node_modules" then -- 1506
								goto _continue_0 -- 1506
							end -- 1506
							local current -- 1507
							if folder == "" then -- 1507
								current = dir -- 1508
							else -- 1510
								current = Path(folder, dir) -- 1510
							end -- 1507
							files[#files + 1] = current -- 1511
							visitAssets(Path(path, dir), current) -- 1512
							::_continue_0:: -- 1506
						end -- 1505
						local fs = Content:getFiles(path) -- 1513
						for _index_0 = 1, #fs do -- 1514
							local f = fs[_index_0] -- 1514
							if (".DS_Store" == f) then -- 1515
								goto _continue_1 -- 1516
							end -- 1515
							if folder == "" then -- 1517
								files[#files + 1] = f -- 1518
							else -- 1520
								files[#files + 1] = Path(folder, f) -- 1520
							end -- 1517
							::_continue_1:: -- 1515
						end -- 1514
					end -- 1503
					visitAssets(path, "") -- 1521
					if #files == 0 then -- 1522
						files = nil -- 1522
					end -- 1522
					return { -- 1523
						success = true, -- 1523
						files = files -- 1523
					} -- 1523
				end -- 1501
			end -- 1500
		end -- 1500
	end -- 1500
	return { -- 1499
		success = false -- 1499
	} -- 1499
end) -- 1499
local updater = require("Tools.SelfUpdater.Service") -- 1526
HttpServer:post("/engine-update/state", function() -- 1527
	return require("Script.Dev.Entry").getUpdateState() -- 1527
end) -- 1527
HttpServer:post("/engine-update/check", function(req) -- 1528
	local source = req.body and req.body.source -- 1529
	if not (source == nil or ("AtomGit" == source or "GitHub" == source)) then -- 1530
		return { -- 1530
			success = false -- 1530
		} -- 1530
	end -- 1530
	return { -- 1531
		success = require("Script.Dev.Entry").checkForUpdates(true, source) -- 1531
	} -- 1531
end) -- 1528
HttpServer:post("/engine-update/download", function(req) -- 1532
	local target = req.body and req.body.platform -- 1533
	if target ~= nil then -- 1534
		if not (("windows-x64" == target or "windows-x64-opengl" == target or "windows-x64-msi" == target or "windows-x64-opengl-msi" == target)) then -- 1535
			return { -- 1535
				success = false -- 1535
			} -- 1535
		end -- 1535
	end -- 1534
	return { -- 1536
		success = updater.downloadUpdate(target) -- 1536
	} -- 1536
end) -- 1532
HttpServer:post("/engine-update/cancel", function() -- 1537
	return { -- 1537
		success = updater.cancelOperation() -- 1537
	} -- 1537
end) -- 1537
HttpServer:post("/engine-update/discard", function() -- 1538
	return { -- 1538
		success = updater.discardPrepared() -- 1538
	} -- 1538
end) -- 1538
HttpServer:post("/engine-update/ignore", function() -- 1539
	return { -- 1539
		success = updater.ignoreUpdate() -- 1539
	} -- 1539
end) -- 1539
HttpServer:post("/engine-update/install", function(req) -- 1540
	return { -- 1540
		success = updater.installUpdate(req.body and req.body.confirmed == true) -- 1540
	} -- 1540
end) -- 1540
HttpServer:post("/info", function(req) -- 1542
	local Entry = require("Script.Dev.Entry") -- 1543
	local config = Entry.getConfig() -- 1544
	do -- 1545
		local _type_0 = type(req) -- 1545
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1545
		if _tab_0 then -- 1545
			local webIDETourCompleted -- 1545
			do -- 1545
				local _obj_0 = req.body -- 1545
				local _type_1 = type(_obj_0) -- 1545
				if "table" == _type_1 or "userdata" == _type_1 then -- 1545
					webIDETourCompleted = _obj_0.webIDETourCompleted -- 1545
				end -- 1545
			end -- 1545
			if webIDETourCompleted ~= nil then -- 1545
				config.webIDETourCompleted = webIDETourCompleted == true -- 1546
			end -- 1545
		end -- 1545
	end -- 1545
	local webProfiler, drawerWidth, webIDETourCompleted = config.webProfiler, config.drawerWidth, config.webIDETourCompleted -- 1547
	local engineDev = Entry.getEngineDev() -- 1548
	Entry.connectWebIDE(req.body and req.body.embedded == true) -- 1549
	return { -- 1551
		platform = App.platform, -- 1551
		locale = App.locale, -- 1552
		version = App.version, -- 1553
		debugging = App.debugging, -- 1553
		localAccess = req.localAccess == true, -- 1553
		engineDev = engineDev, -- 1554
		webProfiler = webProfiler, -- 1555
		drawerWidth = drawerWidth, -- 1556
		webIDETourCompleted = webIDETourCompleted == true -- 1557
	} -- 1550
end) -- 1542
HttpServer:post("/workspace", function(req) -- 1559
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1560
		return { -- 1560
			success = false, -- 1560
			code = "UNSUPPORTED_PLATFORM" -- 1560
		} -- 1560
	end -- 1560
	local Entry = require("Script.Dev.Entry") -- 1561
	do -- 1562
		local _type_0 = type(req) -- 1562
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1562
		if _tab_0 then -- 1562
			local action -- 1562
			do -- 1562
				local _obj_0 = req.body -- 1562
				local _type_1 = type(_obj_0) -- 1562
				if "table" == _type_1 or "userdata" == _type_1 then -- 1562
					action = _obj_0.action -- 1562
				end -- 1562
			end -- 1562
			local requestId -- 1562
			do -- 1562
				local _obj_0 = req.body -- 1562
				local _type_1 = type(_obj_0) -- 1562
				if "table" == _type_1 or "userdata" == _type_1 then -- 1562
					requestId = _obj_0.requestId -- 1562
				end -- 1562
			end -- 1562
			if action ~= nil and requestId ~= nil then -- 1562
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1563
					return invalidArguments -- 1563
				end -- 1563
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1565
				thread(function() -- 1567
					sleep() -- 1568
					local finish -- 1569
					finish = function(result) -- 1569
						result.name = "WorkspaceResult" -- 1570
						result.requestId = requestId -- 1571
						return emit("AppWS", "Send", json.encode(result)) -- 1572
					end -- 1569
					if action == "choose" then -- 1573
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1574
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1575
						return finish({ -- 1576
							success = false, -- 1576
							code = "WEB_IDE_CONNECTED" -- 1576
						}) -- 1576
					else -- 1578
						Entry.setWorkspace(Content.appPath) -- 1578
						return finish({ -- 1579
							success = true -- 1579
						}) -- 1579
					end -- 1573
				end) -- 1567
				return { -- 1580
					success = true -- 1580
				} -- 1580
			end -- 1562
		end -- 1562
	end -- 1562
	return invalidArguments -- 1559
end) -- 1559
local ensureLLMConfigTable -- 1582
ensureLLMConfigTable = function() -- 1582
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1583
	if columns and #columns > 0 then -- 1584
		local expected = { -- 1586
			id = true, -- 1586
			name = true, -- 1587
			url = true, -- 1588
			model = true, -- 1589
			api_key = true, -- 1590
			context_window = true, -- 1591
			temperature = true, -- 1592
			max_tokens = true, -- 1593
			reasoning_effort = true, -- 1594
			custom_options = true, -- 1595
			supports_function_calling = true, -- 1596
			active = true, -- 1597
			created_at = true, -- 1598
			updated_at = true -- 1599
		} -- 1585
		local existing = { } -- 1601
		local valid = true -- 1602
		for _index_0 = 1, #columns do -- 1603
			local row = columns[_index_0] -- 1603
			local columnName = tostring(row[2]) -- 1604
			existing[columnName] = true -- 1605
			if not expected[columnName] then -- 1606
				valid = false -- 1607
				break -- 1608
			end -- 1606
		end -- 1603
		if valid then -- 1609
			if not existing.context_window then -- 1610
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1611
			end -- 1610
			if not existing.temperature then -- 1612
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1613
			end -- 1612
			if not existing.max_tokens then -- 1614
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1615
			end -- 1614
			if not existing.reasoning_effort then -- 1616
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1617
			end -- 1616
			if not existing.custom_options then -- 1618
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1619
			end -- 1618
		else -- 1621
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1621
		end -- 1609
	end -- 1584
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
	]]) -- 1622
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1641
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1642
end -- 1582
local normalizeContextWindow -- 1644
normalizeContextWindow = function(value) -- 1644
	local contextWindow = tonumber(value) -- 1645
	if contextWindow == nil or contextWindow < 64000 then -- 1646
		return 64000 -- 1647
	end -- 1646
	return math.max(64000, math.floor(contextWindow)) -- 1648
end -- 1644
local normalizeTemperature -- 1650
normalizeTemperature = function(value) -- 1650
	local temperature = tonumber(value) -- 1651
	if temperature == nil then -- 1652
		return 0.1 -- 1653
	end -- 1652
	return math.max(0, math.min(2, temperature)) -- 1654
end -- 1650
local normalizeMaxTokens -- 1656
normalizeMaxTokens = function(value) -- 1656
	local maxTokens = tonumber(value) -- 1657
	if maxTokens == nil or maxTokens < 1 then -- 1658
		return 64000 -- 1659
	end -- 1658
	return math.max(1, math.floor(maxTokens)) -- 1660
end -- 1656
local normalizeReasoningEffort -- 1662
normalizeReasoningEffort = function(value) -- 1662
	if value == nil then -- 1663
		return "" -- 1664
	end -- 1663
	local effort = tostring(value) -- 1665
	return effort:match("^%s*(.-)%s*$") or "" -- 1666
end -- 1662
local normalizeCustomOptions -- 1668
normalizeCustomOptions = function(value) -- 1668
	if value == nil then -- 1669
		return "" -- 1670
	end -- 1669
	local options = tostring(value) -- 1671
	options = options:match("^%s*(.-)%s*$") or "" -- 1672
	return options -- 1673
end -- 1668
local validateCustomOptions -- 1675
validateCustomOptions = function(value) -- 1675
	local options = normalizeCustomOptions(value) -- 1676
	if options == "" then -- 1677
		return true -- 1677
	end -- 1677
	if not options:match("^%s*{") then -- 1678
		return false -- 1678
	end -- 1678
	local decoded = json.decode(options) -- 1679
	return type(decoded) == "table" -- 1680
end -- 1675
HttpServer:post("/llm/list", function() -- 1682
	ensureLLMConfigTable() -- 1683
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1684
	local items -- 1688
	if rows and #rows > 0 then -- 1688
		local _accum_0 = { } -- 1689
		local _len_0 = 1 -- 1689
		for _index_0 = 1, #rows do -- 1689
			local _des_0 = rows[_index_0] -- 1689
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1689
			_accum_0[_len_0] = { -- 1690
				id = id, -- 1690
				name = name, -- 1690
				url = url, -- 1690
				model = model, -- 1690
				key = key, -- 1690
				contextWindow = normalizeContextWindow(contextWindow), -- 1690
				temperature = normalizeTemperature(temperature), -- 1690
				maxTokens = normalizeMaxTokens(maxTokens), -- 1690
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1690
				customOptions = normalizeCustomOptions(customOptions) -- 1690
			} -- 1690
			_len_0 = _len_0 + 1 -- 1690
		end -- 1689
		items = _accum_0 -- 1688
	end -- 1688
	return { -- 1691
		success = true, -- 1691
		items = items -- 1691
	} -- 1691
end) -- 1682
HttpServer:post("/llm/create", function(req) -- 1693
	ensureLLMConfigTable() -- 1694
	do -- 1695
		local _type_0 = type(req) -- 1695
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1695
		if _tab_0 then -- 1695
			local body = req.body -- 1695
			if body ~= nil then -- 1695
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1696
				local now = os.time() -- 1697
				if name == nil or url == nil or model == nil or key == nil then -- 1698
					return invalidArguments -- 1699
				end -- 1698
				local names = require("Agent.Config.LLMConfigNames") -- 1700
				name = names.normalizeLLMConfigName(name) -- 1701
				if not name then -- 1702
					return { -- 1702
						success = false, -- 1702
						code = "INVALID_LLM_CONFIG_NAME", -- 1702
						message = "LLM configuration name must be a non-empty string" -- 1702
					} -- 1702
				end -- 1702
				local nameCheck = names.checkLLMConfigName(name) -- 1703
				if not nameCheck.success then -- 1704
					return nameCheck -- 1704
				end -- 1704
				contextWindow = normalizeContextWindow(contextWindow) -- 1705
				temperature = normalizeTemperature(temperature) -- 1706
				maxTokens = normalizeMaxTokens(maxTokens) -- 1707
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1708
				customOptions = normalizeCustomOptions(customOptions) -- 1709
				if not validateCustomOptions(customOptions) then -- 1710
					return { -- 1710
						success = false, -- 1710
						message = "customOptions must be a JSON object" -- 1710
					} -- 1710
				end -- 1710
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1717
					tostring(name), -- 1717
					tostring(url), -- 1718
					tostring(model), -- 1719
					tostring(key), -- 1720
					contextWindow, -- 1721
					temperature, -- 1722
					maxTokens, -- 1723
					reasoningEffort, -- 1724
					customOptions, -- 1725
					1, -- 1726
					now, -- 1727
					now -- 1728
				}) -- 1711
				if affected < 0 then -- 1730
					nameCheck = names.checkLLMConfigName(name) -- 1731
					if not nameCheck.success then -- 1732
						return nameCheck -- 1732
					end -- 1732
				end -- 1730
				return { -- 1733
					success = affected > 0 -- 1733
				} -- 1733
			end -- 1695
		end -- 1695
	end -- 1695
	return invalidArguments -- 1693
end) -- 1693
HttpServer:post("/llm/update", function(req) -- 1735
	ensureLLMConfigTable() -- 1736
	do -- 1737
		local _type_0 = type(req) -- 1737
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1737
		if _tab_0 then -- 1737
			local body = req.body -- 1737
			if body ~= nil then -- 1737
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1738
				local now = os.time() -- 1739
				id = tonumber(id) -- 1740
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1741
					return invalidArguments -- 1741
				end -- 1741
				local names = require("Agent.Config.LLMConfigNames") -- 1742
				name = names.normalizeLLMConfigName(name) -- 1743
				if not name then -- 1744
					return { -- 1744
						success = false, -- 1744
						code = "INVALID_LLM_CONFIG_NAME", -- 1744
						message = "LLM configuration name must be a non-empty string" -- 1744
					} -- 1744
				end -- 1744
				local nameCheck = names.checkLLMConfigName(name, id) -- 1745
				if not nameCheck.success then -- 1746
					return nameCheck -- 1746
				end -- 1746
				contextWindow = normalizeContextWindow(contextWindow) -- 1747
				temperature = normalizeTemperature(temperature) -- 1748
				maxTokens = normalizeMaxTokens(maxTokens) -- 1749
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1750
				customOptions = normalizeCustomOptions(customOptions) -- 1751
				if not validateCustomOptions(customOptions) then -- 1752
					return { -- 1752
						success = false, -- 1752
						message = "customOptions must be a JSON object" -- 1752
					} -- 1752
				end -- 1752
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1757
					tostring(name), -- 1757
					tostring(url), -- 1758
					tostring(model), -- 1759
					tostring(key), -- 1760
					contextWindow, -- 1761
					temperature, -- 1762
					maxTokens, -- 1763
					reasoningEffort, -- 1764
					customOptions, -- 1765
					now, -- 1766
					id -- 1767
				}) -- 1753
				if affected < 0 then -- 1769
					nameCheck = names.checkLLMConfigName(name, id) -- 1770
					if not nameCheck.success then -- 1771
						return nameCheck -- 1771
					end -- 1771
				end -- 1769
				return { -- 1772
					success = affected > 0 -- 1772
				} -- 1772
			end -- 1737
		end -- 1737
	end -- 1737
	return invalidArguments -- 1735
end) -- 1735
HttpServer:post("/llm/delete", function(req) -- 1774
	ensureLLMConfigTable() -- 1775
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
				id = tonumber(id) -- 1777
				if id == nil then -- 1778
					return invalidArguments -- 1778
				end -- 1778
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1779
					id -- 1779
				}) -- 1779
				return { -- 1780
					success = affected >= 0 -- 1780
				} -- 1780
			end -- 1776
		end -- 1776
	end -- 1776
	return invalidArguments -- 1774
end) -- 1774
HttpServer:post("/local-agent/list", function() -- 1782
	return { -- 1783
		success = true, -- 1783
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1783
		items = AgentLocalAgent.listConfigs() -- 1783
	} -- 1783
end) -- 1782
HttpServer:post("/local-agent/save", function(req) -- 1785
	do -- 1786
		local _type_0 = type(req) -- 1786
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1786
		if _tab_0 then -- 1786
			local body = req.body -- 1786
			if body ~= nil then -- 1786
				return AgentLocalAgent.saveConfig(body) -- 1787
			end -- 1786
		end -- 1786
	end -- 1786
	return invalidArguments -- 1785
end) -- 1785
HttpServer:post("/local-agent/delete", function(req) -- 1789
	do -- 1790
		local _type_0 = type(req) -- 1790
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1790
		if _tab_0 then -- 1790
			local id -- 1790
			do -- 1790
				local _obj_0 = req.body -- 1790
				local _type_1 = type(_obj_0) -- 1790
				if "table" == _type_1 or "userdata" == _type_1 then -- 1790
					id = _obj_0.id -- 1790
				end -- 1790
			end -- 1790
			if id ~= nil then -- 1790
				return AgentLocalAgent.deleteConfig(id) -- 1791
			end -- 1790
		end -- 1790
	end -- 1790
	return invalidArguments -- 1789
end) -- 1789
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1793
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
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1795
			end -- 1794
		end -- 1794
	end -- 1794
	return invalidArguments -- 1793
end) -- 1793
HttpServer:post("/stat", function(req) -- 1797
	do -- 1798
		local _type_0 = type(req) -- 1798
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1798
		if _tab_0 then -- 1798
			local path -- 1798
			do -- 1798
				local _obj_0 = req.body -- 1798
				local _type_1 = type(_obj_0) -- 1798
				if "table" == _type_1 or "userdata" == _type_1 then -- 1798
					path = _obj_0.path -- 1798
				end -- 1798
			end -- 1798
			if path ~= nil then -- 1798
				if not Content:exist(path) then -- 1799
					return { -- 1800
						success = false, -- 1800
						message = "target not existed" -- 1800
					} -- 1800
				end -- 1799
				if Content:isdir(path) then -- 1801
					return { -- 1802
						success = false, -- 1802
						message = "failed to stat a directory" -- 1802
					} -- 1802
				end -- 1801
				local size, isBinary = Content:getAttr(path) -- 1803
				if size then -- 1803
					return { -- 1804
						success = true, -- 1804
						size = size, -- 1804
						isBinary = isBinary -- 1804
					} -- 1804
				end -- 1803
			end -- 1798
		end -- 1798
	end -- 1798
	return { -- 1797
		success = false, -- 1797
		message = "failed to stat" -- 1797
	} -- 1797
end) -- 1797
HttpServer:post("/new", function(req) -- 1806
	do -- 1807
		local _type_0 = type(req) -- 1807
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1807
		if _tab_0 then -- 1807
			local path -- 1807
			do -- 1807
				local _obj_0 = req.body -- 1807
				local _type_1 = type(_obj_0) -- 1807
				if "table" == _type_1 or "userdata" == _type_1 then -- 1807
					path = _obj_0.path -- 1807
				end -- 1807
			end -- 1807
			local content -- 1807
			do -- 1807
				local _obj_0 = req.body -- 1807
				local _type_1 = type(_obj_0) -- 1807
				if "table" == _type_1 or "userdata" == _type_1 then -- 1807
					content = _obj_0.content -- 1807
				end -- 1807
			end -- 1807
			local folder -- 1807
			do -- 1807
				local _obj_0 = req.body -- 1807
				local _type_1 = type(_obj_0) -- 1807
				if "table" == _type_1 or "userdata" == _type_1 then -- 1807
					folder = _obj_0.folder -- 1807
				end -- 1807
			end -- 1807
			if path ~= nil and content ~= nil and folder ~= nil then -- 1807
				if Content:exist(path) then -- 1808
					return { -- 1809
						success = false, -- 1809
						message = "TargetExisted" -- 1809
					} -- 1809
				end -- 1808
				local parent = Path:getPath(path) -- 1810
				local files = Content:getFiles(parent) -- 1811
				if folder then -- 1812
					local name = Path:getFilename(path):lower() -- 1813
					for _index_0 = 1, #files do -- 1814
						local file = files[_index_0] -- 1814
						if name == Path:getFilename(file):lower() then -- 1815
							return { -- 1816
								success = false, -- 1816
								message = "TargetExisted" -- 1816
							} -- 1816
						end -- 1815
					end -- 1814
					if Content:mkdir(path) then -- 1817
						return { -- 1818
							success = true -- 1818
						} -- 1818
					end -- 1817
				else -- 1820
					local name = Path:getName(path):lower() -- 1820
					local targetExt = Path:getExt(path) -- 1821
					for _index_0 = 1, #files do -- 1822
						local file = files[_index_0] -- 1822
						if name == Path:getName(file):lower() then -- 1823
							local ext = Path:getExt(file) -- 1824
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1825
								goto _continue_0 -- 1826
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1827
								goto _continue_0 -- 1828
							end -- 1825
							return { -- 1829
								success = false, -- 1829
								message = "SourceExisted" -- 1829
							} -- 1829
						end -- 1823
						::_continue_0:: -- 1823
					end -- 1822
					if Content:save(path, content) then -- 1830
						return { -- 1831
							success = true -- 1831
						} -- 1831
					end -- 1830
				end -- 1812
			end -- 1807
		end -- 1807
	end -- 1807
	return { -- 1806
		success = false, -- 1806
		message = "Failed" -- 1806
	} -- 1806
end) -- 1806
local deleteAsset -- 1833
deleteAsset = function(path) -- 1833
	if not Content:exist(path) then -- 1834
		return false -- 1834
	end -- 1834
	local projectRoot -- 1835
	if Content:isdir(path) and isProjectRootDir(path) then -- 1835
		projectRoot = path -- 1835
	else -- 1835
		projectRoot = nil -- 1835
	end -- 1835
	local parent = Path:getPath(path) -- 1836
	local files = Content:getFiles(parent) -- 1837
	local name = Path:getName(path):lower() -- 1838
	local ext = Path:getExt(path) -- 1839
	for _index_0 = 1, #files do -- 1840
		local file = files[_index_0] -- 1840
		if name == Path:getName(file):lower() then -- 1841
			local _exp_0 = Path:getExt(file) -- 1842
			if "tl" == _exp_0 then -- 1842
				if ("vs" == ext) then -- 1842
					Content:remove(Path(parent, file)) -- 1843
				end -- 1842
			elseif "lua" == _exp_0 then -- 1844
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1844
					Content:remove(Path(parent, file)) -- 1845
				end -- 1844
			end -- 1842
		end -- 1841
	end -- 1840
	if Content:remove(path) then -- 1846
		if projectRoot then -- 1847
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1848
		end -- 1847
		return true -- 1849
	end -- 1846
	return false -- 1850
end -- 1833
local moveAsset -- 1852
moveAsset = function(old, new) -- 1852
	if not (Content:exist(old) and not Content:exist(new)) then -- 1853
		return false -- 1853
	end -- 1853
	local renamedDir = Content:isdir(old) -- 1854
	local parent = Path:getPath(new) -- 1855
	local files = Content:getFiles(parent) -- 1856
	if renamedDir then -- 1857
		local name = Path:getFilename(new):lower() -- 1858
		for _index_0 = 1, #files do -- 1859
			local file = files[_index_0] -- 1859
			if name == Path:getFilename(file):lower() then -- 1860
				return false -- 1861
			end -- 1860
		end -- 1859
	else -- 1863
		local name = Path:getName(new):lower() -- 1863
		local ext = Path:getExt(new) -- 1864
		for _index_0 = 1, #files do -- 1865
			local file = files[_index_0] -- 1865
			if name == Path:getName(file):lower() then -- 1866
				local fileExt = Path:getExt(file) -- 1867
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1868
					goto _continue_0 -- 1869
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1870
					goto _continue_0 -- 1871
				end -- 1868
				return false -- 1872
			end -- 1866
			::_continue_0:: -- 1866
		end -- 1865
	end -- 1857
	if not Content:move(old, new) then -- 1873
		return false -- 1873
	end -- 1873
	if renamedDir then -- 1874
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1875
	end -- 1874
	local newParent = Path:getPath(new) -- 1876
	parent = Path:getPath(old) -- 1877
	files = Content:getFiles(parent) -- 1878
	local newName = Path:getName(new) -- 1879
	local oldName = Path:getName(old) -- 1880
	local name = oldName:lower() -- 1881
	local ext = Path:getExt(old) -- 1882
	for _index_0 = 1, #files do -- 1883
		local file = files[_index_0] -- 1883
		if name == Path:getName(file):lower() then -- 1884
			local _exp_0 = Path:getExt(file) -- 1885
			if "tl" == _exp_0 then -- 1885
				if ("vs" == ext) then -- 1885
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1886
				end -- 1885
			elseif "lua" == _exp_0 then -- 1887
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1887
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1888
				end -- 1887
			end -- 1885
		end -- 1884
	end -- 1883
	return true -- 1889
end -- 1852
HttpServer:post("/delete", function(req) -- 1891
	do -- 1892
		local _type_0 = type(req) -- 1892
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1892
		if _tab_0 then -- 1892
			local path -- 1892
			do -- 1892
				local _obj_0 = req.body -- 1892
				local _type_1 = type(_obj_0) -- 1892
				if "table" == _type_1 or "userdata" == _type_1 then -- 1892
					path = _obj_0.path -- 1892
				end -- 1892
			end -- 1892
			if path ~= nil then -- 1892
				if isIDEWebViewProfilePath(path, true) then -- 1893
					return { -- 1893
						success = false, -- 1893
						message = "Cannot delete the IDE WebView2 data directory" -- 1893
					} -- 1893
				end -- 1893
				if deleteAsset(path) then -- 1894
					return { -- 1894
						success = true -- 1894
					} -- 1894
				end -- 1894
			end -- 1892
		end -- 1892
	end -- 1892
	return { -- 1891
		success = false -- 1891
	} -- 1891
end) -- 1891
HttpServer:post("/rename", function(req) -- 1896
	do -- 1897
		local _type_0 = type(req) -- 1897
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1897
		if _tab_0 then -- 1897
			local old -- 1897
			do -- 1897
				local _obj_0 = req.body -- 1897
				local _type_1 = type(_obj_0) -- 1897
				if "table" == _type_1 or "userdata" == _type_1 then -- 1897
					old = _obj_0.old -- 1897
				end -- 1897
			end -- 1897
			local new -- 1897
			do -- 1897
				local _obj_0 = req.body -- 1897
				local _type_1 = type(_obj_0) -- 1897
				if "table" == _type_1 or "userdata" == _type_1 then -- 1897
					new = _obj_0.new -- 1897
				end -- 1897
			end -- 1897
			if old ~= nil and new ~= nil then -- 1897
				if moveAsset(old, new) then -- 1898
					return { -- 1898
						success = true -- 1898
					} -- 1898
				end -- 1898
			end -- 1897
		end -- 1897
	end -- 1897
	return { -- 1896
		success = false -- 1896
	} -- 1896
end) -- 1896
local normalizeAssetPaths -- 1900
normalizeAssetPaths = function(paths) -- 1900
	if not (type(paths) == "table") then -- 1901
		return nil -- 1901
	end -- 1901
	local unique = { } -- 1902
	local candidates = { } -- 1903
	for _index_0 = 1, #paths do -- 1904
		local path = paths[_index_0] -- 1904
		if not (type(path) == "string") then -- 1905
			return nil -- 1905
		end -- 1905
		local relative = relativeToRoot(path, Content.writablePath) -- 1906
		if relative == nil or relative == "" or not Content:exist(path) then -- 1907
			return nil -- 1907
		end -- 1907
		if not unique[path] then -- 1908
			unique[path] = true -- 1909
			candidates[#candidates + 1] = path -- 1910
		end -- 1908
	end -- 1904
	table.sort(candidates, function(a, b) -- 1911
		return #a < #b -- 1911
	end) -- 1911
	local result = { } -- 1912
	for _index_0 = 1, #candidates do -- 1913
		local path = candidates[_index_0] -- 1913
		local contained = false -- 1914
		for _index_1 = 1, #result do -- 1915
			local parent = result[_index_1] -- 1915
			if relativeToRoot(path, parent) ~= nil then -- 1916
				contained = true -- 1917
				break -- 1918
			end -- 1916
		end -- 1915
		if not contained then -- 1919
			result[#result + 1] = path -- 1919
		end -- 1919
	end -- 1913
	return result -- 1920
end -- 1900
HttpServer:postSchedule("/assets/batch", function(req) -- 1922
	do -- 1923
		local _type_0 = type(req) -- 1923
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1923
		if _tab_0 then -- 1923
			local operation -- 1923
			do -- 1923
				local _obj_0 = req.body -- 1923
				local _type_1 = type(_obj_0) -- 1923
				if "table" == _type_1 or "userdata" == _type_1 then -- 1923
					operation = _obj_0.operation -- 1923
				end -- 1923
			end -- 1923
			local sources -- 1923
			do -- 1923
				local _obj_0 = req.body -- 1923
				local _type_1 = type(_obj_0) -- 1923
				if "table" == _type_1 or "userdata" == _type_1 then -- 1923
					sources = _obj_0.sources -- 1923
				end -- 1923
			end -- 1923
			if operation ~= nil and sources ~= nil then -- 1923
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1924
					return { -- 1924
						success = false, -- 1924
						message = "invalid operation" -- 1924
					} -- 1924
				end -- 1924
				sources = normalizeAssetPaths(sources) -- 1925
				if not (sources and #sources > 0) then -- 1926
					return { -- 1926
						success = false, -- 1926
						message = "invalid sources" -- 1926
					} -- 1926
				end -- 1926
				if operation == "delete" then -- 1927
					for _index_0 = 1, #sources do -- 1928
						local source = sources[_index_0] -- 1928
						if isIDEWebViewProfilePath(source, true) then -- 1929
							return { -- 1929
								success = false, -- 1929
								message = "Cannot delete the IDE WebView2 data directory" -- 1929
							} -- 1929
						end -- 1929
					end -- 1928
				end -- 1927
				local target = req.body.target -- 1930
				local destinations = { } -- 1931
				if operation ~= "delete" then -- 1932
					if not (type(target) == "string") then -- 1933
						return { -- 1933
							success = false, -- 1933
							message = "invalid target" -- 1933
						} -- 1933
					end -- 1933
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1934
					if targetRelative == nil then -- 1935
						return { -- 1935
							success = false, -- 1935
							message = "invalid target" -- 1935
						} -- 1935
					end -- 1935
					if not (Content:exist(target) and Content:isdir(target)) then -- 1936
						return { -- 1936
							success = false, -- 1936
							message = "invalid target" -- 1936
						} -- 1936
					end -- 1936
					for _index_0 = 1, #sources do -- 1937
						local source = sources[_index_0] -- 1937
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1938
							return { -- 1939
								success = false, -- 1939
								message = "target inside source" -- 1939
							} -- 1939
						end -- 1938
						local destination = Path(target, Path:getFilename(source)) -- 1940
						if Content:exist(destination) then -- 1941
							return { -- 1941
								success = false, -- 1941
								message = "target existed" -- 1941
							} -- 1941
						end -- 1941
						if destinations[destination] then -- 1942
							return { -- 1942
								success = false, -- 1942
								message = "duplicate target" -- 1942
							} -- 1942
						end -- 1942
						destinations[destination] = true -- 1943
					end -- 1937
				end -- 1932
				local changes = { } -- 1944
				local affectedSet = { } -- 1945
				local affectedDirectories = { } -- 1946
				local addAffected -- 1947
				addAffected = function(dir) -- 1947
					if affectedSet[dir] then -- 1948
						return -- 1948
					end -- 1948
					affectedSet[dir] = true -- 1949
					affectedDirectories[#affectedDirectories + 1] = dir -- 1950
				end -- 1947
				if operation ~= "delete" then -- 1951
					addAffected(target) -- 1951
				end -- 1951
				for _index_0 = 1, #sources do -- 1952
					local source = sources[_index_0] -- 1952
					addAffected(Path:getPath(source)) -- 1953
					if operation == "delete" then -- 1954
						if not deleteAsset(source) then -- 1955
							return { -- 1955
								success = false, -- 1955
								message = "delete failed", -- 1955
								changes = changes, -- 1955
								affectedDirectories = affectedDirectories -- 1955
							} -- 1955
						end -- 1955
						changes[#changes + 1] = { -- 1956
							old = source -- 1956
						} -- 1956
					else -- 1958
						local destination = Path(target, Path:getFilename(source)) -- 1958
						local ok -- 1959
						if operation == "copy" then -- 1959
							ok = Content:copyAsync(source, destination) -- 1960
						else -- 1962
							ok = moveAsset(source, destination) -- 1962
						end -- 1959
						if not ok then -- 1963
							return { -- 1963
								success = false, -- 1963
								message = operation .. " failed", -- 1963
								changes = changes, -- 1963
								affectedDirectories = affectedDirectories -- 1963
							} -- 1963
						end -- 1963
						changes[#changes + 1] = { -- 1964
							old = source, -- 1964
							new = destination -- 1964
						} -- 1964
					end -- 1954
				end -- 1952
				return { -- 1965
					success = true, -- 1965
					changes = changes, -- 1965
					affectedDirectories = affectedDirectories -- 1965
				} -- 1965
			end -- 1923
		end -- 1923
	end -- 1923
	return { -- 1922
		success = false, -- 1922
		message = "invalid request" -- 1922
	} -- 1922
end) -- 1922
local projectFallbackPaths -- 1967
projectFallbackPaths = function(projectRoot, projFile) -- 1967
	local paths, seen = { }, { } -- 1968
	local add -- 1969
	add = function(dir) -- 1969
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1970
			seen[dir] = true -- 1971
			paths[#paths + 1] = dir -- 1972
		end -- 1970
	end -- 1969
	local addRoot -- 1973
	addRoot = function(root) -- 1973
		local roots = GetProjectSearchPaths(root) -- 1974
		for index = #roots, 1, -1 do -- 1975
			add(roots[index]) -- 1976
		end -- 1975
	end -- 1973
	addRoot(projectRoot) -- 1977
	if projFile and projFile ~= "" then -- 1978
		local projDir = getProjectDirFromFile(projFile) -- 1979
		if projDir then -- 1979
			addRoot(projDir) -- 1980
		else -- 1982
			add(Path:getPath(projFile)) -- 1982
		end -- 1979
	end -- 1978
	return paths -- 1983
end -- 1967
local withProjectSearchPaths -- 1985
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1985
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1986
	if not (#fallbackPaths > 0) then -- 1987
		return fn() -- 1987
	end -- 1987
	local searchPaths = Content.searchPaths -- 1988
	for _index_0 = 1, #fallbackPaths do -- 1989
		local dir = fallbackPaths[_index_0] -- 1989
		Content:addSearchPath(dir) -- 1989
	end -- 1989
	local _ <close> = setmetatable({ }, { -- 1990
		__close = function() -- 1990
			Content.searchPaths = searchPaths -- 1990
		end -- 1990
	}) -- 1990
	return fn() -- 1991
end -- 1985
HttpServer:post("/exist", function(req) -- 1992
	do -- 1993
		local _type_0 = type(req) -- 1993
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1993
		if _tab_0 then -- 1993
			local file -- 1993
			do -- 1993
				local _obj_0 = req.body -- 1993
				local _type_1 = type(_obj_0) -- 1993
				if "table" == _type_1 or "userdata" == _type_1 then -- 1993
					file = _obj_0.file -- 1993
				end -- 1993
			end -- 1993
			if file ~= nil then -- 1993
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1994
					return { -- 1995
						success = Content:exist(file) -- 1995
					} -- 1995
				end) -- 1994
			end -- 1993
		end -- 1993
	end -- 1993
	return { -- 1992
		success = false -- 1992
	} -- 1992
end) -- 1992
HttpServer:postSchedule("/read", function(req) -- 1996
	do -- 1997
		local _type_0 = type(req) -- 1997
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1997
		if _tab_0 then -- 1997
			local path -- 1997
			do -- 1997
				local _obj_0 = req.body -- 1997
				local _type_1 = type(_obj_0) -- 1997
				if "table" == _type_1 or "userdata" == _type_1 then -- 1997
					path = _obj_0.path -- 1997
				end -- 1997
			end -- 1997
			if path ~= nil then -- 1997
				local readFile -- 1998
				readFile = function() -- 1998
					if Content:exist(path) and not Content:isdir(path) then -- 1999
						local content = Content:loadAsync(path) -- 2000
						if content then -- 2000
							return { -- 2001
								content = content, -- 2001
								success = true, -- 2001
								fullPath = Content:getFullPath(path) -- 2001
							} -- 2001
						end -- 2000
					end -- 1999
					return nil -- 1998
				end -- 1998
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 2002
				if result then -- 2002
					return result -- 2002
				end -- 2002
			end -- 1997
		end -- 1997
	end -- 1997
	return { -- 1996
		success = false -- 1996
	} -- 1996
end) -- 1996
local agentDocLanguage -- 2004
agentDocLanguage = function(language) -- 2004
	if language == "zh-Hans" then -- 2005
		return "zh" -- 2005
	else -- 2005
		return "en" -- 2005
	end -- 2005
end -- 2004
HttpServer:postSchedule("/doc/search", function(req) -- 2007
	local body = req.body or { } -- 2008
	local language = body.docLanguage -- 2009
	if not (("en" == language or "zh-Hans" == language)) then -- 2010
		return { -- 2010
			success = false, -- 2010
			message = "unsupported doc language" -- 2010
		} -- 2010
	end -- 2010
	local docType = body.docType -- 2011
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 2012
		return { -- 2012
			success = false, -- 2012
			message = "unsupported doc type" -- 2012
		} -- 2012
	end -- 2012
	local codeLanguage = body.programmingLanguage -- 2013
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2014
		return { -- 2014
			success = false, -- 2014
			message = "unsupported programming language" -- 2014
		} -- 2014
	end -- 2014
	if not body.pattern then -- 2015
		return { -- 2015
			success = false, -- 2015
			message = "missing pattern" -- 2015
		} -- 2015
	end -- 2015
	local result = nil -- 2016
	AgentTools.searchDoraDocHttp({ -- 2018
		pattern = body.pattern, -- 2018
		docLanguage = agentDocLanguage(language), -- 2019
		docType = docType, -- 2020
		programmingLanguage = codeLanguage, -- 2021
		limit = body.limit, -- 2022
		useRegex = body.useRegex, -- 2023
		caseSensitive = body.caseSensitive, -- 2024
		includeContent = body.includeContent, -- 2025
		contentWindow = body.contentWindow -- 2026
	}, function(res) -- 2027
		result = res -- 2028
	end) -- 2017
	wait(function() -- 2029
		return result ~= nil -- 2029
	end) -- 2029
	if result and result.success then -- 2030
		result.docLanguage = language -- 2031
	end -- 2030
	if result then -- 2032
		return result -- 2033
	else -- 2035
		return { -- 2035
			success = false, -- 2035
			message = "doc search failed" -- 2035
		} -- 2035
	end -- 2032
	return { -- 2007
		success = false, -- 2007
		message = "invalid call" -- 2007
	} -- 2007
end) -- 2007
HttpServer:postSchedule("/doc/read", function(req) -- 2037
	local body = req.body or { } -- 2038
	local language = body.docLanguage -- 2039
	if not (("en" == language or "zh-Hans" == language)) then -- 2040
		return { -- 2040
			success = false, -- 2040
			message = "unsupported doc language" -- 2040
		} -- 2040
	end -- 2040
	if not body.file then -- 2041
		return { -- 2041
			success = false, -- 2041
			message = "missing file" -- 2041
		} -- 2041
	end -- 2041
	local result = AgentTools.readDoraDoc({ -- 2043
		docLanguage = agentDocLanguage(language), -- 2043
		file = body.file, -- 2044
		startLine = body.startLine, -- 2045
		endLine = body.endLine -- 2046
	}) -- 2042
	if result and result.success then -- 2047
		result.docLanguage = language -- 2048
	end -- 2047
	return result -- 2049
end) -- 2037
local readSyncFile -- 2051
readSyncFile = function(req) -- 2051
	do -- 2052
		local _type_0 = type(req) -- 2052
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2052
		if _tab_0 then -- 2052
			local params = req.params -- 2052
			if params ~= nil then -- 2052
				local path = params.path -- 2053
				if not (type(path) == "string" and path ~= "") then -- 2054
					return { -- 2054
						success = false, -- 2054
						message = "invalid path" -- 2054
					} -- 2054
				end -- 2054
				local exts -- 2055
				if params.exts then -- 2055
					local _accum_0 = { } -- 2056
					local _len_0 = 1 -- 2056
					for ext in params.exts:gmatch("[^|]*") do -- 2056
						_accum_0[_len_0] = ext -- 2056
						_len_0 = _len_0 + 1 -- 2056
					end -- 2056
					exts = _accum_0 -- 2056
				else -- 2057
					exts = { -- 2057
						"" -- 2057
					} -- 2057
				end -- 2055
				local readFileAt -- 2058
				readFileAt = function(targetPath) -- 2058
					if Content:exist(targetPath) then -- 2059
						local content = Content:load(targetPath) -- 2060
						if content then -- 2060
							return { -- 2061
								content = content, -- 2061
								success = true, -- 2061
								fullPath = Content:getFullPath(targetPath) -- 2061
							} -- 2061
						end -- 2060
					end -- 2059
					return nil -- 2058
				end -- 2058
				local readFile -- 2062
				readFile = function(fallbackPaths) -- 2062
					for _index_0 = 1, #exts do -- 2063
						local ext = exts[_index_0] -- 2063
						local targetPath = path .. ext -- 2064
						if not Content:isAbsolutePath(targetPath) then -- 2065
							for _index_1 = 1, #fallbackPaths do -- 2066
								local fallback = fallbackPaths[_index_1] -- 2066
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2067
								if fallbackResult then -- 2067
									return fallbackResult -- 2068
								end -- 2067
							end -- 2066
						end -- 2065
						local fileResult = readFileAt(targetPath) -- 2069
						if fileResult then -- 2069
							return fileResult -- 2070
						end -- 2069
					end -- 2063
					return nil -- 2062
				end -- 2062
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2071
				if readResult then -- 2071
					return readResult -- 2072
				end -- 2071
			end -- 2052
		end -- 2052
	end -- 2052
	return { -- 2051
		success = false -- 2051
	} -- 2051
end -- 2051
HttpServer:get("/read-sync", readSyncFile) -- 2074
HttpServer:post("/read-sync", function(req) -- 2075
	return readSyncFile({ -- 2075
		params = req.body -- 2075
	}) -- 2075
end) -- 2075
local addGeneratedSourceHeader -- 2077
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2077
	if preserveTIC80 == nil then -- 2077
		preserveTIC80 = false -- 2077
	end -- 2077
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2078
	if preserveTIC80 then -- 2079
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2080
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2081
		end -- 2080
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2082
	end -- 2079
	return tostring(header) .. "\n" .. tostring(codes) -- 2083
end -- 2077
local compileFileAsync -- 2085
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2085
	if projectRoot == nil then -- 2085
		projectRoot = nil -- 2085
	end -- 2085
	local file = inputFile -- 2086
	local searchPath -- 2087
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2087
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2088
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2091
	elseif not Content:isAbsolutePath(inputFile) then -- 2092
		searchPath = "" -- 2093
	else -- 2094
		local dir = getProjectDirFromFile(inputFile) -- 2094
		if dir then -- 2094
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2095
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2099
		else -- 2101
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2101
			searchPath = "" -- 2104
		end -- 2094
	end -- 2087
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2105
	local yueext = yue.options.extension -- 2106
	local resultCodes = nil -- 2107
	local resultError = nil -- 2108
	do -- 2109
		local _exp_0 = Path:getExt(inputFile) -- 2109
		if yueext == _exp_0 then -- 2109
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2110
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2111
				if not codes then -- 2112
					resultError = err -- 2113
					return -- 2114
				end -- 2112
				local extraGlobal -- 2115
				if isTIC80 then -- 2115
					extraGlobal = tic80APIs -- 2115
				else -- 2115
					extraGlobal = nil -- 2115
				end -- 2115
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2116
				if not success then -- 2117
					local diagnostics -- 2118
					do -- 2118
						local _accum_0 = { } -- 2118
						local _len_0 = 1 -- 2118
						for _index_0 = 1, #message do -- 2118
							local _des_0 = message[_index_0] -- 2118
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2118
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2119
							_len_0 = _len_0 + 1 -- 2119
						end -- 2118
						diagnostics = _accum_0 -- 2118
					end -- 2118
					resultError = table.concat(diagnostics, "\n") -- 2120
					return -- 2121
				end -- 2117
				if codes == "" then -- 2122
					resultCodes = "" -- 2123
					return nil -- 2124
				end -- 2122
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2125
				return resultCodes -- 2126
			end, function(success) -- 2111
				if not success then -- 2127
					if resultCodes == nil then -- 2128
						resultCodes = false -- 2129
					elseif resultCodes ~= "" then -- 2130
						resultCodes = false -- 2131
						resultError = "failed to save " .. tostring(outputFile) -- 2132
					end -- 2128
				end -- 2127
			end) -- 2111
		elseif "tl" == _exp_0 then -- 2133
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2134
			if isTIC80 then -- 2135
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2136
			end -- 2135
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2137
			if codes then -- 2138
				if isTIC80 then -- 2139
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2140
				end -- 2139
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2141
				if not Content:saveAsync(outputFile, resultCodes) then -- 2142
					resultCodes = false -- 2143
					resultError = "failed to save " .. tostring(outputFile) -- 2144
				end -- 2142
			else -- 2146
				resultCodes = false -- 2146
				resultError = err -- 2147
			end -- 2138
		elseif "xml" == _exp_0 then -- 2148
			local codes, err = xml.tolua(sourceCodes) -- 2149
			if codes then -- 2150
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2151
				if not Content:saveAsync(outputFile, resultCodes) then -- 2152
					resultCodes = false -- 2153
					resultError = "failed to save " .. tostring(outputFile) -- 2154
				end -- 2152
			else -- 2156
				resultCodes = false -- 2156
				resultError = err -- 2157
			end -- 2150
		end -- 2109
	end -- 2109
	wait(function() -- 2158
		return resultCodes ~= nil -- 2158
	end) -- 2158
	if resultCodes then -- 2159
		return resultCodes -- 2160
	else -- 2162
		return nil, resultError -- 2162
	end -- 2159
	return nil -- 2085
end -- 2085
HttpServer:postSchedule("/write", function(req) -- 2164
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2165
	local buildSucceeded = false -- 2166
	local _ <close> = setmetatable({ }, { -- 2167
		__close = function() -- 2167
			return finishUpdate(buildSucceeded) -- 2167
		end -- 2167
	}) -- 2167
	do -- 2168
		local _type_0 = type(req) -- 2168
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2168
		if _tab_0 then -- 2168
			local path -- 2168
			do -- 2168
				local _obj_0 = req.body -- 2168
				local _type_1 = type(_obj_0) -- 2168
				if "table" == _type_1 or "userdata" == _type_1 then -- 2168
					path = _obj_0.path -- 2168
				end -- 2168
			end -- 2168
			local content -- 2168
			do -- 2168
				local _obj_0 = req.body -- 2168
				local _type_1 = type(_obj_0) -- 2168
				if "table" == _type_1 or "userdata" == _type_1 then -- 2168
					content = _obj_0.content -- 2168
				end -- 2168
			end -- 2168
			if path ~= nil and content ~= nil then -- 2168
				if Content:saveAsync(path, content) then -- 2169
					do -- 2170
						local _exp_0 = Path:getExt(path) -- 2170
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2170
							if '' == Path:getExt(Path:getName(path)) then -- 2171
								local resultCodes = compileFileAsync(path, content) -- 2172
								buildSucceeded = resultCodes ~= nil -- 2173
								return { -- 2174
									success = true, -- 2174
									resultCodes = resultCodes -- 2174
								} -- 2174
							end -- 2171
						end -- 2170
					end -- 2170
					buildSucceeded = true -- 2175
					return { -- 2176
						success = true -- 2176
					} -- 2176
				end -- 2169
			end -- 2168
		end -- 2168
	end -- 2168
	return { -- 2164
		success = false -- 2164
	} -- 2164
end) -- 2164
local getWaProjectDirFromFile = nil -- 2178
HttpServer:postSchedule("/build", function(req) -- 2180
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2181
	local buildSucceeded = false -- 2182
	local _ <close> = setmetatable({ }, { -- 2183
		__close = function() -- 2183
			return finishUpdate(buildSucceeded) -- 2183
		end -- 2183
	}) -- 2183
	do -- 2184
		local _type_0 = type(req) -- 2184
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2184
		if _tab_0 then -- 2184
			local path -- 2184
			do -- 2184
				local _obj_0 = req.body -- 2184
				local _type_1 = type(_obj_0) -- 2184
				if "table" == _type_1 or "userdata" == _type_1 then -- 2184
					path = _obj_0.path -- 2184
				end -- 2184
			end -- 2184
			if path ~= nil then -- 2184
				local projectRoot = req.body.projectRoot -- 2185
				if Content:isdir(path) then -- 2186
					local projDir = getWaProjectDirFromFile(path) -- 2187
					if projDir then -- 2187
						local message = Wasm:buildWaAsync(projDir) -- 2188
						if message == "" then -- 2189
							return { -- 2190
								success = true -- 2190
							} -- 2190
						else -- 2192
							return { -- 2192
								success = false, -- 2192
								message = message -- 2192
							} -- 2192
						end -- 2189
					end -- 2187
				end -- 2186
				local _exp_0 = Path:getExt(path) -- 2193
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2194
					local content = Content:loadAsync(path) -- 2195
					if content then -- 2195
						local result = godotCheckAsync(path, content, false) -- 2196
						buildSucceeded = result.success and not result.skipped -- 2197
						return { -- 2198
							success = buildSucceeded, -- 2198
							resultCodes = "", -- 2198
							info = result.info -- 2198
						} -- 2198
					end -- 2195
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2199
					if '' == Path:getExt(Path:getName(path)) then -- 2200
						local content = Content:loadAsync(path) -- 2201
						if content then -- 2201
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2202
							if resultCodes then -- 2203
								buildSucceeded = true -- 2204
								return { -- 2205
									success = true, -- 2205
									resultCodes = resultCodes -- 2205
								} -- 2205
							end -- 2203
							return { -- 2206
								success = false, -- 2206
								message = compileError or "Compilation failed" -- 2206
							} -- 2206
						end -- 2201
					end -- 2200
				elseif "wa" == _exp_0 then -- 2207
					local projDir = getWaProjectDirFromFile(path) -- 2208
					if projDir then -- 2208
						local message = Wasm:buildWaAsync(projDir) -- 2209
						if message == "" then -- 2210
							return { -- 2211
								success = true -- 2211
							} -- 2211
						else -- 2213
							return { -- 2213
								success = false, -- 2213
								message = message -- 2213
							} -- 2213
						end -- 2210
					else -- 2215
						return { -- 2215
							success = false, -- 2215
							message = 'Wa file needs a project' -- 2215
						} -- 2215
					end -- 2208
				end -- 2193
			end -- 2184
		end -- 2184
	end -- 2184
	return { -- 2180
		success = false -- 2180
	} -- 2180
end) -- 2180
local extentionLevels = { -- 2218
	vs = 2, -- 2218
	bl = 2, -- 2219
	ts = 1, -- 2220
	tsx = 1, -- 2221
	tl = 1, -- 2222
	yue = 1, -- 2223
	xml = 1, -- 2224
	lua = 0 -- 2225
} -- 2217
local visitAssets -- 2227
visitAssets = function(path, workspace, builtin, recursive) -- 2227
	if recursive == nil then -- 2227
		recursive = true -- 2227
	end -- 2227
	local children = nil -- 2228
	local dirs = Content:getDirs(path) -- 2229
	for _index_0 = 1, #dirs do -- 2230
		local dir = dirs[_index_0] -- 2230
		local dirPath = Path(path, dir) -- 2231
		if workspace then -- 2232
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2233
				goto _continue_0 -- 2234
			end -- 2233
			if isIDEWebViewProfilePath(dirPath) then -- 2235
				goto _continue_0 -- 2235
			end -- 2235
		elseif dir == ".git" or dir == ".godot" then -- 2236
			goto _continue_0 -- 2237
		end -- 2232
		if not children then -- 2238
			children = { } -- 2238
		end -- 2238
		if recursive then -- 2239
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2240
		else -- 2242
			children[#children + 1] = { -- 2243
				key = dirPath, -- 2243
				dir = true, -- 2244
				title = dir, -- 2245
				builtin = builtin, -- 2246
				isLeaf = false -- 2247
			} -- 2242
		end -- 2239
		::_continue_0:: -- 2231
	end -- 2230
	local files = Content:getFiles(path) -- 2249
	local names = { } -- 2250
	for _index_0 = 1, #files do -- 2251
		local file = files[_index_0] -- 2251
		if (".DS_Store" == file) then -- 2252
			goto _continue_1 -- 2253
		end -- 2252
		local ext = Path:getExt(file) -- 2254
		if not extentionLevels[ext] then -- 2255
			names[file] = "" -- 2256
			goto _continue_1 -- 2257
		end -- 2255
		local name = Path:getName(file) -- 2258
		ext = names[name] -- 2259
		if ext then -- 2259
			local lv1 -- 2260
			do -- 2260
				local _exp_0 = extentionLevels[ext] -- 2260
				if _exp_0 ~= nil then -- 2260
					lv1 = _exp_0 -- 2260
				else -- 2260
					lv1 = -1 -- 2260
				end -- 2260
			end -- 2260
			ext = Path:getExt(file) -- 2261
			local lv2 -- 2262
			do -- 2262
				local _exp_0 = extentionLevels[ext] -- 2262
				if _exp_0 ~= nil then -- 2262
					lv2 = _exp_0 -- 2262
				else -- 2262
					lv2 = -1 -- 2262
				end -- 2262
			end -- 2262
			if lv2 > lv1 then -- 2263
				names[name] = ext -- 2264
			elseif lv2 == lv1 then -- 2265
				names[name .. '.' .. ext] = "" -- 2266
			end -- 2263
		else -- 2268
			ext = Path:getExt(file) -- 2268
			if not extentionLevels[ext] then -- 2269
				names[file] = "" -- 2270
			else -- 2272
				names[name] = ext -- 2272
			end -- 2269
		end -- 2259
		::_continue_1:: -- 2252
	end -- 2251
	do -- 2273
		local _accum_0 = { } -- 2273
		local _len_0 = 1 -- 2273
		for name, ext in pairs(names) do -- 2273
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2273
			_len_0 = _len_0 + 1 -- 2273
		end -- 2273
		files = _accum_0 -- 2273
	end -- 2273
	for _index_0 = 1, #files do -- 2274
		local file = files[_index_0] -- 2274
		if not children then -- 2275
			children = { } -- 2275
		end -- 2275
		children[#children + 1] = { -- 2277
			key = Path(path, file), -- 2277
			dir = false, -- 2278
			title = file, -- 2279
			builtin = builtin -- 2280
		} -- 2276
	end -- 2274
	if children then -- 2282
		table.sort(children, function(a, b) -- 2283
			if a.dir == b.dir then -- 2284
				return a.title < b.title -- 2285
			else -- 2287
				return a.dir -- 2287
			end -- 2284
		end) -- 2283
	end -- 2282
	return { -- 2289
		key = path, -- 2289
		dir = true, -- 2290
		title = Path:getFilename(path), -- 2291
		builtin = builtin, -- 2292
		isLeaf = not children, -- 2293
		children = children -- 2294
	} -- 2288
end -- 2227
HttpServer:post("/agent/projects", function() -- 2299
	local root = Content.writablePath -- 2300
	local projects = { -- 2301
		{ -- 2301
			projectRoot = root, -- 2301
			title = Path:getFilename(root) -- 2301
		} -- 2301
	} -- 2301
	local visit -- 2302
	visit = function(node) -- 2302
		if node.key ~= root and node.dir then -- 2303
			local owner = getProjectRootFromPath(node.key, true) -- 2304
			if owner == node.key then -- 2305
				projects[#projects + 1] = { -- 2306
					projectRoot = owner, -- 2306
					title = node.title -- 2306
				} -- 2306
			end -- 2305
		end -- 2303
		local _list_0 = (node.children or { }) -- 2307
		for _index_0 = 1, #_list_0 do -- 2307
			local child = _list_0[_index_0] -- 2307
			if child.dir then -- 2308
				visit(child) -- 2308
			end -- 2308
		end -- 2307
	end -- 2302
	visit(visitAssets(root, true, nil, true)) -- 2309
	return { -- 2310
		success = true, -- 2310
		workingDirectory = root, -- 2310
		projects = projects -- 2310
	} -- 2310
end) -- 2299
HttpServer:post("/assets/children", function(req) -- 2312
	do -- 2313
		local _type_0 = type(req) -- 2313
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2313
		if _tab_0 then -- 2313
			local path -- 2313
			do -- 2313
				local _obj_0 = req.body -- 2313
				local _type_1 = type(_obj_0) -- 2313
				if "table" == _type_1 or "userdata" == _type_1 then -- 2313
					path = _obj_0.path -- 2313
				end -- 2313
			end -- 2313
			if path ~= nil then -- 2313
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2314
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2315
					return { -- 2315
						success = false -- 2315
					} -- 2315
				end -- 2315
				if workspace and isIDEWebViewProfilePath(path) then -- 2316
					return { -- 2316
						success = false -- 2316
					} -- 2316
				end -- 2316
				local node = visitAssets(path, workspace, builtin, false) -- 2317
				return { -- 2318
					success = true, -- 2318
					children = node.children or { } -- 2318
				} -- 2318
			end -- 2313
		end -- 2313
	end -- 2313
	return { -- 2312
		success = false -- 2312
	} -- 2312
end) -- 2312
HttpServer:post("/assets/files", function(req) -- 2320
	do -- 2321
		local _type_0 = type(req) -- 2321
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2321
		if _tab_0 then -- 2321
			local path -- 2321
			do -- 2321
				local _obj_0 = req.body -- 2321
				local _type_1 = type(_obj_0) -- 2321
				if "table" == _type_1 or "userdata" == _type_1 then -- 2321
					path = _obj_0.path -- 2321
				end -- 2321
			end -- 2321
			if path ~= nil then -- 2321
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2322
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2323
				if not (workspace or builtin) then -- 2324
					return { -- 2324
						success = false -- 2324
					} -- 2324
				end -- 2324
				if not (Content:exist(path) and Content:isdir(path)) then -- 2325
					return { -- 2325
						success = false -- 2325
					} -- 2325
				end -- 2325
				if workspace and isIDEWebViewProfilePath(path) then -- 2326
					return { -- 2326
						success = false -- 2326
					} -- 2326
				end -- 2326
				local globs = { -- 2327
					"**", -- 2327
					"!**/.DS_Store", -- 2327
					"!**/.godot/**" -- 2327
				} -- 2327
				if workspace then -- 2328
					globs = { -- 2330
						"**", -- 2330
						"!**/.DS_Store", -- 2330
						"!**/.upload/**", -- 2331
						"!**/.download/**", -- 2331
						"!**/.www/**", -- 2332
						"!**/.build/**", -- 2332
						"!**/.git/**", -- 2333
						"!**/.cache/**", -- 2333
						"!**/.godot/**", -- 2334
						"!**/node_modules/**" -- 2335
					} -- 2329
				end -- 2328
				local files -- 2337
				do -- 2337
					local _accum_0 = { } -- 2337
					local _len_0 = 1 -- 2337
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2337
					for _index_0 = 1, #_list_0 do -- 2337
						local file = _list_0[_index_0] -- 2337
						local fullPath = Path(path, file) -- 2338
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2339
							goto _continue_0 -- 2339
						end -- 2339
						_accum_0[_len_0] = fullPath -- 2340
						_len_0 = _len_0 + 1 -- 2338
						::_continue_0:: -- 2338
					end -- 2337
					files = _accum_0 -- 2337
				end -- 2337
				return { -- 2341
					success = true, -- 2341
					files = files -- 2341
				} -- 2341
			end -- 2321
		end -- 2321
	end -- 2321
	return { -- 2320
		success = false -- 2320
	} -- 2320
end) -- 2320
local _anon_func_6 = function(builtinChildren, workspace, zh) -- 2385
	local _tab_0 = { -- 2385
		{ -- 2386
			key = Path(Content.assetPath), -- 2386
			dir = true, -- 2387
			builtin = true, -- 2388
			title = zh and "内置资源" or "Built-in", -- 2389
			children = builtinChildren -- 2390
		} -- 2385
	} -- 2392
	local _obj_0 = workspace.children or { } -- 2392
	local _idx_0 = #_tab_0 + 1 -- 2392
	for _index_0 = 1, #_obj_0 do -- 2392
		local _value_0 = _obj_0[_index_0] -- 2392
		_tab_0[_idx_0] = _value_0 -- 2392
		_idx_0 = _idx_0 + 1 -- 2392
	end -- 2392
	return _tab_0 -- 2385
end -- 2385
HttpServer:post("/assets", function(req) -- 2343
	local Entry = require("Script.Dev.Entry") -- 2344
	local engineDev = Entry.getEngineDev() -- 2345
	local workspace -- 2346
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2346
		workspace = { } -- 2347
	else -- 2349
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2349
	end -- 2346
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2350
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2351
	readme.title = zh and "说明文档" or "Readme" -- 2352
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2353
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2354
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2355
	tools.title = zh and "开发工具" or "Tools" -- 2356
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2357
	font.title = zh and "字体" or "Font" -- 2358
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2359
	lib.title = zh and "程序库" or "Lib" -- 2360
	if engineDev then -- 2361
		local _list_0 = lib.children -- 2362
		for _index_0 = 1, #_list_0 do -- 2362
			local child = _list_0[_index_0] -- 2362
			if not (child.title == "Dora") then -- 2363
				goto _continue_0 -- 2363
			end -- 2363
			local title = zh and "zh-Hans" or "en" -- 2364
			do -- 2365
				local _accum_0 = { } -- 2365
				local _len_0 = 1 -- 2365
				local _list_1 = child.children -- 2365
				for _index_1 = 1, #_list_1 do -- 2365
					local c = _list_1[_index_1] -- 2365
					if c.title ~= title then -- 2365
						_accum_0[_len_0] = c -- 2365
						_len_0 = _len_0 + 1 -- 2365
					end -- 2365
				end -- 2365
				child.children = _accum_0 -- 2365
			end -- 2365
			break -- 2366
			::_continue_0:: -- 2363
		end -- 2362
	else -- 2368
		local _accum_0 = { } -- 2368
		local _len_0 = 1 -- 2368
		local _list_0 = lib.children -- 2368
		for _index_0 = 1, #_list_0 do -- 2368
			local child = _list_0[_index_0] -- 2368
			if child.title ~= "Dora" then -- 2368
				_accum_0[_len_0] = child -- 2368
				_len_0 = _len_0 + 1 -- 2368
			end -- 2368
		end -- 2368
		lib.children = _accum_0 -- 2368
	end -- 2361
	local builtinChildren = { -- 2369
		readme, -- 2369
		apiDoc, -- 2369
		tools, -- 2369
		font, -- 2369
		lib -- 2369
	} -- 2369
	if engineDev then -- 2370
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2371
		do -- 2372
			local _obj_0 = dev.children -- 2372
			_obj_0[#_obj_0 + 1] = { -- 2373
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2373
				dir = false, -- 2374
				builtin = true, -- 2375
				title = "init.yue" -- 2376
			} -- 2372
		end -- 2372
		builtinChildren[#builtinChildren + 1] = dev -- 2378
	end -- 2370
	return { -- 2380
		key = Content.writablePath, -- 2380
		dir = true, -- 2381
		root = true, -- 2382
		title = "Assets", -- 2383
		children = _anon_func_6(builtinChildren, workspace, zh) -- 2384
	} -- 2379
end) -- 2343
HttpServer:post("/entry/list", function(req) -- 2396
	local Entry = require("Script.Dev.Entry") -- 2397
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2398
	res.success = true -- 2399
	return res -- 2400
end) -- 2396
HttpServer:post("/run/status", function() -- 2402
	local Entry = require("Script.Dev.Entry") -- 2403
	return Entry.getCurrentEntryStatus() -- 2404
end) -- 2402
HttpServer:postSchedule("/run", function(req) -- 2406
	do -- 2407
		local _type_0 = type(req) -- 2407
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2407
		if _tab_0 then -- 2407
			local file -- 2407
			do -- 2407
				local _obj_0 = req.body -- 2407
				local _type_1 = type(_obj_0) -- 2407
				if "table" == _type_1 or "userdata" == _type_1 then -- 2407
					file = _obj_0.file -- 2407
				end -- 2407
			end -- 2407
			if file ~= nil then -- 2407
				if not (type(file) == "string" and file ~= "") then -- 2408
					return { -- 2408
						success = false -- 2408
					} -- 2408
				end -- 2408
				if not Content:isAbsolutePath(file) then -- 2409
					local devFile = Path(Content.writablePath, file) -- 2410
					if Content:exist(devFile) then -- 2411
						file = devFile -- 2411
					end -- 2411
				end -- 2409
				local asProj = req.body.asProj -- 2412
				local isDir = Content:exist(file) and Content:isdir(file) -- 2413
				if isDir and asProj == false then -- 2414
					return { -- 2414
						success = false -- 2414
					} -- 2414
				end -- 2414
				local Entry = require("Script.Dev.Entry") -- 2415
				local workDir -- 2416
				if asProj or (isDir and asProj == nil) then -- 2417
					local projectRoot = req.body.projectRoot -- 2418
					if isDir then -- 2419
						workDir = file -- 2420
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2421
						workDir = projectRoot -- 2422
					else -- 2424
						workDir = getProjectDirFromFile(file) -- 2424
					end -- 2419
					if not (workDir and isProjectRootDir(workDir)) then -- 2425
						return { -- 2425
							success = false, -- 2425
							err = "Project has no Dora init entry." -- 2425
						} -- 2425
					end -- 2425
					Entry.allClear() -- 2426
					local target = Path(workDir, "init") -- 2427
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2428
					local success, err = Entry.enterEntryAsync({ -- 2429
						entryName = "Project", -- 2429
						fileName = target, -- 2429
						workDir = workDir, -- 2429
						projectRoot = workDir, -- 2429
						runKind = "project" -- 2429
					}) -- 2429
					if success and not err and req.body.waitForFrame == true then -- 2430
						local RunTransition = require("Script.Dev.RunTransition") -- 2431
						success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2432
					end -- 2430
					return { -- 2433
						success = success, -- 2433
						target = Path:getName(workDir), -- 2433
						err = err -- 2433
					} -- 2433
				else -- 2435
					workDir = getProjectDirFromFile(file) -- 2435
					if not workDir and Path:getExt(file) == "wasm" then -- 2436
						local parent = Path:getPath(file) -- 2437
						if Content:exist(Path(parent, "wa.mod")) then -- 2438
							workDir = parent -- 2439
						end -- 2438
					end -- 2436
				end -- 2417
				Entry.allClear() -- 2440
				file = Path:replaceExt(file, "") -- 2441
				local entry = { -- 2443
					entryName = Path:getName(file), -- 2443
					fileName = file, -- 2444
					runKind = "file" -- 2445
				} -- 2442
				if workDir then -- 2446
					entry.workDir = workDir -- 2447
					entry.projectRoot = workDir -- 2448
				end -- 2446
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2449
				local success, err = Entry.enterEntryAsync(entry) -- 2450
				if success and not err and req.body.waitForFrame == true then -- 2451
					local RunTransition = require("Script.Dev.RunTransition") -- 2452
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2453
				end -- 2451
				return { -- 2454
					success = success, -- 2454
					err = err -- 2454
				} -- 2454
			end -- 2407
		end -- 2407
	end -- 2407
	return { -- 2406
		success = false -- 2406
	} -- 2406
end) -- 2406
local _anon_func_7 = function(result) -- 2496
	if result.success then -- 2496
		return nil -- 2496
	else -- 2496
		return "PREVIEW_FAILED" -- 2496
	end -- 2496
end -- 2496
HttpServer:postSchedule("/agent/preview", function(req) -- 2456
	local releaseAgent = AgentHost.acquire() -- 2457
	local _ <close> = setmetatable({ }, { -- 2458
		__close = function() -- 2458
			return releaseAgent() -- 2458
		end -- 2458
	}) -- 2458
	do -- 2459
		local _type_0 = type(req) -- 2459
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2459
		if _tab_0 then -- 2459
			local projectRoot -- 2459
			do -- 2459
				local _obj_0 = req.body -- 2459
				local _type_1 = type(_obj_0) -- 2459
				if "table" == _type_1 or "userdata" == _type_1 then -- 2459
					projectRoot = _obj_0.projectRoot -- 2459
				end -- 2459
			end -- 2459
			if projectRoot ~= nil then -- 2459
				if not getProjectSourceRoot(projectRoot) then -- 2460
					return { -- 2460
						success = false, -- 2460
						code = "INVALID_PROJECT", -- 2460
						message = "projectRoot must be an existing absolute directory" -- 2460
					} -- 2460
				end -- 2460
				local entryFile = req.body.entry or "init.lua" -- 2461
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2462
					return { -- 2462
						success = false, -- 2462
						code = "INVALID_ENTRY", -- 2462
						message = "entry must be a non-empty project-relative path" -- 2462
					} -- 2462
				end -- 2462
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2463
					0.5 -- 2463
				} -- 2463
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2464
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2465
					return { -- 2465
						success = false, -- 2465
						code = "INVALID_QUEUE_TIMEOUT", -- 2465
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2465
					} -- 2465
				end -- 2465
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2466
				local AgentOperation = require("Agent.Tool.Operation") -- 2467
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2468
				local requestId = AgentOperation.createOperationId() -- 2469
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2470
				if not enqueued.success then -- 2471
					return { -- 2471
						success = false, -- 2471
						code = "ENTRY_QUEUE_REJECTED", -- 2471
						message = enqueued.message -- 2471
					} -- 2471
				end -- 2471
				local queuedAt = App.runningTime -- 2472
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2473
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2474
						local state = agentEntryRunQueue:get(requestId) -- 2475
						agentEntryRunQueue:cancel(requestId) -- 2476
						return { -- 2478
							success = false, -- 2478
							code = "ENTRY_QUEUE_TIMEOUT", -- 2479
							message = "timed out waiting for the Dora entry runtime", -- 2480
							requestId = requestId, -- 2481
							queuePosition = state.position -- 2482
						} -- 2477
					end -- 2474
					sleep() -- 2483
				end -- 2473
				local queueWaitSeconds = App.runningTime - queuedAt -- 2484
				local _ <close> = setmetatable({ }, { -- 2485
					__close = function() -- 2485
						return agentEntryRunQueue:release(requestId) -- 2485
					end -- 2485
				}) -- 2485
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2486
				local Entry = require("Script.Dev.Entry") -- 2487
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2489
					workDir = projectRoot, -- 2489
					operationId = requestId, -- 2490
					print = function() end -- 2491
				}, Entry) -- 2488
				local result = preview({ -- 2493
					entry = entryFile, -- 2493
					captureAtSeconds = captureAtSeconds -- 2493
				}) -- 2493
				return { -- 2495
					success = result.success, -- 2495
					code = _anon_func_7(result), -- 2496
					message = result.message, -- 2497
					requestId = requestId, -- 2498
					queueWaitSeconds = queueWaitSeconds, -- 2499
					interruptedUserRun = result.interruptedUserRun, -- 2500
					files = result.files, -- 2501
					frames = result.frames -- 2502
				} -- 2494
			end -- 2459
		end -- 2459
	end -- 2459
	return { -- 2456
		success = false, -- 2456
		message = "invalid call" -- 2456
	} -- 2456
end) -- 2456
HttpServer:postSchedule("/agent/command", function(req) -- 2504
	local releaseAgent = AgentHost.acquire() -- 2505
	local _ <close> = setmetatable({ }, { -- 2506
		__close = function() -- 2506
			return releaseAgent() -- 2506
		end -- 2506
	}) -- 2506
	do -- 2507
		local _type_0 = type(req) -- 2507
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2507
		if _tab_0 then -- 2507
			local body = req.body -- 2507
			if body ~= nil then -- 2507
				local projectRoot = body.projectRoot -- 2508
				if not getProjectSourceRoot(projectRoot) then -- 2509
					return { -- 2509
						success = false, -- 2509
						code = "INVALID_PROJECT", -- 2509
						message = "projectRoot must be an existing absolute directory" -- 2509
					} -- 2509
				end -- 2509
				local AgentValidation = require("Agent.Tool.Validation") -- 2510
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2511
				if not validated.success then -- 2512
					return { -- 2512
						success = false, -- 2512
						code = "INVALID_COMMAND", -- 2512
						message = validated.message -- 2512
					} -- 2512
				end -- 2512
				local input = validated.value -- 2513
				local AgentCommand = require("Agent.Tool.Command") -- 2514
				local result = nil -- 2515
				local failure = nil -- 2516
				local promise = AgentCommand.executeCommand({ -- 2518
					workDir = projectRoot, -- 2518
					mode = input.mode, -- 2519
					code = input.code, -- 2520
					command = input.command, -- 2521
					cwd = input.cwd, -- 2522
					timeoutSeconds = input.timeoutSeconds -- 2523
				}) -- 2517
				promise:addCallbacks((function(_, value) -- 2524
					result = value -- 2524
				end), (function(_, err) -- 2524
					failure = tostring(err) -- 2524
				end)) -- 2524
				wait(function() -- 2525
					return result ~= nil or failure ~= nil -- 2525
				end) -- 2525
				if failure then -- 2526
					return { -- 2526
						success = false, -- 2526
						code = "COMMAND_BRIDGE_FAILED", -- 2526
						message = failure -- 2526
					} -- 2526
				end -- 2526
				if not result.success then -- 2527
					result.code = "COMMAND_FAILED" -- 2528
				end -- 2527
				return result -- 2529
			end -- 2507
		end -- 2507
	end -- 2507
	return { -- 2504
		success = false, -- 2504
		code = "INVALID_COMMAND", -- 2504
		message = "invalid call" -- 2504
	} -- 2504
end) -- 2504
HttpServer:postSchedule("/stop", function() -- 2531
	local Entry = require("Script.Dev.Entry") -- 2532
	return { -- 2533
		success = Entry.stop() -- 2533
	} -- 2533
end) -- 2531
local minifyAsync -- 2535
minifyAsync = function(sourcePath, minifyPath) -- 2535
	if not Content:exist(sourcePath) then -- 2536
		return -- 2536
	end -- 2536
	local Entry = require("Script.Dev.Entry") -- 2537
	local errors = { } -- 2538
	local files = Entry.getAllFiles(sourcePath, { -- 2539
		"lua" -- 2539
	}, true) -- 2539
	do -- 2540
		local _accum_0 = { } -- 2540
		local _len_0 = 1 -- 2540
		for _index_0 = 1, #files do -- 2540
			local file = files[_index_0] -- 2540
			if file:sub(1, 1) ~= '.' then -- 2540
				_accum_0[_len_0] = file -- 2540
				_len_0 = _len_0 + 1 -- 2540
			end -- 2540
		end -- 2540
		files = _accum_0 -- 2540
	end -- 2540
	local paths -- 2541
	do -- 2541
		local _tbl_0 = { } -- 2541
		for _index_0 = 1, #files do -- 2541
			local file = files[_index_0] -- 2541
			_tbl_0[Path:getPath(file)] = true -- 2541
		end -- 2541
		paths = _tbl_0 -- 2541
	end -- 2541
	for path in pairs(paths) do -- 2542
		Content:mkdir(Path(minifyPath, path)) -- 2542
	end -- 2542
	local _ <close> = setmetatable({ }, { -- 2543
		__close = function() -- 2543
			package.loaded["luaminify.FormatMini"] = nil -- 2544
			package.loaded["luaminify.ParseLua"] = nil -- 2545
			package.loaded["luaminify.Scope"] = nil -- 2546
			package.loaded["luaminify.Util"] = nil -- 2547
		end -- 2543
	}) -- 2543
	local FormatMini -- 2548
	do -- 2548
		local _obj_0 = require("luaminify") -- 2548
		FormatMini = _obj_0.FormatMini -- 2548
	end -- 2548
	local fileCount = #files -- 2549
	local count = 0 -- 2550
	for _index_0 = 1, #files do -- 2551
		local file = files[_index_0] -- 2551
		thread(function() -- 2552
			local _ <close> = setmetatable({ }, { -- 2553
				__close = function() -- 2553
					count = count + 1 -- 2553
				end -- 2553
			}) -- 2553
			local input = Path(sourcePath, file) -- 2554
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2555
			if Content:exist(input) then -- 2556
				local sourceCodes = Content:loadAsync(input) -- 2557
				local res, err = FormatMini(sourceCodes) -- 2558
				if res then -- 2559
					Content:saveAsync(output, res) -- 2560
					return print("Minify " .. tostring(file)) -- 2561
				else -- 2563
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2563
				end -- 2559
			else -- 2565
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2565
			end -- 2556
		end) -- 2552
		sleep() -- 2566
	end -- 2551
	wait(function() -- 2567
		return count == fileCount -- 2567
	end) -- 2567
	if #errors > 0 then -- 2568
		print(table.concat(errors, '\n')) -- 2569
	end -- 2568
	print("Obfuscation done.") -- 2570
	return files -- 2571
end -- 2535
local zipping = false -- 2573
HttpServer:postSchedule("/zip", function(req) -- 2574
	do -- 2575
		local _type_0 = type(req) -- 2575
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2575
		if _tab_0 then -- 2575
			local path -- 2575
			do -- 2575
				local _obj_0 = req.body -- 2575
				local _type_1 = type(_obj_0) -- 2575
				if "table" == _type_1 or "userdata" == _type_1 then -- 2575
					path = _obj_0.path -- 2575
				end -- 2575
			end -- 2575
			local zipFile -- 2575
			do -- 2575
				local _obj_0 = req.body -- 2575
				local _type_1 = type(_obj_0) -- 2575
				if "table" == _type_1 or "userdata" == _type_1 then -- 2575
					zipFile = _obj_0.zipFile -- 2575
				end -- 2575
			end -- 2575
			local obfuscated -- 2575
			do -- 2575
				local _obj_0 = req.body -- 2575
				local _type_1 = type(_obj_0) -- 2575
				if "table" == _type_1 or "userdata" == _type_1 then -- 2575
					obfuscated = _obj_0.obfuscated -- 2575
				end -- 2575
			end -- 2575
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2575
				if zipping then -- 2576
					goto failed -- 2576
				end -- 2576
				zipping = true -- 2577
				local _ <close> = setmetatable({ }, { -- 2578
					__close = function() -- 2578
						zipping = false -- 2578
					end -- 2578
				}) -- 2578
				if not Content:exist(path) then -- 2579
					goto failed -- 2579
				end -- 2579
				Content:mkdir(Path:getPath(zipFile)) -- 2580
				if obfuscated then -- 2581
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2582
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2583
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2584
					Content:remove(scriptPath) -- 2585
					Content:remove(obfuscatedPath) -- 2586
					Content:remove(tempPath) -- 2587
					Content:mkdir(scriptPath) -- 2588
					Content:mkdir(obfuscatedPath) -- 2589
					Content:mkdir(tempPath) -- 2590
					if not Content:copyAsync(path, tempPath) then -- 2591
						goto failed -- 2591
					end -- 2591
					local Entry = require("Script.Dev.Entry") -- 2592
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2593
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2594
						"tl", -- 2594
						"yue", -- 2594
						"lua", -- 2594
						"ts", -- 2594
						"tsx", -- 2594
						"vs", -- 2594
						"bl", -- 2594
						"xml", -- 2594
						"wa", -- 2594
						"mod" -- 2594
					}, true) -- 2594
					for _index_0 = 1, #scriptFiles do -- 2595
						local file = scriptFiles[_index_0] -- 2595
						Content:remove(Path(tempPath, file)) -- 2596
					end -- 2595
					for _index_0 = 1, #luaFiles do -- 2597
						local file = luaFiles[_index_0] -- 2597
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2598
					end -- 2597
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2599
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2600
					end) then -- 2599
						goto failed -- 2599
					end -- 2599
					return { -- 2601
						success = true -- 2601
					} -- 2601
				else -- 2603
					return { -- 2603
						success = Content:zipAsync(path, zipFile, function(file) -- 2603
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2604
						end) -- 2603
					} -- 2603
				end -- 2581
			end -- 2575
		end -- 2575
	end -- 2575
	::failed:: -- 2605
	return { -- 2574
		success = false -- 2574
	} -- 2574
end) -- 2574
HttpServer:postSchedule("/unzip", function(req) -- 2607
	do -- 2608
		local _type_0 = type(req) -- 2608
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2608
		if _tab_0 then -- 2608
			local zipFile -- 2608
			do -- 2608
				local _obj_0 = req.body -- 2608
				local _type_1 = type(_obj_0) -- 2608
				if "table" == _type_1 or "userdata" == _type_1 then -- 2608
					zipFile = _obj_0.zipFile -- 2608
				end -- 2608
			end -- 2608
			local path -- 2608
			do -- 2608
				local _obj_0 = req.body -- 2608
				local _type_1 = type(_obj_0) -- 2608
				if "table" == _type_1 or "userdata" == _type_1 then -- 2608
					path = _obj_0.path -- 2608
				end -- 2608
			end -- 2608
			if zipFile ~= nil and path ~= nil then -- 2608
				return { -- 2609
					success = Content:unzipAsync(zipFile, path, function(file) -- 2609
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2610
					end) -- 2609
				} -- 2609
			end -- 2608
		end -- 2608
	end -- 2608
	return { -- 2607
		success = false -- 2607
	} -- 2607
end) -- 2607
HttpServer:post("/editing-info", function(req) -- 2612
	local Entry = require("Script.Dev.Entry") -- 2613
	local config = Entry.getConfig() -- 2614
	local _type_0 = type(req) -- 2615
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2615
	local _match_0 = false -- 2615
	if _tab_0 then -- 2615
		local editingInfo -- 2615
		do -- 2615
			local _obj_0 = req.body -- 2615
			local _type_1 = type(_obj_0) -- 2615
			if "table" == _type_1 or "userdata" == _type_1 then -- 2615
				editingInfo = _obj_0.editingInfo -- 2615
			end -- 2615
		end -- 2615
		if editingInfo ~= nil then -- 2615
			_match_0 = true -- 2615
			config.editingInfo = editingInfo -- 2616
			return { -- 2617
				success = true -- 2617
			} -- 2617
		end -- 2615
	end -- 2615
	if not _match_0 then -- 2615
		if not (config.editingInfo ~= nil) then -- 2619
			local folder -- 2620
			if App.locale:match('^zh') then -- 2620
				folder = 'zh-Hans' -- 2620
			else -- 2620
				folder = 'en' -- 2620
			end -- 2620
			config.editingInfo = json.encode({ -- 2622
				index = 0, -- 2622
				files = { -- 2624
					{ -- 2625
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2625
						title = "welcome.md" -- 2626
					} -- 2624
				} -- 2623
			}) -- 2621
		end -- 2619
		return { -- 2630
			success = true, -- 2630
			editingInfo = config.editingInfo -- 2630
		} -- 2630
	end -- 2615
end) -- 2612
HttpServer:post("/command", function(req) -- 2632
	do -- 2633
		local _type_0 = type(req) -- 2633
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2633
		if _tab_0 then -- 2633
			local code -- 2633
			do -- 2633
				local _obj_0 = req.body -- 2633
				local _type_1 = type(_obj_0) -- 2633
				if "table" == _type_1 or "userdata" == _type_1 then -- 2633
					code = _obj_0.code -- 2633
				end -- 2633
			end -- 2633
			local log -- 2633
			do -- 2633
				local _obj_0 = req.body -- 2633
				local _type_1 = type(_obj_0) -- 2633
				if "table" == _type_1 or "userdata" == _type_1 then -- 2633
					log = _obj_0.log -- 2633
				end -- 2633
			end -- 2633
			if code ~= nil and log ~= nil then -- 2633
				emit("AppCommand", code, log) -- 2634
				return { -- 2635
					success = true -- 2635
				} -- 2635
			end -- 2633
		end -- 2633
	end -- 2633
	return { -- 2632
		success = false -- 2632
	} -- 2632
end) -- 2632
HttpServer:post("/log/save", function() -- 2637
	local folder = ".download" -- 2638
	local fullLogFile = "dora_full_logs.txt" -- 2639
	local fullFolder = Path(Content.writablePath, folder) -- 2640
	Content:mkdir(fullFolder) -- 2641
	local logPath = Path(fullFolder, fullLogFile) -- 2642
	if App:saveLog(logPath) then -- 2643
		return { -- 2644
			success = true, -- 2644
			path = Path(folder, fullLogFile) -- 2644
		} -- 2644
	end -- 2643
	return { -- 2637
		success = false -- 2637
	} -- 2637
end) -- 2637
local tailLines -- 2646
tailLines = function(text, count) -- 2646
	local lines = { } -- 2647
	text = text:gsub("\r\n", "\n") -- 2648
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2649
		lines[#lines + 1] = line -- 2650
	end -- 2649
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2651
		table.remove(lines) -- 2652
	end -- 2651
	local start = math.max(1, #lines - count + 1) -- 2653
	local out = { } -- 2654
	for i = start, #lines do -- 2655
		out[#out + 1] = lines[i] -- 2656
	end -- 2655
	return table.concat(out, "\n") -- 2657
end -- 2646
HttpServer:post("/log", function(req) -- 2659
	local count = 100 -- 2660
	if req and req.body and req.body.count ~= nil then -- 2661
		count = req.body.count -- 2662
	end -- 2661
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2663
		return { -- 2664
			success = false, -- 2664
			message = "count must be a positive integer" -- 2664
		} -- 2664
	end -- 2663
	local folder = ".download" -- 2665
	local fullLogFile = "dora_full_logs.txt" -- 2666
	local fullFolder = Path(Content.writablePath, folder) -- 2667
	Content:mkdir(fullFolder) -- 2668
	local logPath = Path(fullFolder, fullLogFile) -- 2669
	if App:saveLog(logPath) then -- 2670
		local text = Content:load(logPath) -- 2671
		if text then -- 2672
			return { -- 2673
				success = true, -- 2673
				log = tailLines(text, count) -- 2673
			} -- 2673
		else -- 2675
			return { -- 2675
				success = false, -- 2675
				message = "failed to read log" -- 2675
			} -- 2675
		end -- 2672
	else -- 2677
		return { -- 2677
			success = false, -- 2677
			message = "failed to save log" -- 2677
		} -- 2677
	end -- 2670
	return { -- 2659
		success = false -- 2659
	} -- 2659
end) -- 2659
HttpServer:post("/yarn/check", function(req) -- 2679
	local yarncompile = require("yarncompile") -- 2680
	do -- 2681
		local _type_0 = type(req) -- 2681
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2681
		if _tab_0 then -- 2681
			local code -- 2681
			do -- 2681
				local _obj_0 = req.body -- 2681
				local _type_1 = type(_obj_0) -- 2681
				if "table" == _type_1 or "userdata" == _type_1 then -- 2681
					code = _obj_0.code -- 2681
				end -- 2681
			end -- 2681
			if code ~= nil then -- 2681
				local jsonObject = json.decode(code) -- 2682
				if jsonObject then -- 2682
					local errors = { } -- 2683
					local _list_0 = jsonObject.nodes -- 2684
					for _index_0 = 1, #_list_0 do -- 2684
						local node = _list_0[_index_0] -- 2684
						local title, body = node.title, node.body -- 2685
						local luaCode, err = yarncompile(body) -- 2686
						if not luaCode then -- 2686
							errors[#errors + 1] = title .. ":" .. err -- 2687
						end -- 2686
					end -- 2684
					return { -- 2688
						success = true, -- 2688
						syntaxError = table.concat(errors, "\n\n") -- 2688
					} -- 2688
				end -- 2682
			end -- 2681
		end -- 2681
	end -- 2681
	return { -- 2679
		success = false -- 2679
	} -- 2679
end) -- 2679
HttpServer:post("/yarn/check-file", function(req) -- 2690
	local yarncompile = require("yarncompile") -- 2691
	do -- 2692
		local _type_0 = type(req) -- 2692
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2692
		if _tab_0 then -- 2692
			local code -- 2692
			do -- 2692
				local _obj_0 = req.body -- 2692
				local _type_1 = type(_obj_0) -- 2692
				if "table" == _type_1 or "userdata" == _type_1 then -- 2692
					code = _obj_0.code -- 2692
				end -- 2692
			end -- 2692
			if code ~= nil then -- 2692
				local res, _, err = yarncompile(code, true) -- 2693
				if not res then -- 2693
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2694
					return { -- 2695
						success = false, -- 2695
						message = message, -- 2695
						line = line, -- 2695
						column = column, -- 2695
						node = node -- 2695
					} -- 2695
				end -- 2693
			end -- 2692
		end -- 2692
	end -- 2692
	return { -- 2690
		success = true -- 2690
	} -- 2690
end) -- 2690
getWaProjectDirFromFile = function(file) -- 2697
	local current -- 2698
	if Content:isdir(file) then -- 2698
		current = file -- 2698
	else -- 2698
		current = Path:getPath(file) -- 2698
	end -- 2698
	if current == "" then -- 2699
		return nil -- 2699
	end -- 2699
	repeat -- 2700
		local modPath = Path(current, "wa.mod") -- 2701
		if Content:exist(modPath) then -- 2702
			return current, modPath -- 2703
		end -- 2702
		local parent = Path:getPath(current) -- 2704
		if parent == "" or parent == current then -- 2705
			break -- 2705
		end -- 2705
		current = parent -- 2706
	until false -- 2700
	return nil -- 2708
end -- 2697
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2710
	do -- 2711
		local _type_0 = type(req) -- 2711
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2711
		if _tab_0 then -- 2711
			local path -- 2711
			do -- 2711
				local _obj_0 = req.body -- 2711
				local _type_1 = type(_obj_0) -- 2711
				if "table" == _type_1 or "userdata" == _type_1 then -- 2711
					path = _obj_0.path -- 2711
				end -- 2711
			end -- 2711
			if path ~= nil then -- 2711
				local projDir = getWaProjectDirFromFile(path) -- 2712
				if projDir then -- 2712
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2713
					if not Content:exist(sourceDoraPath) then -- 2714
						return { -- 2715
							success = false, -- 2715
							message = "missing dora template" -- 2715
						} -- 2715
					end -- 2714
					local targetVendorPath = Path(projDir, "vendor") -- 2716
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2717
					if not Content:exist(targetVendorPath) then -- 2718
						if not Content:mkdir(targetVendorPath) then -- 2719
							return { -- 2720
								success = false, -- 2720
								message = "failed to create vendor folder" -- 2720
							} -- 2720
						end -- 2719
					elseif not Content:isdir(targetVendorPath) then -- 2721
						return { -- 2722
							success = false, -- 2722
							message = "vendor path is not a folder" -- 2722
						} -- 2722
					end -- 2718
					if Content:exist(targetDoraPath) then -- 2723
						if not Content:remove(targetDoraPath) then -- 2724
							return { -- 2725
								success = false, -- 2725
								message = "failed to remove old dora" -- 2725
							} -- 2725
						end -- 2724
					end -- 2723
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2726
						return { -- 2727
							success = false, -- 2727
							message = "failed to copy dora" -- 2727
						} -- 2727
					end -- 2726
					return { -- 2728
						success = true -- 2728
					} -- 2728
				else -- 2730
					return { -- 2730
						success = false, -- 2730
						message = 'Wa file needs a project' -- 2730
					} -- 2730
				end -- 2712
			end -- 2711
		end -- 2711
	end -- 2711
	return { -- 2710
		success = false, -- 2710
		message = "invalid call" -- 2710
	} -- 2710
end) -- 2710
HttpServer:postSchedule("/wa/build", function(req) -- 2732
	do -- 2733
		local _type_0 = type(req) -- 2733
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2733
		if _tab_0 then -- 2733
			local path -- 2733
			do -- 2733
				local _obj_0 = req.body -- 2733
				local _type_1 = type(_obj_0) -- 2733
				if "table" == _type_1 or "userdata" == _type_1 then -- 2733
					path = _obj_0.path -- 2733
				end -- 2733
			end -- 2733
			if path ~= nil then -- 2733
				local projDir = getWaProjectDirFromFile(path) -- 2734
				if projDir then -- 2734
					local message = Wasm:buildWaAsync(projDir) -- 2735
					if message == "" then -- 2736
						return { -- 2737
							success = true -- 2737
						} -- 2737
					else -- 2739
						return { -- 2739
							success = false, -- 2739
							message = message -- 2739
						} -- 2739
					end -- 2736
				else -- 2741
					return { -- 2741
						success = false, -- 2741
						message = 'Wa file needs a project' -- 2741
					} -- 2741
				end -- 2734
			end -- 2733
		end -- 2733
	end -- 2733
	return { -- 2742
		success = false, -- 2742
		message = 'failed to build' -- 2742
	} -- 2742
end) -- 2732
HttpServer:postSchedule("/wa/format", function(req) -- 2744
	do -- 2745
		local _type_0 = type(req) -- 2745
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2745
		if _tab_0 then -- 2745
			local file -- 2745
			do -- 2745
				local _obj_0 = req.body -- 2745
				local _type_1 = type(_obj_0) -- 2745
				if "table" == _type_1 or "userdata" == _type_1 then -- 2745
					file = _obj_0.file -- 2745
				end -- 2745
			end -- 2745
			if file ~= nil then -- 2745
				local code = Wasm:formatWaAsync(file) -- 2746
				if code == "" then -- 2747
					return { -- 2748
						success = false -- 2748
					} -- 2748
				else -- 2750
					return { -- 2750
						success = true, -- 2750
						code = code -- 2750
					} -- 2750
				end -- 2747
			end -- 2745
		end -- 2745
	end -- 2745
	return { -- 2751
		success = false -- 2751
	} -- 2751
end) -- 2744
HttpServer:postSchedule("/wa/create", function(req) -- 2753
	do -- 2754
		local _type_0 = type(req) -- 2754
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2754
		if _tab_0 then -- 2754
			local path -- 2754
			do -- 2754
				local _obj_0 = req.body -- 2754
				local _type_1 = type(_obj_0) -- 2754
				if "table" == _type_1 or "userdata" == _type_1 then -- 2754
					path = _obj_0.path -- 2754
				end -- 2754
			end -- 2754
			if path ~= nil then -- 2754
				if not Content:exist(Path:getPath(path)) then -- 2755
					return { -- 2756
						success = false, -- 2756
						message = "target path not existed" -- 2756
					} -- 2756
				end -- 2755
				if Content:exist(path) then -- 2757
					return { -- 2758
						success = false, -- 2758
						message = "target project folder existed" -- 2758
					} -- 2758
				end -- 2757
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2759
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2760
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2761
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2762
					return { -- 2765
						success = false, -- 2765
						message = "missing template project" -- 2765
					} -- 2765
				end -- 2762
				if not Content:mkdir(path) then -- 2766
					return { -- 2767
						success = false, -- 2767
						message = "failed to create project folder" -- 2767
					} -- 2767
				end -- 2766
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2768
					Content:remove(path) -- 2769
					return { -- 2770
						success = false, -- 2770
						message = "failed to copy template" -- 2770
					} -- 2770
				end -- 2768
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2771
					Content:remove(path) -- 2772
					return { -- 2773
						success = false, -- 2773
						message = "failed to copy template" -- 2773
					} -- 2773
				end -- 2771
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2774
					Content:remove(path) -- 2775
					return { -- 2776
						success = false, -- 2776
						message = "failed to copy template" -- 2776
					} -- 2776
				end -- 2774
				return { -- 2777
					success = true -- 2777
				} -- 2777
			end -- 2754
		end -- 2754
	end -- 2754
	return { -- 2753
		success = false, -- 2753
		message = "invalid call" -- 2753
	} -- 2753
end) -- 2753
local tsSnapshotGlobs = { -- 2780
	"**/*.ts", -- 2780
	"**/*.tsx", -- 2781
	"**/*.lua", -- 2782
	"!**/.*/**", -- 2783
	"!**/node_modules/**", -- 2784
	"!**/CMakeFiles/**" -- 2785
} -- 2779
local luaRuntimeModules -- 2787
do -- 2787
	local modules = { } -- 2788
	for name in pairs(_compilerRuntimeModules or { }) do -- 2789
		modules[#modules + 1] = name -- 2790
	end -- 2789
	local _list_0 = (_loveCompilerModules and _loveCompilerModules() or { }) -- 2791
	for _index_0 = 1, #_list_0 do -- 2791
		local name = _list_0[_index_0] -- 2791
		modules[#modules + 1] = name -- 2792
	end -- 2791
	table.sort(modules) -- 2793
	luaRuntimeModules = modules -- 2794
end -- 2787
HttpServer:post("/ts/runtime-modules", function() -- 2796
	return { -- 2796
		success = true, -- 2796
		luaRuntimeModules = luaRuntimeModules, -- 2796
		assetPath = Content.assetPath -- 2796
	} -- 2796
end) -- 2796
local compilerDeclarationRoot -- 2798
compilerDeclarationRoot = function() -- 2798
	local locale -- 2799
	if App.locale:match('^zh') then -- 2799
		locale = 'zh-Hans' -- 2799
	else -- 2799
		locale = 'en' -- 2799
	end -- 2799
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2800
end -- 2798
local compilerDefaultLib -- 2802
compilerDefaultLib = function() -- 2802
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2802
end -- 2802
local _anon_func_8 = function(file) -- 2839
	local _val_0 = Path:getExt(file) -- 2839
	return "ts" == _val_0 or "tsx" == _val_0 -- 2839
end -- 2839
local collectTSVirtualFiles -- 2804
collectTSVirtualFiles = function(sourceRoot) -- 2804
	local files = { } -- 2805
	local seen = { } -- 2806
	local loaded = { } -- 2807
	local sliceStarted = App.runningTime -- 2810
	local addFile -- 2811
	addFile = function(file, moduleName, virtualFile) -- 2811
		if moduleName == nil then -- 2811
			moduleName = nil -- 2811
		end -- 2811
		if virtualFile == nil then -- 2811
			virtualFile = nil -- 2811
		end -- 2811
		local targetFile = virtualFile or file -- 2812
		do -- 2813
			local entry = seen[targetFile] -- 2813
			if entry then -- 2813
				if moduleName and moduleName ~= "" then -- 2814
					entry.moduleName = moduleName -- 2814
				end -- 2814
				return -- 2815
			end -- 2813
		end -- 2813
		if App.runningTime - sliceStarted >= 0.004 then -- 2816
			sleep() -- 2817
			sliceStarted = App.runningTime -- 2818
		end -- 2816
		if loaded[file] == nil then -- 2819
			loaded[file] = Content:load(file) or false -- 2820
		end -- 2819
		local content = loaded[file] -- 2821
		if content then -- 2821
			local entry = { -- 2822
				file = targetFile, -- 2822
				content = content -- 2822
			} -- 2822
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2823
				entry.sourcePath = file -- 2823
			end -- 2823
			if moduleName and moduleName ~= "" then -- 2824
				entry.moduleName = moduleName -- 2824
			end -- 2824
			seen[targetFile] = entry -- 2825
			files[#files + 1] = entry -- 2826
		end -- 2821
	end -- 2811
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2827
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2828
		local builtinPrefix -- 2830
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2830
			builtinPrefix = "Script/" -- 2831
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2832
			builtinPrefix = "" -- 2833
		else -- 2835
			builtinPrefix = nil -- 2835
		end -- 2830
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2836
		for _index_0 = 1, #_list_0 do -- 2836
			local subFile = _list_0[_index_0] -- 2836
			local file = Path(sourceRoot, subFile) -- 2837
			local moduleName = nil -- 2838
			if builtinPrefix and _anon_func_8(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2839
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2840
				if relative then -- 2840
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2841
				end -- 2840
			end -- 2839
			addFile(file, moduleName) -- 2842
		end -- 2836
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2843
		if Content:isdir(libraryRoot) then -- 2844
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2845
			for _index_0 = 1, #_list_1 do -- 2845
				local subFile = _list_1[_index_0] -- 2845
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2846
			end -- 2845
		end -- 2844
	end -- 2827
	local _list_0 = { -- 2847
		"Dev", -- 2847
		"Tools" -- 2847
	} -- 2847
	for _index_0 = 1, #_list_0 do -- 2847
		local namespace = _list_0[_index_0] -- 2847
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2848
		if Content:isdir(builtinRoot) then -- 2849
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2850
			for _index_1 = 1, #_list_1 do -- 2850
				local subFile = _list_1[_index_1] -- 2850
				local file = Path(builtinRoot, subFile) -- 2851
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2852
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2853
			end -- 2850
		end -- 2849
	end -- 2847
	local declarationRoot = compilerDeclarationRoot() -- 2854
	local _list_1 = Content:getFiles(declarationRoot) -- 2855
	for _index_0 = 1, #_list_1 do -- 2855
		local file = _list_1[_index_0] -- 2855
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2856
			local fullPath = Path(declarationRoot, file) -- 2857
			local moduleName = Path:getName(Path:getName(file)) -- 2858
			addFile(fullPath, moduleName) -- 2859
		end -- 2856
	end -- 2855
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2860
	local lualibBundleTarget -- 2861
	if sourceRoot then -- 2861
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2861
	else -- 2861
		lualibBundleTarget = "lualib_bundle.lua" -- 2861
	end -- 2861
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2862
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2863
	local _list_2 = Content:getFiles(lualibRoot) -- 2864
	for _index_0 = 1, #_list_2 do -- 2864
		local file = _list_2[_index_0] -- 2864
		if Path:getExt(file) == "lua" then -- 2865
			local virtualFile -- 2866
			if sourceRoot then -- 2866
				virtualFile = Path(sourceRoot, "lualib", file) -- 2866
			else -- 2866
				virtualFile = Path("lualib", file) -- 2866
			end -- 2866
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2867
		end -- 2865
	end -- 2864
	return files -- 2868
end -- 2804
local supportsCompilerWebView -- 2870
supportsCompilerWebView = function() -- 2870
	local _val_0 = App.platform -- 2870
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2870
end -- 2870
local projectCompilerScriptRoot -- 2871
projectCompilerScriptRoot = function(sourceRoot) -- 2871
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2872
		return nil -- 2872
	end -- 2872
	return GetProjectScriptRoot(sourceRoot) -- 2873
end -- 2871
local _anon_func_9 = function(file) -- 2877
	local _val_0 = Path:getExt(file) -- 2877
	return "ts" == _val_0 or "tsx" == _val_0 -- 2877
end -- 2877
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2875
	do -- 2876
		local _type_0 = type(req) -- 2876
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2876
		if _tab_0 then -- 2876
			local file -- 2876
			do -- 2876
				local _obj_0 = req.body -- 2876
				local _type_1 = type(_obj_0) -- 2876
				if "table" == _type_1 or "userdata" == _type_1 then -- 2876
					file = _obj_0.file -- 2876
				end -- 2876
			end -- 2876
			if file ~= nil then -- 2876
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_9(file)) then -- 2877
					return invalidArguments -- 2877
				end -- 2877
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2878
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2879
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2880
					return invalidArguments -- 2880
				end -- 2880
				return { -- 2882
					success = true, -- 2882
					projectRoot = snapshotRoot, -- 2883
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2884
					files = collectTSVirtualFiles(snapshotRoot), -- 2885
					luaRuntimeModules = luaRuntimeModules, -- 2886
					assetPath = Content.assetPath, -- 2887
					defaultLibFileName = compilerDefaultLib() -- 2888
				} -- 2881
			end -- 2876
		end -- 2876
	end -- 2876
	return invalidArguments -- 2875
end) -- 2875
local webIDECompilerReady = false -- 2890
local webIDEConnectionGeneration = 0 -- 2891
local tsProbeId = 0 -- 2892
local probeWebIDECompiler -- 2894
probeWebIDECompiler = function(isCancelled) -- 2894
	if HttpServer.wsConnectionCount == 0 then -- 2895
		return false -- 2895
	end -- 2895
	tsProbeId = tsProbeId + 1 -- 2896
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2897
	local generation = webIDEConnectionGeneration -- 2898
	local done, ready = false, false -- 2899
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2900
	local listener = Node() -- 2901
	listener:gslot("AppWS", function(event) -- 2902
		if event.type == "Receive" then -- 2903
			local res = json.decode(event.msg) -- 2904
			if res then -- 2904
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2905
					responses = responses + 1 -- 2906
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2907
					done = ready or responses >= expectedResponses -- 2908
				end -- 2905
			end -- 2904
		end -- 2903
	end) -- 2902
	emit("AppWS", "Send", json.encode({ -- 2909
		name = "TranspileTSProbe", -- 2909
		id = requestId -- 2909
	})) -- 2909
	local deadline = App.runningTime + 5 -- 2910
	wait(function() -- 2911
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2911
	end) -- 2911
	listener:removeFromParent() -- 2912
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2913
	if generation == webIDEConnectionGeneration then -- 2914
		webIDECompilerReady = ready -- 2914
	end -- 2914
	return ready -- 2915
end -- 2894
local compilerConnectionListener = Node() -- 2917
compilerConnectionListener:addTo(Director.systemUI) -- 2919
local _anon_func_10 = function(event) -- 2921
	local _val_0 = event.type -- 2921
	return "Open" == _val_0 or "Close" == _val_0 -- 2921
end -- 2921
compilerConnectionListener:gslot("AppWS", function(event) -- 2920
	if _anon_func_10(event) then -- 2921
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2922
		webIDECompilerReady = false -- 2923
		if HttpServer.wsConnectionCount > 0 then -- 2924
			return thread(function() -- 2925
				return probeWebIDECompiler() -- 2925
			end) -- 2925
		end -- 2924
	end -- 2921
end) -- 2920
local _anon_func_11 = function(res) -- 2993
	if res.success then -- 2993
		return "tool" -- 2993
	else -- 2993
		return res.failureKind -- 2993
	end -- 2993
end -- 2993
local transpileTSFileWithWebIDE -- 2927
do -- 2927
	local tsBuildRequestId = 0 -- 2928
	local webIDECompilerJobs = { } -- 2929
	local snapshotIds = setmetatable({ }, { -- 2930
		__mode = "k" -- 2930
	}) -- 2930
	local previousSnapshot = nil -- 2931
	local packFiles -- 2932
	packFiles = function(files, base) -- 2932
		local contents, contentIds, entries = { }, { }, { } -- 2933
		for _index_0 = 1, #files do -- 2934
			local entry = files[_index_0] -- 2934
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2935
			if base and base[file] == content then -- 2936
				entries[#entries + 1] = { -- 2937
					file = file, -- 2937
					moduleName = moduleName, -- 2937
					sourcePath = sourcePath, -- 2937
					unchanged = true -- 2937
				} -- 2937
				goto _continue_0 -- 2938
			end -- 2936
			local index = contentIds[content] -- 2939
			if not index then -- 2940
				index = #contents + 1 -- 2941
				contents[index] = content -- 2942
				contentIds[content] = index -- 2943
			end -- 2940
			entries[#entries + 1] = { -- 2944
				file = file, -- 2944
				moduleName = moduleName, -- 2944
				sourcePath = sourcePath, -- 2944
				index = index -- 2944
			} -- 2944
			::_continue_0:: -- 2935
		end -- 2934
		return { -- 2945
			contents = contents, -- 2945
			entries = entries -- 2945
		} -- 2945
	end -- 2932
	HttpServer:post("/ts/compiler-job", function(req) -- 2947
		do -- 2948
			local _type_0 = type(req) -- 2948
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2948
			if _tab_0 then -- 2948
				local id -- 2948
				do -- 2948
					local _obj_0 = req.body -- 2948
					local _type_1 = type(_obj_0) -- 2948
					if "table" == _type_1 or "userdata" == _type_1 then -- 2948
						id = _obj_0.id -- 2948
					end -- 2948
				end -- 2948
				if id ~= nil then -- 2948
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2949
					if job then -- 2949
						if not (req.body.packed == true) then -- 2950
							return job -- 2950
						end -- 2950
						local response = { } -- 2951
						for key, value in pairs(job) do -- 2952
							if not (key == "files") then -- 2953
								response[key] = value -- 2953
							end -- 2953
						end -- 2952
						local base = nil -- 2954
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2955
							base = previousSnapshot -- 2956
						end -- 2955
						response.packedFiles = packFiles(job.files, base and base.files) -- 2957
						response.packedFiles.baseId = base and base.id -- 2958
						local byPath = { } -- 2959
						local _list_0 = job.files -- 2960
						for _index_0 = 1, #_list_0 do -- 2960
							local entry = _list_0[_index_0] -- 2960
							byPath[entry.file] = entry.content -- 2961
						end -- 2960
						previousSnapshot = { -- 2962
							id = snapshotIds[job.files], -- 2962
							root = job.projectRoot, -- 2962
							files = byPath -- 2962
						} -- 2962
						return response -- 2963
					end -- 2949
				end -- 2948
			end -- 2948
		end -- 2948
		return { -- 2947
			success = false, -- 2947
			message = "TypeScript compiler job expired" -- 2947
		} -- 2947
	end) -- 2947
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2964
		if not probeWebIDECompiler(isCancelled) then -- 2965
			if isCancelled and isCancelled() then -- 2966
				return { -- 2967
					success = false, -- 2967
					file = file, -- 2967
					message = "build canceled", -- 2967
					interrupted = true -- 2967
				} -- 2967
			end -- 2966
			return { -- 2968
				success = false, -- 2968
				file = file, -- 2968
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2968
				failureKind = "tool" -- 2968
			} -- 2968
		end -- 2965
		tsBuildRequestId = tsBuildRequestId + 1 -- 2969
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2970
		snapshotIds[files] = snapshotIds[files] or requestId -- 2971
		local done = false -- 2972
		local result = nil -- 2973
		local phase = "receiving the source snapshot" -- 2974
		local deadline = App.runningTime + 90 -- 2975
		webIDECompilerJobs[requestId] = { -- 2976
			success = true, -- 2976
			file = file, -- 2976
			content = content, -- 2976
			projectRoot = sourceRoot, -- 2976
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2976
			files = files, -- 2976
			luaRuntimeModules = luaRuntimeModules, -- 2976
			assetPath = Content.assetPath, -- 2976
			defaultLibFileName = compilerDefaultLib() -- 2976
		} -- 2976
		local _ <close> = setmetatable({ }, { -- 2977
			__close = function() -- 2977
				webIDECompilerJobs[requestId] = nil -- 2977
			end -- 2977
		}) -- 2977
		local listener = Node() -- 2978
		listener:gslot("AppWS", function(event) -- 2979
			if event.type == "Receive" then -- 2980
				local res = json.decode(event.msg) -- 2981
				if res then -- 2981
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2982
						phase = "compiling TypeScript" -- 2983
						deadline = App.runningTime + 30 -- 2984
					end -- 2982
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 2985
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2986
							local luaFile = Path:replaceExt(file, "lua") -- 2987
							if Content:save(luaFile, res.luaCode) then -- 2988
								result = { -- 2989
									success = true, -- 2989
									file = file -- 2989
								} -- 2989
							else -- 2991
								result = { -- 2991
									success = false, -- 2991
									file = file, -- 2991
									message = "failed to save " .. tostring(luaFile) -- 2991
								} -- 2991
							end -- 2988
						else -- 2993
							result = { -- 2993
								success = false, -- 2993
								file = file, -- 2993
								message = res.message or "Compiler returned no Lua output", -- 2993
								failureKind = _anon_func_11(res) -- 2993
							} -- 2993
						end -- 2986
						done = true -- 2994
					end -- 2985
				end -- 2981
			end -- 2980
		end) -- 2979
		emit("AppWS", "Send", json.encode({ -- 2995
			name = "TranspileTS", -- 2995
			id = requestId, -- 2995
			snapshotViaHttp = true, -- 2995
			snapshotId = snapshotIds[files], -- 2995
			file = file -- 2995
		})) -- 2995
		wait(function() -- 2996
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2996
		end) -- 2996
		listener:removeFromParent() -- 2997
		if not done then -- 2998
			webIDECompilerReady = false -- 2999
			if isCancelled and isCancelled() then -- 3000
				return { -- 3001
					success = false, -- 3001
					file = file, -- 3001
					message = "build canceled", -- 3001
					interrupted = true -- 3001
				} -- 3001
			end -- 3000
			local message -- 3002
			if HttpServer.wsConnectionCount == 0 then -- 3002
				message = "Web IDE disconnected during TypeScript build" -- 3003
			else -- 3005
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 3005
			end -- 3002
			return { -- 3006
				success = false, -- 3006
				file = file, -- 3006
				message = message, -- 3006
				failureKind = "tool" -- 3006
			} -- 3006
		end -- 2998
		return result -- 3007
	end -- 2964
end -- 2927
local compilerReadyTimeout <const> = 15 -- 3009
local compilerBuildTimeout <const> = 30 -- 3010
local compilerIdleCloseSeconds <const> = 8 -- 3011
local compilerReady = false -- 3012
local compilerRequested = false -- 3013
local compilerFailure = nil -- 3014
local compilerUsers = 0 -- 3015
local compilerCloseGeneration = 0 -- 3016
local compilerJobId = 0 -- 3017
local compilerJobs = { } -- 3018
local compilerResults = { } -- 3019
local compilerInFlight = { } -- 3020
HttpServer:post("/compiler/ready", function() -- 3022
	if not compilerRequested then -- 3023
		return { -- 3023
			success = false -- 3023
		} -- 3023
	end -- 3023
	compilerReady = true -- 3024
	return { -- 3025
		success = true -- 3025
	} -- 3025
end) -- 3022
HttpServer:post("/compiler/failure", function(req) -- 3027
	if not compilerRequested then -- 3028
		return { -- 3028
			success = false -- 3028
		} -- 3028
	end -- 3028
	do -- 3029
		local _type_0 = type(req) -- 3029
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3029
		if _tab_0 then -- 3029
			local message -- 3029
			do -- 3029
				local _obj_0 = req.body -- 3029
				local _type_1 = type(_obj_0) -- 3029
				if "table" == _type_1 or "userdata" == _type_1 then -- 3029
					message = _obj_0.message -- 3029
				end -- 3029
			end -- 3029
			if message ~= nil then -- 3029
				if type(message) == "string" then -- 3030
					compilerFailure = message -- 3031
					compilerReady = false -- 3032
					return { -- 3033
						success = true -- 3033
					} -- 3033
				end -- 3030
			end -- 3029
		end -- 3029
	end -- 3029
	return { -- 3027
		success = false -- 3027
	} -- 3027
end) -- 3027
HttpServer:postSchedule("/compiler/poll", function() -- 3035
	if not compilerRequested then -- 3036
		return { -- 3036
			success = false -- 3036
		} -- 3036
	end -- 3036
	compilerReady = true -- 3037
	local deadline = App.runningTime + 5 -- 3038
	wait(function() -- 3039
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3039
	end) -- 3039
	if not (compilerRequested and not compilerFailure) then -- 3040
		return { -- 3040
			success = false -- 3040
		} -- 3040
	end -- 3040
	local job = table.remove(compilerJobs, 1) -- 3041
	if job then -- 3042
		compilerInFlight[job.id] = true -- 3043
	end -- 3042
	return { -- 3044
		success = true, -- 3044
		job = job -- 3044
	} -- 3044
end) -- 3035
HttpServer:post("/compiler/result", function(req) -- 3046
	do -- 3047
		local _type_0 = type(req) -- 3047
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3047
		if _tab_0 then -- 3047
			local body = req.body -- 3047
			if body ~= nil then -- 3047
				local id = body.id -- 3048
				if not (id and compilerInFlight[id]) then -- 3049
					return { -- 3049
						success = false, -- 3049
						message = "invalid compiler job" -- 3049
					} -- 3049
				end -- 3049
				compilerInFlight[id] = nil -- 3050
				compilerResults[id] = body -- 3051
				return { -- 3052
					success = true -- 3052
				} -- 3052
			end -- 3047
		end -- 3047
	end -- 3047
	return { -- 3046
		success = false -- 3046
	} -- 3046
end) -- 3046
local acquireCompiler -- 3054
acquireCompiler = function() -- 3054
	compilerUsers = compilerUsers + 1 -- 3055
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3056
	if not compilerRequested then -- 3057
		compilerRequested = true -- 3058
		compilerReady = false -- 3059
		compilerFailure = nil -- 3060
		return emit("AppWebView", "/compiler.html", true) -- 3061
	end -- 3057
end -- 3054
local releaseCompiler -- 3063
releaseCompiler = function() -- 3063
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3064
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3065
	if not (compilerUsers == 0) then -- 3066
		return -- 3066
	end -- 3066
	local closeGeneration = compilerCloseGeneration -- 3067
	return thread(function() -- 3068
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3069
		wait(function() -- 3070
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3071
		end) -- 3070
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3076
			compilerRequested = false -- 3077
			compilerReady = false -- 3078
			return emit("AppWebView", "/compiler.html", false) -- 3079
		end -- 3076
	end) -- 3068
end -- 3063
local removeCompilerJob -- 3081
removeCompilerJob = function(id) -- 3081
	for index = #compilerJobs, 1, -1 do -- 3082
		if compilerJobs[index].id == id then -- 3083
			table.remove(compilerJobs, index) -- 3084
		end -- 3083
	end -- 3082
	compilerInFlight[id] = nil -- 3085
	compilerResults[id] = nil -- 3086
end -- 3081
local transpileTSFileWithCompiler -- 3088
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3088
	acquireCompiler() -- 3089
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3090
	wait(function() -- 3091
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3091
	end) -- 3091
	if not compilerReady then -- 3092
		releaseCompiler() -- 3093
		if isCancelled and isCancelled() then -- 3094
			return { -- 3095
				success = false, -- 3095
				file = file, -- 3095
				message = "build canceled", -- 3095
				interrupted = true -- 3095
			} -- 3095
		end -- 3094
		return { -- 3096
			success = false, -- 3096
			file = file, -- 3096
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3096
			failureKind = "tool" -- 3096
		} -- 3096
	end -- 3092
	compilerJobId = compilerJobId + 1 -- 3097
	local jobId = compilerJobId -- 3098
	compilerJobs[#compilerJobs + 1] = { -- 3100
		id = jobId, -- 3100
		file = file, -- 3101
		content = content, -- 3102
		projectRoot = sourceRoot, -- 3103
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3104
		files = files, -- 3105
		luaRuntimeModules = luaRuntimeModules, -- 3106
		assetPath = Content.assetPath, -- 3107
		defaultLibFileName = compilerDefaultLib() -- 3108
	} -- 3099
	local deadline = App.runningTime + compilerBuildTimeout -- 3109
	wait(function() -- 3110
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3110
	end) -- 3110
	local response = compilerResults[jobId] -- 3111
	removeCompilerJob(jobId) -- 3112
	releaseCompiler() -- 3113
	if not response then -- 3114
		if isCancelled and isCancelled() then -- 3115
			return { -- 3116
				success = false, -- 3116
				file = file, -- 3116
				message = "build canceled", -- 3116
				interrupted = true -- 3116
			} -- 3116
		end -- 3115
		return { -- 3117
			success = false, -- 3117
			file = file, -- 3117
			message = compilerFailure or "TypeScript transpile timed out", -- 3117
			failureKind = "tool" -- 3117
		} -- 3117
	end -- 3114
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3118
		local luaFile = Path:replaceExt(file, "lua") -- 3119
		if Content:save(luaFile, response.luaCode) then -- 3120
			return { -- 3121
				success = true, -- 3121
				file = file -- 3121
			} -- 3121
		end -- 3120
		return { -- 3122
			success = false, -- 3122
			file = file, -- 3122
			message = "failed to save " .. tostring(luaFile) -- 3122
		} -- 3122
	end -- 3118
	return { -- 3123
		success = false, -- 3123
		file = file, -- 3123
		message = response.message or "TypeScript transpile failed" -- 3123
	} -- 3123
end -- 3088
local compilerFailureListener = Node() -- 3125
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3126
	compilerFailure = message -- 3127
	compilerReady = false -- 3128
end) -- 3126
local transpileTSFile -- 3130
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3130
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3131
	files = files or collectTSVirtualFiles(sourceRoot) -- 3132
	if HttpServer.wsConnectionCount > 0 then -- 3133
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3134
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3135
			return result -- 3135
		end -- 3135
		webIDECompilerReady = false -- 3136
	end -- 3133
	if supportsCompilerWebView() then -- 3137
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3138
	end -- 3137
	return { -- 3139
		success = false, -- 3139
		file = file, -- 3139
		message = "Web IDE compiler not connected", -- 3139
		failureKind = "tool" -- 3139
	} -- 3139
end -- 3130
local buildTypeScriptFiles -- 3141
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3141
	local messages = { } -- 3142
	local recordResult -- 3143
	recordResult = function(result) -- 3143
		messages[#messages + 1] = result -- 3144
		if onResult then -- 3145
			return onResult(result) -- 3145
		end -- 3145
	end -- 3143
	local fileData = { } -- 3146
	for _index_0 = 1, #files do -- 3147
		local file = files[_index_0] -- 3147
		if "d" == Path:getExt(Path:getName(file)) then -- 3148
			goto _continue_0 -- 3148
		end -- 3148
		local content = Content:load(file) -- 3149
		if content then -- 3149
			if content:match("^%s*<%?xml") then -- 3150
				goto _continue_0 -- 3150
			end -- 3150
			fileData[file] = content -- 3151
			emit("AppWS", "Send", json.encode({ -- 3152
				name = "UpdateFile", -- 3152
				file = file, -- 3152
				exists = true, -- 3152
				content = content, -- 3152
				projectRoot = sourceRoot -- 3152
			})) -- 3152
		else -- 3154
			recordResult({ -- 3154
				success = false, -- 3154
				file = file, -- 3154
				message = "failed to read file" -- 3154
			}) -- 3154
		end -- 3149
		::_continue_0:: -- 3148
	end -- 3147
	if next(fileData) then -- 3155
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3156
		for file, content in pairs(fileData) do -- 3157
			if isCancelled and isCancelled() then -- 3158
				break -- 3158
			end -- 3158
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3159
		end -- 3157
	end -- 3155
	return messages -- 3160
end -- 3141
local _anon_func_12 = function(message, title) -- 3169
	if message then -- 3169
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3169
	else -- 3169
		return "Failed to build " .. tostring(title) -- 3169
	end -- 3169
end -- 3169
local logTypeScriptBuildResult -- 3162
logTypeScriptBuildResult = function(result) -- 3162
	local file = result.file -- 3163
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3164
	if result.success then -- 3165
		return Log("Info", "Built " .. tostring(title)) -- 3166
	else -- 3168
		local message = result.message -- 3168
		return Log("Error", _anon_func_12(message, title)) -- 3169
	end -- 3165
end -- 3162
local buildTypeScriptBatchWithLog -- 3171
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3171
	if #files == 0 then -- 3172
		return { } -- 3172
	end -- 3172
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3173
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3174
end -- 3171
local _anon_func_13 = function(getProjectDirFromFile, isDir, path) -- 3188
	if isDir then -- 3188
		return path -- 3188
	else -- 3188
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3188
	end -- 3188
end -- 3188
local _anon_func_14 = function(path) -- 3191
	local _val_0 = Path:getExt(path) -- 3191
	return "ts" == _val_0 or "tsx" == _val_0 -- 3191
end -- 3191
local _anon_func_15 = function(file) -- 3196
	local _val_0 = Path:getExt(file) -- 3196
	return "ts" == _val_0 or "tsx" == _val_0 -- 3196
end -- 3196
local _anon_func_16 = function(file) -- 3202
	local _val_0 = Path:getExt(file) -- 3202
	return "ts" == _val_0 or "tsx" == _val_0 -- 3202
end -- 3202
HttpServer:postSchedule("/ts/build", function(req) -- 3176
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3177
	local buildSucceeded = false -- 3178
	local _ <close> = setmetatable({ }, { -- 3179
		__close = function() -- 3179
			return finishUpdate(buildSucceeded) -- 3179
		end -- 3179
	}) -- 3179
	do -- 3180
		local _type_0 = type(req) -- 3180
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3180
		if _tab_0 then -- 3180
			local path -- 3180
			do -- 3180
				local _obj_0 = req.body -- 3180
				local _type_1 = type(_obj_0) -- 3180
				if "table" == _type_1 or "userdata" == _type_1 then -- 3180
					path = _obj_0.path -- 3180
				end -- 3180
			end -- 3180
			if path ~= nil then -- 3180
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3181
					return { -- 3182
						success = false, -- 3182
						message = "Web IDE not connected" -- 3182
					} -- 3182
				end -- 3181
				local projectRoot = req.body.projectRoot -- 3183
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3184
				if not Content:exist(path) then -- 3185
					return { -- 3186
						success = false, -- 3186
						message = "path not existed" -- 3186
					} -- 3186
				end -- 3185
				local isDir = Content:isdir(path) -- 3187
				sourceRoot = sourceRoot or _anon_func_13(getProjectDirFromFile, isDir, path) -- 3188
				local messages = { } -- 3189
				if not isDir then -- 3190
					if not (_anon_func_14(path)) then -- 3191
						return { -- 3191
							success = false, -- 3191
							message = "expecting a TypeScript file" -- 3191
						} -- 3191
					end -- 3191
					messages = buildTypeScriptFiles({ -- 3192
						path -- 3192
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3192
				else -- 3193
					local selected = req.body.files -- 3193
					if selected then -- 3193
						if not (type(selected) == "table") then -- 3194
							return { -- 3194
								success = false, -- 3194
								message = "invalid TypeScript targets" -- 3194
							} -- 3194
						end -- 3194
						for _index_0 = 1, #selected do -- 3195
							local file = selected[_index_0] -- 3195
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_15(file)) then -- 3196
								return { -- 3197
									success = false, -- 3197
									message = "TypeScript target must be inside the build directory" -- 3197
								} -- 3197
							end -- 3196
						end -- 3195
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3198
					else -- 3200
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3200
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3201
							"!**/.*/**" -- 3201
						}) -- 3201
						for _index_0 = 1, #_list_0 do -- 3201
							local unit = _list_0[_index_0] -- 3201
							local files -- 3202
							do -- 3202
								local _accum_0 = { } -- 3202
								local _len_0 = 1 -- 3202
								local _list_1 = unit.files -- 3202
								for _index_1 = 1, #_list_1 do -- 3202
									local file = _list_1[_index_1] -- 3202
									if _anon_func_16(file) then -- 3202
										_accum_0[_len_0] = file -- 3202
										_len_0 = _len_0 + 1 -- 3202
									end -- 3202
								end -- 3202
								files = _accum_0 -- 3202
							end -- 3202
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3203
							for _index_1 = 1, #_list_1 do -- 3203
								local result = _list_1[_index_1] -- 3203
								messages[#messages + 1] = result -- 3204
							end -- 3203
						end -- 3201
					end -- 3193
				end -- 3190
				local success = true -- 3205
				for _index_0 = 1, #messages do -- 3206
					local item = messages[_index_0] -- 3206
					if not item.success then -- 3207
						success = false -- 3208
					end -- 3207
				end -- 3206
				local message = nil -- 3209
				if not success then -- 3210
					message = "TypeScript compilation failed" -- 3210
				end -- 3210
				buildSucceeded = success -- 3211
				return { -- 3212
					success = success, -- 3212
					messages = messages, -- 3212
					message = message -- 3212
				} -- 3212
			end -- 3180
		end -- 3180
	end -- 3180
	return { -- 3176
		success = false -- 3176
	} -- 3176
end) -- 3176
HttpServer:post("/download", function(req) -- 3214
	do -- 3215
		local _type_0 = type(req) -- 3215
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3215
		if _tab_0 then -- 3215
			local url -- 3215
			do -- 3215
				local _obj_0 = req.body -- 3215
				local _type_1 = type(_obj_0) -- 3215
				if "table" == _type_1 or "userdata" == _type_1 then -- 3215
					url = _obj_0.url -- 3215
				end -- 3215
			end -- 3215
			local target -- 3215
			do -- 3215
				local _obj_0 = req.body -- 3215
				local _type_1 = type(_obj_0) -- 3215
				if "table" == _type_1 or "userdata" == _type_1 then -- 3215
					target = _obj_0.target -- 3215
				end -- 3215
			end -- 3215
			if url ~= nil and target ~= nil then -- 3215
				local Entry = require("Script.Dev.Entry") -- 3216
				Entry.downloadFile(url, target) -- 3217
				return { -- 3218
					success = true -- 3218
				} -- 3218
			end -- 3215
		end -- 3215
	end -- 3215
	return { -- 3214
		success = false -- 3214
	} -- 3214
end) -- 3214
local isDesktopPlatform -- 3220
isDesktopPlatform = function() -- 3220
	local _val_0 = App.platform -- 3221
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3221
end -- 3220
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3223
local nativeIDEListener = Node() -- 3224
nativeIDEListener:addTo(Director.systemUI) -- 3225
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3226
	nativeIDEState, nativeIDEMessage = state, message -- 3227
end) -- 3226
local _anon_func_17 = function() -- 3230
	local _val_0 = App.platform -- 3230
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3230
end -- 3230
HttpServer:post("/ide", function(req) -- 3229
	if not (_anon_func_17()) then -- 3230
		return { -- 3230
			success = false, -- 3230
			message = "Native IDE is unavailable" -- 3230
		} -- 3230
	end -- 3230
	if not App.webIDEEnabled then -- 3231
		return { -- 3231
			success = false, -- 3231
			message = "Embedded Web IDE is disabled" -- 3231
		} -- 3231
	end -- 3231
	do -- 3232
		local _type_0 = type(req) -- 3232
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3232
		if _tab_0 then -- 3232
			local action -- 3232
			do -- 3232
				local _obj_0 = req.body -- 3232
				local _type_1 = type(_obj_0) -- 3232
				if "table" == _type_1 or "userdata" == _type_1 then -- 3232
					action = _obj_0.action -- 3232
				end -- 3232
			end -- 3232
			if action ~= nil then -- 3232
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3233
					emit("AppWebView", "/ide/" .. action, true) -- 3234
					return { -- 3235
						success = true -- 3235
					} -- 3235
				end -- 3233
			end -- 3232
		end -- 3232
	end -- 3232
	return { -- 3229
		success = false, -- 3229
		message = "invalid IDE action" -- 3229
	} -- 3229
end) -- 3229
local _anon_func_18 = function() -- 3251
	local _val_0 = App.platform -- 3251
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3251
end -- 3251
local getServerStatus -- 3237
getServerStatus = function() -- 3237
	local Entry = require("Script.Dev.Entry") -- 3238
	local running = Entry.getCurrentEntryStatus() -- 3239
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3240
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3241
	return { -- 3243
		success = true, -- 3243
		platform = App.platform, -- 3244
		locale = App.locale, -- 3245
		version = App.version, -- 3246
		url = "http://localhost:8866", -- 3247
		wsConnectionCount = wsConnectionCount, -- 3248
		webIDEConnected = wsConnectionCount > 0, -- 3249
		nativeIDE = { -- 3251
			supported = _anon_func_18(), -- 3251
			enabled = App.webIDEEnabled, -- 3252
			state = nativeIDEState, -- 3253
			message = nativeIDEMessage -- 3254
		}, -- 3250
		typescriptCompiler = { -- 3256
			webIDEReady = webIDECompilerReady, -- 3256
			webIDEGeneration = webIDEConnectionGeneration, -- 3257
			embeddedSupported = supportsCompilerWebView(), -- 3258
			embeddedRequested = compilerRequested, -- 3259
			embeddedReady = compilerReady, -- 3260
			users = compilerUsers, -- 3261
			queuedJobs = #compilerJobs, -- 3262
			failure = compilerFailure -- 3263
		}, -- 3255
		assetPath = Content.assetPath, -- 3264
		writablePath = Content.writablePath, -- 3265
		appPath = Content.appPath, -- 3266
		waTemplateReady = waTemplateReady, -- 3267
		running = running -- 3268
	} -- 3242
end -- 3237
HttpServer:post("/status", function() -- 3271
	return getServerStatus() -- 3272
end) -- 3271
HttpServer:postSchedule("/doctor/fix", function(req) -- 3274
	do -- 3275
		local _type_0 = type(req) -- 3275
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3275
		if _tab_0 then -- 3275
			local openWebIDE -- 3275
			do -- 3275
				local _obj_0 = req.body -- 3275
				local _type_1 = type(_obj_0) -- 3275
				if "table" == _type_1 or "userdata" == _type_1 then -- 3275
					openWebIDE = _obj_0.openWebIDE -- 3275
				end -- 3275
			end -- 3275
			if openWebIDE ~= nil then -- 3275
				if not openWebIDE then -- 3276
					return { -- 3277
						success = false, -- 3277
						message = "nothing to fix" -- 3277
					} -- 3277
				end -- 3276
				local status = getServerStatus() -- 3278
				if status.webIDEConnected then -- 3279
					return { -- 3280
						success = true, -- 3280
						fixed = false, -- 3280
						message = "Web IDE already connected.", -- 3280
						status = status -- 3280
					} -- 3280
				end -- 3279
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3281
				if waitSeconds > 0 then -- 3282
					local deadline = os.time() + waitSeconds -- 3283
					repeat -- 3284
						sleep(0.2) -- 3285
						status = getServerStatus() -- 3286
						if status.webIDEConnected then -- 3287
							return { -- 3288
								success = true, -- 3288
								fixed = false, -- 3288
								reconnected = true, -- 3288
								message = "Web IDE reconnected.", -- 3288
								status = status -- 3288
							} -- 3288
						end -- 3287
					until os.time() >= deadline -- 3284
				end -- 3282
				if not isDesktopPlatform() then -- 3290
					return { -- 3291
						success = false, -- 3291
						message = "opening Web IDE is only supported on desktop platforms", -- 3291
						status = status -- 3291
					} -- 3291
				end -- 3290
				local url = "http://localhost:8866" -- 3292
				App:openURL(url) -- 3293
				status.openedURL = url -- 3294
				return { -- 3295
					success = true, -- 3295
					fixed = true, -- 3295
					message = "Opened Web IDE in the local browser.", -- 3295
					url = url, -- 3295
					status = status -- 3295
				} -- 3295
			end -- 3275
		end -- 3275
	end -- 3275
	return { -- 3274
		success = false, -- 3274
		message = "invalid call" -- 3274
	} -- 3274
end) -- 3274
local status = { } -- 3297
_module_0 = status -- 3298
status.transpileTSFile = transpileTSFile -- 3300
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3301
HttpServer:post("/build/plan", function(req) -- 3303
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
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3305
					return invalidArguments -- 3305
				end -- 3305
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3306
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3307
				do -- 3308
					local _exp_0 = req.body.mode -- 3308
					if "editor" == _exp_0 then -- 3309
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3310
							return invalidArguments -- 3310
						end -- 3310
						return { -- 3311
							success = true, -- 3311
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3311
						} -- 3311
					elseif "cli" == _exp_0 then -- 3312
						return { -- 3313
							success = true, -- 3313
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3313
								"!**/API/**", -- 3313
								"!**/build/**", -- 3313
								"!**/dist/**", -- 3313
								"!**/target/**", -- 3313
								"!**/vendor/**" -- 3313
							}) -- 3313
						} -- 3313
					end -- 3308
				end -- 3308
				return { -- 3314
					success = true, -- 3314
					units = BuildPlan.planDirectoryBuild(path, project) -- 3314
				} -- 3314
			end -- 3304
		end -- 3304
	end -- 3304
	return invalidArguments -- 3303
end) -- 3303
HttpServer:postSchedule("/godot/project", function(req) -- 3317
	do -- 3318
		local _type_0 = type(req) -- 3318
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3318
		if _tab_0 then -- 3318
			local path -- 3318
			do -- 3318
				local _obj_0 = req.body -- 3318
				local _type_1 = type(_obj_0) -- 3318
				if "table" == _type_1 or "userdata" == _type_1 then -- 3318
					path = _obj_0.path -- 3318
				end -- 3318
			end -- 3318
			if path ~= nil then -- 3318
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3319
					return invalidArguments -- 3319
				end -- 3319
				local releaseAgent = AgentHost.acquire() -- 3320
				local _ <close> = setmetatable({ }, { -- 3321
					__close = function() -- 3321
						return releaseAgent() -- 3321
					end -- 3321
				}) -- 3321
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3322
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3323
				if not project then -- 3324
					return { -- 3324
						success = true, -- 3324
						found = false -- 3324
					} -- 3324
				end -- 3324
				if not (req.body.build == true) then -- 3325
					return { -- 3325
						success = true, -- 3325
						found = true, -- 3325
						projectRoot = project -- 3325
					} -- 3325
				end -- 3325
				local result -- 3326
				local promise = GodotBuild.buildGodotProject(project) -- 3327
				local onFulfilled -- 3328
				onFulfilled = function(_, value) -- 3328
					result = value -- 3329
				end -- 3328
				local onRejected -- 3330
				onRejected = function(_, err) -- 3330
					result = { -- 3331
						success = false, -- 3331
						message = tostring(err) -- 3331
					} -- 3331
				end -- 3330
				promise["then"](promise, onFulfilled, onRejected) -- 3332
				wait(function() -- 3333
					return result ~= nil -- 3333
				end) -- 3333
				result.found = true -- 3334
				result.projectRoot = project -- 3335
				return result -- 3336
			end -- 3318
		end -- 3318
	end -- 3318
	return invalidArguments -- 3317
end) -- 3317
status.buildAsync = function(path, projectRoot) -- 3338
	if projectRoot == nil then -- 3338
		projectRoot = nil -- 3338
	end -- 3338
	if not Content:exist(path) then -- 3339
		return { -- 3340
			success = false, -- 3340
			file = path, -- 3340
			message = "file not existed" -- 3340
		} -- 3340
	end -- 3339
	do -- 3341
		local _exp_0 = Path:getExt(path) -- 3341
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3341
			if '' == Path:getExt(Path:getName(path)) then -- 3342
				local content = Content:loadAsync(path) -- 3343
				if content then -- 3343
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3344
					if resultCodes then -- 3345
						return { -- 3346
							success = true, -- 3346
							file = path -- 3346
						} -- 3346
					else -- 3348
						return { -- 3348
							success = false, -- 3348
							file = path, -- 3348
							message = err -- 3348
						} -- 3348
					end -- 3345
				end -- 3343
			end -- 3342
		elseif "lua" == _exp_0 then -- 3349
			local content = Content:loadAsync(path) -- 3350
			if content then -- 3350
				do -- 3351
					local isTIC80 = CheckTIC80Code(content) -- 3351
					if isTIC80 then -- 3351
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3352
					end -- 3351
				end -- 3351
				local success, info -- 3353
				do -- 3353
					local _obj_0 = luaCheck(path, content) -- 3353
					success, info = _obj_0.success, _obj_0.info -- 3353
				end -- 3353
				if success then -- 3354
					return { -- 3355
						success = true, -- 3355
						file = path -- 3355
					} -- 3355
				elseif info and #info > 0 then -- 3356
					local messages = { } -- 3357
					for _index_0 = 1, #info do -- 3358
						local _des_0 = info[_index_0] -- 3358
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3358
						local lineText = "" -- 3359
						if line then -- 3360
							local currentLine = 1 -- 3361
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3362
								if currentLine == line then -- 3363
									lineText = text -- 3364
									break -- 3365
								end -- 3363
								currentLine = currentLine + 1 -- 3366
							end -- 3362
						end -- 3360
						if line then -- 3367
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3368
						else -- 3370
							messages[#messages + 1] = message -- 3370
						end -- 3367
					end -- 3358
					return { -- 3371
						success = false, -- 3371
						file = path, -- 3371
						message = table.concat(messages, "\n") -- 3371
					} -- 3371
				else -- 3373
					return { -- 3373
						success = false, -- 3373
						file = path, -- 3373
						message = "lua check failed" -- 3373
					} -- 3373
				end -- 3354
			end -- 3350
		elseif "yarn" == _exp_0 then -- 3374
			local content = Content:loadAsync(path) -- 3375
			if content then -- 3375
				local res, _, err = yarncompile(content, true) -- 3376
				if res then -- 3376
					return { -- 3377
						success = true, -- 3377
						file = path -- 3377
					} -- 3377
				else -- 3379
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3379
					local lineText = "" -- 3380
					if line then -- 3381
						local currentLine = 1 -- 3382
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3383
							if currentLine == line then -- 3384
								lineText = text -- 3385
								break -- 3386
							end -- 3384
							currentLine = currentLine + 1 -- 3387
						end -- 3383
					end -- 3381
					if node ~= "" then -- 3388
						node = "node: " .. tostring(node) .. ", " -- 3389
					else -- 3390
						node = "" -- 3390
					end -- 3388
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3391
					return { -- 3392
						success = false, -- 3392
						file = path, -- 3392
						message = message -- 3392
					} -- 3392
				end -- 3376
			end -- 3375
		end -- 3341
	end -- 3341
	return { -- 3393
		success = false, -- 3393
		file = path, -- 3393
		message = "invalid file to build" -- 3393
	} -- 3393
end -- 3338
HttpServer:postSchedule("/git/commit-files", function(req) -- 3395
	do -- 3396
		local _type_0 = type(req) -- 3396
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3396
		if _tab_0 then -- 3396
			local body = req.body -- 3396
			if body ~= nil then -- 3396
				local repoPath, commit = body.repoPath, body.commit -- 3397
				if gitInvalidRepoPath(repoPath) then -- 3398
					return { -- 3398
						success = false, -- 3398
						message = "invalid repoPath" -- 3398
					} -- 3398
				end -- 3398
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3399
					return { -- 3399
						success = false, -- 3399
						message = "invalid commit" -- 3399
					} -- 3399
				end -- 3399
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3400
				if not res.success then -- 3401
					return res -- 3401
				end -- 3401
				return { -- 3402
					success = true, -- 3402
					status = res.status, -- 3402
					data = res.status and res.status.data -- 3402
				} -- 3402
			end -- 3396
		end -- 3396
	end -- 3396
	return invalidArguments -- 3395
end) -- 3395
Director.systemScheduler:schedule(once(function() -- 3406
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3407
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3408
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3409
		local storedAsset -- 3412
		storedAsset = function(file) -- 3412
			if Content:exist(file) then -- 3413
				return Content:load(file) -- 3414
			elseif Content:exist(file .. ".gz") then -- 3415
				return Content:load(file .. ".gz") -- 3416
			else -- 3417
				return "" -- 3417
			end -- 3413
		end -- 3412
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3418
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3419
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3420
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3421
		local readyContent = table.concat({ -- 3423
			App.version, -- 3423
			storedAsset(doraWeb), -- 3424
			storedAsset(heavyAssets), -- 3425
			storedAsset(runtimeIndex), -- 3426
			storedAsset(compilerIndex), -- 3427
			storedAsset(manifest) -- 3428
		}, "\n") -- 3422
		local needReload -- 3430
		if Content:exist(doraReady) then -- 3430
			needReload = readyContent ~= Content:load(doraReady) -- 3431
		else -- 3432
			needReload = true -- 3432
		end -- 3430
		if needReload then -- 3433
			Content:remove(Path(Content.appPath, ".www")) -- 3434
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3435
			Content:save(doraReady, readyContent) -- 3439
			print("Dora Dora is ready!") -- 3440
		end -- 3433
	end -- 3409
	if App.platform == "Emscripten" then -- 3441
		status.url = nil -- 3442
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3443
	end -- 3441
	HttpServer:clearStaticCacheControls() -- 3444
	HttpServer:setStaticCacheControl("no-cache") -- 3445
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3446
	if HttpServer:start(8866) then -- 3450
		local localIP = HttpServer.localIP -- 3451
		if localIP == "" then -- 3452
			localIP = "localhost" -- 3452
		end -- 3452
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3453
		return HttpServer:startWS(8868) -- 3454
	else -- 3456
		status.url = nil -- 3456
		return print("8866 Port not available!") -- 3457
	end -- 3450
end)) -- 3406
nativeExportFormats = function(root, cli) -- 3459
	if App.platform == "Web" then -- 3460
		return nil -- 3460
	end -- 3460
	root = Path(root, "") -- 3461
	local relative = relativeToRoot(root, Content.writablePath) -- 3462
	if relative == "" then -- 3463
		return nil -- 3464
	end -- 3463
	if relative then -- 3465
		for part in relative:gmatch("[^/\\]+") do -- 3467
			if part:sub(1, 1) == "." then -- 3468
				return nil -- 3468
			end -- 3468
		end -- 3467
	elseif not cli then -- 3469
		return nil -- 3470
	end -- 3465
	return { -- 3471
		"windows", -- 3471
		"android" -- 3471
	} -- 3471
end -- 3459
nativeExportInfo = function(projectRoot) -- 3473
	local formats = nativeExportFormats(projectRoot) -- 3474
	local legacy -- 3475
	if formats then -- 3475
		local _exp_0 = App.platform -- 3476
		if "Windows" == _exp_0 then -- 3477
			legacy = "windows" -- 3477
		elseif "Android" == _exp_0 then -- 3478
			legacy = "android" -- 3478
		end -- 3476
	end -- 3475
	return { -- 3479
		success = true, -- 3479
		found = true, -- 3479
		projectRoot = projectRoot, -- 3479
		title = Path:getFilename(projectRoot), -- 3479
		nativeExports = formats, -- 3479
		nativeExport = legacy, -- 3479
		androidExportOnDevice = App.platform == "Android" -- 3479
	} -- 3479
end -- 3473
local nativeExporting = false -- 3482
local exportTemplateJobs = { } -- 3483
local _anon_func_19 = function(format, formats) -- 3490
	for _index_0 = 1, #formats do -- 3490
		if formats[_index_0] == format then -- 3490
			return true -- 3490
		end -- 3490
	end -- 3490
	return false -- 3490
end -- 3490
local _anon_func_20 = function() -- 3492
	local _val_0 = App.platform -- 3492
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3492
end -- 3492
local _anon_func_21 = function(file) -- 3502
	local _val_0 = Path:getExt(file) -- 3502
	return "lua" == _val_0 or "yue" == _val_0 or "tl" == _val_0 or "xml" == _val_0 or "wasm" == _val_0 -- 3502
end -- 3502
local exportGame -- 3485
exportGame = function(req, signing, job) -- 3485
	do -- 3486
		local _type_0 = type(req) -- 3486
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3486
		if _tab_0 then -- 3486
			local path -- 3486
			do -- 3486
				local _obj_0 = req.body -- 3486
				local _type_1 = type(_obj_0) -- 3486
				if "table" == _type_1 or "userdata" == _type_1 then -- 3486
					path = _obj_0.path -- 3486
				end -- 3486
			end -- 3486
			local format -- 3486
			do -- 3486
				local _obj_0 = req.body -- 3486
				local _type_1 = type(_obj_0) -- 3486
				if "table" == _type_1 or "userdata" == _type_1 then -- 3486
					format = _obj_0.format -- 3486
				end -- 3486
			end -- 3486
			if path ~= nil and format ~= nil then -- 3486
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3487
					return invalidArguments -- 3487
				end -- 3487
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3488
				local web -- 3489
				web = ("html" == format or "http" == format) -- 3489
				if not (formats and (web or (#formats > 0 and _anon_func_19(format, formats))) and isProjectRootDir(path)) then -- 3490
					return invalidArguments -- 3490
				end -- 3490
				if signing then -- 3491
					if not (format == "android" and _anon_func_20()) then -- 3492
						return invalidArguments -- 3492
					end -- 3492
					local android = req.body.android -- 3493
					if not (type(android) == "table" and type(android.game) == "table") then -- 3494
						return invalidArguments -- 3494
					end -- 3494
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3495
						return invalidArguments -- 3495
					end -- 3495
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3496
						return invalidArguments -- 3496
					end -- 3496
				elseif format == "android" and App.platform ~= "Android" then -- 3497
					return { -- 3498
						success = false, -- 3498
						message = "Use the local APK signing endpoint" -- 3498
					} -- 3498
				end -- 3491
				local zh = App.locale:match("^zh") -- 3499
				local entry -- 3500
				local _list_0 = Content:getFiles(path) -- 3501
				for _index_0 = 1, #_list_0 do -- 3501
					local file = _list_0[_index_0] -- 3501
					if Path:getName(file):lower() == "init" and _anon_func_21(file) then -- 3502
						entry = Path(path, Path:replaceExt(file, "")) -- 3503
						break -- 3504
					end -- 3502
				end -- 3501
				if not entry then -- 3505
					return { -- 3506
						success = false, -- 3506
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3506
					} -- 3506
				end -- 3505
				local template -- 3507
				if job then -- 3508
					template = { -- 3510
						chooseSource = function(target, message) -- 3510
							job.target = target -- 3511
							job.attempt = (job.attempt or 0) + 1 -- 3512
							job.message = message -- 3513
							job.source = nil -- 3514
							job.progress = 0 -- 3515
							local expires = App.runningTime + 180 -- 3516
							wait(function() -- 3517
								return job.source or job.canceled or App.runningTime >= expires -- 3517
							end) -- 3517
							if not (job.source or job.canceled) then -- 3518
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3519
							end -- 3518
							return job.source -- 3520
						end, -- 3510
						onProgress = function(status) -- 3521
							job.progress = status.progress -- 3522
							if status.progress >= 1 then -- 3523
								job.target = nil -- 3523
							end -- 3523
						end -- 3521
					} -- 3509
				end -- 3508
				local title = Path:getFilename(path) -- 3525
				local exporter = require("Script.Dev.NativeGameExport") -- 3526
				if format == "android" and not signing then -- 3527
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3528
					if ok then -- 3529
						return { -- 3529
							success = true -- 3529
						} -- 3529
					end -- 3529
					return { -- 3530
						success = false, -- 3530
						canceled = job and job.canceled, -- 3530
						message = tostring(result) -- 3530
					} -- 3530
				end -- 3527
				local newId = require("dora.new_game_id") -- 3531
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3532
				if not Content:mkdir(destination) then -- 3533
					return { -- 3534
						success = false, -- 3534
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3534
					} -- 3534
				end -- 3533
				local ok, result = pcall(function() -- 3535
					if format == "windows" then -- 3536
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3537
						return { -- 3538
							success = true, -- 3538
							archive = archive -- 3538
						} -- 3538
					end -- 3536
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3539
					return { -- 3540
						success = true, -- 3540
						archive = archive, -- 3540
						signingKey = signingKey -- 3540
					} -- 3540
				end) -- 3535
				if ok then -- 3541
					return result -- 3541
				end -- 3541
				Content:remove(destination) -- 3542
				return { -- 3543
					success = false, -- 3543
					canceled = job and job.canceled, -- 3543
					message = tostring(result) -- 3543
				} -- 3543
			end -- 3486
		end -- 3486
	end -- 3486
	return invalidArguments -- 3544
end -- 3485
local releaseExportJob -- 3546
releaseExportJob = function(job, removeArchive) -- 3546
	exportTemplateJobs[job.id] = nil -- 3547
	if removeArchive and job.result.archive then -- 3548
		Content:remove(Path:getPath(job.result.archive)) -- 3549
	end -- 3548
	job.result = nil -- 3550
end -- 3546
local handleNativeExport -- 3552
handleNativeExport = function(req, signing) -- 3552
	if signing == nil then -- 3552
		signing = false -- 3552
	end -- 3552
	local body = req.body -- 3553
	if not (type(body) == "table") then -- 3554
		return invalidArguments -- 3554
	end -- 3554
	local id = body.templateJob -- 3555
	if id ~= nil then -- 3556
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3557
			return invalidArguments -- 3557
		end -- 3557
	end -- 3556
	do -- 3558
		local action = body.templateAction -- 3558
		if action then -- 3558
			local job = exportTemplateJobs[id] -- 3559
			if not (job and job.signing == signing) then -- 3560
				return invalidArguments -- 3560
			end -- 3560
			if action == "status" then -- 3561
				local result = job.result -- 3562
				if result then -- 3562
					if body.retainResult == true then -- 3563
						if not job.read then -- 3565
							job.read = true -- 3566
							job.expires = App.runningTime + 21 * 60 -- 3567
						end -- 3565
					else -- 3569
						releaseExportJob(job, false) -- 3570
					end -- 3563
					return { -- 3571
						success = true, -- 3571
						result = result, -- 3571
						retained = body.retainResult == true -- 3571
					} -- 3571
				end -- 3562
			elseif action == "finish" then -- 3572
				if not (job.result and job.read) then -- 3573
					return invalidArguments -- 3573
				end -- 3573
				releaseExportJob(job, true) -- 3574
				return { -- 3575
					success = true -- 3575
				} -- 3575
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3576
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3577
					return invalidArguments -- 3577
				end -- 3577
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3578
					return invalidArguments -- 3578
				end -- 3578
				if action == "cancel" then -- 3579
					job.canceled = true -- 3580
				else -- 3582
					job.source = action -- 3582
					job.message = nil -- 3583
				end -- 3579
			else -- 3585
				return invalidArguments -- 3585
			end -- 3561
			return { -- 3586
				success = true, -- 3586
				target = job.target, -- 3586
				source = job.source, -- 3586
				progress = job.progress, -- 3586
				canceled = job.canceled, -- 3586
				attempt = job.attempt, -- 3586
				message = job.message -- 3586
			} -- 3586
		end -- 3558
	end -- 3558
	do -- 3587
		local existing = exportTemplateJobs[id] -- 3587
		if existing then -- 3587
			if not (existing.signing == signing) then -- 3588
				return invalidArguments -- 3588
			end -- 3588
			return { -- 3589
				success = true, -- 3589
				pending = true -- 3589
			} -- 3589
		end -- 3587
	end -- 3587
	if nativeExporting then -- 3590
		local zh = App.locale:match("^zh") -- 3591
		return { -- 3592
			success = false, -- 3592
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3592
		} -- 3592
	end -- 3590
	nativeExporting = true -- 3593
	if not id then -- 3594
		local _ <close> = setmetatable({ }, { -- 3595
			__close = function() -- 3595
				nativeExporting = false -- 3595
			end -- 3595
		}) -- 3595
		return exportGame(req, signing) -- 3596
	end -- 3594
	local job = { -- 3597
		id = id, -- 3597
		signing = signing -- 3597
	} -- 3597
	exportTemplateJobs[id] = job -- 3598
	Director.systemScheduler:schedule(once(function() -- 3601
		local ok, result = pcall(exportGame, req, signing, job) -- 3602
		req = nil -- 3603
		job.result = ok and result or { -- 3604
			success = false, -- 3604
			message = tostring(result) -- 3604
		} -- 3604
		result = nil -- 3605
		nativeExporting = false -- 3606
		job.expires = App.runningTime + 120 -- 3607
		while exportTemplateJobs[id] == job do -- 3608
			local remaining = job.expires - App.runningTime -- 3609
			if remaining <= 0 then -- 3610
				releaseExportJob(job, true) -- 3611
				break -- 3612
			end -- 3610
			sleep(remaining) -- 3613
		end -- 3608
	end)) -- 3601
	return { -- 3614
		success = true, -- 3614
		pending = true -- 3614
	} -- 3614
end -- 3552
HttpServer:postSchedule("/native-game/export", function(req) -- 3616
	return handleNativeExport(req) -- 3616
end) -- 3616
HttpServer:postSchedule("/native-game/sign", function(req) -- 3617
	return handleNativeExport(req, true) -- 3617
end) -- 3617
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3619
return _module_0 -- 1
