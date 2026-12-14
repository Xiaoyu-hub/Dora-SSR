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
HttpServer:postSchedule("/agent/session/delete", function(req) -- 780
	do -- 781
		local _type_0 = type(req) -- 781
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 781
		if _tab_0 then -- 781
			local sessionId -- 781
			do -- 781
				local _obj_0 = req.body -- 781
				local _type_1 = type(_obj_0) -- 781
				if "table" == _type_1 or "userdata" == _type_1 then -- 781
					sessionId = _obj_0.sessionId -- 781
				end -- 781
			end -- 781
			if sessionId ~= nil then -- 781
				local operation = AgentSession.beginSessionDeletion(sessionId) -- 782
				if not operation.success then -- 783
					return operation -- 783
				end -- 783
				local _ <close> = setmetatable({ }, { -- 784
					__close = function() -- 784
						return operation.close() -- 784
					end -- 784
				}) -- 784
				local deadline = App.runningTime + 10 -- 785
				while true do -- 786
					local result = operation.poll() -- 787
					if not result.success then -- 788
						return result -- 788
					end -- 788
					if result.quiescent then -- 789
						return operation.finish() -- 789
					end -- 789
					if App.runningTime >= deadline then -- 790
						return { -- 791
							success = false, -- 791
							message = "session task tree did not stop before the deletion deadline; conversation retained" -- 791
						} -- 791
					end -- 790
					sleep(0.02) -- 792
				end -- 786
			end -- 781
		end -- 781
	end -- 781
	return invalidArguments -- 780
end) -- 780
HttpServer:post("/agent/session/create-sub", function(req) -- 794
	do -- 795
		local _type_0 = type(req) -- 795
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 795
		if _tab_0 then -- 795
			local parentSessionId -- 795
			do -- 795
				local _obj_0 = req.body -- 795
				local _type_1 = type(_obj_0) -- 795
				if "table" == _type_1 or "userdata" == _type_1 then -- 795
					parentSessionId = _obj_0.parentSessionId -- 795
				end -- 795
			end -- 795
			local title -- 795
			do -- 795
				local _obj_0 = req.body -- 795
				local _type_1 = type(_obj_0) -- 795
				if "table" == _type_1 or "userdata" == _type_1 then -- 795
					title = _obj_0.title -- 795
				end -- 795
			end -- 795
			if parentSessionId ~= nil and title ~= nil then -- 795
				return AgentSession.createSubSession(parentSessionId, title) -- 796
			end -- 795
		end -- 795
	end -- 795
	return invalidArguments -- 794
end) -- 794
HttpServer:post("/agent/session/get", function(req) -- 798
	do -- 799
		local _type_0 = type(req) -- 799
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 799
		if _tab_0 then -- 799
			local sessionId -- 799
			do -- 799
				local _obj_0 = req.body -- 799
				local _type_1 = type(_obj_0) -- 799
				if "table" == _type_1 or "userdata" == _type_1 then -- 799
					sessionId = _obj_0.sessionId -- 799
				end -- 799
			end -- 799
			if sessionId ~= nil then -- 799
				return AgentSession.getSession(sessionId) -- 800
			end -- 799
		end -- 799
	end -- 799
	return invalidArguments -- 798
end) -- 798
HttpServer:post("/agent/vision/asset", function(req) -- 802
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
			local path -- 803
			do -- 803
				local _obj_0 = req.body -- 803
				local _type_1 = type(_obj_0) -- 803
				if "table" == _type_1 or "userdata" == _type_1 then -- 803
					path = _obj_0.path -- 803
				end -- 803
			end -- 803
			if sessionId ~= nil and path ~= nil then -- 803
				return AgentVisionAssets.getSessionVisionImageFromPath(sessionId, path) -- 804
			end -- 803
		end -- 803
	end -- 803
	return invalidArguments -- 802
end) -- 802
HttpServer:post("/agent/session/mode", function(req) -- 806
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
			local workMode -- 807
			do -- 807
				local _obj_0 = req.body -- 807
				local _type_1 = type(_obj_0) -- 807
				if "table" == _type_1 or "userdata" == _type_1 then -- 807
					workMode = _obj_0.workMode -- 807
				end -- 807
			end -- 807
			if sessionId ~= nil and workMode ~= nil then -- 807
				return AgentSession.setWorkMode(sessionId, workMode) -- 808
			end -- 807
		end -- 807
	end -- 807
	return invalidArguments -- 806
end) -- 806
HttpServer:post("/agent/session/send", function(req) -- 810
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
			local prompt -- 811
			do -- 811
				local _obj_0 = req.body -- 811
				local _type_1 = type(_obj_0) -- 811
				if "table" == _type_1 or "userdata" == _type_1 then -- 811
					prompt = _obj_0.prompt -- 811
				end -- 811
			end -- 811
			if sessionId ~= nil and prompt ~= nil then -- 811
				return AgentSession.sendPrompt(sessionId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId, nil, nil, req.body.submission) -- 812
			end -- 811
		end -- 811
	end -- 811
	return invalidArguments -- 810
end) -- 810
HttpServer:post("/agent/session/send-local", function(req) -- 814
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
			local localAgentConfigId -- 815
			do -- 815
				local _obj_0 = req.body -- 815
				local _type_1 = type(_obj_0) -- 815
				if "table" == _type_1 or "userdata" == _type_1 then -- 815
					localAgentConfigId = _obj_0.localAgentConfigId -- 815
				end -- 815
			end -- 815
			if sessionId ~= nil and prompt ~= nil and localAgentConfigId ~= nil then -- 815
				return AgentSession.sendLocalPrompt(sessionId, prompt, localAgentConfigId, req.body.submission) -- 816
			end -- 815
		end -- 815
	end -- 815
	return invalidArguments -- 814
end) -- 814
HttpServer:post("/agent/session/local/new", function(req) -- 818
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
			if sessionId ~= nil then -- 819
				return AgentLocalAgent.abandonSession(sessionId) -- 820
			end -- 819
		end -- 819
	end -- 819
	return invalidArguments -- 818
end) -- 818
HttpServer:post("/agent/session/local/info", function(req) -- 822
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
				local info = AgentLocalAgent.getSessionInfo(sessionId) -- 824
				return { -- 825
					success = true, -- 825
					info = info -- 825
				} -- 825
			end -- 823
		end -- 823
	end -- 823
	return invalidArguments -- 822
end) -- 822
HttpServer:post("/agent/session/continue", function(req) -- 827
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
				return AgentSession.continuePrompt(sessionId, req.body.disabledAgentTools, req.body.llmConfigId) -- 829
			end -- 828
		end -- 828
	end -- 828
	return invalidArguments -- 827
end) -- 827
HttpServer:post("/agent/session/finish-handoff", function(req) -- 831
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
				return AgentSession.finishSubSessionHandoff(sessionId, req.body.llmConfigId) -- 833
			end -- 832
		end -- 832
	end -- 832
	return invalidArguments -- 831
end) -- 831
HttpServer:post("/agent/session/resend", function(req) -- 835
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
			local messageId -- 836
			do -- 836
				local _obj_0 = req.body -- 836
				local _type_1 = type(_obj_0) -- 836
				if "table" == _type_1 or "userdata" == _type_1 then -- 836
					messageId = _obj_0.messageId -- 836
				end -- 836
			end -- 836
			local prompt -- 836
			do -- 836
				local _obj_0 = req.body -- 836
				local _type_1 = type(_obj_0) -- 836
				if "table" == _type_1 or "userdata" == _type_1 then -- 836
					prompt = _obj_0.prompt -- 836
				end -- 836
			end -- 836
			if sessionId ~= nil and messageId ~= nil and prompt ~= nil then -- 836
				return AgentSession.resendPrompt(sessionId, messageId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId) -- 837
			end -- 836
		end -- 836
	end -- 836
	return invalidArguments -- 835
end) -- 835
HttpServer:post("/agent/session/questionnaire/respond", function(req) -- 839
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
			local questionnaireId -- 840
			do -- 840
				local _obj_0 = req.body -- 840
				local _type_1 = type(_obj_0) -- 840
				if "table" == _type_1 or "userdata" == _type_1 then -- 840
					questionnaireId = _obj_0.questionnaireId -- 840
				end -- 840
			end -- 840
			local answers -- 840
			do -- 840
				local _obj_0 = req.body -- 840
				local _type_1 = type(_obj_0) -- 840
				if "table" == _type_1 or "userdata" == _type_1 then -- 840
					answers = _obj_0.answers -- 840
				end -- 840
			end -- 840
			if sessionId ~= nil and questionnaireId ~= nil and answers ~= nil then -- 840
				return AgentSession.respondQuestionnaire(sessionId, questionnaireId, answers, req.body.llmConfigId) -- 841
			end -- 840
		end -- 840
	end -- 840
	return invalidArguments -- 839
end) -- 839
HttpServer:post("/agent/session/questionnaire/cancel", function(req) -- 843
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
			if sessionId ~= nil and questionnaireId ~= nil then -- 844
				return AgentSession.cancelQuestionnaire(sessionId, questionnaireId, req.body.llmConfigId) -- 845
			end -- 844
		end -- 844
	end -- 844
	return invalidArguments -- 843
end) -- 843
HttpServer:post("/agent/task/status", function(req) -- 847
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
			if sessionId ~= nil then -- 848
				local res = AgentSession.getSession(sessionId) -- 849
				if not res.success then -- 850
					return res -- 850
				end -- 850
				local taskId = res.session.currentTaskId -- 851
				local checkpoints -- 852
				if taskId then -- 852
					checkpoints = AgentTools.listCheckpoints(taskId) -- 852
				else -- 852
					checkpoints = { } -- 852
				end -- 852
				return { -- 854
					success = true, -- 854
					session = res.session, -- 855
					relatedSessions = res.relatedSessions, -- 856
					spawnInfo = res.spawnInfo, -- 857
					messages = res.messages, -- 858
					steps = res.steps, -- 859
					checkpoints = checkpoints, -- 860
					pendingQuestionnaire = res.pendingQuestionnaire, -- 861
					hasActivePlan = res.hasActivePlan -- 862
				} -- 853
			end -- 848
		end -- 848
	end -- 848
	return invalidArguments -- 847
end) -- 847
HttpServer:post("/agent/task/running", function() -- 864
	local res = AgentSession.listRunningSessions() -- 865
	if res.success and #res.sessions == 0 then -- 866
		res.sessions = nil -- 867
	end -- 866
	return res -- 868
end) -- 864
HttpServer:post("/agent/task/stop", function(req) -- 870
	do -- 871
		local _type_0 = type(req) -- 871
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 871
		if _tab_0 then -- 871
			local sessionId -- 871
			do -- 871
				local _obj_0 = req.body -- 871
				local _type_1 = type(_obj_0) -- 871
				if "table" == _type_1 or "userdata" == _type_1 then -- 871
					sessionId = _obj_0.sessionId -- 871
				end -- 871
			end -- 871
			if sessionId ~= nil then -- 871
				return AgentSession.stopSessionTask(sessionId) -- 872
			end -- 871
		end -- 871
	end -- 871
	return invalidArguments -- 870
end) -- 870
HttpServer:post("/agent/checkpoint/list", function(req) -- 874
	do -- 875
		local _type_0 = type(req) -- 875
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 875
		if _tab_0 then -- 875
			local taskId -- 875
			do -- 875
				local _obj_0 = req.body -- 875
				local _type_1 = type(_obj_0) -- 875
				if "table" == _type_1 or "userdata" == _type_1 then -- 875
					taskId = _obj_0.taskId -- 875
				end -- 875
			end -- 875
			local sessionId -- 875
			do -- 875
				local _obj_0 = req.body -- 875
				local _type_1 = type(_obj_0) -- 875
				if "table" == _type_1 or "userdata" == _type_1 then -- 875
					sessionId = _obj_0.sessionId -- 875
				end -- 875
			end -- 875
			if sessionId ~= nil then -- 875
				if not taskId and sessionId then -- 876
					taskId = AgentSession.getCurrentTaskId(sessionId) -- 877
				end -- 876
				if not taskId then -- 878
					return { -- 878
						success = false, -- 878
						message = "task not found" -- 878
					} -- 878
				end -- 878
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 879
				if not access.success then -- 880
					return access -- 880
				end -- 880
				return { -- 882
					success = true, -- 882
					taskId = taskId, -- 883
					checkpoints = AgentTools.listCheckpoints(taskId) -- 884
				} -- 881
			end -- 875
		end -- 875
	end -- 875
	return invalidArguments -- 874
end) -- 874
HttpServer:post("/agent/checkpoint/diff", function(req) -- 886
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
				return AgentTools.getCheckpointDiff(checkpointId) -- 891
			end -- 887
		end -- 887
	end -- 887
	return invalidArguments -- 886
end) -- 886
HttpServer:post("/agent/task/diff", function(req) -- 893
	do -- 894
		local _type_0 = type(req) -- 894
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 894
		if _tab_0 then -- 894
			local sessionId -- 894
			do -- 894
				local _obj_0 = req.body -- 894
				local _type_1 = type(_obj_0) -- 894
				if "table" == _type_1 or "userdata" == _type_1 then -- 894
					sessionId = _obj_0.sessionId -- 894
				end -- 894
			end -- 894
			local taskId -- 894
			do -- 894
				local _obj_0 = req.body -- 894
				local _type_1 = type(_obj_0) -- 894
				if "table" == _type_1 or "userdata" == _type_1 then -- 894
					taskId = _obj_0.taskId -- 894
				end -- 894
			end -- 894
			if sessionId ~= nil and taskId ~= nil then -- 894
				if not (taskId > 0) then -- 895
					return { -- 895
						success = false, -- 895
						message = "invalid taskId" -- 895
					} -- 895
				end -- 895
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 896
				if not access.success then -- 897
					return access -- 897
				end -- 897
				return AgentTools.getTaskChangeSetDiff(taskId) -- 898
			end -- 894
		end -- 894
	end -- 894
	return invalidArguments -- 893
end) -- 893
HttpServer:post("/agent/checkpoint/rollback", function(req) -- 900
	do -- 901
		local _type_0 = type(req) -- 901
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 901
		if _tab_0 then -- 901
			local sessionId -- 901
			do -- 901
				local _obj_0 = req.body -- 901
				local _type_1 = type(_obj_0) -- 901
				if "table" == _type_1 or "userdata" == _type_1 then -- 901
					sessionId = _obj_0.sessionId -- 901
				end -- 901
			end -- 901
			local checkpointId -- 901
			do -- 901
				local _obj_0 = req.body -- 901
				local _type_1 = type(_obj_0) -- 901
				if "table" == _type_1 or "userdata" == _type_1 then -- 901
					checkpointId = _obj_0.checkpointId -- 901
				end -- 901
			end -- 901
			if sessionId ~= nil and checkpointId ~= nil then -- 901
				if not (checkpointId > 0) then -- 902
					return { -- 902
						success = false, -- 902
						message = "invalid checkpointId" -- 902
					} -- 902
				end -- 902
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 903
				if not access.success then -- 904
					return access -- 904
				end -- 904
				local rollbackRes = AgentTools.rollbackCheckpoint(checkpointId, access.session.projectRoot) -- 905
				if not rollbackRes.success then -- 906
					return rollbackRes -- 906
				end -- 906
				return { -- 908
					success = true, -- 908
					checkpointId = rollbackRes.checkpointId -- 909
				} -- 907
			end -- 901
		end -- 901
	end -- 901
	return invalidArguments -- 900
end) -- 900
HttpServer:post("/agent/task/rollback", function(req) -- 911
	do -- 912
		local _type_0 = type(req) -- 912
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 912
		if _tab_0 then -- 912
			local sessionId -- 912
			do -- 912
				local _obj_0 = req.body -- 912
				local _type_1 = type(_obj_0) -- 912
				if "table" == _type_1 or "userdata" == _type_1 then -- 912
					sessionId = _obj_0.sessionId -- 912
				end -- 912
			end -- 912
			local taskId -- 912
			do -- 912
				local _obj_0 = req.body -- 912
				local _type_1 = type(_obj_0) -- 912
				if "table" == _type_1 or "userdata" == _type_1 then -- 912
					taskId = _obj_0.taskId -- 912
				end -- 912
			end -- 912
			if sessionId ~= nil and taskId ~= nil then -- 912
				if not (taskId > 0) then -- 913
					return { -- 913
						success = false, -- 913
						message = "invalid taskId" -- 913
					} -- 913
				end -- 913
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 914
				if not access.success then -- 915
					return access -- 915
				end -- 915
				local rollbackRes = AgentTools.rollbackTaskChangeSet(taskId, access.session.projectRoot) -- 916
				if not rollbackRes.success then -- 917
					return rollbackRes -- 917
				end -- 917
				return { -- 919
					success = true, -- 919
					taskId = rollbackRes.taskId, -- 920
					checkpointId = rollbackRes.checkpointId, -- 921
					checkpointCount = rollbackRes.checkpointCount -- 922
				} -- 918
			end -- 912
		end -- 912
	end -- 912
	return invalidArguments -- 911
end) -- 911
local getSearchPath -- 924
getSearchPath = function(file) -- 924
	do -- 925
		local dir = getProjectDirFromFile(file) -- 925
		if dir then -- 925
			return Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 926
		end -- 925
	end -- 925
	return "" -- 924
end -- 924
local getSearchFolders -- 928
getSearchFolders = function(file) -- 928
	do -- 929
		local dir = getProjectDirFromFile(file) -- 929
		if dir then -- 929
			return { -- 931
				Path(dir, "Script"), -- 931
				dir -- 932
			} -- 930
		end -- 929
	end -- 929
	return { } -- 928
end -- 928
local disabledCheckForLua = { -- 935
	"incompatible number of returns", -- 935
	"unknown", -- 936
	"cannot index", -- 937
	"module not found", -- 938
	"don't know how to resolve", -- 939
	"ContainerItem", -- 940
	"cannot resolve a type", -- 941
	"invalid key", -- 942
	"inconsistent index type", -- 943
	"cannot use operator", -- 944
	"attempting ipairs loop", -- 945
	"expects record or nominal", -- 946
	"variable is not being assigned", -- 947
	"<invalid type>", -- 948
	"<any type>", -- 949
	"using the '#' operator", -- 950
	"can't match a record", -- 951
	"redeclaration of variable", -- 952
	"cannot apply pairs", -- 953
	"not a function", -- 954
	"to%-be%-closed" -- 955
} -- 934
local yueCheck -- 957
yueCheck = function(file, content, lax) -- 957
	local isTIC80, tic80APIs = CheckTIC80Code(content) -- 958
	if isTIC80 then -- 959
		content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 960
	end -- 959
	local searchPath = getSearchPath(file) -- 961
	local checkResult, luaCodes = yue.checkAsync(content, searchPath, lax) -- 962
	local info = { } -- 963
	local globals = { } -- 964
	for _index_0 = 1, #checkResult do -- 965
		local _des_0 = checkResult[_index_0] -- 965
		local t, msg, line, col = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 965
		if "error" == t then -- 966
			info[#info + 1] = { -- 967
				"syntax", -- 967
				file, -- 967
				line, -- 967
				col, -- 967
				msg -- 967
			} -- 967
		elseif "global" == t then -- 968
			globals[#globals + 1] = { -- 969
				msg, -- 969
				line, -- 969
				col -- 969
			} -- 969
		end -- 966
	end -- 965
	if luaCodes then -- 970
		local success, lintResult = LintYueGlobals(luaCodes, globals, false) -- 971
		if success then -- 972
			luaCodes = luaCodes:gsub("%s*local%s*_ENV%s*=%s*Dora%([^%)]-%)[^\n\r]+[\n\r%s]*", "\n") -- 973
			if not (lintResult == "") then -- 974
				lintResult = lintResult .. "\n" -- 974
			end -- 974
			luaCodes = "-- [yue]: " .. tostring(file) .. "\n" .. tostring(lintResult) .. luaCodes -- 975
		else -- 976
			for _index_0 = 1, #lintResult do -- 976
				local _des_0 = lintResult[_index_0] -- 976
				local name, line, col = _des_0[1], _des_0[2], _des_0[3] -- 976
				if isTIC80 and tic80APIs[name] then -- 977
					goto _continue_0 -- 977
				end -- 977
				info[#info + 1] = { -- 978
					"syntax", -- 978
					file, -- 978
					line, -- 978
					col, -- 978
					"invalid global variable" -- 978
				} -- 978
				::_continue_0:: -- 977
			end -- 976
		end -- 972
	end -- 970
	return luaCodes, info -- 979
end -- 957
local luaCheck -- 981
luaCheck = function(file, content) -- 981
	local res, err = load(content, "check") -- 982
	if not res then -- 983
		local line, msg = err:match(".*:(%d+):%s*(.*)") -- 984
		return { -- 985
			success = false, -- 985
			info = { -- 985
				{ -- 985
					"syntax", -- 985
					file, -- 985
					tonumber(line), -- 985
					0, -- 985
					msg -- 985
				} -- 985
			} -- 985
		} -- 985
	end -- 983
	local success, info = teal.checkAsync(content, file, true, "") -- 986
	if info then -- 987
		do -- 988
			local _accum_0 = { } -- 988
			local _len_0 = 1 -- 988
			for _index_0 = 1, #info do -- 988
				local item = info[_index_0] -- 988
				local useCheck = true -- 989
				if item[1] == "global" and "string" == type(item[5]) and item[5]:match("^cannot create global variable '__TS__") then -- 992
					goto _continue_0 -- 992
				end -- 992
				if item[1] ~= "global" and not item[5]:match("unused") then -- 993
					for _index_1 = 1, #disabledCheckForLua do -- 994
						local check = disabledCheckForLua[_index_1] -- 994
						if item[5]:match(check) then -- 995
							useCheck = false -- 996
						end -- 995
					end -- 994
				end -- 993
				if not useCheck then -- 997
					goto _continue_0 -- 997
				end -- 997
				do -- 998
					local _exp_0 = item[1] -- 998
					if "global" == _exp_0 then -- 999
						item[1] = "syntax" -- 1000
					elseif "type" == _exp_0 then -- 1001
						item[1] = "warning" -- 1002
					elseif "parsing" == _exp_0 or "syntax" == _exp_0 then -- 1003
						goto _continue_0 -- 1004
					end -- 998
				end -- 998
				_accum_0[_len_0] = item -- 1005
				_len_0 = _len_0 + 1 -- 989
				::_continue_0:: -- 989
			end -- 988
			info = _accum_0 -- 988
		end -- 988
		local hasHardError = false -- 1010
		for _index_0 = 1, #info do -- 1011
			local item = info[_index_0] -- 1011
			if item[1] ~= "warning" then -- 1012
				hasHardError = true -- 1013
				break -- 1014
			end -- 1012
		end -- 1011
		if not hasHardError then -- 1015
			info = nil -- 1016
			success = true -- 1017
		end -- 1015
	end -- 987
	return { -- 1018
		success = success, -- 1018
		info = info -- 1018
	} -- 1018
