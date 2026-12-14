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
	if isDir then -- 135
		if target == Content.writablePath or isProjectRootDir(target) then -- 136
			return target -- 136
		end -- 136
		return getProjectDirFromFile(Path(target, "__dora_project_root_search__.lua"), "current directory does not belong to any project") -- 137
	end -- 135
	return getProjectDirFromFile(target, "current file does not belong to any project") -- 138
end -- 133
local invalidArguments = { -- 140
	success = false, -- 140
	message = "invalid arguments" -- 140
} -- 140
local nativeExportFormats, nativeExportInfo -- 141
HttpServer:post("/agent/project-root", function(req) -- 142
	do -- 143
		local _type_0 = type(req) -- 143
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 143
		if _tab_0 then -- 143
			local path -- 143
			do -- 143
				local _obj_0 = req.body -- 143
				local _type_1 = type(_obj_0) -- 143
				if "table" == _type_1 or "userdata" == _type_1 then -- 143
					path = _obj_0.path -- 143
				end -- 143
			end -- 143
			local isDir -- 143
			do -- 143
				local _obj_0 = req.body -- 143
				local _type_1 = type(_obj_0) -- 143
				if "table" == _type_1 or "userdata" == _type_1 then -- 143
					isDir = _obj_0.isDir -- 143
				end -- 143
			end -- 143
			if path ~= nil and isDir ~= nil then -- 143
				local projectRoot, err = getProjectRootFromPath(path, isDir) -- 144
				if projectRoot then -- 144
					return nativeExportInfo(projectRoot) -- 145
				else -- 147
					return { -- 147
						success = true, -- 147
						found = false, -- 147
						message = err -- 147
					} -- 147
				end -- 144
			end -- 143
		end -- 143
	end -- 143
	return invalidArguments -- 142
end) -- 142
local AgentHost = require("Script.Dev.AgentHost") -- 149
local AgentTools = AgentHost.proxy("Agent.Tools") -- 150
local AgentSession = AgentHost.proxy("Agent.Session") -- 151
local AgentStorage = AgentHost.proxy("Agent.Storage.Database") -- 152
local AgentLocalAgent = AgentHost.proxy("Agent.Runtime.LocalAgent") -- 153
local AgentVisionAssets = AgentHost.proxy("Agent.Tool.VisionAssets") -- 154
HttpServer:post("/agent/runtime/status", function() -- 156
	return AgentHost.status() -- 156
end) -- 156
HttpServer:post("/agent/runtime/reload", function() -- 157
	return AgentHost.reload() -- 157
end) -- 157
HttpServer:post("/agent/runtime/automatic", function(req) -- 158
	do -- 159
		local _type_0 = type(req) -- 159
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 159
		if _tab_0 then -- 159
			local enabled -- 159
			do -- 159
				local _obj_0 = req.body -- 159
				local _type_1 = type(_obj_0) -- 159
				if "table" == _type_1 or "userdata" == _type_1 then -- 159
					enabled = _obj_0.enabled -- 159
				end -- 159
			end -- 159
			if enabled ~= nil then -- 159
				if type(enabled) == "boolean" then -- 160
					return AgentHost.setAutomatic(enabled) -- 160
				end -- 160
			end -- 159
		end -- 159
	end -- 159
	return invalidArguments -- 158
end) -- 158
local GitJobs = { } -- 162
local gitTerminalState -- 164
gitTerminalState = function(status) -- 164
	if not (status and status.state) then -- 165
		return false -- 165
	end -- 165
	local _val_0 = status.state -- 166
	return "done" == _val_0 or "error" == _val_0 or "canceled" == _val_0 -- 166
end -- 164
local GIT_JOB_TTL = 600 -- 168
local gitPruneJobs -- 170
gitPruneJobs = function() -- 170
	local time = os.time() -- 171
	for id, job in pairs(GitJobs) do -- 172
		if gitTerminalState(job.status) and time - (job.updatedAt or time) > GIT_JOB_TTL then -- 173
			GitJobs[id] = nil -- 174
		end -- 173
	end -- 172
end -- 170
local gitInvalidRepoPath -- 176
gitInvalidRepoPath = function(repoPath) -- 176
	if not (type(repoPath) == "string" and repoPath ~= "") then -- 177
		return true -- 177
	end -- 177
	return not Git:isRepoPathAllowed(repoPath) -- 178
