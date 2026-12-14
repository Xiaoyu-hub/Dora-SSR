-- [ts]: Policy.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringSplit = ____lualib.__TS__StringSplit -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local Path = ____Dora.Path -- 2
local ____Utils = require("Agent.Utils") -- 4
local sanitizeUTF8 = ____Utils.sanitizeUTF8 -- 4
local ____WebIDESync = require("Agent.Tool.WebIDESync") -- 5
local sendWebIDEFileUpdate = ____WebIDESync.sendWebIDEFileUpdate -- 5
local Tools = require("Agent.Tools") -- 6
____exports.AGENT_PLAN_DIR = ".agent/plan" -- 8
____exports.AGENT_PLAN_FILE = ".agent/plan/PLAN.md" -- 9
____exports.AGENT_PROGRESS_FILE = ".agent/plan/PROGRESS.md" -- 10
--- Keep legacy documents in place; new mains own documents alongside their memory.
function ____exports.getAgentPlanDir(memoryScope) -- 13
	if memoryScope == nil then -- 13
		memoryScope = "main" -- 13
	end -- 13
	return memoryScope == "main" and ____exports.AGENT_PLAN_DIR or (".agent/" .. memoryScope) .. "/plan" -- 14
end -- 13
function ____exports.getAgentPlanFile(memoryScope) -- 17
	if memoryScope == nil then -- 17
		memoryScope = "main" -- 17
	end -- 17
	return ____exports.getAgentPlanDir(memoryScope) .. "/PLAN.md" -- 18
end -- 17
function ____exports.getAgentProgressFile(memoryScope) -- 21
	if memoryScope == nil then -- 21
		memoryScope = "main" -- 21
	end -- 21
	return ____exports.getAgentPlanDir(memoryScope) .. "/PROGRESS.md" -- 22
end -- 21
local DEFAULT_PLAN_DOCUMENT = "# 开发方案\n\n## 目标\n\n## 背景与当前实现\n\n## 范围\n\n### 包含\n\n### 不包含\n\n## 已确认决策\n\n## 待确认问题\n\n无\n\n## 技术方案\n\n## 实施步骤\n\n| ID | 工作项 | 依赖 | 验收条件 |\n| --- | --- | --- | --- |\n\n## 风险与回退方案\n\n## 验证计划\n\n## 变更记录\n"
local DEFAULT_PROGRESS_DOCUMENT = "# 开发进度\n\n## 当前工作\n\n## 步骤进度\n\n| ID | 状态 | 最新结果 | 下一步 |\n| --- | --- | --- | --- |\n\n## 修改记录\n\n## 验证证据\n\n## 阻塞问题\n\n## 进度日志\n"
local function trimText(value) -- 75
	local trimmed = string.match(value, "^%s*(.-)%s*$") -- 76
	return trimmed or "" -- 77
end -- 75
function ____exports.normalizeAgentPath(path) -- 80
	local normalized = table.concat( -- 81
		__TS__StringSplit( -- 81
			trimText(path), -- 81
			"\\" -- 81
		), -- 81
		"/" -- 81
	) -- 81
	while __TS__StringStartsWith(normalized, "./") do -- 81
		normalized = string.sub(normalized, 3) -- 82
	end -- 82
	return normalized -- 83
end -- 80
function ____exports.getAgentDecisionPath(input) -- 86
	if type(input.path) == "string" then -- 86
		return __TS__StringTrim(input.path) -- 87
	end -- 87
	if type(input.target_file) == "string" then -- 87
		return __TS__StringTrim(input.target_file) -- 88
	end -- 88
	return "" -- 89
end -- 86
function ____exports.isMainAgentMemoryPath(path, memoryScope) -- 92
	if memoryScope == nil then -- 92
		memoryScope = "main" -- 92
	end -- 92
	local normalized = ____exports.normalizeAgentPath(path) -- 93
	local dir = ".agent/" .. memoryScope -- 94
	return normalized == ".agent/main" or __TS__StringStartsWith(normalized, ".agent/main/") or normalized == dir or __TS__StringStartsWith(normalized, dir .. "/") or normalized == ".agent/sessions" or __TS__StringStartsWith(normalized, ".agent/sessions/") -- 95
end -- 92
function ____exports.isAgentPlanPath(path, memoryScope) -- 100
	if memoryScope == nil then -- 100
		memoryScope = "main" -- 100
	end -- 100
	local normalized = ____exports.normalizeAgentPath(path) -- 101
	local dir = ____exports.getAgentPlanDir(memoryScope) -- 102
	return normalized == dir or __TS__StringStartsWith(normalized, dir .. "/") -- 103
end -- 100
function ____exports.isAgentInternalDocumentPath(path) -- 106
	return ____exports.isMainAgentMemoryPath(path) or ____exports.isAgentPlanPath(path) -- 107
end -- 106
--- Documentation edits do not invalidate a game/source build. Unknown files do.
function ____exports.requiresAgentBuildForPath(path) -- 111
	if ____exports.isAgentInternalDocumentPath(path) then -- 111
		return false -- 112
	end -- 112
	local normalized = string.lower(____exports.normalizeAgentPath(path)) -- 113
	local ext = Path:getExt(normalized) -- 114
	if __TS__ArrayIndexOf({ -- 114
		"md", -- 115
		"markdown", -- 115
		"rst", -- 115
		"adoc", -- 115
		"asciidoc" -- 115
	}, ext) >= 0 then -- 115
		return false -- 115
	end -- 115
	local name = Path:getFilename(normalized) -- 116
	local stem = __TS__StringEndsWith(name, ".txt") and string.sub(name, 1, -5) or name -- 117
	return __TS__ArrayIndexOf({ -- 118
		"readme", -- 118
		"license", -- 118
		"licence", -- 118
		"notice", -- 118
		"changelog", -- 118
		"changes", -- 118
		"copying", -- 118
		"authors", -- 118
		"contributing" -- 118
	}, stem) < 0 -- 118