end -- 981
local luaCheckWithLineInfo -- 1020
luaCheckWithLineInfo = function(file, luaCodes) -- 1020
	local res = luaCheck(file, luaCodes) -- 1021
	local info = { } -- 1022
	if not res.success then -- 1023
		local current = 1 -- 1024
		local lastLine = 1 -- 1025
		local lineMap = { } -- 1026
		for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1027
			local num = lineCode:match("--%s*(%d+)%s*$") -- 1028
			if num then -- 1029
				lastLine = tonumber(num) -- 1030
			end -- 1029
			lineMap[current] = lastLine -- 1031
			current = current + 1 -- 1032
		end -- 1027
		local _list_0 = res.info -- 1033
		for _index_0 = 1, #_list_0 do -- 1033
			local item = _list_0[_index_0] -- 1033
			item[3] = lineMap[item[3]] or 0 -- 1034
			item[4] = 0 -- 1035
			info[#info + 1] = item -- 1036
		end -- 1033
		return false, info -- 1037
	end -- 1023
	return true, info -- 1038
end -- 1020
local getCompiledYueLine -- 1040
getCompiledYueLine = function(content, line, row, file, lax) -- 1040
	local luaCodes = yueCheck(file, content, lax) -- 1041
	if not luaCodes then -- 1042
		return nil -- 1042
	end -- 1042
	local current = 1 -- 1043
	local lastLine = 1 -- 1044
	local targetLine = line:gsub("::", "\\"):gsub(":", "="):gsub("\\", ":"):match("[%w_%.:]+$") -- 1045
	local targetRow = nil -- 1046
	local lineMap = { } -- 1047
	for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1048
		local num = lineCode:match("--%s*(%d+)%s*$") -- 1049
		if num then -- 1050
			lastLine = tonumber(num) -- 1050
		end -- 1050
		lineMap[current] = lastLine -- 1051
		if row <= lastLine and not targetRow then -- 1052
			targetRow = current -- 1053
			break -- 1054
		end -- 1052
		current = current + 1 -- 1055
	end -- 1048
	targetRow = current -- 1056
	if targetLine and targetRow then -- 1057
		return luaCodes, targetLine, targetRow, lineMap -- 1058
	else -- 1060
		return nil -- 1060
	end -- 1057
end -- 1040
local godotCheckAsync -- 1062
godotCheckAsync = function(file, content, coalesce) -- 1062
	if coalesce == nil then -- 1062
		coalesce = true -- 1062
	end -- 1062
	if not (type(file) == "string" and Content:isAbsolutePath(file) and type(content) == "string") then -- 1063
		return { -- 1063
			success = false, -- 1063
			info = { -- 1063
				{ -- 1063
					"syntax", -- 1063
					tostring(file), -- 1063
					1, -- 1063
					0, -- 1063
					"Invalid Godot check request" -- 1063
				} -- 1063
			} -- 1063
		} -- 1063
	end -- 1063
	local releaseAgent = AgentHost.acquire() -- 1064
	local _ <close> = setmetatable({ }, { -- 1065
		__close = function() -- 1065
			return releaseAgent() -- 1065
		end -- 1065
	}) -- 1065
	local GodotBuild = require("Agent.Tool.GodotBuild") -- 1066
	local project = GodotBuild.findGodotProject(Content.writablePath, file) or GodotBuild.findGodotProject(Content.assetPath, file) -- 1067
	if not project then -- 1068
		return { -- 1068
			success = false, -- 1068
			info = { -- 1068
				{ -- 1068
					"syntax", -- 1068
					file, -- 1068
					1, -- 1068
					0, -- 1068
					"Godot file does not belong to a project with project.godot" -- 1068
				} -- 1068
			} -- 1068
		} -- 1068
	end -- 1068
	local GodotCheck = require("Agent.Tool.GodotCheck") -- 1069
	local result -- 1070
	local onFulfilled -- 1071
	onFulfilled = function(_, value) -- 1071
		result = value -- 1071
	end -- 1071
	local onRejected -- 1072
	onRejected = function(_, err) -- 1072
		result = { -- 1072
			success = false, -- 1072
			info = { -- 1072
				{ -- 1072
					"tool", -- 1072
					file, -- 1072
					1, -- 1072
					0, -- 1072
					tostring(err) -- 1072
				} -- 1072
			} -- 1072
		} -- 1072
	end -- 1072
	local promise = GodotCheck.checkGodotFile(project, file, content, coalesce) -- 1073
	promise["then"](promise, onFulfilled, onRejected) -- 1074
	wait(function() -- 1075
		return result ~= nil -- 1075
	end) -- 1075
	return result -- 1076
end -- 1062
HttpServer:postSchedule("/check", function(req) -- 1078
	do -- 1079
		local _type_0 = type(req) -- 1079
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1079
		if _tab_0 then -- 1079
			local file -- 1079
			do -- 1079
				local _obj_0 = req.body -- 1079
				local _type_1 = type(_obj_0) -- 1079
				if "table" == _type_1 or "userdata" == _type_1 then -- 1079
					file = _obj_0.file -- 1079
				end -- 1079
			end -- 1079
			local content -- 1079
			do -- 1079
				local _obj_0 = req.body -- 1079
				local _type_1 = type(_obj_0) -- 1079
				if "table" == _type_1 or "userdata" == _type_1 then -- 1079
					content = _obj_0.content -- 1079
				end -- 1079
			end -- 1079
			if file ~= nil and content ~= nil then -- 1079
				local ext = Path:getExt(file) -- 1080
				if "gd" == ext or "tscn" == ext or "tres" == ext or "gdshader" == ext or "gdshaderinc" == ext then -- 1081
					return godotCheckAsync(file, content) -- 1082
				elseif "tl" == ext then -- 1083
					local searchPath = getSearchPath(file) -- 1084
					do -- 1085
						local isTIC80 = CheckTIC80Code(content) -- 1085
						if isTIC80 then -- 1085
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1086
						end -- 1085
					end -- 1085
					local success, info = teal.checkAsync(content, file, false, searchPath) -- 1087
					return { -- 1088
						success = success, -- 1088
						info = info -- 1088
					} -- 1088
				elseif "lua" == ext then -- 1089
					do -- 1090
						local isTIC80 = CheckTIC80Code(content) -- 1090
						if isTIC80 then -- 1090
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1091
						end -- 1090
					end -- 1090
					return luaCheck(file, content) -- 1092
				elseif "yue" == ext then -- 1093
					local luaCodes, info = yueCheck(file, content, false) -- 1094
					local success = luaCodes ~= nil -- 1095
					if luaCodes then -- 1096
						local luaSuccess, luaInfo = luaCheckWithLineInfo(file, luaCodes) -- 1097
						do -- 1098
							local _tab_1 = { } -- 1098
							local _idx_0 = #_tab_1 + 1 -- 1098
							for _index_0 = 1, #info do -- 1098
								local _value_0 = info[_index_0] -- 1098
								_tab_1[_idx_0] = _value_0 -- 1098
								_idx_0 = _idx_0 + 1 -- 1098
							end -- 1098
							local _idx_1 = #_tab_1 + 1 -- 1098
							for _index_0 = 1, #luaInfo do -- 1098
								local _value_0 = luaInfo[_index_0] -- 1098
								_tab_1[_idx_1] = _value_0 -- 1098
								_idx_1 = _idx_1 + 1 -- 1098
							end -- 1098
							info = _tab_1 -- 1098
						end -- 1098
						success = success and luaSuccess -- 1099
					end -- 1096
					if #info > 0 then -- 1100
						return { -- 1101
							success = success, -- 1101
							info = info -- 1101
						} -- 1101
					else -- 1103
						return { -- 1103
							success = success -- 1103
						} -- 1103
					end -- 1100
				elseif "xml" == ext then -- 1104
					local success, result = xml.check(content) -- 1105
					if success then -- 1106
						local info -- 1107
						success, info = luaCheckWithLineInfo(file, result) -- 1107
						if #info > 0 then -- 1108
							return { -- 1109
								success = success, -- 1109
								info = info -- 1109
							} -- 1109
						else -- 1111
							return { -- 1111
								success = success -- 1111
							} -- 1111
						end -- 1108
					else -- 1113
						local info -- 1113
						do -- 1113
							local _accum_0 = { } -- 1113
							local _len_0 = 1 -- 1113
							for _index_0 = 1, #result do -- 1113
								local _des_0 = result[_index_0] -- 1113
								local row, err = _des_0[1], _des_0[2] -- 1113
								_accum_0[_len_0] = { -- 1114
									"syntax", -- 1114
									file, -- 1114
									row, -- 1114
									0, -- 1114
									err -- 1114
								} -- 1114
								_len_0 = _len_0 + 1 -- 1114
							end -- 1113
							info = _accum_0 -- 1113
						end -- 1113
						return { -- 1115
							success = false, -- 1115
							info = info -- 1115
						} -- 1115
					end -- 1106
				end -- 1081
			end -- 1079
		end -- 1079
	end -- 1079
	return { -- 1078
		success = true -- 1078
	} -- 1078
end) -- 1078
HttpServer:post("/body/parse", function(req) -- 1117
	do -- 1118
		local _type_0 = type(req) -- 1118
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1118
		if _tab_0 then -- 1118
			local file -- 1118
			do -- 1118
				local _obj_0 = req.body -- 1118
				local _type_1 = type(_obj_0) -- 1118
				if "table" == _type_1 or "userdata" == _type_1 then -- 1118
					file = _obj_0.file -- 1118
				end -- 1118
			end -- 1118
			local content -- 1118
			do -- 1118
				local _obj_0 = req.body -- 1118
				local _type_1 = type(_obj_0) -- 1118
				if "table" == _type_1 or "userdata" == _type_1 then -- 1118
					content = _obj_0.content -- 1118
				end -- 1118
			end -- 1118
			if file ~= nil and content ~= nil then -- 1118
				if not (file:sub(-6) == ".b.lua") then -- 1119
					return { -- 1120
						success = false, -- 1120
						phase = "request", -- 1120
						message = "only .b.lua files can be converted" -- 1120
					} -- 1120
				end -- 1119
				local loader, err = load("_ENV = {}\n" .. content) -- 1121
				if not loader then -- 1122
					return { -- 1123
						success = false, -- 1123
						phase = "parse", -- 1123
						message = tostring(err) -- 1123
					} -- 1123
				end -- 1122
				local ok, data = pcall(loader) -- 1124
				if not ok then -- 1125
					return { -- 1126
						success = false, -- 1126
						phase = "execute", -- 1126
						message = tostring(data) -- 1126
					} -- 1126
				end -- 1125
				if not ("table" == type(data) and data[1] == "Array") then -- 1127
					return { -- 1128
						success = false, -- 1128
						phase = "validate", -- 1128
						message = "body lua root must be {\"Array\", ...}" -- 1128
					} -- 1128
				end -- 1127
				local text, jsonErr = json.encode(data, false, true) -- 1129
				if not text then -- 1130
					return { -- 1131
						success = false, -- 1131
						phase = "encode", -- 1131
						message = tostring(jsonErr) -- 1131
					} -- 1131
				end -- 1130
				return { -- 1132
					success = true, -- 1132
					json = text -- 1132
				} -- 1132
			end -- 1118
		end -- 1118
	end -- 1118
	return { -- 1117
		success = false, -- 1117
		phase = "request", -- 1117
		message = "invalid request" -- 1117
	} -- 1117
end) -- 1117
local updateInferedDesc -- 1134
updateInferedDesc = function(infered) -- 1134
	if not infered.key or infered.key == "" or infered.desc:match("^polymorphic function %(with types ") then -- 1135
		return -- 1135
	end -- 1135
	local key, row = infered.key, infered.row -- 1136
	local codes = Content:loadAsync(key) -- 1137
	if codes then -- 1137
		local comments = { } -- 1138
		local line = 0 -- 1139
		local skipping = false -- 1140
		for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1141
			line = line + 1 -- 1142
			if line >= row then -- 1143
				break -- 1143
			end -- 1143
			if lineCode:match("^%s*%-%- @") then -- 1144
				skipping = true -- 1145
				goto _continue_0 -- 1146
			end -- 1144
			local result = lineCode:match("^%s*%-%- (.+)") -- 1147
			if result then -- 1147
				if not skipping then -- 1148
					comments[#comments + 1] = result -- 1148
				end -- 1148
			elseif #comments > 0 then -- 1149
				comments = { } -- 1150
				skipping = false -- 1151
			end -- 1147
			::_continue_0:: -- 1142
		end -- 1141
		infered.doc = table.concat(comments, "\n") -- 1152
	end -- 1137
end -- 1134
HttpServer:postSchedule("/infer", function(req) -- 1154
	do -- 1155
		local _type_0 = type(req) -- 1155
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1155
		if _tab_0 then -- 1155
			local lang -- 1155
			do -- 1155
				local _obj_0 = req.body -- 1155
				local _type_1 = type(_obj_0) -- 1155
				if "table" == _type_1 or "userdata" == _type_1 then -- 1155
					lang = _obj_0.lang -- 1155
				end -- 1155
			end -- 1155
			local file -- 1155
			do -- 1155
				local _obj_0 = req.body -- 1155
				local _type_1 = type(_obj_0) -- 1155
				if "table" == _type_1 or "userdata" == _type_1 then -- 1155
					file = _obj_0.file -- 1155
				end -- 1155
			end -- 1155
			local content -- 1155
			do -- 1155
				local _obj_0 = req.body -- 1155
				local _type_1 = type(_obj_0) -- 1155
				if "table" == _type_1 or "userdata" == _type_1 then -- 1155
					content = _obj_0.content -- 1155
				end -- 1155
			end -- 1155
			local line -- 1155
			do -- 1155
				local _obj_0 = req.body -- 1155
				local _type_1 = type(_obj_0) -- 1155
				if "table" == _type_1 or "userdata" == _type_1 then -- 1155
					line = _obj_0.line -- 1155
				end -- 1155
			end -- 1155
			local row -- 1155
			do -- 1155
				local _obj_0 = req.body -- 1155
				local _type_1 = type(_obj_0) -- 1155
				if "table" == _type_1 or "userdata" == _type_1 then -- 1155
					row = _obj_0.row -- 1155
				end -- 1155
			end -- 1155
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1155
				local searchPath = getSearchPath(file) -- 1156
				if "tl" == lang or "lua" == lang then -- 1157
					if CheckTIC80Code(content) then -- 1158
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1159
					end -- 1158
					local infered = teal.inferAsync(content, line, row, searchPath) -- 1160
					if (infered ~= nil) then -- 1161
						updateInferedDesc(infered) -- 1162
						return { -- 1163
							success = true, -- 1163
							infered = infered -- 1163
						} -- 1163
					end -- 1161
				elseif "yue" == lang then -- 1164
					local luaCodes, targetLine, targetRow, lineMap = getCompiledYueLine(content, line, row, file, true) -- 1165
					if not luaCodes then -- 1166
						return { -- 1166
							success = false -- 1166
						} -- 1166
					end -- 1166
					local infered = teal.inferAsync(luaCodes, targetLine, targetRow, searchPath) -- 1167
					if (infered ~= nil) then -- 1168
						local col -- 1169
						file, row, col = infered.file, infered.row, infered.col -- 1169
						if file == "" and row > 0 and col > 0 then -- 1170
							infered.row = lineMap[row] or 0 -- 1171
							infered.col = 0 -- 1172
						end -- 1170
						updateInferedDesc(infered) -- 1173
						return { -- 1174
							success = true, -- 1174
							infered = infered -- 1174
						} -- 1174
					end -- 1168
				end -- 1157
			end -- 1155
		end -- 1155
	end -- 1155
	return { -- 1154
		success = false -- 1154
	} -- 1154
end) -- 1154
local _anon_func_3 = function(doc) -- 1235
	local _accum_0 = { } -- 1235
	local _len_0 = 1 -- 1235
	local _list_0 = doc.params -- 1235
	for _index_0 = 1, #_list_0 do -- 1235
		local param = _list_0[_index_0] -- 1235
		_accum_0[_len_0] = param.name -- 1235
		_len_0 = _len_0 + 1 -- 1235
	end -- 1235
	return _accum_0 -- 1235
end -- 1235
local getParamDocs -- 1176
getParamDocs = function(signatures) -- 1176
	if not (signatures and #signatures > 0) then -- 1177
		return nil -- 1177
	end -- 1177
	local docs = { } -- 1178
	do -- 1179
		local codes = Content:loadAsync(signatures[1].file) -- 1179
		if codes then -- 1179
			local comments = { } -- 1180
			local params = { } -- 1181
			local line = 0 -- 1182
			local returnType = nil -- 1183
			for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1184
				line = line + 1 -- 1185
				local needBreak = true -- 1186
				for i, _des_0 in ipairs(signatures) do -- 1187
					local row = _des_0.row -- 1187
					if line >= row and not (docs[i] ~= nil) then -- 1188
						if #comments > 0 or #params > 0 or returnType then -- 1189
							docs[i] = { -- 1191
								doc = table.concat(comments, "  \n"), -- 1191
								returnType = returnType -- 1192
							} -- 1190
							if #params > 0 then -- 1194
								docs[i].params = params -- 1194
							end -- 1194
						else -- 1196
							docs[i] = false -- 1196
						end -- 1189
					end -- 1188
					if not docs[i] then -- 1197
						needBreak = false -- 1197
					end -- 1197
				end -- 1187
				if needBreak then -- 1198
					break -- 1198
				end -- 1198
				local result = lineCode:match("%s*%-%- (.+)") -- 1199
				if result then -- 1199
					local name, typ, desc = result:match("^@param%s*([%w_]+)%s*%(([^%)]-)%)%s*(.+)") -- 1200
					if not name then -- 1201
						name, typ, desc = result:match("^@param%s*(%.%.%.)%s*%(([^%)]-)%)%s*(.+)") -- 1202
					end -- 1201
					if name then -- 1203
						local pname = name -- 1204
						if desc:match("%[optional%]") or desc:match("%[可选%]") then -- 1205
							pname = pname .. "?" -- 1205
						end -- 1205
						params[#params + 1] = { -- 1207
							name = tostring(pname) .. ": " .. tostring(typ), -- 1207
							desc = "**" .. tostring(name) .. "**: " .. tostring(desc) -- 1208
						} -- 1206
					else -- 1211
						typ = result:match("^@return%s*%(([^%)]-)%)") -- 1211
						if typ then -- 1211
							if returnType then -- 1212
								returnType = returnType .. ", " .. typ -- 1213
							else -- 1215
								returnType = typ -- 1215
							end -- 1212
							result = result:gsub("@return", "**return:**") -- 1216
						end -- 1211
						comments[#comments + 1] = result -- 1217
					end -- 1203
				elseif #comments > 0 then -- 1218
					comments = { } -- 1219
					params = { } -- 1220
					returnType = nil -- 1221
				end -- 1199
			end -- 1184
		end -- 1179
	end -- 1179
	local results = { } -- 1222
	for i, signature in ipairs(signatures) do -- 1223
		local item = { -- 1225
			desc = signature.desc, -- 1225
			doc = "", -- 1226
			file = signature.file, -- 1227
			row = signature.row, -- 1228
			col = signature.col -- 1229
		} -- 1224
		do -- 1231
			local doc = docs[i] -- 1231
			if doc then -- 1231
				item.doc = doc.doc -- 1232
				if doc.params then -- 1233
					item.params = doc.params -- 1234
					item.desc = "function(" .. tostring(table.concat(_anon_func_3(doc), ', ')) .. ")" -- 1235
				elseif doc.returnType then -- 1236
					item.desc = "function()" -- 1237
				end -- 1233
				if doc.returnType then -- 1238
					item.desc = item.desc .. ": " .. tostring(doc.returnType) -- 1238
				end -- 1238
			end -- 1231
		end -- 1231
		results[#results + 1] = item -- 1239
	end -- 1223
	return results -- 1240
end -- 1176
HttpServer:postSchedule("/signature", function(req) -- 1242
	do -- 1243
		local _type_0 = type(req) -- 1243
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1243
		if _tab_0 then -- 1243
			local lang -- 1243
			do -- 1243
				local _obj_0 = req.body -- 1243
				local _type_1 = type(_obj_0) -- 1243
				if "table" == _type_1 or "userdata" == _type_1 then -- 1243
					lang = _obj_0.lang -- 1243
				end -- 1243
			end -- 1243
			local file -- 1243
			do -- 1243
				local _obj_0 = req.body -- 1243
				local _type_1 = type(_obj_0) -- 1243
				if "table" == _type_1 or "userdata" == _type_1 then -- 1243
					file = _obj_0.file -- 1243
				end -- 1243
			end -- 1243
			local content -- 1243
			do -- 1243
				local _obj_0 = req.body -- 1243
				local _type_1 = type(_obj_0) -- 1243
				if "table" == _type_1 or "userdata" == _type_1 then -- 1243
					content = _obj_0.content -- 1243
				end -- 1243
			end -- 1243
			local line -- 1243
			do -- 1243
				local _obj_0 = req.body -- 1243
				local _type_1 = type(_obj_0) -- 1243
				if "table" == _type_1 or "userdata" == _type_1 then -- 1243
					line = _obj_0.line -- 1243
				end -- 1243
			end -- 1243
			local row -- 1243
			do -- 1243
				local _obj_0 = req.body -- 1243
				local _type_1 = type(_obj_0) -- 1243
				if "table" == _type_1 or "userdata" == _type_1 then -- 1243
					row = _obj_0.row -- 1243
				end -- 1243
			end -- 1243
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1243
				local searchPath = getSearchPath(file) -- 1244
				if "tl" == lang or "lua" == lang then -- 1245
					if CheckTIC80Code(content) then -- 1246
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1247
					end -- 1246
					local signatures = teal.getSignatureAsync(content, line, row, searchPath) -- 1248
					if signatures then -- 1248
						signatures = getParamDocs(signatures) -- 1249
						if signatures then -- 1249
							return { -- 1250
								success = true, -- 1250
								signatures = signatures -- 1250
							} -- 1250
						end -- 1249
					end -- 1248
				elseif "yue" == lang then -- 1251
					local luaCodes, targetLine, targetRow, _lineMap = getCompiledYueLine(content, line, row, file, true) -- 1252
					if not luaCodes then -- 1253
						return { -- 1253
							success = false -- 1253
						} -- 1253
					end -- 1253
					do -- 1254
						local chainOp, chainCall = line:match("[^%w_]([%.\\])([^%.\\]+)$") -- 1254
						if chainOp then -- 1254
							local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1255
							if withVar then -- 1255
								targetLine = withVar .. (chainOp == '\\' and ':' or '.') .. chainCall -- 1256
							end -- 1255
						end -- 1254
					end -- 1254
					local signatures = teal.getSignatureAsync(luaCodes, targetLine, targetRow, searchPath) -- 1257
					if signatures then -- 1257
						signatures = getParamDocs(signatures) -- 1258
						if signatures then -- 1258
							return { -- 1259
								success = true, -- 1259
								signatures = signatures -- 1259
							} -- 1259
						end -- 1258
					else -- 1260
						signatures = teal.getSignatureAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1260
						if signatures then -- 1260
							signatures = getParamDocs(signatures) -- 1261
							if signatures then -- 1261
								return { -- 1262
									success = true, -- 1262
									signatures = signatures -- 1262
								} -- 1262
							end -- 1261
						end -- 1260
					end -- 1257
				end -- 1245
			end -- 1243
		end -- 1243
	end -- 1243
	return { -- 1242
		success = false -- 1242
	} -- 1242
end) -- 1242
local luaKeywords = { -- 1265
	'and', -- 1265
	'break', -- 1266
	'do', -- 1267
	'else', -- 1268
	'elseif', -- 1269
	'end', -- 1270
	'false', -- 1271
	'for', -- 1272
	'function', -- 1273
	'goto', -- 1274
	'if', -- 1275
	'in', -- 1276
	'local', -- 1277
	'nil', -- 1278
	'not', -- 1279
	'or', -- 1280
	'repeat', -- 1281
	'return', -- 1282
	'then', -- 1283
	'true', -- 1284
	'until', -- 1285
	'while' -- 1286
} -- 1264
local tealKeywords = { -- 1290
	'record', -- 1290
	'as', -- 1291
	'is', -- 1292
	'type', -- 1293
	'embed', -- 1294
	'enum', -- 1295
	'global', -- 1296
	'any', -- 1297
	'boolean', -- 1298
	'integer', -- 1299
	'number', -- 1300
	'string', -- 1301
	'thread' -- 1302
} -- 1289
local yueKeywords = { -- 1306
	"and", -- 1306
	"break", -- 1307
	"do", -- 1308
	"else", -- 1309
	"elseif", -- 1310
	"false", -- 1311
	"for", -- 1312
	"goto", -- 1313
	"if", -- 1314
	"in", -- 1315
	"local", -- 1316
	"nil", -- 1317
	"not", -- 1318
	"or", -- 1319
	"repeat", -- 1320
	"return", -- 1321
	"then", -- 1322
	"true", -- 1323
	"until", -- 1324
	"while", -- 1325
	"as", -- 1326
	"class", -- 1327
	"continue", -- 1328
	"export", -- 1329
	"extends", -- 1330
	"from", -- 1331
	"global", -- 1332
	"import", -- 1333
	"macro", -- 1334
	"switch", -- 1335
	"try", -- 1336
	"unless", -- 1337
	"using", -- 1338
	"when", -- 1339
	"with" -- 1340
} -- 1305
local _anon_func_4 = function(f) -- 1376
	local _val_0 = Path:getExt(f) -- 1376
	return "ttf" == _val_0 or "otf" == _val_0 -- 1376
end -- 1376
local _anon_func_5 = function(suggestions) -- 1402
	local _tbl_0 = { } -- 1402
	for _index_0 = 1, #suggestions do -- 1402
		local item = suggestions[_index_0] -- 1402
		_tbl_0[item[1] .. item[2]] = item -- 1402
	end -- 1402
	return _tbl_0 -- 1402
end -- 1402
HttpServer:postSchedule("/complete", function(req) -- 1343
	do -- 1344
		local _type_0 = type(req) -- 1344
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1344
		if _tab_0 then -- 1344
			local lang -- 1344
			do -- 1344
				local _obj_0 = req.body -- 1344
				local _type_1 = type(_obj_0) -- 1344
				if "table" == _type_1 or "userdata" == _type_1 then -- 1344
					lang = _obj_0.lang -- 1344
				end -- 1344
			end -- 1344
			local file -- 1344
			do -- 1344
				local _obj_0 = req.body -- 1344
				local _type_1 = type(_obj_0) -- 1344
				if "table" == _type_1 or "userdata" == _type_1 then -- 1344
					file = _obj_0.file -- 1344
				end -- 1344
			end -- 1344
			local content -- 1344
			do -- 1344
				local _obj_0 = req.body -- 1344
				local _type_1 = type(_obj_0) -- 1344
				if "table" == _type_1 or "userdata" == _type_1 then -- 1344
					content = _obj_0.content -- 1344
				end -- 1344
			end -- 1344
			local line -- 1344
			do -- 1344
				local _obj_0 = req.body -- 1344
				local _type_1 = type(_obj_0) -- 1344
				if "table" == _type_1 or "userdata" == _type_1 then -- 1344
					line = _obj_0.line -- 1344
				end -- 1344
			end -- 1344
			local row -- 1344
			do -- 1344
				local _obj_0 = req.body -- 1344
				local _type_1 = type(_obj_0) -- 1344
				if "table" == _type_1 or "userdata" == _type_1 then -- 1344
					row = _obj_0.row -- 1344
				end -- 1344
			end -- 1344
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1344
				local searchPath = getSearchPath(file) -- 1345
				repeat -- 1346
					local item = line:match("require%s*%(%s*['\"]([%w%d-_%./ ]*)$") -- 1347
					if lang == "yue" then -- 1348
						if not item then -- 1349
							item = line:match("require%s*['\"]([%w%d-_%./ ]*)$") -- 1349
						end -- 1349
						if not item then -- 1350
							item = line:match("import%s*['\"]([%w%d-_%.]*)$") -- 1350
						end -- 1350
					end -- 1348
					local searchType = nil -- 1351
					if not item then -- 1352
						item = line:match("Sprite%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1353
						if lang == "yue" then -- 1354
							item = line:match("Sprite%s*['\"]([%w%d-_/ ]*)$") -- 1355
						end -- 1354
						if (item ~= nil) then -- 1356
							searchType = "Image" -- 1356
						end -- 1356
					end -- 1352
					if not item then -- 1357
						item = line:match("Label%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1358
						if lang == "yue" then -- 1359
							item = line:match("Label%s*['\"]([%w%d-_/ ]*)$") -- 1360
						end -- 1359
						if (item ~= nil) then -- 1361
							searchType = "Font" -- 1361
						end -- 1361
					end -- 1357
					if not item then -- 1362
						break -- 1362
					end -- 1362
					local searchPaths = Content.searchPaths -- 1363
					local _list_0 = getSearchFolders(file) -- 1364
					for _index_0 = 1, #_list_0 do -- 1364
						local folder = _list_0[_index_0] -- 1364
						searchPaths[#searchPaths + 1] = folder -- 1365
					end -- 1364
					if searchType then -- 1366
						searchPaths[#searchPaths + 1] = Content.assetPath -- 1366
					end -- 1366
					local tokens -- 1367
					do -- 1367
						local _accum_0 = { } -- 1367
						local _len_0 = 1 -- 1367
						for mod in item:gmatch("([%w%d-_ ]+)[%./]") do -- 1367
							_accum_0[_len_0] = mod -- 1367
							_len_0 = _len_0 + 1 -- 1367
						end -- 1367
						tokens = _accum_0 -- 1367
					end -- 1367
					local suggestions = { } -- 1368
					for _index_0 = 1, #searchPaths do -- 1369
						local path = searchPaths[_index_0] -- 1369
						local sPath = Path(path, table.unpack(tokens)) -- 1370
						if not Content:exist(sPath) then -- 1371
							goto _continue_0 -- 1371
						end -- 1371
						if searchType == "Font" then -- 1372
							local fontPath = Path(sPath, "Font") -- 1373
							if Content:exist(fontPath) then -- 1374
								local _list_1 = Content:getFiles(fontPath) -- 1375
								for _index_1 = 1, #_list_1 do -- 1375
									local f = _list_1[_index_1] -- 1375
									if _anon_func_4(f) then -- 1376
										if "." == f:sub(1, 1) then -- 1377
											goto _continue_1 -- 1377
										end -- 1377
										suggestions[#suggestions + 1] = { -- 1378
											Path:getName(f), -- 1378
											"font", -- 1378
											"field" -- 1378
										} -- 1378
									end -- 1376
									::_continue_1:: -- 1376
								end -- 1375
							end -- 1374
						end -- 1372
						local _list_1 = Content:getFiles(sPath) -- 1379
						for _index_1 = 1, #_list_1 do -- 1379
							local f = _list_1[_index_1] -- 1379
							if "Image" == searchType then -- 1380
								do -- 1381
									local _exp_0 = Path:getExt(f) -- 1381
									if "clip" == _exp_0 or "jpg" == _exp_0 or "png" == _exp_0 or "dds" == _exp_0 or "pvr" == _exp_0 or "ktx" == _exp_0 then -- 1381
										if "." == f:sub(1, 1) then -- 1382
											goto _continue_2 -- 1382
										end -- 1382
										suggestions[#suggestions + 1] = { -- 1383
											f, -- 1383
											"image", -- 1383
											"field" -- 1383
										} -- 1383
									end -- 1381
								end -- 1381
								goto _continue_2 -- 1384
							elseif "Font" == searchType then -- 1385
								do -- 1386
									local _exp_0 = Path:getExt(f) -- 1386
									if "ttf" == _exp_0 or "otf" == _exp_0 then -- 1386
										if "." == f:sub(1, 1) then -- 1387
											goto _continue_2 -- 1387
										end -- 1387
										suggestions[#suggestions + 1] = { -- 1388
											f, -- 1388
											"font", -- 1388
											"field" -- 1388
										} -- 1388
									end -- 1386
								end -- 1386
								goto _continue_2 -- 1389
							end -- 1380
							local _exp_0 = Path:getExt(f) -- 1390
							if "lua" == _exp_0 or "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 1390
								local name = Path:getName(f) -- 1391
								if "d" == Path:getExt(name) then -- 1392
									goto _continue_2 -- 1392
								end -- 1392
								if "." == name:sub(1, 1) then -- 1393
									goto _continue_2 -- 1393
								end -- 1393
								suggestions[#suggestions + 1] = { -- 1394
									name, -- 1394
									"module", -- 1394
									"field" -- 1394
								} -- 1394
							end -- 1390
							::_continue_2:: -- 1380
						end -- 1379
						local _list_2 = Content:getDirs(sPath) -- 1395
						for _index_1 = 1, #_list_2 do -- 1395
							local dir = _list_2[_index_1] -- 1395
							if "." == dir:sub(1, 1) then -- 1396
								goto _continue_3 -- 1396
							end -- 1396
							suggestions[#suggestions + 1] = { -- 1397
								dir, -- 1397
								"folder", -- 1397
								"variable" -- 1397
							} -- 1397
							::_continue_3:: -- 1396
						end -- 1395
						::_continue_0:: -- 1370
					end -- 1369
					if item == "" and not searchType then -- 1398
						local _list_1 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1399
						for _index_0 = 1, #_list_1 do -- 1399
							local _des_0 = _list_1[_index_0] -- 1399
							local name = _des_0[1] -- 1399
							suggestions[#suggestions + 1] = { -- 1400
								name, -- 1400
								"dora module", -- 1400
								"function" -- 1400
							} -- 1400
						end -- 1399
					end -- 1398
					if #suggestions > 0 then -- 1401
						do -- 1402
							local _accum_0 = { } -- 1402
							local _len_0 = 1 -- 1402
							for _, v in pairs(_anon_func_5(suggestions)) do -- 1402
								_accum_0[_len_0] = v -- 1402
								_len_0 = _len_0 + 1 -- 1402
							end -- 1402
							suggestions = _accum_0 -- 1402
						end -- 1402
						return { -- 1403
							success = true, -- 1403
							suggestions = suggestions -- 1403
						} -- 1403
					else -- 1405
						return { -- 1405
							success = false -- 1405
						} -- 1405
					end -- 1401
				until true -- 1346
				if "tl" == lang or "lua" == lang then -- 1407
					do -- 1408
						local isTIC80 = CheckTIC80Code(content) -- 1408
						if isTIC80 then -- 1408
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1409
						end -- 1408
					end -- 1408
					local suggestions = teal.completeAsync(content, line, row, searchPath) -- 1410
					if not line:match("[%.:]$") then -- 1411
						local checkSet -- 1412
						do -- 1412
							local _tbl_0 = { } -- 1412
							for _index_0 = 1, #suggestions do -- 1412
								local _des_0 = suggestions[_index_0] -- 1412
								local name = _des_0[1] -- 1412
								_tbl_0[name] = true -- 1412
							end -- 1412
							checkSet = _tbl_0 -- 1412
						end -- 1412
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1413
						for _index_0 = 1, #_list_0 do -- 1413
							local item = _list_0[_index_0] -- 1413
							if not checkSet[item[1]] then -- 1414
								suggestions[#suggestions + 1] = item -- 1414
							end -- 1414
						end -- 1413
						for _index_0 = 1, #luaKeywords do -- 1415
							local word = luaKeywords[_index_0] -- 1415
							suggestions[#suggestions + 1] = { -- 1416
								word, -- 1416
								"keyword", -- 1416
								"keyword" -- 1416
							} -- 1416
						end -- 1415
						if lang == "tl" then -- 1417
							for _index_0 = 1, #tealKeywords do -- 1418
								local word = tealKeywords[_index_0] -- 1418
								suggestions[#suggestions + 1] = { -- 1419
									word, -- 1419
									"keyword", -- 1419
									"keyword" -- 1419
								} -- 1419
							end -- 1418
						end -- 1417
					end -- 1411
					if #suggestions > 0 then -- 1420
						return { -- 1421
							success = true, -- 1421
							suggestions = suggestions -- 1421
						} -- 1421
					end -- 1420
				elseif "yue" == lang then -- 1422
					local suggestions = { } -- 1423
					local gotGlobals = false -- 1424
					do -- 1425
						local luaCodes, targetLine, targetRow = getCompiledYueLine(content, line, row, file, true) -- 1425
						if luaCodes then -- 1425
							gotGlobals = true -- 1426
							do -- 1427
								local chainOp = line:match("[^%w_]([%.\\])$") -- 1427
								if chainOp then -- 1427
									local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1428
									if not withVar then -- 1429
										return { -- 1429
											success = false -- 1429
										} -- 1429
									end -- 1429
									targetLine = tostring(withVar) .. tostring(chainOp == '\\' and ':' or '.') -- 1430
								elseif line:match("^([%.\\])$") then -- 1431
									return { -- 1432
										success = false -- 1432
									} -- 1432
								end -- 1427
							end -- 1427
							local _list_0 = teal.completeAsync(luaCodes, targetLine, targetRow, searchPath) -- 1433
							for _index_0 = 1, #_list_0 do -- 1433
								local item = _list_0[_index_0] -- 1433
								suggestions[#suggestions + 1] = item -- 1433
							end -- 1433
							if #suggestions == 0 then -- 1434
								local _list_1 = teal.completeAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1435
								for _index_0 = 1, #_list_1 do -- 1435
									local item = _list_1[_index_0] -- 1435
									suggestions[#suggestions + 1] = item -- 1435
								end -- 1435
							end -- 1434
						end -- 1425
					end -- 1425
					if not line:match("[%.:\\][%w_]+[%.\\]?$") and not line:match("[%.\\]$") then -- 1436
						local checkSet -- 1437
						do -- 1437
							local _tbl_0 = { } -- 1437
							for _index_0 = 1, #suggestions do -- 1437
								local _des_0 = suggestions[_index_0] -- 1437
								local name = _des_0[1] -- 1437
								_tbl_0[name] = true -- 1437
							end -- 1437
							checkSet = _tbl_0 -- 1437
						end -- 1437
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1438
						for _index_0 = 1, #_list_0 do -- 1438
							local item = _list_0[_index_0] -- 1438
							if not checkSet[item[1]] then -- 1439
								suggestions[#suggestions + 1] = item -- 1439
							end -- 1439
						end -- 1438
						if not gotGlobals then -- 1440
							local _list_1 = teal.completeAsync("", "x", 1, searchPath) -- 1441
							for _index_0 = 1, #_list_1 do -- 1441
								local item = _list_1[_index_0] -- 1441
								if not checkSet[item[1]] then -- 1442
									suggestions[#suggestions + 1] = item -- 1442
								end -- 1442
							end -- 1441
						end -- 1440
						for _index_0 = 1, #yueKeywords do -- 1443
							local word = yueKeywords[_index_0] -- 1443
							if not checkSet[word] then -- 1444
								suggestions[#suggestions + 1] = { -- 1445
									word, -- 1445
									"keyword", -- 1445
									"keyword" -- 1445
								} -- 1445
							end -- 1444
						end -- 1443
					end -- 1436
					if #suggestions > 0 then -- 1446
						return { -- 1447
							success = true, -- 1447
							suggestions = suggestions -- 1447
						} -- 1447
					end -- 1446
				elseif "xml" == lang then -- 1448
					local items = xml.complete(content) -- 1449
					if #items > 0 then -- 1450
						local suggestions -- 1451
						do -- 1451
							local _accum_0 = { } -- 1451
							local _len_0 = 1 -- 1451
							for _index_0 = 1, #items do -- 1451
								local _des_0 = items[_index_0] -- 1451
								local label, insertText = _des_0[1], _des_0[2] -- 1451
								_accum_0[_len_0] = { -- 1452
									label, -- 1452
									insertText, -- 1452
									"field" -- 1452
								} -- 1452
								_len_0 = _len_0 + 1 -- 1452
							end -- 1451
							suggestions = _accum_0 -- 1451
						end -- 1451
						return { -- 1453
							success = true, -- 1453
							suggestions = suggestions -- 1453
						} -- 1453
					end -- 1450
				end -- 1407
			end -- 1344
		end -- 1344
	end -- 1344
	return { -- 1343
		success = false -- 1343
	} -- 1343
end) -- 1343
local getUploadFilename -- 1455
getUploadFilename = function(req, multipartFilename) -- 1455
	local filename = req.params.name -- 1456
	if not (type(filename) == "string" and filename ~= "") then -- 1457
		filename = multipartFilename -- 1457
	end -- 1457
	if not (type(filename) == "string" and filename ~= "") then -- 1458
		return -- 1458
	end -- 1458
	if filename:sub(1, 1) == "/" or filename:sub(-1) == "/" or filename:find("//", 1, true) or filename:find("\\", 1, true) or filename:find(":", 1, true) or filename:find("\0", 1, true) then -- 1461
		return -- 1461
	end -- 1461
	local parts -- 1462
	do -- 1462
		local _accum_0 = { } -- 1462
		local _len_0 = 1 -- 1462
		for part in filename:gmatch("[^/]+") do -- 1462
			_accum_0[_len_0] = part -- 1462
			_len_0 = _len_0 + 1 -- 1462
		end -- 1462
		parts = _accum_0 -- 1462
	end -- 1462
	if #parts == 0 then -- 1463
		return -- 1463
	end -- 1463
	for _index_0 = 1, #parts do -- 1464
		local part = parts[_index_0] -- 1464
		if part == "." or part == ".." or part == "" then -- 1465
			return -- 1465
		end -- 1465
	end -- 1464
	return filename -- 1466
end -- 1455
HttpServer:upload("/upload", function(req, multipartFilename) -- 1470
	do -- 1471
		local _type_0 = type(req) -- 1471
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1471
		if _tab_0 then -- 1471
			local path -- 1471
			do -- 1471
				local _obj_0 = req.params -- 1471
				local _type_1 = type(_obj_0) -- 1471
				if "table" == _type_1 or "userdata" == _type_1 then -- 1471
					path = _obj_0.path -- 1471
				end -- 1471
			end -- 1471
			if path ~= nil then -- 1471
				local filename = getUploadFilename(req, multipartFilename) -- 1472
				if filename then -- 1472
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1473
					if not Content:exist(uploadPath) then -- 1474
						Content:mkdir(uploadPath) -- 1475
					end -- 1474
					local targetPath = Path(uploadPath, filename) -- 1476
					Content:mkdir(Path:getPath(targetPath)) -- 1477
					return targetPath -- 1478
				end -- 1472
			end -- 1471
		end -- 1471
	end -- 1471
	return nil -- 1470
end, function(req, file) -- 1479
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
				path = Path(Content.writablePath, path) -- 1481
				if Content:exist(path) then -- 1482
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1483
					local targetPath = Path(path, Path:getRelative(file, uploadPath)) -- 1484
					Content:mkdir(Path:getPath(targetPath)) -- 1485
					if Content:move(file, targetPath) then -- 1486
						return true -- 1487
					end -- 1486
				end -- 1482
			end -- 1480
		end -- 1480
	end -- 1480
	return false -- 1479
end) -- 1468
HttpServer:post("/list", function(req) -- 1490
	do -- 1491
		local _type_0 = type(req) -- 1491
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1491
		if _tab_0 then -- 1491
			local path -- 1491
			do -- 1491
				local _obj_0 = req.body -- 1491
				local _type_1 = type(_obj_0) -- 1491
				if "table" == _type_1 or "userdata" == _type_1 then -- 1491
					path = _obj_0.path -- 1491
				end -- 1491
			end -- 1491
			if path ~= nil then -- 1491
				if Content:exist(path) then -- 1492
					local files = { } -- 1493
					local visitAssets -- 1494
					visitAssets = function(path, folder) -- 1494
						local dirs = Content:getDirs(path) -- 1495
						for _index_0 = 1, #dirs do -- 1496
							local dir = dirs[_index_0] -- 1496
							if dir:match("^%.") or dir == "node_modules" then -- 1497
								goto _continue_0 -- 1497
							end -- 1497
							local current -- 1498
							if folder == "" then -- 1498
								current = dir -- 1499
							else -- 1501
								current = Path(folder, dir) -- 1501
							end -- 1498
							files[#files + 1] = current -- 1502
							visitAssets(Path(path, dir), current) -- 1503
							::_continue_0:: -- 1497
						end -- 1496
						local fs = Content:getFiles(path) -- 1504
						for _index_0 = 1, #fs do -- 1505
							local f = fs[_index_0] -- 1505
							if (".DS_Store" == f) then -- 1506
								goto _continue_1 -- 1507
							end -- 1506
							if folder == "" then -- 1508
								files[#files + 1] = f -- 1509
							else -- 1511
								files[#files + 1] = Path(folder, f) -- 1511
							end -- 1508
							::_continue_1:: -- 1506
						end -- 1505
					end -- 1494
					visitAssets(path, "") -- 1512
					if #files == 0 then -- 1513
						files = nil -- 1513
					end -- 1513
					return { -- 1514
						success = true, -- 1514
						files = files -- 1514
					} -- 1514
				end -- 1492
			end -- 1491
		end -- 1491
	end -- 1491
	return { -- 1490
		success = false -- 1490
	} -- 1490
end) -- 1490
local updater = require("Tools.SelfUpdater.Service") -- 1517
HttpServer:post("/engine-update/state", function() -- 1518
	return require("Script.Dev.Entry").getUpdateState() -- 1518
end) -- 1518
HttpServer:post("/engine-update/check", function(req) -- 1519
	local source = req.body and req.body.source -- 1520
	if not (source == nil or ("AtomGit" == source or "GitHub" == source)) then -- 1521
		return { -- 1521
			success = false -- 1521
		} -- 1521
	end -- 1521
	return { -- 1522
		success = require("Script.Dev.Entry").checkForUpdates(true, source) -- 1522
	} -- 1522
end) -- 1519
HttpServer:post("/engine-update/download", function(req) -- 1523
	local target = req.body and req.body.platform -- 1524
	if target ~= nil then -- 1525
		if not (("windows-x64" == target or "windows-x64-opengl" == target or "windows-x64-msi" == target or "windows-x64-opengl-msi" == target)) then -- 1526
			return { -- 1526
				success = false -- 1526
			} -- 1526
		end -- 1526
	end -- 1525
	return { -- 1527
		success = updater.downloadUpdate(target) -- 1527
	} -- 1527
end) -- 1523
HttpServer:post("/engine-update/cancel", function() -- 1528
	return { -- 1528
		success = updater.cancelOperation() -- 1528
	} -- 1528
end) -- 1528
HttpServer:post("/engine-update/discard", function() -- 1529
	return { -- 1529
		success = updater.discardPrepared() -- 1529
	} -- 1529
end) -- 1529
HttpServer:post("/engine-update/ignore", function() -- 1530
	return { -- 1530
		success = updater.ignoreUpdate() -- 1530
	} -- 1530
end) -- 1530
HttpServer:post("/engine-update/install", function(req) -- 1531
	return { -- 1531
		success = updater.installUpdate(req.body and req.body.confirmed == true) -- 1531
	} -- 1531
end) -- 1531
HttpServer:post("/info", function(req) -- 1533
	local Entry = require("Script.Dev.Entry") -- 1534
	local config = Entry.getConfig() -- 1535
	do -- 1536
		local _type_0 = type(req) -- 1536
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1536
		if _tab_0 then -- 1536
			local webIDETourCompleted -- 1536
			do -- 1536
				local _obj_0 = req.body -- 1536
				local _type_1 = type(_obj_0) -- 1536
				if "table" == _type_1 or "userdata" == _type_1 then -- 1536
					webIDETourCompleted = _obj_0.webIDETourCompleted -- 1536
				end -- 1536
			end -- 1536
			if webIDETourCompleted ~= nil then -- 1536
				config.webIDETourCompleted = webIDETourCompleted == true -- 1537
			end -- 1536
		end -- 1536
	end -- 1536
	local webProfiler, drawerWidth, webIDETourCompleted = config.webProfiler, config.drawerWidth, config.webIDETourCompleted -- 1538
	local engineDev = Entry.getEngineDev() -- 1539
	Entry.connectWebIDE(req.body and req.body.embedded == true) -- 1540
	return { -- 1542
		platform = App.platform, -- 1542
		locale = App.locale, -- 1543
		version = App.version, -- 1544
		debugging = App.debugging, -- 1544
		localAccess = req.localAccess == true, -- 1544
		engineDev = engineDev, -- 1545
		webProfiler = webProfiler, -- 1546
		drawerWidth = drawerWidth, -- 1547
		webIDETourCompleted = webIDETourCompleted == true -- 1548
	} -- 1541
end) -- 1533
HttpServer:post("/workspace", function(req) -- 1550
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1551
		return { -- 1551
			success = false, -- 1551
			code = "UNSUPPORTED_PLATFORM" -- 1551
		} -- 1551
	end -- 1551
	local Entry = require("Script.Dev.Entry") -- 1552
	do -- 1553
		local _type_0 = type(req) -- 1553
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1553
		if _tab_0 then -- 1553
			local action -- 1553
			do -- 1553
				local _obj_0 = req.body -- 1553
				local _type_1 = type(_obj_0) -- 1553
				if "table" == _type_1 or "userdata" == _type_1 then -- 1553
					action = _obj_0.action -- 1553
				end -- 1553
			end -- 1553
			local requestId -- 1553
			do -- 1553
				local _obj_0 = req.body -- 1553
				local _type_1 = type(_obj_0) -- 1553
				if "table" == _type_1 or "userdata" == _type_1 then -- 1553
					requestId = _obj_0.requestId -- 1553
				end -- 1553
			end -- 1553
			if action ~= nil and requestId ~= nil then -- 1553
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1554
					return invalidArguments -- 1554
				end -- 1554
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1556
				thread(function() -- 1558
					sleep() -- 1559
					local finish -- 1560
					finish = function(result) -- 1560
						result.name = "WorkspaceResult" -- 1561
						result.requestId = requestId -- 1562
						return emit("AppWS", "Send", json.encode(result)) -- 1563
					end -- 1560
					if action == "choose" then -- 1564
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1565
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1566
						return finish({ -- 1567
							success = false, -- 1567
							code = "WEB_IDE_CONNECTED" -- 1567
						}) -- 1567
					else -- 1569
						Entry.setWorkspace(Content.appPath) -- 1569
						return finish({ -- 1570
							success = true -- 1570
						}) -- 1570
					end -- 1564
				end) -- 1558
				return { -- 1571
					success = true -- 1571
				} -- 1571
			end -- 1553
		end -- 1553
	end -- 1553
	return invalidArguments -- 1550
end) -- 1550
local ensureLLMConfigTable -- 1573
ensureLLMConfigTable = function() -- 1573
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1574
	if columns and #columns > 0 then -- 1575
		local expected = { -- 1577
			id = true, -- 1577
			name = true, -- 1578
			url = true, -- 1579
			model = true, -- 1580
			api_key = true, -- 1581
			context_window = true, -- 1582
			temperature = true, -- 1583
			max_tokens = true, -- 1584
			reasoning_effort = true, -- 1585
			custom_options = true, -- 1586
			supports_function_calling = true, -- 1587
			active = true, -- 1588
			created_at = true, -- 1589
			updated_at = true -- 1590
		} -- 1576
		local existing = { } -- 1592
		local valid = true -- 1593
		for _index_0 = 1, #columns do -- 1594
			local row = columns[_index_0] -- 1594
			local columnName = tostring(row[2]) -- 1595
			existing[columnName] = true -- 1596
			if not expected[columnName] then -- 1597
				valid = false -- 1598
				break -- 1599
			end -- 1597
		end -- 1594
		if valid then -- 1600
			if not existing.context_window then -- 1601
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1602
			end -- 1601
			if not existing.temperature then -- 1603
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1604
			end -- 1603
			if not existing.max_tokens then -- 1605
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1606
			end -- 1605
			if not existing.reasoning_effort then -- 1607
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1608
			end -- 1607
			if not existing.custom_options then -- 1609
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1610
			end -- 1609
		else -- 1612
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1612
		end -- 1600
	end -- 1575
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
	]]) -- 1613
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1632
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1633
end -- 1573
local normalizeContextWindow -- 1635
normalizeContextWindow = function(value) -- 1635
	local contextWindow = tonumber(value) -- 1636
	if contextWindow == nil or contextWindow < 64000 then -- 1637
		return 64000 -- 1638
	end -- 1637
	return math.max(64000, math.floor(contextWindow)) -- 1639
end -- 1635
local normalizeTemperature -- 1641
normalizeTemperature = function(value) -- 1641
	local temperature = tonumber(value) -- 1642
	if temperature == nil then -- 1643
		return 0.1 -- 1644
	end -- 1643
	return math.max(0, math.min(2, temperature)) -- 1645
end -- 1641
local normalizeMaxTokens -- 1647
normalizeMaxTokens = function(value) -- 1647
	local maxTokens = tonumber(value) -- 1648
	if maxTokens == nil or maxTokens < 1 then -- 1649
		return 64000 -- 1650
	end -- 1649
	return math.max(1, math.floor(maxTokens)) -- 1651
end -- 1647
local normalizeReasoningEffort -- 1653
normalizeReasoningEffort = function(value) -- 1653
	if value == nil then -- 1654
		return "" -- 1655
	end -- 1654
	local effort = tostring(value) -- 1656
	return effort:match("^%s*(.-)%s*$") or "" -- 1657
end -- 1653
local normalizeCustomOptions -- 1659
normalizeCustomOptions = function(value) -- 1659
	if value == nil then -- 1660
		return "" -- 1661
	end -- 1660
	local options = tostring(value) -- 1662
	options = options:match("^%s*(.-)%s*$") or "" -- 1663
	return options -- 1664
end -- 1659
local validateCustomOptions -- 1666
validateCustomOptions = function(value) -- 1666
	local options = normalizeCustomOptions(value) -- 1667
	if options == "" then -- 1668
		return true -- 1668
	end -- 1668
	if not options:match("^%s*{") then -- 1669
		return false -- 1669
	end -- 1669
	local decoded = json.decode(options) -- 1670
	return type(decoded) == "table" -- 1671
end -- 1666
HttpServer:post("/llm/list", function() -- 1673
	ensureLLMConfigTable() -- 1674
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1675
	local items -- 1679
	if rows and #rows > 0 then -- 1679
		local _accum_0 = { } -- 1680
		local _len_0 = 1 -- 1680
		for _index_0 = 1, #rows do -- 1680
			local _des_0 = rows[_index_0] -- 1680
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1680
			_accum_0[_len_0] = { -- 1681
				id = id, -- 1681
				name = name, -- 1681
				url = url, -- 1681
				model = model, -- 1681
				key = key, -- 1681
				contextWindow = normalizeContextWindow(contextWindow), -- 1681
				temperature = normalizeTemperature(temperature), -- 1681
				maxTokens = normalizeMaxTokens(maxTokens), -- 1681
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1681
				customOptions = normalizeCustomOptions(customOptions) -- 1681
			} -- 1681
			_len_0 = _len_0 + 1 -- 1681
		end -- 1680
		items = _accum_0 -- 1679
	end -- 1679
	return { -- 1682
		success = true, -- 1682
		items = items -- 1682
	} -- 1682
end) -- 1673
HttpServer:post("/llm/create", function(req) -- 1684
	ensureLLMConfigTable() -- 1685
	do -- 1686
		local _type_0 = type(req) -- 1686
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1686
		if _tab_0 then -- 1686
			local body = req.body -- 1686
			if body ~= nil then -- 1686
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1687
				local now = os.time() -- 1688
				if name == nil or url == nil or model == nil or key == nil then -- 1689
					return invalidArguments -- 1690
				end -- 1689
				local names = require("Agent.Config.LLMConfigNames") -- 1691
				name = names.normalizeLLMConfigName(name) -- 1692
				if not name then -- 1693
					return { -- 1693
						success = false, -- 1693
						code = "INVALID_LLM_CONFIG_NAME", -- 1693
						message = "LLM configuration name must be a non-empty string" -- 1693
					} -- 1693
				end -- 1693
				local nameCheck = names.checkLLMConfigName(name) -- 1694
				if not nameCheck.success then -- 1695
					return nameCheck -- 1695
				end -- 1695
				contextWindow = normalizeContextWindow(contextWindow) -- 1696
				temperature = normalizeTemperature(temperature) -- 1697
				maxTokens = normalizeMaxTokens(maxTokens) -- 1698
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1699
				customOptions = normalizeCustomOptions(customOptions) -- 1700
				if not validateCustomOptions(customOptions) then -- 1701
					return { -- 1701
						success = false, -- 1701
						message = "customOptions must be a JSON object" -- 1701
					} -- 1701
				end -- 1701
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1708
					tostring(name), -- 1708
					tostring(url), -- 1709
					tostring(model), -- 1710
					tostring(key), -- 1711
					contextWindow, -- 1712
					temperature, -- 1713
					maxTokens, -- 1714
					reasoningEffort, -- 1715
					customOptions, -- 1716
					1, -- 1717
					now, -- 1718
					now -- 1719
				}) -- 1702
				if affected < 0 then -- 1721
					nameCheck = names.checkLLMConfigName(name) -- 1722
					if not nameCheck.success then -- 1723
						return nameCheck -- 1723
					end -- 1723
				end -- 1721
				return { -- 1724
					success = affected > 0 -- 1724
				} -- 1724
			end -- 1686
		end -- 1686
	end -- 1686
	return invalidArguments -- 1684
end) -- 1684
HttpServer:post("/llm/update", function(req) -- 1726
	ensureLLMConfigTable() -- 1727
	do -- 1728
		local _type_0 = type(req) -- 1728
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1728
		if _tab_0 then -- 1728
			local body = req.body -- 1728
			if body ~= nil then -- 1728
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1729
				local now = os.time() -- 1730
				id = tonumber(id) -- 1731
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1732
					return invalidArguments -- 1732
				end -- 1732
				local names = require("Agent.Config.LLMConfigNames") -- 1733
				name = names.normalizeLLMConfigName(name) -- 1734
				if not name then -- 1735
					return { -- 1735
						success = false, -- 1735
						code = "INVALID_LLM_CONFIG_NAME", -- 1735
						message = "LLM configuration name must be a non-empty string" -- 1735
					} -- 1735
				end -- 1735
				local nameCheck = names.checkLLMConfigName(name, id) -- 1736
				if not nameCheck.success then -- 1737
					return nameCheck -- 1737
				end -- 1737
				contextWindow = normalizeContextWindow(contextWindow) -- 1738
				temperature = normalizeTemperature(temperature) -- 1739
				maxTokens = normalizeMaxTokens(maxTokens) -- 1740
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1741
				customOptions = normalizeCustomOptions(customOptions) -- 1742
				if not validateCustomOptions(customOptions) then -- 1743
					return { -- 1743
						success = false, -- 1743
						message = "customOptions must be a JSON object" -- 1743
					} -- 1743
				end -- 1743
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1748
					tostring(name), -- 1748
					tostring(url), -- 1749
					tostring(model), -- 1750
					tostring(key), -- 1751
					contextWindow, -- 1752
					temperature, -- 1753
					maxTokens, -- 1754
					reasoningEffort, -- 1755
					customOptions, -- 1756
					now, -- 1757
					id -- 1758
				}) -- 1744
				if affected < 0 then -- 1760
					nameCheck = names.checkLLMConfigName(name, id) -- 1761
					if not nameCheck.success then -- 1762
						return nameCheck -- 1762
					end -- 1762
				end -- 1760
				return { -- 1763
					success = affected > 0 -- 1763
				} -- 1763
			end -- 1728
		end -- 1728
	end -- 1728
	return invalidArguments -- 1726
end) -- 1726
HttpServer:post("/llm/delete", function(req) -- 1765
	ensureLLMConfigTable() -- 1766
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
				id = tonumber(id) -- 1768
				if id == nil then -- 1769
					return invalidArguments -- 1769
				end -- 1769
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1770
					id -- 1770
				}) -- 1770
				return { -- 1771
					success = affected >= 0 -- 1771
				} -- 1771
			end -- 1767
		end -- 1767
	end -- 1767
	return invalidArguments -- 1765
end) -- 1765
HttpServer:post("/local-agent/list", function() -- 1773
	return { -- 1774
		success = true, -- 1774
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1774
		items = AgentLocalAgent.listConfigs() -- 1774
	} -- 1774
end) -- 1773
HttpServer:post("/local-agent/save", function(req) -- 1776
	do -- 1777
		local _type_0 = type(req) -- 1777
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1777
		if _tab_0 then -- 1777
			local body = req.body -- 1777
			if body ~= nil then -- 1777
				return AgentLocalAgent.saveConfig(body) -- 1778
			end -- 1777
		end -- 1777
	end -- 1777
	return invalidArguments -- 1776
end) -- 1776
HttpServer:post("/local-agent/delete", function(req) -- 1780
	do -- 1781
		local _type_0 = type(req) -- 1781
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1781
		if _tab_0 then -- 1781
			local id -- 1781
			do -- 1781
				local _obj_0 = req.body -- 1781
				local _type_1 = type(_obj_0) -- 1781
				if "table" == _type_1 or "userdata" == _type_1 then -- 1781
					id = _obj_0.id -- 1781
				end -- 1781
			end -- 1781
			if id ~= nil then -- 1781
				return AgentLocalAgent.deleteConfig(id) -- 1782
			end -- 1781
		end -- 1781
	end -- 1781
	return invalidArguments -- 1780
end) -- 1780
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1784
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
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1786
			end -- 1785
		end -- 1785
	end -- 1785
	return invalidArguments -- 1784
end) -- 1784
HttpServer:post("/stat", function(req) -- 1788
	do -- 1789
		local _type_0 = type(req) -- 1789
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1789
		if _tab_0 then -- 1789
			local path -- 1789
			do -- 1789
				local _obj_0 = req.body -- 1789
				local _type_1 = type(_obj_0) -- 1789
				if "table" == _type_1 or "userdata" == _type_1 then -- 1789
					path = _obj_0.path -- 1789
				end -- 1789
			end -- 1789
			if path ~= nil then -- 1789
				if not Content:exist(path) then -- 1790
					return { -- 1791
						success = false, -- 1791
						message = "target not existed" -- 1791
					} -- 1791
				end -- 1790
				if Content:isdir(path) then -- 1792
					return { -- 1793
						success = false, -- 1793
						message = "failed to stat a directory" -- 1793
					} -- 1793
				end -- 1792
				local size, isBinary = Content:getAttr(path) -- 1794
				if size then -- 1794
					return { -- 1795
						success = true, -- 1795
						size = size, -- 1795
						isBinary = isBinary -- 1795
					} -- 1795
				end -- 1794
			end -- 1789
		end -- 1789
	end -- 1789
	return { -- 1788
		success = false, -- 1788
		message = "failed to stat" -- 1788
	} -- 1788
end) -- 1788
HttpServer:post("/new", function(req) -- 1797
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
			local content -- 1798
			do -- 1798
				local _obj_0 = req.body -- 1798
				local _type_1 = type(_obj_0) -- 1798
				if "table" == _type_1 or "userdata" == _type_1 then -- 1798
					content = _obj_0.content -- 1798
				end -- 1798
			end -- 1798
			local folder -- 1798
			do -- 1798
				local _obj_0 = req.body -- 1798
				local _type_1 = type(_obj_0) -- 1798
				if "table" == _type_1 or "userdata" == _type_1 then -- 1798
					folder = _obj_0.folder -- 1798
				end -- 1798
			end -- 1798
			if path ~= nil and content ~= nil and folder ~= nil then -- 1798
				if Content:exist(path) then -- 1799
					return { -- 1800
						success = false, -- 1800
						message = "TargetExisted" -- 1800
					} -- 1800
				end -- 1799
				local parent = Path:getPath(path) -- 1801
				local files = Content:getFiles(parent) -- 1802
				if folder then -- 1803
					local name = Path:getFilename(path):lower() -- 1804
					for _index_0 = 1, #files do -- 1805
						local file = files[_index_0] -- 1805
						if name == Path:getFilename(file):lower() then -- 1806
							return { -- 1807
								success = false, -- 1807
								message = "TargetExisted" -- 1807
							} -- 1807
						end -- 1806
					end -- 1805
					if Content:mkdir(path) then -- 1808
						return { -- 1809
							success = true -- 1809
						} -- 1809
					end -- 1808
				else -- 1811
					local name = Path:getName(path):lower() -- 1811
					local targetExt = Path:getExt(path) -- 1812
					for _index_0 = 1, #files do -- 1813
						local file = files[_index_0] -- 1813
						if name == Path:getName(file):lower() then -- 1814
							local ext = Path:getExt(file) -- 1815
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1816
								goto _continue_0 -- 1817
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1818
								goto _continue_0 -- 1819
							end -- 1816
							return { -- 1820
								success = false, -- 1820
								message = "SourceExisted" -- 1820
							} -- 1820
						end -- 1814
						::_continue_0:: -- 1814
					end -- 1813
					if Content:save(path, content) then -- 1821
						return { -- 1822
							success = true -- 1822
						} -- 1822
					end -- 1821
				end -- 1803
			end -- 1798
		end -- 1798
	end -- 1798
	return { -- 1797
		success = false, -- 1797
		message = "Failed" -- 1797
	} -- 1797
end) -- 1797
local deleteAsset -- 1824
deleteAsset = function(path) -- 1824
	if not Content:exist(path) then -- 1825
		return false -- 1825
	end -- 1825
	local projectRoot -- 1826
	if Content:isdir(path) and isProjectRootDir(path) then -- 1826
		projectRoot = path -- 1826
	else -- 1826
		projectRoot = nil -- 1826
	end -- 1826
	local parent = Path:getPath(path) -- 1827
	local files = Content:getFiles(parent) -- 1828
	local name = Path:getName(path):lower() -- 1829
	local ext = Path:getExt(path) -- 1830
	for _index_0 = 1, #files do -- 1831
		local file = files[_index_0] -- 1831
		if name == Path:getName(file):lower() then -- 1832
			local _exp_0 = Path:getExt(file) -- 1833
			if "tl" == _exp_0 then -- 1833
				if ("vs" == ext) then -- 1833
					Content:remove(Path(parent, file)) -- 1834
				end -- 1833
			elseif "lua" == _exp_0 then -- 1835
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1835
					Content:remove(Path(parent, file)) -- 1836
				end -- 1835
			end -- 1833
		end -- 1832
	end -- 1831
	if Content:remove(path) then -- 1837
		if projectRoot then -- 1838
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1839
		end -- 1838
		return true -- 1840
	end -- 1837
	return false -- 1841
end -- 1824
local moveAsset -- 1843
moveAsset = function(old, new) -- 1843
	if not (Content:exist(old) and not Content:exist(new)) then -- 1844
		return false -- 1844
	end -- 1844
	local renamedDir = Content:isdir(old) -- 1845
	local parent = Path:getPath(new) -- 1846
	local files = Content:getFiles(parent) -- 1847
	if renamedDir then -- 1848
		local name = Path:getFilename(new):lower() -- 1849
		for _index_0 = 1, #files do -- 1850
			local file = files[_index_0] -- 1850
			if name == Path:getFilename(file):lower() then -- 1851
				return false -- 1852
			end -- 1851
		end -- 1850
	else -- 1854
		local name = Path:getName(new):lower() -- 1854
		local ext = Path:getExt(new) -- 1855
		for _index_0 = 1, #files do -- 1856
			local file = files[_index_0] -- 1856
			if name == Path:getName(file):lower() then -- 1857
				local fileExt = Path:getExt(file) -- 1858
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1859
					goto _continue_0 -- 1860
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1861
					goto _continue_0 -- 1862
				end -- 1859
				return false -- 1863
			end -- 1857
			::_continue_0:: -- 1857
		end -- 1856
	end -- 1848
	if not Content:move(old, new) then -- 1864
		return false -- 1864
	end -- 1864
	if renamedDir then -- 1865
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1866
	end -- 1865
	local newParent = Path:getPath(new) -- 1867
	parent = Path:getPath(old) -- 1868
	files = Content:getFiles(parent) -- 1869
	local newName = Path:getName(new) -- 1870
	local oldName = Path:getName(old) -- 1871
	local name = oldName:lower() -- 1872
	local ext = Path:getExt(old) -- 1873
	for _index_0 = 1, #files do -- 1874
		local file = files[_index_0] -- 1874
		if name == Path:getName(file):lower() then -- 1875
			local _exp_0 = Path:getExt(file) -- 1876
			if "tl" == _exp_0 then -- 1876
				if ("vs" == ext) then -- 1876
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1877
				end -- 1876
			elseif "lua" == _exp_0 then -- 1878
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1878
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1879
				end -- 1878
			end -- 1876
		end -- 1875
	end -- 1874
	return true -- 1880
end -- 1843
HttpServer:post("/delete", function(req) -- 1882
	do -- 1883
		local _type_0 = type(req) -- 1883
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1883
		if _tab_0 then -- 1883
			local path -- 1883
			do -- 1883
				local _obj_0 = req.body -- 1883
				local _type_1 = type(_obj_0) -- 1883
				if "table" == _type_1 or "userdata" == _type_1 then -- 1883
					path = _obj_0.path -- 1883
				end -- 1883
			end -- 1883
			if path ~= nil then -- 1883
				if isIDEWebViewProfilePath(path, true) then -- 1884
					return { -- 1884
						success = false, -- 1884
						message = "Cannot delete the IDE WebView2 data directory" -- 1884
					} -- 1884
				end -- 1884
				if deleteAsset(path) then -- 1885
					return { -- 1885
						success = true -- 1885
					} -- 1885
				end -- 1885
			end -- 1883
		end -- 1883
	end -- 1883
	return { -- 1882
		success = false -- 1882
	} -- 1882
end) -- 1882
HttpServer:post("/rename", function(req) -- 1887
	do -- 1888
		local _type_0 = type(req) -- 1888
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1888
		if _tab_0 then -- 1888
			local old -- 1888
			do -- 1888
				local _obj_0 = req.body -- 1888
				local _type_1 = type(_obj_0) -- 1888
				if "table" == _type_1 or "userdata" == _type_1 then -- 1888
					old = _obj_0.old -- 1888
				end -- 1888
			end -- 1888
			local new -- 1888
			do -- 1888
				local _obj_0 = req.body -- 1888
				local _type_1 = type(_obj_0) -- 1888
				if "table" == _type_1 or "userdata" == _type_1 then -- 1888
					new = _obj_0.new -- 1888
				end -- 1888
			end -- 1888
			if old ~= nil and new ~= nil then -- 1888
				if moveAsset(old, new) then -- 1889
					return { -- 1889
						success = true -- 1889
					} -- 1889
				end -- 1889
			end -- 1888
		end -- 1888
	end -- 1888
	return { -- 1887
		success = false -- 1887
	} -- 1887
end) -- 1887
local normalizeAssetPaths -- 1891
normalizeAssetPaths = function(paths) -- 1891
	if not (type(paths) == "table") then -- 1892
		return nil -- 1892
	end -- 1892
	local unique = { } -- 1893
	local candidates = { } -- 1894
	for _index_0 = 1, #paths do -- 1895
		local path = paths[_index_0] -- 1895
		if not (type(path) == "string") then -- 1896
			return nil -- 1896
		end -- 1896
		local relative = relativeToRoot(path, Content.writablePath) -- 1897
		if relative == nil or relative == "" or not Content:exist(path) then -- 1898
			return nil -- 1898
		end -- 1898
		if not unique[path] then -- 1899
			unique[path] = true -- 1900
			candidates[#candidates + 1] = path -- 1901
		end -- 1899
	end -- 1895
	table.sort(candidates, function(a, b) -- 1902
		return #a < #b -- 1902
	end) -- 1902
	local result = { } -- 1903
	for _index_0 = 1, #candidates do -- 1904
		local path = candidates[_index_0] -- 1904
		local contained = false -- 1905
		for _index_1 = 1, #result do -- 1906
			local parent = result[_index_1] -- 1906
			if relativeToRoot(path, parent) ~= nil then -- 1907
				contained = true -- 1908
				break -- 1909
			end -- 1907
		end -- 1906
		if not contained then -- 1910
			result[#result + 1] = path -- 1910
		end -- 1910
	end -- 1904
	return result -- 1911
end -- 1891
HttpServer:postSchedule("/assets/batch", function(req) -- 1913
	do -- 1914
		local _type_0 = type(req) -- 1914
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1914
		if _tab_0 then -- 1914
			local operation -- 1914
			do -- 1914
				local _obj_0 = req.body -- 1914
				local _type_1 = type(_obj_0) -- 1914
				if "table" == _type_1 or "userdata" == _type_1 then -- 1914
					operation = _obj_0.operation -- 1914
				end -- 1914
			end -- 1914
			local sources -- 1914
			do -- 1914
				local _obj_0 = req.body -- 1914
				local _type_1 = type(_obj_0) -- 1914
				if "table" == _type_1 or "userdata" == _type_1 then -- 1914
					sources = _obj_0.sources -- 1914
				end -- 1914
			end -- 1914
			if operation ~= nil and sources ~= nil then -- 1914
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1915
					return { -- 1915
						success = false, -- 1915
						message = "invalid operation" -- 1915
					} -- 1915
				end -- 1915
				sources = normalizeAssetPaths(sources) -- 1916
				if not (sources and #sources > 0) then -- 1917
					return { -- 1917
						success = false, -- 1917
						message = "invalid sources" -- 1917
					} -- 1917
				end -- 1917
				if operation == "delete" then -- 1918
					for _index_0 = 1, #sources do -- 1919
						local source = sources[_index_0] -- 1919
						if isIDEWebViewProfilePath(source, true) then -- 1920
							return { -- 1920
								success = false, -- 1920
								message = "Cannot delete the IDE WebView2 data directory" -- 1920
							} -- 1920
						end -- 1920
					end -- 1919
				end -- 1918
				local target = req.body.target -- 1921
				local destinations = { } -- 1922
				if operation ~= "delete" then -- 1923
					if not (type(target) == "string") then -- 1924
						return { -- 1924
							success = false, -- 1924
							message = "invalid target" -- 1924
						} -- 1924
					end -- 1924
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1925
					if targetRelative == nil then -- 1926
						return { -- 1926
							success = false, -- 1926
							message = "invalid target" -- 1926
						} -- 1926
					end -- 1926
					if not (Content:exist(target) and Content:isdir(target)) then -- 1927
						return { -- 1927
							success = false, -- 1927
							message = "invalid target" -- 1927
						} -- 1927
					end -- 1927
					for _index_0 = 1, #sources do -- 1928
						local source = sources[_index_0] -- 1928
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1929
							return { -- 1930
								success = false, -- 1930
								message = "target inside source" -- 1930
							} -- 1930
						end -- 1929
						local destination = Path(target, Path:getFilename(source)) -- 1931
						if Content:exist(destination) then -- 1932
							return { -- 1932
								success = false, -- 1932
								message = "target existed" -- 1932
							} -- 1932
						end -- 1932
						if destinations[destination] then -- 1933
							return { -- 1933
								success = false, -- 1933
								message = "duplicate target" -- 1933
							} -- 1933
						end -- 1933
						destinations[destination] = true -- 1934
					end -- 1928
				end -- 1923
				local changes = { } -- 1935
				local affectedSet = { } -- 1936
				local affectedDirectories = { } -- 1937
				local addAffected -- 1938
				addAffected = function(dir) -- 1938
					if affectedSet[dir] then -- 1939
						return -- 1939
					end -- 1939
					affectedSet[dir] = true -- 1940
					affectedDirectories[#affectedDirectories + 1] = dir -- 1941
				end -- 1938
				if operation ~= "delete" then -- 1942
					addAffected(target) -- 1942
				end -- 1942
				for _index_0 = 1, #sources do -- 1943
					local source = sources[_index_0] -- 1943
					addAffected(Path:getPath(source)) -- 1944
					if operation == "delete" then -- 1945
						if not deleteAsset(source) then -- 1946
							return { -- 1946
								success = false, -- 1946
								message = "delete failed", -- 1946
								changes = changes, -- 1946
								affectedDirectories = affectedDirectories -- 1946
							} -- 1946
						end -- 1946
						changes[#changes + 1] = { -- 1947
							old = source -- 1947
						} -- 1947
					else -- 1949
						local destination = Path(target, Path:getFilename(source)) -- 1949
						local ok -- 1950
						if operation == "copy" then -- 1950
							ok = Content:copyAsync(source, destination) -- 1951
						else -- 1953
							ok = moveAsset(source, destination) -- 1953
						end -- 1950
						if not ok then -- 1954
							return { -- 1954
								success = false, -- 1954
								message = operation .. " failed", -- 1954
								changes = changes, -- 1954
								affectedDirectories = affectedDirectories -- 1954
							} -- 1954
						end -- 1954
						changes[#changes + 1] = { -- 1955
							old = source, -- 1955
							new = destination -- 1955
						} -- 1955
					end -- 1945
				end -- 1943
				return { -- 1956
					success = true, -- 1956
					changes = changes, -- 1956
					affectedDirectories = affectedDirectories -- 1956
				} -- 1956
			end -- 1914
		end -- 1914
	end -- 1914
	return { -- 1913
		success = false, -- 1913
		message = "invalid request" -- 1913
	} -- 1913
end) -- 1913
local projectFallbackPaths -- 1958
projectFallbackPaths = function(projectRoot, projFile) -- 1958
	local paths, seen = { }, { } -- 1959
	local add -- 1960
	add = function(dir) -- 1960
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1961
			seen[dir] = true -- 1962
			paths[#paths + 1] = dir -- 1963
		end -- 1961
	end -- 1960
	local addRoot -- 1964
	addRoot = function(root) -- 1964
		local roots = GetProjectSearchPaths(root) -- 1965
		for index = #roots, 1, -1 do -- 1966
			add(roots[index]) -- 1967
		end -- 1966
	end -- 1964
	addRoot(projectRoot) -- 1968
	if projFile and projFile ~= "" then -- 1969
		local projDir = getProjectDirFromFile(projFile) -- 1970
		if projDir then -- 1970
			addRoot(projDir) -- 1971
		else -- 1973
			add(Path:getPath(projFile)) -- 1973
		end -- 1970
	end -- 1969
	return paths -- 1974
end -- 1958
local withProjectSearchPaths -- 1976
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1976
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1977
	if not (#fallbackPaths > 0) then -- 1978
		return fn() -- 1978
	end -- 1978
	local searchPaths = Content.searchPaths -- 1979
	for _index_0 = 1, #fallbackPaths do -- 1980
		local dir = fallbackPaths[_index_0] -- 1980
		Content:addSearchPath(dir) -- 1980
	end -- 1980
	local _ <close> = setmetatable({ }, { -- 1981
		__close = function() -- 1981
			Content.searchPaths = searchPaths -- 1981
		end -- 1981
	}) -- 1981
	return fn() -- 1982
end -- 1976
HttpServer:post("/exist", function(req) -- 1983
	do -- 1984
		local _type_0 = type(req) -- 1984
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1984
		if _tab_0 then -- 1984
			local file -- 1984
			do -- 1984
				local _obj_0 = req.body -- 1984
				local _type_1 = type(_obj_0) -- 1984
				if "table" == _type_1 or "userdata" == _type_1 then -- 1984
					file = _obj_0.file -- 1984
				end -- 1984
			end -- 1984
			if file ~= nil then -- 1984
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1985
					return { -- 1986
						success = Content:exist(file) -- 1986
					} -- 1986
				end) -- 1985
			end -- 1984
		end -- 1984
	end -- 1984
	return { -- 1983
		success = false -- 1983
	} -- 1983
end) -- 1983
HttpServer:postSchedule("/read", function(req) -- 1987
	do -- 1988
		local _type_0 = type(req) -- 1988
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1988
		if _tab_0 then -- 1988
			local path -- 1988
			do -- 1988
				local _obj_0 = req.body -- 1988
				local _type_1 = type(_obj_0) -- 1988
				if "table" == _type_1 or "userdata" == _type_1 then -- 1988
					path = _obj_0.path -- 1988
				end -- 1988
			end -- 1988
			if path ~= nil then -- 1988
				local readFile -- 1989
				readFile = function() -- 1989
					if Content:exist(path) and not Content:isdir(path) then -- 1990
						local content = Content:loadAsync(path) -- 1991
						if content then -- 1991
							return { -- 1992
								content = content, -- 1992
								success = true, -- 1992
								fullPath = Content:getFullPath(path) -- 1992
							} -- 1992
						end -- 1991
					end -- 1990
					return nil -- 1989
				end -- 1989
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 1993
				if result then -- 1993
					return result -- 1993
				end -- 1993
			end -- 1988
		end -- 1988
	end -- 1988
	return { -- 1987
		success = false -- 1987
	} -- 1987
end) -- 1987
local agentDocLanguage -- 1995
agentDocLanguage = function(language) -- 1995
	if language == "zh-Hans" then -- 1996
		return "zh" -- 1996
	else -- 1996
		return "en" -- 1996
	end -- 1996
end -- 1995
HttpServer:postSchedule("/doc/search", function(req) -- 1998
	local body = req.body or { } -- 1999
	local language = body.docLanguage -- 2000
	if not (("en" == language or "zh-Hans" == language)) then -- 2001
		return { -- 2001
			success = false, -- 2001
			message = "unsupported doc language" -- 2001
		} -- 2001
	end -- 2001
	local docType = body.docType -- 2002
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 2003
		return { -- 2003
			success = false, -- 2003
			message = "unsupported doc type" -- 2003
		} -- 2003
	end -- 2003
	local codeLanguage = body.programmingLanguage -- 2004
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2005
		return { -- 2005
			success = false, -- 2005
			message = "unsupported programming language" -- 2005
		} -- 2005
	end -- 2005
	if not body.pattern then -- 2006
		return { -- 2006
			success = false, -- 2006
			message = "missing pattern" -- 2006
		} -- 2006
	end -- 2006
	local result = nil -- 2007
	AgentTools.searchDoraDocHttp({ -- 2009
		pattern = body.pattern, -- 2009
		docLanguage = agentDocLanguage(language), -- 2010
		docType = docType, -- 2011
		programmingLanguage = codeLanguage, -- 2012
		limit = body.limit, -- 2013
		useRegex = body.useRegex, -- 2014
		caseSensitive = body.caseSensitive, -- 2015
		includeContent = body.includeContent, -- 2016
		contentWindow = body.contentWindow -- 2017
	}, function(res) -- 2018
		result = res -- 2019
	end) -- 2008
	wait(function() -- 2020
		return result ~= nil -- 2020
	end) -- 2020
	if result and result.success then -- 2021
		result.docLanguage = language -- 2022
	end -- 2021
	if result then -- 2023
		return result -- 2024
	else -- 2026
		return { -- 2026
			success = false, -- 2026
			message = "doc search failed" -- 2026
		} -- 2026
	end -- 2023
	return { -- 1998
		success = false, -- 1998
		message = "invalid call" -- 1998
	} -- 1998
end) -- 1998
HttpServer:postSchedule("/doc/read", function(req) -- 2028
	local body = req.body or { } -- 2029
	local language = body.docLanguage -- 2030
	if not (("en" == language or "zh-Hans" == language)) then -- 2031
		return { -- 2031
			success = false, -- 2031
			message = "unsupported doc language" -- 2031
		} -- 2031
	end -- 2031
	if not body.file then -- 2032
		return { -- 2032
			success = false, -- 2032
			message = "missing file" -- 2032
		} -- 2032
	end -- 2032
	local result = AgentTools.readDoraDoc({ -- 2034
		docLanguage = agentDocLanguage(language), -- 2034
		file = body.file, -- 2035
		startLine = body.startLine, -- 2036
		endLine = body.endLine -- 2037
	}) -- 2033
	if result and result.success then -- 2038
		result.docLanguage = language -- 2039
	end -- 2038
	return result -- 2040
end) -- 2028
local readSyncFile -- 2042
readSyncFile = function(req) -- 2042
	do -- 2043
		local _type_0 = type(req) -- 2043
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2043
		if _tab_0 then -- 2043
			local params = req.params -- 2043
			if params ~= nil then -- 2043
				local path = params.path -- 2044
				if not (type(path) == "string" and path ~= "") then -- 2045
					return { -- 2045
						success = false, -- 2045
						message = "invalid path" -- 2045
					} -- 2045
				end -- 2045
				local exts -- 2046
				if params.exts then -- 2046
					local _accum_0 = { } -- 2047
					local _len_0 = 1 -- 2047
					for ext in params.exts:gmatch("[^|]*") do -- 2047
						_accum_0[_len_0] = ext -- 2047
						_len_0 = _len_0 + 1 -- 2047
					end -- 2047
					exts = _accum_0 -- 2047
				else -- 2048
					exts = { -- 2048
						"" -- 2048
					} -- 2048
				end -- 2046
				local readFileAt -- 2049
				readFileAt = function(targetPath) -- 2049
					if Content:exist(targetPath) then -- 2050
						local content = Content:load(targetPath) -- 2051
						if content then -- 2051
							return { -- 2052
								content = content, -- 2052
								success = true, -- 2052
								fullPath = Content:getFullPath(targetPath) -- 2052
							} -- 2052
						end -- 2051
					end -- 2050
					return nil -- 2049
				end -- 2049
				local readFile -- 2053
				readFile = function(fallbackPaths) -- 2053
					for _index_0 = 1, #exts do -- 2054
						local ext = exts[_index_0] -- 2054
						local targetPath = path .. ext -- 2055
						if not Content:isAbsolutePath(targetPath) then -- 2056
							for _index_1 = 1, #fallbackPaths do -- 2057
								local fallback = fallbackPaths[_index_1] -- 2057
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2058
								if fallbackResult then -- 2058
									return fallbackResult -- 2059
								end -- 2058
							end -- 2057
						end -- 2056
						local fileResult = readFileAt(targetPath) -- 2060
						if fileResult then -- 2060
							return fileResult -- 2061
						end -- 2060
					end -- 2054
					return nil -- 2053
				end -- 2053
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2062
				if readResult then -- 2062
					return readResult -- 2063
				end -- 2062
			end -- 2043
		end -- 2043
	end -- 2043
	return { -- 2042
		success = false -- 2042
	} -- 2042
end -- 2042
HttpServer:get("/read-sync", readSyncFile) -- 2065
HttpServer:post("/read-sync", function(req) -- 2066
	return readSyncFile({ -- 2066
		params = req.body -- 2066
	}) -- 2066
end) -- 2066
local addGeneratedSourceHeader -- 2068
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2068
	if preserveTIC80 == nil then -- 2068
		preserveTIC80 = false -- 2068
	end -- 2068
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2069
	if preserveTIC80 then -- 2070
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2071
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2072
		end -- 2071
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2073
	end -- 2070
	return tostring(header) .. "\n" .. tostring(codes) -- 2074
end -- 2068
local compileFileAsync -- 2076
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2076
	if projectRoot == nil then -- 2076
		projectRoot = nil -- 2076
	end -- 2076
	local file = inputFile -- 2077
	local searchPath -- 2078
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2078
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2079
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2082
	elseif not Content:isAbsolutePath(inputFile) then -- 2083
		searchPath = "" -- 2084
	else -- 2085
		local dir = getProjectDirFromFile(inputFile) -- 2085
		if dir then -- 2085
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2086
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2090
		else -- 2092
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2092
			searchPath = "" -- 2095
		end -- 2085
	end -- 2078
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2096
	local yueext = yue.options.extension -- 2097
	local resultCodes = nil -- 2098
	local resultError = nil -- 2099
	do -- 2100
		local _exp_0 = Path:getExt(inputFile) -- 2100
		if yueext == _exp_0 then -- 2100
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2101
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2102
				if not codes then -- 2103
					resultError = err -- 2104
					return -- 2105
				end -- 2103
				local extraGlobal -- 2106
				if isTIC80 then -- 2106
					extraGlobal = tic80APIs -- 2106
				else -- 2106
					extraGlobal = nil -- 2106
				end -- 2106
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2107
				if not success then -- 2108
					local diagnostics -- 2109
					do -- 2109
						local _accum_0 = { } -- 2109
						local _len_0 = 1 -- 2109
						for _index_0 = 1, #message do -- 2109
							local _des_0 = message[_index_0] -- 2109
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2109
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2110
							_len_0 = _len_0 + 1 -- 2110
						end -- 2109
						diagnostics = _accum_0 -- 2109
					end -- 2109
					resultError = table.concat(diagnostics, "\n") -- 2111
					return -- 2112
				end -- 2108
				if codes == "" then -- 2113
					resultCodes = "" -- 2114
					return nil -- 2115
				end -- 2113
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2116
				return resultCodes -- 2117
			end, function(success) -- 2102
				if not success then -- 2118
					if resultCodes == nil then -- 2119
						resultCodes = false -- 2120
					elseif resultCodes ~= "" then -- 2121
						resultCodes = false -- 2122
						resultError = "failed to save " .. tostring(outputFile) -- 2123
					end -- 2119
				end -- 2118
			end) -- 2102
		elseif "tl" == _exp_0 then -- 2124
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2125
			if isTIC80 then -- 2126
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2127
			end -- 2126
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2128
			if codes then -- 2129
				if isTIC80 then -- 2130
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2131
				end -- 2130
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2132
				if not Content:saveAsync(outputFile, resultCodes) then -- 2133
					resultCodes = false -- 2134
					resultError = "failed to save " .. tostring(outputFile) -- 2135
				end -- 2133
			else -- 2137
				resultCodes = false -- 2137
				resultError = err -- 2138
			end -- 2129
		elseif "xml" == _exp_0 then -- 2139
			local codes, err = xml.tolua(sourceCodes) -- 2140
			if codes then -- 2141
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2142
				if not Content:saveAsync(outputFile, resultCodes) then -- 2143
					resultCodes = false -- 2144
					resultError = "failed to save " .. tostring(outputFile) -- 2145
				end -- 2143
			else -- 2147
				resultCodes = false -- 2147
				resultError = err -- 2148
			end -- 2141
		end -- 2100
	end -- 2100
	wait(function() -- 2149
		return resultCodes ~= nil -- 2149
	end) -- 2149
	if resultCodes then -- 2150
		return resultCodes -- 2151
	else -- 2153
		return nil, resultError -- 2153
	end -- 2150
	return nil -- 2076
end -- 2076
HttpServer:postSchedule("/write", function(req) -- 2155
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2156
	local buildSucceeded = false -- 2157
	local _ <close> = setmetatable({ }, { -- 2158
		__close = function() -- 2158
			return finishUpdate(buildSucceeded) -- 2158
		end -- 2158
	}) -- 2158
	do -- 2159
		local _type_0 = type(req) -- 2159
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2159
		if _tab_0 then -- 2159
			local path -- 2159
			do -- 2159
				local _obj_0 = req.body -- 2159
				local _type_1 = type(_obj_0) -- 2159
				if "table" == _type_1 or "userdata" == _type_1 then -- 2159
					path = _obj_0.path -- 2159
				end -- 2159
			end -- 2159
			local content -- 2159
			do -- 2159
				local _obj_0 = req.body -- 2159
				local _type_1 = type(_obj_0) -- 2159
				if "table" == _type_1 or "userdata" == _type_1 then -- 2159
					content = _obj_0.content -- 2159
				end -- 2159
			end -- 2159
			if path ~= nil and content ~= nil then -- 2159
				if Content:saveAsync(path, content) then -- 2160
					do -- 2161
						local _exp_0 = Path:getExt(path) -- 2161
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2161
							if '' == Path:getExt(Path:getName(path)) then -- 2162
								local resultCodes = compileFileAsync(path, content) -- 2163
								buildSucceeded = resultCodes ~= nil -- 2164
								return { -- 2165
									success = true, -- 2165
									resultCodes = resultCodes -- 2165
								} -- 2165
							end -- 2162
						end -- 2161
					end -- 2161
					buildSucceeded = true -- 2166
					return { -- 2167
						success = true -- 2167
					} -- 2167
				end -- 2160
			end -- 2159
		end -- 2159
	end -- 2159
	return { -- 2155
		success = false -- 2155
	} -- 2155
end) -- 2155
local getWaProjectDirFromFile = nil -- 2169
HttpServer:postSchedule("/build", function(req) -- 2171
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2172
	local buildSucceeded = false -- 2173
	local _ <close> = setmetatable({ }, { -- 2174
		__close = function() -- 2174
			return finishUpdate(buildSucceeded) -- 2174
		end -- 2174
	}) -- 2174
	do -- 2175
		local _type_0 = type(req) -- 2175
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2175
		if _tab_0 then -- 2175
			local path -- 2175
			do -- 2175
				local _obj_0 = req.body -- 2175
				local _type_1 = type(_obj_0) -- 2175
				if "table" == _type_1 or "userdata" == _type_1 then -- 2175
					path = _obj_0.path -- 2175
				end -- 2175
			end -- 2175
			if path ~= nil then -- 2175
				local projectRoot = req.body.projectRoot -- 2176
				if Content:isdir(path) then -- 2177
					local projDir = getWaProjectDirFromFile(path) -- 2178
					if projDir then -- 2178
						local message = Wasm:buildWaAsync(projDir) -- 2179
						if message == "" then -- 2180
							return { -- 2181
								success = true -- 2181
							} -- 2181
						else -- 2183
							return { -- 2183
								success = false, -- 2183
								message = message -- 2183
							} -- 2183
						end -- 2180
					end -- 2178
				end -- 2177
				local _exp_0 = Path:getExt(path) -- 2184
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2185
					local content = Content:loadAsync(path) -- 2186
					if content then -- 2186
						local result = godotCheckAsync(path, content, false) -- 2187
						buildSucceeded = result.success and not result.skipped -- 2188
						return { -- 2189
							success = buildSucceeded, -- 2189
							resultCodes = "", -- 2189
							info = result.info -- 2189
						} -- 2189
					end -- 2186
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2190
					if '' == Path:getExt(Path:getName(path)) then -- 2191
						local content = Content:loadAsync(path) -- 2192
						if content then -- 2192
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2193
							if resultCodes then -- 2194
								buildSucceeded = true -- 2195
								return { -- 2196
									success = true, -- 2196
									resultCodes = resultCodes -- 2196
								} -- 2196
							end -- 2194
							return { -- 2197
								success = false, -- 2197
								message = compileError or "Compilation failed" -- 2197
							} -- 2197
						end -- 2192
					end -- 2191
				elseif "wa" == _exp_0 then -- 2198
					local projDir = getWaProjectDirFromFile(path) -- 2199
					if projDir then -- 2199
						local message = Wasm:buildWaAsync(projDir) -- 2200
						if message == "" then -- 2201
							return { -- 2202
								success = true -- 2202
							} -- 2202
						else -- 2204
							return { -- 2204
								success = false, -- 2204
								message = message -- 2204
							} -- 2204
						end -- 2201
					else -- 2206
						return { -- 2206
							success = false, -- 2206
							message = 'Wa file needs a project' -- 2206
						} -- 2206
					end -- 2199
				end -- 2184
			end -- 2175
		end -- 2175
	end -- 2175
	return { -- 2171
		success = false -- 2171
	} -- 2171
end) -- 2171
local extentionLevels = { -- 2209
	vs = 2, -- 2209
	bl = 2, -- 2210
	ts = 1, -- 2211
	tsx = 1, -- 2212
	tl = 1, -- 2213
	yue = 1, -- 2214
	xml = 1, -- 2215
	lua = 0 -- 2216
} -- 2208
local visitAssets -- 2218
visitAssets = function(path, workspace, builtin, recursive) -- 2218
	if recursive == nil then -- 2218
		recursive = true -- 2218
	end -- 2218
	local children = nil -- 2219
	local dirs = Content:getDirs(path) -- 2220
	for _index_0 = 1, #dirs do -- 2221
		local dir = dirs[_index_0] -- 2221
		local dirPath = Path(path, dir) -- 2222
		if workspace then -- 2223
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2224
				goto _continue_0 -- 2225
			end -- 2224
			if isIDEWebViewProfilePath(dirPath) then -- 2226
				goto _continue_0 -- 2226
			end -- 2226
		elseif dir == ".git" or dir == ".godot" then -- 2227
			goto _continue_0 -- 2228
		end -- 2223
		if not children then -- 2229
			children = { } -- 2229
		end -- 2229
		if recursive then -- 2230
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2231
		else -- 2233
			children[#children + 1] = { -- 2234
				key = dirPath, -- 2234
				dir = true, -- 2235
				title = dir, -- 2236
				builtin = builtin, -- 2237
				isLeaf = false -- 2238
			} -- 2233
		end -- 2230
		::_continue_0:: -- 2222
	end -- 2221
	local files = Content:getFiles(path) -- 2240
	local names = { } -- 2241
	for _index_0 = 1, #files do -- 2242
		local file = files[_index_0] -- 2242
		if (".DS_Store" == file) then -- 2243
			goto _continue_1 -- 2244
		end -- 2243
		local ext = Path:getExt(file) -- 2245
		if not extentionLevels[ext] then -- 2246
			names[file] = "" -- 2247
			goto _continue_1 -- 2248
		end -- 2246
		local name = Path:getName(file) -- 2249
		ext = names[name] -- 2250
		if ext then -- 2250
			local lv1 -- 2251
			do -- 2251
				local _exp_0 = extentionLevels[ext] -- 2251
				if _exp_0 ~= nil then -- 2251
					lv1 = _exp_0 -- 2251
				else -- 2251
					lv1 = -1 -- 2251
				end -- 2251
			end -- 2251
			ext = Path:getExt(file) -- 2252
			local lv2 -- 2253
			do -- 2253
				local _exp_0 = extentionLevels[ext] -- 2253
				if _exp_0 ~= nil then -- 2253
					lv2 = _exp_0 -- 2253
				else -- 2253
					lv2 = -1 -- 2253
				end -- 2253
			end -- 2253
			if lv2 > lv1 then -- 2254
				names[name] = ext -- 2255
			elseif lv2 == lv1 then -- 2256
				names[name .. '.' .. ext] = "" -- 2257
			end -- 2254
		else -- 2259
			ext = Path:getExt(file) -- 2259
			if not extentionLevels[ext] then -- 2260
				names[file] = "" -- 2261
			else -- 2263
				names[name] = ext -- 2263
			end -- 2260
		end -- 2250
		::_continue_1:: -- 2243
	end -- 2242
	do -- 2264
		local _accum_0 = { } -- 2264
		local _len_0 = 1 -- 2264
		for name, ext in pairs(names) do -- 2264
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2264
			_len_0 = _len_0 + 1 -- 2264
		end -- 2264
		files = _accum_0 -- 2264
	end -- 2264
	for _index_0 = 1, #files do -- 2265
		local file = files[_index_0] -- 2265
		if not children then -- 2266
			children = { } -- 2266
		end -- 2266
		children[#children + 1] = { -- 2268
			key = Path(path, file), -- 2268
			dir = false, -- 2269
			title = file, -- 2270
			builtin = builtin -- 2271
		} -- 2267
	end -- 2265
	if children then -- 2273
		table.sort(children, function(a, b) -- 2274
			if a.dir == b.dir then -- 2275
				return a.title < b.title -- 2276
			else -- 2278
				return a.dir -- 2278
			end -- 2275
		end) -- 2274
	end -- 2273
	return { -- 2280
		key = path, -- 2280
		dir = true, -- 2281
		title = Path:getFilename(path), -- 2282
		builtin = builtin, -- 2283
		isLeaf = not children, -- 2284
		children = children -- 2285
	} -- 2279
end -- 2218
HttpServer:post("/assets/children", function(req) -- 2288
	do -- 2289
		local _type_0 = type(req) -- 2289
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2289
		if _tab_0 then -- 2289
			local path -- 2289
			do -- 2289
				local _obj_0 = req.body -- 2289
				local _type_1 = type(_obj_0) -- 2289
				if "table" == _type_1 or "userdata" == _type_1 then -- 2289
					path = _obj_0.path -- 2289
				end -- 2289
			end -- 2289
			if path ~= nil then -- 2289
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2290
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2291
					return { -- 2291
						success = false -- 2291
					} -- 2291
				end -- 2291
				if workspace and isIDEWebViewProfilePath(path) then -- 2292
					return { -- 2292
						success = false -- 2292
					} -- 2292
				end -- 2292
				local node = visitAssets(path, workspace, builtin, false) -- 2293
				return { -- 2294
					success = true, -- 2294
					children = node.children or { } -- 2294
				} -- 2294
			end -- 2289
		end -- 2289
	end -- 2289
	return { -- 2288
		success = false -- 2288
	} -- 2288
end) -- 2288
HttpServer:post("/assets/files", function(req) -- 2296
	do -- 2297
		local _type_0 = type(req) -- 2297
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2297
		if _tab_0 then -- 2297
			local path -- 2297
			do -- 2297
				local _obj_0 = req.body -- 2297
				local _type_1 = type(_obj_0) -- 2297
				if "table" == _type_1 or "userdata" == _type_1 then -- 2297
					path = _obj_0.path -- 2297
				end -- 2297
			end -- 2297
			if path ~= nil then -- 2297
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2298
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2299
				if not (workspace or builtin) then -- 2300
					return { -- 2300
						success = false -- 2300
					} -- 2300
				end -- 2300
				if not (Content:exist(path) and Content:isdir(path)) then -- 2301
					return { -- 2301
						success = false -- 2301
					} -- 2301
				end -- 2301
				if workspace and isIDEWebViewProfilePath(path) then -- 2302
					return { -- 2302
						success = false -- 2302
					} -- 2302
				end -- 2302
				local globs = { -- 2303
					"**", -- 2303
					"!**/.DS_Store", -- 2303
					"!**/.godot/**" -- 2303
				} -- 2303
				if workspace then -- 2304
					globs = { -- 2306
						"**", -- 2306
						"!**/.DS_Store", -- 2306
						"!**/.upload/**", -- 2307
						"!**/.download/**", -- 2307
						"!**/.www/**", -- 2308
						"!**/.build/**", -- 2308
						"!**/.git/**", -- 2309
						"!**/.cache/**", -- 2309
						"!**/.godot/**", -- 2310
						"!**/node_modules/**" -- 2311
					} -- 2305
				end -- 2304
				local files -- 2313
				do -- 2313
					local _accum_0 = { } -- 2313
					local _len_0 = 1 -- 2313
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2313
					for _index_0 = 1, #_list_0 do -- 2313
						local file = _list_0[_index_0] -- 2313
						local fullPath = Path(path, file) -- 2314
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2315
							goto _continue_0 -- 2315
						end -- 2315
						_accum_0[_len_0] = fullPath -- 2316
						_len_0 = _len_0 + 1 -- 2314
						::_continue_0:: -- 2314
					end -- 2313
					files = _accum_0 -- 2313
				end -- 2313
				return { -- 2317
					success = true, -- 2317
					files = files -- 2317
				} -- 2317
			end -- 2297
		end -- 2297
	end -- 2297
	return { -- 2296
		success = false -- 2296
	} -- 2296
end) -- 2296
local _anon_func_6 = function(builtinChildren, workspace, zh) -- 2361
	local _tab_0 = { -- 2361
		{ -- 2362
			key = Path(Content.assetPath), -- 2362
			dir = true, -- 2363
			builtin = true, -- 2364
			title = zh and "内置资源" or "Built-in", -- 2365
			children = builtinChildren -- 2366
		} -- 2361
	} -- 2368
	local _obj_0 = workspace.children or { } -- 2368
	local _idx_0 = #_tab_0 + 1 -- 2368
	for _index_0 = 1, #_obj_0 do -- 2368
		local _value_0 = _obj_0[_index_0] -- 2368
		_tab_0[_idx_0] = _value_0 -- 2368
		_idx_0 = _idx_0 + 1 -- 2368
	end -- 2368
	return _tab_0 -- 2361
end -- 2361
HttpServer:post("/assets", function(req) -- 2319
	local Entry = require("Script.Dev.Entry") -- 2320
	local engineDev = Entry.getEngineDev() -- 2321
	local workspace -- 2322
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2322
		workspace = { } -- 2323
	else -- 2325
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2325
	end -- 2322
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2326
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2327
	readme.title = zh and "说明文档" or "Readme" -- 2328
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2329
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2330
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2331
	tools.title = zh and "开发工具" or "Tools" -- 2332
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2333
	font.title = zh and "字体" or "Font" -- 2334
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2335
	lib.title = zh and "程序库" or "Lib" -- 2336
	if engineDev then -- 2337
		local _list_0 = lib.children -- 2338
		for _index_0 = 1, #_list_0 do -- 2338
			local child = _list_0[_index_0] -- 2338
			if not (child.title == "Dora") then -- 2339
				goto _continue_0 -- 2339
			end -- 2339
			local title = zh and "zh-Hans" or "en" -- 2340
			do -- 2341
				local _accum_0 = { } -- 2341
				local _len_0 = 1 -- 2341
				local _list_1 = child.children -- 2341
				for _index_1 = 1, #_list_1 do -- 2341
					local c = _list_1[_index_1] -- 2341
					if c.title ~= title then -- 2341
						_accum_0[_len_0] = c -- 2341
						_len_0 = _len_0 + 1 -- 2341
					end -- 2341
				end -- 2341
				child.children = _accum_0 -- 2341
			end -- 2341
			break -- 2342
			::_continue_0:: -- 2339
		end -- 2338
	else -- 2344
		local _accum_0 = { } -- 2344
		local _len_0 = 1 -- 2344
		local _list_0 = lib.children -- 2344
		for _index_0 = 1, #_list_0 do -- 2344
			local child = _list_0[_index_0] -- 2344
			if child.title ~= "Dora" then -- 2344
				_accum_0[_len_0] = child -- 2344
				_len_0 = _len_0 + 1 -- 2344
			end -- 2344
		end -- 2344
		lib.children = _accum_0 -- 2344
	end -- 2337
	local builtinChildren = { -- 2345
		readme, -- 2345
		apiDoc, -- 2345
		tools, -- 2345
		font, -- 2345
		lib -- 2345
	} -- 2345
	if engineDev then -- 2346
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2347
		do -- 2348
			local _obj_0 = dev.children -- 2348
			_obj_0[#_obj_0 + 1] = { -- 2349
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2349
				dir = false, -- 2350
				builtin = true, -- 2351
				title = "init.yue" -- 2352
			} -- 2348
		end -- 2348
		builtinChildren[#builtinChildren + 1] = dev -- 2354
	end -- 2346
	return { -- 2356
		key = Content.writablePath, -- 2356
		dir = true, -- 2357
		root = true, -- 2358
		title = "Assets", -- 2359
		children = _anon_func_6(builtinChildren, workspace, zh) -- 2360
	} -- 2355
end) -- 2319
HttpServer:post("/entry/list", function(req) -- 2372
	local Entry = require("Script.Dev.Entry") -- 2373
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2374
	res.success = true -- 2375
	return res -- 2376
end) -- 2372
HttpServer:post("/run/status", function() -- 2378
	local Entry = require("Script.Dev.Entry") -- 2379
	return Entry.getCurrentEntryStatus() -- 2380
end) -- 2378
HttpServer:postSchedule("/run", function(req) -- 2382
	do -- 2383
		local _type_0 = type(req) -- 2383
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2383
		if _tab_0 then -- 2383
			local file -- 2383
			do -- 2383
				local _obj_0 = req.body -- 2383
				local _type_1 = type(_obj_0) -- 2383
				if "table" == _type_1 or "userdata" == _type_1 then -- 2383
					file = _obj_0.file -- 2383
				end -- 2383
			end -- 2383
			if file ~= nil then -- 2383
				if not (type(file) == "string" and file ~= "") then -- 2384
					return { -- 2384
						success = false -- 2384
					} -- 2384
				end -- 2384
				if not Content:isAbsolutePath(file) then -- 2385
					local devFile = Path(Content.writablePath, file) -- 2386
					if Content:exist(devFile) then -- 2387
						file = devFile -- 2387
					end -- 2387
				end -- 2385
				local asProj = req.body.asProj -- 2388
				local isDir = Content:exist(file) and Content:isdir(file) -- 2389
				if isDir and asProj == false then -- 2390
					return { -- 2390
						success = false -- 2390
					} -- 2390
				end -- 2390
				local Entry = require("Script.Dev.Entry") -- 2391
				local workDir -- 2392
				if asProj or (isDir and asProj == nil) then -- 2393
					local projectRoot = req.body.projectRoot -- 2394
					if isDir then -- 2395
						workDir = file -- 2396
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2397
						workDir = projectRoot -- 2398
					else -- 2400
						workDir = getProjectDirFromFile(file) -- 2400
					end -- 2395
					if not (workDir and isProjectRootDir(workDir)) then -- 2401
						return { -- 2401
							success = false, -- 2401
							err = "Project has no Dora init entry." -- 2401
						} -- 2401
					end -- 2401
					Entry.allClear() -- 2402
					local target = Path(workDir, "init") -- 2403
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2404
					local success, err = Entry.enterEntryAsync({ -- 2405
						entryName = "Project", -- 2405
						fileName = target, -- 2405
						workDir = workDir, -- 2405
						projectRoot = workDir, -- 2405
						runKind = "project" -- 2405
					}) -- 2405
					if success and not err and req.body.waitForFrame == true then -- 2406
						local RunTransition = require("Script.Dev.RunTransition") -- 2407
						success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2408
					end -- 2406
					return { -- 2409
						success = success, -- 2409
						target = Path:getName(workDir), -- 2409
						err = err -- 2409
					} -- 2409
				else -- 2411
					workDir = getProjectDirFromFile(file) -- 2411
					if not workDir and Path:getExt(file) == "wasm" then -- 2412
						local parent = Path:getPath(file) -- 2413
						if Content:exist(Path(parent, "wa.mod")) then -- 2414
							workDir = parent -- 2415
						end -- 2414
					end -- 2412
				end -- 2393
				Entry.allClear() -- 2416
				file = Path:replaceExt(file, "") -- 2417
				local entry = { -- 2419
					entryName = Path:getName(file), -- 2419
					fileName = file, -- 2420
					runKind = "file" -- 2421
				} -- 2418
				if workDir then -- 2422
					entry.workDir = workDir -- 2423
					entry.projectRoot = workDir -- 2424
				end -- 2422
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2425
				local success, err = Entry.enterEntryAsync(entry) -- 2426
				if success and not err and req.body.waitForFrame == true then -- 2427
					local RunTransition = require("Script.Dev.RunTransition") -- 2428
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2429
				end -- 2427
				return { -- 2430
					success = success, -- 2430
					err = err -- 2430
				} -- 2430
			end -- 2383
		end -- 2383
	end -- 2383
	return { -- 2382
		success = false -- 2382
	} -- 2382
end) -- 2382
local _anon_func_7 = function(result) -- 2472
	if result.success then -- 2472
		return nil -- 2472
	else -- 2472
		return "PREVIEW_FAILED" -- 2472
	end -- 2472
end -- 2472
HttpServer:postSchedule("/agent/preview", function(req) -- 2432
	local releaseAgent = AgentHost.acquire() -- 2433
	local _ <close> = setmetatable({ }, { -- 2434
		__close = function() -- 2434
			return releaseAgent() -- 2434
		end -- 2434
	}) -- 2434
	do -- 2435
		local _type_0 = type(req) -- 2435
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2435
		if _tab_0 then -- 2435
			local projectRoot -- 2435
			do -- 2435
				local _obj_0 = req.body -- 2435
				local _type_1 = type(_obj_0) -- 2435
				if "table" == _type_1 or "userdata" == _type_1 then -- 2435
					projectRoot = _obj_0.projectRoot -- 2435
				end -- 2435
			end -- 2435
			if projectRoot ~= nil then -- 2435
				if not getProjectSourceRoot(projectRoot) then -- 2436
					return { -- 2436
						success = false, -- 2436
						code = "INVALID_PROJECT", -- 2436
						message = "projectRoot must be an existing absolute directory" -- 2436
					} -- 2436
				end -- 2436
				local entryFile = req.body.entry or "init.lua" -- 2437
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2438
					return { -- 2438
						success = false, -- 2438
						code = "INVALID_ENTRY", -- 2438
						message = "entry must be a non-empty project-relative path" -- 2438
					} -- 2438
				end -- 2438
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2439
					0.5 -- 2439
				} -- 2439
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2440
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2441
					return { -- 2441
						success = false, -- 2441
						code = "INVALID_QUEUE_TIMEOUT", -- 2441
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2441
					} -- 2441
				end -- 2441
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2442
				local AgentOperation = require("Agent.Tool.Operation") -- 2443
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2444
				local requestId = AgentOperation.createOperationId() -- 2445
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2446
				if not enqueued.success then -- 2447
					return { -- 2447
						success = false, -- 2447
						code = "ENTRY_QUEUE_REJECTED", -- 2447
						message = enqueued.message -- 2447
					} -- 2447
				end -- 2447
				local queuedAt = App.runningTime -- 2448
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2449
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2450
						local state = agentEntryRunQueue:get(requestId) -- 2451
						agentEntryRunQueue:cancel(requestId) -- 2452
						return { -- 2454
							success = false, -- 2454
							code = "ENTRY_QUEUE_TIMEOUT", -- 2455
							message = "timed out waiting for the Dora entry runtime", -- 2456
							requestId = requestId, -- 2457
							queuePosition = state.position -- 2458
						} -- 2453
					end -- 2450
					sleep() -- 2459
				end -- 2449
				local queueWaitSeconds = App.runningTime - queuedAt -- 2460
				local _ <close> = setmetatable({ }, { -- 2461
					__close = function() -- 2461
						return agentEntryRunQueue:release(requestId) -- 2461
					end -- 2461
				}) -- 2461
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2462
				local Entry = require("Script.Dev.Entry") -- 2463
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2465
					workDir = projectRoot, -- 2465
					operationId = requestId, -- 2466
					print = function() end -- 2467
				}, Entry) -- 2464
				local result = preview({ -- 2469
					entry = entryFile, -- 2469
					captureAtSeconds = captureAtSeconds -- 2469
				}) -- 2469
				return { -- 2471
					success = result.success, -- 2471
					code = _anon_func_7(result), -- 2472
					message = result.message, -- 2473
					requestId = requestId, -- 2474
					queueWaitSeconds = queueWaitSeconds, -- 2475
					interruptedUserRun = result.interruptedUserRun, -- 2476
					files = result.files, -- 2477
					frames = result.frames -- 2478
				} -- 2470
			end -- 2435
		end -- 2435
	end -- 2435
	return { -- 2432
		success = false, -- 2432
		message = "invalid call" -- 2432
	} -- 2432
end) -- 2432
HttpServer:postSchedule("/agent/command", function(req) -- 2480
	local releaseAgent = AgentHost.acquire() -- 2481
	local _ <close> = setmetatable({ }, { -- 2482
		__close = function() -- 2482
			return releaseAgent() -- 2482
		end -- 2482
	}) -- 2482
	do -- 2483
		local _type_0 = type(req) -- 2483
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2483
		if _tab_0 then -- 2483
			local body = req.body -- 2483
			if body ~= nil then -- 2483
				local projectRoot = body.projectRoot -- 2484
				if not getProjectSourceRoot(projectRoot) then -- 2485
					return { -- 2485
						success = false, -- 2485
						code = "INVALID_PROJECT", -- 2485
						message = "projectRoot must be an existing absolute directory" -- 2485
					} -- 2485
				end -- 2485
				local AgentValidation = require("Agent.Tool.Validation") -- 2486
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2487
				if not validated.success then -- 2488
					return { -- 2488
						success = false, -- 2488
						code = "INVALID_COMMAND", -- 2488
						message = validated.message -- 2488
					} -- 2488
				end -- 2488
				local input = validated.value -- 2489
				local AgentCommand = require("Agent.Tool.Command") -- 2490
				local result = nil -- 2491
				local failure = nil -- 2492
				local promise = AgentCommand.executeCommand({ -- 2494
					workDir = projectRoot, -- 2494
					mode = input.mode, -- 2495
					code = input.code, -- 2496
					command = input.command, -- 2497
					cwd = input.cwd, -- 2498
					timeoutSeconds = input.timeoutSeconds -- 2499
				}) -- 2493
				promise:addCallbacks((function(_, value) -- 2500
					result = value -- 2500
				end), (function(_, err) -- 2500
					failure = tostring(err) -- 2500
				end)) -- 2500
				wait(function() -- 2501
					return result ~= nil or failure ~= nil -- 2501
				end) -- 2501
				if failure then -- 2502
					return { -- 2502
						success = false, -- 2502
						code = "COMMAND_BRIDGE_FAILED", -- 2502
						message = failure -- 2502
					} -- 2502
				end -- 2502
				if not result.success then -- 2503
					result.code = "COMMAND_FAILED" -- 2504
				end -- 2503
				return result -- 2505
			end -- 2483
		end -- 2483
	end -- 2483
	return { -- 2480
		success = false, -- 2480
		code = "INVALID_COMMAND", -- 2480
		message = "invalid call" -- 2480
	} -- 2480
end) -- 2480
HttpServer:postSchedule("/stop", function() -- 2507
	local Entry = require("Script.Dev.Entry") -- 2508
	return { -- 2509
		success = Entry.stop() -- 2509
	} -- 2509
end) -- 2507
local minifyAsync -- 2511
minifyAsync = function(sourcePath, minifyPath) -- 2511
	if not Content:exist(sourcePath) then -- 2512
		return -- 2512
	end -- 2512
	local Entry = require("Script.Dev.Entry") -- 2513
	local errors = { } -- 2514
	local files = Entry.getAllFiles(sourcePath, { -- 2515
		"lua" -- 2515
	}, true) -- 2515
	do -- 2516
		local _accum_0 = { } -- 2516
		local _len_0 = 1 -- 2516
		for _index_0 = 1, #files do -- 2516
			local file = files[_index_0] -- 2516
			if file:sub(1, 1) ~= '.' then -- 2516
				_accum_0[_len_0] = file -- 2516
				_len_0 = _len_0 + 1 -- 2516
			end -- 2516
		end -- 2516
		files = _accum_0 -- 2516
	end -- 2516
	local paths -- 2517
	do -- 2517
		local _tbl_0 = { } -- 2517
		for _index_0 = 1, #files do -- 2517
			local file = files[_index_0] -- 2517
			_tbl_0[Path:getPath(file)] = true -- 2517
		end -- 2517
		paths = _tbl_0 -- 2517
	end -- 2517
	for path in pairs(paths) do -- 2518
		Content:mkdir(Path(minifyPath, path)) -- 2518
	end -- 2518
	local _ <close> = setmetatable({ }, { -- 2519
		__close = function() -- 2519
			package.loaded["luaminify.FormatMini"] = nil -- 2520
			package.loaded["luaminify.ParseLua"] = nil -- 2521
			package.loaded["luaminify.Scope"] = nil -- 2522
			package.loaded["luaminify.Util"] = nil -- 2523
		end -- 2519
	}) -- 2519
	local FormatMini -- 2524
	do -- 2524
		local _obj_0 = require("luaminify") -- 2524
		FormatMini = _obj_0.FormatMini -- 2524
	end -- 2524
	local fileCount = #files -- 2525
	local count = 0 -- 2526
	for _index_0 = 1, #files do -- 2527
		local file = files[_index_0] -- 2527
		thread(function() -- 2528
			local _ <close> = setmetatable({ }, { -- 2529
				__close = function() -- 2529
					count = count + 1 -- 2529
				end -- 2529
			}) -- 2529
			local input = Path(sourcePath, file) -- 2530
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2531
			if Content:exist(input) then -- 2532
				local sourceCodes = Content:loadAsync(input) -- 2533
				local res, err = FormatMini(sourceCodes) -- 2534
				if res then -- 2535
					Content:saveAsync(output, res) -- 2536
					return print("Minify " .. tostring(file)) -- 2537
				else -- 2539
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2539
				end -- 2535
			else -- 2541
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2541
			end -- 2532
		end) -- 2528
		sleep() -- 2542
	end -- 2527
	wait(function() -- 2543
		return count == fileCount -- 2543
	end) -- 2543
	if #errors > 0 then -- 2544
		print(table.concat(errors, '\n')) -- 2545
	end -- 2544
	print("Obfuscation done.") -- 2546
	return files -- 2547
end -- 2511
local zipping = false -- 2549
HttpServer:postSchedule("/zip", function(req) -- 2550
	do -- 2551
		local _type_0 = type(req) -- 2551
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2551
		if _tab_0 then -- 2551
			local path -- 2551
			do -- 2551
				local _obj_0 = req.body -- 2551
				local _type_1 = type(_obj_0) -- 2551
				if "table" == _type_1 or "userdata" == _type_1 then -- 2551
					path = _obj_0.path -- 2551
				end -- 2551
			end -- 2551
			local zipFile -- 2551
			do -- 2551
				local _obj_0 = req.body -- 2551
				local _type_1 = type(_obj_0) -- 2551
				if "table" == _type_1 or "userdata" == _type_1 then -- 2551
					zipFile = _obj_0.zipFile -- 2551
				end -- 2551
			end -- 2551
			local obfuscated -- 2551
			do -- 2551
				local _obj_0 = req.body -- 2551
				local _type_1 = type(_obj_0) -- 2551
				if "table" == _type_1 or "userdata" == _type_1 then -- 2551
					obfuscated = _obj_0.obfuscated -- 2551
				end -- 2551
			end -- 2551
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2551
				if zipping then -- 2552
					goto failed -- 2552
				end -- 2552
				zipping = true -- 2553
				local _ <close> = setmetatable({ }, { -- 2554
					__close = function() -- 2554
						zipping = false -- 2554
					end -- 2554
				}) -- 2554
				if not Content:exist(path) then -- 2555
					goto failed -- 2555
				end -- 2555
				Content:mkdir(Path:getPath(zipFile)) -- 2556
				if obfuscated then -- 2557
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2558
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2559
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2560
					Content:remove(scriptPath) -- 2561
					Content:remove(obfuscatedPath) -- 2562
					Content:remove(tempPath) -- 2563
					Content:mkdir(scriptPath) -- 2564
					Content:mkdir(obfuscatedPath) -- 2565
					Content:mkdir(tempPath) -- 2566
					if not Content:copyAsync(path, tempPath) then -- 2567
						goto failed -- 2567
					end -- 2567
					local Entry = require("Script.Dev.Entry") -- 2568
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2569
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2570
						"tl", -- 2570
						"yue", -- 2570
						"lua", -- 2570
						"ts", -- 2570
						"tsx", -- 2570
						"vs", -- 2570
						"bl", -- 2570
						"xml", -- 2570
						"wa", -- 2570
						"mod" -- 2570
					}, true) -- 2570
					for _index_0 = 1, #scriptFiles do -- 2571
						local file = scriptFiles[_index_0] -- 2571
						Content:remove(Path(tempPath, file)) -- 2572
					end -- 2571
					for _index_0 = 1, #luaFiles do -- 2573
						local file = luaFiles[_index_0] -- 2573
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2574
					end -- 2573
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2575
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2576
					end) then -- 2575
						goto failed -- 2575
					end -- 2575
					return { -- 2577
						success = true -- 2577
					} -- 2577
				else -- 2579
					return { -- 2579
						success = Content:zipAsync(path, zipFile, function(file) -- 2579
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2580
						end) -- 2579
					} -- 2579
				end -- 2557
			end -- 2551
		end -- 2551
	end -- 2551
	::failed:: -- 2581
	return { -- 2550
		success = false -- 2550
	} -- 2550
end) -- 2550
HttpServer:postSchedule("/unzip", function(req) -- 2583
	do -- 2584
		local _type_0 = type(req) -- 2584
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2584
		if _tab_0 then -- 2584
			local zipFile -- 2584
			do -- 2584
				local _obj_0 = req.body -- 2584
				local _type_1 = type(_obj_0) -- 2584
				if "table" == _type_1 or "userdata" == _type_1 then -- 2584
					zipFile = _obj_0.zipFile -- 2584
				end -- 2584
			end -- 2584
			local path -- 2584
			do -- 2584
				local _obj_0 = req.body -- 2584
				local _type_1 = type(_obj_0) -- 2584
				if "table" == _type_1 or "userdata" == _type_1 then -- 2584
					path = _obj_0.path -- 2584
				end -- 2584
			end -- 2584
			if zipFile ~= nil and path ~= nil then -- 2584
				return { -- 2585
					success = Content:unzipAsync(zipFile, path, function(file) -- 2585
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2586
					end) -- 2585
				} -- 2585
			end -- 2584
		end -- 2584
	end -- 2584
	return { -- 2583
		success = false -- 2583
	} -- 2583
end) -- 2583
HttpServer:post("/editing-info", function(req) -- 2588
	local Entry = require("Script.Dev.Entry") -- 2589
	local config = Entry.getConfig() -- 2590
	local _type_0 = type(req) -- 2591
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2591
	local _match_0 = false -- 2591
	if _tab_0 then -- 2591
		local editingInfo -- 2591
		do -- 2591
			local _obj_0 = req.body -- 2591
			local _type_1 = type(_obj_0) -- 2591
			if "table" == _type_1 or "userdata" == _type_1 then -- 2591
				editingInfo = _obj_0.editingInfo -- 2591
			end -- 2591
		end -- 2591
		if editingInfo ~= nil then -- 2591
			_match_0 = true -- 2591
			config.editingInfo = editingInfo -- 2592
			return { -- 2593
				success = true -- 2593
			} -- 2593
		end -- 2591
	end -- 2591
	if not _match_0 then -- 2591
		if not (config.editingInfo ~= nil) then -- 2595
			local folder -- 2596
			if App.locale:match('^zh') then -- 2596
				folder = 'zh-Hans' -- 2596
			else -- 2596
				folder = 'en' -- 2596
			end -- 2596
			config.editingInfo = json.encode({ -- 2598
				index = 0, -- 2598
				files = { -- 2600
					{ -- 2601
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2601
						title = "welcome.md" -- 2602
					} -- 2600
				} -- 2599
			}) -- 2597
		end -- 2595
		return { -- 2606
			success = true, -- 2606
			editingInfo = config.editingInfo -- 2606
		} -- 2606
	end -- 2591
end) -- 2588
HttpServer:post("/command", function(req) -- 2608
	do -- 2609
		local _type_0 = type(req) -- 2609
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2609
		if _tab_0 then -- 2609
			local code -- 2609
			do -- 2609
				local _obj_0 = req.body -- 2609
				local _type_1 = type(_obj_0) -- 2609
				if "table" == _type_1 or "userdata" == _type_1 then -- 2609
					code = _obj_0.code -- 2609
				end -- 2609
			end -- 2609
			local log -- 2609
			do -- 2609
				local _obj_0 = req.body -- 2609
				local _type_1 = type(_obj_0) -- 2609
				if "table" == _type_1 or "userdata" == _type_1 then -- 2609
					log = _obj_0.log -- 2609
				end -- 2609
			end -- 2609
			if code ~= nil and log ~= nil then -- 2609
				emit("AppCommand", code, log) -- 2610
				return { -- 2611
					success = true -- 2611
				} -- 2611
			end -- 2609
		end -- 2609
	end -- 2609
	return { -- 2608
		success = false -- 2608
	} -- 2608
end) -- 2608
HttpServer:post("/log/save", function() -- 2613
	local folder = ".download" -- 2614
	local fullLogFile = "dora_full_logs.txt" -- 2615
	local fullFolder = Path(Content.writablePath, folder) -- 2616
	Content:mkdir(fullFolder) -- 2617
	local logPath = Path(fullFolder, fullLogFile) -- 2618
	if App:saveLog(logPath) then -- 2619
		return { -- 2620
			success = true, -- 2620
			path = Path(folder, fullLogFile) -- 2620
		} -- 2620
	end -- 2619
	return { -- 2613
		success = false -- 2613
	} -- 2613
end) -- 2613
local tailLines -- 2622
tailLines = function(text, count) -- 2622
	local lines = { } -- 2623
	text = text:gsub("\r\n", "\n") -- 2624
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2625
		lines[#lines + 1] = line -- 2626
	end -- 2625
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2627
		table.remove(lines) -- 2628
	end -- 2627
	local start = math.max(1, #lines - count + 1) -- 2629
	local out = { } -- 2630
	for i = start, #lines do -- 2631
		out[#out + 1] = lines[i] -- 2632
	end -- 2631
	return table.concat(out, "\n") -- 2633
end -- 2622
HttpServer:post("/log", function(req) -- 2635
	local count = 100 -- 2636
	if req and req.body and req.body.count ~= nil then -- 2637
		count = req.body.count -- 2638
	end -- 2637
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2639
		return { -- 2640
			success = false, -- 2640
			message = "count must be a positive integer" -- 2640
		} -- 2640
	end -- 2639
	local folder = ".download" -- 2641
	local fullLogFile = "dora_full_logs.txt" -- 2642
	local fullFolder = Path(Content.writablePath, folder) -- 2643
	Content:mkdir(fullFolder) -- 2644
	local logPath = Path(fullFolder, fullLogFile) -- 2645
	if App:saveLog(logPath) then -- 2646
		local text = Content:load(logPath) -- 2647
		if text then -- 2648
			return { -- 2649
				success = true, -- 2649
				log = tailLines(text, count) -- 2649
			} -- 2649
		else -- 2651
			return { -- 2651
				success = false, -- 2651
				message = "failed to read log" -- 2651
			} -- 2651
		end -- 2648
	else -- 2653
		return { -- 2653
			success = false, -- 2653
			message = "failed to save log" -- 2653
		} -- 2653
	end -- 2646
	return { -- 2635
		success = false -- 2635
	} -- 2635
end) -- 2635
HttpServer:post("/yarn/check", function(req) -- 2655
	local yarncompile = require("yarncompile") -- 2656
	do -- 2657
		local _type_0 = type(req) -- 2657
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2657
		if _tab_0 then -- 2657
			local code -- 2657
			do -- 2657
				local _obj_0 = req.body -- 2657
				local _type_1 = type(_obj_0) -- 2657
				if "table" == _type_1 or "userdata" == _type_1 then -- 2657
					code = _obj_0.code -- 2657
				end -- 2657
			end -- 2657
			if code ~= nil then -- 2657
				local jsonObject = json.decode(code) -- 2658
				if jsonObject then -- 2658
					local errors = { } -- 2659
					local _list_0 = jsonObject.nodes -- 2660
					for _index_0 = 1, #_list_0 do -- 2660
						local node = _list_0[_index_0] -- 2660
						local title, body = node.title, node.body -- 2661
						local luaCode, err = yarncompile(body) -- 2662
						if not luaCode then -- 2662
							errors[#errors + 1] = title .. ":" .. err -- 2663
						end -- 2662
					end -- 2660
					return { -- 2664
						success = true, -- 2664
						syntaxError = table.concat(errors, "\n\n") -- 2664
					} -- 2664
				end -- 2658
			end -- 2657
		end -- 2657
	end -- 2657
	return { -- 2655
		success = false -- 2655
	} -- 2655
end) -- 2655
HttpServer:post("/yarn/check-file", function(req) -- 2666
	local yarncompile = require("yarncompile") -- 2667
	do -- 2668
		local _type_0 = type(req) -- 2668
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2668
		if _tab_0 then -- 2668
			local code -- 2668
			do -- 2668
				local _obj_0 = req.body -- 2668
				local _type_1 = type(_obj_0) -- 2668
				if "table" == _type_1 or "userdata" == _type_1 then -- 2668
					code = _obj_0.code -- 2668
				end -- 2668
			end -- 2668
			if code ~= nil then -- 2668
				local res, _, err = yarncompile(code, true) -- 2669
				if not res then -- 2669
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2670
					return { -- 2671
						success = false, -- 2671
						message = message, -- 2671
						line = line, -- 2671
						column = column, -- 2671
						node = node -- 2671
					} -- 2671
				end -- 2669
			end -- 2668
		end -- 2668
	end -- 2668
	return { -- 2666
		success = true -- 2666
	} -- 2666
end) -- 2666
getWaProjectDirFromFile = function(file) -- 2673
	local current -- 2674
	if Content:isdir(file) then -- 2674
		current = file -- 2674
	else -- 2674
		current = Path:getPath(file) -- 2674
	end -- 2674
	if current == "" then -- 2675
		return nil -- 2675
	end -- 2675
	repeat -- 2676
		local modPath = Path(current, "wa.mod") -- 2677
		if Content:exist(modPath) then -- 2678
			return current, modPath -- 2679
		end -- 2678
		local parent = Path:getPath(current) -- 2680
		if parent == "" or parent == current then -- 2681
			break -- 2681
		end -- 2681
		current = parent -- 2682
	until false -- 2676
	return nil -- 2684
end -- 2673
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2686
	do -- 2687
		local _type_0 = type(req) -- 2687
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2687
		if _tab_0 then -- 2687
			local path -- 2687
			do -- 2687
				local _obj_0 = req.body -- 2687
				local _type_1 = type(_obj_0) -- 2687
				if "table" == _type_1 or "userdata" == _type_1 then -- 2687
					path = _obj_0.path -- 2687
				end -- 2687
			end -- 2687
			if path ~= nil then -- 2687
				local projDir = getWaProjectDirFromFile(path) -- 2688
				if projDir then -- 2688
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2689
					if not Content:exist(sourceDoraPath) then -- 2690
						return { -- 2691
							success = false, -- 2691
							message = "missing dora template" -- 2691
						} -- 2691
					end -- 2690
					local targetVendorPath = Path(projDir, "vendor") -- 2692
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2693
					if not Content:exist(targetVendorPath) then -- 2694
						if not Content:mkdir(targetVendorPath) then -- 2695
							return { -- 2696
								success = false, -- 2696
								message = "failed to create vendor folder" -- 2696
							} -- 2696
						end -- 2695
					elseif not Content:isdir(targetVendorPath) then -- 2697
						return { -- 2698
							success = false, -- 2698
							message = "vendor path is not a folder" -- 2698
						} -- 2698
					end -- 2694
					if Content:exist(targetDoraPath) then -- 2699
						if not Content:remove(targetDoraPath) then -- 2700
							return { -- 2701
								success = false, -- 2701
								message = "failed to remove old dora" -- 2701
							} -- 2701
						end -- 2700
					end -- 2699
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2702
						return { -- 2703
							success = false, -- 2703
							message = "failed to copy dora" -- 2703
						} -- 2703
					end -- 2702
					return { -- 2704
						success = true -- 2704
					} -- 2704
				else -- 2706
					return { -- 2706
						success = false, -- 2706
						message = 'Wa file needs a project' -- 2706
					} -- 2706
				end -- 2688
			end -- 2687
		end -- 2687
	end -- 2687
	return { -- 2686
		success = false, -- 2686
		message = "invalid call" -- 2686
	} -- 2686
end) -- 2686
HttpServer:postSchedule("/wa/build", function(req) -- 2708
	do -- 2709
		local _type_0 = type(req) -- 2709
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2709
		if _tab_0 then -- 2709
			local path -- 2709
			do -- 2709
				local _obj_0 = req.body -- 2709
				local _type_1 = type(_obj_0) -- 2709
				if "table" == _type_1 or "userdata" == _type_1 then -- 2709
					path = _obj_0.path -- 2709
				end -- 2709
			end -- 2709
			if path ~= nil then -- 2709
				local projDir = getWaProjectDirFromFile(path) -- 2710
				if projDir then -- 2710
					local message = Wasm:buildWaAsync(projDir) -- 2711
					if message == "" then -- 2712
						return { -- 2713
							success = true -- 2713
						} -- 2713
					else -- 2715
						return { -- 2715
							success = false, -- 2715
							message = message -- 2715
						} -- 2715
					end -- 2712
				else -- 2717
					return { -- 2717
						success = false, -- 2717
						message = 'Wa file needs a project' -- 2717
					} -- 2717
				end -- 2710
			end -- 2709
		end -- 2709
	end -- 2709
	return { -- 2718
		success = false, -- 2718
		message = 'failed to build' -- 2718
	} -- 2718
end) -- 2708
HttpServer:postSchedule("/wa/format", function(req) -- 2720
	do -- 2721
		local _type_0 = type(req) -- 2721
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2721
		if _tab_0 then -- 2721
			local file -- 2721
			do -- 2721
				local _obj_0 = req.body -- 2721
				local _type_1 = type(_obj_0) -- 2721
				if "table" == _type_1 or "userdata" == _type_1 then -- 2721
					file = _obj_0.file -- 2721
				end -- 2721
			end -- 2721
			if file ~= nil then -- 2721
				local code = Wasm:formatWaAsync(file) -- 2722
				if code == "" then -- 2723
					return { -- 2724
						success = false -- 2724
					} -- 2724
				else -- 2726
					return { -- 2726
						success = true, -- 2726
						code = code -- 2726
					} -- 2726
				end -- 2723
			end -- 2721
		end -- 2721
	end -- 2721
	return { -- 2727
		success = false -- 2727
	} -- 2727
end) -- 2720
HttpServer:postSchedule("/wa/create", function(req) -- 2729
	do -- 2730
		local _type_0 = type(req) -- 2730
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2730
		if _tab_0 then -- 2730
			local path -- 2730
			do -- 2730
				local _obj_0 = req.body -- 2730
				local _type_1 = type(_obj_0) -- 2730
				if "table" == _type_1 or "userdata" == _type_1 then -- 2730
					path = _obj_0.path -- 2730
				end -- 2730
			end -- 2730
			if path ~= nil then -- 2730
				if not Content:exist(Path:getPath(path)) then -- 2731
					return { -- 2732
						success = false, -- 2732
						message = "target path not existed" -- 2732
					} -- 2732
				end -- 2731
				if Content:exist(path) then -- 2733
					return { -- 2734
						success = false, -- 2734
						message = "target project folder existed" -- 2734
					} -- 2734
				end -- 2733
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2735
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2736
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2737
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2738
					return { -- 2741
						success = false, -- 2741
						message = "missing template project" -- 2741
					} -- 2741
				end -- 2738
				if not Content:mkdir(path) then -- 2742
					return { -- 2743
						success = false, -- 2743
						message = "failed to create project folder" -- 2743
					} -- 2743
				end -- 2742
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2744
					Content:remove(path) -- 2745
					return { -- 2746
						success = false, -- 2746
						message = "failed to copy template" -- 2746
					} -- 2746
				end -- 2744
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2747
					Content:remove(path) -- 2748
					return { -- 2749
						success = false, -- 2749
						message = "failed to copy template" -- 2749
					} -- 2749
				end -- 2747
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2750
					Content:remove(path) -- 2751
					return { -- 2752
						success = false, -- 2752
						message = "failed to copy template" -- 2752
					} -- 2752
				end -- 2750
				return { -- 2753
					success = true -- 2753
				} -- 2753
			end -- 2730
		end -- 2730
	end -- 2730
	return { -- 2729
		success = false, -- 2729
		message = "invalid call" -- 2729
	} -- 2729
end) -- 2729
local tsSnapshotGlobs = { -- 2756
	"**/*.ts", -- 2756
	"**/*.tsx", -- 2757
	"**/*.lua", -- 2758
	"!**/.*/**", -- 2759
	"!**/node_modules/**", -- 2760
	"!**/CMakeFiles/**" -- 2761
} -- 2755
local luaRuntimeModules -- 2763
do -- 2763
	local modules = { } -- 2764
	for name in pairs(_compilerRuntimeModules or { }) do -- 2765
		modules[#modules + 1] = name -- 2766
	end -- 2765
	local _list_0 = (_loveCompilerModules and _loveCompilerModules() or { }) -- 2767
	for _index_0 = 1, #_list_0 do -- 2767
		local name = _list_0[_index_0] -- 2767
		modules[#modules + 1] = name -- 2768
	end -- 2767
	table.sort(modules) -- 2769
	luaRuntimeModules = modules -- 2770
end -- 2763
HttpServer:post("/ts/runtime-modules", function() -- 2772
	return { -- 2772
		success = true, -- 2772
		luaRuntimeModules = luaRuntimeModules, -- 2772
		assetPath = Content.assetPath -- 2772
	} -- 2772
end) -- 2772
local compilerDeclarationRoot -- 2774
compilerDeclarationRoot = function() -- 2774
	local locale -- 2775
	if App.locale:match('^zh') then -- 2775
		locale = 'zh-Hans' -- 2775
	else -- 2775
		locale = 'en' -- 2775
	end -- 2775
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2776
end -- 2774
local compilerDefaultLib -- 2778
compilerDefaultLib = function() -- 2778
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2778
end -- 2778
local _anon_func_8 = function(file) -- 2815
	local _val_0 = Path:getExt(file) -- 2815
	return "ts" == _val_0 or "tsx" == _val_0 -- 2815
end -- 2815
local collectTSVirtualFiles -- 2780
collectTSVirtualFiles = function(sourceRoot) -- 2780
	local files = { } -- 2781
	local seen = { } -- 2782
	local loaded = { } -- 2783
	local sliceStarted = App.runningTime -- 2786
	local addFile -- 2787
	addFile = function(file, moduleName, virtualFile) -- 2787
		if moduleName == nil then -- 2787
			moduleName = nil -- 2787
		end -- 2787
		if virtualFile == nil then -- 2787
			virtualFile = nil -- 2787
		end -- 2787
		local targetFile = virtualFile or file -- 2788
		do -- 2789
			local entry = seen[targetFile] -- 2789
			if entry then -- 2789
				if moduleName and moduleName ~= "" then -- 2790
					entry.moduleName = moduleName -- 2790
				end -- 2790
				return -- 2791
			end -- 2789
		end -- 2789
		if App.runningTime - sliceStarted >= 0.004 then -- 2792
			sleep() -- 2793
			sliceStarted = App.runningTime -- 2794
		end -- 2792
		if loaded[file] == nil then -- 2795
			loaded[file] = Content:load(file) or false -- 2796
		end -- 2795
		local content = loaded[file] -- 2797
		if content then -- 2797
			local entry = { -- 2798
				file = targetFile, -- 2798
				content = content -- 2798
			} -- 2798
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2799
				entry.sourcePath = file -- 2799
			end -- 2799
			if moduleName and moduleName ~= "" then -- 2800
				entry.moduleName = moduleName -- 2800
			end -- 2800
			seen[targetFile] = entry -- 2801
			files[#files + 1] = entry -- 2802
		end -- 2797
	end -- 2787
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2803
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2804
		local builtinPrefix -- 2806
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2806
			builtinPrefix = "Script/" -- 2807
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2808
			builtinPrefix = "" -- 2809
		else -- 2811
			builtinPrefix = nil -- 2811
		end -- 2806
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2812
		for _index_0 = 1, #_list_0 do -- 2812
			local subFile = _list_0[_index_0] -- 2812
			local file = Path(sourceRoot, subFile) -- 2813
			local moduleName = nil -- 2814
			if builtinPrefix and _anon_func_8(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2815
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2816
				if relative then -- 2816
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2817
				end -- 2816
			end -- 2815
			addFile(file, moduleName) -- 2818
		end -- 2812
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2819
		if Content:isdir(libraryRoot) then -- 2820
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2821
			for _index_0 = 1, #_list_1 do -- 2821
				local subFile = _list_1[_index_0] -- 2821
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2822
			end -- 2821
		end -- 2820
	end -- 2803
	local _list_0 = { -- 2823
		"Dev", -- 2823
		"Tools" -- 2823
	} -- 2823
	for _index_0 = 1, #_list_0 do -- 2823
		local namespace = _list_0[_index_0] -- 2823
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2824
		if Content:isdir(builtinRoot) then -- 2825
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2826
			for _index_1 = 1, #_list_1 do -- 2826
				local subFile = _list_1[_index_1] -- 2826
				local file = Path(builtinRoot, subFile) -- 2827
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2828
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2829
			end -- 2826
		end -- 2825
	end -- 2823
	local declarationRoot = compilerDeclarationRoot() -- 2830
	local _list_1 = Content:getFiles(declarationRoot) -- 2831
	for _index_0 = 1, #_list_1 do -- 2831
		local file = _list_1[_index_0] -- 2831
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2832
			local fullPath = Path(declarationRoot, file) -- 2833
			local moduleName = Path:getName(Path:getName(file)) -- 2834
			addFile(fullPath, moduleName) -- 2835
		end -- 2832
	end -- 2831
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2836
	local lualibBundleTarget -- 2837
	if sourceRoot then -- 2837
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2837
	else -- 2837
		lualibBundleTarget = "lualib_bundle.lua" -- 2837
	end -- 2837
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2838
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2839
	local _list_2 = Content:getFiles(lualibRoot) -- 2840
	for _index_0 = 1, #_list_2 do -- 2840
		local file = _list_2[_index_0] -- 2840
		if Path:getExt(file) == "lua" then -- 2841
			local virtualFile -- 2842
			if sourceRoot then -- 2842
				virtualFile = Path(sourceRoot, "lualib", file) -- 2842
			else -- 2842
				virtualFile = Path("lualib", file) -- 2842
			end -- 2842
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2843
		end -- 2841
	end -- 2840
	return files -- 2844
end -- 2780
local supportsCompilerWebView -- 2846
supportsCompilerWebView = function() -- 2846
	local _val_0 = App.platform -- 2846
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2846
end -- 2846
local projectCompilerScriptRoot -- 2847
projectCompilerScriptRoot = function(sourceRoot) -- 2847
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2848
		return nil -- 2848
	end -- 2848
	return GetProjectScriptRoot(sourceRoot) -- 2849
end -- 2847
local _anon_func_9 = function(file) -- 2853
	local _val_0 = Path:getExt(file) -- 2853
	return "ts" == _val_0 or "tsx" == _val_0 -- 2853
end -- 2853
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2851
	do -- 2852
		local _type_0 = type(req) -- 2852
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2852
		if _tab_0 then -- 2852
			local file -- 2852
			do -- 2852
				local _obj_0 = req.body -- 2852
				local _type_1 = type(_obj_0) -- 2852
				if "table" == _type_1 or "userdata" == _type_1 then -- 2852
					file = _obj_0.file -- 2852
				end -- 2852
			end -- 2852
			if file ~= nil then -- 2852
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_9(file)) then -- 2853
					return invalidArguments -- 2853
				end -- 2853
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2854
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2855
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2856
					return invalidArguments -- 2856
				end -- 2856
				return { -- 2858
					success = true, -- 2858
					projectRoot = snapshotRoot, -- 2859
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2860
					files = collectTSVirtualFiles(snapshotRoot), -- 2861
					luaRuntimeModules = luaRuntimeModules, -- 2862
					assetPath = Content.assetPath, -- 2863
					defaultLibFileName = compilerDefaultLib() -- 2864
				} -- 2857
			end -- 2852
		end -- 2852
	end -- 2852
	return invalidArguments -- 2851
end) -- 2851
local webIDECompilerReady = false -- 2866
local webIDEConnectionGeneration = 0 -- 2867
local tsProbeId = 0 -- 2868
local probeWebIDECompiler -- 2870
probeWebIDECompiler = function(isCancelled) -- 2870
	if HttpServer.wsConnectionCount == 0 then -- 2871
		return false -- 2871
	end -- 2871
	tsProbeId = tsProbeId + 1 -- 2872
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2873
	local generation = webIDEConnectionGeneration -- 2874
	local done, ready = false, false -- 2875
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2876
	local listener = Node() -- 2877
	listener:gslot("AppWS", function(event) -- 2878
		if event.type == "Receive" then -- 2879
			local res = json.decode(event.msg) -- 2880
			if res then -- 2880
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2881
					responses = responses + 1 -- 2882
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2883
					done = ready or responses >= expectedResponses -- 2884
				end -- 2881
			end -- 2880
		end -- 2879
	end) -- 2878
	emit("AppWS", "Send", json.encode({ -- 2885
		name = "TranspileTSProbe", -- 2885
		id = requestId -- 2885
	})) -- 2885
	local deadline = App.runningTime + 5 -- 2886
	wait(function() -- 2887
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2887
	end) -- 2887
	listener:removeFromParent() -- 2888
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2889
	if generation == webIDEConnectionGeneration then -- 2890
		webIDECompilerReady = ready -- 2890
	end -- 2890
	return ready -- 2891
end -- 2870
local compilerConnectionListener = Node() -- 2893
compilerConnectionListener:addTo(Director.systemUI) -- 2895
local _anon_func_10 = function(event) -- 2897
	local _val_0 = event.type -- 2897
	return "Open" == _val_0 or "Close" == _val_0 -- 2897
end -- 2897
compilerConnectionListener:gslot("AppWS", function(event) -- 2896
	if _anon_func_10(event) then -- 2897
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2898
		webIDECompilerReady = false -- 2899
		if HttpServer.wsConnectionCount > 0 then -- 2900
			return thread(function() -- 2901
				return probeWebIDECompiler() -- 2901
			end) -- 2901
		end -- 2900
	end -- 2897
end) -- 2896
local _anon_func_11 = function(res) -- 2969
	if res.success then -- 2969
		return "tool" -- 2969
	else -- 2969
		return res.failureKind -- 2969
	end -- 2969
end -- 2969
local transpileTSFileWithWebIDE -- 2903
do -- 2903
	local tsBuildRequestId = 0 -- 2904
	local webIDECompilerJobs = { } -- 2905
	local snapshotIds = setmetatable({ }, { -- 2906
		__mode = "k" -- 2906
	}) -- 2906
	local previousSnapshot = nil -- 2907
	local packFiles -- 2908
	packFiles = function(files, base) -- 2908
		local contents, contentIds, entries = { }, { }, { } -- 2909
		for _index_0 = 1, #files do -- 2910
			local entry = files[_index_0] -- 2910
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2911
			if base and base[file] == content then -- 2912
				entries[#entries + 1] = { -- 2913
					file = file, -- 2913
					moduleName = moduleName, -- 2913
					sourcePath = sourcePath, -- 2913
					unchanged = true -- 2913
				} -- 2913
				goto _continue_0 -- 2914
			end -- 2912
			local index = contentIds[content] -- 2915
			if not index then -- 2916
				index = #contents + 1 -- 2917
				contents[index] = content -- 2918
				contentIds[content] = index -- 2919
			end -- 2916
			entries[#entries + 1] = { -- 2920
				file = file, -- 2920
				moduleName = moduleName, -- 2920
				sourcePath = sourcePath, -- 2920
				index = index -- 2920
			} -- 2920
			::_continue_0:: -- 2911
		end -- 2910
		return { -- 2921
			contents = contents, -- 2921
			entries = entries -- 2921
		} -- 2921
	end -- 2908
	HttpServer:post("/ts/compiler-job", function(req) -- 2923
		do -- 2924
			local _type_0 = type(req) -- 2924
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2924
			if _tab_0 then -- 2924
				local id -- 2924
				do -- 2924
					local _obj_0 = req.body -- 2924
					local _type_1 = type(_obj_0) -- 2924
					if "table" == _type_1 or "userdata" == _type_1 then -- 2924
						id = _obj_0.id -- 2924
					end -- 2924
				end -- 2924
				if id ~= nil then -- 2924
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2925
					if job then -- 2925
						if not (req.body.packed == true) then -- 2926
							return job -- 2926
						end -- 2926
						local response = { } -- 2927
						for key, value in pairs(job) do -- 2928
							if not (key == "files") then -- 2929
								response[key] = value -- 2929
							end -- 2929
						end -- 2928
						local base = nil -- 2930
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2931
							base = previousSnapshot -- 2932
						end -- 2931
						response.packedFiles = packFiles(job.files, base and base.files) -- 2933
						response.packedFiles.baseId = base and base.id -- 2934
						local byPath = { } -- 2935
						local _list_0 = job.files -- 2936
						for _index_0 = 1, #_list_0 do -- 2936
							local entry = _list_0[_index_0] -- 2936
							byPath[entry.file] = entry.content -- 2937
						end -- 2936
						previousSnapshot = { -- 2938
							id = snapshotIds[job.files], -- 2938
							root = job.projectRoot, -- 2938
							files = byPath -- 2938
						} -- 2938
						return response -- 2939
					end -- 2925
				end -- 2924
			end -- 2924
		end -- 2924
		return { -- 2923
			success = false, -- 2923
			message = "TypeScript compiler job expired" -- 2923
		} -- 2923
	end) -- 2923
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2940
		if not probeWebIDECompiler(isCancelled) then -- 2941
			if isCancelled and isCancelled() then -- 2942
				return { -- 2943
					success = false, -- 2943
					file = file, -- 2943
					message = "build canceled", -- 2943
					interrupted = true -- 2943
				} -- 2943
			end -- 2942
			return { -- 2944
				success = false, -- 2944
				file = file, -- 2944
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2944
				failureKind = "tool" -- 2944
			} -- 2944
		end -- 2941
		tsBuildRequestId = tsBuildRequestId + 1 -- 2945
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2946
		snapshotIds[files] = snapshotIds[files] or requestId -- 2947
		local done = false -- 2948
		local result = nil -- 2949
		local phase = "receiving the source snapshot" -- 2950
		local deadline = App.runningTime + 90 -- 2951
		webIDECompilerJobs[requestId] = { -- 2952
			success = true, -- 2952
			file = file, -- 2952
			content = content, -- 2952
			projectRoot = sourceRoot, -- 2952
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2952
			files = files, -- 2952
			luaRuntimeModules = luaRuntimeModules, -- 2952
			assetPath = Content.assetPath, -- 2952
			defaultLibFileName = compilerDefaultLib() -- 2952
		} -- 2952
		local _ <close> = setmetatable({ }, { -- 2953
			__close = function() -- 2953
				webIDECompilerJobs[requestId] = nil -- 2953
			end -- 2953
		}) -- 2953
		local listener = Node() -- 2954
		listener:gslot("AppWS", function(event) -- 2955
			if event.type == "Receive" then -- 2956
				local res = json.decode(event.msg) -- 2957
				if res then -- 2957
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2958
						phase = "compiling TypeScript" -- 2959
						deadline = App.runningTime + 30 -- 2960
					end -- 2958
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 2961
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2962
							local luaFile = Path:replaceExt(file, "lua") -- 2963
							if Content:save(luaFile, res.luaCode) then -- 2964
								result = { -- 2965
									success = true, -- 2965
									file = file -- 2965
								} -- 2965
							else -- 2967
								result = { -- 2967
									success = false, -- 2967
									file = file, -- 2967
									message = "failed to save " .. tostring(luaFile) -- 2967
								} -- 2967
							end -- 2964
						else -- 2969
							result = { -- 2969
								success = false, -- 2969
								file = file, -- 2969
								message = res.message or "Compiler returned no Lua output", -- 2969
								failureKind = _anon_func_11(res) -- 2969
							} -- 2969
						end -- 2962
						done = true -- 2970
					end -- 2961
				end -- 2957
			end -- 2956
		end) -- 2955
		emit("AppWS", "Send", json.encode({ -- 2971
			name = "TranspileTS", -- 2971
			id = requestId, -- 2971
			snapshotViaHttp = true, -- 2971
			snapshotId = snapshotIds[files], -- 2971
			file = file -- 2971
		})) -- 2971
		wait(function() -- 2972
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2972
		end) -- 2972
		listener:removeFromParent() -- 2973
		if not done then -- 2974
			webIDECompilerReady = false -- 2975
			if isCancelled and isCancelled() then -- 2976
				return { -- 2977
					success = false, -- 2977
					file = file, -- 2977
					message = "build canceled", -- 2977
					interrupted = true -- 2977
				} -- 2977
			end -- 2976
			local message -- 2978
			if HttpServer.wsConnectionCount == 0 then -- 2978
				message = "Web IDE disconnected during TypeScript build" -- 2979
			else -- 2981
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 2981
			end -- 2978
			return { -- 2982
				success = false, -- 2982
				file = file, -- 2982
				message = message, -- 2982
				failureKind = "tool" -- 2982
			} -- 2982
		end -- 2974
		return result -- 2983
	end -- 2940
end -- 2903
local compilerReadyTimeout <const> = 15 -- 2985
local compilerBuildTimeout <const> = 30 -- 2986
local compilerIdleCloseSeconds <const> = 8 -- 2987
local compilerReady = false -- 2988
local compilerRequested = false -- 2989
local compilerFailure = nil -- 2990
local compilerUsers = 0 -- 2991
local compilerCloseGeneration = 0 -- 2992
local compilerJobId = 0 -- 2993
local compilerJobs = { } -- 2994
local compilerResults = { } -- 2995
local compilerInFlight = { } -- 2996
HttpServer:post("/compiler/ready", function() -- 2998
	if not compilerRequested then -- 2999
		return { -- 2999
			success = false -- 2999
		} -- 2999
	end -- 2999
	compilerReady = true -- 3000
	return { -- 3001
		success = true -- 3001
	} -- 3001
end) -- 2998
HttpServer:post("/compiler/failure", function(req) -- 3003
	if not compilerRequested then -- 3004
		return { -- 3004
			success = false -- 3004
		} -- 3004
	end -- 3004
	do -- 3005
		local _type_0 = type(req) -- 3005
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3005
		if _tab_0 then -- 3005
			local message -- 3005
			do -- 3005
				local _obj_0 = req.body -- 3005
				local _type_1 = type(_obj_0) -- 3005
				if "table" == _type_1 or "userdata" == _type_1 then -- 3005
					message = _obj_0.message -- 3005
				end -- 3005
			end -- 3005
			if message ~= nil then -- 3005
				if type(message) == "string" then -- 3006
					compilerFailure = message -- 3007
					compilerReady = false -- 3008
					return { -- 3009
						success = true -- 3009
					} -- 3009
				end -- 3006
			end -- 3005
		end -- 3005
	end -- 3005
	return { -- 3003
		success = false -- 3003
	} -- 3003
end) -- 3003
HttpServer:postSchedule("/compiler/poll", function() -- 3011
	if not compilerRequested then -- 3012
		return { -- 3012
			success = false -- 3012
		} -- 3012
	end -- 3012
	compilerReady = true -- 3013
	local deadline = App.runningTime + 5 -- 3014
	wait(function() -- 3015
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3015
	end) -- 3015
	if not (compilerRequested and not compilerFailure) then -- 3016
		return { -- 3016
			success = false -- 3016
		} -- 3016
	end -- 3016
	local job = table.remove(compilerJobs, 1) -- 3017
	if job then -- 3018
		compilerInFlight[job.id] = true -- 3019
	end -- 3018
	return { -- 3020
		success = true, -- 3020
		job = job -- 3020
	} -- 3020
end) -- 3011
HttpServer:post("/compiler/result", function(req) -- 3022
	do -- 3023
		local _type_0 = type(req) -- 3023
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3023
		if _tab_0 then -- 3023
			local body = req.body -- 3023
			if body ~= nil then -- 3023
				local id = body.id -- 3024
				if not (id and compilerInFlight[id]) then -- 3025
					return { -- 3025
						success = false, -- 3025
						message = "invalid compiler job" -- 3025
					} -- 3025
				end -- 3025
				compilerInFlight[id] = nil -- 3026
				compilerResults[id] = body -- 3027
				return { -- 3028
					success = true -- 3028
				} -- 3028
			end -- 3023
		end -- 3023
	end -- 3023
	return { -- 3022
		success = false -- 3022
	} -- 3022
end) -- 3022
local acquireCompiler -- 3030
acquireCompiler = function() -- 3030
	compilerUsers = compilerUsers + 1 -- 3031
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3032
	if not compilerRequested then -- 3033
		compilerRequested = true -- 3034
		compilerReady = false -- 3035
		compilerFailure = nil -- 3036
		return emit("AppWebView", "/compiler.html", true) -- 3037
	end -- 3033
end -- 3030
local releaseCompiler -- 3039
releaseCompiler = function() -- 3039
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3040
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3041
	if not (compilerUsers == 0) then -- 3042
		return -- 3042
	end -- 3042
	local closeGeneration = compilerCloseGeneration -- 3043
	return thread(function() -- 3044
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3045
		wait(function() -- 3046
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3047
		end) -- 3046
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3052
			compilerRequested = false -- 3053
			compilerReady = false -- 3054
			return emit("AppWebView", "/compiler.html", false) -- 3055
		end -- 3052
	end) -- 3044
end -- 3039
local removeCompilerJob -- 3057
removeCompilerJob = function(id) -- 3057
	for index = #compilerJobs, 1, -1 do -- 3058
		if compilerJobs[index].id == id then -- 3059
			table.remove(compilerJobs, index) -- 3060
		end -- 3059
	end -- 3058
	compilerInFlight[id] = nil -- 3061
	compilerResults[id] = nil -- 3062
end -- 3057
local transpileTSFileWithCompiler -- 3064
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3064
	acquireCompiler() -- 3065
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3066
	wait(function() -- 3067
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3067
	end) -- 3067
	if not compilerReady then -- 3068
		releaseCompiler() -- 3069
		if isCancelled and isCancelled() then -- 3070
			return { -- 3071
				success = false, -- 3071
				file = file, -- 3071
				message = "build canceled", -- 3071
				interrupted = true -- 3071
			} -- 3071
		end -- 3070
		return { -- 3072
			success = false, -- 3072
			file = file, -- 3072
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3072
			failureKind = "tool" -- 3072
		} -- 3072
	end -- 3068
	compilerJobId = compilerJobId + 1 -- 3073
	local jobId = compilerJobId -- 3074
	compilerJobs[#compilerJobs + 1] = { -- 3076
		id = jobId, -- 3076
		file = file, -- 3077
		content = content, -- 3078
		projectRoot = sourceRoot, -- 3079
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3080
		files = files, -- 3081
		luaRuntimeModules = luaRuntimeModules, -- 3082
		assetPath = Content.assetPath, -- 3083
		defaultLibFileName = compilerDefaultLib() -- 3084
	} -- 3075
	local deadline = App.runningTime + compilerBuildTimeout -- 3085
	wait(function() -- 3086
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3086
	end) -- 3086
	local response = compilerResults[jobId] -- 3087
	removeCompilerJob(jobId) -- 3088
	releaseCompiler() -- 3089
	if not response then -- 3090
		if isCancelled and isCancelled() then -- 3091
			return { -- 3092
				success = false, -- 3092
				file = file, -- 3092
				message = "build canceled", -- 3092
				interrupted = true -- 3092
			} -- 3092
		end -- 3091
		return { -- 3093
			success = false, -- 3093
			file = file, -- 3093
			message = compilerFailure or "TypeScript transpile timed out", -- 3093
			failureKind = "tool" -- 3093
		} -- 3093
	end -- 3090
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3094
		local luaFile = Path:replaceExt(file, "lua") -- 3095
		if Content:save(luaFile, response.luaCode) then -- 3096
			return { -- 3097
				success = true, -- 3097
				file = file -- 3097
			} -- 3097
		end -- 3096
		return { -- 3098
			success = false, -- 3098
			file = file, -- 3098
			message = "failed to save " .. tostring(luaFile) -- 3098
		} -- 3098
	end -- 3094
	return { -- 3099
		success = false, -- 3099
		file = file, -- 3099
		message = response.message or "TypeScript transpile failed" -- 3099
	} -- 3099
end -- 3064
local compilerFailureListener = Node() -- 3101
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3102
	compilerFailure = message -- 3103
	compilerReady = false -- 3104
end) -- 3102
local transpileTSFile -- 3106
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3106
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3107
	files = files or collectTSVirtualFiles(sourceRoot) -- 3108
	if HttpServer.wsConnectionCount > 0 then -- 3109
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3110
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3111
			return result -- 3111
		end -- 3111
		webIDECompilerReady = false -- 3112
	end -- 3109
	if supportsCompilerWebView() then -- 3113
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3114
	end -- 3113
	return { -- 3115
		success = false, -- 3115
		file = file, -- 3115
		message = "Web IDE compiler not connected", -- 3115
		failureKind = "tool" -- 3115
	} -- 3115
end -- 3106
local buildTypeScriptFiles -- 3117
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3117
	local messages = { } -- 3118
	local recordResult -- 3119
	recordResult = function(result) -- 3119
		messages[#messages + 1] = result -- 3120
		if onResult then -- 3121
			return onResult(result) -- 3121
		end -- 3121
	end -- 3119
	local fileData = { } -- 3122
	for _index_0 = 1, #files do -- 3123
		local file = files[_index_0] -- 3123
		if "d" == Path:getExt(Path:getName(file)) then -- 3124
			goto _continue_0 -- 3124
		end -- 3124
		local content = Content:load(file) -- 3125
		if content then -- 3125
			if content:match("^%s*<%?xml") then -- 3126
				goto _continue_0 -- 3126
			end -- 3126
			fileData[file] = content -- 3127
			emit("AppWS", "Send", json.encode({ -- 3128
				name = "UpdateFile", -- 3128
				file = file, -- 3128
				exists = true, -- 3128
				content = content, -- 3128
				projectRoot = sourceRoot -- 3128
			})) -- 3128
		else -- 3130
			recordResult({ -- 3130
				success = false, -- 3130
				file = file, -- 3130
				message = "failed to read file" -- 3130
			}) -- 3130
		end -- 3125
		::_continue_0:: -- 3124
	end -- 3123
	if next(fileData) then -- 3131
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3132
		for file, content in pairs(fileData) do -- 3133
			if isCancelled and isCancelled() then -- 3134
				break -- 3134
			end -- 3134
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3135
		end -- 3133
	end -- 3131
	return messages -- 3136
end -- 3117
local _anon_func_12 = function(message, title) -- 3145
	if message then -- 3145
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3145
	else -- 3145
		return "Failed to build " .. tostring(title) -- 3145
	end -- 3145
end -- 3145
local logTypeScriptBuildResult -- 3138
logTypeScriptBuildResult = function(result) -- 3138
	local file = result.file -- 3139
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3140
	if result.success then -- 3141
		return Log("Info", "Built " .. tostring(title)) -- 3142
	else -- 3144
		local message = result.message -- 3144
		return Log("Error", _anon_func_12(message, title)) -- 3145
	end -- 3141
end -- 3138
local buildTypeScriptBatchWithLog -- 3147
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3147
	if #files == 0 then -- 3148
		return { } -- 3148
	end -- 3148
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3149
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3150
end -- 3147
local _anon_func_13 = function(getProjectDirFromFile, isDir, path) -- 3164
	if isDir then -- 3164
		return path -- 3164
	else -- 3164
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3164
	end -- 3164
end -- 3164
local _anon_func_14 = function(path) -- 3167
	local _val_0 = Path:getExt(path) -- 3167
	return "ts" == _val_0 or "tsx" == _val_0 -- 3167
end -- 3167
local _anon_func_15 = function(file) -- 3172
	local _val_0 = Path:getExt(file) -- 3172
	return "ts" == _val_0 or "tsx" == _val_0 -- 3172
end -- 3172
local _anon_func_16 = function(file) -- 3178
	local _val_0 = Path:getExt(file) -- 3178
	return "ts" == _val_0 or "tsx" == _val_0 -- 3178
end -- 3178
HttpServer:postSchedule("/ts/build", function(req) -- 3152
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3153
	local buildSucceeded = false -- 3154
	local _ <close> = setmetatable({ }, { -- 3155
		__close = function() -- 3155
			return finishUpdate(buildSucceeded) -- 3155
		end -- 3155
	}) -- 3155
	do -- 3156
		local _type_0 = type(req) -- 3156
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3156
		if _tab_0 then -- 3156
			local path -- 3156
			do -- 3156
				local _obj_0 = req.body -- 3156
				local _type_1 = type(_obj_0) -- 3156
				if "table" == _type_1 or "userdata" == _type_1 then -- 3156
					path = _obj_0.path -- 3156
				end -- 3156
			end -- 3156
			if path ~= nil then -- 3156
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3157
					return { -- 3158
						success = false, -- 3158
						message = "Web IDE not connected" -- 3158
					} -- 3158
				end -- 3157
				local projectRoot = req.body.projectRoot -- 3159
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3160
				if not Content:exist(path) then -- 3161
					return { -- 3162
						success = false, -- 3162
						message = "path not existed" -- 3162
					} -- 3162
				end -- 3161
				local isDir = Content:isdir(path) -- 3163
				sourceRoot = sourceRoot or _anon_func_13(getProjectDirFromFile, isDir, path) -- 3164
				local messages = { } -- 3165
				if not isDir then -- 3166
					if not (_anon_func_14(path)) then -- 3167
						return { -- 3167
							success = false, -- 3167
							message = "expecting a TypeScript file" -- 3167
						} -- 3167
					end -- 3167
					messages = buildTypeScriptFiles({ -- 3168
						path -- 3168
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3168
				else -- 3169
					local selected = req.body.files -- 3169
					if selected then -- 3169
						if not (type(selected) == "table") then -- 3170
							return { -- 3170
								success = false, -- 3170
								message = "invalid TypeScript targets" -- 3170
							} -- 3170
						end -- 3170
						for _index_0 = 1, #selected do -- 3171
							local file = selected[_index_0] -- 3171
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_15(file)) then -- 3172
								return { -- 3173
									success = false, -- 3173
									message = "TypeScript target must be inside the build directory" -- 3173
								} -- 3173
							end -- 3172
						end -- 3171
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3174
					else -- 3176
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3176
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3177
							"!**/.*/**" -- 3177
						}) -- 3177
						for _index_0 = 1, #_list_0 do -- 3177
							local unit = _list_0[_index_0] -- 3177
							local files -- 3178
							do -- 3178
								local _accum_0 = { } -- 3178
								local _len_0 = 1 -- 3178
								local _list_1 = unit.files -- 3178
								for _index_1 = 1, #_list_1 do -- 3178
									local file = _list_1[_index_1] -- 3178
									if _anon_func_16(file) then -- 3178
										_accum_0[_len_0] = file -- 3178
										_len_0 = _len_0 + 1 -- 3178
									end -- 3178
								end -- 3178
								files = _accum_0 -- 3178
							end -- 3178
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3179
							for _index_1 = 1, #_list_1 do -- 3179
								local result = _list_1[_index_1] -- 3179
								messages[#messages + 1] = result -- 3180
							end -- 3179
						end -- 3177
					end -- 3169
				end -- 3166
				local success = true -- 3181
				for _index_0 = 1, #messages do -- 3182
					local item = messages[_index_0] -- 3182
					if not item.success then -- 3183
						success = false -- 3184
					end -- 3183
				end -- 3182
				local message = nil -- 3185
				if not success then -- 3186
					message = "TypeScript compilation failed" -- 3186
				end -- 3186
				buildSucceeded = success -- 3187
				return { -- 3188
					success = success, -- 3188
					messages = messages, -- 3188
					message = message -- 3188
				} -- 3188
			end -- 3156
		end -- 3156
	end -- 3156
	return { -- 3152
		success = false -- 3152
	} -- 3152
end) -- 3152
HttpServer:post("/download", function(req) -- 3190
	do -- 3191
		local _type_0 = type(req) -- 3191
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3191
		if _tab_0 then -- 3191
			local url -- 3191
			do -- 3191
				local _obj_0 = req.body -- 3191
				local _type_1 = type(_obj_0) -- 3191
				if "table" == _type_1 or "userdata" == _type_1 then -- 3191
					url = _obj_0.url -- 3191
				end -- 3191
			end -- 3191
			local target -- 3191
			do -- 3191
				local _obj_0 = req.body -- 3191
				local _type_1 = type(_obj_0) -- 3191
				if "table" == _type_1 or "userdata" == _type_1 then -- 3191
					target = _obj_0.target -- 3191
				end -- 3191
			end -- 3191
			if url ~= nil and target ~= nil then -- 3191
				local Entry = require("Script.Dev.Entry") -- 3192
				Entry.downloadFile(url, target) -- 3193
				return { -- 3194
					success = true -- 3194
				} -- 3194
			end -- 3191
		end -- 3191
	end -- 3191
	return { -- 3190
		success = false -- 3190
	} -- 3190
end) -- 3190
local isDesktopPlatform -- 3196
isDesktopPlatform = function() -- 3196
	local _val_0 = App.platform -- 3197
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3197
end -- 3196
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3199
local nativeIDEListener = Node() -- 3200
nativeIDEListener:addTo(Director.systemUI) -- 3201
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3202
	nativeIDEState, nativeIDEMessage = state, message -- 3203
end) -- 3202
local _anon_func_17 = function() -- 3206
	local _val_0 = App.platform -- 3206
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3206
end -- 3206
HttpServer:post("/ide", function(req) -- 3205
	if not (_anon_func_17()) then -- 3206
		return { -- 3206
			success = false, -- 3206
			message = "Native IDE is unavailable" -- 3206
		} -- 3206
	end -- 3206
	if not App.webIDEEnabled then -- 3207
		return { -- 3207
			success = false, -- 3207
			message = "Embedded Web IDE is disabled" -- 3207
		} -- 3207
	end -- 3207
	do -- 3208
		local _type_0 = type(req) -- 3208
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3208
		if _tab_0 then -- 3208
			local action -- 3208
			do -- 3208
				local _obj_0 = req.body -- 3208
				local _type_1 = type(_obj_0) -- 3208
				if "table" == _type_1 or "userdata" == _type_1 then -- 3208
					action = _obj_0.action -- 3208
				end -- 3208
			end -- 3208
			if action ~= nil then -- 3208
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3209
					emit("AppWebView", "/ide/" .. action, true) -- 3210
					return { -- 3211
						success = true -- 3211
					} -- 3211
				end -- 3209
			end -- 3208
		end -- 3208
	end -- 3208
	return { -- 3205
		success = false, -- 3205
		message = "invalid IDE action" -- 3205
	} -- 3205
end) -- 3205
local _anon_func_18 = function() -- 3227
	local _val_0 = App.platform -- 3227
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3227
end -- 3227
local getServerStatus -- 3213
getServerStatus = function() -- 3213
	local Entry = require("Script.Dev.Entry") -- 3214
	local running = Entry.getCurrentEntryStatus() -- 3215
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3216
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3217
	return { -- 3219
		success = true, -- 3219
		platform = App.platform, -- 3220
		locale = App.locale, -- 3221
		version = App.version, -- 3222
		url = "http://localhost:8866", -- 3223
		wsConnectionCount = wsConnectionCount, -- 3224
		webIDEConnected = wsConnectionCount > 0, -- 3225
		nativeIDE = { -- 3227
			supported = _anon_func_18(), -- 3227
			enabled = App.webIDEEnabled, -- 3228
			state = nativeIDEState, -- 3229
			message = nativeIDEMessage -- 3230
		}, -- 3226
		typescriptCompiler = { -- 3232
			webIDEReady = webIDECompilerReady, -- 3232
			webIDEGeneration = webIDEConnectionGeneration, -- 3233
			embeddedSupported = supportsCompilerWebView(), -- 3234
			embeddedRequested = compilerRequested, -- 3235
			embeddedReady = compilerReady, -- 3236
			users = compilerUsers, -- 3237
			queuedJobs = #compilerJobs, -- 3238
			failure = compilerFailure -- 3239
		}, -- 3231
		assetPath = Content.assetPath, -- 3240
		writablePath = Content.writablePath, -- 3241
		appPath = Content.appPath, -- 3242
		waTemplateReady = waTemplateReady, -- 3243
		running = running -- 3244
	} -- 3218
end -- 3213
HttpServer:post("/status", function() -- 3247
	return getServerStatus() -- 3248
end) -- 3247
HttpServer:postSchedule("/doctor/fix", function(req) -- 3250
	do -- 3251
		local _type_0 = type(req) -- 3251
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3251
		if _tab_0 then -- 3251
			local openWebIDE -- 3251
			do -- 3251
				local _obj_0 = req.body -- 3251
				local _type_1 = type(_obj_0) -- 3251
				if "table" == _type_1 or "userdata" == _type_1 then -- 3251
					openWebIDE = _obj_0.openWebIDE -- 3251
				end -- 3251
			end -- 3251
			if openWebIDE ~= nil then -- 3251
				if not openWebIDE then -- 3252
					return { -- 3253
						success = false, -- 3253
						message = "nothing to fix" -- 3253
					} -- 3253
				end -- 3252
				local status = getServerStatus() -- 3254
				if status.webIDEConnected then -- 3255
					return { -- 3256
						success = true, -- 3256
						fixed = false, -- 3256
						message = "Web IDE already connected.", -- 3256
						status = status -- 3256
					} -- 3256
				end -- 3255
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3257
				if waitSeconds > 0 then -- 3258
					local deadline = os.time() + waitSeconds -- 3259
					repeat -- 3260
						sleep(0.2) -- 3261
						status = getServerStatus() -- 3262
						if status.webIDEConnected then -- 3263
							return { -- 3264
								success = true, -- 3264
								fixed = false, -- 3264
								reconnected = true, -- 3264
								message = "Web IDE reconnected.", -- 3264
								status = status -- 3264
							} -- 3264
						end -- 3263
					until os.time() >= deadline -- 3260
				end -- 3258
				if not isDesktopPlatform() then -- 3266
					return { -- 3267
						success = false, -- 3267
						message = "opening Web IDE is only supported on desktop platforms", -- 3267
						status = status -- 3267
					} -- 3267
				end -- 3266
				local url = "http://localhost:8866" -- 3268
				App:openURL(url) -- 3269
				status.openedURL = url -- 3270
				return { -- 3271
					success = true, -- 3271
					fixed = true, -- 3271
					message = "Opened Web IDE in the local browser.", -- 3271
					url = url, -- 3271
					status = status -- 3271
				} -- 3271
			end -- 3251
		end -- 3251
	end -- 3251
	return { -- 3250
		success = false, -- 3250
		message = "invalid call" -- 3250
	} -- 3250
end) -- 3250
local status = { } -- 3273
_module_0 = status -- 3274
status.transpileTSFile = transpileTSFile -- 3276
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3277
HttpServer:post("/build/plan", function(req) -- 3279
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
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3281
					return invalidArguments -- 3281
				end -- 3281
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3282
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3283
				do -- 3284
					local _exp_0 = req.body.mode -- 3284
					if "editor" == _exp_0 then -- 3285
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3286
							return invalidArguments -- 3286
						end -- 3286
						return { -- 3287
							success = true, -- 3287
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3287
						} -- 3287
					elseif "cli" == _exp_0 then -- 3288
						return { -- 3289
							success = true, -- 3289
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3289
								"!**/API/**", -- 3289
								"!**/build/**", -- 3289
								"!**/dist/**", -- 3289
								"!**/target/**", -- 3289
								"!**/vendor/**" -- 3289
							}) -- 3289
						} -- 3289
					end -- 3284
				end -- 3284
				return { -- 3290
					success = true, -- 3290
					units = BuildPlan.planDirectoryBuild(path, project) -- 3290
				} -- 3290
			end -- 3280
		end -- 3280
	end -- 3280
	return invalidArguments -- 3279
end) -- 3279
HttpServer:postSchedule("/godot/project", function(req) -- 3293
	do -- 3294
		local _type_0 = type(req) -- 3294
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3294
		if _tab_0 then -- 3294
			local path -- 3294
			do -- 3294
				local _obj_0 = req.body -- 3294
				local _type_1 = type(_obj_0) -- 3294
				if "table" == _type_1 or "userdata" == _type_1 then -- 3294
					path = _obj_0.path -- 3294
				end -- 3294
			end -- 3294
			if path ~= nil then -- 3294
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3295
					return invalidArguments -- 3295
				end -- 3295
				local releaseAgent = AgentHost.acquire() -- 3296
				local _ <close> = setmetatable({ }, { -- 3297
					__close = function() -- 3297
						return releaseAgent() -- 3297
					end -- 3297
				}) -- 3297
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3298
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3299
				if not project then -- 3300
					return { -- 3300
						success = true, -- 3300
						found = false -- 3300
					} -- 3300
				end -- 3300
				if not (req.body.build == true) then -- 3301
					return { -- 3301
						success = true, -- 3301
						found = true, -- 3301
						projectRoot = project -- 3301
					} -- 3301
				end -- 3301
				local result -- 3302
				local promise = GodotBuild.buildGodotProject(project) -- 3303
				local onFulfilled -- 3304
				onFulfilled = function(_, value) -- 3304
					result = value -- 3305
				end -- 3304
				local onRejected -- 3306
				onRejected = function(_, err) -- 3306
					result = { -- 3307
						success = false, -- 3307
						message = tostring(err) -- 3307
					} -- 3307
				end -- 3306
				promise["then"](promise, onFulfilled, onRejected) -- 3308
				wait(function() -- 3309
					return result ~= nil -- 3309
				end) -- 3309
				result.found = true -- 3310
				result.projectRoot = project -- 3311
				return result -- 3312
			end -- 3294
		end -- 3294
	end -- 3294
	return invalidArguments -- 3293
end) -- 3293
status.buildAsync = function(path, projectRoot) -- 3314
	if projectRoot == nil then -- 3314
		projectRoot = nil -- 3314
	end -- 3314
	if not Content:exist(path) then -- 3315
		return { -- 3316
			success = false, -- 3316
			file = path, -- 3316
			message = "file not existed" -- 3316
		} -- 3316
	end -- 3315
	do -- 3317
		local _exp_0 = Path:getExt(path) -- 3317
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3317
			if '' == Path:getExt(Path:getName(path)) then -- 3318
				local content = Content:loadAsync(path) -- 3319
				if content then -- 3319
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3320
					if resultCodes then -- 3321
						return { -- 3322
							success = true, -- 3322
							file = path -- 3322
						} -- 3322
					else -- 3324
						return { -- 3324
							success = false, -- 3324
							file = path, -- 3324
							message = err -- 3324
						} -- 3324
					end -- 3321
				end -- 3319
			end -- 3318
		elseif "lua" == _exp_0 then -- 3325
			local content = Content:loadAsync(path) -- 3326
			if content then -- 3326
				do -- 3327
					local isTIC80 = CheckTIC80Code(content) -- 3327
					if isTIC80 then -- 3327
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3328
					end -- 3327
				end -- 3327
				local success, info -- 3329
				do -- 3329
					local _obj_0 = luaCheck(path, content) -- 3329
					success, info = _obj_0.success, _obj_0.info -- 3329
				end -- 3329
				if success then -- 3330
					return { -- 3331
						success = true, -- 3331
						file = path -- 3331
					} -- 3331
				elseif info and #info > 0 then -- 3332
					local messages = { } -- 3333
					for _index_0 = 1, #info do -- 3334
						local _des_0 = info[_index_0] -- 3334
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3334
						local lineText = "" -- 3335
						if line then -- 3336
							local currentLine = 1 -- 3337
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3338
								if currentLine == line then -- 3339
									lineText = text -- 3340
									break -- 3341
								end -- 3339
								currentLine = currentLine + 1 -- 3342
							end -- 3338
						end -- 3336
						if line then -- 3343
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3344
						else -- 3346
							messages[#messages + 1] = message -- 3346
						end -- 3343
					end -- 3334
					return { -- 3347
						success = false, -- 3347
						file = path, -- 3347
						message = table.concat(messages, "\n") -- 3347
					} -- 3347
				else -- 3349
					return { -- 3349
						success = false, -- 3349
						file = path, -- 3349
						message = "lua check failed" -- 3349
					} -- 3349
				end -- 3330
			end -- 3326
		elseif "yarn" == _exp_0 then -- 3350
			local content = Content:loadAsync(path) -- 3351
			if content then -- 3351
				local res, _, err = yarncompile(content, true) -- 3352
				if res then -- 3352
					return { -- 3353
						success = true, -- 3353
						file = path -- 3353
					} -- 3353
				else -- 3355
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3355
					local lineText = "" -- 3356
					if line then -- 3357
						local currentLine = 1 -- 3358
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3359
							if currentLine == line then -- 3360
								lineText = text -- 3361
								break -- 3362
							end -- 3360
							currentLine = currentLine + 1 -- 3363
						end -- 3359
					end -- 3357
					if node ~= "" then -- 3364
						node = "node: " .. tostring(node) .. ", " -- 3365
					else -- 3366
						node = "" -- 3366
					end -- 3364
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3367
					return { -- 3368
						success = false, -- 3368
						file = path, -- 3368
						message = message -- 3368
					} -- 3368
				end -- 3352
			end -- 3351
		end -- 3317
	end -- 3317
	return { -- 3369
		success = false, -- 3369
		file = path, -- 3369
		message = "invalid file to build" -- 3369
	} -- 3369
end -- 3314
HttpServer:postSchedule("/git/commit-files", function(req) -- 3371
	do -- 3372
		local _type_0 = type(req) -- 3372
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3372
		if _tab_0 then -- 3372
			local body = req.body -- 3372
			if body ~= nil then -- 3372
				local repoPath, commit = body.repoPath, body.commit -- 3373
				if gitInvalidRepoPath(repoPath) then -- 3374
					return { -- 3374
						success = false, -- 3374
						message = "invalid repoPath" -- 3374
					} -- 3374
				end -- 3374
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3375
					return { -- 3375
						success = false, -- 3375
						message = "invalid commit" -- 3375
					} -- 3375
				end -- 3375
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3376
				if not res.success then -- 3377
					return res -- 3377
				end -- 3377
				return { -- 3378
					success = true, -- 3378
					status = res.status, -- 3378
					data = res.status and res.status.data -- 3378
				} -- 3378
			end -- 3372
		end -- 3372
	end -- 3372
	return invalidArguments -- 3371
end) -- 3371
Director.systemScheduler:schedule(once(function() -- 3382
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3383
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3384
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3385
		local storedAsset -- 3388
		storedAsset = function(file) -- 3388
			if Content:exist(file) then -- 3389
				return Content:load(file) -- 3390
			elseif Content:exist(file .. ".gz") then -- 3391
				return Content:load(file .. ".gz") -- 3392
			else -- 3393
				return "" -- 3393
			end -- 3389
		end -- 3388
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3394
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3395
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3396
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3397
		local readyContent = table.concat({ -- 3399
			App.version, -- 3399
			storedAsset(doraWeb), -- 3400
			storedAsset(heavyAssets), -- 3401
			storedAsset(runtimeIndex), -- 3402
			storedAsset(compilerIndex), -- 3403
			storedAsset(manifest) -- 3404
		}, "\n") -- 3398
		local needReload -- 3406
		if Content:exist(doraReady) then -- 3406
			needReload = readyContent ~= Content:load(doraReady) -- 3407
		else -- 3408
			needReload = true -- 3408
		end -- 3406
		if needReload then -- 3409
			Content:remove(Path(Content.appPath, ".www")) -- 3410
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3411
			Content:save(doraReady, readyContent) -- 3415
			print("Dora Dora is ready!") -- 3416
		end -- 3409
	end -- 3385
	if App.platform == "Emscripten" then -- 3417
		status.url = nil -- 3418
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3419
	end -- 3417
	HttpServer:clearStaticCacheControls() -- 3420
	HttpServer:setStaticCacheControl("no-cache") -- 3421
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3422
	if HttpServer:start(8866) then -- 3426
		local localIP = HttpServer.localIP -- 3427
		if localIP == "" then -- 3428
			localIP = "localhost" -- 3428
		end -- 3428
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3429
		return HttpServer:startWS(8868) -- 3430
	else -- 3432
		status.url = nil -- 3432
		return print("8866 Port not available!") -- 3433
	end -- 3426
end)) -- 3382
nativeExportFormats = function(root, cli) -- 3435
	if App.platform == "Web" then -- 3436
		return nil -- 3436
	end -- 3436
	root = Path(root, "") -- 3437
	local relative = relativeToRoot(root, Content.writablePath) -- 3438
	if relative == "" then -- 3439
		return nil -- 3440
	end -- 3439
	if relative then -- 3441
		for part in relative:gmatch("[^/\\]+") do -- 3443
			if part:sub(1, 1) == "." then -- 3444
				return nil -- 3444
			end -- 3444
		end -- 3443
	elseif not cli then -- 3445
		return nil -- 3446
	end -- 3441
	return { -- 3447
		"windows", -- 3447
		"android" -- 3447
	} -- 3447
end -- 3435
nativeExportInfo = function(projectRoot) -- 3449
	local formats = nativeExportFormats(projectRoot) -- 3450
	local legacy -- 3451
	if formats then -- 3451
		local _exp_0 = App.platform -- 3452
		if "Windows" == _exp_0 then -- 3453
			legacy = "windows" -- 3453
		elseif "Android" == _exp_0 then -- 3454
			legacy = "android" -- 3454
		end -- 3452
	end -- 3451
	return { -- 3455
		success = true, -- 3455
		found = true, -- 3455
		projectRoot = projectRoot, -- 3455
		title = Path:getFilename(projectRoot), -- 3455
		nativeExports = formats, -- 3455
		nativeExport = legacy, -- 3455
		androidExportOnDevice = App.platform == "Android" -- 3455
	} -- 3455
end -- 3449
local nativeExporting = false -- 3458
local exportTemplateJobs = { } -- 3459
local _anon_func_19 = function(format, formats) -- 3466
	for _index_0 = 1, #formats do -- 3466
		if formats[_index_0] == format then -- 3466
			return true -- 3466
		end -- 3466
	end -- 3466
	return false -- 3466
end -- 3466
local _anon_func_20 = function() -- 3468
	local _val_0 = App.platform -- 3468
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3468
end -- 3468
local _anon_func_21 = function(file) -- 3478
	local _val_0 = Path:getExt(file) -- 3478
	return "lua" == _val_0 or "yue" == _val_0 or "tl" == _val_0 or "xml" == _val_0 or "wasm" == _val_0 -- 3478
end -- 3478
local exportGame -- 3461
exportGame = function(req, signing, job) -- 3461
	do -- 3462
		local _type_0 = type(req) -- 3462
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3462
		if _tab_0 then -- 3462
			local path -- 3462
			do -- 3462
				local _obj_0 = req.body -- 3462
				local _type_1 = type(_obj_0) -- 3462
				if "table" == _type_1 or "userdata" == _type_1 then -- 3462
					path = _obj_0.path -- 3462
				end -- 3462
			end -- 3462
			local format -- 3462
			do -- 3462
				local _obj_0 = req.body -- 3462
				local _type_1 = type(_obj_0) -- 3462
				if "table" == _type_1 or "userdata" == _type_1 then -- 3462
					format = _obj_0.format -- 3462
				end -- 3462
			end -- 3462
			if path ~= nil and format ~= nil then -- 3462
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3463
					return invalidArguments -- 3463
				end -- 3463
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3464
				local web -- 3465
				web = ("html" == format or "http" == format) -- 3465
				if not (formats and (web or (#formats > 0 and _anon_func_19(format, formats))) and isProjectRootDir(path)) then -- 3466
					return invalidArguments -- 3466
				end -- 3466
				if signing then -- 3467
					if not (format == "android" and _anon_func_20()) then -- 3468
						return invalidArguments -- 3468
					end -- 3468
					local android = req.body.android -- 3469
					if not (type(android) == "table" and type(android.game) == "table") then -- 3470
						return invalidArguments -- 3470
					end -- 3470
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3471
						return invalidArguments -- 3471
					end -- 3471
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3472
						return invalidArguments -- 3472
					end -- 3472
				elseif format == "android" and App.platform ~= "Android" then -- 3473
					return { -- 3474
						success = false, -- 3474
						message = "Use the local APK signing endpoint" -- 3474
					} -- 3474
				end -- 3467
				local zh = App.locale:match("^zh") -- 3475
				local entry -- 3476
				local _list_0 = Content:getFiles(path) -- 3477
				for _index_0 = 1, #_list_0 do -- 3477
					local file = _list_0[_index_0] -- 3477
					if Path:getName(file):lower() == "init" and _anon_func_21(file) then -- 3478
						entry = Path(path, Path:replaceExt(file, "")) -- 3479
						break -- 3480
					end -- 3478
				end -- 3477
				if not entry then -- 3481
					return { -- 3482
						success = false, -- 3482
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3482
					} -- 3482
				end -- 3481
				local template -- 3483
				if job then -- 3484
					template = { -- 3486
						chooseSource = function(target, message) -- 3486
							job.target = target -- 3487
							job.attempt = (job.attempt or 0) + 1 -- 3488
							job.message = message -- 3489
							job.source = nil -- 3490
							job.progress = 0 -- 3491
							local expires = App.runningTime + 180 -- 3492
							wait(function() -- 3493
								return job.source or job.canceled or App.runningTime >= expires -- 3493
							end) -- 3493
							if not (job.source or job.canceled) then -- 3494
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3495
							end -- 3494
							return job.source -- 3496
						end, -- 3486
						onProgress = function(status) -- 3497
							job.progress = status.progress -- 3498
							if status.progress >= 1 then -- 3499
								job.target = nil -- 3499
							end -- 3499
						end -- 3497
					} -- 3485
				end -- 3484
				local title = Path:getFilename(path) -- 3501
				local exporter = require("Script.Dev.NativeGameExport") -- 3502
				if format == "android" and not signing then -- 3503
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3504
					if ok then -- 3505
						return { -- 3505
							success = true -- 3505
						} -- 3505
					end -- 3505
					return { -- 3506
						success = false, -- 3506
						canceled = job and job.canceled, -- 3506
						message = tostring(result) -- 3506
					} -- 3506
				end -- 3503
				local newId = require("dora.new_game_id") -- 3507
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3508
				if not Content:mkdir(destination) then -- 3509
					return { -- 3510
						success = false, -- 3510
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3510
					} -- 3510
				end -- 3509
				local ok, result = pcall(function() -- 3511
					if format == "windows" then -- 3512
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3513
						return { -- 3514
							success = true, -- 3514
							archive = archive -- 3514
						} -- 3514
					end -- 3512
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3515
					return { -- 3516
						success = true, -- 3516
						archive = archive, -- 3516
						signingKey = signingKey -- 3516
					} -- 3516
				end) -- 3511
				if ok then -- 3517
					return result -- 3517
				end -- 3517
				Content:remove(destination) -- 3518
				return { -- 3519
					success = false, -- 3519
					canceled = job and job.canceled, -- 3519
					message = tostring(result) -- 3519
				} -- 3519
			end -- 3462
		end -- 3462
	end -- 3462
	return invalidArguments -- 3520
end -- 3461
local releaseExportJob -- 3522
releaseExportJob = function(job, removeArchive) -- 3522
	exportTemplateJobs[job.id] = nil -- 3523
	if removeArchive and job.result.archive then -- 3524
		Content:remove(Path:getPath(job.result.archive)) -- 3525
	end -- 3524
	job.result = nil -- 3526
end -- 3522
local handleNativeExport -- 3528
handleNativeExport = function(req, signing) -- 3528
	if signing == nil then -- 3528
		signing = false -- 3528
	end -- 3528
	local body = req.body -- 3529
	if not (type(body) == "table") then -- 3530
		return invalidArguments -- 3530
	end -- 3530
	local id = body.templateJob -- 3531
	if id ~= nil then -- 3532
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3533
			return invalidArguments -- 3533
		end -- 3533
	end -- 3532
	do -- 3534
		local action = body.templateAction -- 3534
		if action then -- 3534
			local job = exportTemplateJobs[id] -- 3535
			if not (job and job.signing == signing) then -- 3536
				return invalidArguments -- 3536
			end -- 3536
			if action == "status" then -- 3537
				local result = job.result -- 3538
				if result then -- 3538
					if body.retainResult == true then -- 3539
						if not job.read then -- 3541
							job.read = true -- 3542
							job.expires = App.runningTime + 21 * 60 -- 3543
						end -- 3541
					else -- 3545
						releaseExportJob(job, false) -- 3546
					end -- 3539
					return { -- 3547
						success = true, -- 3547
						result = result, -- 3547
						retained = body.retainResult == true -- 3547
					} -- 3547
				end -- 3538
			elseif action == "finish" then -- 3548
				if not (job.result and job.read) then -- 3549
					return invalidArguments -- 3549
				end -- 3549
				releaseExportJob(job, true) -- 3550
				return { -- 3551
					success = true -- 3551
				} -- 3551
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3552
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3553
					return invalidArguments -- 3553
				end -- 3553
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3554
					return invalidArguments -- 3554
				end -- 3554
				if action == "cancel" then -- 3555
					job.canceled = true -- 3556
				else -- 3558
					job.source = action -- 3558
					job.message = nil -- 3559
				end -- 3555
			else -- 3561
				return invalidArguments -- 3561
			end -- 3537
			return { -- 3562
				success = true, -- 3562
				target = job.target, -- 3562
				source = job.source, -- 3562
				progress = job.progress, -- 3562
				canceled = job.canceled, -- 3562
				attempt = job.attempt, -- 3562
				message = job.message -- 3562
			} -- 3562
		end -- 3534
	end -- 3534
	do -- 3563
		local existing = exportTemplateJobs[id] -- 3563
		if existing then -- 3563
			if not (existing.signing == signing) then -- 3564
				return invalidArguments -- 3564
			end -- 3564
			return { -- 3565
				success = true, -- 3565
				pending = true -- 3565
			} -- 3565
		end -- 3563
	end -- 3563
	if nativeExporting then -- 3566
		local zh = App.locale:match("^zh") -- 3567
		return { -- 3568
			success = false, -- 3568
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3568
		} -- 3568
	end -- 3566
	nativeExporting = true -- 3569
	if not id then -- 3570
		local _ <close> = setmetatable({ }, { -- 3571
			__close = function() -- 3571
				nativeExporting = false -- 3571
			end -- 3571
		}) -- 3571
		return exportGame(req, signing) -- 3572
	end -- 3570
	local job = { -- 3573
		id = id, -- 3573
		signing = signing -- 3573
	} -- 3573
	exportTemplateJobs[id] = job -- 3574
	Director.systemScheduler:schedule(once(function() -- 3577
		local ok, result = pcall(exportGame, req, signing, job) -- 3578
		req = nil -- 3579
		job.result = ok and result or { -- 3580
			success = false, -- 3580
			message = tostring(result) -- 3580
		} -- 3580
		result = nil -- 3581
		nativeExporting = false -- 3582
		job.expires = App.runningTime + 120 -- 3583
		while exportTemplateJobs[id] == job do -- 3584
			local remaining = job.expires - App.runningTime -- 3585
			if remaining <= 0 then -- 3586
				releaseExportJob(job, true) -- 3587
				break -- 3588
			end -- 3586
			sleep(remaining) -- 3589
		end -- 3584
	end)) -- 3577
	return { -- 3590
		success = true, -- 3590
		pending = true -- 3590
	} -- 3590
end -- 3528
HttpServer:postSchedule("/native-game/export", function(req) -- 3592
	return handleNativeExport(req) -- 3592
end) -- 3592
HttpServer:postSchedule("/native-game/sign", function(req) -- 3593
	return handleNativeExport(req, true) -- 3593
end) -- 3593
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3595
return _module_0 -- 1
