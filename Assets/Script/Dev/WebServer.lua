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
HttpServer:post("/agent/session/fork", function(req) -- 776
	do -- 777
		local _type_0 = type(req) -- 777
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 777
		if _tab_0 then -- 777
			local sessionId -- 777
			do -- 777
				local _obj_0 = req.body -- 777
				local _type_1 = type(_obj_0) -- 777
				if "table" == _type_1 or "userdata" == _type_1 then -- 777
					sessionId = _obj_0.sessionId -- 777
				end -- 777
			end -- 777
			local messageId -- 777
			do -- 777
				local _obj_0 = req.body -- 777
				local _type_1 = type(_obj_0) -- 777
				if "table" == _type_1 or "userdata" == _type_1 then -- 777
					messageId = _obj_0.messageId -- 777
				end -- 777
			end -- 777
			if sessionId ~= nil and messageId ~= nil then -- 777
				return AgentSession.forkSession(sessionId, messageId) -- 778
			end -- 777
		end -- 777
	end -- 777
	return invalidArguments -- 776
end) -- 776
HttpServer:post("/agent/session/list", function(req) -- 780
	do -- 781
		local _type_0 = type(req) -- 781
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 781
		if _tab_0 then -- 781
			local projectRoot -- 781
			do -- 781
				local _obj_0 = req.body -- 781
				local _type_1 = type(_obj_0) -- 781
				if "table" == _type_1 or "userdata" == _type_1 then -- 781
					projectRoot = _obj_0.projectRoot -- 781
				end -- 781
			end -- 781
			if projectRoot ~= nil then -- 781
				return AgentSession.listSessions(projectRoot) -- 782
			end -- 781
		end -- 781
	end -- 781
	return invalidArguments -- 780
end) -- 780
HttpServer:postSchedule("/agent/session/delete", function(req) -- 784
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
				local operation = AgentSession.beginSessionDeletion(sessionId) -- 786
				if not operation.success then -- 787
					return operation -- 787
				end -- 787
				local _ <close> = setmetatable({ }, { -- 788
					__close = function() -- 788
						return operation.close() -- 788
					end -- 788
				}) -- 788
				local deadline = App.runningTime + 10 -- 789
				while true do -- 790
					local result = operation.poll() -- 791
					if not result.success then -- 792
						return result -- 792
					end -- 792
					if result.quiescent then -- 793
						return operation.finish() -- 793
					end -- 793
					if App.runningTime >= deadline then -- 794
						return { -- 795
							success = false, -- 795
							message = "session task tree did not stop before the deletion deadline; conversation retained" -- 795
						} -- 795
					end -- 794
					sleep(0.02) -- 796
				end -- 790
			end -- 785
		end -- 785
	end -- 785
	return invalidArguments -- 784
end) -- 784
HttpServer:post("/agent/session/create-sub", function(req) -- 798
	do -- 799
		local _type_0 = type(req) -- 799
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 799
		if _tab_0 then -- 799
			local parentSessionId -- 799
			do -- 799
				local _obj_0 = req.body -- 799
				local _type_1 = type(_obj_0) -- 799
				if "table" == _type_1 or "userdata" == _type_1 then -- 799
					parentSessionId = _obj_0.parentSessionId -- 799
				end -- 799
			end -- 799
			local title -- 799
			do -- 799
				local _obj_0 = req.body -- 799
				local _type_1 = type(_obj_0) -- 799
				if "table" == _type_1 or "userdata" == _type_1 then -- 799
					title = _obj_0.title -- 799
				end -- 799
			end -- 799
			if parentSessionId ~= nil and title ~= nil then -- 799
				return AgentSession.createSubSession(parentSessionId, title) -- 800
			end -- 799
		end -- 799
	end -- 799
	return invalidArguments -- 798
end) -- 798
HttpServer:post("/agent/session/get", function(req) -- 802
	do -- 803
		local _type_0 = type(req) -- 803
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 803
		if _tab_0 then -- 803
			local sessionId -- 803
			do -- 803
				local _obj_0 = req.body -- 803
				local _type_1 = type(_obj_0) -- 803
				if "table" == _type_1 or "userdata" == _type_1 then -- 803
					sessionId = _obj_0.sessionId -- 803
				end -- 803
			end -- 803
			if sessionId ~= nil then -- 803
				return AgentSession.getSession(sessionId) -- 804
			end -- 803
		end -- 803
	end -- 803
	return invalidArguments -- 802
end) -- 802
HttpServer:post("/agent/vision/asset", function(req) -- 806
	do -- 807
		local _type_0 = type(req) -- 807
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 807
		if _tab_0 then -- 807
			local sessionId -- 807
			do -- 807
				local _obj_0 = req.body -- 807
				local _type_1 = type(_obj_0) -- 807
				if "table" == _type_1 or "userdata" == _type_1 then -- 807
					sessionId = _obj_0.sessionId -- 807
				end -- 807
			end -- 807
			local path -- 807
			do -- 807
				local _obj_0 = req.body -- 807
				local _type_1 = type(_obj_0) -- 807
				if "table" == _type_1 or "userdata" == _type_1 then -- 807
					path = _obj_0.path -- 807
				end -- 807
			end -- 807
			if sessionId ~= nil and path ~= nil then -- 807
				return AgentVisionAssets.getSessionVisionImageFromPath(sessionId, path) -- 808
			end -- 807
		end -- 807
	end -- 807
	return invalidArguments -- 806
end) -- 806
HttpServer:post("/agent/session/mode", function(req) -- 810
	do -- 811
		local _type_0 = type(req) -- 811
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 811
		if _tab_0 then -- 811
			local sessionId -- 811
			do -- 811
				local _obj_0 = req.body -- 811
				local _type_1 = type(_obj_0) -- 811
				if "table" == _type_1 or "userdata" == _type_1 then -- 811
					sessionId = _obj_0.sessionId -- 811
				end -- 811
			end -- 811
			local workMode -- 811
			do -- 811
				local _obj_0 = req.body -- 811
				local _type_1 = type(_obj_0) -- 811
				if "table" == _type_1 or "userdata" == _type_1 then -- 811
					workMode = _obj_0.workMode -- 811
				end -- 811
			end -- 811
			if sessionId ~= nil and workMode ~= nil then -- 811
				return AgentSession.setWorkMode(sessionId, workMode) -- 812
			end -- 811
		end -- 811
	end -- 811
	return invalidArguments -- 810
end) -- 810
HttpServer:post("/agent/session/send", function(req) -- 814
	do -- 815
		local _type_0 = type(req) -- 815
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 815
		if _tab_0 then -- 815
			local sessionId -- 815
			do -- 815
				local _obj_0 = req.body -- 815
				local _type_1 = type(_obj_0) -- 815
				if "table" == _type_1 or "userdata" == _type_1 then -- 815
					sessionId = _obj_0.sessionId -- 815
				end -- 815
			end -- 815
			local prompt -- 815
			do -- 815
				local _obj_0 = req.body -- 815
				local _type_1 = type(_obj_0) -- 815
				if "table" == _type_1 or "userdata" == _type_1 then -- 815
					prompt = _obj_0.prompt -- 815
				end -- 815
			end -- 815
			if sessionId ~= nil and prompt ~= nil then -- 815
				return AgentSession.sendPrompt(sessionId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId, nil, nil, req.body.submission) -- 816
			end -- 815
		end -- 815
	end -- 815
	return invalidArguments -- 814
end) -- 814
HttpServer:post("/agent/session/send-local", function(req) -- 818
	do -- 819
		local _type_0 = type(req) -- 819
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 819
		if _tab_0 then -- 819
			local sessionId -- 819
			do -- 819
				local _obj_0 = req.body -- 819
				local _type_1 = type(_obj_0) -- 819
				if "table" == _type_1 or "userdata" == _type_1 then -- 819
					sessionId = _obj_0.sessionId -- 819
				end -- 819
			end -- 819
			local prompt -- 819
			do -- 819
				local _obj_0 = req.body -- 819
				local _type_1 = type(_obj_0) -- 819
				if "table" == _type_1 or "userdata" == _type_1 then -- 819
					prompt = _obj_0.prompt -- 819
				end -- 819
			end -- 819
			local localAgentConfigId -- 819
			do -- 819
				local _obj_0 = req.body -- 819
				local _type_1 = type(_obj_0) -- 819
				if "table" == _type_1 or "userdata" == _type_1 then -- 819
					localAgentConfigId = _obj_0.localAgentConfigId -- 819
				end -- 819
			end -- 819
			if sessionId ~= nil and prompt ~= nil and localAgentConfigId ~= nil then -- 819
				return AgentSession.sendLocalPrompt(sessionId, prompt, localAgentConfigId, req.body.submission) -- 820
			end -- 819
		end -- 819
	end -- 819
	return invalidArguments -- 818
end) -- 818
HttpServer:post("/agent/session/local/new", function(req) -- 822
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
				return AgentLocalAgent.abandonSession(sessionId) -- 824
			end -- 823
		end -- 823
	end -- 823
	return invalidArguments -- 822
end) -- 822
HttpServer:post("/agent/session/local/info", function(req) -- 826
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
				local info = AgentLocalAgent.getSessionInfo(sessionId) -- 828
				return { -- 829
					success = true, -- 829
					info = info -- 829
				} -- 829
			end -- 827
		end -- 827
	end -- 827
	return invalidArguments -- 826
end) -- 826
HttpServer:post("/agent/session/continue", function(req) -- 831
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
				return AgentSession.continuePrompt(sessionId, req.body.disabledAgentTools, req.body.llmConfigId) -- 833
			end -- 832
		end -- 832
	end -- 832
	return invalidArguments -- 831
end) -- 831
HttpServer:post("/agent/session/finish-handoff", function(req) -- 835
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
				return AgentSession.finishSubSessionHandoff(sessionId, req.body.llmConfigId) -- 837
			end -- 836
		end -- 836
	end -- 836
	return invalidArguments -- 835
end) -- 835
HttpServer:post("/agent/session/resend", function(req) -- 839
	do -- 840
		local _type_0 = type(req) -- 840
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 840
		if _tab_0 then -- 840
			local sessionId -- 840
			do -- 840
				local _obj_0 = req.body -- 840
				local _type_1 = type(_obj_0) -- 840
				if "table" == _type_1 or "userdata" == _type_1 then -- 840
					sessionId = _obj_0.sessionId -- 840
				end -- 840
			end -- 840
			local messageId -- 840
			do -- 840
				local _obj_0 = req.body -- 840
				local _type_1 = type(_obj_0) -- 840
				if "table" == _type_1 or "userdata" == _type_1 then -- 840
					messageId = _obj_0.messageId -- 840
				end -- 840
			end -- 840
			local prompt -- 840
			do -- 840
				local _obj_0 = req.body -- 840
				local _type_1 = type(_obj_0) -- 840
				if "table" == _type_1 or "userdata" == _type_1 then -- 840
					prompt = _obj_0.prompt -- 840
				end -- 840
			end -- 840
			if sessionId ~= nil and messageId ~= nil and prompt ~= nil then -- 840
				return AgentSession.resendPrompt(sessionId, messageId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId) -- 841
			end -- 840
		end -- 840
	end -- 840
	return invalidArguments -- 839
end) -- 839
HttpServer:post("/agent/session/questionnaire/respond", function(req) -- 843
	do -- 844
		local _type_0 = type(req) -- 844
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 844
		if _tab_0 then -- 844
			local sessionId -- 844
			do -- 844
				local _obj_0 = req.body -- 844
				local _type_1 = type(_obj_0) -- 844
				if "table" == _type_1 or "userdata" == _type_1 then -- 844
					sessionId = _obj_0.sessionId -- 844
				end -- 844
			end -- 844
			local questionnaireId -- 844
			do -- 844
				local _obj_0 = req.body -- 844
				local _type_1 = type(_obj_0) -- 844
				if "table" == _type_1 or "userdata" == _type_1 then -- 844
					questionnaireId = _obj_0.questionnaireId -- 844
				end -- 844
			end -- 844
			local answers -- 844
			do -- 844
				local _obj_0 = req.body -- 844
				local _type_1 = type(_obj_0) -- 844
				if "table" == _type_1 or "userdata" == _type_1 then -- 844
					answers = _obj_0.answers -- 844
				end -- 844
			end -- 844
			if sessionId ~= nil and questionnaireId ~= nil and answers ~= nil then -- 844
				return AgentSession.respondQuestionnaire(sessionId, questionnaireId, answers, req.body.llmConfigId) -- 845
			end -- 844
		end -- 844
	end -- 844
	return invalidArguments -- 843
end) -- 843
HttpServer:post("/agent/session/questionnaire/cancel", function(req) -- 847
	do -- 848
		local _type_0 = type(req) -- 848
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 848
		if _tab_0 then -- 848
			local sessionId -- 848
			do -- 848
				local _obj_0 = req.body -- 848
				local _type_1 = type(_obj_0) -- 848
				if "table" == _type_1 or "userdata" == _type_1 then -- 848
					sessionId = _obj_0.sessionId -- 848
				end -- 848
			end -- 848
			local questionnaireId -- 848
			do -- 848
				local _obj_0 = req.body -- 848
				local _type_1 = type(_obj_0) -- 848
				if "table" == _type_1 or "userdata" == _type_1 then -- 848
					questionnaireId = _obj_0.questionnaireId -- 848
				end -- 848
			end -- 848
			if sessionId ~= nil and questionnaireId ~= nil then -- 848
				return AgentSession.cancelQuestionnaire(sessionId, questionnaireId, req.body.llmConfigId) -- 849
			end -- 848
		end -- 848
	end -- 848
	return invalidArguments -- 847
end) -- 847
HttpServer:post("/agent/task/status", function(req) -- 851
	do -- 852
		local _type_0 = type(req) -- 852
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 852
		if _tab_0 then -- 852
			local sessionId -- 852
			do -- 852
				local _obj_0 = req.body -- 852
				local _type_1 = type(_obj_0) -- 852
				if "table" == _type_1 or "userdata" == _type_1 then -- 852
					sessionId = _obj_0.sessionId -- 852
				end -- 852
			end -- 852
			if sessionId ~= nil then -- 852
				local res = AgentSession.getSession(sessionId) -- 853
				if not res.success then -- 854
					return res -- 854
				end -- 854
				local taskId = res.session.currentTaskId -- 855
				local checkpoints -- 856
				if taskId then -- 856
					checkpoints = AgentTools.listCheckpoints(taskId) -- 856
				else -- 856
					checkpoints = { } -- 856
				end -- 856
				return { -- 858
					success = true, -- 858
					session = res.session, -- 859
					relatedSessions = res.relatedSessions, -- 860
					spawnInfo = res.spawnInfo, -- 861
					messages = res.messages, -- 862
					steps = res.steps, -- 863
					checkpoints = checkpoints, -- 864
					pendingQuestionnaire = res.pendingQuestionnaire, -- 865
					hasActivePlan = res.hasActivePlan -- 866
				} -- 857
			end -- 852
		end -- 852
	end -- 852
	return invalidArguments -- 851
end) -- 851
HttpServer:post("/agent/task/running", function() -- 868
	local res = AgentSession.listRunningSessions() -- 869
	if res.success and #res.sessions == 0 then -- 870
		res.sessions = nil -- 871
	end -- 870
	return res -- 872
end) -- 868
HttpServer:post("/agent/task/stop", function(req) -- 874
	do -- 875
		local _type_0 = type(req) -- 875
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 875
		if _tab_0 then -- 875
			local sessionId -- 875
			do -- 875
				local _obj_0 = req.body -- 875
				local _type_1 = type(_obj_0) -- 875
				if "table" == _type_1 or "userdata" == _type_1 then -- 875
					sessionId = _obj_0.sessionId -- 875
				end -- 875
			end -- 875
			if sessionId ~= nil then -- 875
				return AgentSession.stopSessionTask(sessionId) -- 876
			end -- 875
		end -- 875
	end -- 875
	return invalidArguments -- 874
end) -- 874
HttpServer:post("/agent/checkpoint/list", function(req) -- 878
	do -- 879
		local _type_0 = type(req) -- 879
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 879
		if _tab_0 then -- 879
			local taskId -- 879
			do -- 879
				local _obj_0 = req.body -- 879
				local _type_1 = type(_obj_0) -- 879
				if "table" == _type_1 or "userdata" == _type_1 then -- 879
					taskId = _obj_0.taskId -- 879
				end -- 879
			end -- 879
			local sessionId -- 879
			do -- 879
				local _obj_0 = req.body -- 879
				local _type_1 = type(_obj_0) -- 879
				if "table" == _type_1 or "userdata" == _type_1 then -- 879
					sessionId = _obj_0.sessionId -- 879
				end -- 879
			end -- 879
			if sessionId ~= nil then -- 879
				if not taskId and sessionId then -- 880
					taskId = AgentSession.getCurrentTaskId(sessionId) -- 881
				end -- 880
				if not taskId then -- 882
					return { -- 882
						success = false, -- 882
						message = "task not found" -- 882
					} -- 882
				end -- 882
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 883
				if not access.success then -- 884
					return access -- 884
				end -- 884
				return { -- 886
					success = true, -- 886
					taskId = taskId, -- 887
					checkpoints = AgentTools.listCheckpoints(taskId) -- 888
				} -- 885
			end -- 879
		end -- 879
	end -- 879
	return invalidArguments -- 878
end) -- 878
HttpServer:post("/agent/checkpoint/diff", function(req) -- 890
	do -- 891
		local _type_0 = type(req) -- 891
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 891
		if _tab_0 then -- 891
			local sessionId -- 891
			do -- 891
				local _obj_0 = req.body -- 891
				local _type_1 = type(_obj_0) -- 891
				if "table" == _type_1 or "userdata" == _type_1 then -- 891
					sessionId = _obj_0.sessionId -- 891
				end -- 891
			end -- 891
			local checkpointId -- 891
			do -- 891
				local _obj_0 = req.body -- 891
				local _type_1 = type(_obj_0) -- 891
				if "table" == _type_1 or "userdata" == _type_1 then -- 891
					checkpointId = _obj_0.checkpointId -- 891
				end -- 891
			end -- 891
			if sessionId ~= nil and checkpointId ~= nil then -- 891
				if not (checkpointId > 0) then -- 892
					return { -- 892
						success = false, -- 892
						message = "invalid checkpointId" -- 892
					} -- 892
				end -- 892
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 893
				if not access.success then -- 894
					return access -- 894
				end -- 894
				return AgentTools.getCheckpointDiff(checkpointId) -- 895
			end -- 891
		end -- 891
	end -- 891
	return invalidArguments -- 890
end) -- 890
HttpServer:post("/agent/task/diff", function(req) -- 897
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
				return AgentTools.getTaskChangeSetDiff(taskId) -- 902
			end -- 898
		end -- 898
	end -- 898
	return invalidArguments -- 897
end) -- 897
HttpServer:post("/agent/checkpoint/rollback", function(req) -- 904
	do -- 905
		local _type_0 = type(req) -- 905
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 905
		if _tab_0 then -- 905
			local sessionId -- 905
			do -- 905
				local _obj_0 = req.body -- 905
				local _type_1 = type(_obj_0) -- 905
				if "table" == _type_1 or "userdata" == _type_1 then -- 905
					sessionId = _obj_0.sessionId -- 905
				end -- 905
			end -- 905
			local checkpointId -- 905
			do -- 905
				local _obj_0 = req.body -- 905
				local _type_1 = type(_obj_0) -- 905
				if "table" == _type_1 or "userdata" == _type_1 then -- 905
					checkpointId = _obj_0.checkpointId -- 905
				end -- 905
			end -- 905
			if sessionId ~= nil and checkpointId ~= nil then -- 905
				if not (checkpointId > 0) then -- 906
					return { -- 906
						success = false, -- 906
						message = "invalid checkpointId" -- 906
					} -- 906
				end -- 906
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 907
				if not access.success then -- 908
					return access -- 908
				end -- 908
				local rollbackRes = AgentTools.rollbackCheckpoint(checkpointId, access.session.projectRoot) -- 909
				if not rollbackRes.success then -- 910
					return rollbackRes -- 910
				end -- 910
				return { -- 912
					success = true, -- 912
					checkpointId = rollbackRes.checkpointId -- 913
				} -- 911
			end -- 905
		end -- 905
	end -- 905
	return invalidArguments -- 904
end) -- 904
HttpServer:post("/agent/task/rollback", function(req) -- 915
	do -- 916
		local _type_0 = type(req) -- 916
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 916
		if _tab_0 then -- 916
			local sessionId -- 916
			do -- 916
				local _obj_0 = req.body -- 916
				local _type_1 = type(_obj_0) -- 916
				if "table" == _type_1 or "userdata" == _type_1 then -- 916
					sessionId = _obj_0.sessionId -- 916
				end -- 916
			end -- 916
			local taskId -- 916
			do -- 916
				local _obj_0 = req.body -- 916
				local _type_1 = type(_obj_0) -- 916
				if "table" == _type_1 or "userdata" == _type_1 then -- 916
					taskId = _obj_0.taskId -- 916
				end -- 916
			end -- 916
			if sessionId ~= nil and taskId ~= nil then -- 916
				if not (taskId > 0) then -- 917
					return { -- 917
						success = false, -- 917
						message = "invalid taskId" -- 917
					} -- 917
				end -- 917
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 918
				if not access.success then -- 919
					return access -- 919
				end -- 919
				local rollbackRes = AgentTools.rollbackTaskChangeSet(taskId, access.session.projectRoot) -- 920
				if not rollbackRes.success then -- 921
					return rollbackRes -- 921
				end -- 921
				return { -- 923
					success = true, -- 923
					taskId = rollbackRes.taskId, -- 924
					checkpointId = rollbackRes.checkpointId, -- 925
					checkpointCount = rollbackRes.checkpointCount -- 926
				} -- 922
			end -- 916
		end -- 916
	end -- 916
	return invalidArguments -- 915
end) -- 915
local getSearchPath -- 928
getSearchPath = function(file) -- 928
	do -- 929
		local dir = getProjectDirFromFile(file) -- 929
		if dir then -- 929
			return Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 930
		end -- 929
	end -- 929
	return "" -- 928
end -- 928
local getSearchFolders -- 932
getSearchFolders = function(file) -- 932
	do -- 933
		local dir = getProjectDirFromFile(file) -- 933
		if dir then -- 933
			return { -- 935
				Path(dir, "Script"), -- 935
				dir -- 936
			} -- 934
		end -- 933
	end -- 933
	return { } -- 932
end -- 932
local disabledCheckForLua = { -- 939
	"incompatible number of returns", -- 939
	"unknown", -- 940
	"cannot index", -- 941
	"module not found", -- 942
	"don't know how to resolve", -- 943
	"ContainerItem", -- 944
	"cannot resolve a type", -- 945
	"invalid key", -- 946
	"inconsistent index type", -- 947
	"cannot use operator", -- 948
	"attempting ipairs loop", -- 949
	"expects record or nominal", -- 950
	"variable is not being assigned", -- 951
	"<invalid type>", -- 952
	"<any type>", -- 953
	"using the '#' operator", -- 954
	"can't match a record", -- 955
	"redeclaration of variable", -- 956
	"cannot apply pairs", -- 957
	"not a function", -- 958
	"to%-be%-closed" -- 959
} -- 938
local yueCheck -- 961
yueCheck = function(file, content, lax) -- 961
	local isTIC80, tic80APIs = CheckTIC80Code(content) -- 962
	if isTIC80 then -- 963
		content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 964
	end -- 963
	local searchPath = getSearchPath(file) -- 965
	local checkResult, luaCodes = yue.checkAsync(content, searchPath, lax) -- 966
	local info = { } -- 967
	local globals = { } -- 968
	for _index_0 = 1, #checkResult do -- 969
		local _des_0 = checkResult[_index_0] -- 969
		local t, msg, line, col = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 969
		if "error" == t then -- 970
			info[#info + 1] = { -- 971
				"syntax", -- 971
				file, -- 971
				line, -- 971
				col, -- 971
				msg -- 971
			} -- 971
		elseif "global" == t then -- 972
			globals[#globals + 1] = { -- 973
				msg, -- 973
				line, -- 973
				col -- 973
			} -- 973
		end -- 970
	end -- 969
	if luaCodes then -- 974
		local success, lintResult = LintYueGlobals(luaCodes, globals, false) -- 975
		if success then -- 976
			luaCodes = luaCodes:gsub("%s*local%s*_ENV%s*=%s*Dora%([^%)]-%)[^\n\r]+[\n\r%s]*", "\n") -- 977
			if not (lintResult == "") then -- 978
				lintResult = lintResult .. "\n" -- 978
			end -- 978
			luaCodes = "-- [yue]: " .. tostring(file) .. "\n" .. tostring(lintResult) .. luaCodes -- 979
		else -- 980
			for _index_0 = 1, #lintResult do -- 980
				local _des_0 = lintResult[_index_0] -- 980
				local name, line, col = _des_0[1], _des_0[2], _des_0[3] -- 980
				if isTIC80 and tic80APIs[name] then -- 981
					goto _continue_0 -- 981
				end -- 981
				info[#info + 1] = { -- 982
					"syntax", -- 982
					file, -- 982
					line, -- 982
					col, -- 982
					"invalid global variable" -- 982
				} -- 982
				::_continue_0:: -- 981
			end -- 980
		end -- 976
	end -- 974
	return luaCodes, info -- 983
end -- 961
local luaCheck -- 985
luaCheck = function(file, content) -- 985
	local res, err = load(content, "check") -- 986
	if not res then -- 987
		local line, msg = err:match(".*:(%d+):%s*(.*)") -- 988
		return { -- 989
			success = false, -- 989
			info = { -- 989
				{ -- 989
					"syntax", -- 989
					file, -- 989
					tonumber(line), -- 989
					0, -- 989
					msg -- 989
				} -- 989
			} -- 989
		} -- 989
	end -- 987
	local success, info = teal.checkAsync(content, file, true, "") -- 990
	if info then -- 991
		do -- 992
			local _accum_0 = { } -- 992
			local _len_0 = 1 -- 992
			for _index_0 = 1, #info do -- 992
				local item = info[_index_0] -- 992
				local useCheck = true -- 993
				if item[1] == "global" and "string" == type(item[5]) and item[5]:match("^cannot create global variable '__TS__") then -- 996
					goto _continue_0 -- 996
				end -- 996
				if item[1] ~= "global" and not item[5]:match("unused") then -- 997
					for _index_1 = 1, #disabledCheckForLua do -- 998
						local check = disabledCheckForLua[_index_1] -- 998
						if item[5]:match(check) then -- 999
							useCheck = false -- 1000
						end -- 999
					end -- 998
				end -- 997
				if not useCheck then -- 1001
					goto _continue_0 -- 1001
				end -- 1001
				do -- 1002
					local _exp_0 = item[1] -- 1002
					if "global" == _exp_0 then -- 1003
						item[1] = "syntax" -- 1004
					elseif "type" == _exp_0 then -- 1005
						item[1] = "warning" -- 1006
					elseif "parsing" == _exp_0 or "syntax" == _exp_0 then -- 1007
						goto _continue_0 -- 1008
					end -- 1002
				end -- 1002
				_accum_0[_len_0] = item -- 1009
				_len_0 = _len_0 + 1 -- 993
				::_continue_0:: -- 993
			end -- 992
			info = _accum_0 -- 992
		end -- 992
		local hasHardError = false -- 1014
		for _index_0 = 1, #info do -- 1015
			local item = info[_index_0] -- 1015
			if item[1] ~= "warning" then -- 1016
				hasHardError = true -- 1017
				break -- 1018
			end -- 1016
		end -- 1015
		if not hasHardError then -- 1019
			info = nil -- 1020
			success = true -- 1021
		end -- 1019
	end -- 991
	return { -- 1022
		success = success, -- 1022
		info = info -- 1022
	} -- 1022