end -- 111
local function ensureDirectory(dir) -- 121
	if Content:exist(dir) then -- 121
		return Content:isdir(dir) -- 122
	end -- 122
	local parent = Path:getPath(dir) -- 123
	if parent ~= "" and parent ~= dir and not Content:exist(parent) and not ensureDirectory(parent) then -- 123
		return false -- 124
	end -- 124
	return Content:mkdir(dir) -- 125
end -- 121
function ____exports.ensureAgentPlanDocuments(workDir, memoryScope) -- 128
	if memoryScope == nil then -- 128
		memoryScope = "main" -- 128
	end -- 128
	local planDir = ____exports.getAgentPlanDir(memoryScope) -- 129
	local dir = Path(workDir, planDir) -- 130
	if not ensureDirectory(dir) then -- 130
		return {success = false, message = "failed to create " .. planDir} -- 131
	end -- 131
	local created = {} -- 132
	local documents = { -- 133
		{ -- 134
			____exports.getAgentPlanFile(memoryScope), -- 134
			DEFAULT_PLAN_DOCUMENT -- 134
		}, -- 134
		{ -- 135
			____exports.getAgentProgressFile(memoryScope), -- 135
			DEFAULT_PROGRESS_DOCUMENT -- 135
		} -- 135
	} -- 135
	do -- 135
		local i = 0 -- 137
		while i < #documents do -- 137
			do -- 137
				local relative, content = table.unpack(documents[i + 1], 1, 2) -- 138
				local path = Path(workDir, relative) -- 139
				if Content:exist(path) then -- 139
					goto __continue23 -- 140
				end -- 140
				if not Content:save(path, content) then -- 140
					return {success = false, message = "failed to create " .. relative} -- 141
				end -- 141
				sendWebIDEFileUpdate(path, true, content) -- 142
				created[#created + 1] = relative -- 143
			end -- 143
			::__continue23:: -- 143
			i = i + 1 -- 137
		end -- 137
	end -- 137
	return {success = true, created = created} -- 145
end -- 128
function ____exports.isEditBudgetExhausted(state) -- 156
	local mustCreateFreshEntry = state.freshProjectBuildPending == true and state.freshProjectCodeFile == nil and state.hasBuilt ~= true -- 157
	return state.unbuiltEdits == true and (state.editsSinceBuild or 0) >= 3 and not mustCreateFreshEntry -- 160
end -- 156
function ____exports.getUncoveredConversationMessages(messages, lastConsolidatedIndex) -- 165
	return __TS__ArraySlice(messages, lastConsolidatedIndex) -- 166
end -- 165
function ____exports.normalizeLineEndings(text) -- 169
	return table.concat( -- 170
		__TS__StringSplit( -- 170
			table.concat( -- 170
				__TS__StringSplit(text, "\r\n"), -- 170
				"\n" -- 170
			), -- 170
			"\r" -- 170
		), -- 170
		"\n" -- 170
	) -- 170
end -- 169
function ____exports.countOccurrences(text, needle) -- 173
	if needle == "" then -- 173
		return 0 -- 174
	end -- 174
	local count = 0 -- 175
	local start = 0 -- 176
	while start <= #text - #needle do -- 176
		local index = (string.find( -- 178
			text, -- 178
			needle, -- 178
			math.max(start + 1, 1), -- 178
			true -- 178
		) or 0) - 1 -- 178
		if index < 0 then -- 178
			break -- 179
		end -- 179
		count = count + 1 -- 180
		start = index + #needle -- 181
	end -- 181
	return count -- 183
end -- 173
function ____exports.containsWholeFileDuplicate(existing, replacement) -- 186
	local normalizedExisting = ____exports.normalizeLineEndings(existing) -- 187
	local normalizedReplacement = ____exports.normalizeLineEndings(replacement) -- 188
	if #normalizedExisting < 16 or #normalizedReplacement <= #normalizedExisting then -- 188
		return false -- 189
	end -- 189
	return ____exports.countOccurrences(normalizedReplacement, normalizedExisting) > 1 -- 190
end -- 186
function ____exports.successfulEditResult(workDir, path, base) -- 193
	local current = Tools.readFileRaw(workDir, path) -- 198
	local currentCharacters = current.success and type(current.content) == "string" and #current.content or 0 -- 199
	return __TS__ObjectAssign( -- 200
		{}, -- 200
		base, -- 201
		{ -- 200
			actualSaved = current.success, -- 202
			actualSavedCharacters = currentCharacters, -- 203
			currentFileExists = current.success, -- 204
			currentCharacters = currentCharacters, -- 205
			currentState = current.success and (("saved " .. tostring(currentCharacters)) .. " characters to ") .. path or "file state unavailable after edit: " .. sanitizeUTF8(current.message) -- 206
		} -- 206
	) -- 206
end -- 193
return ____exports -- 193