end -- 176
local gitShellSplit -- 180
gitShellSplit = function(command) -- 180
	local args = { } -- 181
	local current = { } -- 182
	local quote = nil -- 183
	local escape = false -- 184
	for i = 1, #command do -- 185
		local ch = command:sub(i, i) -- 186
		if escape then -- 187
			current[#current + 1] = ch -- 188
			escape = false -- 189
		elseif ch == "\\" and quote ~= "'" then -- 190
			escape = true -- 191
		elseif quote then -- 192
			if ch == quote then -- 193
				quote = nil -- 194
			else -- 196
				current[#current + 1] = ch -- 196
			end -- 193
		elseif ch == "'" or ch == '"' then -- 197
			quote = ch -- 198
		elseif ch == " " or ch == "\t" or ch == "\n" or ch == "\r" then -- 199
			if #current > 0 then -- 200
				args[#args + 1] = table.concat(current) -- 201
				current = { } -- 202
			end -- 200
		else -- 204
			current[#current + 1] = ch -- 204
		end -- 187
	end -- 185
	if #current > 0 then -- 205
		args[#args + 1] = table.concat(current) -- 206
	end -- 205
	if args[1] == "git" then -- 207
		table.remove(args, 1) -- 208
	end -- 207
	return args -- 209
end -- 180
local gitQuote -- 211
gitQuote = function(value) -- 211
	local text = tostring(value) -- 212
	if text:match("^[%w%._%-%/]+$") then -- 213
		return text -- 214
	end -- 213
	return "\"" .. text:gsub("\\", "\\\\"):gsub("\"", "\\\"") .. "\"" -- 215
end -- 211
local gitDirNonEmpty -- 217
gitDirNonEmpty = function(targetPath) -- 217
	if not Content:exist(targetPath) then -- 218
		return false -- 218
	end -- 218
	if not Content:isdir(targetPath) then -- 219
		return false -- 219
	end -- 219
	return #Content:getFiles(targetPath) > 0 or #Content:getDirs(targetPath) > 0 -- 220
end -- 217
local gitSafeChildPath -- 222
gitSafeChildPath = function(parentPath, childPath) -- 222
	if not (parentPath and childPath and childPath ~= "") then -- 223
		return nil -- 223
	end -- 223
	if childPath:sub(1, 1) == "/" or childPath:match("^%a:[/\\]") then -- 224
		return nil -- 224
	end -- 224
	if childPath == "." or childPath:match("^%.%.[/\\]?" or childPath:match("[/\\]%.%.[/\\]")) then -- 225
		return nil -- 225
	end -- 225
	local targetPath = Path(parentPath, childPath) -- 226
	local relative = Path:getRelative(targetPath, parentPath) -- 227
	if relative == ".." or relative:sub(1, 3) == "../" or relative:sub(1, 3) == "..\\" then -- 228
		return nil -- 228
	end -- 228
	return targetPath -- 229
end -- 222
local gitCloneDirFromURL -- 231
gitCloneDirFromURL = function(url) -- 231
	if not (url and url ~= "") then -- 232
		return nil -- 232
	end -- 232
	local text = tostring(url):gsub("/+$", "") -- 234
	text = text:match(".*:([^/]+)$") or text -- 235
	local name = Path:getFilename(text):gsub("%.git$", "") -- 236
	if name == "" or name == "." or name == ".." then -- 237
		return nil -- 237
	end -- 237
	return name -- 238
end -- 231
local gitCloneTargetPath -- 240
gitCloneTargetPath = function(repoPath, command) -- 240
	local args = gitShellSplit(command) -- 241
	if not (args[1] == "clone") then -- 242
		return nil -- 242
	end -- 242
	local url, target = nil, nil -- 243
	local index = 2 -- 244
	while index <= #args do -- 245
		local arg = args[index] -- 246
		if ("-b" == arg or "--branch" == arg or "--depth" == arg) then -- 247
			if not args[index + 1] then -- 248
				return nil -- 248
			end -- 248
			index = index + 2 -- 249
		else -- 251
			if arg:sub(1, 1) == "-" then -- 251
				return nil -- 251
			end -- 251
			if not url then -- 252
				url = arg -- 253
			elseif not target then -- 254
				target = arg -- 255
			else -- 257
				return nil -- 257
			end -- 252
			index = index + 1 -- 258
		end -- 247
	end -- 245
	if not url then -- 259
		return nil -- 259
	end -- 259
	target = target or gitCloneDirFromURL(url) -- 260
	return gitSafeChildPath(repoPath, target) -- 261
end -- 240
local gitPathInsideRepo -- 263
gitPathInsideRepo = function(repoPath, relPath) -- 263
	if not (repoPath and relPath and relPath ~= "") then -- 264
		return false -- 264
	end -- 264
	if relPath:sub(1, 1) == "/" or relPath:match("^%a:[/\\]") then -- 265
		return false -- 265
	end -- 265
	if relPath == "." or relPath:match("^%.%.[/\\]?" or relPath:match("[/\\]%.%.[/\\]")) then -- 266
		return false -- 266
	end -- 266
	local targetPath = Path(repoPath, relPath) -- 267
	local relative = Path:getRelative(targetPath, repoPath) -- 268
	return relative ~= ".." and relative:sub(1, 3) ~= "../" and relative:sub(1, 3) ~= "..\\" -- 269
end -- 263
local gitHostFromURL -- 271
gitHostFromURL = function(url) -- 271
	if not (url and url ~= "") then -- 272
		return nil -- 272
	end -- 272
	local text = tostring(url):match("^%s*(.-)%s*$") -- 273
	if text == "" then -- 274
		return nil -- 274
	end -- 274
	local host = text:match("^[%w_%-]+://([^/:]+)") -- 275
	if not host then -- 276
		host = text:match("@([^:/]+)[:/]") -- 276
	end -- 276
	if not host then -- 277
		host = text:match("^([^:/]+):[^/]") -- 277
	end -- 277
	if not (host and host ~= "") then -- 278
		return nil -- 278
	end -- 278
	return string.lower(host) -- 279
end -- 271
local ensureGitTables -- 281
ensureGitTables = function() -- 281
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
	]]) -- 282
	DB:exec("CREATE INDEX IF NOT EXISTS idx_git_credential_host ON GitCredential(host);") -- 295
	return DB:exec([[		CREATE TABLE IF NOT EXISTS GitProfile(
			id INTEGER PRIMARY KEY CHECK(id = 1),
			name TEXT NOT NULL DEFAULT '',
			email TEXT NOT NULL DEFAULT '',
			updated_at INTEGER
		);
	]]) -- 296
end -- 281
local gitCredentialToPublic -- 305
gitCredentialToPublic = function(row) -- 305
	local id, host, label, typeName, username, createdAt, updatedAt, lastUsedAt = row[1], row[2], row[3], row[4], row[5], row[6], row[7], row[8] -- 306
	return { -- 307
		id = id, -- 307
		host = host, -- 307
		label = label, -- 307
		type = typeName, -- 307
		username = username, -- 307
		createdAt = createdAt, -- 307
		updatedAt = updatedAt, -- 307
		lastUsedAt = lastUsedAt -- 307
	} -- 307
end -- 305
local gitLoadCredential -- 309
gitLoadCredential = function(id) -- 309
	ensureGitTables() -- 310
	local credentialId = tonumber(id) or 0 -- 311
	local rows = DB:query("select id, host, label, type, username, secret from GitCredential where id = ? limit 1", { -- 312
		credentialId -- 312
	}) -- 312
	if not (rows and rows[1]) then -- 313
		return nil -- 313
	end -- 313
	local row = rows[1] -- 314
	return { -- 315
		id = row[1], -- 315
		host = row[2], -- 315
		label = row[3], -- 315
		type = row[4], -- 315
		username = row[5], -- 315
		secret = row[6] -- 315
	} -- 315
end -- 309
local gitAuthOptionsJSON -- 317
gitAuthOptionsJSON = function(credential) -- 317
	if not credential then -- 318
		return nil -- 318
	end -- 318
	local auth -- 319
	if credential.type == "token" then -- 319
		auth = { -- 321
			type = "token", -- 321
			token = credential.secret, -- 322
			username = credential.username ~= "" and credential.username or "token" -- 323
		} -- 320
	else -- 326
		auth = { -- 327
			type = "basic", -- 327
			username = credential.username, -- 328
			password = credential.secret -- 329
		} -- 326
	end -- 319
	return json.encode({ -- 331
		auth = auth -- 331
	}) -- 331
end -- 317
local gitLoadProfile -- 333
gitLoadProfile = function() -- 333
	ensureGitTables() -- 334
	local rows = DB:query("select name, email from GitProfile where id = 1 limit 1") -- 335
	if not (rows and rows[1]) then -- 336
		return nil -- 336
	end -- 336
	local name = tostring(rows[1][1] or "") -- 337
	local email = tostring(rows[1][2] or "") -- 338
	if name == "" and email == "" then -- 339
		return nil -- 339
	end -- 339
	return { -- 340
		name = name, -- 340
		email = email -- 340
	} -- 340
end -- 333
local _anon_func_2 = function(args, gitQuote) -- 359
	local _accum_0 = { } -- 359
	local _len_0 = 1 -- 359
	for _index_0 = 1, #args do -- 359
		local arg = args[_index_0] -- 359
		_accum_0[_len_0] = gitQuote(arg) -- 359
		_len_0 = _len_0 + 1 -- 359
	end -- 359
	return _accum_0 -- 359
end -- 359
local gitApplyProfileToCommit -- 342
gitApplyProfileToCommit = function(command) -- 342
	local args = gitShellSplit(command) -- 343
	if not (args[1] == "commit") then -- 344
		return command -- 344
	end -- 344
	local hasName = false -- 345
	local hasEmail = false -- 346
	for _index_0 = 1, #args do -- 347
		local arg = args[_index_0] -- 347
		if arg == "--author-name" then -- 348
			hasName = true -- 348
		end -- 348
		if arg == "--author-email" then -- 349
			hasEmail = true -- 349
		end -- 349
	end -- 347
	if hasName and hasEmail then -- 350
		return command -- 350
	end -- 350
	local profile = gitLoadProfile() -- 351
	if not profile then -- 352
		return command -- 352
	end -- 352
	if not hasName and profile.name ~= "" then -- 353
		args[#args + 1] = "--author-name" -- 354
		args[#args + 1] = profile.name -- 355
	end -- 353
	if not hasEmail and profile.email ~= "" then -- 356
		args[#args + 1] = "--author-email" -- 357
		args[#args + 1] = profile.email -- 358
	end -- 356
	return table.concat(_anon_func_2(args, gitQuote), " ") -- 359
end -- 342
local gitStartJob -- 361
gitStartJob = function(repoPath, command, optionsJSON) -- 361
	if optionsJSON == nil then -- 361
		optionsJSON = nil -- 361
	end -- 361
	gitPruneJobs() -- 362
	if gitInvalidRepoPath(repoPath) then -- 363
		return nil, "invalid repoPath" -- 363
	end -- 363
	if not (command and command ~= "") then -- 364
		return nil, "invalid command" -- 364
	end -- 364
	if not optionsJSON then -- 365
		optionsJSON = "" -- 365
	end -- 365
	command = gitApplyProfileToCommit(command) -- 366
	do -- 367
		local targetPath = gitCloneTargetPath(repoPath, command) -- 367
		if targetPath then -- 367
			if gitInvalidRepoPath(targetPath) then -- 368
				return nil, "invalid clone target" -- 368
			end -- 368
			if gitDirNonEmpty(targetPath) then -- 369
				return nil, "clone target directory is not empty" -- 370
			end -- 369
		elseif (gitShellSplit(command))[1] == "clone" then -- 371
			return nil, "invalid clone target" -- 372
		end -- 367
	end -- 367
	local statusRef = nil -- 373
	local startGit -- 374
	startGit = function() -- 374
		return Git:run(repoPath, command, (function(status) -- 375
			statusRef = status -- 376
			GitJobs[status.id] = { -- 378
				command = command, -- 378
				status = status, -- 379
				updatedAt = os.time() -- 380
			} -- 377
		end), optionsJSON) -- 375
	end -- 374
	local success, jobId = pcall(startGit) -- 382
	if not success then -- 383
		return nil, tostring(jobId) -- 383
	end -- 383
	if not jobId then -- 384
		return nil, "Git.run did not return a job id" -- 384
	end -- 384
	GitJobs[jobId] = { -- 386
		command = command, -- 386
		status = statusRef or { -- 388
			id = jobId, -- 388
			state = "queued", -- 389
			kind = gitShellSplit(command)[1] or "status", -- 390
			repoPath = repoPath, -- 391
			progress = 0, -- 392
			message = "queued" -- 393
		}, -- 387
		updatedAt = os.time() -- 395
	} -- 385
	return jobId -- 396
end -- 361
local gitRunSync -- 398
gitRunSync = function(repoPath, command, optionsJSON, timeout) -- 398
	if optionsJSON == nil then -- 398
		optionsJSON = nil -- 398
	end -- 398
	if timeout == nil then -- 398
		timeout = 20 -- 398
	end -- 398
	local jobId, err = gitStartJob(repoPath, command, optionsJSON) -- 399
	if not jobId then -- 400
		return { -- 400
			success = false, -- 400
			message = err -- 400
		} -- 400
	end -- 400
	local startedAt = os.time() -- 401
	wait(function() -- 402
		local job = GitJobs[jobId] -- 403
		local status = job and job.status -- 404
		return gitTerminalState(status) or os.time() - startedAt >= timeout -- 405
	end) -- 402
	local status = GitJobs[jobId] and GitJobs[jobId].status -- 406
	if not gitTerminalState(status) then -- 407
		Git:cancel(jobId) -- 408
		return { -- 409
			success = false, -- 409
			message = "git command timed out", -- 409
			jobId = jobId, -- 409
			status = status -- 409
		} -- 409
	end -- 407
	return { -- 410
		success = status.state == "done", -- 410
		jobId = jobId, -- 410
		status = status, -- 410
		message = status.error or status.message -- 410
	} -- 410
end -- 398
local gitCredentialsForHost -- 412
gitCredentialsForHost = function(host) -- 412
	if not (host and host ~= "") then -- 413
		return { } -- 413
	end -- 413
	ensureGitTables() -- 414
	local rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential where host = ? order by last_used_at desc, label asc, id asc", { -- 415
		host -- 415
	}) -- 415
	if rows then -- 416
		local _accum_0 = { } -- 417
		local _len_0 = 1 -- 417
		for _index_0 = 1, #rows do -- 417
			local row = rows[_index_0] -- 417
			_accum_0[_len_0] = gitCredentialToPublic(row) -- 417
			_len_0 = _len_0 + 1 -- 417
		end -- 417
		return _accum_0 -- 417
	else -- 418
		return { } -- 418
	end -- 416
end -- 412
local gitFirstRemoteURL -- 420
gitFirstRemoteURL = function(repoPath, remoteName) -- 420
	if remoteName == nil then -- 420
		remoteName = nil -- 420
	end -- 420
	local remoteRes = gitRunSync(repoPath, "remote -v", nil, 10) -- 421
	local data = remoteRes.status and remoteRes.status.data -- 422
	if not (data and data.remotes) then -- 423
		return nil -- 423
	end -- 423
	local _list_0 = data.remotes -- 424
	for _index_0 = 1, #_list_0 do -- 424
		local remote = _list_0[_index_0] -- 424
		if (not remoteName or remote.name == remoteName) and remote.urls and remote.urls[1] then -- 425
			return remote.urls[1] -- 426
		end -- 425
	end -- 424
	return nil -- 427
end -- 420
local gitConfigRemoteURL -- 429
gitConfigRemoteURL = function(repoPath, remoteName) -- 429
	if remoteName == nil then -- 429
		remoteName = nil -- 429
	end -- 429
	if gitInvalidRepoPath(repoPath) then -- 430
		return nil -- 430
	end -- 430
	local configPath = Path(repoPath, ".git/config") -- 431
	if not Content:exist(configPath) then -- 432
		return nil -- 432
	end -- 432
	local content = Content:load(configPath) -- 433
	if not (content and content ~= "") then -- 434
		return nil -- 434
	end -- 434
	local currentRemote = nil -- 435
	for line in content:gmatch("[^\r\n]+") do -- 436
		local sectionRemote = line:match('^%s*%[remote%s+"([^"]+)"%]%s*$') -- 437
		if sectionRemote then -- 438
			currentRemote = sectionRemote -- 439
		elseif currentRemote and (not remoteName or currentRemote == remoteName) then -- 440
			local url = line:match("^%s*url%s*=%s*(.-)%s*$") -- 441
			if url and url ~= "" then -- 442
				return url -- 442
			end -- 442
		end -- 438
	end -- 436
	return nil -- 443
end -- 429
local gitCommandRemoteArg -- 445
gitCommandRemoteArg = function(args, startIndex) -- 445
	if startIndex == nil then -- 445
		startIndex = 2 -- 445
	end -- 445
	local index = startIndex -- 446
	while index <= #args do -- 447
		local arg = args[index] -- 448
		if ("-u" == arg or "--set-upstream" == arg or "-f" == arg or "--force" == arg or "--all" == arg or "--prune" == arg) then -- 449
			index = index + 1 -- 450
		elseif ("--depth" == arg or "-b" == arg or "--branch" == arg) then -- 451
			index = index + 2 -- 452
		elseif arg and arg:sub(1, 1) == "-" then -- 453
			index = index + 1 -- 454
		else -- 456
			return arg -- 456
		end -- 449
	end -- 447
	return nil -- 457
end -- 445
local gitCommandHost -- 459
gitCommandHost = function(repoPath, command) -- 459
	local args = gitShellSplit(command) -- 460
	if not args[1] then -- 461
		return nil -- 461
	end -- 461
	do -- 462
		local _exp_0 = args[1] -- 462
		if "clone" == _exp_0 or "ls-remote" == _exp_0 then -- 463
			return gitHostFromURL(args[2]) -- 464
		elseif "fetch" == _exp_0 or "pull" == _exp_0 or "push" == _exp_0 then -- 465
			local remoteArg = gitCommandRemoteArg(args, 2) -- 466
			if not remoteArg then -- 467
				return nil -- 467
			end -- 467
			local url = gitHostFromURL(remoteArg) -- 468
			if url then -- 469
				return url -- 469
			end -- 469
			return gitHostFromURL(gitConfigRemoteURL(repoPath, remoteArg)) -- 470
		end -- 462
	end -- 462
	return nil -- 471
end -- 459
local gitAuthSelectionForCommand -- 473
gitAuthSelectionForCommand = function(repoPath, command) -- 473
	local host = gitCommandHost(repoPath, command) -- 474
	if not host then -- 475
		return nil -- 475
	end -- 475
	local items = gitCredentialsForHost(host) -- 476
	if #items == 0 then -- 477
		return nil -- 477
	end -- 477
	return { -- 478
		host = host, -- 478
		items = items -- 478
	} -- 478
end -- 473
local gitDefaultRemote -- 480
gitDefaultRemote = function(remoteStatus) -- 480
	local data = remoteStatus and remoteStatus.data -- 481
	if not (data and data.remotes and data.remotes[1]) then -- 482
		return nil -- 482
	end -- 482
	return data.remotes[1] -- 483
end -- 480
local gitCurrentBranch -- 485
gitCurrentBranch = function(branchStatus) -- 485
	local data = branchStatus and branchStatus.data -- 486
	if data and data.current and data.current ~= "" then -- 487
		return data.current -- 488
	end -- 487
	if data and data.branches then -- 489
		local _list_0 = data.branches -- 490
		for _index_0 = 1, #_list_0 do -- 490
			local branch = _list_0[_index_0] -- 490
			if branch.current then -- 491
				return branch.name -- 491
			end -- 491
		end -- 490
	end -- 489
	return nil -- 492
end -- 485
local gitHeadBranch -- 494
gitHeadBranch = function(repoPath) -- 494
	if gitInvalidRepoPath(repoPath) then -- 495
		return nil -- 495
	end -- 495
	local headPath = Path(repoPath, ".git", "HEAD") -- 496
	if not Content:exist(headPath) then -- 497
		return nil -- 497
	end -- 497
	local head = Content:load(headPath) -- 498
	if not head then -- 499
		return nil -- 499
	end -- 499
	local branch = head:match("^ref:%s*refs/heads/(.-)%s*$") -- 500
	if branch and branch ~= "" then -- 501
		return branch -- 501
	end -- 501
	return nil -- 502
end -- 494
local gitBranchesWithHead -- 504
gitBranchesWithHead = function(branchStatus, currentBranch) -- 504
	local branches = branchStatus and branchStatus.data and branchStatus.data.branches or { } -- 505
	if not (currentBranch and currentBranch ~= "") then -- 506
		return branches -- 506
	end -- 506
	for _index_0 = 1, #branches do -- 507
		local branch = branches[_index_0] -- 507
		if branch.name == currentBranch then -- 508
			return branches -- 508
		end -- 508
	end -- 507
	local withHead -- 509
	do -- 509
		local _accum_0 = { } -- 509
		local _len_0 = 1 -- 509
		for _index_0 = 1, #branches do -- 509
			local branch = branches[_index_0] -- 509
			_accum_0[_len_0] = branch -- 509
			_len_0 = _len_0 + 1 -- 509
		end -- 509
		withHead = _accum_0 -- 509
	end -- 509
	withHead[#withHead + 1] = { -- 510
		name = currentBranch, -- 510
		current = true, -- 510
		unborn = true -- 510
	} -- 510
	return withHead -- 511
end -- 504
local gitStatusMeansNotRepo -- 513
gitStatusMeansNotRepo = function(statusRes) -- 513
	local message = statusRes and (statusRes.message or statusRes.status and (statusRes.status.error or statusRes.status.message)) or "" -- 514
	message = tostring(message):lower() -- 515
	return message:find("repository does not exist", 1, true) or message:find("not a git repository", 1, true) -- 516
end -- 513
local gitSummary -- 518
gitSummary = function(repoPath) -- 518
	local statusRes = gitRunSync(repoPath, "status", nil, 120) -- 519
	if not statusRes.success then -- 520
		if gitStatusMeansNotRepo(statusRes) then -- 521
			return { -- 522
				success = true, -- 522
				isRepo = false, -- 522
				message = statusRes.message, -- 522
				status = statusRes.status -- 522
			} -- 522
		end -- 521
		return { -- 523
			success = false, -- 523
			message = statusRes.message or statusRes.status and (statusRes.status.error or statusRes.status.message) or "failed to check Git repository", -- 523
			status = statusRes.status -- 523
		} -- 523
	end -- 520
	local branchRes = gitRunSync(repoPath, "branch", nil, 120) -- 524
	local remoteRes = gitRunSync(repoPath, "remote -v", nil, 120) -- 525
	local status = statusRes.status -- 526
	local branchStatus = branchRes.status -- 527
	local remoteStatus = remoteRes.status -- 528
	local currentBranch = gitCurrentBranch(branchStatus) or gitHeadBranch(repoPath) -- 529
	local branches = gitBranchesWithHead(branchStatus, currentBranch) -- 530
	local logRes = gitRunSync(repoPath, "log --metadata-only -n 100", nil, 120) -- 531
	local logStatus -- 532
	if logRes.success then -- 532
		logStatus = logRes.status -- 533
	else -- 535
		logStatus = { -- 536
			state = "done", -- 536
			kind = "log", -- 537
			repoPath = repoPath, -- 538
			progress = 1, -- 539
			message = "git log completed", -- 540
			data = { -- 541
				commits = { } -- 541
			} -- 541
		} -- 535
	end -- 532
	local hasCommit = logStatus and logStatus.data and logStatus.data.commits and logStatus.data.commits[1] ~= nil -- 543
	local tagStatus -- 544
	if hasCommit then -- 544
		tagStatus = (gitRunSync(repoPath, "tag", nil, 120)).status -- 545
	else -- 547
		tagStatus = { -- 548
			state = "done", -- 548
			kind = "tag", -- 549
			repoPath = repoPath, -- 550
			progress = 1, -- 551
			message = "git tag completed", -- 552
			data = { -- 553
				tags = { } -- 553
			} -- 553
		} -- 547
	end -- 544
	local defaultRemote = gitDefaultRemote(remoteStatus) -- 555
	local lastCommit = nil -- 556
	if logStatus and logStatus.data and logStatus.data.commits and logStatus.data.commits[1] then -- 557
		lastCommit = logStatus.data.commits[1] -- 558
	end -- 557
	return { -- 560
		success = true, -- 560
		isRepo = true, -- 561
		clean = status.data and status.data.clean or false, -- 562
		currentBranch = currentBranch, -- 563
		defaultRemote = defaultRemote, -- 564
		remotes = remoteStatus and remoteStatus.data and remoteStatus.data.remotes or { }, -- 565
		branches = branches, -- 566
		lastCommit = lastCommit, -- 567
		status = status, -- 568
		branchStatus = branchStatus, -- 569
		remoteStatus = remoteStatus, -- 570
		historyStatus = logStatus, -- 571
		tagStatus = tagStatus -- 572
	} -- 559
end -- 518
HttpServer:post("/git/run", function(req) -- 574
	do -- 575
		local _type_0 = type(req) -- 575
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 575
		if _tab_0 then -- 575
			local body = req.body -- 575
			if body ~= nil then -- 575
				local repoPath, command, authId, optionsJSON = body.repoPath, body.command, body.authId, body.optionsJSON -- 576
				if authId and not optionsJSON then -- 577
					local credential = gitLoadCredential(authId) -- 578
					if credential then -- 578
						optionsJSON = gitAuthOptionsJSON(credential) -- 579
						DB:exec("update GitCredential set last_used_at = ? where id = ?", { -- 580
							os.time(), -- 580
							credential.id -- 580
						}) -- 580
					end -- 578
				elseif not optionsJSON then -- 581
					local authOk, authSelection = pcall(gitAuthSelectionForCommand, repoPath, command) -- 582
					if not authOk then -- 583
						authSelection = nil -- 583
					end -- 583
					if authSelection then -- 584
						if #authSelection.items == 1 then -- 585
							local credential = gitLoadCredential(authSelection.items[1].id) -- 586
							optionsJSON = gitAuthOptionsJSON(credential) -- 587
							DB:exec("update GitCredential set last_used_at = ? where id = ?", { -- 588
								os.time(), -- 588
								credential.id -- 588
							}) -- 588
						else -- 590
							return { -- 590
								success = false, -- 590
								message = "select a Git credential", -- 590
								needsCredentialSelection = true, -- 590
								host = authSelection.host, -- 590
								credentials = authSelection.items -- 590
							} -- 590
						end -- 585
					end -- 584
				end -- 577
				local jobId, err = gitStartJob(repoPath, command, optionsJSON) -- 591
				if not jobId then -- 592
					return { -- 592
						success = false, -- 592
						message = err -- 592
					} -- 592
				end -- 592
				return { -- 593
					success = true, -- 593
					jobId = jobId -- 593
				} -- 593
			end -- 575
		end -- 575
	end -- 575
	return invalidArguments -- 574
end) -- 574
HttpServer:post("/git/status", function(req) -- 595
	do -- 596
		local _type_0 = type(req) -- 596
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 596
		if _tab_0 then -- 596
			local jobId -- 596
			do -- 596
				local _obj_0 = req.body -- 596
				local _type_1 = type(_obj_0) -- 596
				if "table" == _type_1 or "userdata" == _type_1 then -- 596
					jobId = _obj_0.jobId -- 596
				end -- 596
			end -- 596
			if jobId ~= nil then -- 596
				local job = GitJobs[tonumber(jobId) or 0] -- 597
				if not job then -- 598
					return { -- 598
						success = false, -- 598
						message = "git job not found" -- 598
					} -- 598
				end -- 598
				return { -- 599
					success = true, -- 599
					status = job.status, -- 599
					command = job.command -- 599
				} -- 599
			end -- 596
		end -- 596
	end -- 596
	return invalidArguments -- 595
end) -- 595
HttpServer:post("/git/cancel", function(req) -- 601
	do -- 602
		local _type_0 = type(req) -- 602
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 602
		if _tab_0 then -- 602
			local jobId -- 602
			do -- 602
				local _obj_0 = req.body -- 602
				local _type_1 = type(_obj_0) -- 602
				if "table" == _type_1 or "userdata" == _type_1 then -- 602
					jobId = _obj_0.jobId -- 602
				end -- 602
			end -- 602
			if jobId ~= nil then -- 602
				local id = tonumber(jobId) -- 603
				if not id then -- 604
					return { -- 604
						success = false, -- 604
						message = "invalid jobId" -- 604
					} -- 604
				end -- 604
				return { -- 605
					success = Git:cancel(id) -- 605
				} -- 605
			end -- 602
		end -- 602
	end -- 602
	return invalidArguments -- 601
end) -- 601
HttpServer:postSchedule("/git/summary", function(req) -- 607
	do -- 608
		local _type_0 = type(req) -- 608
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 608
		if _tab_0 then -- 608
			local repoPath -- 608
			do -- 608
				local _obj_0 = req.body -- 608
				local _type_1 = type(_obj_0) -- 608
				if "table" == _type_1 or "userdata" == _type_1 then -- 608
					repoPath = _obj_0.repoPath -- 608
				end -- 608
			end -- 608
			if repoPath ~= nil then -- 608
				if gitInvalidRepoPath(repoPath) then -- 609
					return { -- 609
						success = false, -- 609
						message = "invalid repoPath" -- 609
					} -- 609
				end -- 609
				return gitSummary(repoPath) -- 610
			end -- 608
		end -- 608
	end -- 608
	return invalidArguments -- 607
end) -- 607
HttpServer:postSchedule("/git/status-files", function(req) -- 612
	do -- 613
		local _type_0 = type(req) -- 613
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 613
		if _tab_0 then -- 613
			local repoPath -- 613
			do -- 613
				local _obj_0 = req.body -- 613
				local _type_1 = type(_obj_0) -- 613
				if "table" == _type_1 or "userdata" == _type_1 then -- 613
					repoPath = _obj_0.repoPath -- 613
				end -- 613
			end -- 613
			if repoPath ~= nil then -- 613
				return gitRunSync(repoPath, "status", nil, 120) -- 614
			end -- 613
		end -- 613
	end -- 613
	return invalidArguments -- 612
end) -- 612
HttpServer:postSchedule("/git/discard-untracked", function(req) -- 616
	do -- 617
		local _type_0 = type(req) -- 617
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 617
		if _tab_0 then -- 617
			local body = req.body -- 617
			if body ~= nil then -- 617
				local repoPath, paths = body.repoPath, body.paths -- 618
				if gitInvalidRepoPath(repoPath) then -- 619
					return { -- 619
						success = false, -- 619
						message = "invalid repoPath" -- 619
					} -- 619
				end -- 619
				if not (type(paths) == "table") then -- 620
					return { -- 620
						success = false, -- 620
						message = "invalid paths" -- 620
					} -- 620
				end -- 620
				local statusRes = gitRunSync(repoPath, "status", nil, 10) -- 621
				if not statusRes.success then -- 622
					return statusRes -- 622
				end -- 622
				local untracked = { } -- 623
				local _list_0 = (statusRes.status.data and statusRes.status.data.files or { }) -- 624
				for _index_0 = 1, #_list_0 do -- 624
					local file = _list_0[_index_0] -- 624
					if file.staging == "?" or file.worktree == "?" then -- 625
						untracked[file.path] = true -- 626
					end -- 625
				end -- 624
				local removed = { } -- 627
				for _index_0 = 1, #paths do -- 628
					local relPath = paths[_index_0] -- 628
					relPath = tostring(relPath) -- 629
					if not gitPathInsideRepo(repoPath, relPath) then -- 630
						return { -- 630
							success = false, -- 630
							message = "unsafe path: " .. tostring(relPath) -- 630
						} -- 630
					end -- 630
					if not untracked[relPath] then -- 631
						return { -- 631
							success = false, -- 631
							message = "path is not untracked: " .. tostring(relPath) -- 631
						} -- 631
					end -- 631
				end -- 628
				for _index_0 = 1, #paths do -- 632
					local relPath = paths[_index_0] -- 632
					local targetPath = Path(repoPath, tostring(relPath)) -- 633
					if Content:exist(targetPath) then -- 634
						Content:remove(targetPath) -- 635
						removed[#removed + 1] = tostring(relPath) -- 636
					end -- 634
				end -- 632
				return { -- 637
					success = true, -- 637
					removed = removed -- 637
				} -- 637
			end -- 617
		end -- 617
	end -- 617
	return invalidArguments -- 616
end) -- 616
HttpServer:postSchedule("/git/file-diff", function(req) -- 639
	do -- 640
		local _type_0 = type(req) -- 640
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 640
		if _tab_0 then -- 640
			local body = req.body -- 640
			if body ~= nil then -- 640
				local repoPath, path, staged = body.repoPath, body.path, body.staged -- 641
				if gitInvalidRepoPath(repoPath) then -- 642
					return { -- 642
						success = false, -- 642
						message = "invalid repoPath" -- 642
					} -- 642
				end -- 642
				if not gitPathInsideRepo(repoPath, tostring(path)) then -- 643
					return { -- 643
						success = false, -- 643
						message = "unsafe path" -- 643
					} -- 643
				end -- 643
				local command -- 644
				if staged == true then -- 644
					command = "diff --staged -- " .. tostring(gitQuote(path)) -- 645
				else -- 647
					command = "diff -- " .. tostring(gitQuote(path)) -- 647
				end -- 644
				local res = gitRunSync(repoPath, command, nil, 10) -- 648
				if not res.success then -- 649
					return res -- 649
				end -- 649
				return { -- 650
					success = true, -- 650
					status = res.status, -- 650
					data = res.status and res.status.data -- 650
				} -- 650
			end -- 640
		end -- 640
	end -- 640
	return invalidArguments -- 639
end) -- 639
HttpServer:postSchedule("/git/commit-file-diff", function(req) -- 652
	do -- 653
		local _type_0 = type(req) -- 653
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 653
		if _tab_0 then -- 653
			local body = req.body -- 653
			if body ~= nil then -- 653
				local repoPath, commit, path = body.repoPath, body.commit, body.path -- 654
				if gitInvalidRepoPath(repoPath) then -- 655
					return { -- 655
						success = false, -- 655
						message = "invalid repoPath" -- 655
					} -- 655
				end -- 655
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 656
					return { -- 656
						success = false, -- 656
						message = "invalid commit" -- 656
					} -- 656
				end -- 656
				if not gitPathInsideRepo(repoPath, tostring(path)) then -- 657
					return { -- 657
						success = false, -- 657
						message = "unsafe path" -- 657
					} -- 657
				end -- 657
				local res = gitRunSync(repoPath, "diff " .. tostring(gitQuote(commit)) .. " -- " .. tostring(gitQuote(path)), nil, 10) -- 658
				if not res.success then -- 659
					return res -- 659
				end -- 659
				return { -- 660
					success = true, -- 660
					status = res.status, -- 660
					data = res.status and res.status.data -- 660
				} -- 660
			end -- 653
		end -- 653
	end -- 653
	return invalidArguments -- 652
end) -- 652
HttpServer:postSchedule("/git/history", function(req) -- 662
	do -- 663
		local _type_0 = type(req) -- 663
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 663
		if _tab_0 then -- 663
			local body = req.body -- 663
			if body ~= nil then -- 663
				local repoPath, limit = body.repoPath, body.limit -- 664
				limit = math.max(1, math.min(100, tonumber(limit) or 20)) -- 665
				return gitRunSync(repoPath, "log --metadata-only -n " .. tostring(limit), nil, 10) -- 666
			end -- 663
		end -- 663
	end -- 663
	return invalidArguments -- 662
end) -- 662
HttpServer:postSchedule("/git/remotes", function(req) -- 668
	do -- 669
		local _type_0 = type(req) -- 669
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 669
		if _tab_0 then -- 669
			local body = req.body -- 669
			if body ~= nil then -- 669
				local repoPath, command = body.repoPath, body.command -- 670
				command = command or "remote -v" -- 671
				return gitRunSync(repoPath, command, nil, 10) -- 672
			end -- 669
		end -- 669
	end -- 669
	return invalidArguments -- 668
end) -- 668
HttpServer:postSchedule("/git/branches", function(req) -- 674
	do -- 675
		local _type_0 = type(req) -- 675
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 675
		if _tab_0 then -- 675
			local body = req.body -- 675
			if body ~= nil then -- 675
				local repoPath, command = body.repoPath, body.command -- 676
				command = command or "branch" -- 677
				return gitRunSync(repoPath, command, nil, 10) -- 678
			end -- 675
		end -- 675
	end -- 675
	return invalidArguments -- 674
end) -- 674
HttpServer:postSchedule("/git/tags", function(req) -- 680
	do -- 681
		local _type_0 = type(req) -- 681
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 681
		if _tab_0 then -- 681
			local body = req.body -- 681
			if body ~= nil then -- 681
				local repoPath, command = body.repoPath, body.command -- 682
				command = command or "tag" -- 683
				return gitRunSync(repoPath, command, nil, 10) -- 684
			end -- 681
		end -- 681
	end -- 681
	return invalidArguments -- 680
end) -- 680
HttpServer:post("/git/profile/get", function() -- 686
	ensureGitTables() -- 687
	local rows = DB:query("select name, email from GitProfile where id = 1 limit 1") -- 688
	local profile -- 689
	if rows and rows[1] then -- 689
		profile = { -- 690
			name = rows[1][1], -- 690
			email = rows[1][2] -- 690
		} -- 690
	else -- 692
		profile = { -- 692
			name = "", -- 692
			email = "" -- 692
		} -- 692
	end -- 689
	return { -- 693
		success = true, -- 693
		profile = profile -- 693
	} -- 693
end) -- 686
HttpServer:post("/git/profile/save", function(req) -- 695
	do -- 696
		local _type_0 = type(req) -- 696
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 696
		if _tab_0 then -- 696
			local name -- 696
			do -- 696
				local _obj_0 = req.body -- 696
				local _type_1 = type(_obj_0) -- 696
				if "table" == _type_1 or "userdata" == _type_1 then -- 696
					name = _obj_0.name -- 696
				end -- 696
			end -- 696
			local email -- 696
			do -- 696
				local _obj_0 = req.body -- 696
				local _type_1 = type(_obj_0) -- 696
				if "table" == _type_1 or "userdata" == _type_1 then -- 696
					email = _obj_0.email -- 696
				end -- 696
			end -- 696
			if name ~= nil and email ~= nil then -- 696
				ensureGitTables() -- 697
				DB:exec("insert into GitProfile(id, name, email, updated_at) values(1, ?, ?, ?) on conflict(id) do update set name = excluded.name, email = excluded.email, updated_at = excluded.updated_at", { -- 699
					tostring(name or ""), -- 699
					tostring(email or ""), -- 700
					os.time() -- 701
				}) -- 698
				return { -- 703
					success = true -- 703
				} -- 703
			end -- 696
		end -- 696
	end -- 696
	return invalidArguments -- 695
end) -- 695
HttpServer:post("/git/auth/list", function(req) -- 705
	ensureGitTables() -- 706
	local host = nil -- 707
	do -- 708
		local _type_0 = type(req) -- 708
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 708
		if _tab_0 then -- 708
			local body = req.body -- 708
			if body ~= nil then -- 708
				host = body.host -- 709
			end -- 708
		end -- 708
	end -- 708
	local rows -- 710
	if host and host ~= "" then -- 710
		rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential where host = ? order by host asc, label asc, id asc", { -- 711
			tostring(host):lower() -- 711
		}) -- 711
	else -- 713
		rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential order by host asc, label asc, id asc") -- 713
	end -- 710
	local items -- 714
	if rows then -- 714
		local _accum_0 = { } -- 714
		local _len_0 = 1 -- 714
		for _index_0 = 1, #rows do -- 714
			local row = rows[_index_0] -- 714
			_accum_0[_len_0] = gitCredentialToPublic(row) -- 714
			_len_0 = _len_0 + 1 -- 714
		end -- 714
		items = _accum_0 -- 714
	else -- 714
		items = { } -- 714
	end -- 714
	return { -- 715
		success = true, -- 715
		items = items -- 715
	} -- 715
end) -- 705
HttpServer:postSchedule("/git/auth/match", function(req) -- 717
	do -- 718
		local _type_0 = type(req) -- 718
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 718
		if _tab_0 then -- 718
			local body = req.body -- 718
			if body ~= nil then -- 718
				if not (type(body) == "table") then -- 719
					return invalidArguments -- 719
				end -- 719
				local repoPath, command, url = body.repoPath, body.command, body.url -- 720
				if url ~= nil and type(url) ~= "string" then -- 721
					return invalidArguments -- 721
				end -- 721
				if not (type(url) == "string" and url ~= "") then -- 722
					if not (type(repoPath) == "string" and type(command) == "string") then -- 723
						return invalidArguments -- 723
					end -- 723
				end -- 722
				local host -- 724
				if url and url ~= "" then -- 724
					host = gitHostFromURL(url) -- 724
				else -- 724
					host = gitCommandHost(repoPath, command) -- 724
				end -- 724
				if not host then -- 725
					return { -- 725
						success = false, -- 725
						message = "git host is required" -- 725
					} -- 725
				end -- 725
				local items = gitCredentialsForHost(host) -- 726
				return { -- 727
					success = true, -- 727
					host = host, -- 727
					items = items, -- 727
					needsSelection = #items > 1, -- 727
					authId = (#items == 1 and items[1].id or nil) -- 727
				} -- 727
			end -- 718
		end -- 718
	end -- 718
	return invalidArguments -- 717
end) -- 717
HttpServer:post("/git/auth/save", function(req) -- 729
	do -- 730
		local _type_0 = type(req) -- 730
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 730
		if _tab_0 then -- 730
			local body = req.body -- 730
			if body ~= nil then -- 730
				local id, host, label, username, password, token = body.id, body.host, body.label, body.username, body.password, body.token -- 731
				host = tostring(host or ""):lower():match("^%s*(.-)%s*$") -- 732
				label = tostring(label or ""):match("^%s*(.-)%s*$") -- 733
				local credentialType = tostring(body.type or "token") -- 734
				username = tostring(username or "") -- 735
				local secret -- 736
				if credentialType == "basic" then -- 736
					secret = tostring(password or "") -- 736
				else -- 736
					secret = tostring(token or password or "") -- 736
				end -- 736
				if host == "" then -- 737
					return { -- 737
						success = false, -- 737
						message = "host is required" -- 737
					} -- 737
				end -- 737
				if label == "" then -- 738
					return { -- 738
						success = false, -- 738
						message = "label is required" -- 738
					} -- 738
				end -- 738
				if secret == "" then -- 739
					return { -- 739
						success = false, -- 739
						message = "secret is required" -- 739
					} -- 739
				end -- 739
				if not (("basic" == credentialType or "token" == credentialType)) then -- 740
					return { -- 740
						success = false, -- 740
						message = "invalid type" -- 740
					} -- 740
				end -- 740
				ensureGitTables() -- 741
				local now = os.time() -- 742
				if id then -- 743
					DB:exec("update GitCredential set host = ?, label = ?, type = ?, username = ?, secret = ?, updated_at = ? where id = ?", { -- 745
						host, -- 745
						label, -- 745
						credentialType, -- 745
						username, -- 745
						secret, -- 745
						now, -- 745
						(tonumber(id) or 0) -- 745
					}) -- 744
					return { -- 747
						success = true, -- 747
						id = tonumber(id) -- 747
					} -- 747
				else -- 749
					DB:exec("insert into GitCredential(host, label, type, username, secret, created_at, updated_at) values(?, ?, ?, ?, ?, ?, ?)", { -- 750
						host, -- 750
						label, -- 750
						credentialType, -- 750
						username, -- 750
						secret, -- 750
						now, -- 750
						now -- 750
					}) -- 749
					local rows = DB:query("select last_insert_rowid()") -- 752
					return { -- 753
						success = true, -- 753
						id = rows and rows[1] and rows[1][1] -- 753
					} -- 753
				end -- 743
			end -- 730
		end -- 730
	end -- 730
	return invalidArguments -- 729
end) -- 729
HttpServer:post("/git/auth/delete", function(req) -- 755
	do -- 756
		local _type_0 = type(req) -- 756
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 756
		if _tab_0 then -- 756
			local id -- 756
			do -- 756
				local _obj_0 = req.body -- 756
				local _type_1 = type(_obj_0) -- 756
				if "table" == _type_1 or "userdata" == _type_1 then -- 756
					id = _obj_0.id -- 756
				end -- 756
			end -- 756
			if id ~= nil then -- 756
				ensureGitTables() -- 757
				local credentialId = tonumber(id) or 0 -- 758
				DB:exec("delete from GitCredential where id = ?", { -- 759
					credentialId -- 759
				}) -- 759
				return { -- 760
					success = true -- 760
				} -- 760
			end -- 756
		end -- 756
	end -- 756
	return invalidArguments -- 755
end) -- 755
HttpServer:postSchedule("/git/auth/test", function(req) -- 762
	do -- 763
		local _type_0 = type(req) -- 763
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 763
		if _tab_0 then -- 763
			local body = req.body -- 763
			if body ~= nil then -- 763
				local repoPath, url, authId = body.repoPath, body.url, body.authId -- 764
				local credential = gitLoadCredential(authId) -- 765
				local optionsJSON = gitAuthOptionsJSON(credential) -- 766
				return gitRunSync(repoPath, "ls-remote " .. tostring(gitQuote(url)), optionsJSON, 20) -- 767
			end -- 763
		end -- 763
	end -- 763
	return invalidArguments -- 762
end) -- 762
HttpServer:post("/agent/storage/usage", function() -- 770
	return AgentStorage.getStorageUsage() -- 770
end) -- 770
HttpServer:post("/agent/session/create", function(req) -- 772
	do -- 773
		local _type_0 = type(req) -- 773
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 773
		if _tab_0 then -- 773
			local projectRoot -- 773
			do -- 773
				local _obj_0 = req.body -- 773
				local _type_1 = type(_obj_0) -- 773
				if "table" == _type_1 or "userdata" == _type_1 then -- 773
					projectRoot = _obj_0.projectRoot -- 773
				end -- 773
			end -- 773
			local title -- 773
			do -- 773
				local _obj_0 = req.body -- 773
				local _type_1 = type(_obj_0) -- 773
				if "table" == _type_1 or "userdata" == _type_1 then -- 773
					title = _obj_0.title -- 773
				end -- 773
			end -- 773
			if projectRoot ~= nil and title ~= nil then -- 773
				return AgentSession.createSession(projectRoot, title, req.body.newSession == true) -- 774
			end -- 773
		end -- 773
	end -- 773
	return invalidArguments -- 772
end) -- 772
HttpServer:post("/agent/session/list", function(req) -- 776
	do -- 777
		local _type_0 = type(req) -- 777
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 777
		if _tab_0 then -- 777
			local projectRoot -- 777
			do -- 777
				local _obj_0 = req.body -- 777
				local _type_1 = type(_obj_0) -- 777
				if "table" == _type_1 or "userdata" == _type_1 then -- 777
					projectRoot = _obj_0.projectRoot -- 777
				end -- 777
			end -- 777
			if projectRoot ~= nil then -- 777
				return AgentSession.listSessions(projectRoot) -- 778
			end -- 777
		end -- 777
	end -- 777
	return invalidArguments -- 776
end) -- 776
HttpServer:post("/agent/session/create-sub", function(req) -- 780
	do -- 781
		local _type_0 = type(req) -- 781
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 781
		if _tab_0 then -- 781
			local parentSessionId -- 781
			do -- 781
				local _obj_0 = req.body -- 781
				local _type_1 = type(_obj_0) -- 781
				if "table" == _type_1 or "userdata" == _type_1 then -- 781
					parentSessionId = _obj_0.parentSessionId -- 781
				end -- 781
			end -- 781
			local title -- 781
			do -- 781
				local _obj_0 = req.body -- 781
				local _type_1 = type(_obj_0) -- 781
				if "table" == _type_1 or "userdata" == _type_1 then -- 781
					title = _obj_0.title -- 781
				end -- 781
			end -- 781
			if parentSessionId ~= nil and title ~= nil then -- 781
				return AgentSession.createSubSession(parentSessionId, title) -- 782
			end -- 781
		end -- 781
	end -- 781
	return invalidArguments -- 780
end) -- 780
HttpServer:post("/agent/session/get", function(req) -- 784
	do -- 785
		local _type_0 = type(req) -- 785
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 785
		if _tab_0 then -- 785
			local sessionId -- 785
			do -- 785
				local _obj_0 = req.body -- 785
				local _type_1 = type(_obj_0) -- 785
				if "table" == _type_1 or "userdata" == _type_1 then -- 785
					sessionId = _obj_0.sessionId -- 785
				end -- 785
			end -- 785
			if sessionId ~= nil then -- 785
				return AgentSession.getSession(sessionId) -- 786
			end -- 785
		end -- 785
	end -- 785
	return invalidArguments -- 784
end) -- 784
HttpServer:post("/agent/vision/asset", function(req) -- 788
	do -- 789
		local _type_0 = type(req) -- 789
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 789
		if _tab_0 then -- 789
			local sessionId -- 789
			do -- 789
				local _obj_0 = req.body -- 789
				local _type_1 = type(_obj_0) -- 789
				if "table" == _type_1 or "userdata" == _type_1 then -- 789
					sessionId = _obj_0.sessionId -- 789
				end -- 789
			end -- 789
			local path -- 789
			do -- 789
				local _obj_0 = req.body -- 789
				local _type_1 = type(_obj_0) -- 789
				if "table" == _type_1 or "userdata" == _type_1 then -- 789
					path = _obj_0.path -- 789
				end -- 789
			end -- 789
			if sessionId ~= nil and path ~= nil then -- 789
				return AgentVisionAssets.getSessionVisionImageFromPath(sessionId, path) -- 790
			end -- 789
		end -- 789
	end -- 789
	return invalidArguments -- 788
end) -- 788
HttpServer:post("/agent/session/mode", function(req) -- 792
	do -- 793
		local _type_0 = type(req) -- 793
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 793
		if _tab_0 then -- 793
			local sessionId -- 793
			do -- 793
				local _obj_0 = req.body -- 793
				local _type_1 = type(_obj_0) -- 793
				if "table" == _type_1 or "userdata" == _type_1 then -- 793
					sessionId = _obj_0.sessionId -- 793
				end -- 793
			end -- 793
			local workMode -- 793
			do -- 793
				local _obj_0 = req.body -- 793
				local _type_1 = type(_obj_0) -- 793
				if "table" == _type_1 or "userdata" == _type_1 then -- 793
					workMode = _obj_0.workMode -- 793
				end -- 793
			end -- 793
			if sessionId ~= nil and workMode ~= nil then -- 793
				return AgentSession.setWorkMode(sessionId, workMode) -- 794
			end -- 793
		end -- 793
	end -- 793
	return invalidArguments -- 792
end) -- 792
HttpServer:post("/agent/session/send", function(req) -- 796
	do -- 797
		local _type_0 = type(req) -- 797
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 797
		if _tab_0 then -- 797
			local sessionId -- 797
			do -- 797
				local _obj_0 = req.body -- 797
				local _type_1 = type(_obj_0) -- 797
				if "table" == _type_1 or "userdata" == _type_1 then -- 797
					sessionId = _obj_0.sessionId -- 797
				end -- 797
			end -- 797
			local prompt -- 797
			do -- 797
				local _obj_0 = req.body -- 797
				local _type_1 = type(_obj_0) -- 797
				if "table" == _type_1 or "userdata" == _type_1 then -- 797
					prompt = _obj_0.prompt -- 797
				end -- 797
			end -- 797
			if sessionId ~= nil and prompt ~= nil then -- 797
				return AgentSession.sendPrompt(sessionId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId, nil, nil, req.body.submission) -- 798
			end -- 797
		end -- 797
	end -- 797
	return invalidArguments -- 796
end) -- 796
HttpServer:post("/agent/session/send-local", function(req) -- 800
	do -- 801
		local _type_0 = type(req) -- 801
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 801
		if _tab_0 then -- 801
			local sessionId -- 801
			do -- 801
				local _obj_0 = req.body -- 801
				local _type_1 = type(_obj_0) -- 801
				if "table" == _type_1 or "userdata" == _type_1 then -- 801
					sessionId = _obj_0.sessionId -- 801
				end -- 801
			end -- 801
			local prompt -- 801
			do -- 801
				local _obj_0 = req.body -- 801
				local _type_1 = type(_obj_0) -- 801
				if "table" == _type_1 or "userdata" == _type_1 then -- 801
					prompt = _obj_0.prompt -- 801
				end -- 801
			end -- 801
			local localAgentConfigId -- 801
			do -- 801
				local _obj_0 = req.body -- 801
				local _type_1 = type(_obj_0) -- 801
				if "table" == _type_1 or "userdata" == _type_1 then -- 801
					localAgentConfigId = _obj_0.localAgentConfigId -- 801
				end -- 801
			end -- 801
			if sessionId ~= nil and prompt ~= nil and localAgentConfigId ~= nil then -- 801
				return AgentSession.sendLocalPrompt(sessionId, prompt, localAgentConfigId, req.body.submission) -- 802
			end -- 801
		end -- 801
	end -- 801
	return invalidArguments -- 800
end) -- 800
HttpServer:post("/agent/session/local/new", function(req) -- 804
	do -- 805
		local _type_0 = type(req) -- 805
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 805
		if _tab_0 then -- 805
			local sessionId -- 805
			do -- 805
				local _obj_0 = req.body -- 805
				local _type_1 = type(_obj_0) -- 805
				if "table" == _type_1 or "userdata" == _type_1 then -- 805
					sessionId = _obj_0.sessionId -- 805
				end -- 805
			end -- 805
			if sessionId ~= nil then -- 805
				return AgentLocalAgent.abandonSession(sessionId) -- 806
			end -- 805
		end -- 805
	end -- 805
	return invalidArguments -- 804
end) -- 804
HttpServer:post("/agent/session/local/info", function(req) -- 808
	do -- 809
		local _type_0 = type(req) -- 809
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 809
		if _tab_0 then -- 809
			local sessionId -- 809
			do -- 809
				local _obj_0 = req.body -- 809
				local _type_1 = type(_obj_0) -- 809
				if "table" == _type_1 or "userdata" == _type_1 then -- 809
					sessionId = _obj_0.sessionId -- 809
				end -- 809
			end -- 809
			if sessionId ~= nil then -- 809
				local info = AgentLocalAgent.getSessionInfo(sessionId) -- 810
				return { -- 811
					success = true, -- 811
					info = info -- 811
				} -- 811
			end -- 809
		end -- 809
	end -- 809
	return invalidArguments -- 808
end) -- 808
HttpServer:post("/agent/session/continue", function(req) -- 813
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
				return AgentSession.continuePrompt(sessionId, req.body.disabledAgentTools, req.body.llmConfigId) -- 815
			end -- 814
		end -- 814
	end -- 814
	return invalidArguments -- 813
end) -- 813
HttpServer:post("/agent/session/finish-handoff", function(req) -- 817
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
				return AgentSession.finishSubSessionHandoff(sessionId, req.body.llmConfigId) -- 819
			end -- 818
		end -- 818
	end -- 818
	return invalidArguments -- 817
end) -- 817
HttpServer:post("/agent/session/resend", function(req) -- 821
	do -- 822
		local _type_0 = type(req) -- 822
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 822
		if _tab_0 then -- 822
			local sessionId -- 822
			do -- 822
				local _obj_0 = req.body -- 822
				local _type_1 = type(_obj_0) -- 822
				if "table" == _type_1 or "userdata" == _type_1 then -- 822
					sessionId = _obj_0.sessionId -- 822
				end -- 822
			end -- 822
			local messageId -- 822
			do -- 822
				local _obj_0 = req.body -- 822
				local _type_1 = type(_obj_0) -- 822
				if "table" == _type_1 or "userdata" == _type_1 then -- 822
					messageId = _obj_0.messageId -- 822
				end -- 822
			end -- 822
			local prompt -- 822
			do -- 822
				local _obj_0 = req.body -- 822
				local _type_1 = type(_obj_0) -- 822
				if "table" == _type_1 or "userdata" == _type_1 then -- 822
					prompt = _obj_0.prompt -- 822
				end -- 822
			end -- 822
			if sessionId ~= nil and messageId ~= nil and prompt ~= nil then -- 822
				return AgentSession.resendPrompt(sessionId, messageId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId) -- 823
			end -- 822
		end -- 822
	end -- 822
	return invalidArguments -- 821
end) -- 821
HttpServer:post("/agent/session/questionnaire/respond", function(req) -- 825
	do -- 826
		local _type_0 = type(req) -- 826
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 826
		if _tab_0 then -- 826
			local sessionId -- 826
			do -- 826
				local _obj_0 = req.body -- 826
				local _type_1 = type(_obj_0) -- 826
				if "table" == _type_1 or "userdata" == _type_1 then -- 826
					sessionId = _obj_0.sessionId -- 826
				end -- 826
			end -- 826
			local questionnaireId -- 826
			do -- 826
				local _obj_0 = req.body -- 826
				local _type_1 = type(_obj_0) -- 826
				if "table" == _type_1 or "userdata" == _type_1 then -- 826
					questionnaireId = _obj_0.questionnaireId -- 826
				end -- 826
			end -- 826
			local answers -- 826
			do -- 826
				local _obj_0 = req.body -- 826
				local _type_1 = type(_obj_0) -- 826
				if "table" == _type_1 or "userdata" == _type_1 then -- 826
					answers = _obj_0.answers -- 826
				end -- 826
			end -- 826
			if sessionId ~= nil and questionnaireId ~= nil and answers ~= nil then -- 826
				return AgentSession.respondQuestionnaire(sessionId, questionnaireId, answers, req.body.llmConfigId) -- 827
			end -- 826
		end -- 826
	end -- 826
	return invalidArguments -- 825
end) -- 825
HttpServer:post("/agent/session/questionnaire/cancel", function(req) -- 829
	do -- 830
		local _type_0 = type(req) -- 830
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 830
		if _tab_0 then -- 830
			local sessionId -- 830
			do -- 830
				local _obj_0 = req.body -- 830
				local _type_1 = type(_obj_0) -- 830
				if "table" == _type_1 or "userdata" == _type_1 then -- 830
					sessionId = _obj_0.sessionId -- 830
				end -- 830
			end -- 830
			local questionnaireId -- 830
			do -- 830
				local _obj_0 = req.body -- 830
				local _type_1 = type(_obj_0) -- 830
				if "table" == _type_1 or "userdata" == _type_1 then -- 830
					questionnaireId = _obj_0.questionnaireId -- 830
				end -- 830
			end -- 830
			if sessionId ~= nil and questionnaireId ~= nil then -- 830
				return AgentSession.cancelQuestionnaire(sessionId, questionnaireId, req.body.llmConfigId) -- 831
			end -- 830
		end -- 830
	end -- 830
	return invalidArguments -- 829
end) -- 829
HttpServer:post("/agent/task/status", function(req) -- 833
	do -- 834
		local _type_0 = type(req) -- 834
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 834
		if _tab_0 then -- 834
			local sessionId -- 834
			do -- 834
				local _obj_0 = req.body -- 834
				local _type_1 = type(_obj_0) -- 834
				if "table" == _type_1 or "userdata" == _type_1 then -- 834
					sessionId = _obj_0.sessionId -- 834
				end -- 834
			end -- 834
			if sessionId ~= nil then -- 834
				local res = AgentSession.getSession(sessionId) -- 835
				if not res.success then -- 836
					return res -- 836
				end -- 836
				local taskId = res.session.currentTaskId -- 837
				local checkpoints -- 838
				if taskId then -- 838
					checkpoints = AgentTools.listCheckpoints(taskId) -- 838
				else -- 838
					checkpoints = { } -- 838
				end -- 838
				return { -- 840
					success = true, -- 840
					session = res.session, -- 841
					relatedSessions = res.relatedSessions, -- 842
					spawnInfo = res.spawnInfo, -- 843
					messages = res.messages, -- 844
					steps = res.steps, -- 845
					checkpoints = checkpoints, -- 846
					pendingQuestionnaire = res.pendingQuestionnaire, -- 847
					hasActivePlan = res.hasActivePlan -- 848
				} -- 839
			end -- 834
		end -- 834
	end -- 834
	return invalidArguments -- 833
end) -- 833
HttpServer:post("/agent/task/running", function() -- 850
	local res = AgentSession.listRunningSessions() -- 851
	if res.success and #res.sessions == 0 then -- 852
		res.sessions = nil -- 853
	end -- 852
	return res -- 854
end) -- 850
HttpServer:post("/agent/task/stop", function(req) -- 856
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
				return AgentSession.stopSessionTask(sessionId) -- 858
			end -- 857
		end -- 857
	end -- 857
	return invalidArguments -- 856
end) -- 856
HttpServer:post("/agent/checkpoint/list", function(req) -- 860
	do -- 861
		local _type_0 = type(req) -- 861
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 861
		if _tab_0 then -- 861
			local taskId -- 861
			do -- 861
				local _obj_0 = req.body -- 861
				local _type_1 = type(_obj_0) -- 861
				if "table" == _type_1 or "userdata" == _type_1 then -- 861
					taskId = _obj_0.taskId -- 861
				end -- 861
			end -- 861
			local sessionId -- 861
			do -- 861
				local _obj_0 = req.body -- 861
				local _type_1 = type(_obj_0) -- 861
				if "table" == _type_1 or "userdata" == _type_1 then -- 861
					sessionId = _obj_0.sessionId -- 861
				end -- 861
			end -- 861
			if sessionId ~= nil then -- 861
				if not taskId and sessionId then -- 862
					taskId = AgentSession.getCurrentTaskId(sessionId) -- 863
				end -- 862
				if not taskId then -- 864
					return { -- 864
						success = false, -- 864
						message = "task not found" -- 864
					} -- 864
				end -- 864
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 865
				if not access.success then -- 866
					return access -- 866
				end -- 866
				return { -- 868
					success = true, -- 868
					taskId = taskId, -- 869
					checkpoints = AgentTools.listCheckpoints(taskId) -- 870
				} -- 867
			end -- 861
		end -- 861
	end -- 861
	return invalidArguments -- 860
end) -- 860
HttpServer:post("/agent/checkpoint/diff", function(req) -- 872
	do -- 873
		local _type_0 = type(req) -- 873
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 873
		if _tab_0 then -- 873
			local sessionId -- 873
			do -- 873
				local _obj_0 = req.body -- 873
				local _type_1 = type(_obj_0) -- 873
				if "table" == _type_1 or "userdata" == _type_1 then -- 873
					sessionId = _obj_0.sessionId -- 873
				end -- 873
			end -- 873
			local checkpointId -- 873
			do -- 873
				local _obj_0 = req.body -- 873
				local _type_1 = type(_obj_0) -- 873
				if "table" == _type_1 or "userdata" == _type_1 then -- 873
					checkpointId = _obj_0.checkpointId -- 873
				end -- 873
			end -- 873
			if sessionId ~= nil and checkpointId ~= nil then -- 873
				if not (checkpointId > 0) then -- 874
					return { -- 874
						success = false, -- 874
						message = "invalid checkpointId" -- 874
					} -- 874
				end -- 874
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 875
				if not access.success then -- 876
					return access -- 876
				end -- 876
				return AgentTools.getCheckpointDiff(checkpointId) -- 877
			end -- 873
		end -- 873
	end -- 873
	return invalidArguments -- 872
end) -- 872
HttpServer:post("/agent/task/diff", function(req) -- 879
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
			local taskId -- 880
			do -- 880
				local _obj_0 = req.body -- 880
				local _type_1 = type(_obj_0) -- 880
				if "table" == _type_1 or "userdata" == _type_1 then -- 880
					taskId = _obj_0.taskId -- 880
				end -- 880
			end -- 880
			if sessionId ~= nil and taskId ~= nil then -- 880
				if not (taskId > 0) then -- 881
					return { -- 881
						success = false, -- 881
						message = "invalid taskId" -- 881
					} -- 881
				end -- 881
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 882
				if not access.success then -- 883
					return access -- 883
				end -- 883
				return AgentTools.getTaskChangeSetDiff(taskId) -- 884
			end -- 880
		end -- 880
	end -- 880
	return invalidArguments -- 879
end) -- 879
HttpServer:post("/agent/checkpoint/rollback", function(req) -- 886
	do -- 887
		local _type_0 = type(req) -- 887
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 887
		if _tab_0 then -- 887
			local sessionId -- 887
			do -- 887
				local _obj_0 = req.body -- 887
				local _type_1 = type(_obj_0) -- 887
				if "table" == _type_1 or "userdata" == _type_1 then -- 887
					sessionId = _obj_0.sessionId -- 887
				end -- 887
			end -- 887
			local checkpointId -- 887
			do -- 887
				local _obj_0 = req.body -- 887
				local _type_1 = type(_obj_0) -- 887
				if "table" == _type_1 or "userdata" == _type_1 then -- 887
					checkpointId = _obj_0.checkpointId -- 887
				end -- 887
			end -- 887
			if sessionId ~= nil and checkpointId ~= nil then -- 887
				if not (checkpointId > 0) then -- 888
					return { -- 888
						success = false, -- 888
						message = "invalid checkpointId" -- 888
					} -- 888
				end -- 888
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 889
				if not access.success then -- 890
					return access -- 890
				end -- 890
				local rollbackRes = AgentTools.rollbackCheckpoint(checkpointId, access.session.projectRoot) -- 891
				if not rollbackRes.success then -- 892
					return rollbackRes -- 892
				end -- 892
				return { -- 894
					success = true, -- 894
					checkpointId = rollbackRes.checkpointId -- 895
				} -- 893
			end -- 887
		end -- 887
	end -- 887
	return invalidArguments -- 886
end) -- 886
HttpServer:post("/agent/task/rollback", function(req) -- 897
	do -- 898
		local _type_0 = type(req) -- 898
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 898
		if _tab_0 then -- 898
			local sessionId -- 898
			do -- 898
				local _obj_0 = req.body -- 898
				local _type_1 = type(_obj_0) -- 898
				if "table" == _type_1 or "userdata" == _type_1 then -- 898
					sessionId = _obj_0.sessionId -- 898
				end -- 898
			end -- 898
			local taskId -- 898
			do -- 898
				local _obj_0 = req.body -- 898
				local _type_1 = type(_obj_0) -- 898
				if "table" == _type_1 or "userdata" == _type_1 then -- 898
					taskId = _obj_0.taskId -- 898
				end -- 898
			end -- 898
			if sessionId ~= nil and taskId ~= nil then -- 898
				if not (taskId > 0) then -- 899
					return { -- 899
						success = false, -- 899
						message = "invalid taskId" -- 899
					} -- 899
				end -- 899
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 900
				if not access.success then -- 901
					return access -- 901
				end -- 901
				local rollbackRes = AgentTools.rollbackTaskChangeSet(taskId, access.session.projectRoot) -- 902
				if not rollbackRes.success then -- 903
					return rollbackRes -- 903
				end -- 903
				return { -- 905
					success = true, -- 905
					taskId = rollbackRes.taskId, -- 906
					checkpointId = rollbackRes.checkpointId, -- 907
					checkpointCount = rollbackRes.checkpointCount -- 908
				} -- 904
			end -- 898
		end -- 898
	end -- 898
	return invalidArguments -- 897
end) -- 897
local getSearchPath -- 910
getSearchPath = function(file) -- 910
	do -- 911
		local dir = getProjectDirFromFile(file) -- 911
		if dir then -- 911
			return Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 912
		end -- 911
	end -- 911
	return "" -- 910
end -- 910
local getSearchFolders -- 914
getSearchFolders = function(file) -- 914
	do -- 915
		local dir = getProjectDirFromFile(file) -- 915
		if dir then -- 915
			return { -- 917
				Path(dir, "Script"), -- 917
				dir -- 918
			} -- 916
		end -- 915
	end -- 915
	return { } -- 914
end -- 914
local disabledCheckForLua = { -- 921
	"incompatible number of returns", -- 921
	"unknown", -- 922
	"cannot index", -- 923
	"module not found", -- 924
	"don't know how to resolve", -- 925
	"ContainerItem", -- 926
	"cannot resolve a type", -- 927
	"invalid key", -- 928
	"inconsistent index type", -- 929
	"cannot use operator", -- 930
	"attempting ipairs loop", -- 931
	"expects record or nominal", -- 932
	"variable is not being assigned", -- 933
	"<invalid type>", -- 934
	"<any type>", -- 935
	"using the '#' operator", -- 936
	"can't match a record", -- 937
	"redeclaration of variable", -- 938
	"cannot apply pairs", -- 939
	"not a function", -- 940
	"to%-be%-closed" -- 941
} -- 920
local yueCheck -- 943
yueCheck = function(file, content, lax) -- 943
	local isTIC80, tic80APIs = CheckTIC80Code(content) -- 944
	if isTIC80 then -- 945
		content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 946
	end -- 945
	local searchPath = getSearchPath(file) -- 947
	local checkResult, luaCodes = yue.checkAsync(content, searchPath, lax) -- 948
	local info = { } -- 949
	local globals = { } -- 950
	for _index_0 = 1, #checkResult do -- 951
		local _des_0 = checkResult[_index_0] -- 951
		local t, msg, line, col = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 951
		if "error" == t then -- 952
			info[#info + 1] = { -- 953
				"syntax", -- 953
				file, -- 953
				line, -- 953
				col, -- 953
				msg -- 953
			} -- 953
		elseif "global" == t then -- 954
			globals[#globals + 1] = { -- 955
				msg, -- 955
				line, -- 955
				col -- 955
			} -- 955
		end -- 952
	end -- 951
	if luaCodes then -- 956
		local success, lintResult = LintYueGlobals(luaCodes, globals, false) -- 957
		if success then -- 958
			luaCodes = luaCodes:gsub("%s*local%s*_ENV%s*=%s*Dora%([^%)]-%)[^\n\r]+[\n\r%s]*", "\n") -- 959
			if not (lintResult == "") then -- 960
				lintResult = lintResult .. "\n" -- 960
			end -- 960
			luaCodes = "-- [yue]: " .. tostring(file) .. "\n" .. tostring(lintResult) .. luaCodes -- 961
		else -- 962
			for _index_0 = 1, #lintResult do -- 962
				local _des_0 = lintResult[_index_0] -- 962
				local name, line, col = _des_0[1], _des_0[2], _des_0[3] -- 962
				if isTIC80 and tic80APIs[name] then -- 963
					goto _continue_0 -- 963
				end -- 963
				info[#info + 1] = { -- 964
					"syntax", -- 964
					file, -- 964
					line, -- 964
					col, -- 964
					"invalid global variable" -- 964
				} -- 964
				::_continue_0:: -- 963
			end -- 962
		end -- 958
	end -- 956
	return luaCodes, info -- 965
end -- 943
local luaCheck -- 967
luaCheck = function(file, content) -- 967
	local res, err = load(content, "check") -- 968
	if not res then -- 969
		local line, msg = err:match(".*:(%d+):%s*(.*)") -- 970
		return { -- 971
			success = false, -- 971
			info = { -- 971
				{ -- 971
					"syntax", -- 971
					file, -- 971
					tonumber(line), -- 971
					0, -- 971
					msg -- 971
				} -- 971
			} -- 971
		} -- 971
	end -- 969
	local success, info = teal.checkAsync(content, file, true, "") -- 972
	if info then -- 973
		do -- 974
			local _accum_0 = { } -- 974
			local _len_0 = 1 -- 974
			for _index_0 = 1, #info do -- 974
				local item = info[_index_0] -- 974
				local useCheck = true -- 975
				if item[1] == "global" and "string" == type(item[5]) and item[5]:match("^cannot create global variable '__TS__") then -- 978
					goto _continue_0 -- 978
				end -- 978
				if item[1] ~= "global" and not item[5]:match("unused") then -- 979
					for _index_1 = 1, #disabledCheckForLua do -- 980
						local check = disabledCheckForLua[_index_1] -- 980
						if item[5]:match(check) then -- 981
							useCheck = false -- 982
						end -- 981
					end -- 980
				end -- 979
				if not useCheck then -- 983
					goto _continue_0 -- 983
				end -- 983
				do -- 984
					local _exp_0 = item[1] -- 984
					if "global" == _exp_0 then -- 985
						item[1] = "syntax" -- 986
					elseif "type" == _exp_0 then -- 987
						item[1] = "warning" -- 988
					elseif "parsing" == _exp_0 or "syntax" == _exp_0 then -- 989
						goto _continue_0 -- 990
					end -- 984
				end -- 984
				_accum_0[_len_0] = item -- 991
				_len_0 = _len_0 + 1 -- 975
				::_continue_0:: -- 975
			end -- 974
			info = _accum_0 -- 974
		end -- 974
		local hasHardError = false -- 996
		for _index_0 = 1, #info do -- 997
			local item = info[_index_0] -- 997
			if item[1] ~= "warning" then -- 998
				hasHardError = true -- 999
				break -- 1000
			end -- 998
		end -- 997
		if not hasHardError then -- 1001
			info = nil -- 1002
			success = true -- 1003
		end -- 1001
	end -- 973
	return { -- 1004
		success = success, -- 1004
		info = info -- 1004
	} -- 1004
end -- 967
local luaCheckWithLineInfo -- 1006
luaCheckWithLineInfo = function(file, luaCodes) -- 1006
	local res = luaCheck(file, luaCodes) -- 1007
	local info = { } -- 1008
	if not res.success then -- 1009
		local current = 1 -- 1010
		local lastLine = 1 -- 1011
		local lineMap = { } -- 1012
		for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1013
			local num = lineCode:match("--%s*(%d+)%s*$") -- 1014
			if num then -- 1015
				lastLine = tonumber(num) -- 1016
			end -- 1015
			lineMap[current] = lastLine -- 1017
			current = current + 1 -- 1018
		end -- 1013
		local _list_0 = res.info -- 1019
		for _index_0 = 1, #_list_0 do -- 1019
			local item = _list_0[_index_0] -- 1019
			item[3] = lineMap[item[3]] or 0 -- 1020
			item[4] = 0 -- 1021
			info[#info + 1] = item -- 1022
		end -- 1019
		return false, info -- 1023
	end -- 1009
	return true, info -- 1024
end -- 1006
local getCompiledYueLine -- 1026
getCompiledYueLine = function(content, line, row, file, lax) -- 1026
	local luaCodes = yueCheck(file, content, lax) -- 1027
	if not luaCodes then -- 1028
		return nil -- 1028
	end -- 1028
	local current = 1 -- 1029
	local lastLine = 1 -- 1030
	local targetLine = line:gsub("::", "\\"):gsub(":", "="):gsub("\\", ":"):match("[%w_%.:]+$") -- 1031
	local targetRow = nil -- 1032
	local lineMap = { } -- 1033
	for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1034
		local num = lineCode:match("--%s*(%d+)%s*$") -- 1035
		if num then -- 1036
			lastLine = tonumber(num) -- 1036
		end -- 1036
		lineMap[current] = lastLine -- 1037
		if row <= lastLine and not targetRow then -- 1038
			targetRow = current -- 1039
			break -- 1040
		end -- 1038
		current = current + 1 -- 1041
	end -- 1034
	targetRow = current -- 1042
	if targetLine and targetRow then -- 1043
		return luaCodes, targetLine, targetRow, lineMap -- 1044
	else -- 1046
		return nil -- 1046
	end -- 1043
end -- 1026
local godotCheckAsync -- 1048
godotCheckAsync = function(file, content, coalesce) -- 1048
	if coalesce == nil then -- 1048
		coalesce = true -- 1048
	end -- 1048
	if not (type(file) == "string" and Content:isAbsolutePath(file) and type(content) == "string") then -- 1049
		return { -- 1049
			success = false, -- 1049
			info = { -- 1049
				{ -- 1049
					"syntax", -- 1049
					tostring(file), -- 1049
					1, -- 1049
					0, -- 1049
					"Invalid Godot check request" -- 1049
				} -- 1049
			} -- 1049
		} -- 1049
	end -- 1049
	local releaseAgent = AgentHost.acquire() -- 1050
	local _ <close> = setmetatable({ }, { -- 1051
		__close = function() -- 1051
			return releaseAgent() -- 1051
		end -- 1051
	}) -- 1051
	local GodotBuild = require("Agent.Tool.GodotBuild") -- 1052
	local project = GodotBuild.findGodotProject(Content.writablePath, file) or GodotBuild.findGodotProject(Content.assetPath, file) -- 1053
	if not project then -- 1054
		return { -- 1054
			success = false, -- 1054
			info = { -- 1054
				{ -- 1054
					"syntax", -- 1054
					file, -- 1054
					1, -- 1054
					0, -- 1054
					"Godot file does not belong to a project with project.godot" -- 1054
				} -- 1054
			} -- 1054
		} -- 1054
	end -- 1054
	local GodotCheck = require("Agent.Tool.GodotCheck") -- 1055
	local result -- 1056
	local onFulfilled -- 1057
	onFulfilled = function(_, value) -- 1057
		result = value -- 1057
	end -- 1057
	local onRejected -- 1058
	onRejected = function(_, err) -- 1058
		result = { -- 1058
			success = false, -- 1058
			info = { -- 1058
				{ -- 1058
					"tool", -- 1058
					file, -- 1058
					1, -- 1058
					0, -- 1058
					tostring(err) -- 1058
				} -- 1058
			} -- 1058
		} -- 1058
	end -- 1058
	local promise = GodotCheck.checkGodotFile(project, file, content, coalesce) -- 1059
	promise["then"](promise, onFulfilled, onRejected) -- 1060
	wait(function() -- 1061
		return result ~= nil -- 1061
	end) -- 1061
	return result -- 1062
end -- 1048
HttpServer:postSchedule("/check", function(req) -- 1064
	do -- 1065
		local _type_0 = type(req) -- 1065
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1065
		if _tab_0 then -- 1065
			local file -- 1065
			do -- 1065
				local _obj_0 = req.body -- 1065
				local _type_1 = type(_obj_0) -- 1065
				if "table" == _type_1 or "userdata" == _type_1 then -- 1065
					file = _obj_0.file -- 1065
				end -- 1065
			end -- 1065
			local content -- 1065
			do -- 1065
				local _obj_0 = req.body -- 1065
				local _type_1 = type(_obj_0) -- 1065
				if "table" == _type_1 or "userdata" == _type_1 then -- 1065
					content = _obj_0.content -- 1065
				end -- 1065
			end -- 1065
			if file ~= nil and content ~= nil then -- 1065
				local ext = Path:getExt(file) -- 1066
				if "gd" == ext or "tscn" == ext or "tres" == ext or "gdshader" == ext or "gdshaderinc" == ext then -- 1067
					return godotCheckAsync(file, content) -- 1068
				elseif "tl" == ext then -- 1069
					local searchPath = getSearchPath(file) -- 1070
					do -- 1071
						local isTIC80 = CheckTIC80Code(content) -- 1071
						if isTIC80 then -- 1071
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1072
						end -- 1071
					end -- 1071
					local success, info = teal.checkAsync(content, file, false, searchPath) -- 1073
					return { -- 1074
						success = success, -- 1074
						info = info -- 1074
					} -- 1074
				elseif "lua" == ext then -- 1075
					do -- 1076
						local isTIC80 = CheckTIC80Code(content) -- 1076
						if isTIC80 then -- 1076
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1077
						end -- 1076
					end -- 1076
					return luaCheck(file, content) -- 1078
				elseif "yue" == ext then -- 1079
					local luaCodes, info = yueCheck(file, content, false) -- 1080
					local success = luaCodes ~= nil -- 1081
					if luaCodes then -- 1082
						local luaSuccess, luaInfo = luaCheckWithLineInfo(file, luaCodes) -- 1083
						do -- 1084
							local _tab_1 = { } -- 1084
							local _idx_0 = #_tab_1 + 1 -- 1084
							for _index_0 = 1, #info do -- 1084
								local _value_0 = info[_index_0] -- 1084
								_tab_1[_idx_0] = _value_0 -- 1084
								_idx_0 = _idx_0 + 1 -- 1084
							end -- 1084
							local _idx_1 = #_tab_1 + 1 -- 1084
							for _index_0 = 1, #luaInfo do -- 1084
								local _value_0 = luaInfo[_index_0] -- 1084
								_tab_1[_idx_1] = _value_0 -- 1084
								_idx_1 = _idx_1 + 1 -- 1084
							end -- 1084
							info = _tab_1 -- 1084
						end -- 1084
						success = success and luaSuccess -- 1085
					end -- 1082
					if #info > 0 then -- 1086
						return { -- 1087
							success = success, -- 1087
							info = info -- 1087
						} -- 1087
					else -- 1089
						return { -- 1089
							success = success -- 1089
						} -- 1089
					end -- 1086
				elseif "xml" == ext then -- 1090
					local success, result = xml.check(content) -- 1091
					if success then -- 1092
						local info -- 1093
						success, info = luaCheckWithLineInfo(file, result) -- 1093
						if #info > 0 then -- 1094
							return { -- 1095
								success = success, -- 1095
								info = info -- 1095
							} -- 1095
						else -- 1097
							return { -- 1097
								success = success -- 1097
							} -- 1097
						end -- 1094
					else -- 1099
						local info -- 1099
						do -- 1099
							local _accum_0 = { } -- 1099
							local _len_0 = 1 -- 1099
							for _index_0 = 1, #result do -- 1099
								local _des_0 = result[_index_0] -- 1099
								local row, err = _des_0[1], _des_0[2] -- 1099
								_accum_0[_len_0] = { -- 1100
									"syntax", -- 1100
									file, -- 1100
									row, -- 1100
									0, -- 1100
									err -- 1100
								} -- 1100
								_len_0 = _len_0 + 1 -- 1100
							end -- 1099
							info = _accum_0 -- 1099
						end -- 1099
						return { -- 1101
							success = false, -- 1101
							info = info -- 1101
						} -- 1101
					end -- 1092
				end -- 1067
			end -- 1065
		end -- 1065
	end -- 1065
	return { -- 1064
		success = true -- 1064
	} -- 1064
end) -- 1064
HttpServer:post("/body/parse", function(req) -- 1103
	do -- 1104
		local _type_0 = type(req) -- 1104
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1104
		if _tab_0 then -- 1104
			local file -- 1104
			do -- 1104
				local _obj_0 = req.body -- 1104
				local _type_1 = type(_obj_0) -- 1104
				if "table" == _type_1 or "userdata" == _type_1 then -- 1104
					file = _obj_0.file -- 1104
				end -- 1104
			end -- 1104
			local content -- 1104
			do -- 1104
				local _obj_0 = req.body -- 1104
				local _type_1 = type(_obj_0) -- 1104
				if "table" == _type_1 or "userdata" == _type_1 then -- 1104
					content = _obj_0.content -- 1104
				end -- 1104
			end -- 1104
			if file ~= nil and content ~= nil then -- 1104
				if not (file:sub(-6) == ".b.lua") then -- 1105
					return { -- 1106
						success = false, -- 1106
						phase = "request", -- 1106
						message = "only .b.lua files can be converted" -- 1106
					} -- 1106
				end -- 1105
				local loader, err = load("_ENV = {}\n" .. content) -- 1107
				if not loader then -- 1108
					return { -- 1109
						success = false, -- 1109
						phase = "parse", -- 1109
						message = tostring(err) -- 1109
					} -- 1109
				end -- 1108
				local ok, data = pcall(loader) -- 1110
				if not ok then -- 1111
					return { -- 1112
						success = false, -- 1112
						phase = "execute", -- 1112
						message = tostring(data) -- 1112
					} -- 1112
				end -- 1111
				if not ("table" == type(data) and data[1] == "Array") then -- 1113
					return { -- 1114
						success = false, -- 1114
						phase = "validate", -- 1114
						message = "body lua root must be {\"Array\", ...}" -- 1114
					} -- 1114
				end -- 1113
				local text, jsonErr = json.encode(data, false, true) -- 1115
				if not text then -- 1116
					return { -- 1117
						success = false, -- 1117
						phase = "encode", -- 1117
						message = tostring(jsonErr) -- 1117
					} -- 1117
				end -- 1116
				return { -- 1118
					success = true, -- 1118
					json = text -- 1118
				} -- 1118
			end -- 1104
		end -- 1104
	end -- 1104
	return { -- 1103
		success = false, -- 1103
		phase = "request", -- 1103
		message = "invalid request" -- 1103
	} -- 1103
end) -- 1103
local updateInferedDesc -- 1120
updateInferedDesc = function(infered) -- 1120
	if not infered.key or infered.key == "" or infered.desc:match("^polymorphic function %(with types ") then -- 1121
		return -- 1121
	end -- 1121
	local key, row = infered.key, infered.row -- 1122
	local codes = Content:loadAsync(key) -- 1123
	if codes then -- 1123
		local comments = { } -- 1124
		local line = 0 -- 1125
		local skipping = false -- 1126
		for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1127
			line = line + 1 -- 1128
			if line >= row then -- 1129
				break -- 1129
			end -- 1129
			if lineCode:match("^%s*%-%- @") then -- 1130
				skipping = true -- 1131
				goto _continue_0 -- 1132
			end -- 1130
			local result = lineCode:match("^%s*%-%- (.+)") -- 1133
			if result then -- 1133
				if not skipping then -- 1134
					comments[#comments + 1] = result -- 1134
				end -- 1134
			elseif #comments > 0 then -- 1135
				comments = { } -- 1136
				skipping = false -- 1137
			end -- 1133
			::_continue_0:: -- 1128
		end -- 1127
		infered.doc = table.concat(comments, "\n") -- 1138
	end -- 1123
end -- 1120
HttpServer:postSchedule("/infer", function(req) -- 1140
	do -- 1141
		local _type_0 = type(req) -- 1141
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1141
		if _tab_0 then -- 1141
			local lang -- 1141
			do -- 1141
				local _obj_0 = req.body -- 1141
				local _type_1 = type(_obj_0) -- 1141
				if "table" == _type_1 or "userdata" == _type_1 then -- 1141
					lang = _obj_0.lang -- 1141
				end -- 1141
			end -- 1141
			local file -- 1141
			do -- 1141
				local _obj_0 = req.body -- 1141
				local _type_1 = type(_obj_0) -- 1141
				if "table" == _type_1 or "userdata" == _type_1 then -- 1141
					file = _obj_0.file -- 1141
				end -- 1141
			end -- 1141
			local content -- 1141
			do -- 1141
				local _obj_0 = req.body -- 1141
				local _type_1 = type(_obj_0) -- 1141
				if "table" == _type_1 or "userdata" == _type_1 then -- 1141
					content = _obj_0.content -- 1141
				end -- 1141
			end -- 1141
			local line -- 1141
			do -- 1141
				local _obj_0 = req.body -- 1141
				local _type_1 = type(_obj_0) -- 1141
				if "table" == _type_1 or "userdata" == _type_1 then -- 1141
					line = _obj_0.line -- 1141
				end -- 1141
			end -- 1141
			local row -- 1141
			do -- 1141
				local _obj_0 = req.body -- 1141
				local _type_1 = type(_obj_0) -- 1141
				if "table" == _type_1 or "userdata" == _type_1 then -- 1141
					row = _obj_0.row -- 1141
				end -- 1141
			end -- 1141
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1141
				local searchPath = getSearchPath(file) -- 1142
				if "tl" == lang or "lua" == lang then -- 1143
					if CheckTIC80Code(content) then -- 1144
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1145
					end -- 1144
					local infered = teal.inferAsync(content, line, row, searchPath) -- 1146
					if (infered ~= nil) then -- 1147
						updateInferedDesc(infered) -- 1148
						return { -- 1149
							success = true, -- 1149
							infered = infered -- 1149
						} -- 1149
					end -- 1147
				elseif "yue" == lang then -- 1150
					local luaCodes, targetLine, targetRow, lineMap = getCompiledYueLine(content, line, row, file, true) -- 1151
					if not luaCodes then -- 1152
						return { -- 1152
							success = false -- 1152
						} -- 1152
					end -- 1152
					local infered = teal.inferAsync(luaCodes, targetLine, targetRow, searchPath) -- 1153
					if (infered ~= nil) then -- 1154
						local col -- 1155
						file, row, col = infered.file, infered.row, infered.col -- 1155
						if file == "" and row > 0 and col > 0 then -- 1156
							infered.row = lineMap[row] or 0 -- 1157
							infered.col = 0 -- 1158
						end -- 1156
						updateInferedDesc(infered) -- 1159
						return { -- 1160
							success = true, -- 1160
							infered = infered -- 1160
						} -- 1160
					end -- 1154
				end -- 1143
			end -- 1141
		end -- 1141
	end -- 1141
	return { -- 1140
		success = false -- 1140
	} -- 1140
end) -- 1140
local _anon_func_3 = function(doc) -- 1221
	local _accum_0 = { } -- 1221
	local _len_0 = 1 -- 1221
	local _list_0 = doc.params -- 1221
	for _index_0 = 1, #_list_0 do -- 1221
		local param = _list_0[_index_0] -- 1221
		_accum_0[_len_0] = param.name -- 1221
		_len_0 = _len_0 + 1 -- 1221
	end -- 1221
	return _accum_0 -- 1221
end -- 1221
local getParamDocs -- 1162
getParamDocs = function(signatures) -- 1162
	if not (signatures and #signatures > 0) then -- 1163
		return nil -- 1163
	end -- 1163
	local docs = { } -- 1164
	do -- 1165
		local codes = Content:loadAsync(signatures[1].file) -- 1165
		if codes then -- 1165
			local comments = { } -- 1166
			local params = { } -- 1167
			local line = 0 -- 1168
			local returnType = nil -- 1169
			for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1170
				line = line + 1 -- 1171
				local needBreak = true -- 1172
				for i, _des_0 in ipairs(signatures) do -- 1173
					local row = _des_0.row -- 1173
					if line >= row and not (docs[i] ~= nil) then -- 1174
						if #comments > 0 or #params > 0 or returnType then -- 1175
							docs[i] = { -- 1177
								doc = table.concat(comments, "  \n"), -- 1177
								returnType = returnType -- 1178
							} -- 1176
							if #params > 0 then -- 1180
								docs[i].params = params -- 1180
							end -- 1180
						else -- 1182
							docs[i] = false -- 1182
						end -- 1175
					end -- 1174
					if not docs[i] then -- 1183
						needBreak = false -- 1183
					end -- 1183
				end -- 1173
				if needBreak then -- 1184
					break -- 1184
				end -- 1184
				local result = lineCode:match("%s*%-%- (.+)") -- 1185
				if result then -- 1185
					local name, typ, desc = result:match("^@param%s*([%w_]+)%s*%(([^%)]-)%)%s*(.+)") -- 1186
					if not name then -- 1187
						name, typ, desc = result:match("^@param%s*(%.%.%.)%s*%(([^%)]-)%)%s*(.+)") -- 1188
					end -- 1187
					if name then -- 1189
						local pname = name -- 1190
						if desc:match("%[optional%]") or desc:match("%[可选%]") then -- 1191
							pname = pname .. "?" -- 1191
						end -- 1191
						params[#params + 1] = { -- 1193
							name = tostring(pname) .. ": " .. tostring(typ), -- 1193
							desc = "**" .. tostring(name) .. "**: " .. tostring(desc) -- 1194
						} -- 1192
					else -- 1197
						typ = result:match("^@return%s*%(([^%)]-)%)") -- 1197
						if typ then -- 1197
							if returnType then -- 1198
								returnType = returnType .. ", " .. typ -- 1199
							else -- 1201
								returnType = typ -- 1201
							end -- 1198
							result = result:gsub("@return", "**return:**") -- 1202
						end -- 1197
						comments[#comments + 1] = result -- 1203
					end -- 1189
				elseif #comments > 0 then -- 1204
					comments = { } -- 1205
					params = { } -- 1206
					returnType = nil -- 1207
				end -- 1185
			end -- 1170
		end -- 1165
	end -- 1165
	local results = { } -- 1208
	for i, signature in ipairs(signatures) do -- 1209
		local item = { -- 1211
			desc = signature.desc, -- 1211
			doc = "", -- 1212
			file = signature.file, -- 1213
			row = signature.row, -- 1214
			col = signature.col -- 1215
		} -- 1210
		do -- 1217
			local doc = docs[i] -- 1217
			if doc then -- 1217
				item.doc = doc.doc -- 1218
				if doc.params then -- 1219
					item.params = doc.params -- 1220
					item.desc = "function(" .. tostring(table.concat(_anon_func_3(doc), ', ')) .. ")" -- 1221
				elseif doc.returnType then -- 1222
					item.desc = "function()" -- 1223
				end -- 1219
				if doc.returnType then -- 1224
					item.desc = item.desc .. ": " .. tostring(doc.returnType) -- 1224
				end -- 1224
			end -- 1217
		end -- 1217
		results[#results + 1] = item -- 1225
	end -- 1209
	return results -- 1226
end -- 1162
HttpServer:postSchedule("/signature", function(req) -- 1228
	do -- 1229
		local _type_0 = type(req) -- 1229
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1229
		if _tab_0 then -- 1229
			local lang -- 1229
			do -- 1229
				local _obj_0 = req.body -- 1229
				local _type_1 = type(_obj_0) -- 1229
				if "table" == _type_1 or "userdata" == _type_1 then -- 1229
					lang = _obj_0.lang -- 1229
				end -- 1229
			end -- 1229
			local file -- 1229
			do -- 1229
				local _obj_0 = req.body -- 1229
				local _type_1 = type(_obj_0) -- 1229
				if "table" == _type_1 or "userdata" == _type_1 then -- 1229
					file = _obj_0.file -- 1229
				end -- 1229
			end -- 1229
			local content -- 1229
			do -- 1229
				local _obj_0 = req.body -- 1229
				local _type_1 = type(_obj_0) -- 1229
				if "table" == _type_1 or "userdata" == _type_1 then -- 1229
					content = _obj_0.content -- 1229
				end -- 1229
			end -- 1229
			local line -- 1229
			do -- 1229
				local _obj_0 = req.body -- 1229
				local _type_1 = type(_obj_0) -- 1229
				if "table" == _type_1 or "userdata" == _type_1 then -- 1229
					line = _obj_0.line -- 1229
				end -- 1229
			end -- 1229
			local row -- 1229
			do -- 1229
				local _obj_0 = req.body -- 1229
				local _type_1 = type(_obj_0) -- 1229
				if "table" == _type_1 or "userdata" == _type_1 then -- 1229
					row = _obj_0.row -- 1229
				end -- 1229
			end -- 1229
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1229
				local searchPath = getSearchPath(file) -- 1230
				if "tl" == lang or "lua" == lang then -- 1231
					if CheckTIC80Code(content) then -- 1232
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1233
					end -- 1232
					local signatures = teal.getSignatureAsync(content, line, row, searchPath) -- 1234
					if signatures then -- 1234
						signatures = getParamDocs(signatures) -- 1235
						if signatures then -- 1235
							return { -- 1236
								success = true, -- 1236
								signatures = signatures -- 1236
							} -- 1236
						end -- 1235
					end -- 1234
				elseif "yue" == lang then -- 1237
					local luaCodes, targetLine, targetRow, _lineMap = getCompiledYueLine(content, line, row, file, true) -- 1238
					if not luaCodes then -- 1239
						return { -- 1239
							success = false -- 1239
						} -- 1239
					end -- 1239
					do -- 1240
						local chainOp, chainCall = line:match("[^%w_]([%.\\])([^%.\\]+)$") -- 1240
						if chainOp then -- 1240
							local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1241
							if withVar then -- 1241
								targetLine = withVar .. (chainOp == '\\' and ':' or '.') .. chainCall -- 1242
							end -- 1241
						end -- 1240
					end -- 1240
					local signatures = teal.getSignatureAsync(luaCodes, targetLine, targetRow, searchPath) -- 1243
					if signatures then -- 1243
						signatures = getParamDocs(signatures) -- 1244
						if signatures then -- 1244
							return { -- 1245
								success = true, -- 1245
								signatures = signatures -- 1245
							} -- 1245
						end -- 1244
					else -- 1246
						signatures = teal.getSignatureAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1246
						if signatures then -- 1246
							signatures = getParamDocs(signatures) -- 1247
							if signatures then -- 1247
								return { -- 1248
									success = true, -- 1248
									signatures = signatures -- 1248
								} -- 1248
							end -- 1247
						end -- 1246
					end -- 1243
				end -- 1231
			end -- 1229
		end -- 1229
	end -- 1229
	return { -- 1228
		success = false -- 1228
	} -- 1228
end) -- 1228
local luaKeywords = { -- 1251
	'and', -- 1251
	'break', -- 1252
	'do', -- 1253
	'else', -- 1254
	'elseif', -- 1255
	'end', -- 1256
	'false', -- 1257
	'for', -- 1258
	'function', -- 1259
	'goto', -- 1260
	'if', -- 1261
	'in', -- 1262
	'local', -- 1263
	'nil', -- 1264
	'not', -- 1265
	'or', -- 1266
	'repeat', -- 1267
	'return', -- 1268
	'then', -- 1269
	'true', -- 1270
	'until', -- 1271
	'while' -- 1272
} -- 1250
local tealKeywords = { -- 1276
	'record', -- 1276
	'as', -- 1277
	'is', -- 1278
	'type', -- 1279
	'embed', -- 1280
	'enum', -- 1281
	'global', -- 1282
	'any', -- 1283
	'boolean', -- 1284
	'integer', -- 1285
	'number', -- 1286
	'string', -- 1287
	'thread' -- 1288
} -- 1275
local yueKeywords = { -- 1292
	"and", -- 1292
	"break", -- 1293
	"do", -- 1294
	"else", -- 1295
	"elseif", -- 1296
	"false", -- 1297
	"for", -- 1298
	"goto", -- 1299
	"if", -- 1300
	"in", -- 1301
	"local", -- 1302
	"nil", -- 1303
	"not", -- 1304
	"or", -- 1305
	"repeat", -- 1306
	"return", -- 1307
	"then", -- 1308
	"true", -- 1309
	"until", -- 1310
	"while", -- 1311
	"as", -- 1312
	"class", -- 1313
	"continue", -- 1314
	"export", -- 1315
	"extends", -- 1316
	"from", -- 1317
	"global", -- 1318
	"import", -- 1319
	"macro", -- 1320
	"switch", -- 1321
	"try", -- 1322
	"unless", -- 1323
	"using", -- 1324
	"when", -- 1325
	"with" -- 1326
} -- 1291
local _anon_func_4 = function(f) -- 1362
	local _val_0 = Path:getExt(f) -- 1362
	return "ttf" == _val_0 or "otf" == _val_0 -- 1362
end -- 1362
local _anon_func_5 = function(suggestions) -- 1388
	local _tbl_0 = { } -- 1388
	for _index_0 = 1, #suggestions do -- 1388
		local item = suggestions[_index_0] -- 1388
		_tbl_0[item[1] .. item[2]] = item -- 1388
	end -- 1388
	return _tbl_0 -- 1388
end -- 1388
HttpServer:postSchedule("/complete", function(req) -- 1329
	do -- 1330
		local _type_0 = type(req) -- 1330
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1330
		if _tab_0 then -- 1330
			local lang -- 1330
			do -- 1330
				local _obj_0 = req.body -- 1330
				local _type_1 = type(_obj_0) -- 1330
				if "table" == _type_1 or "userdata" == _type_1 then -- 1330
					lang = _obj_0.lang -- 1330
				end -- 1330
			end -- 1330
			local file -- 1330
			do -- 1330
				local _obj_0 = req.body -- 1330
				local _type_1 = type(_obj_0) -- 1330
				if "table" == _type_1 or "userdata" == _type_1 then -- 1330
					file = _obj_0.file -- 1330
				end -- 1330
			end -- 1330
			local content -- 1330
			do -- 1330
				local _obj_0 = req.body -- 1330
				local _type_1 = type(_obj_0) -- 1330
				if "table" == _type_1 or "userdata" == _type_1 then -- 1330
					content = _obj_0.content -- 1330
				end -- 1330
			end -- 1330
			local line -- 1330
			do -- 1330
				local _obj_0 = req.body -- 1330
				local _type_1 = type(_obj_0) -- 1330
				if "table" == _type_1 or "userdata" == _type_1 then -- 1330
					line = _obj_0.line -- 1330
				end -- 1330
			end -- 1330
			local row -- 1330
			do -- 1330
				local _obj_0 = req.body -- 1330
				local _type_1 = type(_obj_0) -- 1330
				if "table" == _type_1 or "userdata" == _type_1 then -- 1330
					row = _obj_0.row -- 1330
				end -- 1330
			end -- 1330
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1330
				local searchPath = getSearchPath(file) -- 1331
				repeat -- 1332
					local item = line:match("require%s*%(%s*['\"]([%w%d-_%./ ]*)$") -- 1333
					if lang == "yue" then -- 1334
						if not item then -- 1335
							item = line:match("require%s*['\"]([%w%d-_%./ ]*)$") -- 1335
						end -- 1335
						if not item then -- 1336
							item = line:match("import%s*['\"]([%w%d-_%.]*)$") -- 1336
						end -- 1336
					end -- 1334
					local searchType = nil -- 1337
					if not item then -- 1338
						item = line:match("Sprite%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1339
						if lang == "yue" then -- 1340
							item = line:match("Sprite%s*['\"]([%w%d-_/ ]*)$") -- 1341
						end -- 1340
						if (item ~= nil) then -- 1342
							searchType = "Image" -- 1342
						end -- 1342
					end -- 1338
					if not item then -- 1343
						item = line:match("Label%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1344
						if lang == "yue" then -- 1345
							item = line:match("Label%s*['\"]([%w%d-_/ ]*)$") -- 1346
						end -- 1345
						if (item ~= nil) then -- 1347
							searchType = "Font" -- 1347
						end -- 1347
					end -- 1343
					if not item then -- 1348
						break -- 1348
					end -- 1348
					local searchPaths = Content.searchPaths -- 1349
					local _list_0 = getSearchFolders(file) -- 1350
					for _index_0 = 1, #_list_0 do -- 1350
						local folder = _list_0[_index_0] -- 1350
						searchPaths[#searchPaths + 1] = folder -- 1351
					end -- 1350
					if searchType then -- 1352
						searchPaths[#searchPaths + 1] = Content.assetPath -- 1352
					end -- 1352
					local tokens -- 1353
					do -- 1353
						local _accum_0 = { } -- 1353
						local _len_0 = 1 -- 1353
						for mod in item:gmatch("([%w%d-_ ]+)[%./]") do -- 1353
							_accum_0[_len_0] = mod -- 1353
							_len_0 = _len_0 + 1 -- 1353
						end -- 1353
						tokens = _accum_0 -- 1353
					end -- 1353
					local suggestions = { } -- 1354
					for _index_0 = 1, #searchPaths do -- 1355
						local path = searchPaths[_index_0] -- 1355
						local sPath = Path(path, table.unpack(tokens)) -- 1356
						if not Content:exist(sPath) then -- 1357
							goto _continue_0 -- 1357
						end -- 1357
						if searchType == "Font" then -- 1358
							local fontPath = Path(sPath, "Font") -- 1359
							if Content:exist(fontPath) then -- 1360
								local _list_1 = Content:getFiles(fontPath) -- 1361
								for _index_1 = 1, #_list_1 do -- 1361
									local f = _list_1[_index_1] -- 1361
									if _anon_func_4(f) then -- 1362
										if "." == f:sub(1, 1) then -- 1363
											goto _continue_1 -- 1363
										end -- 1363
										suggestions[#suggestions + 1] = { -- 1364
											Path:getName(f), -- 1364
											"font", -- 1364
											"field" -- 1364
										} -- 1364
									end -- 1362
									::_continue_1:: -- 1362
								end -- 1361
							end -- 1360
						end -- 1358
						local _list_1 = Content:getFiles(sPath) -- 1365
						for _index_1 = 1, #_list_1 do -- 1365
							local f = _list_1[_index_1] -- 1365
							if "Image" == searchType then -- 1366
								do -- 1367
									local _exp_0 = Path:getExt(f) -- 1367
									if "clip" == _exp_0 or "jpg" == _exp_0 or "png" == _exp_0 or "dds" == _exp_0 or "pvr" == _exp_0 or "ktx" == _exp_0 then -- 1367
										if "." == f:sub(1, 1) then -- 1368
											goto _continue_2 -- 1368
										end -- 1368
										suggestions[#suggestions + 1] = { -- 1369
											f, -- 1369
											"image", -- 1369
											"field" -- 1369
										} -- 1369
									end -- 1367
								end -- 1367
								goto _continue_2 -- 1370
							elseif "Font" == searchType then -- 1371
								do -- 1372
									local _exp_0 = Path:getExt(f) -- 1372
									if "ttf" == _exp_0 or "otf" == _exp_0 then -- 1372
										if "." == f:sub(1, 1) then -- 1373
											goto _continue_2 -- 1373
										end -- 1373
										suggestions[#suggestions + 1] = { -- 1374
											f, -- 1374
											"font", -- 1374
											"field" -- 1374
										} -- 1374
									end -- 1372
								end -- 1372
								goto _continue_2 -- 1375
							end -- 1366
							local _exp_0 = Path:getExt(f) -- 1376
							if "lua" == _exp_0 or "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 1376
								local name = Path:getName(f) -- 1377
								if "d" == Path:getExt(name) then -- 1378
									goto _continue_2 -- 1378
								end -- 1378
								if "." == name:sub(1, 1) then -- 1379
									goto _continue_2 -- 1379
								end -- 1379
								suggestions[#suggestions + 1] = { -- 1380
									name, -- 1380
									"module", -- 1380
									"field" -- 1380
								} -- 1380
							end -- 1376
							::_continue_2:: -- 1366
						end -- 1365
						local _list_2 = Content:getDirs(sPath) -- 1381
						for _index_1 = 1, #_list_2 do -- 1381
							local dir = _list_2[_index_1] -- 1381
							if "." == dir:sub(1, 1) then -- 1382
								goto _continue_3 -- 1382
							end -- 1382
							suggestions[#suggestions + 1] = { -- 1383
								dir, -- 1383
								"folder", -- 1383
								"variable" -- 1383
							} -- 1383
							::_continue_3:: -- 1382
						end -- 1381
						::_continue_0:: -- 1356
					end -- 1355
					if item == "" and not searchType then -- 1384
						local _list_1 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1385
						for _index_0 = 1, #_list_1 do -- 1385
							local _des_0 = _list_1[_index_0] -- 1385
							local name = _des_0[1] -- 1385
							suggestions[#suggestions + 1] = { -- 1386
								name, -- 1386
								"dora module", -- 1386
								"function" -- 1386
							} -- 1386
						end -- 1385
					end -- 1384
					if #suggestions > 0 then -- 1387
						do -- 1388
							local _accum_0 = { } -- 1388
							local _len_0 = 1 -- 1388
							for _, v in pairs(_anon_func_5(suggestions)) do -- 1388
								_accum_0[_len_0] = v -- 1388
								_len_0 = _len_0 + 1 -- 1388
							end -- 1388
							suggestions = _accum_0 -- 1388
						end -- 1388
						return { -- 1389
							success = true, -- 1389
							suggestions = suggestions -- 1389
						} -- 1389
					else -- 1391
						return { -- 1391
							success = false -- 1391
						} -- 1391
					end -- 1387
				until true -- 1332
				if "tl" == lang or "lua" == lang then -- 1393
					do -- 1394
						local isTIC80 = CheckTIC80Code(content) -- 1394
						if isTIC80 then -- 1394
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1395
						end -- 1394
					end -- 1394
					local suggestions = teal.completeAsync(content, line, row, searchPath) -- 1396
					if not line:match("[%.:]$") then -- 1397
						local checkSet -- 1398
						do -- 1398
							local _tbl_0 = { } -- 1398
							for _index_0 = 1, #suggestions do -- 1398
								local _des_0 = suggestions[_index_0] -- 1398
								local name = _des_0[1] -- 1398
								_tbl_0[name] = true -- 1398
							end -- 1398
							checkSet = _tbl_0 -- 1398
						end -- 1398
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1399
						for _index_0 = 1, #_list_0 do -- 1399
							local item = _list_0[_index_0] -- 1399
							if not checkSet[item[1]] then -- 1400
								suggestions[#suggestions + 1] = item -- 1400
							end -- 1400
						end -- 1399
						for _index_0 = 1, #luaKeywords do -- 1401
							local word = luaKeywords[_index_0] -- 1401
							suggestions[#suggestions + 1] = { -- 1402
								word, -- 1402
								"keyword", -- 1402
								"keyword" -- 1402
							} -- 1402
						end -- 1401
						if lang == "tl" then -- 1403
							for _index_0 = 1, #tealKeywords do -- 1404
								local word = tealKeywords[_index_0] -- 1404
								suggestions[#suggestions + 1] = { -- 1405
									word, -- 1405
									"keyword", -- 1405
									"keyword" -- 1405
								} -- 1405
							end -- 1404
						end -- 1403
					end -- 1397
					if #suggestions > 0 then -- 1406
						return { -- 1407
							success = true, -- 1407
							suggestions = suggestions -- 1407
						} -- 1407
					end -- 1406
				elseif "yue" == lang then -- 1408
					local suggestions = { } -- 1409
					local gotGlobals = false -- 1410
					do -- 1411
						local luaCodes, targetLine, targetRow = getCompiledYueLine(content, line, row, file, true) -- 1411
						if luaCodes then -- 1411
							gotGlobals = true -- 1412
							do -- 1413
								local chainOp = line:match("[^%w_]([%.\\])$") -- 1413
								if chainOp then -- 1413
									local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1414
									if not withVar then -- 1415
										return { -- 1415
											success = false -- 1415
										} -- 1415
									end -- 1415
									targetLine = tostring(withVar) .. tostring(chainOp == '\\' and ':' or '.') -- 1416
								elseif line:match("^([%.\\])$") then -- 1417
									return { -- 1418
										success = false -- 1418
									} -- 1418
								end -- 1413
							end -- 1413
							local _list_0 = teal.completeAsync(luaCodes, targetLine, targetRow, searchPath) -- 1419
							for _index_0 = 1, #_list_0 do -- 1419
								local item = _list_0[_index_0] -- 1419
								suggestions[#suggestions + 1] = item -- 1419
							end -- 1419
							if #suggestions == 0 then -- 1420
								local _list_1 = teal.completeAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1421
								for _index_0 = 1, #_list_1 do -- 1421
									local item = _list_1[_index_0] -- 1421
									suggestions[#suggestions + 1] = item -- 1421
								end -- 1421
							end -- 1420
						end -- 1411
					end -- 1411
					if not line:match("[%.:\\][%w_]+[%.\\]?$") and not line:match("[%.\\]$") then -- 1422
						local checkSet -- 1423
						do -- 1423
							local _tbl_0 = { } -- 1423
							for _index_0 = 1, #suggestions do -- 1423
								local _des_0 = suggestions[_index_0] -- 1423
								local name = _des_0[1] -- 1423
								_tbl_0[name] = true -- 1423
							end -- 1423
							checkSet = _tbl_0 -- 1423
						end -- 1423
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1424
						for _index_0 = 1, #_list_0 do -- 1424
							local item = _list_0[_index_0] -- 1424
							if not checkSet[item[1]] then -- 1425
								suggestions[#suggestions + 1] = item -- 1425
							end -- 1425
						end -- 1424
						if not gotGlobals then -- 1426
							local _list_1 = teal.completeAsync("", "x", 1, searchPath) -- 1427
							for _index_0 = 1, #_list_1 do -- 1427
								local item = _list_1[_index_0] -- 1427
								if not checkSet[item[1]] then -- 1428
									suggestions[#suggestions + 1] = item -- 1428
								end -- 1428
							end -- 1427
						end -- 1426
						for _index_0 = 1, #yueKeywords do -- 1429
							local word = yueKeywords[_index_0] -- 1429
							if not checkSet[word] then -- 1430
								suggestions[#suggestions + 1] = { -- 1431
									word, -- 1431
									"keyword", -- 1431
									"keyword" -- 1431
								} -- 1431
							end -- 1430
						end -- 1429
					end -- 1422
					if #suggestions > 0 then -- 1432
						return { -- 1433
							success = true, -- 1433
							suggestions = suggestions -- 1433
						} -- 1433
					end -- 1432
				elseif "xml" == lang then -- 1434
					local items = xml.complete(content) -- 1435
					if #items > 0 then -- 1436
						local suggestions -- 1437
						do -- 1437
							local _accum_0 = { } -- 1437
							local _len_0 = 1 -- 1437
							for _index_0 = 1, #items do -- 1437
								local _des_0 = items[_index_0] -- 1437
								local label, insertText = _des_0[1], _des_0[2] -- 1437
								_accum_0[_len_0] = { -- 1438
									label, -- 1438
									insertText, -- 1438
									"field" -- 1438
								} -- 1438
								_len_0 = _len_0 + 1 -- 1438
							end -- 1437
							suggestions = _accum_0 -- 1437
						end -- 1437
						return { -- 1439
							success = true, -- 1439
							suggestions = suggestions -- 1439
						} -- 1439
					end -- 1436
				end -- 1393
			end -- 1330
		end -- 1330
	end -- 1330
	return { -- 1329
		success = false -- 1329
	} -- 1329
end) -- 1329
local getUploadFilename -- 1441
getUploadFilename = function(req, multipartFilename) -- 1441
	local filename = req.params.name -- 1442
	if not (type(filename) == "string" and filename ~= "") then -- 1443
		filename = multipartFilename -- 1443
	end -- 1443
	if not (type(filename) == "string" and filename ~= "") then -- 1444
		return -- 1444
	end -- 1444
	if filename:sub(1, 1) == "/" or filename:sub(-1) == "/" or filename:find("//", 1, true) or filename:find("\\", 1, true) or filename:find(":", 1, true) or filename:find("\0", 1, true) then -- 1447
		return -- 1447
	end -- 1447
	local parts -- 1448
	do -- 1448
		local _accum_0 = { } -- 1448
		local _len_0 = 1 -- 1448
		for part in filename:gmatch("[^/]+") do -- 1448
			_accum_0[_len_0] = part -- 1448
			_len_0 = _len_0 + 1 -- 1448
		end -- 1448
		parts = _accum_0 -- 1448
	end -- 1448
	if #parts == 0 then -- 1449
		return -- 1449
	end -- 1449
	for _index_0 = 1, #parts do -- 1450
		local part = parts[_index_0] -- 1450
		if part == "." or part == ".." or part == "" then -- 1451
			return -- 1451
		end -- 1451
	end -- 1450
	return filename -- 1452
end -- 1441
HttpServer:upload("/upload", function(req, multipartFilename) -- 1456
	do -- 1457
		local _type_0 = type(req) -- 1457
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1457
		if _tab_0 then -- 1457
			local path -- 1457
			do -- 1457
				local _obj_0 = req.params -- 1457
				local _type_1 = type(_obj_0) -- 1457
				if "table" == _type_1 or "userdata" == _type_1 then -- 1457
					path = _obj_0.path -- 1457
				end -- 1457
			end -- 1457
			if path ~= nil then -- 1457
				local filename = getUploadFilename(req, multipartFilename) -- 1458
				if filename then -- 1458
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1459
					if not Content:exist(uploadPath) then -- 1460
						Content:mkdir(uploadPath) -- 1461
					end -- 1460
					local targetPath = Path(uploadPath, filename) -- 1462
					Content:mkdir(Path:getPath(targetPath)) -- 1463
					return targetPath -- 1464
				end -- 1458
			end -- 1457
		end -- 1457
	end -- 1457
	return nil -- 1456
end, function(req, file) -- 1465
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
				path = Path(Content.writablePath, path) -- 1467
				if Content:exist(path) then -- 1468
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1469
					local targetPath = Path(path, Path:getRelative(file, uploadPath)) -- 1470
					Content:mkdir(Path:getPath(targetPath)) -- 1471
					if Content:move(file, targetPath) then -- 1472
						return true -- 1473
					end -- 1472
				end -- 1468
			end -- 1466
		end -- 1466
	end -- 1466
	return false -- 1465
end) -- 1454
HttpServer:post("/list", function(req) -- 1476
	do -- 1477
		local _type_0 = type(req) -- 1477
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1477
		if _tab_0 then -- 1477
			local path -- 1477
			do -- 1477
				local _obj_0 = req.body -- 1477
				local _type_1 = type(_obj_0) -- 1477
				if "table" == _type_1 or "userdata" == _type_1 then -- 1477
					path = _obj_0.path -- 1477
				end -- 1477
			end -- 1477
			if path ~= nil then -- 1477
				if Content:exist(path) then -- 1478
					local files = { } -- 1479
					local visitAssets -- 1480
					visitAssets = function(path, folder) -- 1480
						local dirs = Content:getDirs(path) -- 1481
						for _index_0 = 1, #dirs do -- 1482
							local dir = dirs[_index_0] -- 1482
							if dir:match("^%.") or dir == "node_modules" then -- 1483
								goto _continue_0 -- 1483
							end -- 1483
							local current -- 1484
							if folder == "" then -- 1484
								current = dir -- 1485
							else -- 1487
								current = Path(folder, dir) -- 1487
							end -- 1484
							files[#files + 1] = current -- 1488
							visitAssets(Path(path, dir), current) -- 1489
							::_continue_0:: -- 1483
						end -- 1482
						local fs = Content:getFiles(path) -- 1490
						for _index_0 = 1, #fs do -- 1491
							local f = fs[_index_0] -- 1491
							if (".DS_Store" == f) then -- 1492
								goto _continue_1 -- 1493
							end -- 1492
							if folder == "" then -- 1494
								files[#files + 1] = f -- 1495
							else -- 1497
								files[#files + 1] = Path(folder, f) -- 1497
							end -- 1494
							::_continue_1:: -- 1492
						end -- 1491
					end -- 1480
					visitAssets(path, "") -- 1498
					if #files == 0 then -- 1499
						files = nil -- 1499
					end -- 1499
					return { -- 1500
						success = true, -- 1500
						files = files -- 1500
					} -- 1500
				end -- 1478
			end -- 1477
		end -- 1477
	end -- 1477
	return { -- 1476
		success = false -- 1476
	} -- 1476
end) -- 1476
local updater = require("Tools.SelfUpdater.Service") -- 1503
HttpServer:post("/engine-update/state", function() -- 1504
	return require("Script.Dev.Entry").getUpdateState() -- 1504
end) -- 1504
HttpServer:post("/engine-update/check", function(req) -- 1505
	local source = req.body and req.body.source -- 1506
	if not (source == nil or ("AtomGit" == source or "GitHub" == source)) then -- 1507
		return { -- 1507
			success = false -- 1507
		} -- 1507
	end -- 1507
	return { -- 1508
		success = require("Script.Dev.Entry").checkForUpdates(true, source) -- 1508
	} -- 1508
end) -- 1505
HttpServer:post("/engine-update/download", function(req) -- 1509
	local target = req.body and req.body.platform -- 1510
	if target ~= nil then -- 1511
		if not (("windows-x64" == target or "windows-x64-opengl" == target or "windows-x64-msi" == target or "windows-x64-opengl-msi" == target)) then -- 1512
			return { -- 1512
				success = false -- 1512
			} -- 1512
		end -- 1512
	end -- 1511
	return { -- 1513
		success = updater.downloadUpdate(target) -- 1513
	} -- 1513
end) -- 1509
HttpServer:post("/engine-update/cancel", function() -- 1514
	return { -- 1514
		success = updater.cancelOperation() -- 1514
	} -- 1514
end) -- 1514
HttpServer:post("/engine-update/discard", function() -- 1515
	return { -- 1515
		success = updater.discardPrepared() -- 1515
	} -- 1515
end) -- 1515
HttpServer:post("/engine-update/ignore", function() -- 1516
	return { -- 1516
		success = updater.ignoreUpdate() -- 1516
	} -- 1516
end) -- 1516
HttpServer:post("/engine-update/install", function(req) -- 1517
	return { -- 1517
		success = updater.installUpdate(req.body and req.body.confirmed == true) -- 1517
	} -- 1517
end) -- 1517
HttpServer:post("/info", function(req) -- 1519
	local Entry = require("Script.Dev.Entry") -- 1520
	local config = Entry.getConfig() -- 1521
	do -- 1522
		local _type_0 = type(req) -- 1522
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1522
		if _tab_0 then -- 1522
			local webIDETourCompleted -- 1522
			do -- 1522
				local _obj_0 = req.body -- 1522
				local _type_1 = type(_obj_0) -- 1522
				if "table" == _type_1 or "userdata" == _type_1 then -- 1522
					webIDETourCompleted = _obj_0.webIDETourCompleted -- 1522
				end -- 1522
			end -- 1522
			if webIDETourCompleted ~= nil then -- 1522
				config.webIDETourCompleted = webIDETourCompleted == true -- 1523
			end -- 1522
		end -- 1522
	end -- 1522
	local webProfiler, drawerWidth, webIDETourCompleted = config.webProfiler, config.drawerWidth, config.webIDETourCompleted -- 1524
	local engineDev = Entry.getEngineDev() -- 1525
	Entry.connectWebIDE(req.body and req.body.embedded == true) -- 1526
	return { -- 1528
		platform = App.platform, -- 1528
		locale = App.locale, -- 1529
		version = App.version, -- 1530
		debugging = App.debugging, -- 1530
		localAccess = req.localAccess == true, -- 1530
		engineDev = engineDev, -- 1531
		webProfiler = webProfiler, -- 1532
		drawerWidth = drawerWidth, -- 1533
		webIDETourCompleted = webIDETourCompleted == true -- 1534
	} -- 1527
end) -- 1519
HttpServer:post("/workspace", function(req) -- 1536
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1537
		return { -- 1537
			success = false, -- 1537
			code = "UNSUPPORTED_PLATFORM" -- 1537
		} -- 1537
	end -- 1537
	local Entry = require("Script.Dev.Entry") -- 1538
	do -- 1539
		local _type_0 = type(req) -- 1539
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1539
		if _tab_0 then -- 1539
			local action -- 1539
			do -- 1539
				local _obj_0 = req.body -- 1539
				local _type_1 = type(_obj_0) -- 1539
				if "table" == _type_1 or "userdata" == _type_1 then -- 1539
					action = _obj_0.action -- 1539
				end -- 1539
			end -- 1539
			local requestId -- 1539
			do -- 1539
				local _obj_0 = req.body -- 1539
				local _type_1 = type(_obj_0) -- 1539
				if "table" == _type_1 or "userdata" == _type_1 then -- 1539
					requestId = _obj_0.requestId -- 1539
				end -- 1539
			end -- 1539
			if action ~= nil and requestId ~= nil then -- 1539
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1540
					return invalidArguments -- 1540
				end -- 1540
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1542
				thread(function() -- 1544
					sleep() -- 1545
					local finish -- 1546
					finish = function(result) -- 1546
						result.name = "WorkspaceResult" -- 1547
						result.requestId = requestId -- 1548
						return emit("AppWS", "Send", json.encode(result)) -- 1549
					end -- 1546
					if action == "choose" then -- 1550
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1551
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1552
						return finish({ -- 1553
							success = false, -- 1553
							code = "WEB_IDE_CONNECTED" -- 1553
						}) -- 1553
					else -- 1555
						Entry.setWorkspace(Content.appPath) -- 1555
						return finish({ -- 1556
							success = true -- 1556
						}) -- 1556
					end -- 1550
				end) -- 1544
				return { -- 1557
					success = true -- 1557
				} -- 1557
			end -- 1539
		end -- 1539
	end -- 1539
	return invalidArguments -- 1536
end) -- 1536
local ensureLLMConfigTable -- 1559
ensureLLMConfigTable = function() -- 1559
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1560
	if columns and #columns > 0 then -- 1561
		local expected = { -- 1563
			id = true, -- 1563
			name = true, -- 1564
			url = true, -- 1565
			model = true, -- 1566
			api_key = true, -- 1567
			context_window = true, -- 1568
			temperature = true, -- 1569
			max_tokens = true, -- 1570
			reasoning_effort = true, -- 1571
			custom_options = true, -- 1572
			supports_function_calling = true, -- 1573
			active = true, -- 1574
			created_at = true, -- 1575
			updated_at = true -- 1576
		} -- 1562
		local existing = { } -- 1578
		local valid = true -- 1579
		for _index_0 = 1, #columns do -- 1580
			local row = columns[_index_0] -- 1580
			local columnName = tostring(row[2]) -- 1581
			existing[columnName] = true -- 1582
			if not expected[columnName] then -- 1583
				valid = false -- 1584
				break -- 1585
			end -- 1583
		end -- 1580
		if valid then -- 1586
			if not existing.context_window then -- 1587
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1588
			end -- 1587
			if not existing.temperature then -- 1589
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1590
			end -- 1589
			if not existing.max_tokens then -- 1591
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1592
			end -- 1591
			if not existing.reasoning_effort then -- 1593
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1594
			end -- 1593
			if not existing.custom_options then -- 1595
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1596
			end -- 1595
		else -- 1598
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1598
		end -- 1586
	end -- 1561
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
	]]) -- 1599
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1618
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1619
end -- 1559
local normalizeContextWindow -- 1621
normalizeContextWindow = function(value) -- 1621
	local contextWindow = tonumber(value) -- 1622
	if contextWindow == nil or contextWindow < 64000 then -- 1623
		return 64000 -- 1624
	end -- 1623
	return math.max(64000, math.floor(contextWindow)) -- 1625
end -- 1621
local normalizeTemperature -- 1627
normalizeTemperature = function(value) -- 1627
	local temperature = tonumber(value) -- 1628
	if temperature == nil then -- 1629
		return 0.1 -- 1630
	end -- 1629
	return math.max(0, math.min(2, temperature)) -- 1631
end -- 1627
local normalizeMaxTokens -- 1633
normalizeMaxTokens = function(value) -- 1633
	local maxTokens = tonumber(value) -- 1634
	if maxTokens == nil or maxTokens < 1 then -- 1635
		return 64000 -- 1636
	end -- 1635
	return math.max(1, math.floor(maxTokens)) -- 1637
end -- 1633
local normalizeReasoningEffort -- 1639
normalizeReasoningEffort = function(value) -- 1639
	if value == nil then -- 1640
		return "" -- 1641
	end -- 1640
	local effort = tostring(value) -- 1642
	return effort:match("^%s*(.-)%s*$") or "" -- 1643
end -- 1639
local normalizeCustomOptions -- 1645
normalizeCustomOptions = function(value) -- 1645
	if value == nil then -- 1646
		return "" -- 1647
	end -- 1646
	local options = tostring(value) -- 1648
	options = options:match("^%s*(.-)%s*$") or "" -- 1649
	return options -- 1650
end -- 1645
local validateCustomOptions -- 1652
validateCustomOptions = function(value) -- 1652
	local options = normalizeCustomOptions(value) -- 1653
	if options == "" then -- 1654
		return true -- 1654
	end -- 1654
	if not options:match("^%s*{") then -- 1655
		return false -- 1655
	end -- 1655
	local decoded = json.decode(options) -- 1656
	return type(decoded) == "table" -- 1657
end -- 1652
HttpServer:post("/llm/list", function() -- 1659
	ensureLLMConfigTable() -- 1660
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1661
	local items -- 1665
	if rows and #rows > 0 then -- 1665
		local _accum_0 = { } -- 1666
		local _len_0 = 1 -- 1666
		for _index_0 = 1, #rows do -- 1666
			local _des_0 = rows[_index_0] -- 1666
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1666
			_accum_0[_len_0] = { -- 1667
				id = id, -- 1667
				name = name, -- 1667
				url = url, -- 1667
				model = model, -- 1667
				key = key, -- 1667
				contextWindow = normalizeContextWindow(contextWindow), -- 1667
				temperature = normalizeTemperature(temperature), -- 1667
				maxTokens = normalizeMaxTokens(maxTokens), -- 1667
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1667
				customOptions = normalizeCustomOptions(customOptions) -- 1667
			} -- 1667
			_len_0 = _len_0 + 1 -- 1667
		end -- 1666
		items = _accum_0 -- 1665
	end -- 1665
	return { -- 1668
		success = true, -- 1668
		items = items -- 1668
	} -- 1668
end) -- 1659
HttpServer:post("/llm/create", function(req) -- 1670
	ensureLLMConfigTable() -- 1671
	do -- 1672
		local _type_0 = type(req) -- 1672
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1672
		if _tab_0 then -- 1672
			local body = req.body -- 1672
			if body ~= nil then -- 1672
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1673
				local now = os.time() -- 1674
				if name == nil or url == nil or model == nil or key == nil then -- 1675
					return invalidArguments -- 1676
				end -- 1675
				local names = require("Agent.Config.LLMConfigNames") -- 1677
				name = names.normalizeLLMConfigName(name) -- 1678
				if not name then -- 1679
					return { -- 1679
						success = false, -- 1679
						code = "INVALID_LLM_CONFIG_NAME", -- 1679
						message = "LLM configuration name must be a non-empty string" -- 1679
					} -- 1679
				end -- 1679
				local nameCheck = names.checkLLMConfigName(name) -- 1680
				if not nameCheck.success then -- 1681
					return nameCheck -- 1681
				end -- 1681
				contextWindow = normalizeContextWindow(contextWindow) -- 1682
				temperature = normalizeTemperature(temperature) -- 1683
				maxTokens = normalizeMaxTokens(maxTokens) -- 1684
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1685
				customOptions = normalizeCustomOptions(customOptions) -- 1686
				if not validateCustomOptions(customOptions) then -- 1687
					return { -- 1687
						success = false, -- 1687
						message = "customOptions must be a JSON object" -- 1687
					} -- 1687
				end -- 1687
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1694
					tostring(name), -- 1694
					tostring(url), -- 1695
					tostring(model), -- 1696
					tostring(key), -- 1697
					contextWindow, -- 1698
					temperature, -- 1699
					maxTokens, -- 1700
					reasoningEffort, -- 1701
					customOptions, -- 1702
					1, -- 1703
					now, -- 1704
					now -- 1705
				}) -- 1688
				if affected < 0 then -- 1707
					nameCheck = names.checkLLMConfigName(name) -- 1708
					if not nameCheck.success then -- 1709
						return nameCheck -- 1709
					end -- 1709
				end -- 1707
				return { -- 1710
					success = affected > 0 -- 1710
				} -- 1710
			end -- 1672
		end -- 1672
	end -- 1672
	return invalidArguments -- 1670
end) -- 1670
HttpServer:post("/llm/update", function(req) -- 1712
	ensureLLMConfigTable() -- 1713
	do -- 1714
		local _type_0 = type(req) -- 1714
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1714
		if _tab_0 then -- 1714
			local body = req.body -- 1714
			if body ~= nil then -- 1714
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1715
				local now = os.time() -- 1716
				id = tonumber(id) -- 1717
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1718
					return invalidArguments -- 1718
				end -- 1718
				local names = require("Agent.Config.LLMConfigNames") -- 1719
				name = names.normalizeLLMConfigName(name) -- 1720
				if not name then -- 1721
					return { -- 1721
						success = false, -- 1721
						code = "INVALID_LLM_CONFIG_NAME", -- 1721
						message = "LLM configuration name must be a non-empty string" -- 1721
					} -- 1721
				end -- 1721
				local nameCheck = names.checkLLMConfigName(name, id) -- 1722
				if not nameCheck.success then -- 1723
					return nameCheck -- 1723
				end -- 1723
				contextWindow = normalizeContextWindow(contextWindow) -- 1724
				temperature = normalizeTemperature(temperature) -- 1725
				maxTokens = normalizeMaxTokens(maxTokens) -- 1726
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1727
				customOptions = normalizeCustomOptions(customOptions) -- 1728
				if not validateCustomOptions(customOptions) then -- 1729
					return { -- 1729
						success = false, -- 1729
						message = "customOptions must be a JSON object" -- 1729
					} -- 1729
				end -- 1729
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1734
					tostring(name), -- 1734
					tostring(url), -- 1735
					tostring(model), -- 1736
					tostring(key), -- 1737
					contextWindow, -- 1738
					temperature, -- 1739
					maxTokens, -- 1740
					reasoningEffort, -- 1741
					customOptions, -- 1742
					now, -- 1743
					id -- 1744
				}) -- 1730
				if affected < 0 then -- 1746
					nameCheck = names.checkLLMConfigName(name, id) -- 1747
					if not nameCheck.success then -- 1748
						return nameCheck -- 1748
					end -- 1748
				end -- 1746
				return { -- 1749
					success = affected > 0 -- 1749
				} -- 1749
			end -- 1714
		end -- 1714
	end -- 1714
	return invalidArguments -- 1712
end) -- 1712
HttpServer:post("/llm/delete", function(req) -- 1751
	ensureLLMConfigTable() -- 1752
	do -- 1753
		local _type_0 = type(req) -- 1753
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1753
		if _tab_0 then -- 1753
			local id -- 1753
			do -- 1753
				local _obj_0 = req.body -- 1753
				local _type_1 = type(_obj_0) -- 1753
				if "table" == _type_1 or "userdata" == _type_1 then -- 1753
					id = _obj_0.id -- 1753
				end -- 1753
			end -- 1753
			if id ~= nil then -- 1753
				id = tonumber(id) -- 1754
				if id == nil then -- 1755
					return invalidArguments -- 1755
				end -- 1755
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1756
					id -- 1756
				}) -- 1756
				return { -- 1757
					success = affected >= 0 -- 1757
				} -- 1757
			end -- 1753
		end -- 1753
	end -- 1753
	return invalidArguments -- 1751
end) -- 1751
HttpServer:post("/local-agent/list", function() -- 1759
	return { -- 1760
		success = true, -- 1760
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1760
		items = AgentLocalAgent.listConfigs() -- 1760
	} -- 1760
end) -- 1759
HttpServer:post("/local-agent/save", function(req) -- 1762
	do -- 1763
		local _type_0 = type(req) -- 1763
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1763
		if _tab_0 then -- 1763
			local body = req.body -- 1763
			if body ~= nil then -- 1763
				return AgentLocalAgent.saveConfig(body) -- 1764
			end -- 1763
		end -- 1763
	end -- 1763
	return invalidArguments -- 1762
end) -- 1762
HttpServer:post("/local-agent/delete", function(req) -- 1766
	do -- 1767
		local _type_0 = type(req) -- 1767
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1767
		if _tab_0 then -- 1767
			local id -- 1767
			do -- 1767
				local _obj_0 = req.body -- 1767
				local _type_1 = type(_obj_0) -- 1767
				if "table" == _type_1 or "userdata" == _type_1 then -- 1767
					id = _obj_0.id -- 1767
				end -- 1767
			end -- 1767
			if id ~= nil then -- 1767
				return AgentLocalAgent.deleteConfig(id) -- 1768
			end -- 1767
		end -- 1767
	end -- 1767
	return invalidArguments -- 1766
end) -- 1766
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1770
	do -- 1771
		local _type_0 = type(req) -- 1771
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1771
		if _tab_0 then -- 1771
			local id -- 1771
			do -- 1771
				local _obj_0 = req.body -- 1771
				local _type_1 = type(_obj_0) -- 1771
				if "table" == _type_1 or "userdata" == _type_1 then -- 1771
					id = _obj_0.id -- 1771
				end -- 1771
			end -- 1771
			if id ~= nil then -- 1771
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1772
			end -- 1771
		end -- 1771
	end -- 1771
	return invalidArguments -- 1770
end) -- 1770
HttpServer:post("/stat", function(req) -- 1774
	do -- 1775
		local _type_0 = type(req) -- 1775
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1775
		if _tab_0 then -- 1775
			local path -- 1775
			do -- 1775
				local _obj_0 = req.body -- 1775
				local _type_1 = type(_obj_0) -- 1775
				if "table" == _type_1 or "userdata" == _type_1 then -- 1775
					path = _obj_0.path -- 1775
				end -- 1775
			end -- 1775
			if path ~= nil then -- 1775
				if not Content:exist(path) then -- 1776
					return { -- 1777
						success = false, -- 1777
						message = "target not existed" -- 1777
					} -- 1777
				end -- 1776
				if Content:isdir(path) then -- 1778
					return { -- 1779
						success = false, -- 1779
						message = "failed to stat a directory" -- 1779
					} -- 1779
				end -- 1778
				local size, isBinary = Content:getAttr(path) -- 1780
				if size then -- 1780
					return { -- 1781
						success = true, -- 1781
						size = size, -- 1781
						isBinary = isBinary -- 1781
					} -- 1781
				end -- 1780
			end -- 1775
		end -- 1775
	end -- 1775
	return { -- 1774
		success = false, -- 1774
		message = "failed to stat" -- 1774
	} -- 1774
end) -- 1774
HttpServer:post("/new", function(req) -- 1783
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
			local content -- 1784
			do -- 1784
				local _obj_0 = req.body -- 1784
				local _type_1 = type(_obj_0) -- 1784
				if "table" == _type_1 or "userdata" == _type_1 then -- 1784
					content = _obj_0.content -- 1784
				end -- 1784
			end -- 1784
			local folder -- 1784
			do -- 1784
				local _obj_0 = req.body -- 1784
				local _type_1 = type(_obj_0) -- 1784
				if "table" == _type_1 or "userdata" == _type_1 then -- 1784
					folder = _obj_0.folder -- 1784
				end -- 1784
			end -- 1784
			if path ~= nil and content ~= nil and folder ~= nil then -- 1784
				if Content:exist(path) then -- 1785
					return { -- 1786
						success = false, -- 1786
						message = "TargetExisted" -- 1786
					} -- 1786
				end -- 1785
				local parent = Path:getPath(path) -- 1787
				local files = Content:getFiles(parent) -- 1788
				if folder then -- 1789
					local name = Path:getFilename(path):lower() -- 1790
					for _index_0 = 1, #files do -- 1791
						local file = files[_index_0] -- 1791
						if name == Path:getFilename(file):lower() then -- 1792
							return { -- 1793
								success = false, -- 1793
								message = "TargetExisted" -- 1793
							} -- 1793
						end -- 1792
					end -- 1791
					if Content:mkdir(path) then -- 1794
						return { -- 1795
							success = true -- 1795
						} -- 1795
					end -- 1794
				else -- 1797
					local name = Path:getName(path):lower() -- 1797
					local targetExt = Path:getExt(path) -- 1798
					for _index_0 = 1, #files do -- 1799
						local file = files[_index_0] -- 1799
						if name == Path:getName(file):lower() then -- 1800
							local ext = Path:getExt(file) -- 1801
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1802
								goto _continue_0 -- 1803
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1804
								goto _continue_0 -- 1805
							end -- 1802
							return { -- 1806
								success = false, -- 1806
								message = "SourceExisted" -- 1806
							} -- 1806
						end -- 1800
						::_continue_0:: -- 1800
					end -- 1799
					if Content:save(path, content) then -- 1807
						return { -- 1808
							success = true -- 1808
						} -- 1808
					end -- 1807
				end -- 1789
			end -- 1784
		end -- 1784
	end -- 1784
	return { -- 1783
		success = false, -- 1783
		message = "Failed" -- 1783
	} -- 1783
end) -- 1783
local deleteAsset -- 1810
deleteAsset = function(path) -- 1810
	if not Content:exist(path) then -- 1811
		return false -- 1811
	end -- 1811
	local projectRoot -- 1812
	if Content:isdir(path) and isProjectRootDir(path) then -- 1812
		projectRoot = path -- 1812
	else -- 1812
		projectRoot = nil -- 1812
	end -- 1812
	local parent = Path:getPath(path) -- 1813
	local files = Content:getFiles(parent) -- 1814
	local name = Path:getName(path):lower() -- 1815
	local ext = Path:getExt(path) -- 1816
	for _index_0 = 1, #files do -- 1817
		local file = files[_index_0] -- 1817
		if name == Path:getName(file):lower() then -- 1818
			local _exp_0 = Path:getExt(file) -- 1819
			if "tl" == _exp_0 then -- 1819
				if ("vs" == ext) then -- 1819
					Content:remove(Path(parent, file)) -- 1820
				end -- 1819
			elseif "lua" == _exp_0 then -- 1821
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1821
					Content:remove(Path(parent, file)) -- 1822
				end -- 1821
			end -- 1819
		end -- 1818
	end -- 1817
	if Content:remove(path) then -- 1823
		if projectRoot then -- 1824
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1825
		end -- 1824
		return true -- 1826
	end -- 1823
	return false -- 1827
end -- 1810
local moveAsset -- 1829
moveAsset = function(old, new) -- 1829
	if not (Content:exist(old) and not Content:exist(new)) then -- 1830
		return false -- 1830
	end -- 1830
	local renamedDir = Content:isdir(old) -- 1831
	local parent = Path:getPath(new) -- 1832
	local files = Content:getFiles(parent) -- 1833
	if renamedDir then -- 1834
		local name = Path:getFilename(new):lower() -- 1835
		for _index_0 = 1, #files do -- 1836
			local file = files[_index_0] -- 1836
			if name == Path:getFilename(file):lower() then -- 1837
				return false -- 1838
			end -- 1837
		end -- 1836
	else -- 1840
		local name = Path:getName(new):lower() -- 1840
		local ext = Path:getExt(new) -- 1841
		for _index_0 = 1, #files do -- 1842
			local file = files[_index_0] -- 1842
			if name == Path:getName(file):lower() then -- 1843
				local fileExt = Path:getExt(file) -- 1844
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1845
					goto _continue_0 -- 1846
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1847
					goto _continue_0 -- 1848
				end -- 1845
				return false -- 1849
			end -- 1843
			::_continue_0:: -- 1843
		end -- 1842
	end -- 1834
	if not Content:move(old, new) then -- 1850
		return false -- 1850
	end -- 1850
	if renamedDir then -- 1851
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1852
	end -- 1851
	local newParent = Path:getPath(new) -- 1853
	parent = Path:getPath(old) -- 1854
	files = Content:getFiles(parent) -- 1855
	local newName = Path:getName(new) -- 1856
	local oldName = Path:getName(old) -- 1857
	local name = oldName:lower() -- 1858
	local ext = Path:getExt(old) -- 1859
	for _index_0 = 1, #files do -- 1860
		local file = files[_index_0] -- 1860
		if name == Path:getName(file):lower() then -- 1861
			local _exp_0 = Path:getExt(file) -- 1862
			if "tl" == _exp_0 then -- 1862
				if ("vs" == ext) then -- 1862
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1863
				end -- 1862
			elseif "lua" == _exp_0 then -- 1864
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1864
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1865
				end -- 1864
			end -- 1862
		end -- 1861
	end -- 1860
	return true -- 1866
end -- 1829
HttpServer:post("/delete", function(req) -- 1868
	do -- 1869
		local _type_0 = type(req) -- 1869
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1869
		if _tab_0 then -- 1869
			local path -- 1869
			do -- 1869
				local _obj_0 = req.body -- 1869
				local _type_1 = type(_obj_0) -- 1869
				if "table" == _type_1 or "userdata" == _type_1 then -- 1869
					path = _obj_0.path -- 1869
				end -- 1869
			end -- 1869
			if path ~= nil then -- 1869
				if isIDEWebViewProfilePath(path, true) then -- 1870
					return { -- 1870
						success = false, -- 1870
						message = "Cannot delete the IDE WebView2 data directory" -- 1870
					} -- 1870
				end -- 1870
				if deleteAsset(path) then -- 1871
					return { -- 1871
						success = true -- 1871
					} -- 1871
				end -- 1871
			end -- 1869
		end -- 1869
	end -- 1869
	return { -- 1868
		success = false -- 1868
	} -- 1868
end) -- 1868
HttpServer:post("/rename", function(req) -- 1873
	do -- 1874
		local _type_0 = type(req) -- 1874
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1874
		if _tab_0 then -- 1874
			local old -- 1874
			do -- 1874
				local _obj_0 = req.body -- 1874
				local _type_1 = type(_obj_0) -- 1874
				if "table" == _type_1 or "userdata" == _type_1 then -- 1874
					old = _obj_0.old -- 1874
				end -- 1874
			end -- 1874
			local new -- 1874
			do -- 1874
				local _obj_0 = req.body -- 1874
				local _type_1 = type(_obj_0) -- 1874
				if "table" == _type_1 or "userdata" == _type_1 then -- 1874
					new = _obj_0.new -- 1874
				end -- 1874
			end -- 1874
			if old ~= nil and new ~= nil then -- 1874
				if moveAsset(old, new) then -- 1875
					return { -- 1875
						success = true -- 1875
					} -- 1875
				end -- 1875
			end -- 1874
		end -- 1874
	end -- 1874
	return { -- 1873
		success = false -- 1873
	} -- 1873
end) -- 1873
local normalizeAssetPaths -- 1877
normalizeAssetPaths = function(paths) -- 1877
	if not (type(paths) == "table") then -- 1878
		return nil -- 1878
	end -- 1878
	local unique = { } -- 1879
	local candidates = { } -- 1880
	for _index_0 = 1, #paths do -- 1881
		local path = paths[_index_0] -- 1881
		if not (type(path) == "string") then -- 1882
			return nil -- 1882
		end -- 1882
		local relative = relativeToRoot(path, Content.writablePath) -- 1883
		if relative == nil or relative == "" or not Content:exist(path) then -- 1884
			return nil -- 1884
		end -- 1884
		if not unique[path] then -- 1885
			unique[path] = true -- 1886
			candidates[#candidates + 1] = path -- 1887
		end -- 1885
	end -- 1881
	table.sort(candidates, function(a, b) -- 1888
		return #a < #b -- 1888
	end) -- 1888
	local result = { } -- 1889
	for _index_0 = 1, #candidates do -- 1890
		local path = candidates[_index_0] -- 1890
		local contained = false -- 1891
		for _index_1 = 1, #result do -- 1892
			local parent = result[_index_1] -- 1892
			if relativeToRoot(path, parent) ~= nil then -- 1893
				contained = true -- 1894
				break -- 1895
			end -- 1893
		end -- 1892
		if not contained then -- 1896
			result[#result + 1] = path -- 1896
		end -- 1896
	end -- 1890
	return result -- 1897
end -- 1877
HttpServer:postSchedule("/assets/batch", function(req) -- 1899
	do -- 1900
		local _type_0 = type(req) -- 1900
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1900
		if _tab_0 then -- 1900
			local operation -- 1900
			do -- 1900
				local _obj_0 = req.body -- 1900
				local _type_1 = type(_obj_0) -- 1900
				if "table" == _type_1 or "userdata" == _type_1 then -- 1900
					operation = _obj_0.operation -- 1900
				end -- 1900
			end -- 1900
			local sources -- 1900
			do -- 1900
				local _obj_0 = req.body -- 1900
				local _type_1 = type(_obj_0) -- 1900
				if "table" == _type_1 or "userdata" == _type_1 then -- 1900
					sources = _obj_0.sources -- 1900
				end -- 1900
			end -- 1900
			if operation ~= nil and sources ~= nil then -- 1900
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1901
					return { -- 1901
						success = false, -- 1901
						message = "invalid operation" -- 1901
					} -- 1901
				end -- 1901
				sources = normalizeAssetPaths(sources) -- 1902
				if not (sources and #sources > 0) then -- 1903
					return { -- 1903
						success = false, -- 1903
						message = "invalid sources" -- 1903
					} -- 1903
				end -- 1903
				if operation == "delete" then -- 1904
					for _index_0 = 1, #sources do -- 1905
						local source = sources[_index_0] -- 1905
						if isIDEWebViewProfilePath(source, true) then -- 1906
							return { -- 1906
								success = false, -- 1906
								message = "Cannot delete the IDE WebView2 data directory" -- 1906
							} -- 1906
						end -- 1906
					end -- 1905
				end -- 1904
				local target = req.body.target -- 1907
				local destinations = { } -- 1908
				if operation ~= "delete" then -- 1909
					if not (type(target) == "string") then -- 1910
						return { -- 1910
							success = false, -- 1910
							message = "invalid target" -- 1910
						} -- 1910
					end -- 1910
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1911
					if targetRelative == nil then -- 1912
						return { -- 1912
							success = false, -- 1912
							message = "invalid target" -- 1912
						} -- 1912
					end -- 1912
					if not (Content:exist(target) and Content:isdir(target)) then -- 1913
						return { -- 1913
							success = false, -- 1913
							message = "invalid target" -- 1913
						} -- 1913
					end -- 1913
					for _index_0 = 1, #sources do -- 1914
						local source = sources[_index_0] -- 1914
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1915
							return { -- 1916
								success = false, -- 1916
								message = "target inside source" -- 1916
							} -- 1916
						end -- 1915
						local destination = Path(target, Path:getFilename(source)) -- 1917
						if Content:exist(destination) then -- 1918
							return { -- 1918
								success = false, -- 1918
								message = "target existed" -- 1918
							} -- 1918
						end -- 1918
						if destinations[destination] then -- 1919
							return { -- 1919
								success = false, -- 1919
								message = "duplicate target" -- 1919
							} -- 1919
						end -- 1919
						destinations[destination] = true -- 1920
					end -- 1914
				end -- 1909
				local changes = { } -- 1921
				local affectedSet = { } -- 1922
				local affectedDirectories = { } -- 1923
				local addAffected -- 1924
				addAffected = function(dir) -- 1924
					if affectedSet[dir] then -- 1925
						return -- 1925
					end -- 1925
					affectedSet[dir] = true -- 1926
					affectedDirectories[#affectedDirectories + 1] = dir -- 1927
				end -- 1924
				if operation ~= "delete" then -- 1928
					addAffected(target) -- 1928
				end -- 1928
				for _index_0 = 1, #sources do -- 1929
					local source = sources[_index_0] -- 1929
					addAffected(Path:getPath(source)) -- 1930
					if operation == "delete" then -- 1931
						if not deleteAsset(source) then -- 1932
							return { -- 1932
								success = false, -- 1932
								message = "delete failed", -- 1932
								changes = changes, -- 1932
								affectedDirectories = affectedDirectories -- 1932
							} -- 1932
						end -- 1932
						changes[#changes + 1] = { -- 1933
							old = source -- 1933
						} -- 1933
					else -- 1935
						local destination = Path(target, Path:getFilename(source)) -- 1935
						local ok -- 1936
						if operation == "copy" then -- 1936
							ok = Content:copyAsync(source, destination) -- 1937
						else -- 1939
							ok = moveAsset(source, destination) -- 1939
						end -- 1936
						if not ok then -- 1940
							return { -- 1940
								success = false, -- 1940
								message = operation .. " failed", -- 1940
								changes = changes, -- 1940
								affectedDirectories = affectedDirectories -- 1940
							} -- 1940
						end -- 1940
						changes[#changes + 1] = { -- 1941
							old = source, -- 1941
							new = destination -- 1941
						} -- 1941
					end -- 1931
				end -- 1929
				return { -- 1942
					success = true, -- 1942
					changes = changes, -- 1942
					affectedDirectories = affectedDirectories -- 1942
				} -- 1942
			end -- 1900
		end -- 1900
	end -- 1900
	return { -- 1899
		success = false, -- 1899
		message = "invalid request" -- 1899
	} -- 1899
end) -- 1899
local projectFallbackPaths -- 1944
projectFallbackPaths = function(projectRoot, projFile) -- 1944
	local paths, seen = { }, { } -- 1945
	local add -- 1946
	add = function(dir) -- 1946
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1947
			seen[dir] = true -- 1948
			paths[#paths + 1] = dir -- 1949
		end -- 1947
	end -- 1946
	local addRoot -- 1950
	addRoot = function(root) -- 1950
		local roots = GetProjectSearchPaths(root) -- 1951
		for index = #roots, 1, -1 do -- 1952
			add(roots[index]) -- 1953
		end -- 1952
	end -- 1950
	addRoot(projectRoot) -- 1954
	if projFile and projFile ~= "" then -- 1955
		local projDir = getProjectDirFromFile(projFile) -- 1956
		if projDir then -- 1956
			addRoot(projDir) -- 1957
		else -- 1959
			add(Path:getPath(projFile)) -- 1959
		end -- 1956
	end -- 1955
	return paths -- 1960
end -- 1944
local withProjectSearchPaths -- 1962
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1962
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1963
	if not (#fallbackPaths > 0) then -- 1964
		return fn() -- 1964
	end -- 1964
	local searchPaths = Content.searchPaths -- 1965
	for _index_0 = 1, #fallbackPaths do -- 1966
		local dir = fallbackPaths[_index_0] -- 1966
		Content:addSearchPath(dir) -- 1966
	end -- 1966
	local _ <close> = setmetatable({ }, { -- 1967
		__close = function() -- 1967
			Content.searchPaths = searchPaths -- 1967
		end -- 1967
	}) -- 1967
	return fn() -- 1968
end -- 1962
HttpServer:post("/exist", function(req) -- 1969
	do -- 1970
		local _type_0 = type(req) -- 1970
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1970
		if _tab_0 then -- 1970
			local file -- 1970
			do -- 1970
				local _obj_0 = req.body -- 1970
				local _type_1 = type(_obj_0) -- 1970
				if "table" == _type_1 or "userdata" == _type_1 then -- 1970
					file = _obj_0.file -- 1970
				end -- 1970
			end -- 1970
			if file ~= nil then -- 1970
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1971
					return { -- 1972
						success = Content:exist(file) -- 1972
					} -- 1972
				end) -- 1971
			end -- 1970
		end -- 1970
	end -- 1970
	return { -- 1969
		success = false -- 1969
	} -- 1969
end) -- 1969
HttpServer:postSchedule("/read", function(req) -- 1973
	do -- 1974
		local _type_0 = type(req) -- 1974
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1974
		if _tab_0 then -- 1974
			local path -- 1974
			do -- 1974
				local _obj_0 = req.body -- 1974
				local _type_1 = type(_obj_0) -- 1974
				if "table" == _type_1 or "userdata" == _type_1 then -- 1974
					path = _obj_0.path -- 1974
				end -- 1974
			end -- 1974
			if path ~= nil then -- 1974
				local readFile -- 1975
				readFile = function() -- 1975
					if Content:exist(path) and not Content:isdir(path) then -- 1976
						local content = Content:loadAsync(path) -- 1977
						if content then -- 1977
							return { -- 1978
								content = content, -- 1978
								success = true, -- 1978
								fullPath = Content:getFullPath(path) -- 1978
							} -- 1978
						end -- 1977
					end -- 1976
					return nil -- 1975
				end -- 1975
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 1979
				if result then -- 1979
					return result -- 1979
				end -- 1979
			end -- 1974
		end -- 1974
	end -- 1974
	return { -- 1973
		success = false -- 1973
	} -- 1973
end) -- 1973
local agentDocLanguage -- 1981
agentDocLanguage = function(language) -- 1981
	if language == "zh-Hans" then -- 1982
		return "zh" -- 1982
	else -- 1982
		return "en" -- 1982
	end -- 1982
end -- 1981
HttpServer:postSchedule("/doc/search", function(req) -- 1984
	local body = req.body or { } -- 1985
	local language = body.docLanguage -- 1986
	if not (("en" == language or "zh-Hans" == language)) then -- 1987
		return { -- 1987
			success = false, -- 1987
			message = "unsupported doc language" -- 1987
		} -- 1987
	end -- 1987
	local docType = body.docType -- 1988
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 1989
		return { -- 1989
			success = false, -- 1989
			message = "unsupported doc type" -- 1989
		} -- 1989
	end -- 1989
	local codeLanguage = body.programmingLanguage -- 1990
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 1991
		return { -- 1991
			success = false, -- 1991
			message = "unsupported programming language" -- 1991
		} -- 1991
	end -- 1991
	if not body.pattern then -- 1992
		return { -- 1992
			success = false, -- 1992
			message = "missing pattern" -- 1992
		} -- 1992
	end -- 1992
	local result = nil -- 1993
	AgentTools.searchDoraDocHttp({ -- 1995
		pattern = body.pattern, -- 1995
		docLanguage = agentDocLanguage(language), -- 1996
		docType = docType, -- 1997
		programmingLanguage = codeLanguage, -- 1998
		limit = body.limit, -- 1999
		useRegex = body.useRegex, -- 2000
		caseSensitive = body.caseSensitive, -- 2001
		includeContent = body.includeContent, -- 2002
		contentWindow = body.contentWindow -- 2003
	}, function(res) -- 2004
		result = res -- 2005
	end) -- 1994
	wait(function() -- 2006
		return result ~= nil -- 2006
	end) -- 2006
	if result and result.success then -- 2007
		result.docLanguage = language -- 2008
	end -- 2007
	if result then -- 2009
		return result -- 2010
	else -- 2012
		return { -- 2012
			success = false, -- 2012
			message = "doc search failed" -- 2012
		} -- 2012
	end -- 2009
	return { -- 1984
		success = false, -- 1984
		message = "invalid call" -- 1984
	} -- 1984
end) -- 1984
HttpServer:postSchedule("/doc/read", function(req) -- 2014
	local body = req.body or { } -- 2015
	local language = body.docLanguage -- 2016
	if not (("en" == language or "zh-Hans" == language)) then -- 2017
		return { -- 2017
			success = false, -- 2017
			message = "unsupported doc language" -- 2017
		} -- 2017
	end -- 2017
	if not body.file then -- 2018
		return { -- 2018
			success = false, -- 2018
			message = "missing file" -- 2018
		} -- 2018
	end -- 2018
	local result = AgentTools.readDoraDoc({ -- 2020
		docLanguage = agentDocLanguage(language), -- 2020
		file = body.file, -- 2021
		startLine = body.startLine, -- 2022
		endLine = body.endLine -- 2023
	}) -- 2019
	if result and result.success then -- 2024
		result.docLanguage = language -- 2025
	end -- 2024
	return result -- 2026
end) -- 2014
local readSyncFile -- 2028
readSyncFile = function(req) -- 2028
	do -- 2029
		local _type_0 = type(req) -- 2029
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2029
		if _tab_0 then -- 2029
			local params = req.params -- 2029
			if params ~= nil then -- 2029
				local path = params.path -- 2030
				if not (type(path) == "string" and path ~= "") then -- 2031
					return { -- 2031
						success = false, -- 2031
						message = "invalid path" -- 2031
					} -- 2031
				end -- 2031
				local exts -- 2032
				if params.exts then -- 2032
					local _accum_0 = { } -- 2033
					local _len_0 = 1 -- 2033
					for ext in params.exts:gmatch("[^|]*") do -- 2033
						_accum_0[_len_0] = ext -- 2033
						_len_0 = _len_0 + 1 -- 2033
					end -- 2033
					exts = _accum_0 -- 2033
				else -- 2034
					exts = { -- 2034
						"" -- 2034
					} -- 2034
				end -- 2032
				local readFileAt -- 2035
				readFileAt = function(targetPath) -- 2035
					if Content:exist(targetPath) then -- 2036
						local content = Content:load(targetPath) -- 2037
						if content then -- 2037
							return { -- 2038
								content = content, -- 2038
								success = true, -- 2038
								fullPath = Content:getFullPath(targetPath) -- 2038
							} -- 2038
						end -- 2037
					end -- 2036
					return nil -- 2035
				end -- 2035
				local readFile -- 2039
				readFile = function(fallbackPaths) -- 2039
					for _index_0 = 1, #exts do -- 2040
						local ext = exts[_index_0] -- 2040
						local targetPath = path .. ext -- 2041
						if not Content:isAbsolutePath(targetPath) then -- 2042
							for _index_1 = 1, #fallbackPaths do -- 2043
								local fallback = fallbackPaths[_index_1] -- 2043
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2044
								if fallbackResult then -- 2044
									return fallbackResult -- 2045
								end -- 2044
							end -- 2043
						end -- 2042
						local fileResult = readFileAt(targetPath) -- 2046
						if fileResult then -- 2046
							return fileResult -- 2047
						end -- 2046
					end -- 2040
					return nil -- 2039
				end -- 2039
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2048
				if readResult then -- 2048
					return readResult -- 2049
				end -- 2048
			end -- 2029
		end -- 2029
	end -- 2029
	return { -- 2028
		success = false -- 2028
	} -- 2028
end -- 2028
HttpServer:get("/read-sync", readSyncFile) -- 2051
HttpServer:post("/read-sync", function(req) -- 2052
	return readSyncFile({ -- 2052
		params = req.body -- 2052
	}) -- 2052
end) -- 2052
local addGeneratedSourceHeader -- 2054
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2054
	if preserveTIC80 == nil then -- 2054
		preserveTIC80 = false -- 2054
	end -- 2054
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2055
	if preserveTIC80 then -- 2056
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2057
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2058
		end -- 2057
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2059
	end -- 2056
	return tostring(header) .. "\n" .. tostring(codes) -- 2060
end -- 2054
local compileFileAsync -- 2062
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2062
	if projectRoot == nil then -- 2062
		projectRoot = nil -- 2062
	end -- 2062
	local file = inputFile -- 2063
	local searchPath -- 2064
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2064
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2065
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2068
	elseif not Content:isAbsolutePath(inputFile) then -- 2069
		searchPath = "" -- 2070
	else -- 2071
		local dir = getProjectDirFromFile(inputFile) -- 2071
		if dir then -- 2071
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2072
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2076
		else -- 2078
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2078
			searchPath = "" -- 2081
		end -- 2071
	end -- 2064
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2082
	local yueext = yue.options.extension -- 2083
	local resultCodes = nil -- 2084
	local resultError = nil -- 2085
	do -- 2086
		local _exp_0 = Path:getExt(inputFile) -- 2086
		if yueext == _exp_0 then -- 2086
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2087
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2088
				if not codes then -- 2089
					resultError = err -- 2090
					return -- 2091
				end -- 2089
				local extraGlobal -- 2092
				if isTIC80 then -- 2092
					extraGlobal = tic80APIs -- 2092
				else -- 2092
					extraGlobal = nil -- 2092
				end -- 2092
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2093
				if not success then -- 2094
					local diagnostics -- 2095
					do -- 2095
						local _accum_0 = { } -- 2095
						local _len_0 = 1 -- 2095
						for _index_0 = 1, #message do -- 2095
							local _des_0 = message[_index_0] -- 2095
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2095
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2096
							_len_0 = _len_0 + 1 -- 2096
						end -- 2095
						diagnostics = _accum_0 -- 2095
					end -- 2095
					resultError = table.concat(diagnostics, "\n") -- 2097
					return -- 2098
				end -- 2094
				if codes == "" then -- 2099
					resultCodes = "" -- 2100
					return nil -- 2101
				end -- 2099
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2102
				return resultCodes -- 2103
			end, function(success) -- 2088
				if not success then -- 2104
					if resultCodes == nil then -- 2105
						resultCodes = false -- 2106
					elseif resultCodes ~= "" then -- 2107
						resultCodes = false -- 2108
						resultError = "failed to save " .. tostring(outputFile) -- 2109
					end -- 2105
				end -- 2104
			end) -- 2088
		elseif "tl" == _exp_0 then -- 2110
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2111
			if isTIC80 then -- 2112
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2113
			end -- 2112
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2114
			if codes then -- 2115
				if isTIC80 then -- 2116
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2117
				end -- 2116
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2118
				if not Content:saveAsync(outputFile, resultCodes) then -- 2119
					resultCodes = false -- 2120
					resultError = "failed to save " .. tostring(outputFile) -- 2121
				end -- 2119
			else -- 2123
				resultCodes = false -- 2123
				resultError = err -- 2124
			end -- 2115
		elseif "xml" == _exp_0 then -- 2125
			local codes, err = xml.tolua(sourceCodes) -- 2126
			if codes then -- 2127
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2128
				if not Content:saveAsync(outputFile, resultCodes) then -- 2129
					resultCodes = false -- 2130
					resultError = "failed to save " .. tostring(outputFile) -- 2131
				end -- 2129
			else -- 2133
				resultCodes = false -- 2133
				resultError = err -- 2134
			end -- 2127
		end -- 2086
	end -- 2086
	wait(function() -- 2135
		return resultCodes ~= nil -- 2135
	end) -- 2135
	if resultCodes then -- 2136
		return resultCodes -- 2137
	else -- 2139
		return nil, resultError -- 2139
	end -- 2136
	return nil -- 2062
end -- 2062
HttpServer:postSchedule("/write", function(req) -- 2141
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2142
	local buildSucceeded = false -- 2143
	local _ <close> = setmetatable({ }, { -- 2144
		__close = function() -- 2144
			return finishUpdate(buildSucceeded) -- 2144
		end -- 2144
	}) -- 2144
	do -- 2145
		local _type_0 = type(req) -- 2145
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2145
		if _tab_0 then -- 2145
			local path -- 2145
			do -- 2145
				local _obj_0 = req.body -- 2145
				local _type_1 = type(_obj_0) -- 2145
				if "table" == _type_1 or "userdata" == _type_1 then -- 2145
					path = _obj_0.path -- 2145
				end -- 2145
			end -- 2145
			local content -- 2145
			do -- 2145
				local _obj_0 = req.body -- 2145
				local _type_1 = type(_obj_0) -- 2145
				if "table" == _type_1 or "userdata" == _type_1 then -- 2145
					content = _obj_0.content -- 2145
				end -- 2145
			end -- 2145
			if path ~= nil and content ~= nil then -- 2145
				if Content:saveAsync(path, content) then -- 2146
					do -- 2147
						local _exp_0 = Path:getExt(path) -- 2147
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2147
							if '' == Path:getExt(Path:getName(path)) then -- 2148
								local resultCodes = compileFileAsync(path, content) -- 2149
								buildSucceeded = resultCodes ~= nil -- 2150
								return { -- 2151
									success = true, -- 2151
									resultCodes = resultCodes -- 2151
								} -- 2151
							end -- 2148
						end -- 2147
					end -- 2147
					buildSucceeded = true -- 2152
					return { -- 2153
						success = true -- 2153
					} -- 2153
				end -- 2146
			end -- 2145
		end -- 2145
	end -- 2145
	return { -- 2141
		success = false -- 2141
	} -- 2141
end) -- 2141
local getWaProjectDirFromFile = nil -- 2155
HttpServer:postSchedule("/build", function(req) -- 2157
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2158
	local buildSucceeded = false -- 2159
	local _ <close> = setmetatable({ }, { -- 2160
		__close = function() -- 2160
			return finishUpdate(buildSucceeded) -- 2160
		end -- 2160
	}) -- 2160
	do -- 2161
		local _type_0 = type(req) -- 2161
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2161
		if _tab_0 then -- 2161
			local path -- 2161
			do -- 2161
				local _obj_0 = req.body -- 2161
				local _type_1 = type(_obj_0) -- 2161
				if "table" == _type_1 or "userdata" == _type_1 then -- 2161
					path = _obj_0.path -- 2161
				end -- 2161
			end -- 2161
			if path ~= nil then -- 2161
				local projectRoot = req.body.projectRoot -- 2162
				if Content:isdir(path) then -- 2163
					local projDir = getWaProjectDirFromFile(path) -- 2164
					if projDir then -- 2164
						local message = Wasm:buildWaAsync(projDir) -- 2165
						if message == "" then -- 2166
							return { -- 2167
								success = true -- 2167
							} -- 2167
						else -- 2169
							return { -- 2169
								success = false, -- 2169
								message = message -- 2169
							} -- 2169
						end -- 2166
					end -- 2164
				end -- 2163
				local _exp_0 = Path:getExt(path) -- 2170
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2171
					local content = Content:loadAsync(path) -- 2172
					if content then -- 2172
						local result = godotCheckAsync(path, content, false) -- 2173
						buildSucceeded = result.success and not result.skipped -- 2174
						return { -- 2175
							success = buildSucceeded, -- 2175
							resultCodes = "", -- 2175
							info = result.info -- 2175
						} -- 2175
					end -- 2172
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2176
					if '' == Path:getExt(Path:getName(path)) then -- 2177
						local content = Content:loadAsync(path) -- 2178
						if content then -- 2178
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2179
							if resultCodes then -- 2180
								buildSucceeded = true -- 2181
								return { -- 2182
									success = true, -- 2182
									resultCodes = resultCodes -- 2182
								} -- 2182
							end -- 2180
							return { -- 2183
								success = false, -- 2183
								message = compileError or "Compilation failed" -- 2183
							} -- 2183
						end -- 2178
					end -- 2177
				elseif "wa" == _exp_0 then -- 2184
					local projDir = getWaProjectDirFromFile(path) -- 2185
					if projDir then -- 2185
						local message = Wasm:buildWaAsync(projDir) -- 2186
						if message == "" then -- 2187
							return { -- 2188
								success = true -- 2188
							} -- 2188
						else -- 2190
							return { -- 2190
								success = false, -- 2190
								message = message -- 2190
							} -- 2190
						end -- 2187
					else -- 2192
						return { -- 2192
							success = false, -- 2192
							message = 'Wa file needs a project' -- 2192
						} -- 2192
					end -- 2185
				end -- 2170
			end -- 2161
		end -- 2161
	end -- 2161
	return { -- 2157
		success = false -- 2157
	} -- 2157
end) -- 2157
local extentionLevels = { -- 2195
	vs = 2, -- 2195
	bl = 2, -- 2196
	ts = 1, -- 2197
	tsx = 1, -- 2198
	tl = 1, -- 2199
	yue = 1, -- 2200
	xml = 1, -- 2201
	lua = 0 -- 2202
} -- 2194
local visitAssets -- 2204
visitAssets = function(path, workspace, builtin, recursive) -- 2204
	if recursive == nil then -- 2204
		recursive = true -- 2204
	end -- 2204
	local children = nil -- 2205
	local dirs = Content:getDirs(path) -- 2206
	for _index_0 = 1, #dirs do -- 2207
		local dir = dirs[_index_0] -- 2207
		local dirPath = Path(path, dir) -- 2208
		if workspace then -- 2209
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2210
				goto _continue_0 -- 2211
			end -- 2210
			if isIDEWebViewProfilePath(dirPath) then -- 2212
				goto _continue_0 -- 2212
			end -- 2212
		elseif dir == ".git" or dir == ".godot" then -- 2213
			goto _continue_0 -- 2214
		end -- 2209
		if not children then -- 2215
			children = { } -- 2215
		end -- 2215
		if recursive then -- 2216
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2217
		else -- 2219
			children[#children + 1] = { -- 2220
				key = dirPath, -- 2220
				dir = true, -- 2221
				title = dir, -- 2222
				builtin = builtin, -- 2223
				isLeaf = false -- 2224
			} -- 2219
		end -- 2216
		::_continue_0:: -- 2208
	end -- 2207
	local files = Content:getFiles(path) -- 2226
	local names = { } -- 2227
	for _index_0 = 1, #files do -- 2228
		local file = files[_index_0] -- 2228
		if (".DS_Store" == file) then -- 2229
			goto _continue_1 -- 2230
		end -- 2229
		local ext = Path:getExt(file) -- 2231
		if not extentionLevels[ext] then -- 2232
			names[file] = "" -- 2233
			goto _continue_1 -- 2234
		end -- 2232
		local name = Path:getName(file) -- 2235
		ext = names[name] -- 2236
		if ext then -- 2236
			local lv1 -- 2237
			do -- 2237
				local _exp_0 = extentionLevels[ext] -- 2237
				if _exp_0 ~= nil then -- 2237
					lv1 = _exp_0 -- 2237
				else -- 2237
					lv1 = -1 -- 2237
				end -- 2237
			end -- 2237
			ext = Path:getExt(file) -- 2238
			local lv2 -- 2239
			do -- 2239
				local _exp_0 = extentionLevels[ext] -- 2239
				if _exp_0 ~= nil then -- 2239
					lv2 = _exp_0 -- 2239
				else -- 2239
					lv2 = -1 -- 2239
				end -- 2239
			end -- 2239
			if lv2 > lv1 then -- 2240
				names[name] = ext -- 2241
			elseif lv2 == lv1 then -- 2242
				names[name .. '.' .. ext] = "" -- 2243
			end -- 2240
		else -- 2245
			ext = Path:getExt(file) -- 2245
			if not extentionLevels[ext] then -- 2246
				names[file] = "" -- 2247
			else -- 2249
				names[name] = ext -- 2249
			end -- 2246
		end -- 2236
		::_continue_1:: -- 2229
	end -- 2228
	do -- 2250
		local _accum_0 = { } -- 2250
		local _len_0 = 1 -- 2250
		for name, ext in pairs(names) do -- 2250
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2250
			_len_0 = _len_0 + 1 -- 2250
		end -- 2250
		files = _accum_0 -- 2250
	end -- 2250
	for _index_0 = 1, #files do -- 2251
		local file = files[_index_0] -- 2251
		if not children then -- 2252
			children = { } -- 2252
		end -- 2252
		children[#children + 1] = { -- 2254
			key = Path(path, file), -- 2254
			dir = false, -- 2255
			title = file, -- 2256
			builtin = builtin -- 2257
		} -- 2253
	end -- 2251
	if children then -- 2259
		table.sort(children, function(a, b) -- 2260
			if a.dir == b.dir then -- 2261
				return a.title < b.title -- 2262
			else -- 2264
				return a.dir -- 2264
			end -- 2261
		end) -- 2260
	end -- 2259
	return { -- 2266
		key = path, -- 2266
		dir = true, -- 2267
		title = Path:getFilename(path), -- 2268
		builtin = builtin, -- 2269
		isLeaf = not children, -- 2270
		children = children -- 2271
	} -- 2265
end -- 2204
HttpServer:post("/assets/children", function(req) -- 2274
	do -- 2275
		local _type_0 = type(req) -- 2275
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2275
		if _tab_0 then -- 2275
			local path -- 2275
			do -- 2275
				local _obj_0 = req.body -- 2275
				local _type_1 = type(_obj_0) -- 2275
				if "table" == _type_1 or "userdata" == _type_1 then -- 2275
					path = _obj_0.path -- 2275
				end -- 2275
			end -- 2275
			if path ~= nil then -- 2275
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2276
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2277
					return { -- 2277
						success = false -- 2277
					} -- 2277
				end -- 2277
				if workspace and isIDEWebViewProfilePath(path) then -- 2278
					return { -- 2278
						success = false -- 2278
					} -- 2278
				end -- 2278
				local node = visitAssets(path, workspace, builtin, false) -- 2279
				return { -- 2280
					success = true, -- 2280
					children = node.children or { } -- 2280
				} -- 2280
			end -- 2275
		end -- 2275
	end -- 2275
	return { -- 2274
		success = false -- 2274
	} -- 2274
end) -- 2274
HttpServer:post("/assets/files", function(req) -- 2282
	do -- 2283
		local _type_0 = type(req) -- 2283
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2283
		if _tab_0 then -- 2283
			local path -- 2283
			do -- 2283
				local _obj_0 = req.body -- 2283
				local _type_1 = type(_obj_0) -- 2283
				if "table" == _type_1 or "userdata" == _type_1 then -- 2283
					path = _obj_0.path -- 2283
				end -- 2283
			end -- 2283
			if path ~= nil then -- 2283
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2284
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2285
				if not (workspace or builtin) then -- 2286
					return { -- 2286
						success = false -- 2286
					} -- 2286
				end -- 2286
				if not (Content:exist(path) and Content:isdir(path)) then -- 2287
					return { -- 2287
						success = false -- 2287
					} -- 2287
				end -- 2287
				if workspace and isIDEWebViewProfilePath(path) then -- 2288
					return { -- 2288
						success = false -- 2288
					} -- 2288
				end -- 2288
				local globs = { -- 2289
					"**", -- 2289
					"!**/.DS_Store", -- 2289
					"!**/.godot/**" -- 2289
				} -- 2289
				if workspace then -- 2290
					globs = { -- 2292
						"**", -- 2292
						"!**/.DS_Store", -- 2292
						"!**/.upload/**", -- 2293
						"!**/.download/**", -- 2293
						"!**/.www/**", -- 2294
						"!**/.build/**", -- 2294
						"!**/.git/**", -- 2295
						"!**/.cache/**", -- 2295
						"!**/.godot/**", -- 2296
						"!**/node_modules/**" -- 2297
					} -- 2291
				end -- 2290
				local files -- 2299
				do -- 2299
					local _accum_0 = { } -- 2299
					local _len_0 = 1 -- 2299
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2299
					for _index_0 = 1, #_list_0 do -- 2299
						local file = _list_0[_index_0] -- 2299
						local fullPath = Path(path, file) -- 2300
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2301
							goto _continue_0 -- 2301
						end -- 2301
						_accum_0[_len_0] = fullPath -- 2302
						_len_0 = _len_0 + 1 -- 2300
						::_continue_0:: -- 2300
					end -- 2299
					files = _accum_0 -- 2299
				end -- 2299
				return { -- 2303
					success = true, -- 2303
					files = files -- 2303
				} -- 2303
			end -- 2283
		end -- 2283
	end -- 2283
	return { -- 2282
		success = false -- 2282
	} -- 2282
end) -- 2282
local _anon_func_6 = function(builtinChildren, workspace, zh) -- 2347
	local _tab_0 = { -- 2347
		{ -- 2348
			key = Path(Content.assetPath), -- 2348
			dir = true, -- 2349
			builtin = true, -- 2350
			title = zh and "内置资源" or "Built-in", -- 2351
			children = builtinChildren -- 2352
		} -- 2347
	} -- 2354
	local _obj_0 = workspace.children or { } -- 2354
	local _idx_0 = #_tab_0 + 1 -- 2354
	for _index_0 = 1, #_obj_0 do -- 2354
		local _value_0 = _obj_0[_index_0] -- 2354
		_tab_0[_idx_0] = _value_0 -- 2354
		_idx_0 = _idx_0 + 1 -- 2354
	end -- 2354
	return _tab_0 -- 2347
end -- 2347
HttpServer:post("/assets", function(req) -- 2305
	local Entry = require("Script.Dev.Entry") -- 2306
	local engineDev = Entry.getEngineDev() -- 2307
	local workspace -- 2308
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2308
		workspace = { } -- 2309
	else -- 2311
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2311
	end -- 2308
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2312
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2313
	readme.title = zh and "说明文档" or "Readme" -- 2314
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2315
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2316
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2317
	tools.title = zh and "开发工具" or "Tools" -- 2318
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2319
	font.title = zh and "字体" or "Font" -- 2320
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2321
	lib.title = zh and "程序库" or "Lib" -- 2322
	if engineDev then -- 2323
		local _list_0 = lib.children -- 2324
		for _index_0 = 1, #_list_0 do -- 2324
			local child = _list_0[_index_0] -- 2324
			if not (child.title == "Dora") then -- 2325
				goto _continue_0 -- 2325
			end -- 2325
			local title = zh and "zh-Hans" or "en" -- 2326
			do -- 2327
				local _accum_0 = { } -- 2327
				local _len_0 = 1 -- 2327
				local _list_1 = child.children -- 2327
				for _index_1 = 1, #_list_1 do -- 2327
					local c = _list_1[_index_1] -- 2327
					if c.title ~= title then -- 2327
						_accum_0[_len_0] = c -- 2327
						_len_0 = _len_0 + 1 -- 2327
					end -- 2327
				end -- 2327
				child.children = _accum_0 -- 2327
			end -- 2327
			break -- 2328
			::_continue_0:: -- 2325
		end -- 2324
	else -- 2330
		local _accum_0 = { } -- 2330
		local _len_0 = 1 -- 2330
		local _list_0 = lib.children -- 2330
		for _index_0 = 1, #_list_0 do -- 2330
			local child = _list_0[_index_0] -- 2330
			if child.title ~= "Dora" then -- 2330
				_accum_0[_len_0] = child -- 2330
				_len_0 = _len_0 + 1 -- 2330
			end -- 2330
		end -- 2330
		lib.children = _accum_0 -- 2330
	end -- 2323
	local builtinChildren = { -- 2331
		readme, -- 2331
		apiDoc, -- 2331
		tools, -- 2331
		font, -- 2331
		lib -- 2331
	} -- 2331
	if engineDev then -- 2332
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2333
		do -- 2334
			local _obj_0 = dev.children -- 2334
			_obj_0[#_obj_0 + 1] = { -- 2335
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2335
				dir = false, -- 2336
				builtin = true, -- 2337
				title = "init.yue" -- 2338
			} -- 2334
		end -- 2334
		builtinChildren[#builtinChildren + 1] = dev -- 2340
	end -- 2332
	return { -- 2342
		key = Content.writablePath, -- 2342
		dir = true, -- 2343
		root = true, -- 2344
		title = "Assets", -- 2345
		children = _anon_func_6(builtinChildren, workspace, zh) -- 2346
	} -- 2341
end) -- 2305
HttpServer:post("/entry/list", function(req) -- 2358
	local Entry = require("Script.Dev.Entry") -- 2359
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2360
	res.success = true -- 2361
	return res -- 2362
end) -- 2358
HttpServer:post("/run/status", function() -- 2364
	local Entry = require("Script.Dev.Entry") -- 2365
	return Entry.getCurrentEntryStatus() -- 2366
end) -- 2364
HttpServer:postSchedule("/run", function(req) -- 2368
	do -- 2369
		local _type_0 = type(req) -- 2369
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2369
		if _tab_0 then -- 2369
			local file -- 2369
			do -- 2369
				local _obj_0 = req.body -- 2369
				local _type_1 = type(_obj_0) -- 2369
				if "table" == _type_1 or "userdata" == _type_1 then -- 2369
					file = _obj_0.file -- 2369
				end -- 2369
			end -- 2369
			if file ~= nil then -- 2369
				if not (type(file) == "string" and file ~= "") then -- 2370
					return { -- 2370
						success = false -- 2370
					} -- 2370
				end -- 2370
				if not Content:isAbsolutePath(file) then -- 2371
					local devFile = Path(Content.writablePath, file) -- 2372
					if Content:exist(devFile) then -- 2373
						file = devFile -- 2373
					end -- 2373
				end -- 2371
				local asProj = req.body.asProj -- 2374
				local isDir = Content:exist(file) and Content:isdir(file) -- 2375
				if isDir and asProj == false then -- 2376
					return { -- 2376
						success = false -- 2376
					} -- 2376
				end -- 2376
				local Entry = require("Script.Dev.Entry") -- 2377
				local workDir -- 2378
				if asProj or (isDir and asProj == nil) then -- 2379
					local projectRoot = req.body.projectRoot -- 2380
					if isDir then -- 2381
						workDir = file -- 2382
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2383
						workDir = projectRoot -- 2384
					else -- 2386
						workDir = getProjectDirFromFile(file) -- 2386
					end -- 2381
					if not (workDir and isProjectRootDir(workDir)) then -- 2387
						return { -- 2387
							success = false, -- 2387
							err = "Project has no Dora init entry." -- 2387
						} -- 2387
					end -- 2387
					Entry.allClear() -- 2388
					local target = Path(workDir, "init") -- 2389
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2390
					local success, err = Entry.enterEntryAsync({ -- 2391
						entryName = "Project", -- 2391
						fileName = target, -- 2391
						workDir = workDir, -- 2391
						projectRoot = workDir, -- 2391
						runKind = "project" -- 2391
					}) -- 2391
					if success and not err and req.body.waitForFrame == true then -- 2392
						local RunTransition = require("Script.Dev.RunTransition") -- 2393
						success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2394
					end -- 2392
					return { -- 2395
						success = success, -- 2395
						target = Path:getName(workDir), -- 2395
						err = err -- 2395
					} -- 2395
				else -- 2397
					workDir = getProjectDirFromFile(file) -- 2397
					if not workDir and Path:getExt(file) == "wasm" then -- 2398
						local parent = Path:getPath(file) -- 2399
						if Content:exist(Path(parent, "wa.mod")) then -- 2400
							workDir = parent -- 2401
						end -- 2400
					end -- 2398
				end -- 2379
				Entry.allClear() -- 2402
				file = Path:replaceExt(file, "") -- 2403
				local entry = { -- 2405
					entryName = Path:getName(file), -- 2405
					fileName = file, -- 2406
					runKind = "file" -- 2407
				} -- 2404
				if workDir then -- 2408
					entry.workDir = workDir -- 2409
					entry.projectRoot = workDir -- 2410
				end -- 2408
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2411
				local success, err = Entry.enterEntryAsync(entry) -- 2412
				if success and not err and req.body.waitForFrame == true then -- 2413
					local RunTransition = require("Script.Dev.RunTransition") -- 2414
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2415
				end -- 2413
				return { -- 2416
					success = success, -- 2416
					err = err -- 2416
				} -- 2416
			end -- 2369
		end -- 2369
	end -- 2369
	return { -- 2368
		success = false -- 2368
	} -- 2368
end) -- 2368
local _anon_func_7 = function(result) -- 2458
	if result.success then -- 2458
		return nil -- 2458
	else -- 2458
		return "PREVIEW_FAILED" -- 2458
	end -- 2458
end -- 2458
HttpServer:postSchedule("/agent/preview", function(req) -- 2418
	local releaseAgent = AgentHost.acquire() -- 2419
	local _ <close> = setmetatable({ }, { -- 2420
		__close = function() -- 2420
			return releaseAgent() -- 2420
		end -- 2420
	}) -- 2420
	do -- 2421
		local _type_0 = type(req) -- 2421
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2421
		if _tab_0 then -- 2421
			local projectRoot -- 2421
			do -- 2421
				local _obj_0 = req.body -- 2421
				local _type_1 = type(_obj_0) -- 2421
				if "table" == _type_1 or "userdata" == _type_1 then -- 2421
					projectRoot = _obj_0.projectRoot -- 2421
				end -- 2421
			end -- 2421
			if projectRoot ~= nil then -- 2421
				if not getProjectSourceRoot(projectRoot) then -- 2422
					return { -- 2422
						success = false, -- 2422
						code = "INVALID_PROJECT", -- 2422
						message = "projectRoot must be an existing absolute directory" -- 2422
					} -- 2422
				end -- 2422
				local entryFile = req.body.entry or "init.lua" -- 2423
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2424
					return { -- 2424
						success = false, -- 2424
						code = "INVALID_ENTRY", -- 2424
						message = "entry must be a non-empty project-relative path" -- 2424
					} -- 2424
				end -- 2424
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2425
					0.5 -- 2425
				} -- 2425
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2426
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2427
					return { -- 2427
						success = false, -- 2427
						code = "INVALID_QUEUE_TIMEOUT", -- 2427
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2427
					} -- 2427
				end -- 2427
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2428
				local AgentOperation = require("Agent.Tool.Operation") -- 2429
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2430
				local requestId = AgentOperation.createOperationId() -- 2431
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2432
				if not enqueued.success then -- 2433
					return { -- 2433
						success = false, -- 2433
						code = "ENTRY_QUEUE_REJECTED", -- 2433
						message = enqueued.message -- 2433
					} -- 2433
				end -- 2433
				local queuedAt = App.runningTime -- 2434
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2435
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2436
						local state = agentEntryRunQueue:get(requestId) -- 2437
						agentEntryRunQueue:cancel(requestId) -- 2438
						return { -- 2440
							success = false, -- 2440
							code = "ENTRY_QUEUE_TIMEOUT", -- 2441
							message = "timed out waiting for the Dora entry runtime", -- 2442
							requestId = requestId, -- 2443
							queuePosition = state.position -- 2444
						} -- 2439
					end -- 2436
					sleep() -- 2445
				end -- 2435
				local queueWaitSeconds = App.runningTime - queuedAt -- 2446
				local _ <close> = setmetatable({ }, { -- 2447
					__close = function() -- 2447
						return agentEntryRunQueue:release(requestId) -- 2447
					end -- 2447
				}) -- 2447
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2448
				local Entry = require("Script.Dev.Entry") -- 2449
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2451
					workDir = projectRoot, -- 2451
					operationId = requestId, -- 2452
					print = function() end -- 2453
				}, Entry) -- 2450
				local result = preview({ -- 2455
					entry = entryFile, -- 2455
					captureAtSeconds = captureAtSeconds -- 2455
				}) -- 2455
				return { -- 2457
					success = result.success, -- 2457
					code = _anon_func_7(result), -- 2458
					message = result.message, -- 2459
					requestId = requestId, -- 2460
					queueWaitSeconds = queueWaitSeconds, -- 2461
					interruptedUserRun = result.interruptedUserRun, -- 2462
					files = result.files, -- 2463
					frames = result.frames -- 2464
				} -- 2456
			end -- 2421
		end -- 2421
	end -- 2421
	return { -- 2418
		success = false, -- 2418
		message = "invalid call" -- 2418
	} -- 2418
end) -- 2418
HttpServer:postSchedule("/agent/command", function(req) -- 2466
	local releaseAgent = AgentHost.acquire() -- 2467
	local _ <close> = setmetatable({ }, { -- 2468
		__close = function() -- 2468
			return releaseAgent() -- 2468
		end -- 2468
	}) -- 2468
	do -- 2469
		local _type_0 = type(req) -- 2469
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2469
		if _tab_0 then -- 2469
			local body = req.body -- 2469
			if body ~= nil then -- 2469
				local projectRoot = body.projectRoot -- 2470
				if not getProjectSourceRoot(projectRoot) then -- 2471
					return { -- 2471
						success = false, -- 2471
						code = "INVALID_PROJECT", -- 2471
						message = "projectRoot must be an existing absolute directory" -- 2471
					} -- 2471
				end -- 2471
				local AgentValidation = require("Agent.Tool.Validation") -- 2472
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2473
				if not validated.success then -- 2474
					return { -- 2474
						success = false, -- 2474
						code = "INVALID_COMMAND", -- 2474
						message = validated.message -- 2474
					} -- 2474
				end -- 2474
				local input = validated.value -- 2475
				local AgentCommand = require("Agent.Tool.Command") -- 2476
				local result = nil -- 2477
				local failure = nil -- 2478
				local promise = AgentCommand.executeCommand({ -- 2480
					workDir = projectRoot, -- 2480
					mode = input.mode, -- 2481
					code = input.code, -- 2482
					command = input.command, -- 2483
					cwd = input.cwd, -- 2484
					timeoutSeconds = input.timeoutSeconds -- 2485
				}) -- 2479
				promise:addCallbacks((function(_, value) -- 2486
					result = value -- 2486
				end), (function(_, err) -- 2486
					failure = tostring(err) -- 2486
				end)) -- 2486
				wait(function() -- 2487
					return result ~= nil or failure ~= nil -- 2487
				end) -- 2487
				if failure then -- 2488
					return { -- 2488
						success = false, -- 2488
						code = "COMMAND_BRIDGE_FAILED", -- 2488
						message = failure -- 2488
					} -- 2488
				end -- 2488
				if not result.success then -- 2489
					result.code = "COMMAND_FAILED" -- 2490
				end -- 2489
				return result -- 2491
			end -- 2469
		end -- 2469
	end -- 2469
	return { -- 2466
		success = false, -- 2466
		code = "INVALID_COMMAND", -- 2466
		message = "invalid call" -- 2466
	} -- 2466
end) -- 2466
HttpServer:postSchedule("/stop", function() -- 2493
	local Entry = require("Script.Dev.Entry") -- 2494
	return { -- 2495
		success = Entry.stop() -- 2495
	} -- 2495
end) -- 2493
local minifyAsync -- 2497
minifyAsync = function(sourcePath, minifyPath) -- 2497
	if not Content:exist(sourcePath) then -- 2498
		return -- 2498
	end -- 2498
	local Entry = require("Script.Dev.Entry") -- 2499
	local errors = { } -- 2500
	local files = Entry.getAllFiles(sourcePath, { -- 2501
		"lua" -- 2501
	}, true) -- 2501
	do -- 2502
		local _accum_0 = { } -- 2502
		local _len_0 = 1 -- 2502
		for _index_0 = 1, #files do -- 2502
			local file = files[_index_0] -- 2502
			if file:sub(1, 1) ~= '.' then -- 2502
				_accum_0[_len_0] = file -- 2502
				_len_0 = _len_0 + 1 -- 2502
			end -- 2502
		end -- 2502
		files = _accum_0 -- 2502
	end -- 2502
	local paths -- 2503
	do -- 2503
		local _tbl_0 = { } -- 2503
		for _index_0 = 1, #files do -- 2503
			local file = files[_index_0] -- 2503
			_tbl_0[Path:getPath(file)] = true -- 2503
		end -- 2503
		paths = _tbl_0 -- 2503
	end -- 2503
	for path in pairs(paths) do -- 2504
		Content:mkdir(Path(minifyPath, path)) -- 2504
	end -- 2504
	local _ <close> = setmetatable({ }, { -- 2505
		__close = function() -- 2505
			package.loaded["luaminify.FormatMini"] = nil -- 2506
			package.loaded["luaminify.ParseLua"] = nil -- 2507
			package.loaded["luaminify.Scope"] = nil -- 2508
			package.loaded["luaminify.Util"] = nil -- 2509
		end -- 2505
	}) -- 2505
	local FormatMini -- 2510
	do -- 2510
		local _obj_0 = require("luaminify") -- 2510
		FormatMini = _obj_0.FormatMini -- 2510
	end -- 2510
	local fileCount = #files -- 2511
	local count = 0 -- 2512
	for _index_0 = 1, #files do -- 2513
		local file = files[_index_0] -- 2513
		thread(function() -- 2514
			local _ <close> = setmetatable({ }, { -- 2515
				__close = function() -- 2515
					count = count + 1 -- 2515
				end -- 2515
			}) -- 2515
			local input = Path(sourcePath, file) -- 2516
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2517
			if Content:exist(input) then -- 2518
				local sourceCodes = Content:loadAsync(input) -- 2519
				local res, err = FormatMini(sourceCodes) -- 2520
				if res then -- 2521
					Content:saveAsync(output, res) -- 2522
					return print("Minify " .. tostring(file)) -- 2523
				else -- 2525
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2525
				end -- 2521
			else -- 2527
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2527
			end -- 2518
		end) -- 2514
		sleep() -- 2528
	end -- 2513
	wait(function() -- 2529
		return count == fileCount -- 2529
	end) -- 2529
	if #errors > 0 then -- 2530
		print(table.concat(errors, '\n')) -- 2531
	end -- 2530
	print("Obfuscation done.") -- 2532
	return files -- 2533
end -- 2497
local zipping = false -- 2535
HttpServer:postSchedule("/zip", function(req) -- 2536
	do -- 2537
		local _type_0 = type(req) -- 2537
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2537
		if _tab_0 then -- 2537
			local path -- 2537
			do -- 2537
				local _obj_0 = req.body -- 2537
				local _type_1 = type(_obj_0) -- 2537
				if "table" == _type_1 or "userdata" == _type_1 then -- 2537
					path = _obj_0.path -- 2537
				end -- 2537
			end -- 2537
			local zipFile -- 2537
			do -- 2537
				local _obj_0 = req.body -- 2537
				local _type_1 = type(_obj_0) -- 2537
				if "table" == _type_1 or "userdata" == _type_1 then -- 2537
					zipFile = _obj_0.zipFile -- 2537
				end -- 2537
			end -- 2537
			local obfuscated -- 2537
			do -- 2537
				local _obj_0 = req.body -- 2537
				local _type_1 = type(_obj_0) -- 2537
				if "table" == _type_1 or "userdata" == _type_1 then -- 2537
					obfuscated = _obj_0.obfuscated -- 2537
				end -- 2537
			end -- 2537
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2537
				if zipping then -- 2538
					goto failed -- 2538
				end -- 2538
				zipping = true -- 2539
				local _ <close> = setmetatable({ }, { -- 2540
					__close = function() -- 2540
						zipping = false -- 2540
					end -- 2540
				}) -- 2540
				if not Content:exist(path) then -- 2541
					goto failed -- 2541
				end -- 2541
				Content:mkdir(Path:getPath(zipFile)) -- 2542
				if obfuscated then -- 2543
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2544
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2545
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2546
					Content:remove(scriptPath) -- 2547
					Content:remove(obfuscatedPath) -- 2548
					Content:remove(tempPath) -- 2549
					Content:mkdir(scriptPath) -- 2550
					Content:mkdir(obfuscatedPath) -- 2551
					Content:mkdir(tempPath) -- 2552
					if not Content:copyAsync(path, tempPath) then -- 2553
						goto failed -- 2553
					end -- 2553
					local Entry = require("Script.Dev.Entry") -- 2554
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2555
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2556
						"tl", -- 2556
						"yue", -- 2556
						"lua", -- 2556
						"ts", -- 2556
						"tsx", -- 2556
						"vs", -- 2556
						"bl", -- 2556
						"xml", -- 2556
						"wa", -- 2556
						"mod" -- 2556
					}, true) -- 2556
					for _index_0 = 1, #scriptFiles do -- 2557
						local file = scriptFiles[_index_0] -- 2557
						Content:remove(Path(tempPath, file)) -- 2558
					end -- 2557
					for _index_0 = 1, #luaFiles do -- 2559
						local file = luaFiles[_index_0] -- 2559
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2560
					end -- 2559
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2561
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2562
					end) then -- 2561
						goto failed -- 2561
					end -- 2561
					return { -- 2563
						success = true -- 2563
					} -- 2563
				else -- 2565
					return { -- 2565
						success = Content:zipAsync(path, zipFile, function(file) -- 2565
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2566
						end) -- 2565
					} -- 2565
				end -- 2543
			end -- 2537
		end -- 2537
	end -- 2537
	::failed:: -- 2567
	return { -- 2536
		success = false -- 2536
	} -- 2536
end) -- 2536
HttpServer:postSchedule("/unzip", function(req) -- 2569
	do -- 2570
		local _type_0 = type(req) -- 2570
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2570
		if _tab_0 then -- 2570
			local zipFile -- 2570
			do -- 2570
				local _obj_0 = req.body -- 2570
				local _type_1 = type(_obj_0) -- 2570
				if "table" == _type_1 or "userdata" == _type_1 then -- 2570
					zipFile = _obj_0.zipFile -- 2570
				end -- 2570
			end -- 2570
			local path -- 2570
			do -- 2570
				local _obj_0 = req.body -- 2570
				local _type_1 = type(_obj_0) -- 2570
				if "table" == _type_1 or "userdata" == _type_1 then -- 2570
					path = _obj_0.path -- 2570
				end -- 2570
			end -- 2570
			if zipFile ~= nil and path ~= nil then -- 2570
				return { -- 2571
					success = Content:unzipAsync(zipFile, path, function(file) -- 2571
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2572
					end) -- 2571
				} -- 2571
			end -- 2570
		end -- 2570
	end -- 2570
	return { -- 2569
		success = false -- 2569
	} -- 2569
end) -- 2569
HttpServer:post("/editing-info", function(req) -- 2574
	local Entry = require("Script.Dev.Entry") -- 2575
	local config = Entry.getConfig() -- 2576
	local _type_0 = type(req) -- 2577
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2577
	local _match_0 = false -- 2577
	if _tab_0 then -- 2577
		local editingInfo -- 2577
		do -- 2577
			local _obj_0 = req.body -- 2577
			local _type_1 = type(_obj_0) -- 2577
			if "table" == _type_1 or "userdata" == _type_1 then -- 2577
				editingInfo = _obj_0.editingInfo -- 2577
			end -- 2577
		end -- 2577
		if editingInfo ~= nil then -- 2577
			_match_0 = true -- 2577
			config.editingInfo = editingInfo -- 2578
			return { -- 2579
				success = true -- 2579
			} -- 2579
		end -- 2577
	end -- 2577
	if not _match_0 then -- 2577
		if not (config.editingInfo ~= nil) then -- 2581
			local folder -- 2582
			if App.locale:match('^zh') then -- 2582
				folder = 'zh-Hans' -- 2582
			else -- 2582
				folder = 'en' -- 2582
			end -- 2582
			config.editingInfo = json.encode({ -- 2584
				index = 0, -- 2584
				files = { -- 2586
					{ -- 2587
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2587
						title = "welcome.md" -- 2588
					} -- 2586
				} -- 2585
			}) -- 2583
		end -- 2581
		return { -- 2592
			success = true, -- 2592
			editingInfo = config.editingInfo -- 2592
		} -- 2592
	end -- 2577
end) -- 2574
HttpServer:post("/command", function(req) -- 2594
	do -- 2595
		local _type_0 = type(req) -- 2595
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2595
		if _tab_0 then -- 2595
			local code -- 2595
			do -- 2595
				local _obj_0 = req.body -- 2595
				local _type_1 = type(_obj_0) -- 2595
				if "table" == _type_1 or "userdata" == _type_1 then -- 2595
					code = _obj_0.code -- 2595
				end -- 2595
			end -- 2595
			local log -- 2595
			do -- 2595
				local _obj_0 = req.body -- 2595
				local _type_1 = type(_obj_0) -- 2595
				if "table" == _type_1 or "userdata" == _type_1 then -- 2595
					log = _obj_0.log -- 2595
				end -- 2595
			end -- 2595
			if code ~= nil and log ~= nil then -- 2595
				emit("AppCommand", code, log) -- 2596
				return { -- 2597
					success = true -- 2597
				} -- 2597
			end -- 2595
		end -- 2595
	end -- 2595
	return { -- 2594
		success = false -- 2594
	} -- 2594
end) -- 2594
HttpServer:post("/log/save", function() -- 2599
	local folder = ".download" -- 2600
	local fullLogFile = "dora_full_logs.txt" -- 2601
	local fullFolder = Path(Content.writablePath, folder) -- 2602
	Content:mkdir(fullFolder) -- 2603
	local logPath = Path(fullFolder, fullLogFile) -- 2604
	if App:saveLog(logPath) then -- 2605
		return { -- 2606
			success = true, -- 2606
			path = Path(folder, fullLogFile) -- 2606
		} -- 2606
	end -- 2605
	return { -- 2599
		success = false -- 2599
	} -- 2599
end) -- 2599
local tailLines -- 2608
tailLines = function(text, count) -- 2608
	local lines = { } -- 2609
	text = text:gsub("\r\n", "\n") -- 2610
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2611
		lines[#lines + 1] = line -- 2612
	end -- 2611
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2613
		table.remove(lines) -- 2614
	end -- 2613
	local start = math.max(1, #lines - count + 1) -- 2615
	local out = { } -- 2616
	for i = start, #lines do -- 2617
		out[#out + 1] = lines[i] -- 2618
	end -- 2617
	return table.concat(out, "\n") -- 2619
end -- 2608
HttpServer:post("/log", function(req) -- 2621
	local count = 100 -- 2622
	if req and req.body and req.body.count ~= nil then -- 2623
		count = req.body.count -- 2624
	end -- 2623
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2625
		return { -- 2626
			success = false, -- 2626
			message = "count must be a positive integer" -- 2626
		} -- 2626
	end -- 2625
	local folder = ".download" -- 2627
	local fullLogFile = "dora_full_logs.txt" -- 2628
	local fullFolder = Path(Content.writablePath, folder) -- 2629
	Content:mkdir(fullFolder) -- 2630
	local logPath = Path(fullFolder, fullLogFile) -- 2631
	if App:saveLog(logPath) then -- 2632
		local text = Content:load(logPath) -- 2633
		if text then -- 2634
			return { -- 2635
				success = true, -- 2635
				log = tailLines(text, count) -- 2635
			} -- 2635
		else -- 2637
			return { -- 2637
				success = false, -- 2637
				message = "failed to read log" -- 2637
			} -- 2637
		end -- 2634
	else -- 2639
		return { -- 2639
			success = false, -- 2639
			message = "failed to save log" -- 2639
		} -- 2639
	end -- 2632
	return { -- 2621
		success = false -- 2621
	} -- 2621
end) -- 2621
HttpServer:post("/yarn/check", function(req) -- 2641
	local yarncompile = require("yarncompile") -- 2642
	do -- 2643
		local _type_0 = type(req) -- 2643
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2643
		if _tab_0 then -- 2643
			local code -- 2643
			do -- 2643
				local _obj_0 = req.body -- 2643
				local _type_1 = type(_obj_0) -- 2643
				if "table" == _type_1 or "userdata" == _type_1 then -- 2643
					code = _obj_0.code -- 2643
				end -- 2643
			end -- 2643
			if code ~= nil then -- 2643
				local jsonObject = json.decode(code) -- 2644
				if jsonObject then -- 2644
					local errors = { } -- 2645
					local _list_0 = jsonObject.nodes -- 2646
					for _index_0 = 1, #_list_0 do -- 2646
						local node = _list_0[_index_0] -- 2646
						local title, body = node.title, node.body -- 2647
						local luaCode, err = yarncompile(body) -- 2648
						if not luaCode then -- 2648
							errors[#errors + 1] = title .. ":" .. err -- 2649
						end -- 2648
					end -- 2646
					return { -- 2650
						success = true, -- 2650
						syntaxError = table.concat(errors, "\n\n") -- 2650
					} -- 2650
				end -- 2644
			end -- 2643
		end -- 2643
	end -- 2643
	return { -- 2641
		success = false -- 2641
	} -- 2641
end) -- 2641
HttpServer:post("/yarn/check-file", function(req) -- 2652
	local yarncompile = require("yarncompile") -- 2653
	do -- 2654
		local _type_0 = type(req) -- 2654
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2654
		if _tab_0 then -- 2654
			local code -- 2654
			do -- 2654
				local _obj_0 = req.body -- 2654
				local _type_1 = type(_obj_0) -- 2654
				if "table" == _type_1 or "userdata" == _type_1 then -- 2654
					code = _obj_0.code -- 2654
				end -- 2654
			end -- 2654
			if code ~= nil then -- 2654
				local res, _, err = yarncompile(code, true) -- 2655
				if not res then -- 2655
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2656
					return { -- 2657
						success = false, -- 2657
						message = message, -- 2657
						line = line, -- 2657
						column = column, -- 2657
						node = node -- 2657
					} -- 2657
				end -- 2655
			end -- 2654
		end -- 2654
	end -- 2654
	return { -- 2652
		success = true -- 2652
	} -- 2652
end) -- 2652
getWaProjectDirFromFile = function(file) -- 2659
	local current -- 2660
	if Content:isdir(file) then -- 2660
		current = file -- 2660
	else -- 2660
		current = Path:getPath(file) -- 2660
	end -- 2660
	if current == "" then -- 2661
		return nil -- 2661
	end -- 2661
	repeat -- 2662
		local modPath = Path(current, "wa.mod") -- 2663
		if Content:exist(modPath) then -- 2664
			return current, modPath -- 2665
		end -- 2664
		local parent = Path:getPath(current) -- 2666
		if parent == "" or parent == current then -- 2667
			break -- 2667
		end -- 2667
		current = parent -- 2668
	until false -- 2662
	return nil -- 2670
end -- 2659
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2672
	do -- 2673
		local _type_0 = type(req) -- 2673
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2673
		if _tab_0 then -- 2673
			local path -- 2673
			do -- 2673
				local _obj_0 = req.body -- 2673
				local _type_1 = type(_obj_0) -- 2673
				if "table" == _type_1 or "userdata" == _type_1 then -- 2673
					path = _obj_0.path -- 2673
				end -- 2673
			end -- 2673
			if path ~= nil then -- 2673
				local projDir = getWaProjectDirFromFile(path) -- 2674
				if projDir then -- 2674
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2675
					if not Content:exist(sourceDoraPath) then -- 2676
						return { -- 2677
							success = false, -- 2677
							message = "missing dora template" -- 2677
						} -- 2677
					end -- 2676
					local targetVendorPath = Path(projDir, "vendor") -- 2678
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2679
					if not Content:exist(targetVendorPath) then -- 2680
						if not Content:mkdir(targetVendorPath) then -- 2681
							return { -- 2682
								success = false, -- 2682
								message = "failed to create vendor folder" -- 2682
							} -- 2682
						end -- 2681
					elseif not Content:isdir(targetVendorPath) then -- 2683
						return { -- 2684
							success = false, -- 2684
							message = "vendor path is not a folder" -- 2684
						} -- 2684
					end -- 2680
					if Content:exist(targetDoraPath) then -- 2685
						if not Content:remove(targetDoraPath) then -- 2686
							return { -- 2687
								success = false, -- 2687
								message = "failed to remove old dora" -- 2687
							} -- 2687
						end -- 2686
					end -- 2685
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2688
						return { -- 2689
							success = false, -- 2689
							message = "failed to copy dora" -- 2689
						} -- 2689
					end -- 2688
					return { -- 2690
						success = true -- 2690
					} -- 2690
				else -- 2692
					return { -- 2692
						success = false, -- 2692
						message = 'Wa file needs a project' -- 2692
					} -- 2692
				end -- 2674
			end -- 2673
		end -- 2673
	end -- 2673
	return { -- 2672
		success = false, -- 2672
		message = "invalid call" -- 2672
	} -- 2672
end) -- 2672
HttpServer:postSchedule("/wa/build", function(req) -- 2694
	do -- 2695
		local _type_0 = type(req) -- 2695
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2695
		if _tab_0 then -- 2695
			local path -- 2695
			do -- 2695
				local _obj_0 = req.body -- 2695
				local _type_1 = type(_obj_0) -- 2695
				if "table" == _type_1 or "userdata" == _type_1 then -- 2695
					path = _obj_0.path -- 2695
				end -- 2695
			end -- 2695
			if path ~= nil then -- 2695
				local projDir = getWaProjectDirFromFile(path) -- 2696
				if projDir then -- 2696
					local message = Wasm:buildWaAsync(projDir) -- 2697
					if message == "" then -- 2698
						return { -- 2699
							success = true -- 2699
						} -- 2699
					else -- 2701
						return { -- 2701
							success = false, -- 2701
							message = message -- 2701
						} -- 2701
					end -- 2698
				else -- 2703
					return { -- 2703
						success = false, -- 2703
						message = 'Wa file needs a project' -- 2703
					} -- 2703
				end -- 2696
			end -- 2695
		end -- 2695
	end -- 2695
	return { -- 2704
		success = false, -- 2704
		message = 'failed to build' -- 2704
	} -- 2704
end) -- 2694
HttpServer:postSchedule("/wa/format", function(req) -- 2706
	do -- 2707
		local _type_0 = type(req) -- 2707
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2707
		if _tab_0 then -- 2707
			local file -- 2707
			do -- 2707
				local _obj_0 = req.body -- 2707
				local _type_1 = type(_obj_0) -- 2707
				if "table" == _type_1 or "userdata" == _type_1 then -- 2707
					file = _obj_0.file -- 2707
				end -- 2707
			end -- 2707
			if file ~= nil then -- 2707
				local code = Wasm:formatWaAsync(file) -- 2708
				if code == "" then -- 2709
					return { -- 2710
						success = false -- 2710
					} -- 2710
				else -- 2712
					return { -- 2712
						success = true, -- 2712
						code = code -- 2712
					} -- 2712
				end -- 2709
			end -- 2707
		end -- 2707
	end -- 2707
	return { -- 2713
		success = false -- 2713
	} -- 2713
end) -- 2706
HttpServer:postSchedule("/wa/create", function(req) -- 2715
	do -- 2716
		local _type_0 = type(req) -- 2716
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2716
		if _tab_0 then -- 2716
			local path -- 2716
			do -- 2716
				local _obj_0 = req.body -- 2716
				local _type_1 = type(_obj_0) -- 2716
				if "table" == _type_1 or "userdata" == _type_1 then -- 2716
					path = _obj_0.path -- 2716
				end -- 2716
			end -- 2716
			if path ~= nil then -- 2716
				if not Content:exist(Path:getPath(path)) then -- 2717
					return { -- 2718
						success = false, -- 2718
						message = "target path not existed" -- 2718
					} -- 2718
				end -- 2717
				if Content:exist(path) then -- 2719
					return { -- 2720
						success = false, -- 2720
						message = "target project folder existed" -- 2720
					} -- 2720
				end -- 2719
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2721
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2722
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2723
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2724
					return { -- 2727
						success = false, -- 2727
						message = "missing template project" -- 2727
					} -- 2727
				end -- 2724
				if not Content:mkdir(path) then -- 2728
					return { -- 2729
						success = false, -- 2729
						message = "failed to create project folder" -- 2729
					} -- 2729
				end -- 2728
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2730
					Content:remove(path) -- 2731
					return { -- 2732
						success = false, -- 2732
						message = "failed to copy template" -- 2732
					} -- 2732
				end -- 2730
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2733
					Content:remove(path) -- 2734
					return { -- 2735
						success = false, -- 2735
						message = "failed to copy template" -- 2735
					} -- 2735
				end -- 2733
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2736
					Content:remove(path) -- 2737
					return { -- 2738
						success = false, -- 2738
						message = "failed to copy template" -- 2738
					} -- 2738
				end -- 2736
				return { -- 2739
					success = true -- 2739
				} -- 2739
			end -- 2716
		end -- 2716
	end -- 2716
	return { -- 2715
		success = false, -- 2715
		message = "invalid call" -- 2715
	} -- 2715
end) -- 2715
local tsSnapshotGlobs = { -- 2742
	"**/*.ts", -- 2742
	"**/*.tsx", -- 2743
	"**/*.lua", -- 2744
	"!**/.*/**", -- 2745
	"!**/node_modules/**", -- 2746
	"!**/CMakeFiles/**" -- 2747
} -- 2741
local luaRuntimeModules -- 2749
do -- 2749
	local modules = { } -- 2750
	for name in pairs(_compilerRuntimeModules or { }) do -- 2751
		modules[#modules + 1] = name -- 2752
	end -- 2751
	local _list_0 = (_loveCompilerModules and _loveCompilerModules() or { }) -- 2753
	for _index_0 = 1, #_list_0 do -- 2753
		local name = _list_0[_index_0] -- 2753
		modules[#modules + 1] = name -- 2754
	end -- 2753
	table.sort(modules) -- 2755
	luaRuntimeModules = modules -- 2756
end -- 2749
HttpServer:post("/ts/runtime-modules", function() -- 2758
	return { -- 2758
		success = true, -- 2758
		luaRuntimeModules = luaRuntimeModules, -- 2758
		assetPath = Content.assetPath -- 2758
	} -- 2758
end) -- 2758
local compilerDeclarationRoot -- 2760
compilerDeclarationRoot = function() -- 2760
	local locale -- 2761
	if App.locale:match('^zh') then -- 2761
		locale = 'zh-Hans' -- 2761
	else -- 2761
		locale = 'en' -- 2761
	end -- 2761
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2762
end -- 2760
local compilerDefaultLib -- 2764
compilerDefaultLib = function() -- 2764
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2764
end -- 2764
local _anon_func_8 = function(file) -- 2801
	local _val_0 = Path:getExt(file) -- 2801
	return "ts" == _val_0 or "tsx" == _val_0 -- 2801
end -- 2801
local collectTSVirtualFiles -- 2766
collectTSVirtualFiles = function(sourceRoot) -- 2766
	local files = { } -- 2767
	local seen = { } -- 2768
	local loaded = { } -- 2769
	local sliceStarted = App.runningTime -- 2772
	local addFile -- 2773
	addFile = function(file, moduleName, virtualFile) -- 2773
		if moduleName == nil then -- 2773
			moduleName = nil -- 2773
		end -- 2773
		if virtualFile == nil then -- 2773
			virtualFile = nil -- 2773
		end -- 2773
		local targetFile = virtualFile or file -- 2774
		do -- 2775
			local entry = seen[targetFile] -- 2775
			if entry then -- 2775
				if moduleName and moduleName ~= "" then -- 2776
					entry.moduleName = moduleName -- 2776
				end -- 2776
				return -- 2777
			end -- 2775
		end -- 2775
		if App.runningTime - sliceStarted >= 0.004 then -- 2778
			sleep() -- 2779
			sliceStarted = App.runningTime -- 2780
		end -- 2778
		if loaded[file] == nil then -- 2781
			loaded[file] = Content:load(file) or false -- 2782
		end -- 2781
		local content = loaded[file] -- 2783
		if content then -- 2783
			local entry = { -- 2784
				file = targetFile, -- 2784
				content = content -- 2784
			} -- 2784
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2785
				entry.sourcePath = file -- 2785
			end -- 2785
			if moduleName and moduleName ~= "" then -- 2786
				entry.moduleName = moduleName -- 2786
			end -- 2786
			seen[targetFile] = entry -- 2787
			files[#files + 1] = entry -- 2788
		end -- 2783
	end -- 2773
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2789
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2790
		local builtinPrefix -- 2792
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2792
			builtinPrefix = "Script/" -- 2793
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2794
			builtinPrefix = "" -- 2795
		else -- 2797
			builtinPrefix = nil -- 2797
		end -- 2792
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2798
		for _index_0 = 1, #_list_0 do -- 2798
			local subFile = _list_0[_index_0] -- 2798
			local file = Path(sourceRoot, subFile) -- 2799
			local moduleName = nil -- 2800
			if builtinPrefix and _anon_func_8(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2801
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2802
				if relative then -- 2802
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2803
				end -- 2802
			end -- 2801
			addFile(file, moduleName) -- 2804
		end -- 2798
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2805
		if Content:isdir(libraryRoot) then -- 2806
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2807
			for _index_0 = 1, #_list_1 do -- 2807
				local subFile = _list_1[_index_0] -- 2807
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2808
			end -- 2807
		end -- 2806
	end -- 2789
	local _list_0 = { -- 2809
		"Dev", -- 2809
		"Tools" -- 2809
	} -- 2809
	for _index_0 = 1, #_list_0 do -- 2809
		local namespace = _list_0[_index_0] -- 2809
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2810
		if Content:isdir(builtinRoot) then -- 2811
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2812
			for _index_1 = 1, #_list_1 do -- 2812
				local subFile = _list_1[_index_1] -- 2812
				local file = Path(builtinRoot, subFile) -- 2813
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2814
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2815
			end -- 2812
		end -- 2811
	end -- 2809
	local declarationRoot = compilerDeclarationRoot() -- 2816
	local _list_1 = Content:getFiles(declarationRoot) -- 2817
	for _index_0 = 1, #_list_1 do -- 2817
		local file = _list_1[_index_0] -- 2817
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2818
			local fullPath = Path(declarationRoot, file) -- 2819
			local moduleName = Path:getName(Path:getName(file)) -- 2820
			addFile(fullPath, moduleName) -- 2821
		end -- 2818
	end -- 2817
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2822
	local lualibBundleTarget -- 2823
	if sourceRoot then -- 2823
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2823
	else -- 2823
		lualibBundleTarget = "lualib_bundle.lua" -- 2823
	end -- 2823
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2824
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2825
	local _list_2 = Content:getFiles(lualibRoot) -- 2826
	for _index_0 = 1, #_list_2 do -- 2826
		local file = _list_2[_index_0] -- 2826
		if Path:getExt(file) == "lua" then -- 2827
			local virtualFile -- 2828
			if sourceRoot then -- 2828
				virtualFile = Path(sourceRoot, "lualib", file) -- 2828
			else -- 2828
				virtualFile = Path("lualib", file) -- 2828
			end -- 2828
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2829
		end -- 2827
	end -- 2826
	return files -- 2830
end -- 2766
local supportsCompilerWebView -- 2832
supportsCompilerWebView = function() -- 2832
	local _val_0 = App.platform -- 2832
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2832
end -- 2832
local projectCompilerScriptRoot -- 2833
projectCompilerScriptRoot = function(sourceRoot) -- 2833
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2834
		return nil -- 2834
	end -- 2834
	return GetProjectScriptRoot(sourceRoot) -- 2835
end -- 2833
local _anon_func_9 = function(file) -- 2839
	local _val_0 = Path:getExt(file) -- 2839
	return "ts" == _val_0 or "tsx" == _val_0 -- 2839
end -- 2839
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2837
	do -- 2838
		local _type_0 = type(req) -- 2838
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2838
		if _tab_0 then -- 2838
			local file -- 2838
			do -- 2838
				local _obj_0 = req.body -- 2838
				local _type_1 = type(_obj_0) -- 2838
				if "table" == _type_1 or "userdata" == _type_1 then -- 2838
					file = _obj_0.file -- 2838
				end -- 2838
			end -- 2838
			if file ~= nil then -- 2838
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_9(file)) then -- 2839
					return invalidArguments -- 2839
				end -- 2839
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2840
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2841
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2842
					return invalidArguments -- 2842
				end -- 2842
				return { -- 2844
					success = true, -- 2844
					projectRoot = snapshotRoot, -- 2845
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2846
					files = collectTSVirtualFiles(snapshotRoot), -- 2847
					luaRuntimeModules = luaRuntimeModules, -- 2848
					assetPath = Content.assetPath, -- 2849
					defaultLibFileName = compilerDefaultLib() -- 2850
				} -- 2843
			end -- 2838
		end -- 2838
	end -- 2838
	return invalidArguments -- 2837
end) -- 2837
local webIDECompilerReady = false -- 2852
local webIDEConnectionGeneration = 0 -- 2853
local tsProbeId = 0 -- 2854
local probeWebIDECompiler -- 2856
probeWebIDECompiler = function(isCancelled) -- 2856
	if HttpServer.wsConnectionCount == 0 then -- 2857
		return false -- 2857
	end -- 2857
	tsProbeId = tsProbeId + 1 -- 2858
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2859
	local generation = webIDEConnectionGeneration -- 2860
	local done, ready = false, false -- 2861
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2862
	local listener = Node() -- 2863
	listener:gslot("AppWS", function(event) -- 2864
		if event.type == "Receive" then -- 2865
			local res = json.decode(event.msg) -- 2866
			if res then -- 2866
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2867
					responses = responses + 1 -- 2868
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2869
					done = ready or responses >= expectedResponses -- 2870
				end -- 2867
			end -- 2866
		end -- 2865
	end) -- 2864
	emit("AppWS", "Send", json.encode({ -- 2871
		name = "TranspileTSProbe", -- 2871
		id = requestId -- 2871
	})) -- 2871
	local deadline = App.runningTime + 5 -- 2872
	wait(function() -- 2873
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2873
	end) -- 2873
	listener:removeFromParent() -- 2874
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2875
	if generation == webIDEConnectionGeneration then -- 2876
		webIDECompilerReady = ready -- 2876
	end -- 2876
	return ready -- 2877
end -- 2856
local compilerConnectionListener = Node() -- 2879
compilerConnectionListener:addTo(Director.systemUI) -- 2881
local _anon_func_10 = function(event) -- 2883
	local _val_0 = event.type -- 2883
	return "Open" == _val_0 or "Close" == _val_0 -- 2883
end -- 2883
compilerConnectionListener:gslot("AppWS", function(event) -- 2882
	if _anon_func_10(event) then -- 2883
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2884
		webIDECompilerReady = false -- 2885
		if HttpServer.wsConnectionCount > 0 then -- 2886
			return thread(function() -- 2887
				return probeWebIDECompiler() -- 2887
			end) -- 2887
		end -- 2886
	end -- 2883
end) -- 2882
local _anon_func_11 = function(res) -- 2955
	if res.success then -- 2955
		return "tool" -- 2955
	else -- 2955
		return res.failureKind -- 2955
	end -- 2955
end -- 2955
local transpileTSFileWithWebIDE -- 2889
do -- 2889
	local tsBuildRequestId = 0 -- 2890
	local webIDECompilerJobs = { } -- 2891
	local snapshotIds = setmetatable({ }, { -- 2892
		__mode = "k" -- 2892
	}) -- 2892
	local previousSnapshot = nil -- 2893
	local packFiles -- 2894
	packFiles = function(files, base) -- 2894
		local contents, contentIds, entries = { }, { }, { } -- 2895
		for _index_0 = 1, #files do -- 2896
			local entry = files[_index_0] -- 2896
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2897
			if base and base[file] == content then -- 2898
				entries[#entries + 1] = { -- 2899
					file = file, -- 2899
					moduleName = moduleName, -- 2899
					sourcePath = sourcePath, -- 2899
					unchanged = true -- 2899
				} -- 2899
				goto _continue_0 -- 2900
			end -- 2898
			local index = contentIds[content] -- 2901
			if not index then -- 2902
				index = #contents + 1 -- 2903
				contents[index] = content -- 2904
				contentIds[content] = index -- 2905
			end -- 2902
			entries[#entries + 1] = { -- 2906
				file = file, -- 2906
				moduleName = moduleName, -- 2906
				sourcePath = sourcePath, -- 2906
				index = index -- 2906
			} -- 2906
			::_continue_0:: -- 2897
		end -- 2896
		return { -- 2907
			contents = contents, -- 2907
			entries = entries -- 2907
		} -- 2907
	end -- 2894
	HttpServer:post("/ts/compiler-job", function(req) -- 2909
		do -- 2910
			local _type_0 = type(req) -- 2910
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2910
			if _tab_0 then -- 2910
				local id -- 2910
				do -- 2910
					local _obj_0 = req.body -- 2910
					local _type_1 = type(_obj_0) -- 2910
					if "table" == _type_1 or "userdata" == _type_1 then -- 2910
						id = _obj_0.id -- 2910
					end -- 2910
				end -- 2910
				if id ~= nil then -- 2910
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2911
					if job then -- 2911
						if not (req.body.packed == true) then -- 2912
							return job -- 2912
						end -- 2912
						local response = { } -- 2913
						for key, value in pairs(job) do -- 2914
							if not (key == "files") then -- 2915
								response[key] = value -- 2915
							end -- 2915
						end -- 2914
						local base = nil -- 2916
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2917
							base = previousSnapshot -- 2918
						end -- 2917
						response.packedFiles = packFiles(job.files, base and base.files) -- 2919
						response.packedFiles.baseId = base and base.id -- 2920
						local byPath = { } -- 2921
						local _list_0 = job.files -- 2922
						for _index_0 = 1, #_list_0 do -- 2922
							local entry = _list_0[_index_0] -- 2922
							byPath[entry.file] = entry.content -- 2923
						end -- 2922
						previousSnapshot = { -- 2924
							id = snapshotIds[job.files], -- 2924
							root = job.projectRoot, -- 2924
							files = byPath -- 2924
						} -- 2924
						return response -- 2925
					end -- 2911
				end -- 2910
			end -- 2910
		end -- 2910
		return { -- 2909
			success = false, -- 2909
			message = "TypeScript compiler job expired" -- 2909
		} -- 2909
	end) -- 2909
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2926
		if not probeWebIDECompiler(isCancelled) then -- 2927
			if isCancelled and isCancelled() then -- 2928
				return { -- 2929
					success = false, -- 2929
					file = file, -- 2929
					message = "build canceled", -- 2929
					interrupted = true -- 2929
				} -- 2929
			end -- 2928
			return { -- 2930
				success = false, -- 2930
				file = file, -- 2930
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2930
				failureKind = "tool" -- 2930
			} -- 2930
		end -- 2927
		tsBuildRequestId = tsBuildRequestId + 1 -- 2931
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2932
		snapshotIds[files] = snapshotIds[files] or requestId -- 2933
		local done = false -- 2934
		local result = nil -- 2935
		local phase = "receiving the source snapshot" -- 2936
		local deadline = App.runningTime + 90 -- 2937
		webIDECompilerJobs[requestId] = { -- 2938
			success = true, -- 2938
			file = file, -- 2938
			content = content, -- 2938
			projectRoot = sourceRoot, -- 2938
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2938
			files = files, -- 2938
			luaRuntimeModules = luaRuntimeModules, -- 2938
			assetPath = Content.assetPath, -- 2938
			defaultLibFileName = compilerDefaultLib() -- 2938
		} -- 2938
		local _ <close> = setmetatable({ }, { -- 2939
			__close = function() -- 2939
				webIDECompilerJobs[requestId] = nil -- 2939
			end -- 2939
		}) -- 2939
		local listener = Node() -- 2940
		listener:gslot("AppWS", function(event) -- 2941
			if event.type == "Receive" then -- 2942
				local res = json.decode(event.msg) -- 2943
				if res then -- 2943
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2944
						phase = "compiling TypeScript" -- 2945
						deadline = App.runningTime + 30 -- 2946
					end -- 2944
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 2947
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2948
							local luaFile = Path:replaceExt(file, "lua") -- 2949
							if Content:save(luaFile, res.luaCode) then -- 2950
								result = { -- 2951
									success = true, -- 2951
									file = file -- 2951
								} -- 2951
							else -- 2953
								result = { -- 2953
									success = false, -- 2953
									file = file, -- 2953
									message = "failed to save " .. tostring(luaFile) -- 2953
								} -- 2953
							end -- 2950
						else -- 2955
							result = { -- 2955
								success = false, -- 2955
								file = file, -- 2955
								message = res.message or "Compiler returned no Lua output", -- 2955
								failureKind = _anon_func_11(res) -- 2955
							} -- 2955
						end -- 2948
						done = true -- 2956
					end -- 2947
				end -- 2943
			end -- 2942
		end) -- 2941
		emit("AppWS", "Send", json.encode({ -- 2957
			name = "TranspileTS", -- 2957
			id = requestId, -- 2957
			snapshotViaHttp = true, -- 2957
			snapshotId = snapshotIds[files], -- 2957
			file = file -- 2957
		})) -- 2957
		wait(function() -- 2958
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2958
		end) -- 2958
		listener:removeFromParent() -- 2959
		if not done then -- 2960
			webIDECompilerReady = false -- 2961
			if isCancelled and isCancelled() then -- 2962
				return { -- 2963
					success = false, -- 2963
					file = file, -- 2963
					message = "build canceled", -- 2963
					interrupted = true -- 2963
				} -- 2963
			end -- 2962
			local message -- 2964
			if HttpServer.wsConnectionCount == 0 then -- 2964
				message = "Web IDE disconnected during TypeScript build" -- 2965
			else -- 2967
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 2967
			end -- 2964
			return { -- 2968
				success = false, -- 2968
				file = file, -- 2968
				message = message, -- 2968
				failureKind = "tool" -- 2968
			} -- 2968
		end -- 2960
		return result -- 2969
	end -- 2926
end -- 2889
local compilerReadyTimeout <const> = 15 -- 2971
local compilerBuildTimeout <const> = 30 -- 2972
local compilerIdleCloseSeconds <const> = 8 -- 2973
local compilerReady = false -- 2974
local compilerRequested = false -- 2975
local compilerFailure = nil -- 2976
local compilerUsers = 0 -- 2977
local compilerCloseGeneration = 0 -- 2978
local compilerJobId = 0 -- 2979
local compilerJobs = { } -- 2980
local compilerResults = { } -- 2981
local compilerInFlight = { } -- 2982
HttpServer:post("/compiler/ready", function() -- 2984
	if not compilerRequested then -- 2985
		return { -- 2985
			success = false -- 2985
		} -- 2985
	end -- 2985
	compilerReady = true -- 2986
	return { -- 2987
		success = true -- 2987
	} -- 2987
end) -- 2984
HttpServer:post("/compiler/failure", function(req) -- 2989
	if not compilerRequested then -- 2990
		return { -- 2990
			success = false -- 2990
		} -- 2990
	end -- 2990
	do -- 2991
		local _type_0 = type(req) -- 2991
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2991
		if _tab_0 then -- 2991
			local message -- 2991
			do -- 2991
				local _obj_0 = req.body -- 2991
				local _type_1 = type(_obj_0) -- 2991
				if "table" == _type_1 or "userdata" == _type_1 then -- 2991
					message = _obj_0.message -- 2991
				end -- 2991
			end -- 2991
			if message ~= nil then -- 2991
				if type(message) == "string" then -- 2992
					compilerFailure = message -- 2993
					compilerReady = false -- 2994
					return { -- 2995
						success = true -- 2995
					} -- 2995
				end -- 2992
			end -- 2991
		end -- 2991
	end -- 2991
	return { -- 2989
		success = false -- 2989
	} -- 2989
end) -- 2989
HttpServer:postSchedule("/compiler/poll", function() -- 2997
	if not compilerRequested then -- 2998
		return { -- 2998
			success = false -- 2998
		} -- 2998
	end -- 2998
	compilerReady = true -- 2999
	local deadline = App.runningTime + 5 -- 3000
	wait(function() -- 3001
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3001
	end) -- 3001
	if not (compilerRequested and not compilerFailure) then -- 3002
		return { -- 3002
			success = false -- 3002
		} -- 3002
	end -- 3002
	local job = table.remove(compilerJobs, 1) -- 3003
	if job then -- 3004
		compilerInFlight[job.id] = true -- 3005
	end -- 3004
	return { -- 3006
		success = true, -- 3006
		job = job -- 3006
	} -- 3006
end) -- 2997
HttpServer:post("/compiler/result", function(req) -- 3008
	do -- 3009
		local _type_0 = type(req) -- 3009
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3009
		if _tab_0 then -- 3009
			local body = req.body -- 3009
			if body ~= nil then -- 3009
				local id = body.id -- 3010
				if not (id and compilerInFlight[id]) then -- 3011
					return { -- 3011
						success = false, -- 3011
						message = "invalid compiler job" -- 3011
					} -- 3011
				end -- 3011
				compilerInFlight[id] = nil -- 3012
				compilerResults[id] = body -- 3013
				return { -- 3014
					success = true -- 3014
				} -- 3014
			end -- 3009
		end -- 3009
	end -- 3009
	return { -- 3008
		success = false -- 3008
	} -- 3008
end) -- 3008
local acquireCompiler -- 3016
acquireCompiler = function() -- 3016
	compilerUsers = compilerUsers + 1 -- 3017
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3018
	if not compilerRequested then -- 3019
		compilerRequested = true -- 3020
		compilerReady = false -- 3021
		compilerFailure = nil -- 3022
		return emit("AppWebView", "/compiler.html", true) -- 3023
	end -- 3019
end -- 3016
local releaseCompiler -- 3025
releaseCompiler = function() -- 3025
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3026
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3027
	if not (compilerUsers == 0) then -- 3028
		return -- 3028
	end -- 3028
	local closeGeneration = compilerCloseGeneration -- 3029
	return thread(function() -- 3030
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3031
		wait(function() -- 3032
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3033
		end) -- 3032
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3038
			compilerRequested = false -- 3039
			compilerReady = false -- 3040
			return emit("AppWebView", "/compiler.html", false) -- 3041
		end -- 3038
	end) -- 3030
end -- 3025
local removeCompilerJob -- 3043
removeCompilerJob = function(id) -- 3043
	for index = #compilerJobs, 1, -1 do -- 3044
		if compilerJobs[index].id == id then -- 3045
			table.remove(compilerJobs, index) -- 3046
		end -- 3045
	end -- 3044
	compilerInFlight[id] = nil -- 3047
	compilerResults[id] = nil -- 3048
end -- 3043
local transpileTSFileWithCompiler -- 3050
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3050
	acquireCompiler() -- 3051
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3052
	wait(function() -- 3053
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3053
	end) -- 3053
	if not compilerReady then -- 3054
		releaseCompiler() -- 3055
		if isCancelled and isCancelled() then -- 3056
			return { -- 3057
				success = false, -- 3057
				file = file, -- 3057
				message = "build canceled", -- 3057
				interrupted = true -- 3057
			} -- 3057
		end -- 3056
		return { -- 3058
			success = false, -- 3058
			file = file, -- 3058
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3058
			failureKind = "tool" -- 3058
		} -- 3058
	end -- 3054
	compilerJobId = compilerJobId + 1 -- 3059
	local jobId = compilerJobId -- 3060
	compilerJobs[#compilerJobs + 1] = { -- 3062
		id = jobId, -- 3062
		file = file, -- 3063
		content = content, -- 3064
		projectRoot = sourceRoot, -- 3065
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3066
		files = files, -- 3067
		luaRuntimeModules = luaRuntimeModules, -- 3068
		assetPath = Content.assetPath, -- 3069
		defaultLibFileName = compilerDefaultLib() -- 3070
	} -- 3061
	local deadline = App.runningTime + compilerBuildTimeout -- 3071
	wait(function() -- 3072
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3072
	end) -- 3072
	local response = compilerResults[jobId] -- 3073
	removeCompilerJob(jobId) -- 3074
	releaseCompiler() -- 3075
	if not response then -- 3076
		if isCancelled and isCancelled() then -- 3077
			return { -- 3078
				success = false, -- 3078
				file = file, -- 3078
				message = "build canceled", -- 3078
				interrupted = true -- 3078
			} -- 3078
		end -- 3077
		return { -- 3079
			success = false, -- 3079
			file = file, -- 3079
			message = compilerFailure or "TypeScript transpile timed out", -- 3079
			failureKind = "tool" -- 3079
		} -- 3079
	end -- 3076
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3080
		local luaFile = Path:replaceExt(file, "lua") -- 3081
		if Content:save(luaFile, response.luaCode) then -- 3082
			return { -- 3083
				success = true, -- 3083
				file = file -- 3083
			} -- 3083
		end -- 3082
		return { -- 3084
			success = false, -- 3084
			file = file, -- 3084
			message = "failed to save " .. tostring(luaFile) -- 3084
		} -- 3084
	end -- 3080
	return { -- 3085
		success = false, -- 3085
		file = file, -- 3085
		message = response.message or "TypeScript transpile failed" -- 3085
	} -- 3085
end -- 3050
local compilerFailureListener = Node() -- 3087
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3088
	compilerFailure = message -- 3089
	compilerReady = false -- 3090
end) -- 3088
local transpileTSFile -- 3092
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3092
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3093
	files = files or collectTSVirtualFiles(sourceRoot) -- 3094
	if HttpServer.wsConnectionCount > 0 then -- 3095
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3096
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3097
			return result -- 3097
		end -- 3097
		webIDECompilerReady = false -- 3098
	end -- 3095
	if supportsCompilerWebView() then -- 3099
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3100
	end -- 3099
	return { -- 3101
		success = false, -- 3101
		file = file, -- 3101
		message = "Web IDE compiler not connected", -- 3101
		failureKind = "tool" -- 3101
	} -- 3101
end -- 3092
local buildTypeScriptFiles -- 3103
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3103
	local messages = { } -- 3104
	local recordResult -- 3105
	recordResult = function(result) -- 3105
		messages[#messages + 1] = result -- 3106
		if onResult then -- 3107
			return onResult(result) -- 3107
		end -- 3107
	end -- 3105
	local fileData = { } -- 3108
	for _index_0 = 1, #files do -- 3109
		local file = files[_index_0] -- 3109
		if "d" == Path:getExt(Path:getName(file)) then -- 3110
			goto _continue_0 -- 3110
		end -- 3110
		local content = Content:load(file) -- 3111
		if content then -- 3111
			if content:match("^%s*<%?xml") then -- 3112
				goto _continue_0 -- 3112
			end -- 3112
			fileData[file] = content -- 3113
			emit("AppWS", "Send", json.encode({ -- 3114
				name = "UpdateFile", -- 3114
				file = file, -- 3114
				exists = true, -- 3114
				content = content, -- 3114
				projectRoot = sourceRoot -- 3114
			})) -- 3114
		else -- 3116
			recordResult({ -- 3116
				success = false, -- 3116
				file = file, -- 3116
				message = "failed to read file" -- 3116
			}) -- 3116
		end -- 3111
		::_continue_0:: -- 3110
	end -- 3109
	if next(fileData) then -- 3117
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3118
		for file, content in pairs(fileData) do -- 3119
			if isCancelled and isCancelled() then -- 3120
				break -- 3120
			end -- 3120
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3121
		end -- 3119
	end -- 3117
	return messages -- 3122
end -- 3103
local _anon_func_12 = function(message, title) -- 3131
	if message then -- 3131
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3131
	else -- 3131
		return "Failed to build " .. tostring(title) -- 3131
	end -- 3131
end -- 3131
local logTypeScriptBuildResult -- 3124
logTypeScriptBuildResult = function(result) -- 3124
	local file = result.file -- 3125
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3126
	if result.success then -- 3127
		return Log("Info", "Built " .. tostring(title)) -- 3128
	else -- 3130
		local message = result.message -- 3130
		return Log("Error", _anon_func_12(message, title)) -- 3131
	end -- 3127
end -- 3124
local buildTypeScriptBatchWithLog -- 3133
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3133
	if #files == 0 then -- 3134
		return { } -- 3134
	end -- 3134
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3135
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3136
end -- 3133
local _anon_func_13 = function(getProjectDirFromFile, isDir, path) -- 3150
	if isDir then -- 3150
		return path -- 3150
	else -- 3150
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3150
	end -- 3150
end -- 3150
local _anon_func_14 = function(path) -- 3153
	local _val_0 = Path:getExt(path) -- 3153
	return "ts" == _val_0 or "tsx" == _val_0 -- 3153
end -- 3153
local _anon_func_15 = function(file) -- 3158
	local _val_0 = Path:getExt(file) -- 3158
	return "ts" == _val_0 or "tsx" == _val_0 -- 3158
end -- 3158
local _anon_func_16 = function(file) -- 3164
	local _val_0 = Path:getExt(file) -- 3164
	return "ts" == _val_0 or "tsx" == _val_0 -- 3164
end -- 3164
HttpServer:postSchedule("/ts/build", function(req) -- 3138
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3139
	local buildSucceeded = false -- 3140
	local _ <close> = setmetatable({ }, { -- 3141
		__close = function() -- 3141
			return finishUpdate(buildSucceeded) -- 3141
		end -- 3141
	}) -- 3141
	do -- 3142
		local _type_0 = type(req) -- 3142
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3142
		if _tab_0 then -- 3142
			local path -- 3142
			do -- 3142
				local _obj_0 = req.body -- 3142
				local _type_1 = type(_obj_0) -- 3142
				if "table" == _type_1 or "userdata" == _type_1 then -- 3142
					path = _obj_0.path -- 3142
				end -- 3142
			end -- 3142
			if path ~= nil then -- 3142
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3143
					return { -- 3144
						success = false, -- 3144
						message = "Web IDE not connected" -- 3144
					} -- 3144
				end -- 3143
				local projectRoot = req.body.projectRoot -- 3145
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3146
				if not Content:exist(path) then -- 3147
					return { -- 3148
						success = false, -- 3148
						message = "path not existed" -- 3148
					} -- 3148
				end -- 3147
				local isDir = Content:isdir(path) -- 3149
				sourceRoot = sourceRoot or _anon_func_13(getProjectDirFromFile, isDir, path) -- 3150
				local messages = { } -- 3151
				if not isDir then -- 3152
					if not (_anon_func_14(path)) then -- 3153
						return { -- 3153
							success = false, -- 3153
							message = "expecting a TypeScript file" -- 3153
						} -- 3153
					end -- 3153
					messages = buildTypeScriptFiles({ -- 3154
						path -- 3154
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3154
				else -- 3155
					local selected = req.body.files -- 3155
					if selected then -- 3155
						if not (type(selected) == "table") then -- 3156
							return { -- 3156
								success = false, -- 3156
								message = "invalid TypeScript targets" -- 3156
							} -- 3156
						end -- 3156
						for _index_0 = 1, #selected do -- 3157
							local file = selected[_index_0] -- 3157
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_15(file)) then -- 3158
								return { -- 3159
									success = false, -- 3159
									message = "TypeScript target must be inside the build directory" -- 3159
								} -- 3159
							end -- 3158
						end -- 3157
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3160
					else -- 3162
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3162
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3163
							"!**/.*/**" -- 3163
						}) -- 3163
						for _index_0 = 1, #_list_0 do -- 3163
							local unit = _list_0[_index_0] -- 3163
							local files -- 3164
							do -- 3164
								local _accum_0 = { } -- 3164
								local _len_0 = 1 -- 3164
								local _list_1 = unit.files -- 3164
								for _index_1 = 1, #_list_1 do -- 3164
									local file = _list_1[_index_1] -- 3164
									if _anon_func_16(file) then -- 3164
										_accum_0[_len_0] = file -- 3164
										_len_0 = _len_0 + 1 -- 3164
									end -- 3164
								end -- 3164
								files = _accum_0 -- 3164
							end -- 3164
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3165
							for _index_1 = 1, #_list_1 do -- 3165
								local result = _list_1[_index_1] -- 3165
								messages[#messages + 1] = result -- 3166
							end -- 3165
						end -- 3163
					end -- 3155
				end -- 3152
				local success = true -- 3167
				for _index_0 = 1, #messages do -- 3168
					local item = messages[_index_0] -- 3168
					if not item.success then -- 3169
						success = false -- 3170
					end -- 3169
				end -- 3168
				local message = nil -- 3171
				if not success then -- 3172
					message = "TypeScript compilation failed" -- 3172
				end -- 3172
				buildSucceeded = success -- 3173
				return { -- 3174
					success = success, -- 3174
					messages = messages, -- 3174
					message = message -- 3174
				} -- 3174
			end -- 3142
		end -- 3142
	end -- 3142
	return { -- 3138
		success = false -- 3138
	} -- 3138
end) -- 3138
HttpServer:post("/download", function(req) -- 3176
	do -- 3177
		local _type_0 = type(req) -- 3177
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3177
		if _tab_0 then -- 3177
			local url -- 3177
			do -- 3177
				local _obj_0 = req.body -- 3177
				local _type_1 = type(_obj_0) -- 3177
				if "table" == _type_1 or "userdata" == _type_1 then -- 3177
					url = _obj_0.url -- 3177
				end -- 3177
			end -- 3177
			local target -- 3177
			do -- 3177
				local _obj_0 = req.body -- 3177
				local _type_1 = type(_obj_0) -- 3177
				if "table" == _type_1 or "userdata" == _type_1 then -- 3177
					target = _obj_0.target -- 3177
				end -- 3177
			end -- 3177
			if url ~= nil and target ~= nil then -- 3177
				local Entry = require("Script.Dev.Entry") -- 3178
				Entry.downloadFile(url, target) -- 3179
				return { -- 3180
					success = true -- 3180
				} -- 3180
			end -- 3177
		end -- 3177
	end -- 3177
	return { -- 3176
		success = false -- 3176
	} -- 3176
end) -- 3176
local isDesktopPlatform -- 3182
isDesktopPlatform = function() -- 3182
	local _val_0 = App.platform -- 3183
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3183
end -- 3182
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3185
local nativeIDEListener = Node() -- 3186
nativeIDEListener:addTo(Director.systemUI) -- 3187
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3188
	nativeIDEState, nativeIDEMessage = state, message -- 3189
end) -- 3188
local _anon_func_17 = function() -- 3192
	local _val_0 = App.platform -- 3192
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3192
end -- 3192
HttpServer:post("/ide", function(req) -- 3191
	if not (_anon_func_17()) then -- 3192
		return { -- 3192
			success = false, -- 3192
			message = "Native IDE is unavailable" -- 3192
		} -- 3192
	end -- 3192
	if not App.webIDEEnabled then -- 3193
		return { -- 3193
			success = false, -- 3193
			message = "Embedded Web IDE is disabled" -- 3193
		} -- 3193
	end -- 3193
	do -- 3194
		local _type_0 = type(req) -- 3194
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3194
		if _tab_0 then -- 3194
			local action -- 3194
			do -- 3194
				local _obj_0 = req.body -- 3194
				local _type_1 = type(_obj_0) -- 3194
				if "table" == _type_1 or "userdata" == _type_1 then -- 3194
					action = _obj_0.action -- 3194
				end -- 3194
			end -- 3194
			if action ~= nil then -- 3194
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3195
					emit("AppWebView", "/ide/" .. action, true) -- 3196
					return { -- 3197
						success = true -- 3197
					} -- 3197
				end -- 3195
			end -- 3194
		end -- 3194
	end -- 3194
	return { -- 3191
		success = false, -- 3191
		message = "invalid IDE action" -- 3191
	} -- 3191
end) -- 3191
local _anon_func_18 = function() -- 3213
	local _val_0 = App.platform -- 3213
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3213
end -- 3213
local getServerStatus -- 3199
getServerStatus = function() -- 3199
	local Entry = require("Script.Dev.Entry") -- 3200
	local running = Entry.getCurrentEntryStatus() -- 3201
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3202
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3203
	return { -- 3205
		success = true, -- 3205
		platform = App.platform, -- 3206
		locale = App.locale, -- 3207
		version = App.version, -- 3208
		url = "http://localhost:8866", -- 3209
		wsConnectionCount = wsConnectionCount, -- 3210
		webIDEConnected = wsConnectionCount > 0, -- 3211
		nativeIDE = { -- 3213
			supported = _anon_func_18(), -- 3213
			enabled = App.webIDEEnabled, -- 3214
			state = nativeIDEState, -- 3215
			message = nativeIDEMessage -- 3216
		}, -- 3212
		typescriptCompiler = { -- 3218
			webIDEReady = webIDECompilerReady, -- 3218
			webIDEGeneration = webIDEConnectionGeneration, -- 3219
			embeddedSupported = supportsCompilerWebView(), -- 3220
			embeddedRequested = compilerRequested, -- 3221
			embeddedReady = compilerReady, -- 3222
			users = compilerUsers, -- 3223
			queuedJobs = #compilerJobs, -- 3224
			failure = compilerFailure -- 3225
		}, -- 3217
		assetPath = Content.assetPath, -- 3226
		writablePath = Content.writablePath, -- 3227
		appPath = Content.appPath, -- 3228
		waTemplateReady = waTemplateReady, -- 3229
		running = running -- 3230
	} -- 3204
end -- 3199
HttpServer:post("/status", function() -- 3233
	return getServerStatus() -- 3234
end) -- 3233
HttpServer:postSchedule("/doctor/fix", function(req) -- 3236
	do -- 3237
		local _type_0 = type(req) -- 3237
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3237
		if _tab_0 then -- 3237
			local openWebIDE -- 3237
			do -- 3237
				local _obj_0 = req.body -- 3237
				local _type_1 = type(_obj_0) -- 3237
				if "table" == _type_1 or "userdata" == _type_1 then -- 3237
					openWebIDE = _obj_0.openWebIDE -- 3237
				end -- 3237
			end -- 3237
			if openWebIDE ~= nil then -- 3237
				if not openWebIDE then -- 3238
					return { -- 3239
						success = false, -- 3239
						message = "nothing to fix" -- 3239
					} -- 3239
				end -- 3238
				local status = getServerStatus() -- 3240
				if status.webIDEConnected then -- 3241
					return { -- 3242
						success = true, -- 3242
						fixed = false, -- 3242
						message = "Web IDE already connected.", -- 3242
						status = status -- 3242
					} -- 3242
				end -- 3241
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3243
				if waitSeconds > 0 then -- 3244
					local deadline = os.time() + waitSeconds -- 3245
					repeat -- 3246
						sleep(0.2) -- 3247
						status = getServerStatus() -- 3248
						if status.webIDEConnected then -- 3249
							return { -- 3250
								success = true, -- 3250
								fixed = false, -- 3250
								reconnected = true, -- 3250
								message = "Web IDE reconnected.", -- 3250
								status = status -- 3250
							} -- 3250
						end -- 3249
					until os.time() >= deadline -- 3246
				end -- 3244
				if not isDesktopPlatform() then -- 3252
					return { -- 3253
						success = false, -- 3253
						message = "opening Web IDE is only supported on desktop platforms", -- 3253
						status = status -- 3253
					} -- 3253
				end -- 3252
				local url = "http://localhost:8866" -- 3254
				App:openURL(url) -- 3255
				status.openedURL = url -- 3256
				return { -- 3257
					success = true, -- 3257
					fixed = true, -- 3257
					message = "Opened Web IDE in the local browser.", -- 3257
					url = url, -- 3257
					status = status -- 3257
				} -- 3257
			end -- 3237
		end -- 3237
	end -- 3237
	return { -- 3236
		success = false, -- 3236
		message = "invalid call" -- 3236
	} -- 3236
end) -- 3236
local status = { } -- 3259
_module_0 = status -- 3260
status.transpileTSFile = transpileTSFile -- 3262
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3263
HttpServer:post("/build/plan", function(req) -- 3265
	do -- 3266
		local _type_0 = type(req) -- 3266
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3266
		if _tab_0 then -- 3266
			local path -- 3266
			do -- 3266
				local _obj_0 = req.body -- 3266
				local _type_1 = type(_obj_0) -- 3266
				if "table" == _type_1 or "userdata" == _type_1 then -- 3266
					path = _obj_0.path -- 3266
				end -- 3266
			end -- 3266
			if path ~= nil then -- 3266
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3267
					return invalidArguments -- 3267
				end -- 3267
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3268
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3269
				do -- 3270
					local _exp_0 = req.body.mode -- 3270
					if "editor" == _exp_0 then -- 3271
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3272
							return invalidArguments -- 3272
						end -- 3272
						return { -- 3273
							success = true, -- 3273
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3273
						} -- 3273
					elseif "cli" == _exp_0 then -- 3274
						return { -- 3275
							success = true, -- 3275
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3275
								"!**/API/**", -- 3275
								"!**/build/**", -- 3275
								"!**/dist/**", -- 3275
								"!**/target/**", -- 3275
								"!**/vendor/**" -- 3275
							}) -- 3275
						} -- 3275
					end -- 3270
				end -- 3270
				return { -- 3276
					success = true, -- 3276
					units = BuildPlan.planDirectoryBuild(path, project) -- 3276
				} -- 3276
			end -- 3266
		end -- 3266
	end -- 3266
	return invalidArguments -- 3265
end) -- 3265
HttpServer:postSchedule("/godot/project", function(req) -- 3279
	do -- 3280
		local _type_0 = type(req) -- 3280
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3280
		if _tab_0 then -- 3280
			local path -- 3280
			do -- 3280
				local _obj_0 = req.body -- 3280
				local _type_1 = type(_obj_0) -- 3280
				if "table" == _type_1 or "userdata" == _type_1 then -- 3280
					path = _obj_0.path -- 3280
				end -- 3280
			end -- 3280
			if path ~= nil then -- 3280
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3281
					return invalidArguments -- 3281
				end -- 3281
				local releaseAgent = AgentHost.acquire() -- 3282
				local _ <close> = setmetatable({ }, { -- 3283
					__close = function() -- 3283
						return releaseAgent() -- 3283
					end -- 3283
				}) -- 3283
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3284
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3285
				if not project then -- 3286
					return { -- 3286
						success = true, -- 3286
						found = false -- 3286
					} -- 3286
				end -- 3286
				if not (req.body.build == true) then -- 3287
					return { -- 3287
						success = true, -- 3287
						found = true, -- 3287
						projectRoot = project -- 3287
					} -- 3287
				end -- 3287
				local result -- 3288
				local promise = GodotBuild.buildGodotProject(project) -- 3289
				local onFulfilled -- 3290
				onFulfilled = function(_, value) -- 3290
					result = value -- 3291
				end -- 3290
				local onRejected -- 3292
				onRejected = function(_, err) -- 3292
					result = { -- 3293
						success = false, -- 3293
						message = tostring(err) -- 3293
					} -- 3293
				end -- 3292
				promise["then"](promise, onFulfilled, onRejected) -- 3294
				wait(function() -- 3295
					return result ~= nil -- 3295
				end) -- 3295
				result.found = true -- 3296
				result.projectRoot = project -- 3297
				return result -- 3298
			end -- 3280
		end -- 3280
	end -- 3280
	return invalidArguments -- 3279
end) -- 3279
status.buildAsync = function(path, projectRoot) -- 3300
	if projectRoot == nil then -- 3300
		projectRoot = nil -- 3300
	end -- 3300
	if not Content:exist(path) then -- 3301
		return { -- 3302
			success = false, -- 3302
			file = path, -- 3302
			message = "file not existed" -- 3302
		} -- 3302
	end -- 3301
	do -- 3303
		local _exp_0 = Path:getExt(path) -- 3303
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3303
			if '' == Path:getExt(Path:getName(path)) then -- 3304
				local content = Content:loadAsync(path) -- 3305
				if content then -- 3305
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3306
					if resultCodes then -- 3307
						return { -- 3308
							success = true, -- 3308
							file = path -- 3308
						} -- 3308
					else -- 3310
						return { -- 3310
							success = false, -- 3310
							file = path, -- 3310
							message = err -- 3310
						} -- 3310
					end -- 3307
				end -- 3305
			end -- 3304
		elseif "lua" == _exp_0 then -- 3311
			local content = Content:loadAsync(path) -- 3312
			if content then -- 3312
				do -- 3313
					local isTIC80 = CheckTIC80Code(content) -- 3313
					if isTIC80 then -- 3313
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3314
					end -- 3313
				end -- 3313
				local success, info -- 3315
				do -- 3315
					local _obj_0 = luaCheck(path, content) -- 3315
					success, info = _obj_0.success, _obj_0.info -- 3315
				end -- 3315
				if success then -- 3316
					return { -- 3317
						success = true, -- 3317
						file = path -- 3317
					} -- 3317
				elseif info and #info > 0 then -- 3318
					local messages = { } -- 3319
					for _index_0 = 1, #info do -- 3320
						local _des_0 = info[_index_0] -- 3320
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3320
						local lineText = "" -- 3321
						if line then -- 3322
							local currentLine = 1 -- 3323
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3324
								if currentLine == line then -- 3325
									lineText = text -- 3326
									break -- 3327
								end -- 3325
								currentLine = currentLine + 1 -- 3328
							end -- 3324
						end -- 3322
						if line then -- 3329
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3330
						else -- 3332
							messages[#messages + 1] = message -- 3332
						end -- 3329
					end -- 3320
					return { -- 3333
						success = false, -- 3333
						file = path, -- 3333
						message = table.concat(messages, "\n") -- 3333
					} -- 3333
				else -- 3335
					return { -- 3335
						success = false, -- 3335
						file = path, -- 3335
						message = "lua check failed" -- 3335
					} -- 3335
				end -- 3316
			end -- 3312
		elseif "yarn" == _exp_0 then -- 3336
			local content = Content:loadAsync(path) -- 3337
			if content then -- 3337
				local res, _, err = yarncompile(content, true) -- 3338
				if res then -- 3338
					return { -- 3339
						success = true, -- 3339
						file = path -- 3339
					} -- 3339
				else -- 3341
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3341
					local lineText = "" -- 3342
					if line then -- 3343
						local currentLine = 1 -- 3344
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3345
							if currentLine == line then -- 3346
								lineText = text -- 3347
								break -- 3348
							end -- 3346
							currentLine = currentLine + 1 -- 3349
						end -- 3345
					end -- 3343
					if node ~= "" then -- 3350
						node = "node: " .. tostring(node) .. ", " -- 3351
					else -- 3352
						node = "" -- 3352
					end -- 3350
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3353
					return { -- 3354
						success = false, -- 3354
						file = path, -- 3354
						message = message -- 3354
					} -- 3354
				end -- 3338
			end -- 3337
		end -- 3303
	end -- 3303
	return { -- 3355
		success = false, -- 3355
		file = path, -- 3355
		message = "invalid file to build" -- 3355
	} -- 3355
end -- 3300
HttpServer:postSchedule("/git/commit-files", function(req) -- 3357
	do -- 3358
		local _type_0 = type(req) -- 3358
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3358
		if _tab_0 then -- 3358
			local body = req.body -- 3358
			if body ~= nil then -- 3358
				local repoPath, commit = body.repoPath, body.commit -- 3359
				if gitInvalidRepoPath(repoPath) then -- 3360
					return { -- 3360
						success = false, -- 3360
						message = "invalid repoPath" -- 3360
					} -- 3360
				end -- 3360
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3361
					return { -- 3361
						success = false, -- 3361
						message = "invalid commit" -- 3361
					} -- 3361
				end -- 3361
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3362
				if not res.success then -- 3363
					return res -- 3363
				end -- 3363
				return { -- 3364
					success = true, -- 3364
					status = res.status, -- 3364
					data = res.status and res.status.data -- 3364
				} -- 3364
			end -- 3358
		end -- 3358
	end -- 3358
	return invalidArguments -- 3357
end) -- 3357
Director.systemScheduler:schedule(once(function() -- 3368
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3369
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3370
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3371
		local storedAsset -- 3374
		storedAsset = function(file) -- 3374
			if Content:exist(file) then -- 3375
				return Content:load(file) -- 3376
			elseif Content:exist(file .. ".gz") then -- 3377
				return Content:load(file .. ".gz") -- 3378
			else -- 3379
				return "" -- 3379
			end -- 3375
		end -- 3374
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3380
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3381
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3382
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3383
		local readyContent = table.concat({ -- 3385
			App.version, -- 3385
			storedAsset(doraWeb), -- 3386
			storedAsset(heavyAssets), -- 3387
			storedAsset(runtimeIndex), -- 3388
			storedAsset(compilerIndex), -- 3389
			storedAsset(manifest) -- 3390
		}, "\n") -- 3384
		local needReload -- 3392
		if Content:exist(doraReady) then -- 3392
			needReload = readyContent ~= Content:load(doraReady) -- 3393
		else -- 3394
			needReload = true -- 3394
		end -- 3392
		if needReload then -- 3395
			Content:remove(Path(Content.appPath, ".www")) -- 3396
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3397
			Content:save(doraReady, readyContent) -- 3401
			print("Dora Dora is ready!") -- 3402
		end -- 3395
	end -- 3371
	if App.platform == "Emscripten" then -- 3403
		status.url = nil -- 3404
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3405
	end -- 3403
	HttpServer:clearStaticCacheControls() -- 3406
	HttpServer:setStaticCacheControl("no-cache") -- 3407
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3408
	if HttpServer:start(8866) then -- 3412
		local localIP = HttpServer.localIP -- 3413
		if localIP == "" then -- 3414
			localIP = "localhost" -- 3414
		end -- 3414
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3415
		return HttpServer:startWS(8868) -- 3416
	else -- 3418
		status.url = nil -- 3418
		return print("8866 Port not available!") -- 3419
	end -- 3412
end)) -- 3368
nativeExportFormats = function(root, cli) -- 3421
	if App.platform == "Web" then -- 3422
		return nil -- 3422
	end -- 3422
	root = Path(root, "") -- 3423
	local relative = relativeToRoot(root, Content.writablePath) -- 3424
	if relative == "" then -- 3425
		return nil -- 3426
	end -- 3425
	if relative then -- 3427
		for part in relative:gmatch("[^/\\]+") do -- 3429
			if part:sub(1, 1) == "." then -- 3430
				return nil -- 3430
			end -- 3430
		end -- 3429
	elseif not cli then -- 3431
		return nil -- 3432
	end -- 3427
	return { -- 3433
		"windows", -- 3433
		"android" -- 3433
	} -- 3433
end -- 3421
nativeExportInfo = function(projectRoot) -- 3435
	local formats = nativeExportFormats(projectRoot) -- 3436
	local legacy -- 3437
	if formats then -- 3437
		local _exp_0 = App.platform -- 3438
		if "Windows" == _exp_0 then -- 3439
			legacy = "windows" -- 3439
		elseif "Android" == _exp_0 then -- 3440
			legacy = "android" -- 3440
		end -- 3438
	end -- 3437
	return { -- 3441
		success = true, -- 3441
		found = true, -- 3441
		projectRoot = projectRoot, -- 3441
		title = Path:getFilename(projectRoot), -- 3441
		nativeExports = formats, -- 3441
		nativeExport = legacy, -- 3441
		androidExportOnDevice = App.platform == "Android" -- 3441
	} -- 3441
end -- 3435
local nativeExporting = false -- 3444
local exportTemplateJobs = { } -- 3445
local _anon_func_19 = function(format, formats) -- 3452
	for _index_0 = 1, #formats do -- 3452
		if formats[_index_0] == format then -- 3452
			return true -- 3452
		end -- 3452
	end -- 3452
	return false -- 3452
end -- 3452
local _anon_func_20 = function() -- 3454
	local _val_0 = App.platform -- 3454
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3454
end -- 3454
local _anon_func_21 = function(file) -- 3464
	local _val_0 = Path:getExt(file) -- 3464
	return "lua" == _val_0 or "yue" == _val_0 or "tl" == _val_0 or "xml" == _val_0 or "wasm" == _val_0 -- 3464
end -- 3464
local exportGame -- 3447
exportGame = function(req, signing, job) -- 3447
	do -- 3448
		local _type_0 = type(req) -- 3448
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3448
		if _tab_0 then -- 3448
			local path -- 3448
			do -- 3448
				local _obj_0 = req.body -- 3448
				local _type_1 = type(_obj_0) -- 3448
				if "table" == _type_1 or "userdata" == _type_1 then -- 3448
					path = _obj_0.path -- 3448
				end -- 3448
			end -- 3448
			local format -- 3448
			do -- 3448
				local _obj_0 = req.body -- 3448
				local _type_1 = type(_obj_0) -- 3448
				if "table" == _type_1 or "userdata" == _type_1 then -- 3448
					format = _obj_0.format -- 3448
				end -- 3448
			end -- 3448
			if path ~= nil and format ~= nil then -- 3448
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3449
					return invalidArguments -- 3449
				end -- 3449
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3450
				local web -- 3451
				web = ("html" == format or "http" == format) -- 3451
				if not (formats and (web or (#formats > 0 and _anon_func_19(format, formats))) and isProjectRootDir(path)) then -- 3452
					return invalidArguments -- 3452
				end -- 3452
				if signing then -- 3453
					if not (format == "android" and _anon_func_20()) then -- 3454
						return invalidArguments -- 3454
					end -- 3454
					local android = req.body.android -- 3455
					if not (type(android) == "table" and type(android.game) == "table") then -- 3456
						return invalidArguments -- 3456
					end -- 3456
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3457
						return invalidArguments -- 3457
					end -- 3457
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3458
						return invalidArguments -- 3458
					end -- 3458
				elseif format == "android" and App.platform ~= "Android" then -- 3459
					return { -- 3460
						success = false, -- 3460
						message = "Use the local APK signing endpoint" -- 3460
					} -- 3460
				end -- 3453
				local zh = App.locale:match("^zh") -- 3461
				local entry -- 3462
				local _list_0 = Content:getFiles(path) -- 3463
				for _index_0 = 1, #_list_0 do -- 3463
					local file = _list_0[_index_0] -- 3463
					if Path:getName(file):lower() == "init" and _anon_func_21(file) then -- 3464
						entry = Path(path, Path:replaceExt(file, "")) -- 3465
						break -- 3466
					end -- 3464
				end -- 3463
				if not entry then -- 3467
					return { -- 3468
						success = false, -- 3468
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3468
					} -- 3468
				end -- 3467
				local template -- 3469
				if job then -- 3470
					template = { -- 3472
						chooseSource = function(target, message) -- 3472
							job.target = target -- 3473
							job.attempt = (job.attempt or 0) + 1 -- 3474
							job.message = message -- 3475
							job.source = nil -- 3476
							job.progress = 0 -- 3477
							local expires = App.runningTime + 180 -- 3478
							wait(function() -- 3479
								return job.source or job.canceled or App.runningTime >= expires -- 3479
							end) -- 3479
							if not (job.source or job.canceled) then -- 3480
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3481
							end -- 3480
							return job.source -- 3482
						end, -- 3472
						onProgress = function(status) -- 3483
							job.progress = status.progress -- 3484
							if status.progress >= 1 then -- 3485
								job.target = nil -- 3485
							end -- 3485
						end -- 3483
					} -- 3471
				end -- 3470
				local title = Path:getFilename(path) -- 3487
				local exporter = require("Script.Dev.NativeGameExport") -- 3488
				if format == "android" and not signing then -- 3489
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3490
					if ok then -- 3491
						return { -- 3491
							success = true -- 3491
						} -- 3491
					end -- 3491
					return { -- 3492
						success = false, -- 3492
						canceled = job and job.canceled, -- 3492
						message = tostring(result) -- 3492
					} -- 3492
				end -- 3489
				local newId = require("dora.new_game_id") -- 3493
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3494
				if not Content:mkdir(destination) then -- 3495
					return { -- 3496
						success = false, -- 3496
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3496
					} -- 3496
				end -- 3495
				local ok, result = pcall(function() -- 3497
					if format == "windows" then -- 3498
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3499
						return { -- 3500
							success = true, -- 3500
							archive = archive -- 3500
						} -- 3500
					end -- 3498
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3501
					return { -- 3502
						success = true, -- 3502
						archive = archive, -- 3502
						signingKey = signingKey -- 3502
					} -- 3502
				end) -- 3497
				if ok then -- 3503
					return result -- 3503
				end -- 3503
				Content:remove(destination) -- 3504
				return { -- 3505
					success = false, -- 3505
					canceled = job and job.canceled, -- 3505
					message = tostring(result) -- 3505
				} -- 3505
			end -- 3448
		end -- 3448
	end -- 3448
	return invalidArguments -- 3506
end -- 3447
local releaseExportJob -- 3508
releaseExportJob = function(job, removeArchive) -- 3508
	exportTemplateJobs[job.id] = nil -- 3509
	if removeArchive and job.result.archive then -- 3510
		Content:remove(Path:getPath(job.result.archive)) -- 3511
	end -- 3510
	job.result = nil -- 3512
end -- 3508
local handleNativeExport -- 3514
handleNativeExport = function(req, signing) -- 3514
	if signing == nil then -- 3514
		signing = false -- 3514
	end -- 3514
	local body = req.body -- 3515
	if not (type(body) == "table") then -- 3516
		return invalidArguments -- 3516
	end -- 3516
	local id = body.templateJob -- 3517
	if id ~= nil then -- 3518
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3519
			return invalidArguments -- 3519
		end -- 3519
	end -- 3518
	do -- 3520
		local action = body.templateAction -- 3520
		if action then -- 3520
			local job = exportTemplateJobs[id] -- 3521
			if not (job and job.signing == signing) then -- 3522
				return invalidArguments -- 3522
			end -- 3522
			if action == "status" then -- 3523
				local result = job.result -- 3524
				if result then -- 3524
					if body.retainResult == true then -- 3525
						if not job.read then -- 3527
							job.read = true -- 3528
							job.expires = App.runningTime + 21 * 60 -- 3529
						end -- 3527
					else -- 3531
						releaseExportJob(job, false) -- 3532
					end -- 3525
					return { -- 3533
						success = true, -- 3533
						result = result, -- 3533
						retained = body.retainResult == true -- 3533
					} -- 3533
				end -- 3524
			elseif action == "finish" then -- 3534
				if not (job.result and job.read) then -- 3535
					return invalidArguments -- 3535
				end -- 3535
				releaseExportJob(job, true) -- 3536
				return { -- 3537
					success = true -- 3537
				} -- 3537
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3538
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3539
					return invalidArguments -- 3539
				end -- 3539
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3540
					return invalidArguments -- 3540
				end -- 3540
				if action == "cancel" then -- 3541
					job.canceled = true -- 3542
				else -- 3544
					job.source = action -- 3544
					job.message = nil -- 3545
				end -- 3541
			else -- 3547
				return invalidArguments -- 3547
			end -- 3523
			return { -- 3548
				success = true, -- 3548
				target = job.target, -- 3548
				source = job.source, -- 3548
				progress = job.progress, -- 3548
				canceled = job.canceled, -- 3548
				attempt = job.attempt, -- 3548
				message = job.message -- 3548
			} -- 3548
		end -- 3520
	end -- 3520
	do -- 3549
		local existing = exportTemplateJobs[id] -- 3549
		if existing then -- 3549
			if not (existing.signing == signing) then -- 3550
				return invalidArguments -- 3550
			end -- 3550
			return { -- 3551
				success = true, -- 3551
				pending = true -- 3551
			} -- 3551
		end -- 3549
	end -- 3549
	if nativeExporting then -- 3552
		local zh = App.locale:match("^zh") -- 3553
		return { -- 3554
			success = false, -- 3554
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3554
		} -- 3554
	end -- 3552
	nativeExporting = true -- 3555
	if not id then -- 3556
		local _ <close> = setmetatable({ }, { -- 3557
			__close = function() -- 3557
				nativeExporting = false -- 3557
			end -- 3557
		}) -- 3557
		return exportGame(req, signing) -- 3558
	end -- 3556
	local job = { -- 3559
		id = id, -- 3559
		signing = signing -- 3559
	} -- 3559
	exportTemplateJobs[id] = job -- 3560
	Director.systemScheduler:schedule(once(function() -- 3563
		local ok, result = pcall(exportGame, req, signing, job) -- 3564
		req = nil -- 3565
		job.result = ok and result or { -- 3566
			success = false, -- 3566
			message = tostring(result) -- 3566
		} -- 3566
		result = nil -- 3567
		nativeExporting = false -- 3568
		job.expires = App.runningTime + 120 -- 3569
		while exportTemplateJobs[id] == job do -- 3570
			local remaining = job.expires - App.runningTime -- 3571
			if remaining <= 0 then -- 3572
				releaseExportJob(job, true) -- 3573
				break -- 3574
			end -- 3572
			sleep(remaining) -- 3575
		end -- 3570
	end)) -- 3563
	return { -- 3576
		success = true, -- 3576
		pending = true -- 3576
	} -- 3576
end -- 3514
HttpServer:postSchedule("/native-game/export", function(req) -- 3578
	return handleNativeExport(req) -- 3578
end) -- 3578
HttpServer:postSchedule("/native-game/sign", function(req) -- 3579
	return handleNativeExport(req, true) -- 3579
end) -- 3579
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3581
return _module_0 -- 1