end -- 985
local luaCheckWithLineInfo -- 1024
luaCheckWithLineInfo = function(file, luaCodes) -- 1024
	local res = luaCheck(file, luaCodes) -- 1025
	local info = { } -- 1026
	if not res.success then -- 1027
		local current = 1 -- 1028
		local lastLine = 1 -- 1029
		local lineMap = { } -- 1030
		for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1031
			local num = lineCode:match("--%s*(%d+)%s*$") -- 1032
			if num then -- 1033
				lastLine = tonumber(num) -- 1034
			end -- 1033
			lineMap[current] = lastLine -- 1035
			current = current + 1 -- 1036
		end -- 1031
		local _list_0 = res.info -- 1037
		for _index_0 = 1, #_list_0 do -- 1037
			local item = _list_0[_index_0] -- 1037
			item[3] = lineMap[item[3]] or 0 -- 1038
			item[4] = 0 -- 1039
			info[#info + 1] = item -- 1040
		end -- 1037
		return false, info -- 1041
	end -- 1027
	return true, info -- 1042
end -- 1024
local getCompiledYueLine -- 1044
getCompiledYueLine = function(content, line, row, file, lax) -- 1044
	local luaCodes = yueCheck(file, content, lax) -- 1045
	if not luaCodes then -- 1046
		return nil -- 1046
	end -- 1046
	local current = 1 -- 1047
	local lastLine = 1 -- 1048
	local targetLine = line:gsub("::", "\\"):gsub(":", "="):gsub("\\", ":"):match("[%w_%.:]+$") -- 1049
	local targetRow = nil -- 1050
	local lineMap = { } -- 1051
	for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1052
		local num = lineCode:match("--%s*(%d+)%s*$") -- 1053
		if num then -- 1054
			lastLine = tonumber(num) -- 1054
		end -- 1054
		lineMap[current] = lastLine -- 1055
		if row <= lastLine and not targetRow then -- 1056
			targetRow = current -- 1057
			break -- 1058
		end -- 1056
		current = current + 1 -- 1059
	end -- 1052
	targetRow = current -- 1060
	if targetLine and targetRow then -- 1061
		return luaCodes, targetLine, targetRow, lineMap -- 1062
	else -- 1064
		return nil -- 1064
	end -- 1061
end -- 1044
local godotCheckAsync -- 1066
godotCheckAsync = function(file, content, coalesce) -- 1066
	if coalesce == nil then -- 1066
		coalesce = true -- 1066
	end -- 1066
	if not (type(file) == "string" and Content:isAbsolutePath(file) and type(content) == "string") then -- 1067
		return { -- 1067
			success = false, -- 1067
			info = { -- 1067
				{ -- 1067
					"syntax", -- 1067
					tostring(file), -- 1067
					1, -- 1067
					0, -- 1067
					"Invalid Godot check request" -- 1067
				} -- 1067
			} -- 1067
		} -- 1067
	end -- 1067
	local releaseAgent = AgentHost.acquire() -- 1068
	local _ <close> = setmetatable({ }, { -- 1069
		__close = function() -- 1069
			return releaseAgent() -- 1069
		end -- 1069
	}) -- 1069
	local GodotBuild = require("Agent.Tool.GodotBuild") -- 1070
	local project = GodotBuild.findGodotProject(Content.writablePath, file) or GodotBuild.findGodotProject(Content.assetPath, file) -- 1071
	if not project then -- 1072
		return { -- 1072
			success = false, -- 1072
			info = { -- 1072
				{ -- 1072
					"syntax", -- 1072
					file, -- 1072
					1, -- 1072
					0, -- 1072
					"Godot file does not belong to a project with project.godot" -- 1072
				} -- 1072
			} -- 1072
		} -- 1072
	end -- 1072
	local GodotCheck = require("Agent.Tool.GodotCheck") -- 1073
	local result -- 1074
	local onFulfilled -- 1075
	onFulfilled = function(_, value) -- 1075
		result = value -- 1075
	end -- 1075
	local onRejected -- 1076
	onRejected = function(_, err) -- 1076
		result = { -- 1076
			success = false, -- 1076
			info = { -- 1076
				{ -- 1076
					"tool", -- 1076
					file, -- 1076
					1, -- 1076
					0, -- 1076
					tostring(err) -- 1076
				} -- 1076
			} -- 1076
		} -- 1076
	end -- 1076
	local promise = GodotCheck.checkGodotFile(project, file, content, coalesce) -- 1077
	promise["then"](promise, onFulfilled, onRejected) -- 1078
	wait(function() -- 1079
		return result ~= nil -- 1079
	end) -- 1079
	return result -- 1080
end -- 1066
HttpServer:postSchedule("/check", function(req) -- 1082
	do -- 1083
		local _type_0 = type(req) -- 1083
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1083
		if _tab_0 then -- 1083
			local file -- 1083
			do -- 1083
				local _obj_0 = req.body -- 1083
				local _type_1 = type(_obj_0) -- 1083
				if "table" == _type_1 or "userdata" == _type_1 then -- 1083
					file = _obj_0.file -- 1083
				end -- 1083
			end -- 1083
			local content -- 1083
			do -- 1083
				local _obj_0 = req.body -- 1083
				local _type_1 = type(_obj_0) -- 1083
				if "table" == _type_1 or "userdata" == _type_1 then -- 1083
					content = _obj_0.content -- 1083
				end -- 1083
			end -- 1083
			if file ~= nil and content ~= nil then -- 1083
				local ext = Path:getExt(file) -- 1084
				if "gd" == ext or "tscn" == ext or "tres" == ext or "gdshader" == ext or "gdshaderinc" == ext then -- 1085
					return godotCheckAsync(file, content) -- 1086
				elseif "tl" == ext then -- 1087
					local searchPath = getSearchPath(file) -- 1088
					do -- 1089
						local isTIC80 = CheckTIC80Code(content) -- 1089
						if isTIC80 then -- 1089
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1090
						end -- 1089
					end -- 1089
					local success, info = teal.checkAsync(content, file, false, searchPath) -- 1091
					return { -- 1092
						success = success, -- 1092
						info = info -- 1092
					} -- 1092
				elseif "lua" == ext then -- 1093
					do -- 1094
						local isTIC80 = CheckTIC80Code(content) -- 1094
						if isTIC80 then -- 1094
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1095
						end -- 1094
					end -- 1094
					return luaCheck(file, content) -- 1096
				elseif "yue" == ext then -- 1097
					local luaCodes, info = yueCheck(file, content, false) -- 1098
					local success = luaCodes ~= nil -- 1099
					if luaCodes then -- 1100
						local luaSuccess, luaInfo = luaCheckWithLineInfo(file, luaCodes) -- 1101
						do -- 1102
							local _tab_1 = { } -- 1102
							local _idx_0 = #_tab_1 + 1 -- 1102
							for _index_0 = 1, #info do -- 1102
								local _value_0 = info[_index_0] -- 1102
								_tab_1[_idx_0] = _value_0 -- 1102
								_idx_0 = _idx_0 + 1 -- 1102
							end -- 1102
							local _idx_1 = #_tab_1 + 1 -- 1102
							for _index_0 = 1, #luaInfo do -- 1102
								local _value_0 = luaInfo[_index_0] -- 1102
								_tab_1[_idx_1] = _value_0 -- 1102
								_idx_1 = _idx_1 + 1 -- 1102
							end -- 1102
							info = _tab_1 -- 1102
						end -- 1102
						success = success and luaSuccess -- 1103
					end -- 1100
					if #info > 0 then -- 1104
						return { -- 1105
							success = success, -- 1105
							info = info -- 1105
						} -- 1105
					else -- 1107
						return { -- 1107
							success = success -- 1107
						} -- 1107
					end -- 1104
				elseif "xml" == ext then -- 1108
					local success, result = xml.check(content) -- 1109
					if success then -- 1110
						local info -- 1111
						success, info = luaCheckWithLineInfo(file, result) -- 1111
						if #info > 0 then -- 1112
							return { -- 1113
								success = success, -- 1113
								info = info -- 1113
							} -- 1113
						else -- 1115
							return { -- 1115
								success = success -- 1115
							} -- 1115
						end -- 1112
					else -- 1117
						local info -- 1117
						do -- 1117
							local _accum_0 = { } -- 1117
							local _len_0 = 1 -- 1117
							for _index_0 = 1, #result do -- 1117
								local _des_0 = result[_index_0] -- 1117
								local row, err = _des_0[1], _des_0[2] -- 1117
								_accum_0[_len_0] = { -- 1118
									"syntax", -- 1118
									file, -- 1118
									row, -- 1118
									0, -- 1118
									err -- 1118
								} -- 1118
								_len_0 = _len_0 + 1 -- 1118
							end -- 1117
							info = _accum_0 -- 1117
						end -- 1117
						return { -- 1119
							success = false, -- 1119
							info = info -- 1119
						} -- 1119
					end -- 1110
				end -- 1085
			end -- 1083
		end -- 1083
	end -- 1083
	return { -- 1082
		success = true -- 1082
	} -- 1082
end) -- 1082
HttpServer:post("/body/parse", function(req) -- 1121
	do -- 1122
		local _type_0 = type(req) -- 1122
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1122
		if _tab_0 then -- 1122
			local file -- 1122
			do -- 1122
				local _obj_0 = req.body -- 1122
				local _type_1 = type(_obj_0) -- 1122
				if "table" == _type_1 or "userdata" == _type_1 then -- 1122
					file = _obj_0.file -- 1122
				end -- 1122
			end -- 1122
			local content -- 1122
			do -- 1122
				local _obj_0 = req.body -- 1122
				local _type_1 = type(_obj_0) -- 1122
				if "table" == _type_1 or "userdata" == _type_1 then -- 1122
					content = _obj_0.content -- 1122
				end -- 1122
			end -- 1122
			if file ~= nil and content ~= nil then -- 1122
				if not (file:sub(-6) == ".b.lua") then -- 1123
					return { -- 1124
						success = false, -- 1124
						phase = "request", -- 1124
						message = "only .b.lua files can be converted" -- 1124
					} -- 1124
				end -- 1123
				local loader, err = load("_ENV = {}\n" .. content) -- 1125
				if not loader then -- 1126
					return { -- 1127
						success = false, -- 1127
						phase = "parse", -- 1127
						message = tostring(err) -- 1127
					} -- 1127
				end -- 1126
				local ok, data = pcall(loader) -- 1128
				if not ok then -- 1129
					return { -- 1130
						success = false, -- 1130
						phase = "execute", -- 1130
						message = tostring(data) -- 1130
					} -- 1130
				end -- 1129
				if not ("table" == type(data) and data[1] == "Array") then -- 1131
					return { -- 1132
						success = false, -- 1132
						phase = "validate", -- 1132
						message = "body lua root must be {\"Array\", ...}" -- 1132
					} -- 1132
				end -- 1131
				local text, jsonErr = json.encode(data, false, true) -- 1133
				if not text then -- 1134
					return { -- 1135
						success = false, -- 1135
						phase = "encode", -- 1135
						message = tostring(jsonErr) -- 1135
					} -- 1135
				end -- 1134
				return { -- 1136
					success = true, -- 1136
					json = text -- 1136
				} -- 1136
			end -- 1122
		end -- 1122
	end -- 1122
	return { -- 1121
		success = false, -- 1121
		phase = "request", -- 1121
		message = "invalid request" -- 1121
	} -- 1121
end) -- 1121
local updateInferedDesc -- 1138
updateInferedDesc = function(infered) -- 1138
	if not infered.key or infered.key == "" or infered.desc:match("^polymorphic function %(with types ") then -- 1139
		return -- 1139
	end -- 1139
	local key, row = infered.key, infered.row -- 1140
	local codes = Content:loadAsync(key) -- 1141
	if codes then -- 1141
		local comments = { } -- 1142
		local line = 0 -- 1143
		local skipping = false -- 1144
		for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1145
			line = line + 1 -- 1146
			if line >= row then -- 1147
				break -- 1147
			end -- 1147
			if lineCode:match("^%s*%-%- @") then -- 1148
				skipping = true -- 1149
				goto _continue_0 -- 1150
			end -- 1148
			local result = lineCode:match("^%s*%-%- (.+)") -- 1151
			if result then -- 1151
				if not skipping then -- 1152
					comments[#comments + 1] = result -- 1152
				end -- 1152
			elseif #comments > 0 then -- 1153
				comments = { } -- 1154
				skipping = false -- 1155
			end -- 1151
			::_continue_0:: -- 1146
		end -- 1145
		infered.doc = table.concat(comments, "\n") -- 1156
	end -- 1141
end -- 1138
HttpServer:postSchedule("/infer", function(req) -- 1158
	do -- 1159
		local _type_0 = type(req) -- 1159
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1159
		if _tab_0 then -- 1159
			local lang -- 1159
			do -- 1159
				local _obj_0 = req.body -- 1159
				local _type_1 = type(_obj_0) -- 1159
				if "table" == _type_1 or "userdata" == _type_1 then -- 1159
					lang = _obj_0.lang -- 1159
				end -- 1159
			end -- 1159
			local file -- 1159
			do -- 1159
				local _obj_0 = req.body -- 1159
				local _type_1 = type(_obj_0) -- 1159
				if "table" == _type_1 or "userdata" == _type_1 then -- 1159
					file = _obj_0.file -- 1159
				end -- 1159
			end -- 1159
			local content -- 1159
			do -- 1159
				local _obj_0 = req.body -- 1159
				local _type_1 = type(_obj_0) -- 1159
				if "table" == _type_1 or "userdata" == _type_1 then -- 1159
					content = _obj_0.content -- 1159
				end -- 1159
			end -- 1159
			local line -- 1159
			do -- 1159
				local _obj_0 = req.body -- 1159
				local _type_1 = type(_obj_0) -- 1159
				if "table" == _type_1 or "userdata" == _type_1 then -- 1159
					line = _obj_0.line -- 1159
				end -- 1159
			end -- 1159
			local row -- 1159
			do -- 1159
				local _obj_0 = req.body -- 1159
				local _type_1 = type(_obj_0) -- 1159
				if "table" == _type_1 or "userdata" == _type_1 then -- 1159
					row = _obj_0.row -- 1159
				end -- 1159
			end -- 1159
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1159
				local searchPath = getSearchPath(file) -- 1160
				if "tl" == lang or "lua" == lang then -- 1161
					if CheckTIC80Code(content) then -- 1162
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1163
					end -- 1162
					local infered = teal.inferAsync(content, line, row, searchPath) -- 1164
					if (infered ~= nil) then -- 1165
						updateInferedDesc(infered) -- 1166
						return { -- 1167
							success = true, -- 1167
							infered = infered -- 1167
						} -- 1167
					end -- 1165
				elseif "yue" == lang then -- 1168
					local luaCodes, targetLine, targetRow, lineMap = getCompiledYueLine(content, line, row, file, true) -- 1169
					if not luaCodes then -- 1170
						return { -- 1170
							success = false -- 1170
						} -- 1170
					end -- 1170
					local infered = teal.inferAsync(luaCodes, targetLine, targetRow, searchPath) -- 1171
					if (infered ~= nil) then -- 1172
						local col -- 1173
						file, row, col = infered.file, infered.row, infered.col -- 1173
						if file == "" and row > 0 and col > 0 then -- 1174
							infered.row = lineMap[row] or 0 -- 1175
							infered.col = 0 -- 1176
						end -- 1174
						updateInferedDesc(infered) -- 1177
						return { -- 1178
							success = true, -- 1178
							infered = infered -- 1178
						} -- 1178
					end -- 1172
				end -- 1161
			end -- 1159
		end -- 1159
	end -- 1159
	return { -- 1158
		success = false -- 1158
	} -- 1158
end) -- 1158
local _anon_func_3 = function(doc) -- 1239
	local _accum_0 = { } -- 1239
	local _len_0 = 1 -- 1239
	local _list_0 = doc.params -- 1239
	for _index_0 = 1, #_list_0 do -- 1239
		local param = _list_0[_index_0] -- 1239
		_accum_0[_len_0] = param.name -- 1239
		_len_0 = _len_0 + 1 -- 1239
	end -- 1239
	return _accum_0 -- 1239
end -- 1239
local getParamDocs -- 1180
getParamDocs = function(signatures) -- 1180
	if not (signatures and #signatures > 0) then -- 1181
		return nil -- 1181
	end -- 1181
	local docs = { } -- 1182
	do -- 1183
		local codes = Content:loadAsync(signatures[1].file) -- 1183
		if codes then -- 1183
			local comments = { } -- 1184
			local params = { } -- 1185
			local line = 0 -- 1186
			local returnType = nil -- 1187
			for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1188
				line = line + 1 -- 1189
				local needBreak = true -- 1190
				for i, _des_0 in ipairs(signatures) do -- 1191
					local row = _des_0.row -- 1191
					if line >= row and not (docs[i] ~= nil) then -- 1192
						if #comments > 0 or #params > 0 or returnType then -- 1193
							docs[i] = { -- 1195
								doc = table.concat(comments, "  \n"), -- 1195
								returnType = returnType -- 1196
							} -- 1194
							if #params > 0 then -- 1198
								docs[i].params = params -- 1198
							end -- 1198
						else -- 1200
							docs[i] = false -- 1200
						end -- 1193
					end -- 1192
					if not docs[i] then -- 1201
						needBreak = false -- 1201
					end -- 1201
				end -- 1191
				if needBreak then -- 1202
					break -- 1202
				end -- 1202
				local result = lineCode:match("%s*%-%- (.+)") -- 1203
				if result then -- 1203
					local name, typ, desc = result:match("^@param%s*([%w_]+)%s*%(([^%)]-)%)%s*(.+)") -- 1204
					if not name then -- 1205
						name, typ, desc = result:match("^@param%s*(%.%.%.)%s*%(([^%)]-)%)%s*(.+)") -- 1206
					end -- 1205
					if name then -- 1207
						local pname = name -- 1208
						if desc:match("%[optional%]") or desc:match("%[可选%]") then -- 1209
							pname = pname .. "?" -- 1209
						end -- 1209
						params[#params + 1] = { -- 1211
							name = tostring(pname) .. ": " .. tostring(typ), -- 1211
							desc = "**" .. tostring(name) .. "**: " .. tostring(desc) -- 1212
						} -- 1210
					else -- 1215
						typ = result:match("^@return%s*%(([^%)]-)%)") -- 1215
						if typ then -- 1215
							if returnType then -- 1216
								returnType = returnType .. ", " .. typ -- 1217
							else -- 1219
								returnType = typ -- 1219
							end -- 1216
							result = result:gsub("@return", "**return:**") -- 1220
						end -- 1215
						comments[#comments + 1] = result -- 1221
					end -- 1207
				elseif #comments > 0 then -- 1222
					comments = { } -- 1223
					params = { } -- 1224
					returnType = nil -- 1225
				end -- 1203
			end -- 1188
		end -- 1183
	end -- 1183
	local results = { } -- 1226
	for i, signature in ipairs(signatures) do -- 1227
		local item = { -- 1229
			desc = signature.desc, -- 1229
			doc = "", -- 1230
			file = signature.file, -- 1231
			row = signature.row, -- 1232
			col = signature.col -- 1233
		} -- 1228
		do -- 1235
			local doc = docs[i] -- 1235
			if doc then -- 1235
				item.doc = doc.doc -- 1236
				if doc.params then -- 1237
					item.params = doc.params -- 1238
					item.desc = "function(" .. tostring(table.concat(_anon_func_3(doc), ', ')) .. ")" -- 1239
				elseif doc.returnType then -- 1240
					item.desc = "function()" -- 1241
				end -- 1237
				if doc.returnType then -- 1242
					item.desc = item.desc .. ": " .. tostring(doc.returnType) -- 1242
				end -- 1242
			end -- 1235
		end -- 1235
		results[#results + 1] = item -- 1243
	end -- 1227
	return results -- 1244
end -- 1180
HttpServer:postSchedule("/signature", function(req) -- 1246
	do -- 1247
		local _type_0 = type(req) -- 1247
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1247
		if _tab_0 then -- 1247
			local lang -- 1247
			do -- 1247
				local _obj_0 = req.body -- 1247
				local _type_1 = type(_obj_0) -- 1247
				if "table" == _type_1 or "userdata" == _type_1 then -- 1247
					lang = _obj_0.lang -- 1247
				end -- 1247
			end -- 1247
			local file -- 1247
			do -- 1247
				local _obj_0 = req.body -- 1247
				local _type_1 = type(_obj_0) -- 1247
				if "table" == _type_1 or "userdata" == _type_1 then -- 1247
					file = _obj_0.file -- 1247
				end -- 1247
			end -- 1247
			local content -- 1247
			do -- 1247
				local _obj_0 = req.body -- 1247
				local _type_1 = type(_obj_0) -- 1247
				if "table" == _type_1 or "userdata" == _type_1 then -- 1247
					content = _obj_0.content -- 1247
				end -- 1247
			end -- 1247
			local line -- 1247
			do -- 1247
				local _obj_0 = req.body -- 1247
				local _type_1 = type(_obj_0) -- 1247
				if "table" == _type_1 or "userdata" == _type_1 then -- 1247
					line = _obj_0.line -- 1247
				end -- 1247
			end -- 1247
			local row -- 1247
			do -- 1247
				local _obj_0 = req.body -- 1247
				local _type_1 = type(_obj_0) -- 1247
				if "table" == _type_1 or "userdata" == _type_1 then -- 1247
					row = _obj_0.row -- 1247
				end -- 1247
			end -- 1247
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1247
				local searchPath = getSearchPath(file) -- 1248
				if "tl" == lang or "lua" == lang then -- 1249
					if CheckTIC80Code(content) then -- 1250
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1251
					end -- 1250
					local signatures = teal.getSignatureAsync(content, line, row, searchPath) -- 1252
					if signatures then -- 1252
						signatures = getParamDocs(signatures) -- 1253
						if signatures then -- 1253
							return { -- 1254
								success = true, -- 1254
								signatures = signatures -- 1254
							} -- 1254
						end -- 1253
					end -- 1252
				elseif "yue" == lang then -- 1255
					local luaCodes, targetLine, targetRow, _lineMap = getCompiledYueLine(content, line, row, file, true) -- 1256
					if not luaCodes then -- 1257
						return { -- 1257
							success = false -- 1257
						} -- 1257
					end -- 1257
					do -- 1258
						local chainOp, chainCall = line:match("[^%w_]([%.\\])([^%.\\]+)$") -- 1258
						if chainOp then -- 1258
							local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1259
							if withVar then -- 1259
								targetLine = withVar .. (chainOp == '\\' and ':' or '.') .. chainCall -- 1260
							end -- 1259
						end -- 1258
					end -- 1258
					local signatures = teal.getSignatureAsync(luaCodes, targetLine, targetRow, searchPath) -- 1261
					if signatures then -- 1261
						signatures = getParamDocs(signatures) -- 1262
						if signatures then -- 1262
							return { -- 1263
								success = true, -- 1263
								signatures = signatures -- 1263
							} -- 1263
						end -- 1262
					else -- 1264
						signatures = teal.getSignatureAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1264
						if signatures then -- 1264
							signatures = getParamDocs(signatures) -- 1265
							if signatures then -- 1265
								return { -- 1266
									success = true, -- 1266
									signatures = signatures -- 1266
								} -- 1266
							end -- 1265
						end -- 1264
					end -- 1261
				end -- 1249
			end -- 1247
		end -- 1247
	end -- 1247
	return { -- 1246
		success = false -- 1246
	} -- 1246
end) -- 1246
local luaKeywords = { -- 1269
	'and', -- 1269
	'break', -- 1270
	'do', -- 1271
	'else', -- 1272
	'elseif', -- 1273
	'end', -- 1274
	'false', -- 1275
	'for', -- 1276
	'function', -- 1277
	'goto', -- 1278
	'if', -- 1279
	'in', -- 1280
	'local', -- 1281
	'nil', -- 1282
	'not', -- 1283
	'or', -- 1284
	'repeat', -- 1285
	'return', -- 1286
	'then', -- 1287
	'true', -- 1288
	'until', -- 1289
	'while' -- 1290
} -- 1268
local tealKeywords = { -- 1294
	'record', -- 1294
	'as', -- 1295
	'is', -- 1296
	'type', -- 1297
	'embed', -- 1298
	'enum', -- 1299
	'global', -- 1300
	'any', -- 1301
	'boolean', -- 1302
	'integer', -- 1303
	'number', -- 1304
	'string', -- 1305
	'thread' -- 1306
} -- 1293
local yueKeywords = { -- 1310
	"and", -- 1310
	"break", -- 1311
	"do", -- 1312
	"else", -- 1313
	"elseif", -- 1314
	"false", -- 1315
	"for", -- 1316
	"goto", -- 1317
	"if", -- 1318
	"in", -- 1319
	"local", -- 1320
	"nil", -- 1321
	"not", -- 1322
	"or", -- 1323
	"repeat", -- 1324
	"return", -- 1325
	"then", -- 1326
	"true", -- 1327
	"until", -- 1328
	"while", -- 1329
	"as", -- 1330
	"class", -- 1331
	"continue", -- 1332
	"export", -- 1333
	"extends", -- 1334
	"from", -- 1335
	"global", -- 1336
	"import", -- 1337
	"macro", -- 1338
	"switch", -- 1339
	"try", -- 1340
	"unless", -- 1341
	"using", -- 1342
	"when", -- 1343
	"with" -- 1344
} -- 1309
local _anon_func_4 = function(f) -- 1380
	local _val_0 = Path:getExt(f) -- 1380
	return "ttf" == _val_0 or "otf" == _val_0 -- 1380
end -- 1380
local _anon_func_5 = function(suggestions) -- 1406
	local _tbl_0 = { } -- 1406
	for _index_0 = 1, #suggestions do -- 1406
		local item = suggestions[_index_0] -- 1406
		_tbl_0[item[1] .. item[2]] = item -- 1406
	end -- 1406
	return _tbl_0 -- 1406
end -- 1406
HttpServer:postSchedule("/complete", function(req) -- 1347
	do -- 1348
		local _type_0 = type(req) -- 1348
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1348
		if _tab_0 then -- 1348
			local lang -- 1348
			do -- 1348
				local _obj_0 = req.body -- 1348
				local _type_1 = type(_obj_0) -- 1348
				if "table" == _type_1 or "userdata" == _type_1 then -- 1348
					lang = _obj_0.lang -- 1348
				end -- 1348
			end -- 1348
			local file -- 1348
			do -- 1348
				local _obj_0 = req.body -- 1348
				local _type_1 = type(_obj_0) -- 1348
				if "table" == _type_1 or "userdata" == _type_1 then -- 1348
					file = _obj_0.file -- 1348
				end -- 1348
			end -- 1348
			local content -- 1348
			do -- 1348
				local _obj_0 = req.body -- 1348
				local _type_1 = type(_obj_0) -- 1348
				if "table" == _type_1 or "userdata" == _type_1 then -- 1348
					content = _obj_0.content -- 1348
				end -- 1348
			end -- 1348
			local line -- 1348
			do -- 1348
				local _obj_0 = req.body -- 1348
				local _type_1 = type(_obj_0) -- 1348
				if "table" == _type_1 or "userdata" == _type_1 then -- 1348
					line = _obj_0.line -- 1348
				end -- 1348
			end -- 1348
			local row -- 1348
			do -- 1348
				local _obj_0 = req.body -- 1348
				local _type_1 = type(_obj_0) -- 1348
				if "table" == _type_1 or "userdata" == _type_1 then -- 1348
					row = _obj_0.row -- 1348
				end -- 1348
			end -- 1348
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1348
				local searchPath = getSearchPath(file) -- 1349
				repeat -- 1350
					local item = line:match("require%s*%(%s*['\"]([%w%d-_%./ ]*)$") -- 1351
					if lang == "yue" then -- 1352
						if not item then -- 1353
							item = line:match("require%s*['\"]([%w%d-_%./ ]*)$") -- 1353
						end -- 1353
						if not item then -- 1354
							item = line:match("import%s*['\"]([%w%d-_%.]*)$") -- 1354
						end -- 1354
					end -- 1352
					local searchType = nil -- 1355
					if not item then -- 1356
						item = line:match("Sprite%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1357
						if lang == "yue" then -- 1358
							item = line:match("Sprite%s*['\"]([%w%d-_/ ]*)$") -- 1359
						end -- 1358
						if (item ~= nil) then -- 1360
							searchType = "Image" -- 1360
						end -- 1360
					end -- 1356
					if not item then -- 1361
						item = line:match("Label%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1362
						if lang == "yue" then -- 1363
							item = line:match("Label%s*['\"]([%w%d-_/ ]*)$") -- 1364
						end -- 1363
						if (item ~= nil) then -- 1365
							searchType = "Font" -- 1365
						end -- 1365
					end -- 1361
					if not item then -- 1366
						break -- 1366
					end -- 1366
					local searchPaths = Content.searchPaths -- 1367
					local _list_0 = getSearchFolders(file) -- 1368
					for _index_0 = 1, #_list_0 do -- 1368
						local folder = _list_0[_index_0] -- 1368
						searchPaths[#searchPaths + 1] = folder -- 1369
					end -- 1368
					if searchType then -- 1370
						searchPaths[#searchPaths + 1] = Content.assetPath -- 1370
					end -- 1370
					local tokens -- 1371
					do -- 1371
						local _accum_0 = { } -- 1371
						local _len_0 = 1 -- 1371
						for mod in item:gmatch("([%w%d-_ ]+)[%./]") do -- 1371
							_accum_0[_len_0] = mod -- 1371
							_len_0 = _len_0 + 1 -- 1371
						end -- 1371
						tokens = _accum_0 -- 1371
					end -- 1371
					local suggestions = { } -- 1372
					for _index_0 = 1, #searchPaths do -- 1373
						local path = searchPaths[_index_0] -- 1373
						local sPath = Path(path, table.unpack(tokens)) -- 1374
						if not Content:exist(sPath) then -- 1375
							goto _continue_0 -- 1375
						end -- 1375
						if searchType == "Font" then -- 1376
							local fontPath = Path(sPath, "Font") -- 1377
							if Content:exist(fontPath) then -- 1378
								local _list_1 = Content:getFiles(fontPath) -- 1379
								for _index_1 = 1, #_list_1 do -- 1379
									local f = _list_1[_index_1] -- 1379
									if _anon_func_4(f) then -- 1380
										if "." == f:sub(1, 1) then -- 1381
											goto _continue_1 -- 1381
										end -- 1381
										suggestions[#suggestions + 1] = { -- 1382
											Path:getName(f), -- 1382
											"font", -- 1382
											"field" -- 1382
										} -- 1382
									end -- 1380
									::_continue_1:: -- 1380
								end -- 1379
							end -- 1378
						end -- 1376
						local _list_1 = Content:getFiles(sPath) -- 1383
						for _index_1 = 1, #_list_1 do -- 1383
							local f = _list_1[_index_1] -- 1383
							if "Image" == searchType then -- 1384
								do -- 1385
									local _exp_0 = Path:getExt(f) -- 1385
									if "clip" == _exp_0 or "jpg" == _exp_0 or "png" == _exp_0 or "dds" == _exp_0 or "pvr" == _exp_0 or "ktx" == _exp_0 then -- 1385
										if "." == f:sub(1, 1) then -- 1386
											goto _continue_2 -- 1386
										end -- 1386
										suggestions[#suggestions + 1] = { -- 1387
											f, -- 1387
											"image", -- 1387
											"field" -- 1387
										} -- 1387
									end -- 1385
								end -- 1385
								goto _continue_2 -- 1388
							elseif "Font" == searchType then -- 1389
								do -- 1390
									local _exp_0 = Path:getExt(f) -- 1390
									if "ttf" == _exp_0 or "otf" == _exp_0 then -- 1390
										if "." == f:sub(1, 1) then -- 1391
											goto _continue_2 -- 1391
										end -- 1391
										suggestions[#suggestions + 1] = { -- 1392
											f, -- 1392
											"font", -- 1392
											"field" -- 1392
										} -- 1392
									end -- 1390
								end -- 1390
								goto _continue_2 -- 1393
							end -- 1384
							local _exp_0 = Path:getExt(f) -- 1394
							if "lua" == _exp_0 or "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 1394
								local name = Path:getName(f) -- 1395
								if "d" == Path:getExt(name) then -- 1396
									goto _continue_2 -- 1396
								end -- 1396
								if "." == name:sub(1, 1) then -- 1397
									goto _continue_2 -- 1397
								end -- 1397
								suggestions[#suggestions + 1] = { -- 1398
									name, -- 1398
									"module", -- 1398
									"field" -- 1398
								} -- 1398
							end -- 1394
							::_continue_2:: -- 1384
						end -- 1383
						local _list_2 = Content:getDirs(sPath) -- 1399
						for _index_1 = 1, #_list_2 do -- 1399
							local dir = _list_2[_index_1] -- 1399
							if "." == dir:sub(1, 1) then -- 1400
								goto _continue_3 -- 1400
							end -- 1400
							suggestions[#suggestions + 1] = { -- 1401
								dir, -- 1401
								"folder", -- 1401
								"variable" -- 1401
							} -- 1401
							::_continue_3:: -- 1400
						end -- 1399
						::_continue_0:: -- 1374
					end -- 1373
					if item == "" and not searchType then -- 1402
						local _list_1 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1403
						for _index_0 = 1, #_list_1 do -- 1403
							local _des_0 = _list_1[_index_0] -- 1403
							local name = _des_0[1] -- 1403
							suggestions[#suggestions + 1] = { -- 1404
								name, -- 1404
								"dora module", -- 1404
								"function" -- 1404
							} -- 1404
						end -- 1403
					end -- 1402
					if #suggestions > 0 then -- 1405
						do -- 1406
							local _accum_0 = { } -- 1406
							local _len_0 = 1 -- 1406
							for _, v in pairs(_anon_func_5(suggestions)) do -- 1406
								_accum_0[_len_0] = v -- 1406
								_len_0 = _len_0 + 1 -- 1406
							end -- 1406
							suggestions = _accum_0 -- 1406
						end -- 1406
						return { -- 1407
							success = true, -- 1407
							suggestions = suggestions -- 1407
						} -- 1407
					else -- 1409
						return { -- 1409
							success = false -- 1409
						} -- 1409
					end -- 1405
				until true -- 1350
				if "tl" == lang or "lua" == lang then -- 1411
					do -- 1412
						local isTIC80 = CheckTIC80Code(content) -- 1412
						if isTIC80 then -- 1412
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1413
						end -- 1412
					end -- 1412
					local suggestions = teal.completeAsync(content, line, row, searchPath) -- 1414
					if not line:match("[%.:]$") then -- 1415
						local checkSet -- 1416
						do -- 1416
							local _tbl_0 = { } -- 1416
							for _index_0 = 1, #suggestions do -- 1416
								local _des_0 = suggestions[_index_0] -- 1416
								local name = _des_0[1] -- 1416
								_tbl_0[name] = true -- 1416
							end -- 1416
							checkSet = _tbl_0 -- 1416
						end -- 1416
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1417
						for _index_0 = 1, #_list_0 do -- 1417
							local item = _list_0[_index_0] -- 1417
							if not checkSet[item[1]] then -- 1418
								suggestions[#suggestions + 1] = item -- 1418
							end -- 1418
						end -- 1417
						for _index_0 = 1, #luaKeywords do -- 1419
							local word = luaKeywords[_index_0] -- 1419
							suggestions[#suggestions + 1] = { -- 1420
								word, -- 1420
								"keyword", -- 1420
								"keyword" -- 1420
							} -- 1420
						end -- 1419
						if lang == "tl" then -- 1421
							for _index_0 = 1, #tealKeywords do -- 1422
								local word = tealKeywords[_index_0] -- 1422
								suggestions[#suggestions + 1] = { -- 1423
									word, -- 1423
									"keyword", -- 1423
									"keyword" -- 1423
								} -- 1423
							end -- 1422
						end -- 1421
					end -- 1415
					if #suggestions > 0 then -- 1424
						return { -- 1425
							success = true, -- 1425
							suggestions = suggestions -- 1425
						} -- 1425
					end -- 1424
				elseif "yue" == lang then -- 1426
					local suggestions = { } -- 1427
					local gotGlobals = false -- 1428
					do -- 1429
						local luaCodes, targetLine, targetRow = getCompiledYueLine(content, line, row, file, true) -- 1429
						if luaCodes then -- 1429
							gotGlobals = true -- 1430
							do -- 1431
								local chainOp = line:match("[^%w_]([%.\\])$") -- 1431
								if chainOp then -- 1431
									local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1432
									if not withVar then -- 1433
										return { -- 1433
											success = false -- 1433
										} -- 1433
									end -- 1433
									targetLine = tostring(withVar) .. tostring(chainOp == '\\' and ':' or '.') -- 1434
								elseif line:match("^([%.\\])$") then -- 1435
									return { -- 1436
										success = false -- 1436
									} -- 1436
								end -- 1431
							end -- 1431
							local _list_0 = teal.completeAsync(luaCodes, targetLine, targetRow, searchPath) -- 1437
							for _index_0 = 1, #_list_0 do -- 1437
								local item = _list_0[_index_0] -- 1437
								suggestions[#suggestions + 1] = item -- 1437
							end -- 1437
							if #suggestions == 0 then -- 1438
								local _list_1 = teal.completeAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1439
								for _index_0 = 1, #_list_1 do -- 1439
									local item = _list_1[_index_0] -- 1439
									suggestions[#suggestions + 1] = item -- 1439
								end -- 1439
							end -- 1438
						end -- 1429
					end -- 1429
					if not line:match("[%.:\\][%w_]+[%.\\]?$") and not line:match("[%.\\]$") then -- 1440
						local checkSet -- 1441
						do -- 1441
							local _tbl_0 = { } -- 1441
							for _index_0 = 1, #suggestions do -- 1441
								local _des_0 = suggestions[_index_0] -- 1441
								local name = _des_0[1] -- 1441
								_tbl_0[name] = true -- 1441
							end -- 1441
							checkSet = _tbl_0 -- 1441
						end -- 1441
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1442
						for _index_0 = 1, #_list_0 do -- 1442
							local item = _list_0[_index_0] -- 1442
							if not checkSet[item[1]] then -- 1443
								suggestions[#suggestions + 1] = item -- 1443
							end -- 1443
						end -- 1442
						if not gotGlobals then -- 1444
							local _list_1 = teal.completeAsync("", "x", 1, searchPath) -- 1445
							for _index_0 = 1, #_list_1 do -- 1445
								local item = _list_1[_index_0] -- 1445
								if not checkSet[item[1]] then -- 1446
									suggestions[#suggestions + 1] = item -- 1446
								end -- 1446
							end -- 1445
						end -- 1444
						for _index_0 = 1, #yueKeywords do -- 1447
							local word = yueKeywords[_index_0] -- 1447
							if not checkSet[word] then -- 1448
								suggestions[#suggestions + 1] = { -- 1449
									word, -- 1449
									"keyword", -- 1449
									"keyword" -- 1449
								} -- 1449
							end -- 1448
						end -- 1447
					end -- 1440
					if #suggestions > 0 then -- 1450
						return { -- 1451
							success = true, -- 1451
							suggestions = suggestions -- 1451
						} -- 1451
					end -- 1450
				elseif "xml" == lang then -- 1452
					local items = xml.complete(content) -- 1453
					if #items > 0 then -- 1454
						local suggestions -- 1455
						do -- 1455
							local _accum_0 = { } -- 1455
							local _len_0 = 1 -- 1455
							for _index_0 = 1, #items do -- 1455
								local _des_0 = items[_index_0] -- 1455
								local label, insertText = _des_0[1], _des_0[2] -- 1455
								_accum_0[_len_0] = { -- 1456
									label, -- 1456
									insertText, -- 1456
									"field" -- 1456
								} -- 1456
								_len_0 = _len_0 + 1 -- 1456
							end -- 1455
							suggestions = _accum_0 -- 1455
						end -- 1455
						return { -- 1457
							success = true, -- 1457
							suggestions = suggestions -- 1457
						} -- 1457
					end -- 1454
				end -- 1411
			end -- 1348
		end -- 1348
	end -- 1348
	return { -- 1347
		success = false -- 1347
	} -- 1347
end) -- 1347
local getUploadFilename -- 1459
getUploadFilename = function(req, multipartFilename) -- 1459
	local filename = req.params.name -- 1460
	if not (type(filename) == "string" and filename ~= "") then -- 1461
		filename = multipartFilename -- 1461
	end -- 1461
	if not (type(filename) == "string" and filename ~= "") then -- 1462
		return -- 1462
	end -- 1462
	if filename:sub(1, 1) == "/" or filename:sub(-1) == "/" or filename:find("//", 1, true) or filename:find("\\", 1, true) or filename:find(":", 1, true) or filename:find("\0", 1, true) then -- 1465
		return -- 1465
	end -- 1465
	local parts -- 1466
	do -- 1466
		local _accum_0 = { } -- 1466
		local _len_0 = 1 -- 1466
		for part in filename:gmatch("[^/]+") do -- 1466
			_accum_0[_len_0] = part -- 1466
			_len_0 = _len_0 + 1 -- 1466
		end -- 1466
		parts = _accum_0 -- 1466
	end -- 1466
	if #parts == 0 then -- 1467
		return -- 1467
	end -- 1467
	for _index_0 = 1, #parts do -- 1468
		local part = parts[_index_0] -- 1468
		if part == "." or part == ".." or part == "" then -- 1469
			return -- 1469
		end -- 1469
	end -- 1468
	return filename -- 1470
end -- 1459
HttpServer:upload("/upload", function(req, multipartFilename) -- 1474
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
				local filename = getUploadFilename(req, multipartFilename) -- 1476
				if filename then -- 1476
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1477
					if not Content:exist(uploadPath) then -- 1478
						Content:mkdir(uploadPath) -- 1479
					end -- 1478
					local targetPath = Path(uploadPath, filename) -- 1480
					Content:mkdir(Path:getPath(targetPath)) -- 1481
					return targetPath -- 1482
				end -- 1476
			end -- 1475
		end -- 1475
	end -- 1475
	return nil -- 1474
end, function(req, file) -- 1483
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
				path = Path(Content.writablePath, path) -- 1485
				if Content:exist(path) then -- 1486
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1487
					local targetPath = Path(path, Path:getRelative(file, uploadPath)) -- 1488
					Content:mkdir(Path:getPath(targetPath)) -- 1489
					if Content:move(file, targetPath) then -- 1490
						return true -- 1491
					end -- 1490
				end -- 1486
			end -- 1484
		end -- 1484
	end -- 1484
	return false -- 1483
end) -- 1472
HttpServer:post("/list", function(req) -- 1494
	do -- 1495
		local _type_0 = type(req) -- 1495
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1495
		if _tab_0 then -- 1495
			local path -- 1495
			do -- 1495
				local _obj_0 = req.body -- 1495
				local _type_1 = type(_obj_0) -- 1495
				if "table" == _type_1 or "userdata" == _type_1 then -- 1495
					path = _obj_0.path -- 1495
				end -- 1495
			end -- 1495
			if path ~= nil then -- 1495
				if Content:exist(path) then -- 1496
					local files = { } -- 1497
					local visitAssets -- 1498
					visitAssets = function(path, folder) -- 1498
						local dirs = Content:getDirs(path) -- 1499
						for _index_0 = 1, #dirs do -- 1500
							local dir = dirs[_index_0] -- 1500
							if dir:match("^%.") or dir == "node_modules" then -- 1501
								goto _continue_0 -- 1501
							end -- 1501
							local current -- 1502
							if folder == "" then -- 1502
								current = dir -- 1503
							else -- 1505
								current = Path(folder, dir) -- 1505
							end -- 1502
							files[#files + 1] = current -- 1506
							visitAssets(Path(path, dir), current) -- 1507
							::_continue_0:: -- 1501
						end -- 1500
						local fs = Content:getFiles(path) -- 1508
						for _index_0 = 1, #fs do -- 1509
							local f = fs[_index_0] -- 1509
							if (".DS_Store" == f) then -- 1510
								goto _continue_1 -- 1511
							end -- 1510
							if folder == "" then -- 1512
								files[#files + 1] = f -- 1513
							else -- 1515
								files[#files + 1] = Path(folder, f) -- 1515
							end -- 1512
							::_continue_1:: -- 1510
						end -- 1509
					end -- 1498
					visitAssets(path, "") -- 1516
					if #files == 0 then -- 1517
						files = nil -- 1517
					end -- 1517
					return { -- 1518
						success = true, -- 1518
						files = files -- 1518
					} -- 1518
				end -- 1496
			end -- 1495
		end -- 1495
	end -- 1495
	return { -- 1494
		success = false -- 1494
	} -- 1494
end) -- 1494
local updater = require("Tools.SelfUpdater.Service") -- 1521
HttpServer:post("/engine-update/state", function() -- 1522
	return require("Script.Dev.Entry").getUpdateState() -- 1522
end) -- 1522
HttpServer:post("/engine-update/check", function(req) -- 1523
	local source = req.body and req.body.source -- 1524
	if not (source == nil or ("AtomGit" == source or "GitHub" == source)) then -- 1525
		return { -- 1525
			success = false -- 1525
		} -- 1525
	end -- 1525
	return { -- 1526
		success = require("Script.Dev.Entry").checkForUpdates(true, source) -- 1526
	} -- 1526
end) -- 1523
HttpServer:post("/engine-update/download", function(req) -- 1527
	local target = req.body and req.body.platform -- 1528
	if target ~= nil then -- 1529
		if not (("windows-x64" == target or "windows-x64-opengl" == target or "windows-x64-msi" == target or "windows-x64-opengl-msi" == target)) then -- 1530
			return { -- 1530
				success = false -- 1530
			} -- 1530
		end -- 1530
	end -- 1529
	return { -- 1531
		success = updater.downloadUpdate(target) -- 1531
	} -- 1531
end) -- 1527
HttpServer:post("/engine-update/cancel", function() -- 1532
	return { -- 1532
		success = updater.cancelOperation() -- 1532
	} -- 1532
end) -- 1532
HttpServer:post("/engine-update/discard", function() -- 1533
	return { -- 1533
		success = updater.discardPrepared() -- 1533
	} -- 1533
end) -- 1533
HttpServer:post("/engine-update/ignore", function() -- 1534
	return { -- 1534
		success = updater.ignoreUpdate() -- 1534
	} -- 1534
end) -- 1534
HttpServer:post("/engine-update/install", function(req) -- 1535
	return { -- 1535
		success = updater.installUpdate(req.body and req.body.confirmed == true) -- 1535
	} -- 1535
end) -- 1535
HttpServer:post("/info", function(req) -- 1537
	local Entry = require("Script.Dev.Entry") -- 1538
	local config = Entry.getConfig() -- 1539
	do -- 1540
		local _type_0 = type(req) -- 1540
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1540
		if _tab_0 then -- 1540
			local webIDETourCompleted -- 1540
			do -- 1540
				local _obj_0 = req.body -- 1540
				local _type_1 = type(_obj_0) -- 1540
				if "table" == _type_1 or "userdata" == _type_1 then -- 1540
					webIDETourCompleted = _obj_0.webIDETourCompleted -- 1540
				end -- 1540
			end -- 1540
			if webIDETourCompleted ~= nil then -- 1540
				config.webIDETourCompleted = webIDETourCompleted == true -- 1541
			end -- 1540
		end -- 1540
	end -- 1540
	local webProfiler, drawerWidth, webIDETourCompleted = config.webProfiler, config.drawerWidth, config.webIDETourCompleted -- 1542
	local engineDev = Entry.getEngineDev() -- 1543
	Entry.connectWebIDE(req.body and req.body.embedded == true) -- 1544
	return { -- 1546
		platform = App.platform, -- 1546
		locale = App.locale, -- 1547
		version = App.version, -- 1548
		debugging = App.debugging, -- 1548
		localAccess = req.localAccess == true, -- 1548
		engineDev = engineDev, -- 1549
		webProfiler = webProfiler, -- 1550
		drawerWidth = drawerWidth, -- 1551
		webIDETourCompleted = webIDETourCompleted == true -- 1552
	} -- 1545
end) -- 1537
HttpServer:post("/workspace", function(req) -- 1554
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1555
		return { -- 1555
			success = false, -- 1555
			code = "UNSUPPORTED_PLATFORM" -- 1555
		} -- 1555
	end -- 1555
	local Entry = require("Script.Dev.Entry") -- 1556
	do -- 1557
		local _type_0 = type(req) -- 1557
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1557
		if _tab_0 then -- 1557
			local action -- 1557
			do -- 1557
				local _obj_0 = req.body -- 1557
				local _type_1 = type(_obj_0) -- 1557
				if "table" == _type_1 or "userdata" == _type_1 then -- 1557
					action = _obj_0.action -- 1557
				end -- 1557
			end -- 1557
			local requestId -- 1557
			do -- 1557
				local _obj_0 = req.body -- 1557
				local _type_1 = type(_obj_0) -- 1557
				if "table" == _type_1 or "userdata" == _type_1 then -- 1557
					requestId = _obj_0.requestId -- 1557
				end -- 1557
			end -- 1557
			if action ~= nil and requestId ~= nil then -- 1557
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1558
					return invalidArguments -- 1558
				end -- 1558
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1560
				thread(function() -- 1562
					sleep() -- 1563
					local finish -- 1564
					finish = function(result) -- 1564
						result.name = "WorkspaceResult" -- 1565
						result.requestId = requestId -- 1566
						return emit("AppWS", "Send", json.encode(result)) -- 1567
					end -- 1564
					if action == "choose" then -- 1568
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1569
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1570
						return finish({ -- 1571
							success = false, -- 1571
							code = "WEB_IDE_CONNECTED" -- 1571
						}) -- 1571
					else -- 1573
						Entry.setWorkspace(Content.appPath) -- 1573
						return finish({ -- 1574
							success = true -- 1574
						}) -- 1574
					end -- 1568
				end) -- 1562
				return { -- 1575
					success = true -- 1575
				} -- 1575
			end -- 1557
		end -- 1557
	end -- 1557
	return invalidArguments -- 1554
end) -- 1554
local ensureLLMConfigTable -- 1577
ensureLLMConfigTable = function() -- 1577
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1578
	if columns and #columns > 0 then -- 1579
		local expected = { -- 1581
			id = true, -- 1581
			name = true, -- 1582
			url = true, -- 1583
			model = true, -- 1584
			api_key = true, -- 1585
			context_window = true, -- 1586
			temperature = true, -- 1587
			max_tokens = true, -- 1588
			reasoning_effort = true, -- 1589
			custom_options = true, -- 1590
			supports_function_calling = true, -- 1591
			active = true, -- 1592
			created_at = true, -- 1593
			updated_at = true -- 1594
		} -- 1580
		local existing = { } -- 1596
		local valid = true -- 1597
		for _index_0 = 1, #columns do -- 1598
			local row = columns[_index_0] -- 1598
			local columnName = tostring(row[2]) -- 1599
			existing[columnName] = true -- 1600
			if not expected[columnName] then -- 1601
				valid = false -- 1602
				break -- 1603
			end -- 1601
		end -- 1598
		if valid then -- 1604
			if not existing.context_window then -- 1605
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1606
			end -- 1605
			if not existing.temperature then -- 1607
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1608
			end -- 1607
			if not existing.max_tokens then -- 1609
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1610
			end -- 1609
			if not existing.reasoning_effort then -- 1611
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1612
			end -- 1611
			if not existing.custom_options then -- 1613
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1614
			end -- 1613
		else -- 1616
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1616
		end -- 1604
	end -- 1579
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
	]]) -- 1617
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1636
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1637
end -- 1577
local normalizeContextWindow -- 1639
normalizeContextWindow = function(value) -- 1639
	local contextWindow = tonumber(value) -- 1640
	if contextWindow == nil or contextWindow < 64000 then -- 1641
		return 64000 -- 1642
	end -- 1641
	return math.max(64000, math.floor(contextWindow)) -- 1643
end -- 1639
local normalizeTemperature -- 1645
normalizeTemperature = function(value) -- 1645
	local temperature = tonumber(value) -- 1646
	if temperature == nil then -- 1647
		return 0.1 -- 1648
	end -- 1647
	return math.max(0, math.min(2, temperature)) -- 1649
end -- 1645
local normalizeMaxTokens -- 1651
normalizeMaxTokens = function(value) -- 1651
	local maxTokens = tonumber(value) -- 1652
	if maxTokens == nil or maxTokens < 1 then -- 1653
		return 64000 -- 1654
	end -- 1653
	return math.max(1, math.floor(maxTokens)) -- 1655
end -- 1651
local normalizeReasoningEffort -- 1657
normalizeReasoningEffort = function(value) -- 1657
	if value == nil then -- 1658
		return "" -- 1659
	end -- 1658
	local effort = tostring(value) -- 1660
	return effort:match("^%s*(.-)%s*$") or "" -- 1661
end -- 1657
local normalizeCustomOptions -- 1663
normalizeCustomOptions = function(value) -- 1663
	if value == nil then -- 1664
		return "" -- 1665
	end -- 1664
	local options = tostring(value) -- 1666
	options = options:match("^%s*(.-)%s*$") or "" -- 1667
	return options -- 1668
end -- 1663
local validateCustomOptions -- 1670
validateCustomOptions = function(value) -- 1670
	local options = normalizeCustomOptions(value) -- 1671
	if options == "" then -- 1672
		return true -- 1672
	end -- 1672
	if not options:match("^%s*{") then -- 1673
		return false -- 1673
	end -- 1673
	local decoded = json.decode(options) -- 1674
	return type(decoded) == "table" -- 1675
end -- 1670
HttpServer:post("/llm/list", function() -- 1677
	ensureLLMConfigTable() -- 1678
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1679
	local items -- 1683
	if rows and #rows > 0 then -- 1683
		local _accum_0 = { } -- 1684
		local _len_0 = 1 -- 1684
		for _index_0 = 1, #rows do -- 1684
			local _des_0 = rows[_index_0] -- 1684
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1684
			_accum_0[_len_0] = { -- 1685
				id = id, -- 1685
				name = name, -- 1685
				url = url, -- 1685
				model = model, -- 1685
				key = key, -- 1685
				contextWindow = normalizeContextWindow(contextWindow), -- 1685
				temperature = normalizeTemperature(temperature), -- 1685
				maxTokens = normalizeMaxTokens(maxTokens), -- 1685
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1685
				customOptions = normalizeCustomOptions(customOptions) -- 1685
			} -- 1685
			_len_0 = _len_0 + 1 -- 1685
		end -- 1684
		items = _accum_0 -- 1683
	end -- 1683
	return { -- 1686
		success = true, -- 1686
		items = items -- 1686
	} -- 1686
end) -- 1677
HttpServer:post("/llm/create", function(req) -- 1688
	ensureLLMConfigTable() -- 1689
	do -- 1690
		local _type_0 = type(req) -- 1690
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1690
		if _tab_0 then -- 1690
			local body = req.body -- 1690
			if body ~= nil then -- 1690
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1691
				local now = os.time() -- 1692
				if name == nil or url == nil or model == nil or key == nil then -- 1693
					return invalidArguments -- 1694
				end -- 1693
				local names = require("Agent.Config.LLMConfigNames") -- 1695
				name = names.normalizeLLMConfigName(name) -- 1696
				if not name then -- 1697
					return { -- 1697
						success = false, -- 1697
						code = "INVALID_LLM_CONFIG_NAME", -- 1697
						message = "LLM configuration name must be a non-empty string" -- 1697
					} -- 1697
				end -- 1697
				local nameCheck = names.checkLLMConfigName(name) -- 1698
				if not nameCheck.success then -- 1699
					return nameCheck -- 1699
				end -- 1699
				contextWindow = normalizeContextWindow(contextWindow) -- 1700
				temperature = normalizeTemperature(temperature) -- 1701
				maxTokens = normalizeMaxTokens(maxTokens) -- 1702
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1703
				customOptions = normalizeCustomOptions(customOptions) -- 1704
				if not validateCustomOptions(customOptions) then -- 1705
					return { -- 1705
						success = false, -- 1705
						message = "customOptions must be a JSON object" -- 1705
					} -- 1705
				end -- 1705
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1712
					tostring(name), -- 1712
					tostring(url), -- 1713
					tostring(model), -- 1714
					tostring(key), -- 1715
					contextWindow, -- 1716
					temperature, -- 1717
					maxTokens, -- 1718
					reasoningEffort, -- 1719
					customOptions, -- 1720
					1, -- 1721
					now, -- 1722
					now -- 1723
				}) -- 1706
				if affected < 0 then -- 1725
					nameCheck = names.checkLLMConfigName(name) -- 1726
					if not nameCheck.success then -- 1727
						return nameCheck -- 1727
					end -- 1727
				end -- 1725
				return { -- 1728
					success = affected > 0 -- 1728
				} -- 1728
			end -- 1690
		end -- 1690
	end -- 1690
	return invalidArguments -- 1688
end) -- 1688
HttpServer:post("/llm/update", function(req) -- 1730
	ensureLLMConfigTable() -- 1731
	do -- 1732
		local _type_0 = type(req) -- 1732
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1732
		if _tab_0 then -- 1732
			local body = req.body -- 1732
			if body ~= nil then -- 1732
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1733
				local now = os.time() -- 1734
				id = tonumber(id) -- 1735
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1736
					return invalidArguments -- 1736
				end -- 1736
				local names = require("Agent.Config.LLMConfigNames") -- 1737
				name = names.normalizeLLMConfigName(name) -- 1738
				if not name then -- 1739
					return { -- 1739
						success = false, -- 1739
						code = "INVALID_LLM_CONFIG_NAME", -- 1739
						message = "LLM configuration name must be a non-empty string" -- 1739
					} -- 1739
				end -- 1739
				local nameCheck = names.checkLLMConfigName(name, id) -- 1740
				if not nameCheck.success then -- 1741
					return nameCheck -- 1741
				end -- 1741
				contextWindow = normalizeContextWindow(contextWindow) -- 1742
				temperature = normalizeTemperature(temperature) -- 1743
				maxTokens = normalizeMaxTokens(maxTokens) -- 1744
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1745
				customOptions = normalizeCustomOptions(customOptions) -- 1746
				if not validateCustomOptions(customOptions) then -- 1747
					return { -- 1747
						success = false, -- 1747
						message = "customOptions must be a JSON object" -- 1747
					} -- 1747
				end -- 1747
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1752
					tostring(name), -- 1752
					tostring(url), -- 1753
					tostring(model), -- 1754
					tostring(key), -- 1755
					contextWindow, -- 1756
					temperature, -- 1757
					maxTokens, -- 1758
					reasoningEffort, -- 1759
					customOptions, -- 1760
					now, -- 1761
					id -- 1762
				}) -- 1748
				if affected < 0 then -- 1764
					nameCheck = names.checkLLMConfigName(name, id) -- 1765
					if not nameCheck.success then -- 1766
						return nameCheck -- 1766
					end -- 1766
				end -- 1764
				return { -- 1767
					success = affected > 0 -- 1767
				} -- 1767
			end -- 1732
		end -- 1732
	end -- 1732
	return invalidArguments -- 1730
end) -- 1730
HttpServer:post("/llm/delete", function(req) -- 1769
	ensureLLMConfigTable() -- 1770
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
				id = tonumber(id) -- 1772
				if id == nil then -- 1773
					return invalidArguments -- 1773
				end -- 1773
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1774
					id -- 1774
				}) -- 1774
				return { -- 1775
					success = affected >= 0 -- 1775
				} -- 1775
			end -- 1771
		end -- 1771
	end -- 1771
	return invalidArguments -- 1769
end) -- 1769
HttpServer:post("/local-agent/list", function() -- 1777
	return { -- 1778
		success = true, -- 1778
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1778
		items = AgentLocalAgent.listConfigs() -- 1778
	} -- 1778
end) -- 1777
HttpServer:post("/local-agent/save", function(req) -- 1780
	do -- 1781
		local _type_0 = type(req) -- 1781
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1781
		if _tab_0 then -- 1781
			local body = req.body -- 1781
			if body ~= nil then -- 1781
				return AgentLocalAgent.saveConfig(body) -- 1782
			end -- 1781
		end -- 1781
	end -- 1781
	return invalidArguments -- 1780
end) -- 1780
HttpServer:post("/local-agent/delete", function(req) -- 1784
	do -- 1785
		local _type_0 = type(req) -- 1785
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1785
		if _tab_0 then -- 1785
			local id -- 1785
			do -- 1785
				local _obj_0 = req.body -- 1785
				local _type_1 = type(_obj_0) -- 1785
				if "table" == _type_1 or "userdata" == _type_1 then -- 1785
					id = _obj_0.id -- 1785
				end -- 1785
			end -- 1785
			if id ~= nil then -- 1785
				return AgentLocalAgent.deleteConfig(id) -- 1786
			end -- 1785
		end -- 1785
	end -- 1785
	return invalidArguments -- 1784
end) -- 1784
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1788
	do -- 1789
		local _type_0 = type(req) -- 1789
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1789
		if _tab_0 then -- 1789
			local id -- 1789
			do -- 1789
				local _obj_0 = req.body -- 1789
				local _type_1 = type(_obj_0) -- 1789
				if "table" == _type_1 or "userdata" == _type_1 then -- 1789
					id = _obj_0.id -- 1789
				end -- 1789
			end -- 1789
			if id ~= nil then -- 1789
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1790
			end -- 1789
		end -- 1789
	end -- 1789
	return invalidArguments -- 1788
end) -- 1788
HttpServer:post("/stat", function(req) -- 1792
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
			if path ~= nil then -- 1793
				if not Content:exist(path) then -- 1794
					return { -- 1795
						success = false, -- 1795
						message = "target not existed" -- 1795
					} -- 1795
				end -- 1794
				if Content:isdir(path) then -- 1796
					return { -- 1797
						success = false, -- 1797
						message = "failed to stat a directory" -- 1797
					} -- 1797
				end -- 1796
				local size, isBinary = Content:getAttr(path) -- 1798
				if size then -- 1798
					return { -- 1799
						success = true, -- 1799
						size = size, -- 1799
						isBinary = isBinary -- 1799
					} -- 1799
				end -- 1798
			end -- 1793
		end -- 1793
	end -- 1793
	return { -- 1792
		success = false, -- 1792
		message = "failed to stat" -- 1792
	} -- 1792
end) -- 1792
HttpServer:post("/new", function(req) -- 1801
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
			local content -- 1802
			do -- 1802
				local _obj_0 = req.body -- 1802
				local _type_1 = type(_obj_0) -- 1802
				if "table" == _type_1 or "userdata" == _type_1 then -- 1802
					content = _obj_0.content -- 1802
				end -- 1802
			end -- 1802
			local folder -- 1802
			do -- 1802
				local _obj_0 = req.body -- 1802
				local _type_1 = type(_obj_0) -- 1802
				if "table" == _type_1 or "userdata" == _type_1 then -- 1802
					folder = _obj_0.folder -- 1802
				end -- 1802
			end -- 1802
			if path ~= nil and content ~= nil and folder ~= nil then -- 1802
				if Content:exist(path) then -- 1803
					return { -- 1804
						success = false, -- 1804
						message = "TargetExisted" -- 1804
					} -- 1804
				end -- 1803
				local parent = Path:getPath(path) -- 1805
				local files = Content:getFiles(parent) -- 1806
				if folder then -- 1807
					local name = Path:getFilename(path):lower() -- 1808
					for _index_0 = 1, #files do -- 1809
						local file = files[_index_0] -- 1809
						if name == Path:getFilename(file):lower() then -- 1810
							return { -- 1811
								success = false, -- 1811
								message = "TargetExisted" -- 1811
							} -- 1811
						end -- 1810
					end -- 1809
					if Content:mkdir(path) then -- 1812
						return { -- 1813
							success = true -- 1813
						} -- 1813
					end -- 1812
				else -- 1815
					local name = Path:getName(path):lower() -- 1815
					local targetExt = Path:getExt(path) -- 1816
					for _index_0 = 1, #files do -- 1817
						local file = files[_index_0] -- 1817
						if name == Path:getName(file):lower() then -- 1818
							local ext = Path:getExt(file) -- 1819
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1820
								goto _continue_0 -- 1821
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1822
								goto _continue_0 -- 1823
							end -- 1820
							return { -- 1824
								success = false, -- 1824
								message = "SourceExisted" -- 1824
							} -- 1824
						end -- 1818
						::_continue_0:: -- 1818
					end -- 1817
					if Content:save(path, content) then -- 1825
						return { -- 1826
							success = true -- 1826
						} -- 1826
					end -- 1825
				end -- 1807
			end -- 1802
		end -- 1802
	end -- 1802
	return { -- 1801
		success = false, -- 1801
		message = "Failed" -- 1801
	} -- 1801
end) -- 1801
local deleteAsset -- 1828
deleteAsset = function(path) -- 1828
	if not Content:exist(path) then -- 1829
		return false -- 1829
	end -- 1829
	local projectRoot -- 1830
	if Content:isdir(path) and isProjectRootDir(path) then -- 1830
		projectRoot = path -- 1830
	else -- 1830
		projectRoot = nil -- 1830
	end -- 1830
	local parent = Path:getPath(path) -- 1831
	local files = Content:getFiles(parent) -- 1832
	local name = Path:getName(path):lower() -- 1833
	local ext = Path:getExt(path) -- 1834
	for _index_0 = 1, #files do -- 1835
		local file = files[_index_0] -- 1835
		if name == Path:getName(file):lower() then -- 1836
			local _exp_0 = Path:getExt(file) -- 1837
			if "tl" == _exp_0 then -- 1837
				if ("vs" == ext) then -- 1837
					Content:remove(Path(parent, file)) -- 1838
				end -- 1837
			elseif "lua" == _exp_0 then -- 1839
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1839
					Content:remove(Path(parent, file)) -- 1840
				end -- 1839
			end -- 1837
		end -- 1836
	end -- 1835
	if Content:remove(path) then -- 1841
		if projectRoot then -- 1842
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1843
		end -- 1842
		return true -- 1844
	end -- 1841
	return false -- 1845
end -- 1828
local moveAsset -- 1847
moveAsset = function(old, new) -- 1847
	if not (Content:exist(old) and not Content:exist(new)) then -- 1848
		return false -- 1848
	end -- 1848
	local renamedDir = Content:isdir(old) -- 1849
	local parent = Path:getPath(new) -- 1850
	local files = Content:getFiles(parent) -- 1851
	if renamedDir then -- 1852
		local name = Path:getFilename(new):lower() -- 1853
		for _index_0 = 1, #files do -- 1854
			local file = files[_index_0] -- 1854
			if name == Path:getFilename(file):lower() then -- 1855
				return false -- 1856
			end -- 1855
		end -- 1854
	else -- 1858
		local name = Path:getName(new):lower() -- 1858
		local ext = Path:getExt(new) -- 1859
		for _index_0 = 1, #files do -- 1860
			local file = files[_index_0] -- 1860
			if name == Path:getName(file):lower() then -- 1861
				local fileExt = Path:getExt(file) -- 1862
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1863
					goto _continue_0 -- 1864
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1865
					goto _continue_0 -- 1866
				end -- 1863
				return false -- 1867
			end -- 1861
			::_continue_0:: -- 1861
		end -- 1860
	end -- 1852
	if not Content:move(old, new) then -- 1868
		return false -- 1868
	end -- 1868
	if renamedDir then -- 1869
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1870
	end -- 1869
	local newParent = Path:getPath(new) -- 1871
	parent = Path:getPath(old) -- 1872
	files = Content:getFiles(parent) -- 1873
	local newName = Path:getName(new) -- 1874
	local oldName = Path:getName(old) -- 1875
	local name = oldName:lower() -- 1876
	local ext = Path:getExt(old) -- 1877
	for _index_0 = 1, #files do -- 1878
		local file = files[_index_0] -- 1878
		if name == Path:getName(file):lower() then -- 1879
			local _exp_0 = Path:getExt(file) -- 1880
			if "tl" == _exp_0 then -- 1880
				if ("vs" == ext) then -- 1880
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1881
				end -- 1880
			elseif "lua" == _exp_0 then -- 1882
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1882
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1883
				end -- 1882
			end -- 1880
		end -- 1879
	end -- 1878
	return true -- 1884
end -- 1847
HttpServer:post("/delete", function(req) -- 1886
	do -- 1887
		local _type_0 = type(req) -- 1887
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1887
		if _tab_0 then -- 1887
			local path -- 1887
			do -- 1887
				local _obj_0 = req.body -- 1887
				local _type_1 = type(_obj_0) -- 1887
				if "table" == _type_1 or "userdata" == _type_1 then -- 1887
					path = _obj_0.path -- 1887
				end -- 1887
			end -- 1887
			if path ~= nil then -- 1887
				if isIDEWebViewProfilePath(path, true) then -- 1888
					return { -- 1888
						success = false, -- 1888
						message = "Cannot delete the IDE WebView2 data directory" -- 1888
					} -- 1888
				end -- 1888
				if deleteAsset(path) then -- 1889
					return { -- 1889
						success = true -- 1889
					} -- 1889
				end -- 1889
			end -- 1887
		end -- 1887
	end -- 1887
	return { -- 1886
		success = false -- 1886
	} -- 1886
end) -- 1886
HttpServer:post("/rename", function(req) -- 1891
	do -- 1892
		local _type_0 = type(req) -- 1892
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1892
		if _tab_0 then -- 1892
			local old -- 1892
			do -- 1892
				local _obj_0 = req.body -- 1892
				local _type_1 = type(_obj_0) -- 1892
				if "table" == _type_1 or "userdata" == _type_1 then -- 1892
					old = _obj_0.old -- 1892
				end -- 1892
			end -- 1892
			local new -- 1892
			do -- 1892
				local _obj_0 = req.body -- 1892
				local _type_1 = type(_obj_0) -- 1892
				if "table" == _type_1 or "userdata" == _type_1 then -- 1892
					new = _obj_0.new -- 1892
				end -- 1892
			end -- 1892
			if old ~= nil and new ~= nil then -- 1892
				if moveAsset(old, new) then -- 1893
					return { -- 1893
						success = true -- 1893
					} -- 1893
				end -- 1893
			end -- 1892
		end -- 1892
	end -- 1892
	return { -- 1891
		success = false -- 1891
	} -- 1891
end) -- 1891
local normalizeAssetPaths -- 1895
normalizeAssetPaths = function(paths) -- 1895
	if not (type(paths) == "table") then -- 1896
		return nil -- 1896
	end -- 1896
	local unique = { } -- 1897
	local candidates = { } -- 1898
	for _index_0 = 1, #paths do -- 1899
		local path = paths[_index_0] -- 1899
		if not (type(path) == "string") then -- 1900
			return nil -- 1900
		end -- 1900
		local relative = relativeToRoot(path, Content.writablePath) -- 1901
		if relative == nil or relative == "" or not Content:exist(path) then -- 1902
			return nil -- 1902
		end -- 1902
		if not unique[path] then -- 1903
			unique[path] = true -- 1904
			candidates[#candidates + 1] = path -- 1905
		end -- 1903
	end -- 1899
	table.sort(candidates, function(a, b) -- 1906
		return #a < #b -- 1906
	end) -- 1906
	local result = { } -- 1907
	for _index_0 = 1, #candidates do -- 1908
		local path = candidates[_index_0] -- 1908
		local contained = false -- 1909
		for _index_1 = 1, #result do -- 1910
			local parent = result[_index_1] -- 1910
			if relativeToRoot(path, parent) ~= nil then -- 1911
				contained = true -- 1912
				break -- 1913
			end -- 1911
		end -- 1910
		if not contained then -- 1914
			result[#result + 1] = path -- 1914
		end -- 1914
	end -- 1908
	return result -- 1915
end -- 1895
HttpServer:postSchedule("/assets/batch", function(req) -- 1917
	do -- 1918
		local _type_0 = type(req) -- 1918
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1918
		if _tab_0 then -- 1918
			local operation -- 1918
			do -- 1918
				local _obj_0 = req.body -- 1918
				local _type_1 = type(_obj_0) -- 1918
				if "table" == _type_1 or "userdata" == _type_1 then -- 1918
					operation = _obj_0.operation -- 1918
				end -- 1918
			end -- 1918
			local sources -- 1918
			do -- 1918
				local _obj_0 = req.body -- 1918
				local _type_1 = type(_obj_0) -- 1918
				if "table" == _type_1 or "userdata" == _type_1 then -- 1918
					sources = _obj_0.sources -- 1918
				end -- 1918
			end -- 1918
			if operation ~= nil and sources ~= nil then -- 1918
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1919
					return { -- 1919
						success = false, -- 1919
						message = "invalid operation" -- 1919
					} -- 1919
				end -- 1919
				sources = normalizeAssetPaths(sources) -- 1920
				if not (sources and #sources > 0) then -- 1921
					return { -- 1921
						success = false, -- 1921
						message = "invalid sources" -- 1921
					} -- 1921
				end -- 1921
				if operation == "delete" then -- 1922
					for _index_0 = 1, #sources do -- 1923
						local source = sources[_index_0] -- 1923
						if isIDEWebViewProfilePath(source, true) then -- 1924
							return { -- 1924
								success = false, -- 1924
								message = "Cannot delete the IDE WebView2 data directory" -- 1924
							} -- 1924
						end -- 1924
					end -- 1923
				end -- 1922
				local target = req.body.target -- 1925
				local destinations = { } -- 1926
				if operation ~= "delete" then -- 1927
					if not (type(target) == "string") then -- 1928
						return { -- 1928
							success = false, -- 1928
							message = "invalid target" -- 1928
						} -- 1928
					end -- 1928
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1929
					if targetRelative == nil then -- 1930
						return { -- 1930
							success = false, -- 1930
							message = "invalid target" -- 1930
						} -- 1930
					end -- 1930
					if not (Content:exist(target) and Content:isdir(target)) then -- 1931
						return { -- 1931
							success = false, -- 1931
							message = "invalid target" -- 1931
						} -- 1931
					end -- 1931
					for _index_0 = 1, #sources do -- 1932
						local source = sources[_index_0] -- 1932
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1933
							return { -- 1934
								success = false, -- 1934
								message = "target inside source" -- 1934
							} -- 1934
						end -- 1933
						local destination = Path(target, Path:getFilename(source)) -- 1935
						if Content:exist(destination) then -- 1936
							return { -- 1936
								success = false, -- 1936
								message = "target existed" -- 1936
							} -- 1936
						end -- 1936
						if destinations[destination] then -- 1937
							return { -- 1937
								success = false, -- 1937
								message = "duplicate target" -- 1937
							} -- 1937
						end -- 1937
						destinations[destination] = true -- 1938
					end -- 1932
				end -- 1927
				local changes = { } -- 1939
				local affectedSet = { } -- 1940
				local affectedDirectories = { } -- 1941
				local addAffected -- 1942
				addAffected = function(dir) -- 1942
					if affectedSet[dir] then -- 1943
						return -- 1943
					end -- 1943
					affectedSet[dir] = true -- 1944
					affectedDirectories[#affectedDirectories + 1] = dir -- 1945
				end -- 1942
				if operation ~= "delete" then -- 1946
					addAffected(target) -- 1946
				end -- 1946
				for _index_0 = 1, #sources do -- 1947
					local source = sources[_index_0] -- 1947
					addAffected(Path:getPath(source)) -- 1948
					if operation == "delete" then -- 1949
						if not deleteAsset(source) then -- 1950
							return { -- 1950
								success = false, -- 1950
								message = "delete failed", -- 1950
								changes = changes, -- 1950
								affectedDirectories = affectedDirectories -- 1950
							} -- 1950
						end -- 1950
						changes[#changes + 1] = { -- 1951
							old = source -- 1951
						} -- 1951
					else -- 1953
						local destination = Path(target, Path:getFilename(source)) -- 1953
						local ok -- 1954
						if operation == "copy" then -- 1954
							ok = Content:copyAsync(source, destination) -- 1955
						else -- 1957
							ok = moveAsset(source, destination) -- 1957
						end -- 1954
						if not ok then -- 1958
							return { -- 1958
								success = false, -- 1958
								message = operation .. " failed", -- 1958
								changes = changes, -- 1958
								affectedDirectories = affectedDirectories -- 1958
							} -- 1958
						end -- 1958
						changes[#changes + 1] = { -- 1959
							old = source, -- 1959
							new = destination -- 1959
						} -- 1959
					end -- 1949
				end -- 1947
				return { -- 1960
					success = true, -- 1960
					changes = changes, -- 1960
					affectedDirectories = affectedDirectories -- 1960
				} -- 1960
			end -- 1918
		end -- 1918
	end -- 1918
	return { -- 1917
		success = false, -- 1917
		message = "invalid request" -- 1917
	} -- 1917
end) -- 1917
local projectFallbackPaths -- 1962
projectFallbackPaths = function(projectRoot, projFile) -- 1962
	local paths, seen = { }, { } -- 1963
	local add -- 1964
	add = function(dir) -- 1964
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1965
			seen[dir] = true -- 1966
			paths[#paths + 1] = dir -- 1967
		end -- 1965
	end -- 1964
	local addRoot -- 1968
	addRoot = function(root) -- 1968
		local roots = GetProjectSearchPaths(root) -- 1969
		for index = #roots, 1, -1 do -- 1970
			add(roots[index]) -- 1971
		end -- 1970
	end -- 1968
	addRoot(projectRoot) -- 1972
	if projFile and projFile ~= "" then -- 1973
		local projDir = getProjectDirFromFile(projFile) -- 1974
		if projDir then -- 1974
			addRoot(projDir) -- 1975
		else -- 1977
			add(Path:getPath(projFile)) -- 1977
		end -- 1974
	end -- 1973
	return paths -- 1978
end -- 1962
local withProjectSearchPaths -- 1980
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1980
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1981
	if not (#fallbackPaths > 0) then -- 1982
		return fn() -- 1982
	end -- 1982
	local searchPaths = Content.searchPaths -- 1983
	for _index_0 = 1, #fallbackPaths do -- 1984
		local dir = fallbackPaths[_index_0] -- 1984
		Content:addSearchPath(dir) -- 1984
	end -- 1984
	local _ <close> = setmetatable({ }, { -- 1985
		__close = function() -- 1985
			Content.searchPaths = searchPaths -- 1985
		end -- 1985
	}) -- 1985
	return fn() -- 1986
end -- 1980
HttpServer:post("/exist", function(req) -- 1987
	do -- 1988
		local _type_0 = type(req) -- 1988
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1988
		if _tab_0 then -- 1988
			local file -- 1988
			do -- 1988
				local _obj_0 = req.body -- 1988
				local _type_1 = type(_obj_0) -- 1988
				if "table" == _type_1 or "userdata" == _type_1 then -- 1988
					file = _obj_0.file -- 1988
				end -- 1988
			end -- 1988
			if file ~= nil then -- 1988
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1989
					return { -- 1990
						success = Content:exist(file) -- 1990
					} -- 1990
				end) -- 1989
			end -- 1988
		end -- 1988
	end -- 1988
	return { -- 1987
		success = false -- 1987
	} -- 1987
end) -- 1987
HttpServer:postSchedule("/read", function(req) -- 1991
	do -- 1992
		local _type_0 = type(req) -- 1992
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1992
		if _tab_0 then -- 1992
			local path -- 1992
			do -- 1992
				local _obj_0 = req.body -- 1992
				local _type_1 = type(_obj_0) -- 1992
				if "table" == _type_1 or "userdata" == _type_1 then -- 1992
					path = _obj_0.path -- 1992
				end -- 1992
			end -- 1992
			if path ~= nil then -- 1992
				local readFile -- 1993
				readFile = function() -- 1993
					if Content:exist(path) and not Content:isdir(path) then -- 1994
						local content = Content:loadAsync(path) -- 1995
						if content then -- 1995
							return { -- 1996
								content = content, -- 1996
								success = true, -- 1996
								fullPath = Content:getFullPath(path) -- 1996
							} -- 1996
						end -- 1995
					end -- 1994
					return nil -- 1993
				end -- 1993
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 1997
				if result then -- 1997
					return result -- 1997
				end -- 1997
			end -- 1992
		end -- 1992
	end -- 1992
	return { -- 1991
		success = false -- 1991
	} -- 1991
end) -- 1991
local agentDocLanguage -- 1999
agentDocLanguage = function(language) -- 1999
	if language == "zh-Hans" then -- 2000
		return "zh" -- 2000
	else -- 2000
		return "en" -- 2000
	end -- 2000
end -- 1999
HttpServer:postSchedule("/doc/search", function(req) -- 2002
	local body = req.body or { } -- 2003
	local language = body.docLanguage -- 2004
	if not (("en" == language or "zh-Hans" == language)) then -- 2005
		return { -- 2005
			success = false, -- 2005
			message = "unsupported doc language" -- 2005
		} -- 2005
	end -- 2005
	local docType = body.docType -- 2006
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 2007
		return { -- 2007
			success = false, -- 2007
			message = "unsupported doc type" -- 2007
		} -- 2007
	end -- 2007
	local codeLanguage = body.programmingLanguage -- 2008
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2009
		return { -- 2009
			success = false, -- 2009
			message = "unsupported programming language" -- 2009
		} -- 2009
	end -- 2009
	if not body.pattern then -- 2010
		return { -- 2010
			success = false, -- 2010
			message = "missing pattern" -- 2010
		} -- 2010
	end -- 2010
	local result = nil -- 2011
	AgentTools.searchDoraDocHttp({ -- 2013
		pattern = body.pattern, -- 2013
		docLanguage = agentDocLanguage(language), -- 2014
		docType = docType, -- 2015
		programmingLanguage = codeLanguage, -- 2016
		limit = body.limit, -- 2017
		useRegex = body.useRegex, -- 2018
		caseSensitive = body.caseSensitive, -- 2019
		includeContent = body.includeContent, -- 2020
		contentWindow = body.contentWindow -- 2021
	}, function(res) -- 2022
		result = res -- 2023
	end) -- 2012
	wait(function() -- 2024
		return result ~= nil -- 2024
	end) -- 2024
	if result and result.success then -- 2025
		result.docLanguage = language -- 2026
	end -- 2025
	if result then -- 2027
		return result -- 2028
	else -- 2030
		return { -- 2030
			success = false, -- 2030
			message = "doc search failed" -- 2030
		} -- 2030
	end -- 2027
	return { -- 2002
		success = false, -- 2002
		message = "invalid call" -- 2002
	} -- 2002
end) -- 2002
HttpServer:postSchedule("/doc/read", function(req) -- 2032
	local body = req.body or { } -- 2033
	local language = body.docLanguage -- 2034
	if not (("en" == language or "zh-Hans" == language)) then -- 2035
		return { -- 2035
			success = false, -- 2035
			message = "unsupported doc language" -- 2035
		} -- 2035
	end -- 2035
	if not body.file then -- 2036
		return { -- 2036
			success = false, -- 2036
			message = "missing file" -- 2036
		} -- 2036
	end -- 2036
	local result = AgentTools.readDoraDoc({ -- 2038
		docLanguage = agentDocLanguage(language), -- 2038
		file = body.file, -- 2039
		startLine = body.startLine, -- 2040
		endLine = body.endLine -- 2041
	}) -- 2037
	if result and result.success then -- 2042
		result.docLanguage = language -- 2043
	end -- 2042
	return result -- 2044
end) -- 2032
local readSyncFile -- 2046
readSyncFile = function(req) -- 2046
	do -- 2047
		local _type_0 = type(req) -- 2047
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2047
		if _tab_0 then -- 2047
			local params = req.params -- 2047
			if params ~= nil then -- 2047
				local path = params.path -- 2048
				if not (type(path) == "string" and path ~= "") then -- 2049
					return { -- 2049
						success = false, -- 2049
						message = "invalid path" -- 2049
					} -- 2049
				end -- 2049
				local exts -- 2050
				if params.exts then -- 2050
					local _accum_0 = { } -- 2051
					local _len_0 = 1 -- 2051
					for ext in params.exts:gmatch("[^|]*") do -- 2051
						_accum_0[_len_0] = ext -- 2051
						_len_0 = _len_0 + 1 -- 2051
					end -- 2051
					exts = _accum_0 -- 2051
				else -- 2052
					exts = { -- 2052
						"" -- 2052
					} -- 2052
				end -- 2050
				local readFileAt -- 2053
				readFileAt = function(targetPath) -- 2053
					if Content:exist(targetPath) then -- 2054
						local content = Content:load(targetPath) -- 2055
						if content then -- 2055
							return { -- 2056
								content = content, -- 2056
								success = true, -- 2056
								fullPath = Content:getFullPath(targetPath) -- 2056
							} -- 2056
						end -- 2055
					end -- 2054
					return nil -- 2053
				end -- 2053
				local readFile -- 2057
				readFile = function(fallbackPaths) -- 2057
					for _index_0 = 1, #exts do -- 2058
						local ext = exts[_index_0] -- 2058
						local targetPath = path .. ext -- 2059
						if not Content:isAbsolutePath(targetPath) then -- 2060
							for _index_1 = 1, #fallbackPaths do -- 2061
								local fallback = fallbackPaths[_index_1] -- 2061
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2062
								if fallbackResult then -- 2062
									return fallbackResult -- 2063
								end -- 2062
							end -- 2061
						end -- 2060
						local fileResult = readFileAt(targetPath) -- 2064
						if fileResult then -- 2064
							return fileResult -- 2065
						end -- 2064
					end -- 2058
					return nil -- 2057
				end -- 2057
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2066
				if readResult then -- 2066
					return readResult -- 2067
				end -- 2066
			end -- 2047
		end -- 2047
	end -- 2047
	return { -- 2046
		success = false -- 2046
	} -- 2046
end -- 2046
HttpServer:get("/read-sync", readSyncFile) -- 2069
HttpServer:post("/read-sync", function(req) -- 2070
	return readSyncFile({ -- 2070
		params = req.body -- 2070
	}) -- 2070
end) -- 2070
local addGeneratedSourceHeader -- 2072
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2072
	if preserveTIC80 == nil then -- 2072
		preserveTIC80 = false -- 2072
	end -- 2072
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2073
	if preserveTIC80 then -- 2074
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2075
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2076
		end -- 2075
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2077
	end -- 2074
	return tostring(header) .. "\n" .. tostring(codes) -- 2078
end -- 2072
local compileFileAsync -- 2080
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2080
	if projectRoot == nil then -- 2080
		projectRoot = nil -- 2080
	end -- 2080
	local file = inputFile -- 2081
	local searchPath -- 2082
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2082
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2083
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2086
	elseif not Content:isAbsolutePath(inputFile) then -- 2087
		searchPath = "" -- 2088
	else -- 2089
		local dir = getProjectDirFromFile(inputFile) -- 2089
		if dir then -- 2089
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2090
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2094
		else -- 2096
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2096
			searchPath = "" -- 2099
		end -- 2089
	end -- 2082
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2100
	local yueext = yue.options.extension -- 2101
	local resultCodes = nil -- 2102
	local resultError = nil -- 2103
	do -- 2104
		local _exp_0 = Path:getExt(inputFile) -- 2104
		if yueext == _exp_0 then -- 2104
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2105
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2106
				if not codes then -- 2107
					resultError = err -- 2108
					return -- 2109
				end -- 2107
				local extraGlobal -- 2110
				if isTIC80 then -- 2110
					extraGlobal = tic80APIs -- 2110
				else -- 2110
					extraGlobal = nil -- 2110
				end -- 2110
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2111
				if not success then -- 2112
					local diagnostics -- 2113
					do -- 2113
						local _accum_0 = { } -- 2113
						local _len_0 = 1 -- 2113
						for _index_0 = 1, #message do -- 2113
							local _des_0 = message[_index_0] -- 2113
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2113
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2114
							_len_0 = _len_0 + 1 -- 2114
						end -- 2113
						diagnostics = _accum_0 -- 2113
					end -- 2113
					resultError = table.concat(diagnostics, "\n") -- 2115
					return -- 2116
				end -- 2112
				if codes == "" then -- 2117
					resultCodes = "" -- 2118
					return nil -- 2119
				end -- 2117
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2120
				return resultCodes -- 2121
			end, function(success) -- 2106
				if not success then -- 2122
					if resultCodes == nil then -- 2123
						resultCodes = false -- 2124
					elseif resultCodes ~= "" then -- 2125
						resultCodes = false -- 2126
						resultError = "failed to save " .. tostring(outputFile) -- 2127
					end -- 2123
				end -- 2122
			end) -- 2106
		elseif "tl" == _exp_0 then -- 2128
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2129
			if isTIC80 then -- 2130
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2131
			end -- 2130
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2132
			if codes then -- 2133
				if isTIC80 then -- 2134
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2135
				end -- 2134
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2136
				if not Content:saveAsync(outputFile, resultCodes) then -- 2137
					resultCodes = false -- 2138
					resultError = "failed to save " .. tostring(outputFile) -- 2139
				end -- 2137
			else -- 2141
				resultCodes = false -- 2141
				resultError = err -- 2142
			end -- 2133
		elseif "xml" == _exp_0 then -- 2143
			local codes, err = xml.tolua(sourceCodes) -- 2144
			if codes then -- 2145
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2146
				if not Content:saveAsync(outputFile, resultCodes) then -- 2147
					resultCodes = false -- 2148
					resultError = "failed to save " .. tostring(outputFile) -- 2149
				end -- 2147
			else -- 2151
				resultCodes = false -- 2151
				resultError = err -- 2152
			end -- 2145
		end -- 2104
	end -- 2104
	wait(function() -- 2153
		return resultCodes ~= nil -- 2153
	end) -- 2153
	if resultCodes then -- 2154
		return resultCodes -- 2155
	else -- 2157
		return nil, resultError -- 2157
	end -- 2154
	return nil -- 2080
end -- 2080
HttpServer:postSchedule("/write", function(req) -- 2159
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2160
	local buildSucceeded = false -- 2161
	local _ <close> = setmetatable({ }, { -- 2162
		__close = function() -- 2162
			return finishUpdate(buildSucceeded) -- 2162
		end -- 2162
	}) -- 2162
	do -- 2163
		local _type_0 = type(req) -- 2163
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2163
		if _tab_0 then -- 2163
			local path -- 2163
			do -- 2163
				local _obj_0 = req.body -- 2163
				local _type_1 = type(_obj_0) -- 2163
				if "table" == _type_1 or "userdata" == _type_1 then -- 2163
					path = _obj_0.path -- 2163
				end -- 2163
			end -- 2163
			local content -- 2163
			do -- 2163
				local _obj_0 = req.body -- 2163
				local _type_1 = type(_obj_0) -- 2163
				if "table" == _type_1 or "userdata" == _type_1 then -- 2163
					content = _obj_0.content -- 2163
				end -- 2163
			end -- 2163
			if path ~= nil and content ~= nil then -- 2163
				if Content:saveAsync(path, content) then -- 2164
					do -- 2165
						local _exp_0 = Path:getExt(path) -- 2165
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2165
							if '' == Path:getExt(Path:getName(path)) then -- 2166
								local resultCodes = compileFileAsync(path, content) -- 2167
								buildSucceeded = resultCodes ~= nil -- 2168
								return { -- 2169
									success = true, -- 2169
									resultCodes = resultCodes -- 2169
								} -- 2169
							end -- 2166
						end -- 2165
					end -- 2165
					buildSucceeded = true -- 2170
					return { -- 2171
						success = true -- 2171
					} -- 2171
				end -- 2164
			end -- 2163
		end -- 2163
	end -- 2163
	return { -- 2159
		success = false -- 2159
	} -- 2159
end) -- 2159
local getWaProjectDirFromFile = nil -- 2173
HttpServer:postSchedule("/build", function(req) -- 2175
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2176
	local buildSucceeded = false -- 2177
	local _ <close> = setmetatable({ }, { -- 2178
		__close = function() -- 2178
			return finishUpdate(buildSucceeded) -- 2178
		end -- 2178
	}) -- 2178
	do -- 2179
		local _type_0 = type(req) -- 2179
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2179
		if _tab_0 then -- 2179
			local path -- 2179
			do -- 2179
				local _obj_0 = req.body -- 2179
				local _type_1 = type(_obj_0) -- 2179
				if "table" == _type_1 or "userdata" == _type_1 then -- 2179
					path = _obj_0.path -- 2179
				end -- 2179
			end -- 2179
			if path ~= nil then -- 2179
				local projectRoot = req.body.projectRoot -- 2180
				if Content:isdir(path) then -- 2181
					local projDir = getWaProjectDirFromFile(path) -- 2182
					if projDir then -- 2182
						local message = Wasm:buildWaAsync(projDir) -- 2183
						if message == "" then -- 2184
							return { -- 2185
								success = true -- 2185
							} -- 2185
						else -- 2187
							return { -- 2187
								success = false, -- 2187
								message = message -- 2187
							} -- 2187
						end -- 2184
					end -- 2182
				end -- 2181
				local _exp_0 = Path:getExt(path) -- 2188
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2189
					local content = Content:loadAsync(path) -- 2190
					if content then -- 2190
						local result = godotCheckAsync(path, content, false) -- 2191
						buildSucceeded = result.success and not result.skipped -- 2192
						return { -- 2193
							success = buildSucceeded, -- 2193
							resultCodes = "", -- 2193
							info = result.info -- 2193
						} -- 2193
					end -- 2190
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2194
					if '' == Path:getExt(Path:getName(path)) then -- 2195
						local content = Content:loadAsync(path) -- 2196
						if content then -- 2196
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2197
							if resultCodes then -- 2198
								buildSucceeded = true -- 2199
								return { -- 2200
									success = true, -- 2200
									resultCodes = resultCodes -- 2200
								} -- 2200
							end -- 2198
							return { -- 2201
								success = false, -- 2201
								message = compileError or "Compilation failed" -- 2201
							} -- 2201
						end -- 2196
					end -- 2195
				elseif "wa" == _exp_0 then -- 2202
					local projDir = getWaProjectDirFromFile(path) -- 2203
					if projDir then -- 2203
						local message = Wasm:buildWaAsync(projDir) -- 2204
						if message == "" then -- 2205
							return { -- 2206
								success = true -- 2206
							} -- 2206
						else -- 2208
							return { -- 2208
								success = false, -- 2208
								message = message -- 2208
							} -- 2208
						end -- 2205
					else -- 2210
						return { -- 2210
							success = false, -- 2210
							message = 'Wa file needs a project' -- 2210
						} -- 2210
					end -- 2203
				end -- 2188
			end -- 2179
		end -- 2179
	end -- 2179
	return { -- 2175
		success = false -- 2175
	} -- 2175
end) -- 2175
local extentionLevels = { -- 2213
	vs = 2, -- 2213
	bl = 2, -- 2214
	ts = 1, -- 2215
	tsx = 1, -- 2216
	tl = 1, -- 2217
	yue = 1, -- 2218
	xml = 1, -- 2219
	lua = 0 -- 2220
} -- 2212
local visitAssets -- 2222
visitAssets = function(path, workspace, builtin, recursive) -- 2222
	if recursive == nil then -- 2222
		recursive = true -- 2222
	end -- 2222
	local children = nil -- 2223
	local dirs = Content:getDirs(path) -- 2224
	for _index_0 = 1, #dirs do -- 2225
		local dir = dirs[_index_0] -- 2225
		local dirPath = Path(path, dir) -- 2226
		if workspace then -- 2227
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2228
				goto _continue_0 -- 2229
			end -- 2228
			if isIDEWebViewProfilePath(dirPath) then -- 2230
				goto _continue_0 -- 2230
			end -- 2230
		elseif dir == ".git" or dir == ".godot" then -- 2231
			goto _continue_0 -- 2232
		end -- 2227
		if not children then -- 2233
			children = { } -- 2233
		end -- 2233
		if recursive then -- 2234
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2235
		else -- 2237
			children[#children + 1] = { -- 2238
				key = dirPath, -- 2238
				dir = true, -- 2239
				title = dir, -- 2240
				builtin = builtin, -- 2241
				isLeaf = false -- 2242
			} -- 2237
		end -- 2234
		::_continue_0:: -- 2226
	end -- 2225
	local files = Content:getFiles(path) -- 2244
	local names = { } -- 2245
	for _index_0 = 1, #files do -- 2246
		local file = files[_index_0] -- 2246
		if (".DS_Store" == file) then -- 2247
			goto _continue_1 -- 2248
		end -- 2247
		local ext = Path:getExt(file) -- 2249
		if not extentionLevels[ext] then -- 2250
			names[file] = "" -- 2251
			goto _continue_1 -- 2252
		end -- 2250
		local name = Path:getName(file) -- 2253
		ext = names[name] -- 2254
		if ext then -- 2254
			local lv1 -- 2255
			do -- 2255
				local _exp_0 = extentionLevels[ext] -- 2255
				if _exp_0 ~= nil then -- 2255
					lv1 = _exp_0 -- 2255
				else -- 2255
					lv1 = -1 -- 2255
				end -- 2255
			end -- 2255
			ext = Path:getExt(file) -- 2256
			local lv2 -- 2257
			do -- 2257
				local _exp_0 = extentionLevels[ext] -- 2257
				if _exp_0 ~= nil then -- 2257
					lv2 = _exp_0 -- 2257
				else -- 2257
					lv2 = -1 -- 2257
				end -- 2257
			end -- 2257
			if lv2 > lv1 then -- 2258
				names[name] = ext -- 2259
			elseif lv2 == lv1 then -- 2260
				names[name .. '.' .. ext] = "" -- 2261
			end -- 2258
		else -- 2263
			ext = Path:getExt(file) -- 2263
			if not extentionLevels[ext] then -- 2264
				names[file] = "" -- 2265
			else -- 2267
				names[name] = ext -- 2267
			end -- 2264
		end -- 2254
		::_continue_1:: -- 2247
	end -- 2246
	do -- 2268
		local _accum_0 = { } -- 2268
		local _len_0 = 1 -- 2268
		for name, ext in pairs(names) do -- 2268
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2268
			_len_0 = _len_0 + 1 -- 2268
		end -- 2268
		files = _accum_0 -- 2268
	end -- 2268
	for _index_0 = 1, #files do -- 2269
		local file = files[_index_0] -- 2269
		if not children then -- 2270
			children = { } -- 2270
		end -- 2270
		children[#children + 1] = { -- 2272
			key = Path(path, file), -- 2272
			dir = false, -- 2273
			title = file, -- 2274
			builtin = builtin -- 2275
		} -- 2271
	end -- 2269
	if children then -- 2277
		table.sort(children, function(a, b) -- 2278
			if a.dir == b.dir then -- 2279
				return a.title < b.title -- 2280
			else -- 2282
				return a.dir -- 2282
			end -- 2279
		end) -- 2278
	end -- 2277
	return { -- 2284
		key = path, -- 2284
		dir = true, -- 2285
		title = Path:getFilename(path), -- 2286
		builtin = builtin, -- 2287
		isLeaf = not children, -- 2288
		children = children -- 2289
	} -- 2283
end -- 2222
HttpServer:post("/assets/children", function(req) -- 2292
	do -- 2293
		local _type_0 = type(req) -- 2293
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2293
		if _tab_0 then -- 2293
			local path -- 2293
			do -- 2293
				local _obj_0 = req.body -- 2293
				local _type_1 = type(_obj_0) -- 2293
				if "table" == _type_1 or "userdata" == _type_1 then -- 2293
					path = _obj_0.path -- 2293
				end -- 2293
			end -- 2293
			if path ~= nil then -- 2293
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2294
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2295
					return { -- 2295
						success = false -- 2295
					} -- 2295
				end -- 2295
				if workspace and isIDEWebViewProfilePath(path) then -- 2296
					return { -- 2296
						success = false -- 2296
					} -- 2296
				end -- 2296
				local node = visitAssets(path, workspace, builtin, false) -- 2297
				return { -- 2298
					success = true, -- 2298
					children = node.children or { } -- 2298
				} -- 2298
			end -- 2293
		end -- 2293
	end -- 2293
	return { -- 2292
		success = false -- 2292
	} -- 2292
end) -- 2292
HttpServer:post("/assets/files", function(req) -- 2300
	do -- 2301
		local _type_0 = type(req) -- 2301
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2301
		if _tab_0 then -- 2301
			local path -- 2301
			do -- 2301
				local _obj_0 = req.body -- 2301
				local _type_1 = type(_obj_0) -- 2301
				if "table" == _type_1 or "userdata" == _type_1 then -- 2301
					path = _obj_0.path -- 2301
				end -- 2301
			end -- 2301
			if path ~= nil then -- 2301
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2302
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2303
				if not (workspace or builtin) then -- 2304
					return { -- 2304
						success = false -- 2304
					} -- 2304
				end -- 2304
				if not (Content:exist(path) and Content:isdir(path)) then -- 2305
					return { -- 2305
						success = false -- 2305
					} -- 2305
				end -- 2305
				if workspace and isIDEWebViewProfilePath(path) then -- 2306
					return { -- 2306
						success = false -- 2306
					} -- 2306
				end -- 2306
				local globs = { -- 2307
					"**", -- 2307
					"!**/.DS_Store", -- 2307
					"!**/.godot/**" -- 2307
				} -- 2307
				if workspace then -- 2308
					globs = { -- 2310
						"**", -- 2310
						"!**/.DS_Store", -- 2310
						"!**/.upload/**", -- 2311
						"!**/.download/**", -- 2311
						"!**/.www/**", -- 2312
						"!**/.build/**", -- 2312
						"!**/.git/**", -- 2313
						"!**/.cache/**", -- 2313
						"!**/.godot/**", -- 2314
						"!**/node_modules/**" -- 2315
					} -- 2309
				end -- 2308
				local files -- 2317
				do -- 2317
					local _accum_0 = { } -- 2317
					local _len_0 = 1 -- 2317
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2317
					for _index_0 = 1, #_list_0 do -- 2317
						local file = _list_0[_index_0] -- 2317
						local fullPath = Path(path, file) -- 2318
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2319
							goto _continue_0 -- 2319
						end -- 2319
						_accum_0[_len_0] = fullPath -- 2320
						_len_0 = _len_0 + 1 -- 2318
						::_continue_0:: -- 2318
					end -- 2317
					files = _accum_0 -- 2317
				end -- 2317
				return { -- 2321
					success = true, -- 2321
					files = files -- 2321
				} -- 2321
			end -- 2301
		end -- 2301
	end -- 2301
	return { -- 2300
		success = false -- 2300
	} -- 2300
end) -- 2300
local _anon_func_6 = function(builtinChildren, workspace, zh) -- 2365
	local _tab_0 = { -- 2365
		{ -- 2366
			key = Path(Content.assetPath), -- 2366
			dir = true, -- 2367
			builtin = true, -- 2368
			title = zh and "内置资源" or "Built-in", -- 2369
			children = builtinChildren -- 2370
		} -- 2365
	} -- 2372
	local _obj_0 = workspace.children or { } -- 2372
	local _idx_0 = #_tab_0 + 1 -- 2372
	for _index_0 = 1, #_obj_0 do -- 2372
		local _value_0 = _obj_0[_index_0] -- 2372
		_tab_0[_idx_0] = _value_0 -- 2372
		_idx_0 = _idx_0 + 1 -- 2372
	end -- 2372
	return _tab_0 -- 2365
end -- 2365
HttpServer:post("/assets", function(req) -- 2323
	local Entry = require("Script.Dev.Entry") -- 2324
	local engineDev = Entry.getEngineDev() -- 2325
	local workspace -- 2326
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2326
		workspace = { } -- 2327
	else -- 2329
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2329
	end -- 2326
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2330
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2331
	readme.title = zh and "说明文档" or "Readme" -- 2332
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2333
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2334
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2335
	tools.title = zh and "开发工具" or "Tools" -- 2336
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2337
	font.title = zh and "字体" or "Font" -- 2338
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2339
	lib.title = zh and "程序库" or "Lib" -- 2340
	if engineDev then -- 2341
		local _list_0 = lib.children -- 2342
		for _index_0 = 1, #_list_0 do -- 2342
			local child = _list_0[_index_0] -- 2342
			if not (child.title == "Dora") then -- 2343
				goto _continue_0 -- 2343
			end -- 2343
			local title = zh and "zh-Hans" or "en" -- 2344
			do -- 2345
				local _accum_0 = { } -- 2345
				local _len_0 = 1 -- 2345
				local _list_1 = child.children -- 2345
				for _index_1 = 1, #_list_1 do -- 2345
					local c = _list_1[_index_1] -- 2345
					if c.title ~= title then -- 2345
						_accum_0[_len_0] = c -- 2345
						_len_0 = _len_0 + 1 -- 2345
					end -- 2345
				end -- 2345
				child.children = _accum_0 -- 2345
			end -- 2345
			break -- 2346
			::_continue_0:: -- 2343
		end -- 2342
	else -- 2348
		local _accum_0 = { } -- 2348
		local _len_0 = 1 -- 2348
		local _list_0 = lib.children -- 2348
		for _index_0 = 1, #_list_0 do -- 2348
			local child = _list_0[_index_0] -- 2348
			if child.title ~= "Dora" then -- 2348
				_accum_0[_len_0] = child -- 2348
				_len_0 = _len_0 + 1 -- 2348
			end -- 2348
		end -- 2348
		lib.children = _accum_0 -- 2348
	end -- 2341
	local builtinChildren = { -- 2349
		readme, -- 2349
		apiDoc, -- 2349
		tools, -- 2349
		font, -- 2349
		lib -- 2349
	} -- 2349
	if engineDev then -- 2350
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2351
		do -- 2352
			local _obj_0 = dev.children -- 2352
			_obj_0[#_obj_0 + 1] = { -- 2353
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2353
				dir = false, -- 2354
				builtin = true, -- 2355
				title = "init.yue" -- 2356
			} -- 2352
		end -- 2352
		builtinChildren[#builtinChildren + 1] = dev -- 2358
	end -- 2350
	return { -- 2360
		key = Content.writablePath, -- 2360
		dir = true, -- 2361
		root = true, -- 2362
		title = "Assets", -- 2363
		children = _anon_func_6(builtinChildren, workspace, zh) -- 2364
	} -- 2359
end) -- 2323
HttpServer:post("/entry/list", function(req) -- 2376
	local Entry = require("Script.Dev.Entry") -- 2377
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2378
	res.success = true -- 2379
	return res -- 2380
end) -- 2376
HttpServer:post("/run/status", function() -- 2382
	local Entry = require("Script.Dev.Entry") -- 2383
	return Entry.getCurrentEntryStatus() -- 2384
end) -- 2382
HttpServer:postSchedule("/run", function(req) -- 2386
	do -- 2387
		local _type_0 = type(req) -- 2387
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2387
		if _tab_0 then -- 2387
			local file -- 2387
			do -- 2387
				local _obj_0 = req.body -- 2387
				local _type_1 = type(_obj_0) -- 2387
				if "table" == _type_1 or "userdata" == _type_1 then -- 2387
					file = _obj_0.file -- 2387
				end -- 2387
			end -- 2387
			if file ~= nil then -- 2387
				if not (type(file) == "string" and file ~= "") then -- 2388
					return { -- 2388
						success = false -- 2388
					} -- 2388
				end -- 2388
				if not Content:isAbsolutePath(file) then -- 2389
					local devFile = Path(Content.writablePath, file) -- 2390
					if Content:exist(devFile) then -- 2391
						file = devFile -- 2391
					end -- 2391
				end -- 2389
				local asProj = req.body.asProj -- 2392
				local isDir = Content:exist(file) and Content:isdir(file) -- 2393
				if isDir and asProj == false then -- 2394
					return { -- 2394
						success = false -- 2394
					} -- 2394
				end -- 2394
				local Entry = require("Script.Dev.Entry") -- 2395
				local workDir -- 2396
				if asProj or (isDir and asProj == nil) then -- 2397
					local projectRoot = req.body.projectRoot -- 2398
					if isDir then -- 2399
						workDir = file -- 2400
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2401
						workDir = projectRoot -- 2402
					else -- 2404
						workDir = getProjectDirFromFile(file) -- 2404
					end -- 2399
					if not (workDir and isProjectRootDir(workDir)) then -- 2405
						return { -- 2405
							success = false, -- 2405
							err = "Project has no Dora init entry." -- 2405
						} -- 2405
					end -- 2405
					Entry.allClear() -- 2406
					local target = Path(workDir, "init") -- 2407
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2408
					local success, err = Entry.enterEntryAsync({ -- 2409
						entryName = "Project", -- 2409
						fileName = target, -- 2409
						workDir = workDir, -- 2409
						projectRoot = workDir, -- 2409
						runKind = "project" -- 2409
					}) -- 2409
					if success and not err and req.body.waitForFrame == true then -- 2410
						local RunTransition = require("Script.Dev.RunTransition") -- 2411
						success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2412
					end -- 2410
					return { -- 2413
						success = success, -- 2413
						target = Path:getName(workDir), -- 2413
						err = err -- 2413
					} -- 2413
				else -- 2415
					workDir = getProjectDirFromFile(file) -- 2415
					if not workDir and Path:getExt(file) == "wasm" then -- 2416
						local parent = Path:getPath(file) -- 2417
						if Content:exist(Path(parent, "wa.mod")) then -- 2418
							workDir = parent -- 2419
						end -- 2418
					end -- 2416
				end -- 2397
				Entry.allClear() -- 2420
				file = Path:replaceExt(file, "") -- 2421
				local entry = { -- 2423
					entryName = Path:getName(file), -- 2423
					fileName = file, -- 2424
					runKind = "file" -- 2425
				} -- 2422
				if workDir then -- 2426
					entry.workDir = workDir -- 2427
					entry.projectRoot = workDir -- 2428
				end -- 2426
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2429
				local success, err = Entry.enterEntryAsync(entry) -- 2430
				if success and not err and req.body.waitForFrame == true then -- 2431
					local RunTransition = require("Script.Dev.RunTransition") -- 2432
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2433
				end -- 2431
				return { -- 2434
					success = success, -- 2434
					err = err -- 2434
				} -- 2434
			end -- 2387
		end -- 2387
	end -- 2387
	return { -- 2386
		success = false -- 2386
	} -- 2386
end) -- 2386
local _anon_func_7 = function(result) -- 2476
	if result.success then -- 2476
		return nil -- 2476
	else -- 2476
		return "PREVIEW_FAILED" -- 2476
	end -- 2476
end -- 2476
HttpServer:postSchedule("/agent/preview", function(req) -- 2436
	local releaseAgent = AgentHost.acquire() -- 2437
	local _ <close> = setmetatable({ }, { -- 2438
		__close = function() -- 2438
			return releaseAgent() -- 2438
		end -- 2438
	}) -- 2438
	do -- 2439
		local _type_0 = type(req) -- 2439
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2439
		if _tab_0 then -- 2439
			local projectRoot -- 2439
			do -- 2439
				local _obj_0 = req.body -- 2439
				local _type_1 = type(_obj_0) -- 2439
				if "table" == _type_1 or "userdata" == _type_1 then -- 2439
					projectRoot = _obj_0.projectRoot -- 2439
				end -- 2439
			end -- 2439
			if projectRoot ~= nil then -- 2439
				if not getProjectSourceRoot(projectRoot) then -- 2440
					return { -- 2440
						success = false, -- 2440
						code = "INVALID_PROJECT", -- 2440
						message = "projectRoot must be an existing absolute directory" -- 2440
					} -- 2440
				end -- 2440
				local entryFile = req.body.entry or "init.lua" -- 2441
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2442
					return { -- 2442
						success = false, -- 2442
						code = "INVALID_ENTRY", -- 2442
						message = "entry must be a non-empty project-relative path" -- 2442
					} -- 2442
				end -- 2442
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2443
					0.5 -- 2443
				} -- 2443
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2444
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2445
					return { -- 2445
						success = false, -- 2445
						code = "INVALID_QUEUE_TIMEOUT", -- 2445
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2445
					} -- 2445
				end -- 2445
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2446
				local AgentOperation = require("Agent.Tool.Operation") -- 2447
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2448
				local requestId = AgentOperation.createOperationId() -- 2449
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2450
				if not enqueued.success then -- 2451
					return { -- 2451
						success = false, -- 2451
						code = "ENTRY_QUEUE_REJECTED", -- 2451
						message = enqueued.message -- 2451
					} -- 2451
				end -- 2451
				local queuedAt = App.runningTime -- 2452
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2453
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2454
						local state = agentEntryRunQueue:get(requestId) -- 2455
						agentEntryRunQueue:cancel(requestId) -- 2456
						return { -- 2458
							success = false, -- 2458
							code = "ENTRY_QUEUE_TIMEOUT", -- 2459
							message = "timed out waiting for the Dora entry runtime", -- 2460
							requestId = requestId, -- 2461
							queuePosition = state.position -- 2462
						} -- 2457
					end -- 2454
					sleep() -- 2463
				end -- 2453
				local queueWaitSeconds = App.runningTime - queuedAt -- 2464
				local _ <close> = setmetatable({ }, { -- 2465
					__close = function() -- 2465
						return agentEntryRunQueue:release(requestId) -- 2465
					end -- 2465
				}) -- 2465
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2466
				local Entry = require("Script.Dev.Entry") -- 2467
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2469
					workDir = projectRoot, -- 2469
					operationId = requestId, -- 2470
					print = function() end -- 2471
				}, Entry) -- 2468
				local result = preview({ -- 2473
					entry = entryFile, -- 2473
					captureAtSeconds = captureAtSeconds -- 2473
				}) -- 2473
				return { -- 2475
					success = result.success, -- 2475
					code = _anon_func_7(result), -- 2476
					message = result.message, -- 2477
					requestId = requestId, -- 2478
					queueWaitSeconds = queueWaitSeconds, -- 2479
					interruptedUserRun = result.interruptedUserRun, -- 2480
					files = result.files, -- 2481
					frames = result.frames -- 2482
				} -- 2474
			end -- 2439
		end -- 2439
	end -- 2439
	return { -- 2436
		success = false, -- 2436
		message = "invalid call" -- 2436
	} -- 2436
end) -- 2436
HttpServer:postSchedule("/agent/command", function(req) -- 2484
	local releaseAgent = AgentHost.acquire() -- 2485
	local _ <close> = setmetatable({ }, { -- 2486
		__close = function() -- 2486
			return releaseAgent() -- 2486
		end -- 2486
	}) -- 2486
	do -- 2487
		local _type_0 = type(req) -- 2487
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2487
		if _tab_0 then -- 2487
			local body = req.body -- 2487
			if body ~= nil then -- 2487
				local projectRoot = body.projectRoot -- 2488
				if not getProjectSourceRoot(projectRoot) then -- 2489
					return { -- 2489
						success = false, -- 2489
						code = "INVALID_PROJECT", -- 2489
						message = "projectRoot must be an existing absolute directory" -- 2489
					} -- 2489
				end -- 2489
				local AgentValidation = require("Agent.Tool.Validation") -- 2490
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2491
				if not validated.success then -- 2492
					return { -- 2492
						success = false, -- 2492
						code = "INVALID_COMMAND", -- 2492
						message = validated.message -- 2492
					} -- 2492
				end -- 2492
				local input = validated.value -- 2493
				local AgentCommand = require("Agent.Tool.Command") -- 2494
				local result = nil -- 2495
				local failure = nil -- 2496
				local promise = AgentCommand.executeCommand({ -- 2498
					workDir = projectRoot, -- 2498
					mode = input.mode, -- 2499
					code = input.code, -- 2500
					command = input.command, -- 2501
					cwd = input.cwd, -- 2502
					timeoutSeconds = input.timeoutSeconds -- 2503
				}) -- 2497
				promise:addCallbacks((function(_, value) -- 2504
					result = value -- 2504
				end), (function(_, err) -- 2504
					failure = tostring(err) -- 2504
				end)) -- 2504
				wait(function() -- 2505
					return result ~= nil or failure ~= nil -- 2505
				end) -- 2505
				if failure then -- 2506
					return { -- 2506
						success = false, -- 2506
						code = "COMMAND_BRIDGE_FAILED", -- 2506
						message = failure -- 2506
					} -- 2506
				end -- 2506
				if not result.success then -- 2507
					result.code = "COMMAND_FAILED" -- 2508
				end -- 2507
				return result -- 2509
			end -- 2487
		end -- 2487
	end -- 2487
	return { -- 2484
		success = false, -- 2484
		code = "INVALID_COMMAND", -- 2484
		message = "invalid call" -- 2484
	} -- 2484
end) -- 2484
HttpServer:postSchedule("/stop", function() -- 2511
	local Entry = require("Script.Dev.Entry") -- 2512
	return { -- 2513
		success = Entry.stop() -- 2513
	} -- 2513
end) -- 2511
local minifyAsync -- 2515
minifyAsync = function(sourcePath, minifyPath) -- 2515
	if not Content:exist(sourcePath) then -- 2516
		return -- 2516
	end -- 2516
	local Entry = require("Script.Dev.Entry") -- 2517
	local errors = { } -- 2518
	local files = Entry.getAllFiles(sourcePath, { -- 2519
		"lua" -- 2519
	}, true) -- 2519
	do -- 2520
		local _accum_0 = { } -- 2520
		local _len_0 = 1 -- 2520
		for _index_0 = 1, #files do -- 2520
			local file = files[_index_0] -- 2520
			if file:sub(1, 1) ~= '.' then -- 2520
				_accum_0[_len_0] = file -- 2520
				_len_0 = _len_0 + 1 -- 2520
			end -- 2520
		end -- 2520
		files = _accum_0 -- 2520
	end -- 2520
	local paths -- 2521
	do -- 2521
		local _tbl_0 = { } -- 2521
		for _index_0 = 1, #files do -- 2521
			local file = files[_index_0] -- 2521
			_tbl_0[Path:getPath(file)] = true -- 2521
		end -- 2521
		paths = _tbl_0 -- 2521
	end -- 2521
	for path in pairs(paths) do -- 2522
		Content:mkdir(Path(minifyPath, path)) -- 2522
	end -- 2522
	local _ <close> = setmetatable({ }, { -- 2523
		__close = function() -- 2523
			package.loaded["luaminify.FormatMini"] = nil -- 2524
			package.loaded["luaminify.ParseLua"] = nil -- 2525
			package.loaded["luaminify.Scope"] = nil -- 2526
			package.loaded["luaminify.Util"] = nil -- 2527
		end -- 2523
	}) -- 2523
	local FormatMini -- 2528
	do -- 2528
		local _obj_0 = require("luaminify") -- 2528
		FormatMini = _obj_0.FormatMini -- 2528
	end -- 2528
	local fileCount = #files -- 2529
	local count = 0 -- 2530
	for _index_0 = 1, #files do -- 2531
		local file = files[_index_0] -- 2531
		thread(function() -- 2532
			local _ <close> = setmetatable({ }, { -- 2533
				__close = function() -- 2533
					count = count + 1 -- 2533
				end -- 2533
			}) -- 2533
			local input = Path(sourcePath, file) -- 2534
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2535
			if Content:exist(input) then -- 2536
				local sourceCodes = Content:loadAsync(input) -- 2537
				local res, err = FormatMini(sourceCodes) -- 2538
				if res then -- 2539
					Content:saveAsync(output, res) -- 2540
					return print("Minify " .. tostring(file)) -- 2541
				else -- 2543
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2543
				end -- 2539
			else -- 2545
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2545
			end -- 2536
		end) -- 2532
		sleep() -- 2546
	end -- 2531
	wait(function() -- 2547
		return count == fileCount -- 2547
	end) -- 2547
	if #errors > 0 then -- 2548
		print(table.concat(errors, '\n')) -- 2549
	end -- 2548
	print("Obfuscation done.") -- 2550
	return files -- 2551
end -- 2515
local zipping = false -- 2553
HttpServer:postSchedule("/zip", function(req) -- 2554
	do -- 2555
		local _type_0 = type(req) -- 2555
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2555
		if _tab_0 then -- 2555
			local path -- 2555
			do -- 2555
				local _obj_0 = req.body -- 2555
				local _type_1 = type(_obj_0) -- 2555
				if "table" == _type_1 or "userdata" == _type_1 then -- 2555
					path = _obj_0.path -- 2555
				end -- 2555
			end -- 2555
			local zipFile -- 2555
			do -- 2555
				local _obj_0 = req.body -- 2555
				local _type_1 = type(_obj_0) -- 2555
				if "table" == _type_1 or "userdata" == _type_1 then -- 2555
					zipFile = _obj_0.zipFile -- 2555
				end -- 2555
			end -- 2555
			local obfuscated -- 2555
			do -- 2555
				local _obj_0 = req.body -- 2555
				local _type_1 = type(_obj_0) -- 2555
				if "table" == _type_1 or "userdata" == _type_1 then -- 2555
					obfuscated = _obj_0.obfuscated -- 2555
				end -- 2555
			end -- 2555
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2555
				if zipping then -- 2556
					goto failed -- 2556
				end -- 2556
				zipping = true -- 2557
				local _ <close> = setmetatable({ }, { -- 2558
					__close = function() -- 2558
						zipping = false -- 2558
					end -- 2558
				}) -- 2558
				if not Content:exist(path) then -- 2559
					goto failed -- 2559
				end -- 2559
				Content:mkdir(Path:getPath(zipFile)) -- 2560
				if obfuscated then -- 2561
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2562
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2563
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2564
					Content:remove(scriptPath) -- 2565
					Content:remove(obfuscatedPath) -- 2566
					Content:remove(tempPath) -- 2567
					Content:mkdir(scriptPath) -- 2568
					Content:mkdir(obfuscatedPath) -- 2569
					Content:mkdir(tempPath) -- 2570
					if not Content:copyAsync(path, tempPath) then -- 2571
						goto failed -- 2571
					end -- 2571
					local Entry = require("Script.Dev.Entry") -- 2572
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2573
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2574
						"tl", -- 2574
						"yue", -- 2574
						"lua", -- 2574
						"ts", -- 2574
						"tsx", -- 2574
						"vs", -- 2574
						"bl", -- 2574
						"xml", -- 2574
						"wa", -- 2574
						"mod" -- 2574
					}, true) -- 2574
					for _index_0 = 1, #scriptFiles do -- 2575
						local file = scriptFiles[_index_0] -- 2575
						Content:remove(Path(tempPath, file)) -- 2576
					end -- 2575
					for _index_0 = 1, #luaFiles do -- 2577
						local file = luaFiles[_index_0] -- 2577
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2578
					end -- 2577
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2579
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2580
					end) then -- 2579
						goto failed -- 2579
					end -- 2579
					return { -- 2581
						success = true -- 2581
					} -- 2581
				else -- 2583
					return { -- 2583
						success = Content:zipAsync(path, zipFile, function(file) -- 2583
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2584
						end) -- 2583
					} -- 2583
				end -- 2561
			end -- 2555
		end -- 2555
	end -- 2555
	::failed:: -- 2585
	return { -- 2554
		success = false -- 2554
	} -- 2554
end) -- 2554
HttpServer:postSchedule("/unzip", function(req) -- 2587
	do -- 2588
		local _type_0 = type(req) -- 2588
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2588
		if _tab_0 then -- 2588
			local zipFile -- 2588
			do -- 2588
				local _obj_0 = req.body -- 2588
				local _type_1 = type(_obj_0) -- 2588
				if "table" == _type_1 or "userdata" == _type_1 then -- 2588
					zipFile = _obj_0.zipFile -- 2588
				end -- 2588
			end -- 2588
			local path -- 2588
			do -- 2588
				local _obj_0 = req.body -- 2588
				local _type_1 = type(_obj_0) -- 2588
				if "table" == _type_1 or "userdata" == _type_1 then -- 2588
					path = _obj_0.path -- 2588
				end -- 2588
			end -- 2588
			if zipFile ~= nil and path ~= nil then -- 2588
				return { -- 2589
					success = Content:unzipAsync(zipFile, path, function(file) -- 2589
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2590
					end) -- 2589
				} -- 2589
			end -- 2588
		end -- 2588
	end -- 2588
	return { -- 2587
		success = false -- 2587
	} -- 2587
end) -- 2587
HttpServer:post("/editing-info", function(req) -- 2592
	local Entry = require("Script.Dev.Entry") -- 2593
	local config = Entry.getConfig() -- 2594
	local _type_0 = type(req) -- 2595
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2595
	local _match_0 = false -- 2595
	if _tab_0 then -- 2595
		local editingInfo -- 2595
		do -- 2595
			local _obj_0 = req.body -- 2595
			local _type_1 = type(_obj_0) -- 2595
			if "table" == _type_1 or "userdata" == _type_1 then -- 2595
				editingInfo = _obj_0.editingInfo -- 2595
			end -- 2595
		end -- 2595
		if editingInfo ~= nil then -- 2595
			_match_0 = true -- 2595
			config.editingInfo = editingInfo -- 2596
			return { -- 2597
				success = true -- 2597
			} -- 2597
		end -- 2595
	end -- 2595
	if not _match_0 then -- 2595
		if not (config.editingInfo ~= nil) then -- 2599
			local folder -- 2600
			if App.locale:match('^zh') then -- 2600
				folder = 'zh-Hans' -- 2600
			else -- 2600
				folder = 'en' -- 2600
			end -- 2600
			config.editingInfo = json.encode({ -- 2602
				index = 0, -- 2602
				files = { -- 2604
					{ -- 2605
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2605
						title = "welcome.md" -- 2606
					} -- 2604
				} -- 2603
			}) -- 2601
		end -- 2599
		return { -- 2610
			success = true, -- 2610
			editingInfo = config.editingInfo -- 2610
		} -- 2610
	end -- 2595
end) -- 2592
HttpServer:post("/command", function(req) -- 2612
	do -- 2613
		local _type_0 = type(req) -- 2613
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2613
		if _tab_0 then -- 2613
			local code -- 2613
			do -- 2613
				local _obj_0 = req.body -- 2613
				local _type_1 = type(_obj_0) -- 2613
				if "table" == _type_1 or "userdata" == _type_1 then -- 2613
					code = _obj_0.code -- 2613
				end -- 2613
			end -- 2613
			local log -- 2613
			do -- 2613
				local _obj_0 = req.body -- 2613
				local _type_1 = type(_obj_0) -- 2613
				if "table" == _type_1 or "userdata" == _type_1 then -- 2613
					log = _obj_0.log -- 2613
				end -- 2613
			end -- 2613
			if code ~= nil and log ~= nil then -- 2613
				emit("AppCommand", code, log) -- 2614
				return { -- 2615
					success = true -- 2615
				} -- 2615
			end -- 2613
		end -- 2613
	end -- 2613
	return { -- 2612
		success = false -- 2612
	} -- 2612
end) -- 2612
HttpServer:post("/log/save", function() -- 2617
	local folder = ".download" -- 2618
	local fullLogFile = "dora_full_logs.txt" -- 2619
	local fullFolder = Path(Content.writablePath, folder) -- 2620
	Content:mkdir(fullFolder) -- 2621
	local logPath = Path(fullFolder, fullLogFile) -- 2622
	if App:saveLog(logPath) then -- 2623
		return { -- 2624
			success = true, -- 2624
			path = Path(folder, fullLogFile) -- 2624
		} -- 2624
	end -- 2623
	return { -- 2617
		success = false -- 2617
	} -- 2617
end) -- 2617
local tailLines -- 2626
tailLines = function(text, count) -- 2626
	local lines = { } -- 2627
	text = text:gsub("\r\n", "\n") -- 2628
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2629
		lines[#lines + 1] = line -- 2630
	end -- 2629
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2631
		table.remove(lines) -- 2632
	end -- 2631
	local start = math.max(1, #lines - count + 1) -- 2633
	local out = { } -- 2634
	for i = start, #lines do -- 2635
		out[#out + 1] = lines[i] -- 2636
	end -- 2635
	return table.concat(out, "\n") -- 2637
end -- 2626
HttpServer:post("/log", function(req) -- 2639
	local count = 100 -- 2640
	if req and req.body and req.body.count ~= nil then -- 2641
		count = req.body.count -- 2642
	end -- 2641
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2643
		return { -- 2644
			success = false, -- 2644
			message = "count must be a positive integer" -- 2644
		} -- 2644
	end -- 2643
	local folder = ".download" -- 2645
	local fullLogFile = "dora_full_logs.txt" -- 2646
	local fullFolder = Path(Content.writablePath, folder) -- 2647
	Content:mkdir(fullFolder) -- 2648
	local logPath = Path(fullFolder, fullLogFile) -- 2649
	if App:saveLog(logPath) then -- 2650
		local text = Content:load(logPath) -- 2651
		if text then -- 2652
			return { -- 2653
				success = true, -- 2653
				log = tailLines(text, count) -- 2653
			} -- 2653
		else -- 2655
			return { -- 2655
				success = false, -- 2655
				message = "failed to read log" -- 2655
			} -- 2655
		end -- 2652
	else -- 2657
		return { -- 2657
			success = false, -- 2657
			message = "failed to save log" -- 2657
		} -- 2657
	end -- 2650
	return { -- 2639
		success = false -- 2639
	} -- 2639
end) -- 2639
HttpServer:post("/yarn/check", function(req) -- 2659
	local yarncompile = require("yarncompile") -- 2660
	do -- 2661
		local _type_0 = type(req) -- 2661
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2661
		if _tab_0 then -- 2661
			local code -- 2661
			do -- 2661
				local _obj_0 = req.body -- 2661
				local _type_1 = type(_obj_0) -- 2661
				if "table" == _type_1 or "userdata" == _type_1 then -- 2661
					code = _obj_0.code -- 2661
				end -- 2661
			end -- 2661
			if code ~= nil then -- 2661
				local jsonObject = json.decode(code) -- 2662
				if jsonObject then -- 2662
					local errors = { } -- 2663
					local _list_0 = jsonObject.nodes -- 2664
					for _index_0 = 1, #_list_0 do -- 2664
						local node = _list_0[_index_0] -- 2664
						local title, body = node.title, node.body -- 2665
						local luaCode, err = yarncompile(body) -- 2666
						if not luaCode then -- 2666
							errors[#errors + 1] = title .. ":" .. err -- 2667
						end -- 2666
					end -- 2664
					return { -- 2668
						success = true, -- 2668
						syntaxError = table.concat(errors, "\n\n") -- 2668
					} -- 2668
				end -- 2662
			end -- 2661
		end -- 2661
	end -- 2661
	return { -- 2659
		success = false -- 2659
	} -- 2659
end) -- 2659
HttpServer:post("/yarn/check-file", function(req) -- 2670
	local yarncompile = require("yarncompile") -- 2671
	do -- 2672
		local _type_0 = type(req) -- 2672
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2672
		if _tab_0 then -- 2672
			local code -- 2672
			do -- 2672
				local _obj_0 = req.body -- 2672
				local _type_1 = type(_obj_0) -- 2672
				if "table" == _type_1 or "userdata" == _type_1 then -- 2672
					code = _obj_0.code -- 2672
				end -- 2672
			end -- 2672
			if code ~= nil then -- 2672
				local res, _, err = yarncompile(code, true) -- 2673
				if not res then -- 2673
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2674
					return { -- 2675
						success = false, -- 2675
						message = message, -- 2675
						line = line, -- 2675
						column = column, -- 2675
						node = node -- 2675
					} -- 2675
				end -- 2673
			end -- 2672
		end -- 2672
	end -- 2672
	return { -- 2670
		success = true -- 2670
	} -- 2670
end) -- 2670
getWaProjectDirFromFile = function(file) -- 2677
	local current -- 2678
	if Content:isdir(file) then -- 2678
		current = file -- 2678
	else -- 2678
		current = Path:getPath(file) -- 2678
	end -- 2678
	if current == "" then -- 2679
		return nil -- 2679
	end -- 2679
	repeat -- 2680
		local modPath = Path(current, "wa.mod") -- 2681
		if Content:exist(modPath) then -- 2682
			return current, modPath -- 2683
		end -- 2682
		local parent = Path:getPath(current) -- 2684
		if parent == "" or parent == current then -- 2685
			break -- 2685
		end -- 2685
		current = parent -- 2686
	until false -- 2680
	return nil -- 2688
end -- 2677
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2690
	do -- 2691
		local _type_0 = type(req) -- 2691
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2691
		if _tab_0 then -- 2691
			local path -- 2691
			do -- 2691
				local _obj_0 = req.body -- 2691
				local _type_1 = type(_obj_0) -- 2691
				if "table" == _type_1 or "userdata" == _type_1 then -- 2691
					path = _obj_0.path -- 2691
				end -- 2691
			end -- 2691
			if path ~= nil then -- 2691
				local projDir = getWaProjectDirFromFile(path) -- 2692
				if projDir then -- 2692
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2693
					if not Content:exist(sourceDoraPath) then -- 2694
						return { -- 2695
							success = false, -- 2695
							message = "missing dora template" -- 2695
						} -- 2695
					end -- 2694
					local targetVendorPath = Path(projDir, "vendor") -- 2696
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2697
					if not Content:exist(targetVendorPath) then -- 2698
						if not Content:mkdir(targetVendorPath) then -- 2699
							return { -- 2700
								success = false, -- 2700
								message = "failed to create vendor folder" -- 2700
							} -- 2700
						end -- 2699
					elseif not Content:isdir(targetVendorPath) then -- 2701
						return { -- 2702
							success = false, -- 2702
							message = "vendor path is not a folder" -- 2702
						} -- 2702
					end -- 2698
					if Content:exist(targetDoraPath) then -- 2703
						if not Content:remove(targetDoraPath) then -- 2704
							return { -- 2705
								success = false, -- 2705
								message = "failed to remove old dora" -- 2705
							} -- 2705
						end -- 2704
					end -- 2703
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2706
						return { -- 2707
							success = false, -- 2707
							message = "failed to copy dora" -- 2707
						} -- 2707
					end -- 2706
					return { -- 2708
						success = true -- 2708
					} -- 2708
				else -- 2710
					return { -- 2710
						success = false, -- 2710
						message = 'Wa file needs a project' -- 2710
					} -- 2710
				end -- 2692
			end -- 2691
		end -- 2691
	end -- 2691
	return { -- 2690
		success = false, -- 2690
		message = "invalid call" -- 2690
	} -- 2690
end) -- 2690
HttpServer:postSchedule("/wa/build", function(req) -- 2712
	do -- 2713
		local _type_0 = type(req) -- 2713
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2713
		if _tab_0 then -- 2713
			local path -- 2713
			do -- 2713
				local _obj_0 = req.body -- 2713
				local _type_1 = type(_obj_0) -- 2713
				if "table" == _type_1 or "userdata" == _type_1 then -- 2713
					path = _obj_0.path -- 2713
				end -- 2713
			end -- 2713
			if path ~= nil then -- 2713
				local projDir = getWaProjectDirFromFile(path) -- 2714
				if projDir then -- 2714
					local message = Wasm:buildWaAsync(projDir) -- 2715
					if message == "" then -- 2716
						return { -- 2717
							success = true -- 2717
						} -- 2717
					else -- 2719
						return { -- 2719
							success = false, -- 2719
							message = message -- 2719
						} -- 2719
					end -- 2716
				else -- 2721
					return { -- 2721
						success = false, -- 2721
						message = 'Wa file needs a project' -- 2721
					} -- 2721
				end -- 2714
			end -- 2713
		end -- 2713
	end -- 2713
	return { -- 2722
		success = false, -- 2722
		message = 'failed to build' -- 2722
	} -- 2722
end) -- 2712
HttpServer:postSchedule("/wa/format", function(req) -- 2724
	do -- 2725
		local _type_0 = type(req) -- 2725
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2725
		if _tab_0 then -- 2725
			local file -- 2725
			do -- 2725
				local _obj_0 = req.body -- 2725
				local _type_1 = type(_obj_0) -- 2725
				if "table" == _type_1 or "userdata" == _type_1 then -- 2725
					file = _obj_0.file -- 2725
				end -- 2725
			end -- 2725
			if file ~= nil then -- 2725
				local code = Wasm:formatWaAsync(file) -- 2726
				if code == "" then -- 2727
					return { -- 2728
						success = false -- 2728
					} -- 2728
				else -- 2730
					return { -- 2730
						success = true, -- 2730
						code = code -- 2730
					} -- 2730
				end -- 2727
			end -- 2725
		end -- 2725
	end -- 2725
	return { -- 2731
		success = false -- 2731
	} -- 2731
end) -- 2724
HttpServer:postSchedule("/wa/create", function(req) -- 2733
	do -- 2734
		local _type_0 = type(req) -- 2734
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2734
		if _tab_0 then -- 2734
			local path -- 2734
			do -- 2734
				local _obj_0 = req.body -- 2734
				local _type_1 = type(_obj_0) -- 2734
				if "table" == _type_1 or "userdata" == _type_1 then -- 2734
					path = _obj_0.path -- 2734
				end -- 2734
			end -- 2734
			if path ~= nil then -- 2734
				if not Content:exist(Path:getPath(path)) then -- 2735
					return { -- 2736
						success = false, -- 2736
						message = "target path not existed" -- 2736
					} -- 2736
				end -- 2735
				if Content:exist(path) then -- 2737
					return { -- 2738
						success = false, -- 2738
						message = "target project folder existed" -- 2738
					} -- 2738
				end -- 2737
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2739
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2740
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2741
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2742
					return { -- 2745
						success = false, -- 2745
						message = "missing template project" -- 2745
					} -- 2745
				end -- 2742
				if not Content:mkdir(path) then -- 2746
					return { -- 2747
						success = false, -- 2747
						message = "failed to create project folder" -- 2747
					} -- 2747
				end -- 2746
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2748
					Content:remove(path) -- 2749
					return { -- 2750
						success = false, -- 2750
						message = "failed to copy template" -- 2750
					} -- 2750
				end -- 2748
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2751
					Content:remove(path) -- 2752
					return { -- 2753
						success = false, -- 2753
						message = "failed to copy template" -- 2753
					} -- 2753
				end -- 2751
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2754
					Content:remove(path) -- 2755
					return { -- 2756
						success = false, -- 2756
						message = "failed to copy template" -- 2756
					} -- 2756
				end -- 2754
				return { -- 2757
					success = true -- 2757
				} -- 2757
			end -- 2734
		end -- 2734
	end -- 2734
	return { -- 2733
		success = false, -- 2733
		message = "invalid call" -- 2733
	} -- 2733
end) -- 2733
local tsSnapshotGlobs = { -- 2760
	"**/*.ts", -- 2760
	"**/*.tsx", -- 2761
	"**/*.lua", -- 2762
	"!**/.*/**", -- 2763
	"!**/node_modules/**", -- 2764
	"!**/CMakeFiles/**" -- 2765
} -- 2759
local luaRuntimeModules -- 2767
do -- 2767
	local modules = { } -- 2768
	for name in pairs(_compilerRuntimeModules or { }) do -- 2769
		modules[#modules + 1] = name -- 2770
	end -- 2769
	local _list_0 = (_loveCompilerModules and _loveCompilerModules() or { }) -- 2771
	for _index_0 = 1, #_list_0 do -- 2771
		local name = _list_0[_index_0] -- 2771
		modules[#modules + 1] = name -- 2772
	end -- 2771
	table.sort(modules) -- 2773
	luaRuntimeModules = modules -- 2774
end -- 2767
HttpServer:post("/ts/runtime-modules", function() -- 2776
	return { -- 2776
		success = true, -- 2776
		luaRuntimeModules = luaRuntimeModules, -- 2776
		assetPath = Content.assetPath -- 2776
	} -- 2776
end) -- 2776
local compilerDeclarationRoot -- 2778
compilerDeclarationRoot = function() -- 2778
	local locale -- 2779
	if App.locale:match('^zh') then -- 2779
		locale = 'zh-Hans' -- 2779
	else -- 2779
		locale = 'en' -- 2779
	end -- 2779
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2780
end -- 2778
local compilerDefaultLib -- 2782
compilerDefaultLib = function() -- 2782
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2782
end -- 2782
local _anon_func_8 = function(file) -- 2819
	local _val_0 = Path:getExt(file) -- 2819
	return "ts" == _val_0 or "tsx" == _val_0 -- 2819
end -- 2819
local collectTSVirtualFiles -- 2784
collectTSVirtualFiles = function(sourceRoot) -- 2784
	local files = { } -- 2785
	local seen = { } -- 2786
	local loaded = { } -- 2787
	local sliceStarted = App.runningTime -- 2790
	local addFile -- 2791
	addFile = function(file, moduleName, virtualFile) -- 2791
		if moduleName == nil then -- 2791
			moduleName = nil -- 2791
		end -- 2791
		if virtualFile == nil then -- 2791
			virtualFile = nil -- 2791
		end -- 2791
		local targetFile = virtualFile or file -- 2792
		do -- 2793
			local entry = seen[targetFile] -- 2793
			if entry then -- 2793
				if moduleName and moduleName ~= "" then -- 2794
					entry.moduleName = moduleName -- 2794
				end -- 2794
				return -- 2795
			end -- 2793
		end -- 2793
		if App.runningTime - sliceStarted >= 0.004 then -- 2796
			sleep() -- 2797
			sliceStarted = App.runningTime -- 2798
		end -- 2796
		if loaded[file] == nil then -- 2799
			loaded[file] = Content:load(file) or false -- 2800
		end -- 2799
		local content = loaded[file] -- 2801
		if content then -- 2801
			local entry = { -- 2802
				file = targetFile, -- 2802
				content = content -- 2802
			} -- 2802
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2803
				entry.sourcePath = file -- 2803
			end -- 2803
			if moduleName and moduleName ~= "" then -- 2804
				entry.moduleName = moduleName -- 2804
			end -- 2804
			seen[targetFile] = entry -- 2805
			files[#files + 1] = entry -- 2806
		end -- 2801
	end -- 2791
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2807
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2808
		local builtinPrefix -- 2810
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2810
			builtinPrefix = "Script/" -- 2811
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2812
			builtinPrefix = "" -- 2813
		else -- 2815
			builtinPrefix = nil -- 2815
		end -- 2810
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2816
		for _index_0 = 1, #_list_0 do -- 2816
			local subFile = _list_0[_index_0] -- 2816
			local file = Path(sourceRoot, subFile) -- 2817
			local moduleName = nil -- 2818
			if builtinPrefix and _anon_func_8(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2819
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2820
				if relative then -- 2820
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2821
				end -- 2820
			end -- 2819
			addFile(file, moduleName) -- 2822
		end -- 2816
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2823
		if Content:isdir(libraryRoot) then -- 2824
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2825
			for _index_0 = 1, #_list_1 do -- 2825
				local subFile = _list_1[_index_0] -- 2825
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2826
			end -- 2825
		end -- 2824
	end -- 2807
	local _list_0 = { -- 2827
		"Dev", -- 2827
		"Tools" -- 2827
	} -- 2827
	for _index_0 = 1, #_list_0 do -- 2827
		local namespace = _list_0[_index_0] -- 2827
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2828
		if Content:isdir(builtinRoot) then -- 2829
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2830
			for _index_1 = 1, #_list_1 do -- 2830
				local subFile = _list_1[_index_1] -- 2830
				local file = Path(builtinRoot, subFile) -- 2831
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2832
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2833
			end -- 2830
		end -- 2829
	end -- 2827
	local declarationRoot = compilerDeclarationRoot() -- 2834
	local _list_1 = Content:getFiles(declarationRoot) -- 2835
	for _index_0 = 1, #_list_1 do -- 2835
		local file = _list_1[_index_0] -- 2835
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2836
			local fullPath = Path(declarationRoot, file) -- 2837
			local moduleName = Path:getName(Path:getName(file)) -- 2838
			addFile(fullPath, moduleName) -- 2839
		end -- 2836
	end -- 2835
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2840
	local lualibBundleTarget -- 2841
	if sourceRoot then -- 2841
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2841
	else -- 2841
		lualibBundleTarget = "lualib_bundle.lua" -- 2841
	end -- 2841
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2842
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2843
	local _list_2 = Content:getFiles(lualibRoot) -- 2844
	for _index_0 = 1, #_list_2 do -- 2844
		local file = _list_2[_index_0] -- 2844
		if Path:getExt(file) == "lua" then -- 2845
			local virtualFile -- 2846
			if sourceRoot then -- 2846
				virtualFile = Path(sourceRoot, "lualib", file) -- 2846
			else -- 2846
				virtualFile = Path("lualib", file) -- 2846
			end -- 2846
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2847
		end -- 2845
	end -- 2844
	return files -- 2848
end -- 2784
local supportsCompilerWebView -- 2850
supportsCompilerWebView = function() -- 2850
	local _val_0 = App.platform -- 2850
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2850
end -- 2850
local projectCompilerScriptRoot -- 2851
projectCompilerScriptRoot = function(sourceRoot) -- 2851
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2852
		return nil -- 2852
	end -- 2852
	return GetProjectScriptRoot(sourceRoot) -- 2853
end -- 2851
local _anon_func_9 = function(file) -- 2857
	local _val_0 = Path:getExt(file) -- 2857
	return "ts" == _val_0 or "tsx" == _val_0 -- 2857
end -- 2857
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2855
	do -- 2856
		local _type_0 = type(req) -- 2856
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2856
		if _tab_0 then -- 2856
			local file -- 2856
			do -- 2856
				local _obj_0 = req.body -- 2856
				local _type_1 = type(_obj_0) -- 2856
				if "table" == _type_1 or "userdata" == _type_1 then -- 2856
					file = _obj_0.file -- 2856
				end -- 2856
			end -- 2856
			if file ~= nil then -- 2856
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_9(file)) then -- 2857
					return invalidArguments -- 2857
				end -- 2857
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2858
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2859
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2860
					return invalidArguments -- 2860
				end -- 2860
				return { -- 2862
					success = true, -- 2862
					projectRoot = snapshotRoot, -- 2863
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2864
					files = collectTSVirtualFiles(snapshotRoot), -- 2865
					luaRuntimeModules = luaRuntimeModules, -- 2866
					assetPath = Content.assetPath, -- 2867
					defaultLibFileName = compilerDefaultLib() -- 2868
				} -- 2861
			end -- 2856
		end -- 2856
	end -- 2856
	return invalidArguments -- 2855
end) -- 2855
local webIDECompilerReady = false -- 2870
local webIDEConnectionGeneration = 0 -- 2871
local tsProbeId = 0 -- 2872
local probeWebIDECompiler -- 2874
probeWebIDECompiler = function(isCancelled) -- 2874
	if HttpServer.wsConnectionCount == 0 then -- 2875
		return false -- 2875
	end -- 2875
	tsProbeId = tsProbeId + 1 -- 2876
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2877
	local generation = webIDEConnectionGeneration -- 2878
	local done, ready = false, false -- 2879
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2880
	local listener = Node() -- 2881
	listener:gslot("AppWS", function(event) -- 2882
		if event.type == "Receive" then -- 2883
			local res = json.decode(event.msg) -- 2884
			if res then -- 2884
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2885
					responses = responses + 1 -- 2886
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2887
					done = ready or responses >= expectedResponses -- 2888
				end -- 2885
			end -- 2884
		end -- 2883
	end) -- 2882
	emit("AppWS", "Send", json.encode({ -- 2889
		name = "TranspileTSProbe", -- 2889
		id = requestId -- 2889
	})) -- 2889
	local deadline = App.runningTime + 5 -- 2890
	wait(function() -- 2891
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2891
	end) -- 2891
	listener:removeFromParent() -- 2892
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2893
	if generation == webIDEConnectionGeneration then -- 2894
		webIDECompilerReady = ready -- 2894
	end -- 2894
	return ready -- 2895
end -- 2874
local compilerConnectionListener = Node() -- 2897
compilerConnectionListener:addTo(Director.systemUI) -- 2899
local _anon_func_10 = function(event) -- 2901
	local _val_0 = event.type -- 2901
	return "Open" == _val_0 or "Close" == _val_0 -- 2901
end -- 2901
compilerConnectionListener:gslot("AppWS", function(event) -- 2900
	if _anon_func_10(event) then -- 2901
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2902
		webIDECompilerReady = false -- 2903
		if HttpServer.wsConnectionCount > 0 then -- 2904
			return thread(function() -- 2905
				return probeWebIDECompiler() -- 2905
			end) -- 2905
		end -- 2904
	end -- 2901
end) -- 2900
local _anon_func_11 = function(res) -- 2973
	if res.success then -- 2973
		return "tool" -- 2973
	else -- 2973
		return res.failureKind -- 2973
	end -- 2973
end -- 2973
local transpileTSFileWithWebIDE -- 2907
do -- 2907
	local tsBuildRequestId = 0 -- 2908
	local webIDECompilerJobs = { } -- 2909
	local snapshotIds = setmetatable({ }, { -- 2910
		__mode = "k" -- 2910
	}) -- 2910
	local previousSnapshot = nil -- 2911
	local packFiles -- 2912
	packFiles = function(files, base) -- 2912
		local contents, contentIds, entries = { }, { }, { } -- 2913
		for _index_0 = 1, #files do -- 2914
			local entry = files[_index_0] -- 2914
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2915
			if base and base[file] == content then -- 2916
				entries[#entries + 1] = { -- 2917
					file = file, -- 2917
					moduleName = moduleName, -- 2917
					sourcePath = sourcePath, -- 2917
					unchanged = true -- 2917
				} -- 2917
				goto _continue_0 -- 2918
			end -- 2916
			local index = contentIds[content] -- 2919
			if not index then -- 2920
				index = #contents + 1 -- 2921
				contents[index] = content -- 2922
				contentIds[content] = index -- 2923
			end -- 2920
			entries[#entries + 1] = { -- 2924
				file = file, -- 2924
				moduleName = moduleName, -- 2924
				sourcePath = sourcePath, -- 2924
				index = index -- 2924
			} -- 2924
			::_continue_0:: -- 2915
		end -- 2914
		return { -- 2925
			contents = contents, -- 2925
			entries = entries -- 2925
		} -- 2925
	end -- 2912
	HttpServer:post("/ts/compiler-job", function(req) -- 2927
		do -- 2928
			local _type_0 = type(req) -- 2928
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2928
			if _tab_0 then -- 2928
				local id -- 2928
				do -- 2928
					local _obj_0 = req.body -- 2928
					local _type_1 = type(_obj_0) -- 2928
					if "table" == _type_1 or "userdata" == _type_1 then -- 2928
						id = _obj_0.id -- 2928
					end -- 2928
				end -- 2928
				if id ~= nil then -- 2928
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2929
					if job then -- 2929
						if not (req.body.packed == true) then -- 2930
							return job -- 2930
						end -- 2930
						local response = { } -- 2931
						for key, value in pairs(job) do -- 2932
							if not (key == "files") then -- 2933
								response[key] = value -- 2933
							end -- 2933
						end -- 2932
						local base = nil -- 2934
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2935
							base = previousSnapshot -- 2936
						end -- 2935
						response.packedFiles = packFiles(job.files, base and base.files) -- 2937
						response.packedFiles.baseId = base and base.id -- 2938
						local byPath = { } -- 2939
						local _list_0 = job.files -- 2940
						for _index_0 = 1, #_list_0 do -- 2940
							local entry = _list_0[_index_0] -- 2940
							byPath[entry.file] = entry.content -- 2941
						end -- 2940
						previousSnapshot = { -- 2942
							id = snapshotIds[job.files], -- 2942
							root = job.projectRoot, -- 2942
							files = byPath -- 2942
						} -- 2942
						return response -- 2943
					end -- 2929
				end -- 2928
			end -- 2928
		end -- 2928
		return { -- 2927
			success = false, -- 2927
			message = "TypeScript compiler job expired" -- 2927
		} -- 2927
	end) -- 2927
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2944
		if not probeWebIDECompiler(isCancelled) then -- 2945
			if isCancelled and isCancelled() then -- 2946
				return { -- 2947
					success = false, -- 2947
					file = file, -- 2947
					message = "build canceled", -- 2947
					interrupted = true -- 2947
				} -- 2947
			end -- 2946
			return { -- 2948
				success = false, -- 2948
				file = file, -- 2948
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2948
				failureKind = "tool" -- 2948
			} -- 2948
		end -- 2945
		tsBuildRequestId = tsBuildRequestId + 1 -- 2949
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2950
		snapshotIds[files] = snapshotIds[files] or requestId -- 2951
		local done = false -- 2952
		local result = nil -- 2953
		local phase = "receiving the source snapshot" -- 2954
		local deadline = App.runningTime + 90 -- 2955
		webIDECompilerJobs[requestId] = { -- 2956
			success = true, -- 2956
			file = file, -- 2956
			content = content, -- 2956
			projectRoot = sourceRoot, -- 2956
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2956
			files = files, -- 2956
			luaRuntimeModules = luaRuntimeModules, -- 2956
			assetPath = Content.assetPath, -- 2956
			defaultLibFileName = compilerDefaultLib() -- 2956
		} -- 2956
		local _ <close> = setmetatable({ }, { -- 2957
			__close = function() -- 2957
				webIDECompilerJobs[requestId] = nil -- 2957
			end -- 2957
		}) -- 2957
		local listener = Node() -- 2958
		listener:gslot("AppWS", function(event) -- 2959
			if event.type == "Receive" then -- 2960
				local res = json.decode(event.msg) -- 2961
				if res then -- 2961
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2962
						phase = "compiling TypeScript" -- 2963
						deadline = App.runningTime + 30 -- 2964
					end -- 2962
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 2965
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2966
							local luaFile = Path:replaceExt(file, "lua") -- 2967
							if Content:save(luaFile, res.luaCode) then -- 2968
								result = { -- 2969
									success = true, -- 2969
									file = file -- 2969
								} -- 2969
							else -- 2971
								result = { -- 2971
									success = false, -- 2971
									file = file, -- 2971
									message = "failed to save " .. tostring(luaFile) -- 2971
								} -- 2971
							end -- 2968
						else -- 2973
							result = { -- 2973
								success = false, -- 2973
								file = file, -- 2973
								message = res.message or "Compiler returned no Lua output", -- 2973
								failureKind = _anon_func_11(res) -- 2973
							} -- 2973
						end -- 2966
						done = true -- 2974
					end -- 2965
				end -- 2961
			end -- 2960
		end) -- 2959
		emit("AppWS", "Send", json.encode({ -- 2975
			name = "TranspileTS", -- 2975
			id = requestId, -- 2975
			snapshotViaHttp = true, -- 2975
			snapshotId = snapshotIds[files], -- 2975
			file = file -- 2975
		})) -- 2975
		wait(function() -- 2976
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2976
		end) -- 2976
		listener:removeFromParent() -- 2977
		if not done then -- 2978
			webIDECompilerReady = false -- 2979
			if isCancelled and isCancelled() then -- 2980
				return { -- 2981
					success = false, -- 2981
					file = file, -- 2981
					message = "build canceled", -- 2981
					interrupted = true -- 2981
				} -- 2981
			end -- 2980
			local message -- 2982
			if HttpServer.wsConnectionCount == 0 then -- 2982
				message = "Web IDE disconnected during TypeScript build" -- 2983
			else -- 2985
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 2985
			end -- 2982
			return { -- 2986
				success = false, -- 2986
				file = file, -- 2986
				message = message, -- 2986
				failureKind = "tool" -- 2986
			} -- 2986
		end -- 2978
		return result -- 2987
	end -- 2944
end -- 2907
local compilerReadyTimeout <const> = 15 -- 2989
local compilerBuildTimeout <const> = 30 -- 2990
local compilerIdleCloseSeconds <const> = 8 -- 2991
local compilerReady = false -- 2992
local compilerRequested = false -- 2993
local compilerFailure = nil -- 2994
local compilerUsers = 0 -- 2995
local compilerCloseGeneration = 0 -- 2996
local compilerJobId = 0 -- 2997
local compilerJobs = { } -- 2998
local compilerResults = { } -- 2999
local compilerInFlight = { } -- 3000
HttpServer:post("/compiler/ready", function() -- 3002
	if not compilerRequested then -- 3003
		return { -- 3003
			success = false -- 3003
		} -- 3003
	end -- 3003
	compilerReady = true -- 3004
	return { -- 3005
		success = true -- 3005
	} -- 3005
end) -- 3002
HttpServer:post("/compiler/failure", function(req) -- 3007
	if not compilerRequested then -- 3008
		return { -- 3008
			success = false -- 3008
		} -- 3008
	end -- 3008
	do -- 3009
		local _type_0 = type(req) -- 3009
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3009
		if _tab_0 then -- 3009
			local message -- 3009
			do -- 3009
				local _obj_0 = req.body -- 3009
				local _type_1 = type(_obj_0) -- 3009
				if "table" == _type_1 or "userdata" == _type_1 then -- 3009
					message = _obj_0.message -- 3009
				end -- 3009
			end -- 3009
			if message ~= nil then -- 3009
				if type(message) == "string" then -- 3010
					compilerFailure = message -- 3011
					compilerReady = false -- 3012
					return { -- 3013
						success = true -- 3013
					} -- 3013
				end -- 3010
			end -- 3009
		end -- 3009
	end -- 3009
	return { -- 3007
		success = false -- 3007
	} -- 3007
end) -- 3007
HttpServer:postSchedule("/compiler/poll", function() -- 3015
	if not compilerRequested then -- 3016
		return { -- 3016
			success = false -- 3016
		} -- 3016
	end -- 3016
	compilerReady = true -- 3017
	local deadline = App.runningTime + 5 -- 3018
	wait(function() -- 3019
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3019
	end) -- 3019
	if not (compilerRequested and not compilerFailure) then -- 3020
		return { -- 3020
			success = false -- 3020
		} -- 3020
	end -- 3020
	local job = table.remove(compilerJobs, 1) -- 3021
	if job then -- 3022
		compilerInFlight[job.id] = true -- 3023
	end -- 3022
	return { -- 3024
		success = true, -- 3024
		job = job -- 3024
	} -- 3024
end) -- 3015
HttpServer:post("/compiler/result", function(req) -- 3026
	do -- 3027
		local _type_0 = type(req) -- 3027
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3027
		if _tab_0 then -- 3027
			local body = req.body -- 3027
			if body ~= nil then -- 3027
				local id = body.id -- 3028
				if not (id and compilerInFlight[id]) then -- 3029
					return { -- 3029
						success = false, -- 3029
						message = "invalid compiler job" -- 3029
					} -- 3029
				end -- 3029
				compilerInFlight[id] = nil -- 3030
				compilerResults[id] = body -- 3031
				return { -- 3032
					success = true -- 3032
				} -- 3032
			end -- 3027
		end -- 3027
	end -- 3027
	return { -- 3026
		success = false -- 3026
	} -- 3026
end) -- 3026
local acquireCompiler -- 3034
acquireCompiler = function() -- 3034
	compilerUsers = compilerUsers + 1 -- 3035
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3036
	if not compilerRequested then -- 3037
		compilerRequested = true -- 3038
		compilerReady = false -- 3039
		compilerFailure = nil -- 3040
		return emit("AppWebView", "/compiler.html", true) -- 3041
	end -- 3037
end -- 3034
local releaseCompiler -- 3043
releaseCompiler = function() -- 3043
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3044
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3045
	if not (compilerUsers == 0) then -- 3046
		return -- 3046
	end -- 3046
	local closeGeneration = compilerCloseGeneration -- 3047
	return thread(function() -- 3048
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3049
		wait(function() -- 3050
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3051
		end) -- 3050
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3056
			compilerRequested = false -- 3057
			compilerReady = false -- 3058
			return emit("AppWebView", "/compiler.html", false) -- 3059
		end -- 3056
	end) -- 3048
end -- 3043
local removeCompilerJob -- 3061
removeCompilerJob = function(id) -- 3061
	for index = #compilerJobs, 1, -1 do -- 3062
		if compilerJobs[index].id == id then -- 3063
			table.remove(compilerJobs, index) -- 3064
		end -- 3063
	end -- 3062
	compilerInFlight[id] = nil -- 3065
	compilerResults[id] = nil -- 3066
end -- 3061
local transpileTSFileWithCompiler -- 3068
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3068
	acquireCompiler() -- 3069
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3070
	wait(function() -- 3071
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3071
	end) -- 3071
	if not compilerReady then -- 3072
		releaseCompiler() -- 3073
		if isCancelled and isCancelled() then -- 3074
			return { -- 3075
				success = false, -- 3075
				file = file, -- 3075
				message = "build canceled", -- 3075
				interrupted = true -- 3075
			} -- 3075
		end -- 3074
		return { -- 3076
			success = false, -- 3076
			file = file, -- 3076
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3076
			failureKind = "tool" -- 3076
		} -- 3076
	end -- 3072
	compilerJobId = compilerJobId + 1 -- 3077
	local jobId = compilerJobId -- 3078
	compilerJobs[#compilerJobs + 1] = { -- 3080
		id = jobId, -- 3080
		file = file, -- 3081
		content = content, -- 3082
		projectRoot = sourceRoot, -- 3083
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3084
		files = files, -- 3085
		luaRuntimeModules = luaRuntimeModules, -- 3086
		assetPath = Content.assetPath, -- 3087
		defaultLibFileName = compilerDefaultLib() -- 3088
	} -- 3079
	local deadline = App.runningTime + compilerBuildTimeout -- 3089
	wait(function() -- 3090
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3090
	end) -- 3090
	local response = compilerResults[jobId] -- 3091
	removeCompilerJob(jobId) -- 3092
	releaseCompiler() -- 3093
	if not response then -- 3094
		if isCancelled and isCancelled() then -- 3095
			return { -- 3096
				success = false, -- 3096
				file = file, -- 3096
				message = "build canceled", -- 3096
				interrupted = true -- 3096
			} -- 3096
		end -- 3095
		return { -- 3097
			success = false, -- 3097
			file = file, -- 3097
			message = compilerFailure or "TypeScript transpile timed out", -- 3097
			failureKind = "tool" -- 3097
		} -- 3097
	end -- 3094
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3098
		local luaFile = Path:replaceExt(file, "lua") -- 3099
		if Content:save(luaFile, response.luaCode) then -- 3100
			return { -- 3101
				success = true, -- 3101
				file = file -- 3101
			} -- 3101
		end -- 3100
		return { -- 3102
			success = false, -- 3102
			file = file, -- 3102
			message = "failed to save " .. tostring(luaFile) -- 3102
		} -- 3102
	end -- 3098
	return { -- 3103
		success = false, -- 3103
		file = file, -- 3103
		message = response.message or "TypeScript transpile failed" -- 3103
	} -- 3103
end -- 3068
local compilerFailureListener = Node() -- 3105
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3106
	compilerFailure = message -- 3107
	compilerReady = false -- 3108
end) -- 3106
local transpileTSFile -- 3110
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3110
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3111
	files = files or collectTSVirtualFiles(sourceRoot) -- 3112
	if HttpServer.wsConnectionCount > 0 then -- 3113
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3114
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3115
			return result -- 3115
		end -- 3115
		webIDECompilerReady = false -- 3116
	end -- 3113
	if supportsCompilerWebView() then -- 3117
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3118
	end -- 3117
	return { -- 3119
		success = false, -- 3119
		file = file, -- 3119
		message = "Web IDE compiler not connected", -- 3119
		failureKind = "tool" -- 3119
	} -- 3119
end -- 3110
local buildTypeScriptFiles -- 3121
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3121
	local messages = { } -- 3122
	local recordResult -- 3123
	recordResult = function(result) -- 3123
		messages[#messages + 1] = result -- 3124
		if onResult then -- 3125
			return onResult(result) -- 3125
		end -- 3125
	end -- 3123
	local fileData = { } -- 3126
	for _index_0 = 1, #files do -- 3127
		local file = files[_index_0] -- 3127
		if "d" == Path:getExt(Path:getName(file)) then -- 3128
			goto _continue_0 -- 3128
		end -- 3128
		local content = Content:load(file) -- 3129
		if content then -- 3129
			if content:match("^%s*<%?xml") then -- 3130
				goto _continue_0 -- 3130
			end -- 3130
			fileData[file] = content -- 3131
			emit("AppWS", "Send", json.encode({ -- 3132
				name = "UpdateFile", -- 3132
				file = file, -- 3132
				exists = true, -- 3132
				content = content, -- 3132
				projectRoot = sourceRoot -- 3132
			})) -- 3132
		else -- 3134
			recordResult({ -- 3134
				success = false, -- 3134
				file = file, -- 3134
				message = "failed to read file" -- 3134
			}) -- 3134
		end -- 3129
		::_continue_0:: -- 3128
	end -- 3127
	if next(fileData) then -- 3135
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3136
		for file, content in pairs(fileData) do -- 3137
			if isCancelled and isCancelled() then -- 3138
				break -- 3138
			end -- 3138
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3139
		end -- 3137
	end -- 3135
	return messages -- 3140
end -- 3121
local _anon_func_12 = function(message, title) -- 3149
	if message then -- 3149
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3149
	else -- 3149
		return "Failed to build " .. tostring(title) -- 3149
	end -- 3149
end -- 3149
local logTypeScriptBuildResult -- 3142
logTypeScriptBuildResult = function(result) -- 3142
	local file = result.file -- 3143
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3144
	if result.success then -- 3145
		return Log("Info", "Built " .. tostring(title)) -- 3146
	else -- 3148
		local message = result.message -- 3148
		return Log("Error", _anon_func_12(message, title)) -- 3149
	end -- 3145
end -- 3142
local buildTypeScriptBatchWithLog -- 3151
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3151
	if #files == 0 then -- 3152
		return { } -- 3152
	end -- 3152
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3153
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3154
end -- 3151
local _anon_func_13 = function(getProjectDirFromFile, isDir, path) -- 3168
	if isDir then -- 3168
		return path -- 3168
	else -- 3168
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3168
	end -- 3168
end -- 3168
local _anon_func_14 = function(path) -- 3171
	local _val_0 = Path:getExt(path) -- 3171
	return "ts" == _val_0 or "tsx" == _val_0 -- 3171
end -- 3171
local _anon_func_15 = function(file) -- 3176
	local _val_0 = Path:getExt(file) -- 3176
	return "ts" == _val_0 or "tsx" == _val_0 -- 3176
end -- 3176
local _anon_func_16 = function(file) -- 3182
	local _val_0 = Path:getExt(file) -- 3182
	return "ts" == _val_0 or "tsx" == _val_0 -- 3182
end -- 3182
HttpServer:postSchedule("/ts/build", function(req) -- 3156
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3157
	local buildSucceeded = false -- 3158
	local _ <close> = setmetatable({ }, { -- 3159
		__close = function() -- 3159
			return finishUpdate(buildSucceeded) -- 3159
		end -- 3159
	}) -- 3159
	do -- 3160
		local _type_0 = type(req) -- 3160
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3160
		if _tab_0 then -- 3160
			local path -- 3160
			do -- 3160
				local _obj_0 = req.body -- 3160
				local _type_1 = type(_obj_0) -- 3160
				if "table" == _type_1 or "userdata" == _type_1 then -- 3160
					path = _obj_0.path -- 3160
				end -- 3160
			end -- 3160
			if path ~= nil then -- 3160
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3161
					return { -- 3162
						success = false, -- 3162
						message = "Web IDE not connected" -- 3162
					} -- 3162
				end -- 3161
				local projectRoot = req.body.projectRoot -- 3163
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3164
				if not Content:exist(path) then -- 3165
					return { -- 3166
						success = false, -- 3166
						message = "path not existed" -- 3166
					} -- 3166
				end -- 3165
				local isDir = Content:isdir(path) -- 3167
				sourceRoot = sourceRoot or _anon_func_13(getProjectDirFromFile, isDir, path) -- 3168
				local messages = { } -- 3169
				if not isDir then -- 3170
					if not (_anon_func_14(path)) then -- 3171
						return { -- 3171
							success = false, -- 3171
							message = "expecting a TypeScript file" -- 3171
						} -- 3171
					end -- 3171
					messages = buildTypeScriptFiles({ -- 3172
						path -- 3172
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3172
				else -- 3173
					local selected = req.body.files -- 3173
					if selected then -- 3173
						if not (type(selected) == "table") then -- 3174
							return { -- 3174
								success = false, -- 3174
								message = "invalid TypeScript targets" -- 3174
							} -- 3174
						end -- 3174
						for _index_0 = 1, #selected do -- 3175
							local file = selected[_index_0] -- 3175
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_15(file)) then -- 3176
								return { -- 3177
									success = false, -- 3177
									message = "TypeScript target must be inside the build directory" -- 3177
								} -- 3177
							end -- 3176
						end -- 3175
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3178
					else -- 3180
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3180
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3181
							"!**/.*/**" -- 3181
						}) -- 3181
						for _index_0 = 1, #_list_0 do -- 3181
							local unit = _list_0[_index_0] -- 3181
							local files -- 3182
							do -- 3182
								local _accum_0 = { } -- 3182
								local _len_0 = 1 -- 3182
								local _list_1 = unit.files -- 3182
								for _index_1 = 1, #_list_1 do -- 3182
									local file = _list_1[_index_1] -- 3182
									if _anon_func_16(file) then -- 3182
										_accum_0[_len_0] = file -- 3182
										_len_0 = _len_0 + 1 -- 3182
									end -- 3182
								end -- 3182
								files = _accum_0 -- 3182
							end -- 3182
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3183
							for _index_1 = 1, #_list_1 do -- 3183
								local result = _list_1[_index_1] -- 3183
								messages[#messages + 1] = result -- 3184
							end -- 3183
						end -- 3181
					end -- 3173
				end -- 3170
				local success = true -- 3185
				for _index_0 = 1, #messages do -- 3186
					local item = messages[_index_0] -- 3186
					if not item.success then -- 3187
						success = false -- 3188
					end -- 3187
				end -- 3186
				local message = nil -- 3189
				if not success then -- 3190
					message = "TypeScript compilation failed" -- 3190
				end -- 3190
				buildSucceeded = success -- 3191
				return { -- 3192
					success = success, -- 3192
					messages = messages, -- 3192
					message = message -- 3192
				} -- 3192
			end -- 3160
		end -- 3160
	end -- 3160
	return { -- 3156
		success = false -- 3156
	} -- 3156
end) -- 3156
HttpServer:post("/download", function(req) -- 3194
	do -- 3195
		local _type_0 = type(req) -- 3195
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3195
		if _tab_0 then -- 3195
			local url -- 3195
			do -- 3195
				local _obj_0 = req.body -- 3195
				local _type_1 = type(_obj_0) -- 3195
				if "table" == _type_1 or "userdata" == _type_1 then -- 3195
					url = _obj_0.url -- 3195
				end -- 3195
			end -- 3195
			local target -- 3195
			do -- 3195
				local _obj_0 = req.body -- 3195
				local _type_1 = type(_obj_0) -- 3195
				if "table" == _type_1 or "userdata" == _type_1 then -- 3195
					target = _obj_0.target -- 3195
				end -- 3195
			end -- 3195
			if url ~= nil and target ~= nil then -- 3195
				local Entry = require("Script.Dev.Entry") -- 3196
				Entry.downloadFile(url, target) -- 3197
				return { -- 3198
					success = true -- 3198
				} -- 3198
			end -- 3195
		end -- 3195
	end -- 3195
	return { -- 3194
		success = false -- 3194
	} -- 3194
end) -- 3194
local isDesktopPlatform -- 3200
isDesktopPlatform = function() -- 3200
	local _val_0 = App.platform -- 3201
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3201
end -- 3200
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3203
local nativeIDEListener = Node() -- 3204
nativeIDEListener:addTo(Director.systemUI) -- 3205
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3206
	nativeIDEState, nativeIDEMessage = state, message -- 3207
end) -- 3206
local _anon_func_17 = function() -- 3210
	local _val_0 = App.platform -- 3210
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3210
end -- 3210
HttpServer:post("/ide", function(req) -- 3209
	if not (_anon_func_17()) then -- 3210
		return { -- 3210
			success = false, -- 3210
			message = "Native IDE is unavailable" -- 3210
		} -- 3210
	end -- 3210
	if not App.webIDEEnabled then -- 3211
		return { -- 3211
			success = false, -- 3211
			message = "Embedded Web IDE is disabled" -- 3211
		} -- 3211
	end -- 3211
	do -- 3212
		local _type_0 = type(req) -- 3212
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3212
		if _tab_0 then -- 3212
			local action -- 3212
			do -- 3212
				local _obj_0 = req.body -- 3212
				local _type_1 = type(_obj_0) -- 3212
				if "table" == _type_1 or "userdata" == _type_1 then -- 3212
					action = _obj_0.action -- 3212
				end -- 3212
			end -- 3212
			if action ~= nil then -- 3212
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3213
					emit("AppWebView", "/ide/" .. action, true) -- 3214
					return { -- 3215
						success = true -- 3215
					} -- 3215
				end -- 3213
			end -- 3212
		end -- 3212
	end -- 3212
	return { -- 3209
		success = false, -- 3209
		message = "invalid IDE action" -- 3209
	} -- 3209
end) -- 3209
local _anon_func_18 = function() -- 3231
	local _val_0 = App.platform -- 3231
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3231
end -- 3231
local getServerStatus -- 3217
getServerStatus = function() -- 3217
	local Entry = require("Script.Dev.Entry") -- 3218
	local running = Entry.getCurrentEntryStatus() -- 3219
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3220
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3221
	return { -- 3223
		success = true, -- 3223
		platform = App.platform, -- 3224
		locale = App.locale, -- 3225
		version = App.version, -- 3226
		url = "http://localhost:8866", -- 3227
		wsConnectionCount = wsConnectionCount, -- 3228
		webIDEConnected = wsConnectionCount > 0, -- 3229
		nativeIDE = { -- 3231
			supported = _anon_func_18(), -- 3231
			enabled = App.webIDEEnabled, -- 3232
			state = nativeIDEState, -- 3233
			message = nativeIDEMessage -- 3234
		}, -- 3230
		typescriptCompiler = { -- 3236
			webIDEReady = webIDECompilerReady, -- 3236
			webIDEGeneration = webIDEConnectionGeneration, -- 3237
			embeddedSupported = supportsCompilerWebView(), -- 3238
			embeddedRequested = compilerRequested, -- 3239
			embeddedReady = compilerReady, -- 3240
			users = compilerUsers, -- 3241
			queuedJobs = #compilerJobs, -- 3242
			failure = compilerFailure -- 3243
		}, -- 3235
		assetPath = Content.assetPath, -- 3244
		writablePath = Content.writablePath, -- 3245
		appPath = Content.appPath, -- 3246
		waTemplateReady = waTemplateReady, -- 3247
		running = running -- 3248
	} -- 3222
end -- 3217
HttpServer:post("/status", function() -- 3251
	return getServerStatus() -- 3252
end) -- 3251
HttpServer:postSchedule("/doctor/fix", function(req) -- 3254
	do -- 3255
		local _type_0 = type(req) -- 3255
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3255
		if _tab_0 then -- 3255
			local openWebIDE -- 3255
			do -- 3255
				local _obj_0 = req.body -- 3255
				local _type_1 = type(_obj_0) -- 3255
				if "table" == _type_1 or "userdata" == _type_1 then -- 3255
					openWebIDE = _obj_0.openWebIDE -- 3255
				end -- 3255
			end -- 3255
			if openWebIDE ~= nil then -- 3255
				if not openWebIDE then -- 3256
					return { -- 3257
						success = false, -- 3257
						message = "nothing to fix" -- 3257
					} -- 3257
				end -- 3256
				local status = getServerStatus() -- 3258
				if status.webIDEConnected then -- 3259
					return { -- 3260
						success = true, -- 3260
						fixed = false, -- 3260
						message = "Web IDE already connected.", -- 3260
						status = status -- 3260
					} -- 3260
				end -- 3259
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3261
				if waitSeconds > 0 then -- 3262
					local deadline = os.time() + waitSeconds -- 3263
					repeat -- 3264
						sleep(0.2) -- 3265
						status = getServerStatus() -- 3266
						if status.webIDEConnected then -- 3267
							return { -- 3268
								success = true, -- 3268
								fixed = false, -- 3268
								reconnected = true, -- 3268
								message = "Web IDE reconnected.", -- 3268
								status = status -- 3268
							} -- 3268
						end -- 3267
					until os.time() >= deadline -- 3264
				end -- 3262
				if not isDesktopPlatform() then -- 3270
					return { -- 3271
						success = false, -- 3271
						message = "opening Web IDE is only supported on desktop platforms", -- 3271
						status = status -- 3271
					} -- 3271
				end -- 3270
				local url = "http://localhost:8866" -- 3272
				App:openURL(url) -- 3273
				status.openedURL = url -- 3274
				return { -- 3275
					success = true, -- 3275
					fixed = true, -- 3275
					message = "Opened Web IDE in the local browser.", -- 3275
					url = url, -- 3275
					status = status -- 3275
				} -- 3275
			end -- 3255
		end -- 3255
	end -- 3255
	return { -- 3254
		success = false, -- 3254
		message = "invalid call" -- 3254
	} -- 3254
end) -- 3254
local status = { } -- 3277
_module_0 = status -- 3278
status.transpileTSFile = transpileTSFile -- 3280
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3281
HttpServer:post("/build/plan", function(req) -- 3283
	do -- 3284
		local _type_0 = type(req) -- 3284
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3284
		if _tab_0 then -- 3284
			local path -- 3284
			do -- 3284
				local _obj_0 = req.body -- 3284
				local _type_1 = type(_obj_0) -- 3284
				if "table" == _type_1 or "userdata" == _type_1 then -- 3284
					path = _obj_0.path -- 3284
				end -- 3284
			end -- 3284
			if path ~= nil then -- 3284
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3285
					return invalidArguments -- 3285
				end -- 3285
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3286
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3287
				do -- 3288
					local _exp_0 = req.body.mode -- 3288
					if "editor" == _exp_0 then -- 3289
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3290
							return invalidArguments -- 3290
						end -- 3290
						return { -- 3291
							success = true, -- 3291
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3291
						} -- 3291
					elseif "cli" == _exp_0 then -- 3292
						return { -- 3293
							success = true, -- 3293
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3293
								"!**/API/**", -- 3293
								"!**/build/**", -- 3293
								"!**/dist/**", -- 3293
								"!**/target/**", -- 3293
								"!**/vendor/**" -- 3293
							}) -- 3293
						} -- 3293
					end -- 3288
				end -- 3288
				return { -- 3294
					success = true, -- 3294
					units = BuildPlan.planDirectoryBuild(path, project) -- 3294
				} -- 3294
			end -- 3284
		end -- 3284
	end -- 3284
	return invalidArguments -- 3283
end) -- 3283
HttpServer:postSchedule("/godot/project", function(req) -- 3297
	do -- 3298
		local _type_0 = type(req) -- 3298
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3298
		if _tab_0 then -- 3298
			local path -- 3298
			do -- 3298
				local _obj_0 = req.body -- 3298
				local _type_1 = type(_obj_0) -- 3298
				if "table" == _type_1 or "userdata" == _type_1 then -- 3298
					path = _obj_0.path -- 3298
				end -- 3298
			end -- 3298
			if path ~= nil then -- 3298
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3299
					return invalidArguments -- 3299
				end -- 3299
				local releaseAgent = AgentHost.acquire() -- 3300
				local _ <close> = setmetatable({ }, { -- 3301
					__close = function() -- 3301
						return releaseAgent() -- 3301
					end -- 3301
				}) -- 3301
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3302
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3303
				if not project then -- 3304
					return { -- 3304
						success = true, -- 3304
						found = false -- 3304
					} -- 3304
				end -- 3304
				if not (req.body.build == true) then -- 3305
					return { -- 3305
						success = true, -- 3305
						found = true, -- 3305
						projectRoot = project -- 3305
					} -- 3305
				end -- 3305
				local result -- 3306
				local promise = GodotBuild.buildGodotProject(project) -- 3307
				local onFulfilled -- 3308
				onFulfilled = function(_, value) -- 3308
					result = value -- 3309
				end -- 3308
				local onRejected -- 3310
				onRejected = function(_, err) -- 3310
					result = { -- 3311
						success = false, -- 3311
						message = tostring(err) -- 3311
					} -- 3311
				end -- 3310
				promise["then"](promise, onFulfilled, onRejected) -- 3312
				wait(function() -- 3313
					return result ~= nil -- 3313
				end) -- 3313
				result.found = true -- 3314
				result.projectRoot = project -- 3315
				return result -- 3316
			end -- 3298
		end -- 3298
	end -- 3298
	return invalidArguments -- 3297
end) -- 3297
status.buildAsync = function(path, projectRoot) -- 3318
	if projectRoot == nil then -- 3318
		projectRoot = nil -- 3318
	end -- 3318
	if not Content:exist(path) then -- 3319
		return { -- 3320
			success = false, -- 3320
			file = path, -- 3320
			message = "file not existed" -- 3320
		} -- 3320
	end -- 3319
	do -- 3321
		local _exp_0 = Path:getExt(path) -- 3321
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3321
			if '' == Path:getExt(Path:getName(path)) then -- 3322
				local content = Content:loadAsync(path) -- 3323
				if content then -- 3323
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3324
					if resultCodes then -- 3325
						return { -- 3326
							success = true, -- 3326
							file = path -- 3326
						} -- 3326
					else -- 3328
						return { -- 3328
							success = false, -- 3328
							file = path, -- 3328
							message = err -- 3328
						} -- 3328
					end -- 3325
				end -- 3323
			end -- 3322
		elseif "lua" == _exp_0 then -- 3329
			local content = Content:loadAsync(path) -- 3330
			if content then -- 3330
				do -- 3331
					local isTIC80 = CheckTIC80Code(content) -- 3331
					if isTIC80 then -- 3331
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3332
					end -- 3331
				end -- 3331
				local success, info -- 3333
				do -- 3333
					local _obj_0 = luaCheck(path, content) -- 3333
					success, info = _obj_0.success, _obj_0.info -- 3333
				end -- 3333
				if success then -- 3334
					return { -- 3335
						success = true, -- 3335
						file = path -- 3335
					} -- 3335
				elseif info and #info > 0 then -- 3336
					local messages = { } -- 3337
					for _index_0 = 1, #info do -- 3338
						local _des_0 = info[_index_0] -- 3338
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3338
						local lineText = "" -- 3339
						if line then -- 3340
							local currentLine = 1 -- 3341
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3342
								if currentLine == line then -- 3343
									lineText = text -- 3344
									break -- 3345
								end -- 3343
								currentLine = currentLine + 1 -- 3346
							end -- 3342
						end -- 3340
						if line then -- 3347
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3348
						else -- 3350
							messages[#messages + 1] = message -- 3350
						end -- 3347
					end -- 3338
					return { -- 3351
						success = false, -- 3351
						file = path, -- 3351
						message = table.concat(messages, "\n") -- 3351
					} -- 3351
				else -- 3353
					return { -- 3353
						success = false, -- 3353
						file = path, -- 3353
						message = "lua check failed" -- 3353
					} -- 3353
				end -- 3334
			end -- 3330
		elseif "yarn" == _exp_0 then -- 3354
			local content = Content:loadAsync(path) -- 3355
			if content then -- 3355
				local res, _, err = yarncompile(content, true) -- 3356
				if res then -- 3356
					return { -- 3357
						success = true, -- 3357
						file = path -- 3357
					} -- 3357
				else -- 3359
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3359
					local lineText = "" -- 3360
					if line then -- 3361
						local currentLine = 1 -- 3362
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3363
							if currentLine == line then -- 3364
								lineText = text -- 3365
								break -- 3366
							end -- 3364
							currentLine = currentLine + 1 -- 3367
						end -- 3363
					end -- 3361
					if node ~= "" then -- 3368
						node = "node: " .. tostring(node) .. ", " -- 3369
					else -- 3370
						node = "" -- 3370
					end -- 3368
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3371
					return { -- 3372
						success = false, -- 3372
						file = path, -- 3372
						message = message -- 3372
					} -- 3372
				end -- 3356
			end -- 3355
		end -- 3321
	end -- 3321
	return { -- 3373
		success = false, -- 3373
		file = path, -- 3373
		message = "invalid file to build" -- 3373
	} -- 3373
end -- 3318
HttpServer:postSchedule("/git/commit-files", function(req) -- 3375
	do -- 3376
		local _type_0 = type(req) -- 3376
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3376
		if _tab_0 then -- 3376
			local body = req.body -- 3376
			if body ~= nil then -- 3376
				local repoPath, commit = body.repoPath, body.commit -- 3377
				if gitInvalidRepoPath(repoPath) then -- 3378
					return { -- 3378
						success = false, -- 3378
						message = "invalid repoPath" -- 3378
					} -- 3378
				end -- 3378
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3379
					return { -- 3379
						success = false, -- 3379
						message = "invalid commit" -- 3379
					} -- 3379
				end -- 3379
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3380
				if not res.success then -- 3381
					return res -- 3381
				end -- 3381
				return { -- 3382
					success = true, -- 3382
					status = res.status, -- 3382
					data = res.status and res.status.data -- 3382
				} -- 3382
			end -- 3376
		end -- 3376
	end -- 3376
	return invalidArguments -- 3375
end) -- 3375
Director.systemScheduler:schedule(once(function() -- 3386
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3387
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3388
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3389
		local storedAsset -- 3392
		storedAsset = function(file) -- 3392
			if Content:exist(file) then -- 3393
				return Content:load(file) -- 3394
			elseif Content:exist(file .. ".gz") then -- 3395
				return Content:load(file .. ".gz") -- 3396
			else -- 3397
				return "" -- 3397
			end -- 3393
		end -- 3392
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3398
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3399
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3400
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3401
		local readyContent = table.concat({ -- 3403
			App.version, -- 3403
			storedAsset(doraWeb), -- 3404
			storedAsset(heavyAssets), -- 3405
			storedAsset(runtimeIndex), -- 3406
			storedAsset(compilerIndex), -- 3407
			storedAsset(manifest) -- 3408
		}, "\n") -- 3402
		local needReload -- 3410
		if Content:exist(doraReady) then -- 3410
			needReload = readyContent ~= Content:load(doraReady) -- 3411
		else -- 3412
			needReload = true -- 3412
		end -- 3410
		if needReload then -- 3413
			Content:remove(Path(Content.appPath, ".www")) -- 3414
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3415
			Content:save(doraReady, readyContent) -- 3419
			print("Dora Dora is ready!") -- 3420
		end -- 3413
	end -- 3389
	if App.platform == "Emscripten" then -- 3421
		status.url = nil -- 3422
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3423
	end -- 3421
	HttpServer:clearStaticCacheControls() -- 3424
	HttpServer:setStaticCacheControl("no-cache") -- 3425
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3426
	if HttpServer:start(8866) then -- 3430
		local localIP = HttpServer.localIP -- 3431
		if localIP == "" then -- 3432
			localIP = "localhost" -- 3432
		end -- 3432
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3433
		return HttpServer:startWS(8868) -- 3434
	else -- 3436
		status.url = nil -- 3436
		return print("8866 Port not available!") -- 3437
	end -- 3430
end)) -- 3386
nativeExportFormats = function(root, cli) -- 3439
	if App.platform == "Web" then -- 3440
		return nil -- 3440
	end -- 3440
	root = Path(root, "") -- 3441
	local relative = relativeToRoot(root, Content.writablePath) -- 3442
	if relative == "" then -- 3443
		return nil -- 3444
	end -- 3443
	if relative then -- 3445
		for part in relative:gmatch("[^/\\]+") do -- 3447
			if part:sub(1, 1) == "." then -- 3448
				return nil -- 3448
			end -- 3448
		end -- 3447
	elseif not cli then -- 3449
		return nil -- 3450
	end -- 3445
	return { -- 3451
		"windows", -- 3451
		"android" -- 3451
	} -- 3451
end -- 3439
nativeExportInfo = function(projectRoot) -- 3453
	local formats = nativeExportFormats(projectRoot) -- 3454
	local legacy -- 3455
	if formats then -- 3455
		local _exp_0 = App.platform -- 3456
		if "Windows" == _exp_0 then -- 3457
			legacy = "windows" -- 3457
		elseif "Android" == _exp_0 then -- 3458
			legacy = "android" -- 3458
		end -- 3456
	end -- 3455
	return { -- 3459
		success = true, -- 3459
		found = true, -- 3459
		projectRoot = projectRoot, -- 3459
		title = Path:getFilename(projectRoot), -- 3459
		nativeExports = formats, -- 3459
		nativeExport = legacy, -- 3459
		androidExportOnDevice = App.platform == "Android" -- 3459
	} -- 3459
end -- 3453
local nativeExporting = false -- 3462
local exportTemplateJobs = { } -- 3463
local _anon_func_19 = function(format, formats) -- 3470
	for _index_0 = 1, #formats do -- 3470
		if formats[_index_0] == format then -- 3470
			return true -- 3470
		end -- 3470
	end -- 3470
	return false -- 3470
end -- 3470
local _anon_func_20 = function() -- 3472
	local _val_0 = App.platform -- 3472
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3472
end -- 3472
local _anon_func_21 = function(file) -- 3482
	local _val_0 = Path:getExt(file) -- 3482
	return "lua" == _val_0 or "yue" == _val_0 or "tl" == _val_0 or "xml" == _val_0 or "wasm" == _val_0 -- 3482
end -- 3482
local exportGame -- 3465
exportGame = function(req, signing, job) -- 3465
	do -- 3466
		local _type_0 = type(req) -- 3466
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3466
		if _tab_0 then -- 3466
			local path -- 3466
			do -- 3466
				local _obj_0 = req.body -- 3466
				local _type_1 = type(_obj_0) -- 3466
				if "table" == _type_1 or "userdata" == _type_1 then -- 3466
					path = _obj_0.path -- 3466
				end -- 3466
			end -- 3466
			local format -- 3466
			do -- 3466
				local _obj_0 = req.body -- 3466
				local _type_1 = type(_obj_0) -- 3466
				if "table" == _type_1 or "userdata" == _type_1 then -- 3466
					format = _obj_0.format -- 3466
				end -- 3466
			end -- 3466
			if path ~= nil and format ~= nil then -- 3466
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3467
					return invalidArguments -- 3467
				end -- 3467
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3468
				local web -- 3469
				web = ("html" == format or "http" == format) -- 3469
				if not (formats and (web or (#formats > 0 and _anon_func_19(format, formats))) and isProjectRootDir(path)) then -- 3470
					return invalidArguments -- 3470
				end -- 3470
				if signing then -- 3471
					if not (format == "android" and _anon_func_20()) then -- 3472
						return invalidArguments -- 3472
					end -- 3472
					local android = req.body.android -- 3473
					if not (type(android) == "table" and type(android.game) == "table") then -- 3474
						return invalidArguments -- 3474
					end -- 3474
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3475
						return invalidArguments -- 3475
					end -- 3475
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3476
						return invalidArguments -- 3476
					end -- 3476
				elseif format == "android" and App.platform ~= "Android" then -- 3477
					return { -- 3478
						success = false, -- 3478
						message = "Use the local APK signing endpoint" -- 3478
					} -- 3478
				end -- 3471
				local zh = App.locale:match("^zh") -- 3479
				local entry -- 3480
				local _list_0 = Content:getFiles(path) -- 3481
				for _index_0 = 1, #_list_0 do -- 3481
					local file = _list_0[_index_0] -- 3481
					if Path:getName(file):lower() == "init" and _anon_func_21(file) then -- 3482
						entry = Path(path, Path:replaceExt(file, "")) -- 3483
						break -- 3484
					end -- 3482
				end -- 3481
				if not entry then -- 3485
					return { -- 3486
						success = false, -- 3486
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3486
					} -- 3486
				end -- 3485
				local template -- 3487
				if job then -- 3488
					template = { -- 3490
						chooseSource = function(target, message) -- 3490
							job.target = target -- 3491
							job.attempt = (job.attempt or 0) + 1 -- 3492
							job.message = message -- 3493
							job.source = nil -- 3494
							job.progress = 0 -- 3495
							local expires = App.runningTime + 180 -- 3496
							wait(function() -- 3497
								return job.source or job.canceled or App.runningTime >= expires -- 3497
							end) -- 3497
							if not (job.source or job.canceled) then -- 3498
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3499
							end -- 3498
							return job.source -- 3500
						end, -- 3490
						onProgress = function(status) -- 3501
							job.progress = status.progress -- 3502
							if status.progress >= 1 then -- 3503
								job.target = nil -- 3503
							end -- 3503
						end -- 3501
					} -- 3489
				end -- 3488
				local title = Path:getFilename(path) -- 3505
				local exporter = require("Script.Dev.NativeGameExport") -- 3506
				if format == "android" and not signing then -- 3507
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3508
					if ok then -- 3509
						return { -- 3509
							success = true -- 3509
						} -- 3509
					end -- 3509
					return { -- 3510
						success = false, -- 3510
						canceled = job and job.canceled, -- 3510
						message = tostring(result) -- 3510
					} -- 3510
				end -- 3507
				local newId = require("dora.new_game_id") -- 3511
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3512
				if not Content:mkdir(destination) then -- 3513
					return { -- 3514
						success = false, -- 3514
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3514
					} -- 3514
				end -- 3513
				local ok, result = pcall(function() -- 3515
					if format == "windows" then -- 3516
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3517
						return { -- 3518
							success = true, -- 3518
							archive = archive -- 3518
						} -- 3518
					end -- 3516
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3519
					return { -- 3520
						success = true, -- 3520
						archive = archive, -- 3520
						signingKey = signingKey -- 3520
					} -- 3520
				end) -- 3515
				if ok then -- 3521
					return result -- 3521
				end -- 3521
				Content:remove(destination) -- 3522
				return { -- 3523
					success = false, -- 3523
					canceled = job and job.canceled, -- 3523
					message = tostring(result) -- 3523
				} -- 3523
			end -- 3466
		end -- 3466
	end -- 3466
	return invalidArguments -- 3524
end -- 3465
local releaseExportJob -- 3526
releaseExportJob = function(job, removeArchive) -- 3526
	exportTemplateJobs[job.id] = nil -- 3527
	if removeArchive and job.result.archive then -- 3528
		Content:remove(Path:getPath(job.result.archive)) -- 3529
	end -- 3528
	job.result = nil -- 3530
end -- 3526
local handleNativeExport -- 3532
handleNativeExport = function(req, signing) -- 3532
	if signing == nil then -- 3532
		signing = false -- 3532
	end -- 3532
	local body = req.body -- 3533
	if not (type(body) == "table") then -- 3534
		return invalidArguments -- 3534
	end -- 3534
	local id = body.templateJob -- 3535
	if id ~= nil then -- 3536
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3537
			return invalidArguments -- 3537
		end -- 3537
	end -- 3536
	do -- 3538
		local action = body.templateAction -- 3538
		if action then -- 3538
			local job = exportTemplateJobs[id] -- 3539
			if not (job and job.signing == signing) then -- 3540
				return invalidArguments -- 3540
			end -- 3540
			if action == "status" then -- 3541
				local result = job.result -- 3542
				if result then -- 3542
					if body.retainResult == true then -- 3543
						if not job.read then -- 3545
							job.read = true -- 3546
							job.expires = App.runningTime + 21 * 60 -- 3547
						end -- 3545
					else -- 3549
						releaseExportJob(job, false) -- 3550
					end -- 3543
					return { -- 3551
						success = true, -- 3551
						result = result, -- 3551
						retained = body.retainResult == true -- 3551
					} -- 3551
				end -- 3542
			elseif action == "finish" then -- 3552
				if not (job.result and job.read) then -- 3553
					return invalidArguments -- 3553
				end -- 3553
				releaseExportJob(job, true) -- 3554
				return { -- 3555
					success = true -- 3555
				} -- 3555
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3556
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3557
					return invalidArguments -- 3557
				end -- 3557
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3558
					return invalidArguments -- 3558
				end -- 3558
				if action == "cancel" then -- 3559
					job.canceled = true -- 3560
				else -- 3562
					job.source = action -- 3562
					job.message = nil -- 3563
				end -- 3559
			else -- 3565
				return invalidArguments -- 3565
			end -- 3541
			return { -- 3566
				success = true, -- 3566
				target = job.target, -- 3566
				source = job.source, -- 3566
				progress = job.progress, -- 3566
				canceled = job.canceled, -- 3566
				attempt = job.attempt, -- 3566
				message = job.message -- 3566
			} -- 3566
		end -- 3538
	end -- 3538
	do -- 3567
		local existing = exportTemplateJobs[id] -- 3567
		if existing then -- 3567
			if not (existing.signing == signing) then -- 3568
				return invalidArguments -- 3568
			end -- 3568
			return { -- 3569
				success = true, -- 3569
				pending = true -- 3569
			} -- 3569
		end -- 3567
	end -- 3567
	if nativeExporting then -- 3570
		local zh = App.locale:match("^zh") -- 3571
		return { -- 3572
			success = false, -- 3572
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3572
		} -- 3572
	end -- 3570
	nativeExporting = true -- 3573
	if not id then -- 3574
		local _ <close> = setmetatable({ }, { -- 3575
			__close = function() -- 3575
				nativeExporting = false -- 3575
			end -- 3575
		}) -- 3575
		return exportGame(req, signing) -- 3576
	end -- 3574
	local job = { -- 3577
		id = id, -- 3577
		signing = signing -- 3577
	} -- 3577
	exportTemplateJobs[id] = job -- 3578
	Director.systemScheduler:schedule(once(function() -- 3581
		local ok, result = pcall(exportGame, req, signing, job) -- 3582
		req = nil -- 3583
		job.result = ok and result or { -- 3584
			success = false, -- 3584
			message = tostring(result) -- 3584
		} -- 3584
		result = nil -- 3585
		nativeExporting = false -- 3586
		job.expires = App.runningTime + 120 -- 3587
		while exportTemplateJobs[id] == job do -- 3588
			local remaining = job.expires - App.runningTime -- 3589
			if remaining <= 0 then -- 3590
				releaseExportJob(job, true) -- 3591
				break -- 3592
			end -- 3590
			sleep(remaining) -- 3593
		end -- 3588
	end)) -- 3581
	return { -- 3594
		success = true, -- 3594
		pending = true -- 3594
	} -- 3594
end -- 3532
HttpServer:postSchedule("/native-game/export", function(req) -- 3596
	return handleNativeExport(req) -- 3596
end) -- 3596
HttpServer:postSchedule("/native-game/sign", function(req) -- 3597
	return handleNativeExport(req, true) -- 3597
end) -- 3597
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3599
return _module_0 -- 1
