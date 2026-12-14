-- [ts]: Session.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local Error = ____lualib.Error -- 1
local RangeError = ____lualib.RangeError -- 1
local ReferenceError = ____lualib.ReferenceError -- 1
local SyntaxError = ____lualib.SyntaxError -- 1
local TypeError = ____lualib.TypeError -- 1
local URIError = ____lualib.URIError -- 1
local __TS__Delete = ____lualib.__TS__Delete -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__StringSlice = ____lualib.__TS__StringSlice -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__StringSplit = ____lualib.__TS__StringSplit -- 1
local __TS__ArrayConcat = ____lualib.__TS__ArrayConcat -- 1
local ____exports = {} -- 1
local scheduleStreamFlush, getDefaultUseChineseResponse, encodeJson, decodeJsonObject, decodeJsonFiles, decodeChangeSetSummary, decodeHandoffEvidence, takeUtf8Head, normalizeMemoryEntryEvidence, decodeSubAgentMemoryEntry, getTaskChangeSetSummary, summarizeHandoffResult, getTaskHandoffEvidence, reconcileCompletionWithHandoffEvidence, isValidProjectRoot, rowToSession, rowToMessage, rowToStep, getQuestionnairePath, decodeQuestionnaireFile, getPendingQuestionnaire, restorePendingQuestionnaireState, savePendingQuestionnaire, removePendingQuestionnaire, publishQuestionnaire, getMessageItem, getStepItem, deleteMessageSteps, normalizeDisabledAgentTools, normalizeWorkMode, getSessionRow, getPendingSessionInputs, getSessionItem, getLatestMainSessionByProjectRoot, countRunningSubSessions, deleteSessionRecords, getSessionRootId, getRootSessionItem, listRelatedSessions, getSessionSpawnInfo, ensureDirRecursive, writeSpawnInfo, readSpawnInfo, getArtifactRelativeDir, getArtifactDir, readSubAgentResultSummary, buildStructuredSubAgentMemoryEntry, containsNormalizedText, getSubAgentDisplayKey, writeSubAgentResultFile, listSubAgentResultRecords, normalizePromptText, normalizePromptTextSafe, buildSubAgentPromptFallback, normalizeSessionRuntimeState, setSessionState, decodeSessionMetrics, mergeAgentMetrics, updateSessionMetrics, clearSessionTokenUsage, getInitialTokenUsage, setSessionStateForTaskEvent, insertMessage, updateMessage, updateUserMessageForTask, removeContinuableTaskSummary, upsertAssistantMessage, upsertStep, getNextStepNumber, appendHandoffSystemStep, finalizeTaskSteps, emitAgentSessionPatch, emitSessionDeletedPatch, flushPendingSubAgentHandoffs, applyEvent, spawnSubAgentSession, appendSubAgentHandoffStep, finalizeSubSession, stopClearedSubSession, startImmediatePrompt, startLocalPrompt, startPromptTask, buildQuestionnaireFeedbackDisplay, QUESTIONNAIRE_DIR, PENDING_QUESTIONNAIRE_FILE, SPAWN_INFO_FILE, MAX_CONCURRENT_SUB_AGENTS, SUB_AGENT_MEMORY_ENTRY_MAX_CHARS, SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS, activeStopTokens, followup, activeLocalAgentControls, finalizingSubSessionTaskIds, activePromptRuns, streamUpdates, streamFlushScheduled, SESSION_SELECT_COLUMNS, now, handoffs -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Content = ____Dora.Content -- 2
local DB = ____Dora.DB -- 2
local Director = ____Dora.Director -- 2
local Path = ____Dora.Path -- 2
local HttpServer = ____Dora.HttpServer -- 2
local emit = ____Dora.emit -- 2
local ____StreamUpdates = require("Agent.Runtime.StreamUpdates") -- 3
local StreamUpdates = ____StreamUpdates.StreamUpdates -- 3
local ____SessionEvents = require("Agent.Runtime.SessionEvents") -- 4
local publishSessionPatch = ____SessionEvents.publishSessionPatch -- 4
local ____TaskAdmission = require("Agent.Runtime.TaskAdmission") -- 5
local holdProjectTaskAdmission = ____TaskAdmission.holdProjectTaskAdmission -- 5
local isProjectTaskAdmissionClosed = ____TaskAdmission.isProjectTaskAdmissionClosed -- 5
local ____DoraAgent = require("Agent.DoraAgent") -- 7
local runCodingAgent = ____DoraAgent.runCodingAgent -- 7
local truncateAgentUserPrompt = ____DoraAgent.truncateAgentUserPrompt -- 7
local AgentConfig = require("Agent.Config.Defaults") -- 10
local AgentToolRegistry = require("Agent.Tool.Registry") -- 11
local AgentRuntimePolicy = require("Agent.Runtime.Policy") -- 12
local LocalAgent = require("Agent.Runtime.LocalAgent") -- 13
local TeamWake = require("Agent.Runtime.TeamWake") -- 14
local Tools = require("Agent.Tools") -- 15
local ____Database = require("Agent.Storage.Database") -- 16
local TABLE_SESSION = ____Database.TABLE_SESSION -- 17
local TABLE_MESSAGE = ____Database.TABLE_MESSAGE -- 18
local TABLE_STEP = ____Database.TABLE_STEP -- 19
local TABLE_TASK = ____Database.TABLE_TASK -- 20
local TABLE_TASK_REFERENCE = ____Database.TABLE_TASK_REFERENCE -- 21
local addTaskReference = ____Database.addTaskReference -- 22
local cleanupTaskHeavyData = ____Database.cleanupTaskHeavyData -- 23
local getSessionOperableTaskIds = ____Database.getSessionOperableTaskIds -- 24
local requireAgentStorage = ____Database.requireAgentStorage -- 25
local InputInbox = require("Agent.Runtime.InputInbox") -- 27
local ____Memory = require("Agent.Runtime.Memory") -- 29
local DualLayerStorage = ____Memory.DualLayerStorage -- 29
local isTaskInstruction = ____Memory.isTaskInstruction -- 29
local ____Utils = require("Agent.Utils") -- 30
local Log = ____Utils.Log -- 30
local clipTextToTokenBudget = ____Utils.clipTextToTokenBudget -- 30
local getLLMConfig = ____Utils.getLLMConfig -- 30
local normalizeAgentCompletionReport = ____Utils.normalizeAgentCompletionReport -- 30
local safeJsonDecode = ____Utils.safeJsonDecode -- 30
local safeJsonEncode = ____Utils.safeJsonEncode -- 30
local sanitizeUTF8 = ____Utils.sanitizeUTF8 -- 30
local validateAgentLLMConfig = ____Utils.validateAgentLLMConfig -- 30
local ____Questionnaire = require("Agent.Runtime.Questionnaire") -- 34
local validateQuestionnaireAnswers = ____Questionnaire.validateQuestionnaireAnswers -- 34
local ____Support = require("Agent.Storage.Support") -- 36
local getLastInsertRowId = ____Support.getLastInsertRowId -- 36
local queryOne = ____Support.queryOne -- 36
local queryRows = ____Support.queryRows -- 36
local toStr = ____Support.toStr -- 36
function ____exports.sendPrompt(sessionId, prompt, disabledAgentTools, workMode, llmConfigId, llmConfig, maxSteps, submission) -- 426
	return followup.submit( -- 428
		sessionId, -- 428
		prompt, -- 428
		{disabledAgentTools = disabledAgentTools, workMode = workMode, llmConfigId = llmConfigId, maxSteps = maxSteps}, -- 428
		{llmConfig = llmConfig, llmConfigId = llmConfigId}, -- 429
		submission -- 429
	) -- 429
end -- 426
function scheduleStreamFlush() -- 508
	if streamFlushScheduled or not streamUpdates:hasPending() then -- 508
		return -- 509
	end -- 509
	streamFlushScheduled = true -- 510
	Director.systemScheduler:schedule(function() -- 511
		streamUpdates:flushDue(App.runningTime) -- 512
		if streamUpdates:hasPending() then -- 512
			return false -- 513
		end -- 513
		streamFlushScheduled = false -- 514
		return true -- 515
	end) -- 511
end -- 511
function getDefaultUseChineseResponse() -- 529
	local zh = string.match(App.locale, "^zh") -- 530
	return zh ~= nil -- 531
end -- 531
function encodeJson(value) -- 534
	local text = safeJsonEncode(value) -- 535
	return text or "" -- 536
end -- 536
function decodeJsonObject(text) -- 539
	if text == "" then -- 539
		return nil -- 540
	end -- 540
	local value = safeJsonDecode(text) -- 541
	if value and not __TS__ArrayIsArray(value) and type(value) == "table" then -- 541
		return value -- 543
	end -- 543
	return nil -- 545
end -- 545
function decodeJsonFiles(text) -- 548
	if text == "" then -- 548
		return nil -- 549
	end -- 549
	local value = safeJsonDecode(text) -- 550
	if not value or not __TS__ArrayIsArray(value) then -- 550
		return nil -- 551
	end -- 551
	local files = {} -- 552
	do -- 552
		local i = 0 -- 553
		while i < #value do -- 553
			do -- 553
				local item = value[i + 1] -- 554
				if type(item) ~= "table" then -- 554
					goto __continue79 -- 555
				end -- 555
				files[#files + 1] = { -- 556
					path = sanitizeUTF8(toStr(item.path)), -- 557
					op = sanitizeUTF8(toStr(item.op)) -- 558
				} -- 558
			end -- 558
			::__continue79:: -- 558
			i = i + 1 -- 553
		end -- 553
	end -- 553
	return files -- 561
end -- 561
function decodeChangeSetSummary(value) -- 564
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 564
		return nil -- 565
	end -- 565
	local row = value -- 566
	if row.success ~= true then -- 566
		return nil -- 567
	end -- 567
	local taskId = type(row.taskId) == "number" and row.taskId or 0 -- 568
	if taskId <= 0 then -- 568
		return nil -- 569
	end -- 569
	local files = {} -- 570
	if __TS__ArrayIsArray(row.files) then -- 570
		do -- 570
			local i = 0 -- 572
			while i < #row.files do -- 572
				do -- 572
					local file = row.files[i + 1] -- 573
					if not file or __TS__ArrayIsArray(file) or type(file) ~= "table" then -- 573
						goto __continue87 -- 574
					end -- 574
					local fileRow = file -- 575
					local path = sanitizeUTF8(toStr(fileRow.path)) -- 576
					if path == "" then -- 576
						goto __continue87 -- 577
					end -- 577
					local checkpointIds = {} -- 578
					if __TS__ArrayIsArray(fileRow.checkpointIds) then -- 578
						do -- 578
							local j = 0 -- 580
							while j < #fileRow.checkpointIds do -- 580
								local checkpointId = type(fileRow.checkpointIds[j + 1]) == "number" and fileRow.checkpointIds[j + 1] or 0 -- 581
								if checkpointId > 0 then -- 581
									checkpointIds[#checkpointIds + 1] = checkpointId -- 582
								end -- 582
								j = j + 1 -- 580
							end -- 580
						end -- 580
					end -- 580
					local op = toStr(fileRow.op) -- 585
					files[#files + 1] = { -- 586
						path = path, -- 587
						op = (op == "create" or op == "delete" or op == "write") and op or "write", -- 588
						checkpointCount = type(fileRow.checkpointCount) == "number" and fileRow.checkpointCount or #checkpointIds, -- 589
						checkpointIds = checkpointIds -- 590
					} -- 590
				end -- 590
				::__continue87:: -- 590
				i = i + 1 -- 572
			end -- 572
		end -- 572
	end -- 572
	return { -- 594
		success = true, -- 595
		taskId = taskId, -- 596
		checkpointCount = type(row.checkpointCount) == "number" and row.checkpointCount or 0, -- 597
		filesChanged = type(row.filesChanged) == "number" and row.filesChanged or #files, -- 598
		files = files, -- 599
		latestCheckpointId = type(row.latestCheckpointId) == "number" and row.latestCheckpointId or nil, -- 600
		latestCheckpointSeq = type(row.latestCheckpointSeq) == "number" and row.latestCheckpointSeq or nil -- 601
	} -- 601
end -- 601
function decodeHandoffEvidence(value) -- 605
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 605
		return nil -- 606
	end -- 606
	local row = value -- 607
	local modifiedFiles = __TS__ArrayIsArray(row.modifiedFiles) and __TS__ArrayMap( -- 608
		__TS__ArrayFilter( -- 609
			row.modifiedFiles, -- 609
			function(____, item) return type(item) == "string" end -- 609
		), -- 609
		function(____, item) return sanitizeUTF8(item) end -- 609
	) or ({}) -- 609
	local lastBuild = nil -- 611
	if row.lastBuild and not __TS__ArrayIsArray(row.lastBuild) and type(row.lastBuild) == "table" then -- 611
		local build = row.lastBuild -- 613
		lastBuild = { -- 614
			result = build.result == "passed" and "passed" or "failed", -- 615
			path = sanitizeUTF8(toStr(build.path)), -- 616
			evidence = takeUtf8Head( -- 617
				sanitizeUTF8(toStr(build.evidence)), -- 617
				600 -- 617
			) -- 617
		} -- 617
	end -- 617
	local commands = {} -- 620
	if __TS__ArrayIsArray(row.commands) then -- 620
		do -- 620
			local i = 0 -- 622
			while i < #row.commands and #commands < 8 do -- 622
				do -- 622
					local raw = row.commands[i + 1] -- 623
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 623
						goto __continue101 -- 624
					end -- 624
					local item = raw -- 625
					commands[#commands + 1] = { -- 626
						mode = sanitizeUTF8(toStr(item.mode)), -- 627
						command = takeUtf8Head( -- 628
							sanitizeUTF8(toStr(item.command)), -- 628
							600 -- 628
						), -- 628
						result = item.result == "passed" and "passed" or "failed", -- 629
						evidence = takeUtf8Head( -- 630
							sanitizeUTF8(toStr(item.evidence)), -- 630
							600 -- 630
						) -- 630
					} -- 630
				end -- 630
				::__continue101:: -- 630
				i = i + 1 -- 622
			end -- 622
		end -- 622
	end -- 622
	local authoritativeSources = {} -- 634
	if __TS__ArrayIsArray(row.authoritativeSources) then -- 634
		do -- 634
			local i = 0 -- 636
			while i < #row.authoritativeSources and #authoritativeSources < 8 do -- 636
				do -- 636
					local raw = row.authoritativeSources[i + 1] -- 637
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 637
						goto __continue105 -- 638
					end -- 638
					local item = raw -- 639
					authoritativeSources[#authoritativeSources + 1] = { -- 640
						tool = "search_dora_doc", -- 641
						query = takeUtf8Head( -- 642
							sanitizeUTF8(toStr(item.query)), -- 642
							300 -- 642
						), -- 642
						source = sanitizeUTF8(toStr(item.source)), -- 643
						result = item.result == "passed" and "passed" or "failed" -- 644
					} -- 644
				end -- 644
				::__continue105:: -- 644
				i = i + 1 -- 636
			end -- 636
		end -- 636
	end -- 636
	return {modifiedFiles = modifiedFiles, lastBuild = lastBuild, commands = commands, authoritativeSources = authoritativeSources} -- 648
end -- 648
function takeUtf8Head(text, maxChars) -- 651
	if maxChars <= 0 or text == "" then -- 651
		return "" -- 652
	end -- 652
	local nextPos = utf8.offset(text, maxChars + 1) -- 653
	if nextPos == nil then -- 653
		return text -- 654
	end -- 654
	return string.sub(text, 1, nextPos - 1) -- 655
end -- 655
function normalizeMemoryEntryEvidence(value) -- 658
	local evidence = {} -- 659
	if not __TS__ArrayIsArray(value) then -- 659
		return evidence -- 660
	end -- 660
	do -- 660
		local i = 0 -- 661
		while i < #value and #evidence < SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS do -- 661
			do -- 661
				local item = __TS__StringTrim(sanitizeUTF8(toStr(value[i + 1]))) -- 662
				if item == "" then -- 662
					goto __continue113 -- 663
				end -- 663
				if __TS__ArrayIndexOf(evidence, item) < 0 then -- 663
					evidence[#evidence + 1] = item -- 665
				end -- 665
			end -- 665
			::__continue113:: -- 665
			i = i + 1 -- 661
		end -- 661
	end -- 661
	return evidence -- 668
end -- 668
function decodeSubAgentMemoryEntry(value) -- 671
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 671
		return nil -- 672
	end -- 672
	local row = value -- 673
	local sourceSessionId = type(row.sourceSessionId) == "number" and row.sourceSessionId or 0 -- 674
	local sourceTaskId = type(row.sourceTaskId) == "number" and row.sourceTaskId or 0 -- 675
	local content = takeUtf8Head( -- 676
		__TS__StringTrim(sanitizeUTF8(toStr(row.content))), -- 676
		SUB_AGENT_MEMORY_ENTRY_MAX_CHARS -- 676
	) -- 676
	if sourceSessionId <= 0 or sourceTaskId <= 0 or content == "" then -- 676
		return nil -- 677
	end -- 677
	return { -- 678
		sourceSessionId = sourceSessionId, -- 679
		sourceTaskId = sourceTaskId, -- 680
		content = content, -- 681
		evidence = normalizeMemoryEntryEvidence(row.evidence), -- 682
		createdAt = __TS__StringTrim(sanitizeUTF8(toStr(row.createdAt))) -- 683
	} -- 683
end -- 683
function getTaskChangeSetSummary(taskId) -- 687
	local summary = Tools.summarizeTaskChangeSet(taskId) -- 688
	return summary.success and summary or nil -- 689
end -- 689
function summarizeHandoffResult(result) -- 692
	local candidates = {result.output, result.message, result.state, result.phase} -- 693
	do -- 693
		local i = 0 -- 694
		while i < #candidates do -- 694
			local text = __TS__StringTrim(sanitizeUTF8(toStr(candidates[i + 1]))) -- 695
			if text ~= "" then -- 695
				return takeUtf8Head(text, 600) -- 696
			end -- 696
			i = i + 1 -- 694
		end -- 694
	end -- 694
	local messages = result.messages -- 698
	if __TS__ArrayIsArray(messages) and #messages > 0 then -- 698
		local parts = {} -- 700
		do -- 700
			local i = 0 -- 701
			while i < #messages and #parts < 4 do -- 701
				do -- 701
					local row = messages[i + 1] -- 702
					if not row or type(row) ~= "table" then -- 702
						goto __continue126 -- 703
					end -- 703
					local item = row -- 704
					local ____sanitizeUTF8_33 = sanitizeUTF8 -- 705
					local ____toStr_32 = toStr -- 705
					local ____item_message_30 = item.message -- 705
					if ____item_message_30 == nil then -- 705
						____item_message_30 = item.error -- 705
					end -- 705
					local ____item_message_30_31 = ____item_message_30 -- 705
					if ____item_message_30_31 == nil then -- 705
						____item_message_30_31 = item.file -- 705
					end -- 705
					local text = __TS__StringTrim(____sanitizeUTF8_33(____toStr_32(____item_message_30_31))) -- 705
					if text ~= "" then -- 705
						parts[#parts + 1] = text -- 706
					end -- 706
				end -- 706
				::__continue126:: -- 706
				i = i + 1 -- 701
			end -- 701
		end -- 701
		if #parts > 0 then -- 701
			return takeUtf8Head( -- 708
				table.concat(parts, "; "), -- 708
				600 -- 708
			) -- 708
		end -- 708
	end -- 708
	return result.success == true and "tool result success=true" or "tool result success=false" -- 710
end -- 710
function getTaskHandoffEvidence(taskId, changeSet) -- 713
	local ____opt_34 = changeSet -- 713
	local evidence = { -- 714
		modifiedFiles = ____opt_34 and __TS__ArrayMap( -- 715
			changeSet and changeSet.files, -- 715
			function(____, item) return item.path end -- 715
		) or ({}), -- 715
		commands = {}, -- 716
		authoritativeSources = {} -- 717
	} -- 717
	local rows = queryRows(("SELECT tool, status, params_json, result_json FROM " .. TABLE_STEP) .. "\n\t\tWHERE task_id = ? AND tool IN (?, ?, ?) ORDER BY step ASC", {taskId, "build", "execute_command", "search_dora_doc"}) or ({}) -- 719
	do -- 719
		local i = 0 -- 724
		while i < #rows do -- 724
			local tool = toStr(rows[i + 1][1]) -- 725
			local status = toStr(rows[i + 1][2]) -- 726
			local params = decodeJsonObject(toStr(rows[i + 1][3])) or ({}) -- 727
			local result = decodeJsonObject(toStr(rows[i + 1][4])) or ({}) -- 728
			local passed = status == "DONE" and result.success == true -- 729
			if tool == "build" then -- 729
				evidence.lastBuild = { -- 731
					result = passed and "passed" or "failed", -- 732
					path = __TS__StringTrim(sanitizeUTF8(toStr(params.path))), -- 733
					evidence = summarizeHandoffResult(result) -- 734
				} -- 734
			elseif tool == "execute_command" and #evidence.commands < 8 then -- 734
				local mode = __TS__StringTrim(sanitizeUTF8(toStr(params.mode))) -- 737
				local command = mode == "git" and toStr(params.command) or toStr(params.code) -- 738
				local ____evidence_commands_38 = evidence.commands -- 738
				____evidence_commands_38[#____evidence_commands_38 + 1] = { -- 739
					mode = mode, -- 740
					command = takeUtf8Head( -- 741
						__TS__StringTrim(sanitizeUTF8(command)), -- 741
						600 -- 741
					), -- 741
					result = passed and "passed" or "failed", -- 742
					evidence = summarizeHandoffResult(result) -- 743
				} -- 743
			elseif tool == "search_dora_doc" and #evidence.authoritativeSources < 8 then -- 743
				local ____evidence_authoritativeSources_39 = evidence.authoritativeSources -- 743
				____evidence_authoritativeSources_39[#____evidence_authoritativeSources_39 + 1] = { -- 746
					tool = "search_dora_doc", -- 747
					query = takeUtf8Head( -- 748
						__TS__StringTrim(sanitizeUTF8(toStr(params.pattern))), -- 748
						300 -- 748
					), -- 748
					source = __TS__StringTrim(sanitizeUTF8(toStr(params.docType or "dora-api"))), -- 749
					result = passed and "passed" or "failed" -- 750
				} -- 750
			end -- 750
			i = i + 1 -- 724
		end -- 724
	end -- 724
	return evidence -- 754
end -- 754
function reconcileCompletionWithHandoffEvidence(completion, evidence) -- 757
	local lastBuild = evidence.lastBuild -- 761
	if not lastBuild or lastBuild.result ~= "failed" then -- 761
		return completion -- 762
	end -- 762
	local validation = __TS__ArraySlice(completion.validation) -- 763
	local foundBuild = false -- 764
	do -- 764
		local i = 0 -- 765
		while i < #validation do -- 765
			do -- 765
				if validation[i + 1].kind ~= "build" then -- 765
					goto __continue140 -- 766
				end -- 766
				foundBuild = true -- 767
				validation[i + 1] = {kind = "build", result = "failed", evidence = {lastBuild.evidence}} -- 768
			end -- 768
			::__continue140:: -- 768
			i = i + 1 -- 765
		end -- 765
	end -- 765
	if not foundBuild then -- 765
		validation[#validation + 1] = {kind = "build", result = "failed", evidence = {lastBuild.evidence}} -- 775
	end -- 775
	local knownIssues = __TS__ArraySlice(completion.knownIssues) -- 777
	local issue = (("Latest recorded build failed" .. (lastBuild.path ~= "" and " for " .. lastBuild.path or "")) .. ": ") .. lastBuild.evidence -- 778
	if __TS__ArrayIndexOf(knownIssues, issue) < 0 then -- 778
		knownIssues[#knownIssues + 1] = issue -- 779
	end -- 779
	return __TS__ObjectAssign({}, completion, {outcome = completion.outcome == "completed" and "partial" or completion.outcome, validation = validation, knownIssues = knownIssues}) -- 780
end -- 780
function isValidProjectRoot(path) -- 788
	return path ~= "" and Content:isAbsolutePath(path) and Content:exist(path) and Content:isdir(path) -- 789
end -- 789
function rowToSession(row) -- 792
	return { -- 793
		id = row[1], -- 794
		projectRoot = toStr(row[2]), -- 795
		title = toStr(row[3]), -- 796
		kind = toStr(row[4]) == "sub" and "sub" or "main", -- 797
		rootSessionId = type(row[5]) == "number" and row[5] > 0 and row[5] or row[1], -- 798
		parentSessionId = type(row[6]) == "number" and row[6] > 0 and row[6] or nil, -- 799
		memoryScope = toStr(row[7]) ~= "" and toStr(row[7]) or "main", -- 800
		status = toStr(row[8]), -- 801
		currentTaskId = type(row[9]) == "number" and row[9] > 0 and row[9] or nil, -- 802
		currentTaskStatus = toStr(row[10]), -- 803
		currentTaskFinalizing = type(row[9]) == "number" and row[9] > 0 and finalizingSubSessionTaskIds[row[9]] == true, -- 804
		createdAt = row[11], -- 805
		updatedAt = row[12], -- 806
		metrics = decodeSessionMetrics(toStr(row[13])), -- 807
		workMode = toStr(row[14]) == "plan" and "plan" or "code" -- 808
	} -- 808
end -- 808
function rowToMessage(row) -- 812
	local message = { -- 813
		id = row[1], -- 814
		sessionId = row[2], -- 815
		taskId = type(row[3]) == "number" and row[3] > 0 and row[3] or nil, -- 816
		role = toStr(row[4]), -- 817
		content = toStr(row[5]), -- 818
		createdAt = row[7], -- 819
		updatedAt = row[8] -- 820
	} -- 820
	local displayContent = toStr(row[6]) -- 822
	if displayContent ~= "" then -- 822
		message.displayContent = displayContent -- 823
	end -- 823
	local receipt = queryOne("SELECT delivery,delivered_step FROM agent.AgentSessionInput WHERE message_id=? AND status='delivered'", {message.id}) -- 824
	if (receipt and receipt[1]) == "steer" then -- 824
		message.inputKind = "steer" -- 825
		message.afterStep = type(receipt[2]) == "number" and receipt[2] or 0 -- 825
	end -- 825
	return message -- 826
end -- 826
function rowToStep(row) -- 829
	return { -- 830
		id = row[1], -- 831
		sessionId = row[2], -- 832
		taskId = row[3], -- 833
		step = row[4], -- 834
		tool = toStr(row[5]), -- 835
		status = toStr(row[6]), -- 836
		reason = toStr(row[7]), -- 837
		reasoningContent = toStr(row[8]), -- 838
		params = decodeJsonObject(toStr(row[9])), -- 839
		result = decodeJsonObject(toStr(row[10])), -- 840
		checkpointId = type(row[11]) == "number" and row[11] > 0 and row[11] or nil, -- 841
		checkpointSeq = type(row[12]) == "number" and row[12] > 0 and row[12] or nil, -- 842
		files = decodeJsonFiles(toStr(row[13])), -- 843
		createdAt = row[14], -- 844
		updatedAt = row[15] -- 845
	} -- 845
end -- 845
function getQuestionnairePath(session) -- 849
	local dir = session.memoryScope == "main" and QUESTIONNAIRE_DIR or (".agent/" .. session.memoryScope) .. "/questionnaire" -- 850
	return Path(session.projectRoot, dir, PENDING_QUESTIONNAIRE_FILE) -- 851
end -- 851
function decodeQuestionnaireFile(text) -- 854
	local value = decodeJsonObject(text) -- 855
	if not value then -- 855
		return nil -- 856
	end -- 856
	local schema = value.schema -- 857
	local id = type(value.id) == "number" and value.id or 0 -- 858
	local sessionId = type(value.sessionId) == "number" and value.sessionId or 0 -- 859
	local taskId = type(value.taskId) == "number" and value.taskId or 0 -- 860
	local step = type(value.step) == "number" and value.step or 0 -- 861
	local createdAt = type(value.createdAt) == "number" and value.createdAt or 0 -- 862
	if id <= 0 or sessionId <= 0 or taskId <= 0 or step <= 0 or createdAt <= 0 or not schema or not __TS__ArrayIsArray(schema.questions) then -- 862
		return nil -- 864
	end -- 864
	return { -- 866
		id = id, -- 866
		sessionId = sessionId, -- 866
		taskId = taskId, -- 866
		step = step, -- 866
		status = "PENDING", -- 866
		schema = schema, -- 866
		createdAt = createdAt -- 866
	} -- 866
end -- 866
function getPendingQuestionnaire(sessionId) -- 869
	local session = getSessionItem(sessionId) -- 870
	if not session or session.kind ~= "main" then -- 870
		return nil -- 871
	end -- 871
	local path = getQuestionnairePath(session) -- 872
	if not Content:exist(path) then -- 872
		return nil -- 873
	end -- 873
	local questionnaire = decodeQuestionnaireFile(sanitizeUTF8(Content:load(path))) -- 874
	return (questionnaire and questionnaire.sessionId) == sessionId and questionnaire or nil -- 875
end -- 875
function restorePendingQuestionnaireState(session) -- 878
	local questionnaire = getPendingQuestionnaire(session.id) -- 879
	if not questionnaire then -- 879
		return {session = session} -- 880
	end -- 880
	if session.workMode ~= "plan" or session.status ~= "WAITING_USER" or session.currentTaskId ~= questionnaire.taskId or session.currentTaskStatus ~= "WAITING_USER" then -- 880
		local t = now() -- 887
		DB:exec(("UPDATE " .. TABLE_SESSION) .. "\n\t\t\tSET work_mode = 'plan', status = 'WAITING_USER', current_task_id = ?, current_task_status = 'WAITING_USER', updated_at = ?\n\t\t\tWHERE id = ?", {questionnaire.taskId, t, session.id}) -- 888
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 894
		local restored = getSessionItem(session.id) -- 895
		if restored then -- 895
			session = restored -- 896
		end -- 896
	end -- 896
	return {session = session, questionnaire = questionnaire} -- 898
end -- 898
function savePendingQuestionnaire(session, questionnaire) -- 901
	local dir = Path:getPath(getQuestionnairePath(session)) -- 902
	if not Content:exist(dir) and not Content:mkdir(dir) then -- 902
		return false -- 903
	end -- 903
	local path = getQuestionnairePath(session) -- 904
	local tempPath = path .. ".tmp" -- 905
	local backupPath = path .. ".bak" -- 906
	Content:remove(tempPath) -- 907
	Content:remove(backupPath) -- 908
	if not Content:save( -- 908
		tempPath, -- 909
		encodeJson(questionnaire) -- 909
	) then -- 909
		return false -- 909
	end -- 909
	local hadOriginal = Content:exist(path) -- 910
	if hadOriginal and not Content:move(path, backupPath) then -- 910
		Content:remove(tempPath) -- 912
		return false -- 913
	end -- 913
	if Content:move(tempPath, path) then -- 913
		Content:remove(backupPath) -- 916
		Tools.sendWebIDEFileUpdate( -- 917
			path, -- 917
			true, -- 917
			encodeJson(questionnaire) -- 917
		) -- 917
		return true -- 918
	end -- 918
	Content:remove(tempPath) -- 920
	if hadOriginal and Content:exist(backupPath) then -- 920
		Content:move(backupPath, path) -- 922
	end -- 922
	return false -- 924
end -- 924
function removePendingQuestionnaire(session) -- 927
	local path = getQuestionnairePath(session) -- 928
	if not Content:exist(path) then -- 928
		return true -- 929
	end -- 929
	local questionnaire = decodeQuestionnaireFile(sanitizeUTF8(Content:load(path))) -- 930
	if questionnaire and questionnaire.sessionId ~= session.id then -- 930
		return false -- 931
	end -- 931
	if not Content:remove(path) then -- 931
		return false -- 932
	end -- 932
	Tools.sendWebIDEFileUpdate(path, false, "") -- 933
	return true -- 934
end -- 934
function publishQuestionnaire(request) -- 937
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 937
		local session = getSessionItem(request.sessionId) -- 943
		if not session or session.kind ~= "main" then -- 943
			return ____awaiter_resolve(nil, {success = false, message = "main session not found"}) -- 943
		end -- 943
		local pendingPath = getQuestionnairePath(session) -- 945
		if Content:exist(pendingPath) then -- 945
			return ____awaiter_resolve(nil, {success = false, message = "session already has a pending questionnaire"}) -- 945
		end -- 945
		local questionnaire = { -- 947
			id = request.taskId, -- 948
			sessionId = request.sessionId, -- 949
			taskId = request.taskId, -- 950
			step = request.step, -- 951
			status = "PENDING", -- 952
			schema = request.schema, -- 953
			createdAt = now() -- 954
		} -- 954
		if not savePendingQuestionnaire(session, questionnaire) then -- 954
			return ____awaiter_resolve(nil, {success = false, message = "failed to publish questionnaire file"}) -- 954
		end -- 954
		return ____awaiter_resolve(nil, {success = true, questionnaireId = questionnaire.id}) -- 954
	end) -- 954
end -- 954
function getMessageItem(messageId) -- 962
	local row = queryOne(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n\t\tFROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE id = ?", {messageId}) -- 963
	return row and rowToMessage(row) or nil -- 969
end -- 969
function getStepItem(sessionId, taskId, step) -- 972
	local row = queryOne(("SELECT id, session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at\n\t\tFROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND step = ?", {sessionId, taskId, step}) -- 973
	return row and rowToStep(row) or nil -- 979
end -- 979
function deleteMessageSteps(sessionId, taskId) -- 982
	local rows = queryRows(("SELECT id FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND tool = ?", {sessionId, taskId, "message"}) or ({}) -- 983
	local ids = {} -- 988
	do -- 988
		local i = 0 -- 989
		while i < #rows do -- 989
			local row = rows[i + 1] -- 990
			if type(row[1]) == "number" then -- 990
				ids[#ids + 1] = row[1] -- 992
			end -- 992
			i = i + 1 -- 989
		end -- 989
	end -- 989
	if #ids > 0 then -- 989
		DB:exec(("DELETE FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND task_id = ? AND tool = ?", {sessionId, taskId, "message"}) -- 996
	end -- 996
	return ids -- 1002
end -- 1002
function normalizeDisabledAgentTools(value) -- 1005
	if not __TS__ArrayIsArray(value) then -- 1005
		return {} -- 1006
	end -- 1006
	local tools = {} -- 1007
	do -- 1007
		local i = 0 -- 1008
		while i < #value do -- 1008
			do -- 1008
				local name = value[i + 1] -- 1009
				if name == "edit_file" and __TS__ArrayIndexOf(tools, "write_file") < 0 then -- 1009
					tools[#tools + 1] = "write_file" -- 1010
				end -- 1010
				if name == "delete_file" then -- 1010
					name = "edit_file" -- 1011
				end -- 1011
				if name == "glob_files" then -- 1011
					name = "grep_files" -- 1012
				end -- 1012
				if name == "spawn_sub_agent" or name == "list_sub_agents" then -- 1012
					name = "spawn_agent" -- 1013
				end -- 1013
				if type(name) ~= "string" or not AgentToolRegistry.isKnownToolName(name) then -- 1013
					goto __continue185 -- 1014
				end -- 1014
				if __TS__ArrayIndexOf(tools, name) < 0 then -- 1014
					tools[#tools + 1] = name -- 1015
				end -- 1015
			end -- 1015
			::__continue185:: -- 1015
			i = i + 1 -- 1008
		end -- 1008
	end -- 1008
	return tools -- 1017
end -- 1017
function normalizeWorkMode(value, fallback) -- 1020
	if fallback == nil then -- 1020
		fallback = "code" -- 1020
	end -- 1020
	return value == "plan" and "plan" or (value == "code" and "code" or fallback) -- 1021
end -- 1021
function getSessionRow(sessionId) -- 1024
	return queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE id = ?", {sessionId}) -- 1025
end -- 1025
function getPendingSessionInputs(sessionId) -- 1033
	return __TS__ArrayMap( -- 1036
		__TS__ArrayFilter( -- 1036
			InputInbox.listInputs(sessionId), -- 1036
			function(____, item) return item.status ~= "delivering" end -- 1036
		), -- 1036
		function(____, item) return { -- 1037
			id = item.id, -- 1037
			content = item.content, -- 1037
			delivery = item.delivery, -- 1037
			held = item.held, -- 1037
			status = item.status -- 1037
		} end -- 1037
	) -- 1037
end -- 1037
function getSessionItem(sessionId) -- 1040
	local row = getSessionRow(sessionId) -- 1041
	if not row then -- 1041
		return nil -- 1042
	end -- 1042
	local session = rowToSession(row) -- 1043
	session.pendingInputs = getPendingSessionInputs(session.id) -- 1044
	return session -- 1045
end -- 1045
function getLatestMainSessionByProjectRoot(projectRoot) -- 1054
	if not isValidProjectRoot(projectRoot) then -- 1054
		return nil -- 1055
	end -- 1055
	local row = queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main'\n\t\tORDER BY updated_at DESC, id DESC\n\t\tLIMIT 1", {projectRoot}) -- 1056
	if not row then -- 1056
		return nil -- 1064
	end -- 1064
	local session = rowToSession(row) -- 1065
	session.pendingInputs = getPendingSessionInputs(session.id) -- 1066
	return session -- 1067
end -- 1067
function countRunningSubSessions(rootSessionId) -- 1070
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE root_session_id = ? AND kind = 'sub'\n\t\tORDER BY id ASC", {rootSessionId}) or ({}) -- 1071
	local count = 0 -- 1078
	do -- 1078
		local i = 0 -- 1079
		while i < #rows do -- 1079
			local session = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 1080
			if session.currentTaskStatus == "RUNNING" then -- 1080
				count = count + 1 -- 1082
			end -- 1082
			i = i + 1 -- 1079
		end -- 1079
	end -- 1079
	return count -- 1085
end -- 1085
function deleteSessionRecords(sessionId, preserveArtifacts, recursiveTaskCleanup) -- 1088
	if preserveArtifacts == nil then -- 1088
		preserveArtifacts = false -- 1088
	end -- 1088
	if recursiveTaskCleanup == nil then -- 1088
		recursiveTaskCleanup = true -- 1088
	end -- 1088
	for ____, input in ipairs(InputInbox.listInputs(sessionId, true)) do -- 1089
		__TS__Delete(followup.configs, input.id) -- 1089
	end -- 1089
	__TS__Delete(followup.bindings, sessionId) -- 1090
	__TS__Delete(followup.recovered, sessionId) -- 1091
	streamUpdates:clear(sessionId) -- 1092
	local session = getSessionItem(sessionId) -- 1093
	local taskRows = queryRows(((((("SELECT current_task_id FROM " .. TABLE_SESSION) .. " WHERE id = ? AND current_task_id > 0\n\t\tUNION\n\t\tSELECT task_id FROM ") .. TABLE_STEP) .. " WHERE session_id = ? AND task_id > 0\n\t\tUNION\n\t\tSELECT task_id FROM ") .. TABLE_MESSAGE) .. " WHERE session_id = ? AND task_id > 0", {sessionId, sessionId, sessionId}) or ({}) -- 1094
	local taskIds = {} -- 1102
	do -- 1102
		local i = 0 -- 1103
		while i < #taskRows do -- 1103
			local taskId = type(taskRows[i + 1][1]) == "number" and taskRows[i + 1][1] or 0 -- 1104
			if taskId > 0 and __TS__ArrayIndexOf(taskIds, taskId) < 0 then -- 1104
				taskIds[#taskIds + 1] = taskId -- 1106
				local stopToken = activeStopTokens[taskId] -- 1107
				if stopToken ~= nil then -- 1107
					stopToken.stopped = true -- 1109
					stopToken.reason = "session deleted" -- 1110
				end -- 1110
			end -- 1110
			i = i + 1 -- 1103
		end -- 1103
	end -- 1103
	local children = queryRows( -- 1115
		("SELECT id FROM " .. TABLE_SESSION) .. " WHERE parent_session_id = ? AND kind = 'sub' AND root_session_id = ?", -- 1115
		{ -- 1115
			sessionId, -- 1115
			session and getSessionRootId(session) or sessionId -- 1115
		} -- 1115
	) or ({}) -- 1115
	do -- 1115
		local i = 0 -- 1116
		while i < #children do -- 1116
			local row = children[i + 1] -- 1117
			if type(row[1]) == "number" and row[1] > 0 then -- 1117
				if not deleteSessionRecords(row[1], preserveArtifacts, recursiveTaskCleanup) then -- 1117
					return false -- 1119
				end -- 1119
			end -- 1119
			i = i + 1 -- 1116
		end -- 1116
	end -- 1116
	if not DB:transaction({{"DELETE FROM agent.AgentSessionInput WHERE session_id=?", {{sessionId}}}, {("DELETE FROM " .. TABLE_STEP) .. " WHERE session_id = ?", {{sessionId}}}, {("DELETE FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ?", {{sessionId}}}, {("DELETE FROM " .. TABLE_SESSION) .. " WHERE id = ?", {{sessionId}}}}) then -- 1116
		return false -- 1127
	end -- 1127
	if session and session.kind == "main" then -- 1127
		removePendingQuestionnaire(session) -- 1129
	end -- 1129
	if not preserveArtifacts and session and session.kind == "sub" and session.memoryScope ~= "" then -- 1129
		if Content:remove(Path(session.projectRoot, ".agent", session.memoryScope)) then -- 1129
			Tools.sendWebIDERefreshTree() -- 1133
		end -- 1133
	end -- 1133
	do -- 1133
		local i = 0 -- 1136
		while i < #taskIds do -- 1136
			cleanupTaskHeavyData(taskIds[i + 1], recursiveTaskCleanup) -- 1137
			i = i + 1 -- 1136
		end -- 1136
	end -- 1136
	return true -- 1139
end -- 1139
function getSessionRootId(session) -- 1142
	return session.rootSessionId > 0 and session.rootSessionId or session.id -- 1143
end -- 1143
function getRootSessionItem(sessionId) -- 1146
	local session = getSessionItem(sessionId) -- 1147
	if not session then -- 1147
		return nil -- 1148
	end -- 1148
	return getSessionItem(getSessionRootId(session)) or session -- 1149
end -- 1149
function listRelatedSessions(sessionId) -- 1152
	local root = getRootSessionItem(sessionId) -- 1153
	if not root then -- 1153
		return {} -- 1154
	end -- 1154
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE id = ? OR root_session_id = ?\n\t\tORDER BY\n\t\t\tCASE kind WHEN 'main' THEN 0 ELSE 1 END ASC,\n\t\t\tid ASC", {root.id, root.id}) or ({}) -- 1155
	return __TS__ArrayMap( -- 1164
		rows, -- 1164
		function(____, row) return normalizeSessionRuntimeState(rowToSession(row)) end -- 1164
	) -- 1164
end -- 1164
function getSessionSpawnInfo(session) -- 1167
	local info = readSpawnInfo(session.projectRoot, session.memoryScope) -- 1168
	if not info then -- 1168
		return nil -- 1169
	end -- 1169
	local ____temp_47 = type(info.sessionId) == "number" and info.sessionId or nil -- 1171
	local ____temp_48 = type(info.rootSessionId) == "number" and info.rootSessionId or nil -- 1172
	local ____temp_49 = type(info.parentSessionId) == "number" and info.parentSessionId or nil -- 1173
	local ____temp_50 = type(info.title) == "string" and sanitizeUTF8(info.title) or nil -- 1174
	local ____temp_51 = type(info.prompt) == "string" and sanitizeUTF8(info.prompt) or "" -- 1175
	local ____temp_52 = type(info.goal) == "string" and sanitizeUTF8(info.goal) or "" -- 1176
	local ____temp_53 = type(info.expectedOutput) == "string" and sanitizeUTF8(info.expectedOutput) or nil -- 1177
	local ____temp_54 = __TS__ArrayIsArray(info.filesHint) and __TS__ArrayMap( -- 1178
		__TS__ArrayFilter( -- 1179
			info.filesHint, -- 1179
			function(____, item) return type(item) == "string" end -- 1179
		), -- 1179
		function(____, item) return sanitizeUTF8(item) end -- 1179
	) or nil -- 1179
	local ____temp_55 = sanitizeUTF8(toStr(info.status)) == "FAILED" and "FAILED" or (sanitizeUTF8(toStr(info.status)) == "STOPPED" and "STOPPED" or (sanitizeUTF8(toStr(info.status)) == "DONE" and "DONE" or (sanitizeUTF8(toStr(info.status)) == "RUNNING" and "RUNNING" or nil))) -- 1181
	local ____temp_45 -- 1184
	if info.success == true then -- 1184
		____temp_45 = true -- 1184
	else -- 1184
		local ____temp_44 -- 1184
		if info.success == false then -- 1184
			____temp_44 = false -- 1184
		else -- 1184
			____temp_44 = nil -- 1184
		end -- 1184
		____temp_45 = ____temp_44 -- 1184
	end -- 1184
	local ____temp_46 -- 1185
	if info.cleared == true then -- 1185
		____temp_46 = true -- 1185
	else -- 1185
		____temp_46 = nil -- 1185
	end -- 1185
	return { -- 1170
		sessionId = ____temp_47, -- 1171
		rootSessionId = ____temp_48, -- 1172
		parentSessionId = ____temp_49, -- 1173
		title = ____temp_50, -- 1174
		prompt = ____temp_51, -- 1175
		goal = ____temp_52, -- 1176
		expectedOutput = ____temp_53, -- 1177
		filesHint = ____temp_54, -- 1178
		status = ____temp_55, -- 1181
		success = ____temp_45, -- 1184
		cleared = ____temp_46, -- 1185
		resultFilePath = type(info.resultFilePath) == "string" and sanitizeUTF8(info.resultFilePath) or nil, -- 1186
		artifactDir = type(info.artifactDir) == "string" and sanitizeUTF8(info.artifactDir) or nil, -- 1187
		sourceTaskId = type(info.sourceTaskId) == "number" and info.sourceTaskId or nil, -- 1188
		changeSet = decodeChangeSetSummary(info.changeSet), -- 1189
		handoffEvidence = decodeHandoffEvidence(info.handoffEvidence), -- 1190
		memoryEntry = decodeSubAgentMemoryEntry(info.memoryEntry), -- 1191
		memoryEntryError = type(info.memoryEntryError) == "string" and sanitizeUTF8(info.memoryEntryError) or nil, -- 1192
		completion = info.completion and not __TS__ArrayIsArray(info.completion) and type(info.completion) == "table" and normalizeAgentCompletionReport(info.completion) or nil, -- 1193
		createdAt = type(info.createdAt) == "string" and sanitizeUTF8(info.createdAt) or nil, -- 1196
		finishedAt = type(info.finishedAt) == "string" and sanitizeUTF8(info.finishedAt) or nil, -- 1197
		createdAtTs = type(info.createdAtTs) == "number" and info.createdAtTs or nil, -- 1198
		finishedAtTs = type(info.finishedAtTs) == "number" and info.finishedAtTs or nil -- 1199
	} -- 1199
end -- 1199
function ensureDirRecursive(dir) -- 1216
	if dir == "" then -- 1216
		return false -- 1217
	end -- 1217
	if Content:exist(dir) then -- 1217
		return Content:isdir(dir) -- 1218
	end -- 1218
	local parent = Path:getPath(dir) -- 1219
	if parent ~= "" and parent ~= dir and not Content:exist(parent) then -- 1219
		if not ensureDirRecursive(parent) then -- 1219
			return false -- 1222
		end -- 1222
	end -- 1222
	return Content:mkdir(dir) -- 1225
end -- 1225
function writeSpawnInfo(projectRoot, memoryScope, value) -- 1228
	local dir = Path(projectRoot, ".agent", memoryScope) -- 1229
	if not Content:exist(dir) then -- 1229
		ensureDirRecursive(dir) -- 1231
	end -- 1231
	local path = Path(dir, SPAWN_INFO_FILE) -- 1233
	local text = safeJsonEncode(value) -- 1234
	if not text then -- 1234
		return false -- 1235
	end -- 1235
	local content = text .. "\n" -- 1236
	if not Content:save(path, content) then -- 1236
		return false -- 1238
	end -- 1238
	Tools.sendWebIDEFileUpdate(path, true, content) -- 1240
	return true -- 1241
end -- 1241
function readSpawnInfo(projectRoot, memoryScope) -- 1244
	local path = Path(projectRoot, ".agent", memoryScope, SPAWN_INFO_FILE) -- 1245
	if not Content:exist(path) then -- 1245
		return nil -- 1246
	end -- 1246
	local text = Content:load(path) -- 1247
	if type(text) ~= "string" or __TS__StringTrim(text) == "" then -- 1247
		return nil -- 1248
	end -- 1248
	local value = safeJsonDecode(text) -- 1249
	if value and not __TS__ArrayIsArray(value) and type(value) == "table" then -- 1249
		return value -- 1251
	end -- 1251
	return nil -- 1253
end -- 1253
function getArtifactRelativeDir(memoryScope) -- 1256
	return Path(".agent", memoryScope) -- 1257
end -- 1257
function getArtifactDir(projectRoot, memoryScope) -- 1260
	return Path( -- 1261
		projectRoot, -- 1261
		getArtifactRelativeDir(memoryScope) -- 1261
	) -- 1261
end -- 1261
function readSubAgentResultSummary(projectRoot, resultFilePath) -- 1264
	if resultFilePath == "" then -- 1264
		return "" -- 1265
	end -- 1265
	local path = Path(projectRoot, resultFilePath) -- 1266
	if not Content:exist(path) then -- 1266
		return "" -- 1267
	end -- 1267
	local text = sanitizeUTF8(Content:load(path)) -- 1268
	if __TS__StringTrim(text) == "" then -- 1268
		return "" -- 1269
	end -- 1269
	local marker = "\n## Summary\n" -- 1270
	local start = string.find(text, marker, 1, true) -- 1271
	if start ~= nil then -- 1271
		return __TS__StringTrim(string.sub(text, start + #marker)) -- 1273
	end -- 1273
	return __TS__StringTrim(text) -- 1275
end -- 1275
function buildStructuredSubAgentMemoryEntry(record) -- 1278
	local hasPassedValidation = false -- 1279
	do -- 1279
		local i = 0 -- 1280
		while i < #record.completion.validation do -- 1280
			local result = record.completion.validation[i + 1].result -- 1281
			if result == "failed" then -- 1281
				return nil -- 1286
			end -- 1286
			if result == "passed" then -- 1286
				hasPassedValidation = true -- 1288
			end -- 1288
			i = i + 1 -- 1280
		end -- 1280
	end -- 1280
	if not hasPassedValidation then -- 1280
		return nil -- 1291
	end -- 1291
	local candidates = record.completion.learningCandidates -- 1292
	local claims = {} -- 1293
	local evidence = {} -- 1294
	do -- 1294
		local i = 0 -- 1295
		while i < #candidates do -- 1295
			do -- 1295
				local candidate = candidates[i + 1] -- 1296
				if candidate.confidence ~= "observed" or #candidate.evidence == 0 then -- 1296
					goto __continue267 -- 1297
				end -- 1297
				claims[#claims + 1] = (("[" .. candidate.scope) .. "] ") .. candidate.claim -- 1298
				do -- 1298
					local j = 0 -- 1299
					while j < #candidate.evidence and #evidence < SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS do -- 1299
						local item = candidate.evidence[j + 1] -- 1300
						if __TS__ArrayIndexOf(evidence, item) < 0 then -- 1300
							evidence[#evidence + 1] = item -- 1301
						end -- 1301
						j = j + 1 -- 1299
					end -- 1299
				end -- 1299
			end -- 1299
			::__continue267:: -- 1299
			i = i + 1 -- 1295
		end -- 1295
	end -- 1295
	local content = takeUtf8Head( -- 1304
		table.concat(claims, "\n"), -- 1304
		SUB_AGENT_MEMORY_ENTRY_MAX_CHARS -- 1304
	) -- 1304
	if content == "" then -- 1304
		return nil -- 1305
	end -- 1305
	return { -- 1306
		sourceSessionId = record.sessionId, -- 1307
		sourceTaskId = record.sourceTaskId, -- 1308
		content = content, -- 1309
		evidence = evidence, -- 1310
		createdAt = record.finishedAt -- 1311
	} -- 1311
end -- 1311
function containsNormalizedText(text, query) -- 1315
	local normalizedText = string.lower(sanitizeUTF8(text or "")) -- 1316
	local normalizedQuery = string.lower(sanitizeUTF8(query or "")) -- 1317
	if normalizedQuery == "" then -- 1317
		return true -- 1318
	end -- 1318
	return ({string.find(normalizedText, normalizedQuery, 1, true)}) ~= nil -- 1319
end -- 1319
function getSubAgentDisplayKey(item) -- 1322
	local goal = string.lower(__TS__StringTrim(sanitizeUTF8(item.goal or ""))) -- 1328
	local title = string.lower(__TS__StringTrim(sanitizeUTF8(item.title or ""))) -- 1329
	local label = goal ~= "" and goal or title -- 1330
	return (((tostring(item.rootSessionId) .. ":") .. tostring(item.parentSessionId or 0)) .. ":") .. label -- 1331
end -- 1331
function writeSubAgentResultFile(session, record, resultText) -- 1334
	local dir = getArtifactDir(session.projectRoot, session.memoryScope) -- 1335
	if not Content:exist(dir) then -- 1335
		ensureDirRecursive(dir) -- 1337
	end -- 1337
	local ____array_64 = __TS__SparseArrayNew( -- 1337
		"# " .. (record.title ~= "" and record.title or "Sub Agent " .. tostring(record.sessionId)), -- 1340
		"- Status: " .. record.status, -- 1341
		"- Success: " .. (record.success and "true" or "false"), -- 1342
		"- Outcome: " .. record.completion.outcome, -- 1343
		"- Session ID: " .. tostring(record.sessionId), -- 1344
		"- Source Task ID: " .. tostring(record.sourceTaskId), -- 1345
		"- Goal: " .. record.goal, -- 1346
		table.unpack(record.expectedOutput and record.expectedOutput ~= "" and ({"- Expected Output: " .. record.expectedOutput}) or ({})) -- 1347
	) -- 1347
	__TS__SparseArrayPush( -- 1347
		____array_64, -- 1347
		table.unpack(record.filesHint and #record.filesHint > 0 and ({"- Files Hint: " .. table.concat(record.filesHint, ", ")}) or ({})) -- 1348
	) -- 1348
	__TS__SparseArrayPush( -- 1348
		____array_64, -- 1348
		"- Finished At: " .. record.finishedAt, -- 1349
		"", -- 1350
		"## Validation", -- 1351
		table.unpack(#record.completion.validation > 0 and __TS__ArrayMap( -- 1352
			record.completion.validation, -- 1353
			function(____, item) return ((("- " .. item.kind) .. ": ") .. item.result) .. (#item.evidence > 0 and (" (" .. table.concat(item.evidence, "; ")) .. ")" or "") end -- 1353
		) or ({"- Not reported"})) -- 1353
	) -- 1353
	__TS__SparseArrayPush(____array_64, "", "## Recorded Evidence") -- 1353
	local ____opt_56 = record.handoffEvidence -- 1353
	__TS__SparseArrayPush( -- 1353
		____array_64, -- 1353
		table.unpack(____opt_56 and #____opt_56.modifiedFiles and __TS__ArrayMap( -- 1357
			record.handoffEvidence.modifiedFiles, -- 1358
			function(____, item) return "- modified: " .. item end -- 1358
		) or ({"- modified: none recorded"})) -- 1358
	) -- 1358
	local ____opt_58 = record.handoffEvidence -- 1358
	__TS__SparseArrayPush( -- 1358
		____array_64, -- 1358
		table.unpack(____opt_58 and ____opt_58.lastBuild and ({((((("- last build: " .. record.handoffEvidence.lastBuild.result) .. " path=") .. (record.handoffEvidence.lastBuild.path ~= "" and record.handoffEvidence.lastBuild.path or ".")) .. " (") .. record.handoffEvidence.lastBuild.evidence) .. ")"}) or ({"- last build: not run"})) -- 1360
	) -- 1360
	local ____opt_60 = record.handoffEvidence -- 1360
	__TS__SparseArrayPush( -- 1360
		____array_64, -- 1360
		table.unpack(__TS__ArrayMap( -- 1363
			____opt_60 and ____opt_60.commands or ({}), -- 1363
			function(____, item) return ((((((("- command: " .. item.result) .. " mode=") .. item.mode) .. " ") .. item.command) .. " (") .. item.evidence) .. ")" end -- 1363
		)) -- 1363
	) -- 1363
	local ____opt_62 = record.handoffEvidence -- 1363
	__TS__SparseArrayPush( -- 1363
		____array_64, -- 1363
		table.unpack(__TS__ArrayMap( -- 1364
			____opt_62 and ____opt_62.authoritativeSources or ({}), -- 1364
			function(____, item) return (((("- authoritative source: " .. item.result) .. " ") .. item.source) .. " query=") .. item.query end -- 1364
		)) -- 1364
	) -- 1364
	__TS__SparseArrayPush( -- 1364
		____array_64, -- 1364
		"", -- 1365
		"## Known Issues", -- 1366
		table.unpack(#record.completion.knownIssues > 0 and __TS__ArrayMap( -- 1367
			record.completion.knownIssues, -- 1367
			function(____, item) return "- " .. item end -- 1367
		) or ({"- None reported"})) -- 1367
	) -- 1367
	__TS__SparseArrayPush( -- 1367
		____array_64, -- 1367
		"", -- 1368
		"## Assumptions", -- 1369
		table.unpack(#record.completion.assumptions > 0 and __TS__ArrayMap( -- 1370
			record.completion.assumptions, -- 1370
			function(____, item) return "- " .. item end -- 1370
		) or ({"- None reported"})) -- 1370
	) -- 1370
	__TS__SparseArrayPush(____array_64, "", "## Summary", resultText ~= "" and resultText or "(empty)") -- 1370
	local lines = {__TS__SparseArraySpread(____array_64)} -- 1339
	local path = Path(session.projectRoot, record.resultFilePath) -- 1375
	local content = table.concat(lines, "\n") .. "\n" -- 1376
	if not Content:save(path, content) then -- 1376
		return false -- 1378
	end -- 1378
	Tools.sendWebIDEFileUpdate(path, true, content) -- 1380
	return true -- 1381
end -- 1381
function listSubAgentResultRecords(projectRoot, rootSessionId) -- 1384
	local dir = Path(projectRoot, ".agent", "subagents") -- 1385
	if not Content:exist(dir) or not Content:isdir(dir) then -- 1385
		return {} -- 1386
	end -- 1386
	local items = {} -- 1387
	for ____, rawPath in ipairs(Content:getDirs(dir)) do -- 1388
		do -- 1388
			local path = Content:isAbsolutePath(rawPath) and rawPath or Path(dir, rawPath) -- 1389
			if not Content:exist(path) or not Content:isdir(path) then -- 1389
				goto __continue287 -- 1390
			end -- 1390
			local info = readSpawnInfo( -- 1391
				projectRoot, -- 1391
				Path( -- 1391
					"subagents", -- 1391
					Path:getFilename(path) -- 1391
				) -- 1391
			) -- 1391
			if not info then -- 1391
				goto __continue287 -- 1392
			end -- 1392
			local sessionId = tonumber(info.sessionId) -- 1393
			local infoRootSessionId = tonumber(info.rootSessionId) -- 1394
			local sourceTaskId = tonumber(info.sourceTaskId) -- 1395
			local status = sanitizeUTF8(toStr(info.status)) -- 1396
			if not (sessionId and sessionId > 0) or not (infoRootSessionId and infoRootSessionId > 0) or infoRootSessionId ~= rootSessionId then -- 1396
				goto __continue287 -- 1397
			end -- 1397
			if status ~= "DONE" and status ~= "FAILED" and status ~= "STOPPED" then -- 1397
				goto __continue287 -- 1398
			end -- 1398
			local artifactDir = sanitizeUTF8(toStr(info.artifactDir)) -- 1399
			items[#items + 1] = { -- 1400
				sessionId = sessionId, -- 1401
				rootSessionId = infoRootSessionId, -- 1402
				parentSessionId = tonumber(info.parentSessionId) or nil, -- 1403
				title = sanitizeUTF8(toStr(info.title)), -- 1404
				prompt = sanitizeUTF8(toStr(info.prompt)), -- 1405
				goal = sanitizeUTF8(toStr(info.goal)), -- 1406
				expectedOutput = sanitizeUTF8(toStr(info.expectedOutput)), -- 1407
				filesHint = __TS__ArrayIsArray(info.filesHint) and __TS__ArrayMap( -- 1408
					__TS__ArrayFilter( -- 1409
						info.filesHint, -- 1409
						function(____, item) return type(item) == "string" end -- 1409
					), -- 1409
					function(____, item) return sanitizeUTF8(item) end -- 1409
				) or ({}), -- 1409
				status = status == "FAILED" and "FAILED" or (status == "STOPPED" and "STOPPED" or "DONE"), -- 1411
				success = info.success == true, -- 1412
				cleared = info.cleared == true, -- 1413
				resultFilePath = sanitizeUTF8(toStr(info.resultFilePath)), -- 1414
				artifactDir = artifactDir ~= "" and artifactDir or getArtifactRelativeDir(Path( -- 1415
					"subagents", -- 1415
					Path:getFilename(path) -- 1415
				)), -- 1415
				sourceTaskId = sourceTaskId or 0, -- 1416
				changeSet = decodeChangeSetSummary(info.changeSet), -- 1417
				handoffEvidence = decodeHandoffEvidence(info.handoffEvidence), -- 1418
				memoryEntry = decodeSubAgentMemoryEntry(info.memoryEntry), -- 1419
				memoryEntryError = sanitizeUTF8(toStr(info.memoryEntryError)), -- 1420
				completion = normalizeAgentCompletionReport(info.completion), -- 1421
				createdAt = sanitizeUTF8(toStr(info.createdAt)), -- 1422
				finishedAt = sanitizeUTF8(toStr(info.finishedAt)), -- 1423
				createdAtTs = tonumber(info.createdAtTs) or 0, -- 1424
				finishedAtTs = tonumber(info.finishedAtTs) or 0 -- 1425
			} -- 1425
		end -- 1425
		::__continue287:: -- 1425
	end -- 1425
	__TS__ArraySort( -- 1428
		items, -- 1428
		function(____, a, b) return a.finishedAtTs > b.finishedAtTs and -1 or (a.finishedAtTs < b.finishedAtTs and 1 or 0) end -- 1428
	) -- 1428
	return items -- 1429
end -- 1429
function normalizePromptText(prompt) -- 1593
	return __TS__StringTrim(truncateAgentUserPrompt(prompt or "")) -- 1594
end -- 1594
function normalizePromptTextSafe(prompt) -- 1597
	if type(prompt) == "string" then -- 1597
		local normalized = normalizePromptText(prompt) -- 1599
		if normalized ~= "" then -- 1599
			return normalized -- 1600
		end -- 1600
		local sanitized = __TS__StringTrim(sanitizeUTF8(prompt)) -- 1601
		if sanitized ~= "" then -- 1601
			return truncateAgentUserPrompt(sanitized) -- 1603
		end -- 1603
		return "" -- 1605
	end -- 1605
	local text = __TS__StringTrim(sanitizeUTF8(toStr(prompt))) -- 1607
	if text == "" then -- 1607
		return "" -- 1608
	end -- 1608
	return truncateAgentUserPrompt(text) -- 1609
end -- 1609
function buildSubAgentPromptFallback(title, expectedOutput, filesHint) -- 1612
	local sections = {} -- 1613
	local normalizedTitle = __TS__StringTrim(sanitizeUTF8(title or "")) -- 1614
	local normalizedExpected = __TS__StringTrim(sanitizeUTF8(expectedOutput or "")) -- 1615
	local normalizedFiles = __TS__ArrayFilter( -- 1616
		__TS__ArrayMap( -- 1616
			__TS__ArrayFilter( -- 1616
				filesHint or ({}), -- 1616
				function(____, item) return type(item) == "string" end -- 1617
			), -- 1617
			function(____, item) return __TS__StringTrim(sanitizeUTF8(item)) end -- 1618
		), -- 1618
		function(____, item) return item ~= "" end -- 1619
	) -- 1619
	if normalizedTitle ~= "" then -- 1619
		sections[#sections + 1] = "Task: " .. normalizedTitle -- 1621
	end -- 1621
	if normalizedExpected ~= "" then -- 1621
		sections[#sections + 1] = "Expected output: " .. normalizedExpected -- 1624
	end -- 1624
	if #normalizedFiles > 0 then -- 1624
		sections[#sections + 1] = "Files hint:\n- " .. table.concat(normalizedFiles, "\n- ") -- 1627
	end -- 1627
	return __TS__StringTrim(table.concat(sections, "\n\n")) -- 1629
end -- 1629
function normalizeSessionRuntimeState(session) -- 1632
	if session.currentTaskId == nil or session.currentTaskStatus ~= "RUNNING" then -- 1632
		return session -- 1634
	end -- 1634
	if activeStopTokens[session.currentTaskId] ~= nil then -- 1634
		return session -- 1637
	end -- 1637
	if activeLocalAgentControls[session.currentTaskId] ~= nil then -- 1637
		return session -- 1640
	end -- 1640
	local pendingToolRows = queryRows(("SELECT id, result_json FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND tool IN (?, ?, ?) AND status IN ('PENDING', 'RUNNING')", { -- 1642
		session.id, -- 1645
		session.currentTaskId, -- 1645
		"fetch_url", -- 1645
		"execute_command", -- 1645
		"analyze_image" -- 1645
	}) or ({}) -- 1645
	if #pendingToolRows > 0 then -- 1645
		local t = now() -- 1648
		do -- 1648
			local i = 0 -- 1649
			while i < #pendingToolRows do -- 1649
				local row = pendingToolRows[i + 1] -- 1650
				local result = decodeJsonObject(toStr(row[2])) or ({}) -- 1651
				result.success = false -- 1652
				result.state = "failed" -- 1653
				result.interrupted = true -- 1654
				result.message = "tool call was interrupted because the program exited before it completed." -- 1655
				DB:exec( -- 1656
					("UPDATE " .. TABLE_STEP) .. " SET status = 'FAILED', result_json = ?, updated_at = ? WHERE id = ?", -- 1656
					{ -- 1658
						encodeJson(result), -- 1658
						t, -- 1658
						row[1] -- 1658
					} -- 1658
				) -- 1658
				i = i + 1 -- 1649
			end -- 1649
		end -- 1649
		Tools.setTaskStatus(session.currentTaskId, "FAILED") -- 1661
		setSessionState(session.id, "FAILED", session.currentTaskId, "FAILED") -- 1662
		return __TS__ObjectAssign({}, session, {status = "FAILED", currentTaskStatus = "FAILED", updatedAt = t}) -- 1663
	end -- 1663
	Tools.setTaskStatus(session.currentTaskId, "STOPPED") -- 1670
	setSessionState(session.id, "STOPPED", session.currentTaskId, "STOPPED") -- 1671
	return __TS__ObjectAssign( -- 1672
		{}, -- 1672
		session, -- 1673
		{ -- 1672
			status = "STOPPED", -- 1674
			currentTaskStatus = "STOPPED", -- 1675
			updatedAt = now() -- 1676
		} -- 1676
	) -- 1676
end -- 1676
function setSessionState(sessionId, status, currentTaskId, currentTaskStatus) -- 1680
	DB:exec( -- 1681
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET status = ?, current_task_id = ?, current_task_status = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1681
		{ -- 1685
			status, -- 1686
			currentTaskId or 0, -- 1687
			currentTaskStatus or status, -- 1688
			now(), -- 1689
			sessionId -- 1690
		} -- 1690
	) -- 1690
end -- 1690
function decodeSessionMetrics(text) -- 1695
	local metrics = decodeJsonObject(text) -- 1696
	local context = metrics and metrics.context -- 1697
	if (context and context.source) == "llm_input_estimate" and type(context.maxTokens) == "number" and context.maxTokens > 0 and type(context.messagesTokens) == "number" then -- 1697
		local usedTokens = context.messagesTokens + (context.optionsTokens or 0) + (context.toolDefinitionsTokens or 0) + (context.structuralOverhead or 0) -- 1700
		return __TS__ObjectAssign( -- 1702
			{}, -- 1702
			metrics, -- 1703
			{context = __TS__ObjectAssign( -- 1702
				{}, -- 1704
				context, -- 1705
				{ -- 1704
					usedTokens = usedTokens, -- 1706
					ratio = math.max( -- 1707
						0, -- 1707
						math.min(1, usedTokens / context.maxTokens) -- 1707
					), -- 1707
					source = "llm_input_only_estimate" -- 1708
				} -- 1708
			)} -- 1708
		) -- 1708
	end -- 1708
	return metrics -- 1712
end -- 1712
function mergeAgentMetrics(current, next) -- 1715
	return __TS__ObjectAssign({}, current or ({}), next) -- 1716
end -- 1716
function updateSessionMetrics(sessionId, metrics) -- 1722
	local session = getSessionItem(sessionId) -- 1723
	if not session then -- 1723
		return nil -- 1724
	end -- 1724
	local merged = mergeAgentMetrics(session.metrics, metrics) -- 1725
	DB:exec( -- 1726
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET metrics_json = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1726
		{ -- 1730
			encodeJson(merged), -- 1731
			now(), -- 1732
			sessionId -- 1733
		} -- 1733
	) -- 1733
	return merged -- 1736
end -- 1736
function clearSessionTokenUsage(sessionId) -- 1739
	local session = getSessionItem(sessionId) -- 1740
	if not session then -- 1740
		return nil -- 1741
	end -- 1741
	local metrics = __TS__ObjectAssign({}, session.metrics or ({})) -- 1742
	__TS__Delete(metrics, "usage") -- 1743
	__TS__Delete(metrics, "visionUsage") -- 1744
	DB:exec( -- 1745
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET metrics_json = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1745
		{ -- 1749
			encodeJson(metrics), -- 1750
			now(), -- 1751
			sessionId -- 1752
		} -- 1752
	) -- 1752
	return metrics -- 1755
end -- 1755
function getInitialTokenUsage(session) -- 1758
	local ____opt_115 = session.metrics -- 1758
	local usage = ____opt_115 and ____opt_115.usage -- 1759
	if not usage or (usage.requestCount or 0) <= 0 then -- 1759
		return nil -- 1760
	end -- 1760
	return { -- 1761
		inputTokens = usage.inputTokens or 0, -- 1762
		outputTokens = usage.outputTokens or 0, -- 1763
		totalTokens = usage.totalTokens, -- 1764
		cachedInputTokens = usage.cachedInputTokens, -- 1765
		cacheMissInputTokens = usage.cacheMissInputTokens, -- 1766
		reasoningOutputTokens = usage.reasoningOutputTokens, -- 1767
		requestCount = usage.requestCount or 0, -- 1768
		cacheReportedRequestCount = usage.cacheReportedRequestCount, -- 1769
		model = usage.model or "", -- 1770
		phase = usage.phase or "", -- 1771
		step = usage.step or 0, -- 1772
		updatedAt = usage.updatedAt or now() -- 1773
	} -- 1773
end -- 1773
function setSessionStateForTaskEvent(sessionId, taskId, status, currentTaskStatus) -- 1777
	if taskId == nil or taskId <= 0 then -- 1777
		setSessionState(sessionId, status, taskId, currentTaskStatus) -- 1779
		return -- 1780
	end -- 1780
	local row = getSessionRow(sessionId) -- 1782
	if not row then -- 1782
		return -- 1783
	end -- 1783
	local session = rowToSession(row) -- 1784
	if session.currentTaskId ~= taskId then -- 1784
		Log( -- 1786
			"Info", -- 1786
			(((("[AgentSession] ignore stale task event session=" .. tostring(sessionId)) .. " eventTask=") .. tostring(taskId)) .. " currentTask=") .. tostring(session.currentTaskId) -- 1786
		) -- 1786
		return -- 1787
	end -- 1787
	setSessionState(sessionId, status, taskId, currentTaskStatus) -- 1789
end -- 1789
function insertMessage(sessionId, role, content, taskId, displayContent) -- 1792
	local t = now() -- 1793
	DB:exec( -- 1794
		("INSERT INTO " .. TABLE_MESSAGE) .. "(session_id, task_id, role, content, display_content, created_at, updated_at)\n\t\tVALUES(?, ?, ?, ?, ?, ?, ?)", -- 1794
		{ -- 1797
			sessionId, -- 1798
			taskId or 0, -- 1799
			role, -- 1800
			sanitizeUTF8(content), -- 1801
			displayContent and sanitizeUTF8(displayContent) or "", -- 1802
			t, -- 1803
			t -- 1804
		} -- 1804
	) -- 1804
	return getLastInsertRowId() -- 1807
end -- 1807
function updateMessage(messageId, content) -- 1810
	DB:exec( -- 1811
		("UPDATE " .. TABLE_MESSAGE) .. " SET content = ?, updated_at = ? WHERE id = ?", -- 1811
		{ -- 1813
			sanitizeUTF8(content), -- 1813
			now(), -- 1813
			messageId -- 1813
		} -- 1813
	) -- 1813
end -- 1813
function updateUserMessageForTask(messageId, content, taskId) -- 1817
	DB:exec( -- 1818
		("UPDATE " .. TABLE_MESSAGE) .. "\n\t\tSET content = ?, task_id = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1818
		{ -- 1822
			sanitizeUTF8(content), -- 1822
			taskId, -- 1822
			now(), -- 1822
			messageId -- 1822
		} -- 1822
	) -- 1822
end -- 1822
function removeContinuableTaskSummary(session) -- 1882
	local taskId = session.currentTaskId -- 1883
	if taskId == nil then -- 1883
		return -- 1884
	end -- 1884
	DB:exec(("DELETE FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ? AND task_id = ? AND role = ?", {session.id, taskId, "assistant"}) -- 1885
end -- 1885
function upsertAssistantMessage(sessionId, taskId, content) -- 1897
	local row = queryOne(("SELECT id FROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND role = ?\n\t\tORDER BY id DESC LIMIT 1", {sessionId, taskId, "assistant"}) -- 1898
	if row and type(row[1]) == "number" then -- 1898
		updateMessage(row[1], content) -- 1905
		return row[1] -- 1906
	end -- 1906
	return insertMessage(sessionId, "assistant", content, taskId) -- 1908
end -- 1908
function upsertStep(sessionId, taskId, step, tool, patch) -- 1911
	local row = queryOne(("SELECT id FROM " .. TABLE_STEP) .. " WHERE session_id = ? AND task_id = ? AND step = ?", {sessionId, taskId, step}) -- 1921
	local reason = sanitizeUTF8(patch.reason or "") -- 1925
	local reasoningContent = sanitizeUTF8(patch.reasoningContent or "") -- 1926
	local paramsJson = patch.params and encodeJson(patch.params) or "" -- 1927
	local resultJson = patch.result and encodeJson(patch.result) or "" -- 1928
	local filesJson = patch.files and encodeJson(patch.files) or "" -- 1929
	local statusPatch = patch.status or "" -- 1930
	local status = patch.status or "PENDING" -- 1931
	if not row then -- 1931
		local t = now() -- 1933
		DB:exec(("INSERT INTO " .. TABLE_STEP) .. "(session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at)\n\t\t\tVALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", { -- 1934
			sessionId, -- 1938
			taskId, -- 1939
			step, -- 1940
			tool, -- 1941
			status, -- 1942
			reason, -- 1943
			reasoningContent, -- 1944
			paramsJson, -- 1945
			resultJson, -- 1946
			patch.checkpointId or 0, -- 1947
			patch.checkpointSeq or 0, -- 1948
			filesJson, -- 1949
			t, -- 1950
			t -- 1951
		}) -- 1951
		return -- 1954
	end -- 1954
	DB:exec( -- 1956
		("UPDATE " .. TABLE_STEP) .. "\n\t\tSET tool = ?, status = CASE WHEN ? = '' THEN status ELSE ? END,\n\t\t\treason = CASE WHEN ? = '' THEN reason ELSE ? END,\n\t\t\treasoning_content = CASE WHEN ? = '' THEN reasoning_content ELSE ? END,\n\t\t\tparams_json = CASE WHEN ? = '' THEN params_json ELSE ? END,\n\t\t\tresult_json = CASE WHEN ? = '' THEN result_json ELSE ? END,\n\t\t\tcheckpoint_id = CASE WHEN ? > 0 THEN ? ELSE checkpoint_id END,\n\t\t\tcheckpoint_seq = CASE WHEN ? > 0 THEN ? ELSE checkpoint_seq END,\n\t\t\tfiles_json = CASE WHEN ? = '' THEN files_json ELSE ? END,\n\t\t\tupdated_at = ?\n\t\tWHERE id = ?", -- 1956
		{ -- 1968
			tool, -- 1969
			statusPatch, -- 1970
			status, -- 1971
			reason, -- 1972
			reason, -- 1973
			reasoningContent, -- 1974
			reasoningContent, -- 1975
			paramsJson, -- 1976
			paramsJson, -- 1977
			resultJson, -- 1978
			resultJson, -- 1979
			patch.checkpointId or 0, -- 1980
			patch.checkpointId or 0, -- 1981
			patch.checkpointSeq or 0, -- 1982
			patch.checkpointSeq or 0, -- 1983
			filesJson, -- 1984
			filesJson, -- 1985
			now(), -- 1986
			row[1] -- 1987
		} -- 1987
	) -- 1987
end -- 1987
function getNextStepNumber(sessionId, taskId) -- 1992
	local row = queryOne(("SELECT MAX(step) FROM " .. TABLE_STEP) .. " WHERE session_id = ? AND task_id = ?", {sessionId, taskId}) -- 1993
	local current = row and type(row[1]) == "number" and row[1] or 0 -- 1997
	return math.max(0, current) + 1 -- 1998
end -- 1998
function appendHandoffSystemStep(sessionId, ownerTaskId, targetTaskId, reason, result, params) -- 2039
	local step = getNextStepNumber(sessionId, ownerTaskId) -- 2047
	local t = now() -- 2048
	local sqls = { -- 2049
		{ -- 2050
			("INSERT INTO " .. TABLE_STEP) .. "(session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at)\n\t\t\tVALUES(?, ?, ?, ?, ?, ?, '', ?, ?, 0, 0, '', ?, ?)", -- 2050
			{{ -- 2053
				sessionId, -- 2054
				ownerTaskId, -- 2055
				step, -- 2056
				"sub_agent_handoff", -- 2057
				"DONE", -- 2058
				sanitizeUTF8(reason), -- 2059
				encodeJson(params), -- 2060
				encodeJson(result), -- 2061
				t, -- 2062
				t -- 2063
			}} -- 2063
		}, -- 2063
		{("INSERT OR IGNORE INTO " .. TABLE_TASK_REFERENCE) .. "(owner_task_id, target_task_id, kind, created_at)\n\t\t\tVALUES(?, ?, 'sub_agent_handoff', ?)", {{ownerTaskId, targetTaskId, t}}} -- 2066
	} -- 2066
	if not DB:transaction(sqls) then -- 2066
		return nil -- 2072
	end -- 2072
	return getStepItem(sessionId, ownerTaskId, step) -- 2073
end -- 2073
function finalizeTaskSteps(sessionId, taskId, finalSteps, finalStatus) -- 2076
	if taskId <= 0 then -- 2076
		return -- 2077
	end -- 2077
	if finalSteps ~= nil and finalSteps >= 0 then -- 2077
		DB:exec(("DELETE FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND task_id = ? AND step > ?", {sessionId, taskId, finalSteps}) -- 2079
	end -- 2079
	if not finalStatus then -- 2079
		return -- 2085
	end -- 2085
	if finalSteps ~= nil and finalSteps >= 0 then -- 2085
		DB:exec( -- 2087
			("UPDATE " .. TABLE_STEP) .. "\n\t\t\tSET status = ?, updated_at = ?\n\t\t\tWHERE session_id = ? AND task_id = ? AND step <= ? AND status IN ('PENDING', 'RUNNING')", -- 2087
			{ -- 2091
				finalStatus, -- 2091
				now(), -- 2091
				sessionId, -- 2091
				taskId, -- 2091
				finalSteps -- 2091
			} -- 2091
		) -- 2091
		return -- 2093
	end -- 2093
	DB:exec( -- 2095
		("UPDATE " .. TABLE_STEP) .. "\n\t\tSET status = ?, updated_at = ?\n\t\tWHERE session_id = ? AND task_id = ? AND status IN ('PENDING', 'RUNNING')", -- 2095
		{ -- 2099
			finalStatus, -- 2099
			now(), -- 2099
			sessionId, -- 2099
			taskId -- 2099
		} -- 2099
	) -- 2099
end -- 2099
function emitAgentSessionPatch(sessionId, patch) -- 2126
	local text = safeJsonEncode(__TS__ObjectAssign({name = "AgentSessionPatch", sessionId = sessionId}, patch)) -- 2127
	if not text then -- 2127
		return -- 2132
	end -- 2132
	local failed = publishSessionPatch(sessionId, text) -- 2133
	if failed > 0 then -- 2133
		Log( -- 2134
			"Warn", -- 2134
			("[AgentSession] " .. tostring(failed)) .. " patch subscribers failed" -- 2134
		) -- 2134
	end -- 2134
	if HttpServer ~= nil and HttpServer.wsConnectionCount > 0 then -- 2134
		emit("AppWS", "Send", text) -- 2135
	end -- 2135
end -- 2135
function emitSessionDeletedPatch(sessionId, rootSessionId, projectRoot) -- 2138
	emitAgentSessionPatch( -- 2139
		sessionId, -- 2139
		{ -- 2139
			sessionDeleted = true, -- 2140
			relatedSessions = listRelatedSessions(rootSessionId) -- 2141
		} -- 2141
	) -- 2141
	local rootSession = getSessionItem(rootSessionId) -- 2143
	if rootSession then -- 2143
		emitAgentSessionPatch( -- 2145
			rootSessionId, -- 2145
			{ -- 2145
				session = rootSession, -- 2146
				relatedSessions = listRelatedSessions(rootSessionId) -- 2147
			} -- 2147
		) -- 2147
	end -- 2147
end -- 2147
function flushPendingSubAgentHandoffs(rootSession) -- 2152
	if rootSession.kind ~= "main" then -- 2152
		return -- 2153
	end -- 2153
	if rootSession.currentTaskStatus == "RUNNING" then -- 2153
		return -- 2155
	end -- 2155
	local items = __TS__ArrayFilter( -- 2157
		handoffs:list(rootSession.projectRoot, rootSession.memoryScope), -- 2157
		function(____, item) return not handoffs:timelinePublished(rootSession, item) end -- 2158
	) -- 2158
	if #items == 0 then -- 2158
		return -- 2159
	end -- 2159
	local ____temp_120 -- 2160
	if rootSession.currentTaskStatus == "DONE" then -- 2160
		____temp_120 = rootSession.currentTaskId -- 2160
	else -- 2160
		____temp_120 = nil -- 2160
	end -- 2160
	local handoffTaskId = ____temp_120 -- 2160
	if handoffTaskId == nil then -- 2160
		local taskRes = Tools.createTask( -- 2162
			("[sub_agent_handoff] " .. tostring(#items)) .. " item(s)", -- 2162
			"code" -- 2162
		) -- 2162
		if not taskRes.success then -- 2162
			Log( -- 2164
				"Warn", -- 2164
				(("[AgentSession] failed to create sub-agent handoff task for root=" .. tostring(rootSession.id)) .. ": ") .. taskRes.message -- 2164
			) -- 2164
			return -- 2165
		end -- 2165
		handoffTaskId = taskRes.taskId -- 2167
		Tools.setTaskStatus(handoffTaskId, "DONE") -- 2168
		if rootSession.currentTaskId == nil then -- 2168
			setSessionState(rootSession.id, "DONE", handoffTaskId, "DONE") -- 2170
			emitAgentSessionPatch( -- 2171
				rootSession.id, -- 2171
				{session = getSessionItem(rootSession.id)} -- 2171
			) -- 2171
		end -- 2171
	end -- 2171
	do -- 2171
		local i = 0 -- 2174
		while i < #items do -- 2174
			local item = items[i + 1] -- 2175
			local step = appendHandoffSystemStep( -- 2176
				rootSession.id, -- 2177
				handoffTaskId, -- 2178
				item.sourceTaskId, -- 2179
				item.message, -- 2180
				{ -- 2181
					sourceSessionId = item.sourceSessionId, -- 2182
					sourceTitle = item.sourceTitle, -- 2183
					sourceTaskId = item.sourceTaskId, -- 2184
					success = item.success == true, -- 2185
					status = item.status, -- 2186
					summary = item.message, -- 2187
					resultFilePath = item.resultFilePath or "", -- 2188
					artifactDir = item.artifactDir or "", -- 2189
					finishedAt = item.finishedAt or "", -- 2190
					changeSet = item.changeSet, -- 2191
					handoffEvidence = item.handoffEvidence, -- 2192
					memoryEntry = item.memoryEntry, -- 2193
					completion = item.completion -- 2194
				}, -- 2194
				{ -- 2196
					sourceSessionId = item.sourceSessionId, -- 2197
					sourceTitle = item.sourceTitle, -- 2198
					sourceTaskId = item.sourceTaskId, -- 2199
					prompt = item.prompt, -- 2200
					goal = item.goal ~= "" and item.goal or item.sourceTitle, -- 2201
					expectedOutput = item.expectedOutput or "", -- 2202
					filesHint = item.filesHint or ({}), -- 2203
					resultFilePath = item.resultFilePath or "", -- 2204
					artifactDir = item.artifactDir or "", -- 2205
					changeSet = item.changeSet, -- 2206
					handoffEvidence = item.handoffEvidence, -- 2207
					memoryEntry = item.memoryEntry, -- 2208
					completion = item.completion -- 2209
				} -- 2209
			) -- 2209
			if step then -- 2209
				emitAgentSessionPatch(rootSession.id, {step = step}) -- 2213
				if not handoffs:mark(rootSession, item.id, "timeline") then -- 2213
					Log("Warn", "[AgentSession] failed to acknowledge sub-agent handoff timeline id=" .. item.id) -- 2215
				end -- 2215
			else -- 2215
				Log( -- 2218
					"Warn", -- 2218
					(("[AgentSession] failed to persist sub-agent handoff reference owner=" .. tostring(handoffTaskId)) .. " target=") .. tostring(item.sourceTaskId) -- 2218
				) -- 2218
			end -- 2218
			i = i + 1 -- 2174
		end -- 2174
	end -- 2174
end -- 2174
function applyEvent(sessionId, event) -- 2231
	if not getSessionItem(sessionId) then -- 2231
		streamUpdates:clear(sessionId) -- 2233
		if (event.type == "task_finished" or event.type == "task_waiting_for_user") and event.taskId ~= nil then -- 2233
			__TS__Delete(activeStopTokens, event.taskId) -- 2235
			__TS__Delete(finalizingSubSessionTaskIds, event.taskId) -- 2236
		end -- 2236
		return -- 2238
	end -- 2238
	repeat -- 2238
		local ____switch422 = event.type -- 2238
		local metrics, startedSession -- 2238
		local ____cond422 = ____switch422 == "task_started" -- 2238
		if ____cond422 then -- 2238
			streamUpdates:clear(sessionId) -- 2242
			setSessionStateForTaskEvent(sessionId, event.taskId, "RUNNING", "RUNNING") -- 2243
			local ____event_resumed_123 -- 2244
			if event.resumed then -- 2244
				local ____opt_121 = getSessionItem(sessionId) -- 2244
				____event_resumed_123 = ____opt_121 and ____opt_121.metrics -- 2245
			else -- 2245
				____event_resumed_123 = clearSessionTokenUsage(sessionId) -- 2246
			end -- 2246
			metrics = ____event_resumed_123 -- 2244
			startedSession = getSessionItem(sessionId) -- 2247
			emitAgentSessionPatch( -- 2248
				sessionId, -- 2248
				{ -- 2248
					session = startedSession, -- 2249
					metrics = metrics, -- 2250
					hasActivePlan = startedSession ~= nil and Content:exist(Path( -- 2251
						startedSession.projectRoot, -- 2252
						AgentRuntimePolicy.getAgentPlanFile(startedSession.memoryScope) -- 2252
					)) and Content:exist(Path( -- 2252
						startedSession.projectRoot, -- 2253
						AgentRuntimePolicy.getAgentProgressFile(startedSession.memoryScope) -- 2253
					)) -- 2253
				} -- 2253
			) -- 2253
			break -- 2255
		end -- 2255
		____cond422 = ____cond422 or ____switch422 == "decision_made" -- 2255
		if ____cond422 then -- 2255
			upsertStep( -- 2257
				sessionId, -- 2257
				event.taskId, -- 2257
				event.step, -- 2257
				event.tool, -- 2257
				{status = "PENDING", reason = event.reason, reasoningContent = event.reasoningContent, params = event.tool == "ask_user" and ({storage = PENDING_QUESTIONNAIRE_FILE}) or event.params} -- 2257
			) -- 2257
			emitAgentSessionPatch( -- 2265
				sessionId, -- 2265
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2265
			) -- 2265
			break -- 2268
		end -- 2268
		____cond422 = ____cond422 or ____switch422 == "tool_started" -- 2268
		if ____cond422 then -- 2268
			upsertStep( -- 2270
				sessionId, -- 2270
				event.taskId, -- 2270
				event.step, -- 2270
				event.tool, -- 2270
				{status = "RUNNING"} -- 2270
			) -- 2270
			emitAgentSessionPatch( -- 2273
				sessionId, -- 2273
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2273
			) -- 2273
			break -- 2276
		end -- 2276
		____cond422 = ____cond422 or ____switch422 == "tool_finished" -- 2276
		if ____cond422 then -- 2276
			do -- 2276
				upsertStep( -- 2278
					sessionId, -- 2278
					event.taskId, -- 2278
					event.step, -- 2278
					event.tool, -- 2278
					{status = event.execution.status, reason = event.reason, result = event.result} -- 2278
				) -- 2278
				emitAgentSessionPatch( -- 2286
					sessionId, -- 2286
					{step = getStepItem(sessionId, event.taskId, event.step)} -- 2286
				) -- 2286
				break -- 2289
			end -- 2289
		end -- 2289
		____cond422 = ____cond422 or ____switch422 == "tool_progress" -- 2289
		if ____cond422 then -- 2289
			do -- 2289
				local currentStep = getStepItem(sessionId, event.taskId, event.step) -- 2293
				if currentStep and currentStep.status ~= "PENDING" and currentStep.status ~= "RUNNING" then -- 2293
					break -- 2295
				end -- 2295
			end -- 2295
			upsertStep( -- 2298
				sessionId, -- 2298
				event.taskId, -- 2298
				event.step, -- 2298
				event.tool, -- 2298
				{status = "RUNNING", result = event.result} -- 2298
			) -- 2298
			emitAgentSessionPatch( -- 2302
				sessionId, -- 2302
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2302
			) -- 2302
			break -- 2305
		end -- 2305
		____cond422 = ____cond422 or ____switch422 == "checkpoint_created" -- 2305
		if ____cond422 then -- 2305
			upsertStep( -- 2307
				sessionId, -- 2307
				event.taskId, -- 2307
				event.step, -- 2307
				event.tool, -- 2307
				{checkpointId = event.checkpointId, checkpointSeq = event.checkpointSeq, files = event.files} -- 2307
			) -- 2307
			emitAgentSessionPatch( -- 2312
				sessionId, -- 2312
				{ -- 2312
					step = getStepItem(sessionId, event.taskId, event.step), -- 2313
					checkpoint = Tools.getCheckpoint(event.checkpointId) -- 2314
				} -- 2314
			) -- 2314
			break -- 2316
		end -- 2316
		____cond422 = ____cond422 or ____switch422 == "memory_compression_started" -- 2316
		if ____cond422 then -- 2316
			upsertStep( -- 2318
				sessionId, -- 2318
				event.taskId, -- 2318
				event.step, -- 2318
				event.tool, -- 2318
				{status = "RUNNING", reason = event.reason, params = event.params} -- 2318
			) -- 2318
			emitAgentSessionPatch( -- 2323
				sessionId, -- 2323
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2323
			) -- 2323
			break -- 2326
		end -- 2326
		____cond422 = ____cond422 or ____switch422 == "memory_compression_finished" -- 2326
		if ____cond422 then -- 2326
			upsertStep( -- 2328
				sessionId, -- 2328
				event.taskId, -- 2328
				event.step, -- 2328
				event.tool, -- 2328
				{status = event.result.success == true and "DONE" or "FAILED", reason = event.reason, result = event.result} -- 2328
			) -- 2328
			emitAgentSessionPatch( -- 2333
				sessionId, -- 2333
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2333
			) -- 2333
			break -- 2336
		end -- 2336
		____cond422 = ____cond422 or ____switch422 == "metrics_updated" -- 2336
		if ____cond422 then -- 2336
			do -- 2336
				local metrics = updateSessionMetrics(sessionId, event.metrics) -- 2338
				emitAgentSessionPatch(sessionId, {metrics = metrics}) -- 2339
				break -- 2342
			end -- 2342
		end -- 2342
		____cond422 = ____cond422 or ____switch422 == "assistant_message_updated" -- 2342
		if ____cond422 then -- 2342
			do -- 2342
				local session = getSessionItem(sessionId) -- 2345
				if (session and session.currentTaskId) ~= event.taskId then -- 2345
					streamUpdates:clear(sessionId, event.taskId) -- 2347
					break -- 2347
				end -- 2347
				streamUpdates:update( -- 2349
					sessionId, -- 2349
					event.taskId, -- 2349
					event.step, -- 2349
					event, -- 2349
					App.runningTime -- 2349
				) -- 2349
				scheduleStreamFlush() -- 2350
				break -- 2351
			end -- 2351
		end -- 2351
		____cond422 = ____cond422 or ____switch422 == "assistant_message_finished" -- 2351
		if ____cond422 then -- 2351
			do -- 2351
				local ____opt_126 = getSessionItem(sessionId) -- 2351
				if (____opt_126 and ____opt_126.currentTaskId) ~= event.taskId then -- 2351
					streamUpdates:clear(sessionId, event.taskId) -- 2355
					break -- 2355
				end -- 2355
				streamUpdates:finish(sessionId, event.taskId, event.step) -- 2357
				upsertStep( -- 2358
					sessionId, -- 2358
					event.taskId, -- 2358
					event.step, -- 2358
					"message", -- 2358
					{status = "DONE", reason = event.content, reasoningContent = event.reasoningContent, result = event.result} -- 2358
				) -- 2358
				emitAgentSessionPatch( -- 2364
					sessionId, -- 2364
					{step = getStepItem(sessionId, event.taskId, event.step)} -- 2364
				) -- 2364
				break -- 2367
			end -- 2367
		end -- 2367
		____cond422 = ____cond422 or ____switch422 == "task_waiting_for_user" -- 2367
		if ____cond422 then -- 2367
			do -- 2367
				local ____opt_128 = getSessionItem(sessionId) -- 2367
				if (____opt_128 and ____opt_128.currentTaskId) ~= event.taskId then -- 2367
					streamUpdates:clear(sessionId, event.taskId) -- 2371
					break -- 2371
				end -- 2371
				streamUpdates:clear(sessionId, event.taskId, App.runningTime) -- 2373
				setSessionStateForTaskEvent(sessionId, event.taskId, "WAITING_USER", "WAITING_USER") -- 2374
				__TS__Delete(activeStopTokens, event.taskId) -- 2375
				emitAgentSessionPatch( -- 2376
					sessionId, -- 2376
					{ -- 2376
						session = getSessionItem(sessionId), -- 2377
						pendingQuestionnaire = getPendingQuestionnaire(sessionId) -- 2378
					} -- 2378
				) -- 2378
				break -- 2380
			end -- 2380
		end -- 2380
		____cond422 = ____cond422 or ____switch422 == "task_finished" -- 2380
		if ____cond422 then -- 2380
			do -- 2380
				local session = getSessionItem(sessionId) -- 2383
				if session and event.taskId ~= nil and session.currentTaskId ~= event.taskId then -- 2383
					__TS__Delete(activeStopTokens, event.taskId) -- 2385
					streamUpdates:clear(sessionId, event.taskId) -- 2386
					Log( -- 2387
						"Info", -- 2387
						(((("[AgentSession] ignore stale task finish session=" .. tostring(sessionId)) .. " eventTask=") .. tostring(event.taskId)) .. " currentTask=") .. tostring(session.currentTaskId) -- 2387
					) -- 2387
					break -- 2388
				end -- 2388
				streamUpdates:clear(sessionId, event.taskId, App.runningTime) -- 2390
				local ____opt_130 = activeStopTokens[event.taskId or -1] -- 2390
				local stopped = (____opt_130 and ____opt_130.stopped) == true or session ~= nil and session.currentTaskId == event.taskId and session.currentTaskStatus == "STOPPED" -- 2391
				local finalStatus = event.success and "DONE" or (stopped and "STOPPED" or "FAILED") -- 2393
				local isSubSession = (session and session.kind) == "sub" -- 2396
				local sessionStatus = isSubSession and "RUNNING" or finalStatus -- 2397
				if isSubSession and event.taskId ~= nil then -- 2397
					finalizingSubSessionTaskIds[event.taskId] = true -- 2399
				end -- 2399
				setSessionStateForTaskEvent(sessionId, event.taskId, sessionStatus, sessionStatus) -- 2401
				if event.taskId ~= nil then -- 2401
					local removedStepIds = deleteMessageSteps(sessionId, event.taskId) -- 2403
					local ____finalizeTaskSteps_136 = finalizeTaskSteps -- 2404
					local ____array_135 = __TS__SparseArrayNew( -- 2404
						sessionId, -- 2405
						event.taskId, -- 2406
						type(event.steps) == "number" and math.max( -- 2407
							0, -- 2407
							math.floor(event.steps) -- 2407
						) or nil -- 2407
					) -- 2407
					local ____event_success_134 -- 2408
					if event.success then -- 2408
						____event_success_134 = nil -- 2408
					else -- 2408
						____event_success_134 = stopped and "STOPPED" or "FAILED" -- 2408
					end -- 2408
					__TS__SparseArrayPush(____array_135, ____event_success_134) -- 2408
					____finalizeTaskSteps_136(__TS__SparseArraySpread(____array_135)) -- 2404
					local messageId = upsertAssistantMessage(sessionId, event.taskId, event.message) -- 2410
					if not isSubSession then -- 2410
						__TS__Delete(activeStopTokens, event.taskId) -- 2412
					end -- 2412
					emitAgentSessionPatch( -- 2414
						sessionId, -- 2414
						{ -- 2414
							session = getSessionItem(sessionId), -- 2415
							message = getMessageItem(messageId), -- 2416
							removedStepIds = removedStepIds -- 2417
						} -- 2417
					) -- 2417
				end -- 2417
				local updatedSession = getSessionItem(sessionId) -- 2420
				if (updatedSession and updatedSession.kind) == "main" then -- 2420
					flushPendingSubAgentHandoffs(updatedSession) -- 2422
				end -- 2422
				break -- 2424
			end -- 2424
		end -- 2424
	until true -- 2424
end -- 2424
--- Opening restores the latest session; only an explicit new request creates another main.
function ____exports.createSession(projectRoot, title, newSession) -- 2430
	if title == nil then -- 2430
		title = "" -- 2430
	end -- 2430
	if newSession == nil then -- 2430
		newSession = false -- 2430
	end -- 2430
	local storage = requireAgentStorage() -- 2431
	if not storage.success then -- 2431
		return storage -- 2432
	end -- 2432
	if not isValidProjectRoot(projectRoot) then -- 2432
		return {success = false, message = "invalid projectRoot"} -- 2434
	end -- 2434
	local row = queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main'\n\t\tORDER BY updated_at DESC, id DESC\n\t\tLIMIT 1", {projectRoot}) -- 2436
	if row and not newSession then -- 2436
		return { -- 2445
			success = true, -- 2445
			session = restorePendingQuestionnaireState(rowToSession(row)).session -- 2445
		} -- 2445
	end -- 2445
	local t = now() -- 2447
	DB:exec( -- 2448
		("INSERT INTO " .. TABLE_SESSION) .. "(project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_status, created_at, updated_at, work_mode)\n\t\tVALUES(?, ?, 'main', 0, 0, 'main', 'IDLE', 'IDLE', ?, ?, 'code')", -- 2448
		{ -- 2451
			projectRoot, -- 2451
			title ~= "" and title or Path:getFilename(projectRoot), -- 2451
			t, -- 2451
			t -- 2451
		} -- 2451
	) -- 2451
	local sessionId = getLastInsertRowId() -- 2453
	local memoryScope = newSession and "sessions/" .. tostring(sessionId) or "main" -- 2456
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET root_session_id = ?, memory_scope = ? WHERE id = ?", {sessionId, memoryScope, sessionId}) -- 2457
	__TS__New(DualLayerStorage, projectRoot, memoryScope) -- 2458
	local session = getSessionItem(sessionId) -- 2459
	if not session then -- 2459
		return {success = false, message = "failed to create session"} -- 2461
	end -- 2461
	return {success = true, session = session} -- 2463
end -- 2430
function ____exports.createSubSession(parentSessionId, title) -- 2478
	if title == nil then -- 2478
		title = "" -- 2478
	end -- 2478
	local storage = requireAgentStorage() -- 2479
	if not storage.success then -- 2479
		return storage -- 2480
	end -- 2480
	local parent = getSessionItem(parentSessionId) -- 2481
	if not parent then -- 2481
		return {success = false, message = "parent session not found"} -- 2483
	end -- 2483
	local rootId = getSessionRootId(parent) -- 2485
	if followup.deleting[rootId] then -- 2485
		return {success = false, message = "session is being deleted"} -- 2486
	end -- 2486
	if isProjectTaskAdmissionClosed(parent.projectRoot) then -- 2486
		return {success = false, message = "project task admission is closed"} -- 2487
	end -- 2487
	local t = now() -- 2488
	DB:exec( -- 2489
		("INSERT INTO " .. TABLE_SESSION) .. "(project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_status, created_at, updated_at)\n\t\tVALUES(?, ?, 'sub', ?, ?, '', 'IDLE', 'IDLE', ?, ?)", -- 2489
		{ -- 2492
			parent.projectRoot, -- 2492
			title ~= "" and title or "Sub " .. tostring(rootId), -- 2492
			rootId, -- 2492
			parent.id, -- 2492
			t, -- 2492
			t -- 2492
		} -- 2492
	) -- 2492
	local sessionId = getLastInsertRowId() -- 2494
	local memoryScope = "subagents/" .. tostring(sessionId) -- 2495
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET memory_scope = ? WHERE id = ?", {memoryScope, sessionId}) -- 2496
	local session = getSessionItem(sessionId) -- 2497
	if not session then -- 2497
		return {success = false, message = "failed to create sub session"} -- 2499
	end -- 2499
	local parentStorage = __TS__New(DualLayerStorage, parent.projectRoot, parent.memoryScope) -- 2501
	local subStorage = __TS__New(DualLayerStorage, parent.projectRoot, memoryScope) -- 2502
	subStorage:writeMemory(parentStorage:readMemory()) -- 2503
	return {success = true, session = session} -- 2504
end -- 2478
function spawnSubAgentSession(request) -- 2507
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 2507
		local normalizedTitle = __TS__StringTrim(sanitizeUTF8(request.title or "")) -- 2521
		local rawPrompt = type(request.prompt) == "string" and request.prompt or toStr(request.prompt) -- 2522
		local normalizedPrompt = normalizePromptTextSafe(request.prompt) -- 2523
		if normalizedPrompt == "" then -- 2523
			normalizedPrompt = buildSubAgentPromptFallback(normalizedTitle, request.expectedOutput, request.filesHint) -- 2525
		end -- 2525
		if normalizedPrompt == "" then -- 2525
			local ____Log_144 = Log -- 2532
			local ____temp_141 = #normalizedTitle -- 2532
			local ____temp_142 = #rawPrompt -- 2532
			local ____temp_143 = #toStr(request.expectedOutput) -- 2532
			local ____opt_139 = request.filesHint -- 2532
			____Log_144( -- 2532
				"Warn", -- 2532
				(((((("[AgentSession] sub agent prompt empty title_len=" .. tostring(____temp_141)) .. " raw_prompt_len=") .. tostring(____temp_142)) .. " expected_len=") .. tostring(____temp_143)) .. " files_hint_count=") .. tostring(____opt_139 and #____opt_139 or 0) -- 2532
			) -- 2532
			return ____awaiter_resolve(nil, {success = false, message = "sub agent prompt is empty"}) -- 2532
		end -- 2532
		Log( -- 2535
			"Info", -- 2535
			(((("[AgentSession] sub agent prompt prepared title_len=" .. tostring(#normalizedTitle)) .. " raw_prompt_len=") .. tostring(#rawPrompt)) .. " normalized_prompt_len=") .. tostring(#normalizedPrompt) -- 2535
		) -- 2535
		local parentSessionId = request.parentSessionId -- 2536
		if not getSessionItem(parentSessionId) and request.projectRoot and request.projectRoot ~= "" then -- 2536
			local fallbackParent = getLatestMainSessionByProjectRoot(request.projectRoot) -- 2538
			if not fallbackParent then -- 2538
				local createdMain = ____exports.createSession(request.projectRoot) -- 2540
				if createdMain.success then -- 2540
					fallbackParent = createdMain.session -- 2542
				end -- 2542
			end -- 2542
			if fallbackParent then -- 2542
				Log( -- 2546
					"Warn", -- 2546
					(((("[AgentSession] spawn fallback parent session requested=" .. tostring(request.parentSessionId)) .. " resolved=") .. tostring(fallbackParent.id)) .. " project=") .. request.projectRoot -- 2546
				) -- 2546
				parentSessionId = fallbackParent.id -- 2547
			end -- 2547
		end -- 2547
		local parentSession = getSessionItem(parentSessionId) -- 2550
		if not parentSession then -- 2550
			return ____awaiter_resolve(nil, {success = false, message = "parent session not found"}) -- 2550
		end -- 2550
		local runningSubSessionCount = countRunningSubSessions(getSessionRootId(parentSession)) -- 2554
		if followup.deleting[getSessionRootId(parentSession)] then -- 2554
			return ____awaiter_resolve(nil, {success = false, message = "session is being deleted"}) -- 2554
		end -- 2554
		if isProjectTaskAdmissionClosed(parentSession.projectRoot) then -- 2554
			return ____awaiter_resolve(nil, {success = false, message = "project task admission is closed"}) -- 2554
		end -- 2554
		if runningSubSessionCount >= MAX_CONCURRENT_SUB_AGENTS then -- 2554
			return ____awaiter_resolve(nil, {success = false, message = "已达到子代理并发上限，暂无法派出新的代理。"}) -- 2554
		end -- 2554
		local agentType = type(request.agentType) == "string" and __TS__StringTrim(request.agentType) or "" -- 2560
		local subPrompt = normalizedPrompt -- 2561
		if agentType ~= "" and agentType ~= "general" then -- 2561
			local wakeContext = TeamWake.buildTeamWakeContext(parentSession.projectRoot, agentType) -- 2563
			if wakeContext ~= "" then -- 2563
				subPrompt = (wakeContext .. "\n\n---\n\n# Task\n") .. normalizedPrompt
				Log( -- 2566
					"Info", -- 2566
					(("[AgentSession] team wake context type=" .. agentType) .. " added_len=") .. tostring(#subPrompt - #normalizedPrompt) -- 2566
				) -- 2566
			else -- 2566
				Log("Info", ("[AgentSession] team wake context type=" .. agentType) .. " empty (no team files yet)") -- 2568
			end -- 2568
		end -- 2568
		local created = ____exports.createSubSession(parentSessionId, request.title) -- 2571
		if not created.success then -- 2571
			return ____awaiter_resolve(nil, created) -- 2571
		end -- 2571
		writeSpawnInfo( -- 2575
			created.session.projectRoot, -- 2575
			created.session.memoryScope, -- 2575
			{ -- 2575
				sessionId = created.session.id, -- 2576
				rootSessionId = created.session.rootSessionId, -- 2577
				parentSessionId = created.session.parentSessionId, -- 2578
				title = created.session.title, -- 2579
				prompt = normalizedPrompt, -- 2580
				goal = normalizedTitle ~= "" and normalizedTitle or request.title, -- 2581
				expectedOutput = request.expectedOutput or "", -- 2582
				filesHint = request.filesHint or ({}), -- 2583
				agentType = agentType, -- 2584
				status = "RUNNING", -- 2585
				success = false, -- 2586
				resultFilePath = "", -- 2587
				artifactDir = getArtifactRelativeDir(created.session.memoryScope), -- 2588
				sourceTaskId = 0, -- 2589
				createdAt = os.date("!%Y-%m-%dT%H:%M:%SZ"), -- 2590
				createdAtTs = created.session.createdAt, -- 2591
				finishedAt = "", -- 2592
				finishedAtTs = 0 -- 2593
			} -- 2593
		) -- 2593
		local sent = ____exports.sendPrompt( -- 2595
			created.session.id, -- 2595
			subPrompt, -- 2595
			request.disabledAgentTools, -- 2595
			nil, -- 2595
			nil, -- 2595
			request.llmConfig -- 2595
		) -- 2595
		if not sent.success then -- 2595
			return ____awaiter_resolve(nil, {success = false, message = sent.message}) -- 2595
		end -- 2595
		return ____awaiter_resolve(nil, {success = true, sessionId = created.session.id, taskId = sent.taskId, title = created.session.title}) -- 2595
	end) -- 2595
end -- 2595
function appendSubAgentHandoffStep(session, taskId, result, summary) -- 2815
	local rootSession = getRootSessionItem(session.id) -- 2816
	if not rootSession then -- 2816
		return false -- 2817
	end -- 2817
	local changeSet = result.changeSet or getTaskChangeSetSummary(taskId) -- 2818
	local createdAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 2819
	local queueResult = handoffs:write( -- 2820
		rootSession.projectRoot, -- 2820
		rootSession.memoryScope, -- 2820
		{ -- 2820
			id = (("sub_" .. tostring(session.id)) .. "_") .. tostring(taskId), -- 2821
			sourceSessionId = session.id, -- 2822
			sourceTitle = session.title, -- 2823
			sourceTaskId = taskId, -- 2824
			message = summary, -- 2825
			prompt = result.prompt, -- 2826
			goal = result.goal, -- 2827
			expectedOutput = result.expectedOutput or "", -- 2828
			filesHint = result.filesHint or ({}), -- 2829
			success = result.success, -- 2830
			status = result.status, -- 2831
			resultFilePath = result.resultFilePath, -- 2832
			artifactDir = result.artifactDir, -- 2833
			finishedAt = result.finishedAt, -- 2834
			changeSet = changeSet, -- 2835
			handoffEvidence = result.handoffEvidence, -- 2836
			memoryEntry = result.memoryEntry, -- 2837
			completion = result.completion, -- 2838
			createdAt = createdAt -- 2839
		} -- 2839
	) -- 2839
	if not queueResult then -- 2839
		Log( -- 2842
			"Warn", -- 2842
			(("[AgentSession] failed to queue sub-agent handoff root=" .. tostring(rootSession.id)) .. " source=") .. tostring(session.id) -- 2842
		) -- 2842
		return false -- 2843
	end -- 2843
	if rootSession.currentTaskId and rootSession.currentTaskId > 0 then -- 2843
		addTaskReference(rootSession.currentTaskId, taskId) -- 2846
	end -- 2846
	if not (rootSession.currentTaskStatus == "RUNNING" and rootSession.currentTaskId and activeStopTokens[rootSession.currentTaskId]) then -- 2846
		flushPendingSubAgentHandoffs(rootSession) -- 2849
	end -- 2849
	return true -- 2851
end -- 2851
function finalizeSubSession(session, taskId, success, message, completion, forceHandoff, stopped) -- 2854
	if forceHandoff == nil then -- 2854
		forceHandoff = false -- 2860
	end -- 2860
	if stopped == nil then -- 2860
		stopped = false -- 2861
	end -- 2861
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 2861
		local rootSessionId = getSessionRootId(session) -- 2863
		local rootSession = getRootSessionItem(session.id) -- 2864
		if not rootSession then -- 2864
			return ____awaiter_resolve(nil, {success = false, message = "root session not found"}) -- 2864
		end -- 2864
		local spawnInfo = getSessionSpawnInfo(session) -- 2868
		local finishedAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 2869
		local finishedAtTs = now() -- 2870
		local resultText = sanitizeUTF8(message) -- 2871
		local changeSet = getTaskChangeSetSummary(taskId) -- 2872
		local handoffEvidence = getTaskHandoffEvidence(taskId, changeSet) -- 2873
		local ____completion_156 = completion -- 2875
		if ____completion_156 == nil then -- 2875
			local ____normalizeAgentCompletionReport_155 = normalizeAgentCompletionReport -- 2875
			local ____opt_153 = handoffEvidence.lastBuild -- 2875
			____completion_156 = ____normalizeAgentCompletionReport_155({outcome = (____opt_153 and ____opt_153.result) == "passed" and "completed" or "partial", knownIssues = {}}) -- 2875
		end -- 2875
		local completionReport = ____completion_156 -- 2875
		completionReport = reconcileCompletionWithHandoffEvidence(completionReport, handoffEvidence) -- 2879
		if not success and completionReport.outcome == "completed" and not forceHandoff then -- 2879
			completionReport = normalizeAgentCompletionReport(__TS__ObjectAssign({}, completionReport, {outcome = "blocked", knownIssues = {resultText ~= "" and resultText or "The sub-agent did not complete."}})) -- 2881
		end -- 2881
		if forceHandoff and not success and completionReport.outcome ~= "partial" then -- 2881
			completionReport = normalizeAgentCompletionReport(__TS__ObjectAssign({}, completionReport, {outcome = "partial", knownIssues = #completionReport.knownIssues > 0 and completionReport.knownIssues or ({resultText ~= "" and resultText or "The sub-agent handoff summary could not be completed."})})) -- 2888
		end -- 2888
		local completed = success and completionReport.outcome == "completed" -- 2896
		local recordStatus = completed and "DONE" or ((stopped or completionReport.outcome == "partial") and "STOPPED" or "FAILED") -- 2897
		local record = { -- 2900
			sessionId = session.id, -- 2901
			rootSessionId = rootSessionId, -- 2902
			parentSessionId = session.parentSessionId, -- 2903
			title = session.title, -- 2904
			prompt = spawnInfo and spawnInfo.prompt or "", -- 2905
			goal = spawnInfo and spawnInfo.goal or session.title, -- 2906
			expectedOutput = spawnInfo and spawnInfo.expectedOutput or "", -- 2907
			filesHint = spawnInfo and spawnInfo.filesHint or ({}), -- 2908
			status = recordStatus, -- 2909
			success = completed, -- 2910
			resultFilePath = Path( -- 2911
				getArtifactRelativeDir(session.memoryScope), -- 2911
				("RESULT-" .. tostring(taskId)) .. ".md" -- 2911
			), -- 2911
			artifactDir = getArtifactRelativeDir(session.memoryScope), -- 2912
			sourceTaskId = taskId, -- 2913
			createdAt = spawnInfo and spawnInfo.createdAt or finishedAt, -- 2914
			finishedAt = finishedAt, -- 2915
			createdAtTs = session.createdAt, -- 2916
			finishedAtTs = finishedAtTs, -- 2917
			changeSet = changeSet, -- 2918
			handoffEvidence = handoffEvidence, -- 2919
			completion = completionReport -- 2920
		} -- 2920
		local ____record_success_167 -- 2922
		if record.success then -- 2922
			____record_success_167 = buildStructuredSubAgentMemoryEntry(record) -- 2922
		else -- 2922
			____record_success_167 = nil -- 2922
		end -- 2922
		record.memoryEntry = ____record_success_167 -- 2922
		if not writeSubAgentResultFile(session, record, resultText) then -- 2922
			return ____awaiter_resolve(nil, {success = false, message = "failed to persist sub session result file"}) -- 2922
		end -- 2922
		if not writeSpawnInfo(session.projectRoot, session.memoryScope, { -- 2922
			sessionId = record.sessionId, -- 2927
			rootSessionId = record.rootSessionId, -- 2928
			parentSessionId = record.parentSessionId, -- 2929
			title = record.title, -- 2930
			prompt = record.prompt, -- 2931
			goal = record.goal, -- 2932
			expectedOutput = record.expectedOutput or "", -- 2933
			filesHint = record.filesHint or ({}), -- 2934
			status = record.status, -- 2935
			success = record.success, -- 2936
			resultFilePath = record.resultFilePath, -- 2937
			artifactDir = record.artifactDir, -- 2938
			sourceTaskId = record.sourceTaskId, -- 2939
			createdAt = record.createdAt, -- 2940
			finishedAt = record.finishedAt, -- 2941
			createdAtTs = record.createdAtTs, -- 2942
			finishedAtTs = record.finishedAtTs, -- 2943
			changeSet = record.changeSet, -- 2944
			handoffEvidence = record.handoffEvidence, -- 2945
			memoryEntry = record.memoryEntry, -- 2946
			memoryEntryError = record.memoryEntryError, -- 2947
			completion = record.completion -- 2948
		}) then -- 2948
			return ____awaiter_resolve(nil, {success = false, message = "failed to persist sub session spawn info"}) -- 2948
		end -- 2948
		if not appendSubAgentHandoffStep(session, taskId, record, resultText) then -- 2948
			return ____awaiter_resolve(nil, {success = false, message = "failed to queue sub-agent handoff"}) -- 2948
		end -- 2948
		if success or forceHandoff then -- 2948
			deleteSessionRecords(session.id, true) -- 2956
			emitSessionDeletedPatch(session.id, rootSessionId, rootSession.projectRoot) -- 2957
		end -- 2957
		return ____awaiter_resolve(nil, {success = true}) -- 2957
	end) -- 2957
end -- 2957
function stopClearedSubSession(session, taskId) -- 2962
	local spawnInfo = getSessionSpawnInfo(session) -- 2963
	local finishedAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 2964
	local rootSessionId = getSessionRootId(session) -- 2965
	Tools.setTaskStatus(taskId, "STOPPED") -- 2966
	setSessionState(session.id, "STOPPED", taskId, "STOPPED") -- 2967
	if not writeSpawnInfo( -- 2967
		session.projectRoot, -- 2968
		session.memoryScope, -- 2968
		{ -- 2968
			sessionId = session.id, -- 2969
			rootSessionId = rootSessionId, -- 2970
			parentSessionId = session.parentSessionId, -- 2971
			title = session.title, -- 2972
			prompt = spawnInfo and spawnInfo.prompt or "", -- 2973
			goal = spawnInfo and spawnInfo.goal or session.title, -- 2974
			expectedOutput = spawnInfo and spawnInfo.expectedOutput or "", -- 2975
			filesHint = spawnInfo and spawnInfo.filesHint or ({}), -- 2976
			status = "STOPPED", -- 2977
			success = false, -- 2978
			cleared = true, -- 2979
			resultFilePath = "", -- 2980
			artifactDir = getArtifactRelativeDir(session.memoryScope), -- 2981
			sourceTaskId = taskId, -- 2982
			createdAt = spawnInfo and spawnInfo.createdAt or finishedAt, -- 2983
			finishedAt = finishedAt, -- 2984
			createdAtTs = session.createdAt, -- 2985
			finishedAtTs = now() -- 2986
		} -- 2986
	) then -- 2986
		return {success = false, message = "failed to persist cleared sub session spawn info"} -- 2988
	end -- 2988
	deleteSessionRecords(session.id, true) -- 2990
	emitSessionDeletedPatch(session.id, rootSessionId, session.projectRoot) -- 2991
	return {success = true} -- 2992
end -- 2992
function startImmediatePrompt(sessionId, prompt, disabledAgentTools, workMode, llmConfigId, llmConfig, maxSteps, inputId) -- 2995
	local session = getSessionItem(sessionId) -- 2996
	if session and followup.deleting[getSessionRootId(session)] then -- 2996
		return {success = false, message = "session is being deleted"} -- 2997
	end -- 2997
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 2997
		return {success = false, message = "project task admission is closed"} -- 2998
	end -- 2998
	if not session then -- 2998
		return {success = false, message = "session not found"} -- 3000
	end -- 3000
	if getPendingQuestionnaire(sessionId) then -- 3000
		return {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 3002
	end -- 3002
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3002
		return {success = false, message = "session task is finalizing"} -- 3004
	end -- 3004
	if session.currentTaskStatus == "RUNNING" and session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] then -- 3004
		return {success = false, message = "session task is still running"} -- 3007
	end -- 3007
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 3009
	if normalizedPrompt == "" and session.kind == "sub" then -- 3009
		local spawnInfo = getSessionSpawnInfo(session) -- 3011
		if spawnInfo then -- 3011
			normalizedPrompt = normalizePromptTextSafe(spawnInfo.prompt) -- 3013
			if normalizedPrompt == "" then -- 3013
				normalizedPrompt = buildSubAgentPromptFallback(spawnInfo.goal, spawnInfo.expectedOutput, spawnInfo.filesHint) -- 3015
			end -- 3015
		end -- 3015
	end -- 3015
	if normalizedPrompt == "" then -- 3015
		return {success = false, message = "prompt is empty"} -- 3024
	end -- 3024
	local nextWorkMode = session.kind == "main" and normalizeWorkMode(workMode, session.workMode) or "code" -- 3026
	if session.workMode ~= nextWorkMode then -- 3026
		DB:exec( -- 3028
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 3028
			{ -- 3028
				nextWorkMode, -- 3028
				now(), -- 3028
				session.id -- 3028
			} -- 3028
		) -- 3028
		session.workMode = nextWorkMode -- 3029
	end -- 3029
	local boundedMaxSteps = type(maxSteps) == "number" and maxSteps >= 1 and maxSteps <= AgentConfig.AGENT_DEFAULTS.maxSteps and math.floor(maxSteps) or nil -- 3031
	return startPromptTask( -- 3032
		session, -- 3032
		normalizedPrompt, -- 3032
		nil, -- 3032
		normalizeDisabledAgentTools(disabledAgentTools), -- 3032
		{ -- 3032
			workMode = nextWorkMode, -- 3032
			llmConfigId = llmConfigId, -- 3032
			llmConfig = llmConfig, -- 3032
			maxSteps = boundedMaxSteps, -- 3032
			inputId = inputId -- 3032
		} -- 3032
	) -- 3032
end -- 3032
function startLocalPrompt(sessionId, prompt, localAgentConfigId, inputId) -- 3035
	local session = getSessionItem(sessionId) -- 3036
	if not session then -- 3036
		return {success = false, message = "session not found"} -- 3037
	end -- 3037
	if session.kind ~= "main" then -- 3037
		return {success = false, message = "local Agent only supports main sessions"} -- 3038
	end -- 3038
	if getPendingQuestionnaire(sessionId) then -- 3038
		return {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 3039
	end -- 3039
	if session.currentTaskStatus == "RUNNING" then -- 3039
		return {success = false, message = "session task is still running"} -- 3040
	end -- 3040
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 3041
	if normalizedPrompt == "" then -- 3041
		return {success = false, message = "prompt is empty"} -- 3042
	end -- 3042
	local config = LocalAgent.getConfig(localAgentConfigId) -- 3043
	if not config then -- 3043
		return {success = false, message = "local Agent config not found"} -- 3044
	end -- 3044
	if not config.verifiedAt then -- 3044
		return {success = false, message = "local Agent config is not verified"} -- 3045
	end -- 3045
	local taskRes = Tools.createTask(normalizedPrompt, "code") -- 3046
	if not taskRes.success then -- 3046
		return taskRes -- 3047
	end -- 3047
	local taskId = taskRes.taskId -- 3048
	local messageId = insertMessage(session.id, "user", normalizedPrompt, taskId) -- 3049
	if inputId ~= nil then -- 3049
		InputInbox.markDelivering(inputId, taskId) -- 3050
		InputInbox.markDelivered(inputId, messageId) -- 3050
	end -- 3050
	followup.activeRuns[sessionId] = taskId -- 3051
	Tools.setTaskStatus(taskId, "RUNNING") -- 3052
	setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3053
	upsertStep( -- 3054
		session.id, -- 3054
		taskId, -- 3054
		1, -- 3054
		"local_agent_message", -- 3054
		{status = "RUNNING", reason = config.name .. " · full permissions", params = {provider = config.provider, configId = config.id}, result = {events = {}, transcript = ""}} -- 3054
	) -- 3054
	emitAgentSessionPatch( -- 3060
		session.id, -- 3060
		{ -- 3060
			session = getSessionItem(session.id), -- 3061
			message = getMessageItem(messageId), -- 3062
			step = getStepItem(session.id, taskId, 1) -- 3063
		} -- 3063
	) -- 3063
	local events = {} -- 3065
	local transcript = "" -- 3066
	local assistant = "" -- 3067
	local lastFlush = 0 -- 3068
	local function flush(force) -- 3069
		if force == nil then -- 3069
			force = false -- 3069
		end -- 3069
		if not force and App.runningTime - lastFlush < 0.075 then -- 3069
			return -- 3070
		end -- 3070
		lastFlush = App.runningTime -- 3071
		if #events > 400 then -- 3071
			events = __TS__ArraySlice(events, #events - 400) -- 3072
		end -- 3072
		if #transcript > 1024 * 1024 then -- 3072
			transcript = __TS__StringSlice(transcript, #transcript - 1024 * 1024) -- 3073
		end -- 3073
		upsertStep( -- 3074
			session.id, -- 3074
			taskId, -- 3074
			1, -- 3074
			"local_agent_message", -- 3074
			{status = "RUNNING", reason = config.name .. " · full permissions", result = {provider = config.provider, events = events, transcript = transcript}} -- 3074
		) -- 3074
		local message -- 3079
		if assistant ~= "" then -- 3079
			local assistantId = upsertAssistantMessage(session.id, taskId, assistant) -- 3081
			message = getMessageItem(assistantId) -- 3082
		end -- 3082
		emitAgentSessionPatch( -- 3084
			session.id, -- 3084
			__TS__ObjectAssign( -- 3084
				{step = getStepItem(session.id, taskId, 1)}, -- 3084
				message and ({message = message}) or ({}) -- 3084
			) -- 3084
		) -- 3084
	end -- 3069
	local completedSynchronously = false -- 3086
	local control = LocalAgent.run( -- 3087
		session.id, -- 3087
		config, -- 3087
		session.projectRoot, -- 3087
		normalizedPrompt, -- 3087
		function(event) -- 3087
			local text = sanitizeUTF8(event.text) -- 3088
			if text == "" then -- 3088
				return -- 3089
			end -- 3089
			local previous = #events > 0 and events[#events] or nil -- 3090
			if previous and previous.kind == event.kind and previous.text == text then -- 3090
				return -- 3091
			end -- 3091
			events[#events + 1] = {kind = event.kind, text = text} -- 3092
			transcript = transcript .. ((event.kind .. ": ") .. text) .. "\n" -- 3093
			if event.kind == "assistant" then -- 3093
				assistant = text -- 3094
			end -- 3094
			flush(false) -- 3095
		end, -- 3087
		function(result) -- 3096
			completedSynchronously = true -- 3097
			flush(true) -- 3098
			__TS__Delete(activeLocalAgentControls, taskId) -- 3099
			local status = result.stopped and "STOPPED" or (result.success and "DONE" or "FAILED") -- 3100
			Tools.setTaskStatus(taskId, status) -- 3101
			setSessionState(session.id, status, taskId, status) -- 3102
			upsertStep( -- 3103
				session.id, -- 3103
				taskId, -- 3103
				1, -- 3103
				"local_agent_message", -- 3103
				{status = status, reason = config.name .. " · full permissions", result = { -- 3103
					provider = config.provider, -- 3106
					events = events, -- 3106
					transcript = transcript, -- 3106
					exitCode = result.exitCode, -- 3106
					resumeId = result.resumeId, -- 3106
					message = result.message -- 3106
				}} -- 3106
			) -- 3106
			emitAgentSessionPatch( -- 3108
				session.id, -- 3108
				{ -- 3108
					session = getSessionItem(session.id), -- 3108
					step = getStepItem(session.id, taskId, 1) -- 3108
				} -- 3108
			) -- 3108
			followup.settle(sessionId, taskId, result.success and not result.stopped) -- 3109
		end -- 3096
	) -- 3096
	if not completedSynchronously then -- 3096
		activeLocalAgentControls[taskId] = control -- 3111
	end -- 3111
	return {success = true, sessionId = session.id, taskId = taskId} -- 3112
end -- 3112
function startPromptTask(session, normalizedPrompt, existingUserMessageId, disabledAgentTools, options) -- 3186
	if disabledAgentTools == nil then -- 3186
		disabledAgentTools = {} -- 3190
	end -- 3190
	local taskWorkMode = session.kind == "main" and (options and options.workMode or session.workMode) or "code" -- 3193
	if followup.deleting[getSessionRootId(session)] then -- 3193
		return {success = false, message = "session is being deleted"} -- 3194
	end -- 3194
	if isProjectTaskAdmissionClosed(session.projectRoot) then -- 3194
		return {success = false, message = "project task admission is closed"} -- 3195
	end -- 3195
	local llmConfigRes = options and options.llmConfig and ({success = true, config = options.llmConfig}) or getLLMConfig(options and options.llmConfigId) -- 3196
	if not llmConfigRes.success then -- 3196
		return {success = false, message = llmConfigRes.message} -- 3200
	end -- 3200
	local llmConfig = llmConfigRes.config -- 3202
	local llmConfigValidation = validateAgentLLMConfig(llmConfig) -- 3203
	if not llmConfigValidation.success then -- 3203
		return llmConfigValidation -- 3205
	end -- 3205
	local taskRes = (options and options.existingTaskId) ~= nil and ({success = true, taskId = options.existingTaskId}) or Tools.createTask(normalizedPrompt, taskWorkMode) -- 3207
	if not taskRes.success then -- 3207
		return {success = false, message = taskRes.message} -- 3210
	end -- 3210
	if session.currentTaskStatus == "STOPPED" or session.currentTaskStatus == "FAILED" then -- 3210
		removeContinuableTaskSummary(session) -- 3212
	end -- 3212
	local taskId = taskRes.taskId -- 3214
	if (options and options.inputId) ~= nil then -- 3214
		InputInbox.markDelivering(options.inputId, taskId) -- 3215
	end -- 3215
	followup.activeRuns[session.id] = taskId -- 3216
	local ____temp_190 -- 3217
	if (options and options.existingTaskId) == nil then -- 3217
		____temp_190 = session.currentTaskId -- 3217
	else -- 3217
		____temp_190 = nil -- 3217
	end -- 3217
	local previousTaskId = ____temp_190 -- 3217
	local useChineseResponse = getDefaultUseChineseResponse() -- 3218
	local promptMessageId -- 3219
	if existingUserMessageId ~= nil then -- 3219
		updateUserMessageForTask(existingUserMessageId, normalizedPrompt, taskId) -- 3221
		promptMessageId = existingUserMessageId -- 3222
	elseif (options and options.resumeConversation) ~= true and (options and options.persistUserMessage) ~= false then -- 3222
		promptMessageId = insertMessage( -- 3224
			session.id, -- 3224
			"user", -- 3224
			normalizedPrompt, -- 3224
			taskId, -- 3224
			options and options.displayContent -- 3224
		) -- 3224
	end -- 3224
	if (options and options.inputId) ~= nil and promptMessageId ~= nil then -- 3224
		if DB:exec("UPDATE agent.AgentSessionInput SET message_id=? WHERE id=?", {promptMessageId, options.inputId}) < 0 then -- 3224
			error( -- 3227
				__TS__New(Error, "failed to link input display"), -- 3227
				0 -- 3227
			) -- 3227
		end -- 3227
		if normalizedPrompt == "/clear" or normalizedPrompt == "/compact" then -- 3227
			InputInbox.markDelivered(options.inputId, promptMessageId) -- 3228
		end -- 3228
	end -- 3228
	local stopToken = {stopped = false} -- 3230
	activeStopTokens[taskId] = stopToken -- 3231
	setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3232
	emitAgentSessionPatch( -- 3236
		session.id, -- 3236
		__TS__ObjectAssign( -- 3236
			{session = getSessionItem(session.id)}, -- 3236
			promptMessageId ~= nil and ({message = getMessageItem(promptMessageId)}) or ({}) -- 3238
		) -- 3238
	) -- 3238
	if previousTaskId and previousTaskId ~= taskId then -- 3238
		if session.kind == "main" then -- 3238
			for ____, item in ipairs(handoffs:list(session.projectRoot, session.memoryScope)) do -- 3243
				handoffs:timelinePublished(session, item) -- 3244
			end -- 3244
		end -- 3244
		cleanupTaskHeavyData(previousTaskId) -- 3247
	end -- 3247
	activePromptRuns = activePromptRuns + 1 -- 3249
	local ____runCodingAgent_226 = runCodingAgent -- 3250
	local ____normalizedPrompt_216 = normalizedPrompt -- 3251
	local ____temp_217 = options and options.inputId -- 3252
	local ____temp_218 = { -- 3253
		pending = function() return __TS__ArrayMap( -- 3254
			__TS__ArrayFilter( -- 3254
				InputInbox.listInputs(session.id), -- 3254
				function(____, item) return item.delivery == "steer" and not item.held and item.status == "pending" end -- 3254
			), -- 3254
			function(____, item) return {id = item.id, content = item.content} end -- 3254
		) end, -- 3254
		delivered = function(id, step) return followup.delivered(session.id, taskId, id, step) end -- 3255
	} -- 3255
	local ____temp_219 = session.kind == "main" and ({ -- 3257
		pending = function() return handoffs:pending(session) end, -- 3258
		delivered = function(____, id) -- 3259
			if not handoffs:mark(session, id, "model") then -- 3259
				error( -- 3260
					__TS__New(Error, "failed to acknowledge sub-agent handoff"), -- 3260
					0 -- 3260
				) -- 3260
			end -- 3260
		end -- 3259
	}) or nil -- 3259
	local ____temp_220 = options and options.resumeConversation -- 3263
	local ____temp_221 = (options and options.existingTaskId) ~= nil -- 3264
	local ____temp_222 = options and options.initialStep -- 3265
	local ____temp_223 = options and options.initialAgentStepCount -- 3266
	local ____temp_211 -- 3267
	if (options and options.existingTaskId) ~= nil then -- 3267
		____temp_211 = getInitialTokenUsage(session) -- 3267
	else -- 3267
		____temp_211 = nil -- 3267
	end -- 3267
	____runCodingAgent_226( -- 3250
		{ -- 3250
			prompt = ____normalizedPrompt_216, -- 3251
			inputId = ____temp_217, -- 3252
			inputSource = ____temp_218, -- 3253
			handoffSource = ____temp_219, -- 3257
			resumeConversation = ____temp_220, -- 3263
			resumeTask = ____temp_221, -- 3264
			initialStep = ____temp_222, -- 3265
			initialAgentStepCount = ____temp_223, -- 3266
			initialTokenUsage = ____temp_211, -- 3267
			workDir = session.projectRoot, -- 3268
			useChineseResponse = useChineseResponse, -- 3269
			taskId = taskId, -- 3270
			sessionId = session.id, -- 3271
			memoryScope = session.memoryScope, -- 3272
			role = session.kind, -- 3273
			maxSteps = options and options.maxSteps, -- 3274
			disabledAgentTools = disabledAgentTools, -- 3275
			workMode = session.kind == "main" and (options and options.workMode or session.workMode) or "code", -- 3276
			llmConfig = llmConfig, -- 3277
			spawnSubAgent = session.kind == "main" and (function(request) return spawnSubAgentSession(__TS__ObjectAssign({}, request, {llmConfig = llmConfig})) end) or nil, -- 3278
			listSubAgents = session.kind == "main" and ____exports.listRunningSubAgents or nil, -- 3281
			publishQuestionnaire = session.kind == "main" and publishQuestionnaire or nil, -- 3284
			stopToken = stopToken, -- 3285
			onEvent = function(____, event) return applyEvent(session.id, event) end -- 3286
		}, -- 3286
		function(result) -- 3287
			return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 3287
				local ____hasReturned, ____returnValue -- 3287
				local ____try = __TS__AsyncAwaiter(function() -- 3287
					local nextSession = getSessionItem(session.id) -- 3289
					if nextSession and nextSession.kind == "sub" then -- 3289
						if __TS__StringTrim(normalizedPrompt) == "/clear" then -- 3289
							local stopped = stopClearedSubSession(nextSession, taskId) -- 3292
							if not stopped.success then -- 3292
								Log( -- 3294
									"Warn", -- 3294
									(("[AgentSession] sub session clear stop failed session=" .. tostring(nextSession.id)) .. " error=") .. stopped.message -- 3294
								) -- 3294
								emitAgentSessionPatch( -- 3295
									session.id, -- 3295
									{session = getSessionItem(session.id)} -- 3295
								) -- 3295
							end -- 3295
							__TS__Delete(activeStopTokens, taskId) -- 3299
							____hasReturned = true -- 3300
							return -- 3300
						end -- 3300
						setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3302
						emitAgentSessionPatch( -- 3303
							session.id, -- 3303
							{session = getSessionItem(session.id)} -- 3303
						) -- 3303
						local finalized = __TS__Await(finalizeSubSession( -- 3306
							nextSession, -- 3307
							taskId, -- 3308
							result.success, -- 3309
							result.message, -- 3310
							result.completion, -- 3311
							(options and options.forceSubAgentHandoff) == true, -- 3312
							stopToken.stopped == true -- 3313
						)) -- 3313
						if not finalized.success then -- 3313
							Log( -- 3316
								"Warn", -- 3316
								(("[AgentSession] sub session finalize failed session=" .. tostring(nextSession.id)) .. " error=") .. finalized.message -- 3316
							) -- 3316
						end -- 3316
						local finalizedSession = getSessionItem(session.id) -- 3318
						if finalizedSession then -- 3318
							local stopped = stopToken.stopped == true -- 3320
							local finalStatus = result.success and finalized.success and "DONE" or (stopped and "STOPPED" or "FAILED") -- 3321
							setSessionState(session.id, finalStatus, taskId, finalStatus) -- 3324
							emitAgentSessionPatch( -- 3325
								session.id, -- 3325
								{session = getSessionItem(session.id)} -- 3325
							) -- 3325
						end -- 3325
						__TS__Delete(activeStopTokens, taskId) -- 3329
						__TS__Delete(finalizingSubSessionTaskIds, taskId) -- 3330
					end -- 3330
					local fallbackSession = getSessionItem(session.id) -- 3332
					if not result.success and (not nextSession or nextSession.kind ~= "sub") and fallbackSession ~= nil and fallbackSession.currentTaskId == result.taskId and fallbackSession.currentTaskStatus == "RUNNING" then -- 3332
						applyEvent(session.id, { -- 3338
							type = "task_finished", -- 3339
							sessionId = session.id, -- 3340
							taskId = result.taskId, -- 3341
							success = false, -- 3342
							message = result.message, -- 3343
							steps = result.steps -- 3344
						}) -- 3344
					end -- 3344
				end) -- 3344
				____try = ____try.finally( -- 3344
					____try, -- 3344
					function() -- 3344
						return __TS__AsyncAwaiter(function() -- 3344
							activePromptRuns = activePromptRuns - 1 -- 3348
							followup.settle(session.id, taskId, result.success and not result.waitingForUser and not stopToken.stopped) -- 3349
						end) -- 3349
					end -- 3349
				) -- 3349
				__TS__Await(____try) -- 3288
				if ____hasReturned then -- 3288
					return ____awaiter_resolve(nil, ____returnValue) -- 3288
				end -- 3288
			end) -- 3288
		end -- 3287
	) -- 3287
	return {success = true, sessionId = session.id, taskId = taskId} -- 3352
end -- 3352
function buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3507
	local lines = {} -- 3508
	do -- 3508
		local i = 0 -- 3509
		while i < #questionnaire.schema.questions do -- 3509
			local question = questionnaire.schema.questions[i + 1] -- 3510
			local answer = __TS__ArrayFind( -- 3511
				answers, -- 3511
				function(____, item) return item.questionId == question.id end -- 3511
			) -- 3511
			local answerText = "已跳过" -- 3512
			if answer and answer.status == "answered" then -- 3512
				local parts = {} -- 3514
				do -- 3514
					local j = 0 -- 3515
					while j < #(answer.selectedOptionIds or ({})) do -- 3515
						local optionId = (answer.selectedOptionIds or ({}))[j + 1] -- 3516
						local option = __TS__ArrayFind( -- 3517
							question.options or ({}), -- 3517
							function(____, item) return item.id == optionId end -- 3517
						) -- 3517
						if option then -- 3517
							parts[#parts + 1] = option.label -- 3518
						end -- 3518
						j = j + 1 -- 3515
					end -- 3515
				end -- 3515
				if answer.otherText then -- 3515
					parts[#parts + 1] = answer.otherText -- 3520
				end -- 3520
				if answer.text then -- 3520
					parts[#parts + 1] = answer.text -- 3521
				end -- 3521
				answerText = #parts > 0 and table.concat(parts, "、") or "未填写" -- 3522
			end -- 3522
			lines[#lines + 1] = (question.prompt .. "\n") .. answerText -- 3524
			i = i + 1 -- 3509
		end -- 3509
	end -- 3509
	return table.concat(lines, "\n\n") -- 3526
end -- 3526
function ____exports.stopSessionTask(sessionId) -- 3700
	InputInbox.holdInputs(sessionId) -- 3701
	followup.publish(sessionId) -- 3702
	local session = getSessionItem(sessionId) -- 3703
	if not session or session.currentTaskId == nil then -- 3703
		return {success = false, message = "session task not found"} -- 3705
	end -- 3705
	if session.currentTaskFinalizing == true or finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3705
		return {success = false, message = "session task is finalizing"} -- 3708
	end -- 3708
	streamUpdates:clear(sessionId, session.currentTaskId, App.runningTime) -- 3710
	local normalizedSession = normalizeSessionRuntimeState(session) -- 3711
	local localControl = activeLocalAgentControls[session.currentTaskId] -- 3712
	if localControl ~= nil then -- 3712
		localControl:stop() -- 3714
		return {success = true, stopping = true} -- 3715
	end -- 3715
	local stopToken = activeStopTokens[session.currentTaskId] -- 3717
	if stopToken == nil then -- 3717
		if normalizedSession.currentTaskStatus == "STOPPED" then -- 3717
			return {success = true, recovered = true} -- 3720
		end -- 3720
		return {success = false, message = "task is not running"} -- 3722
	end -- 3722
	if stopToken.stopped then -- 3722
		return {success = true, stopping = true} -- 3725
	end -- 3725
	stopToken.stopped = true -- 3727
	stopToken.reason = getDefaultUseChineseResponse() and "用户已中断" or "stopped by user" -- 3728
	return {success = true, stopping = true} -- 3732
end -- 3700
function ____exports.listRunningSubAgents(request) -- 3815
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 3815
		local session = getSessionItem(request.sessionId) -- 3823
		if not session and request.projectRoot and request.projectRoot ~= "" then -- 3823
			session = getLatestMainSessionByProjectRoot(request.projectRoot) -- 3825
		end -- 3825
		if not session then -- 3825
			return ____awaiter_resolve(nil, {success = false, message = "session not found"}) -- 3825
		end -- 3825
		local rootSession = getRootSessionItem(session.id) -- 3830
		if not rootSession then -- 3830
			return ____awaiter_resolve(nil, {success = false, message = "root session not found"}) -- 3830
		end -- 3830
		local requestedStatus = __TS__StringTrim(sanitizeUTF8(toStr(request.status))) -- 3834
		local status = requestedStatus ~= "" and requestedStatus or "active_or_recent" -- 3835
		local limit = math.max( -- 3836
			1, -- 3836
			math.floor(tonumber(request.limit) or 5) -- 3836
		) -- 3836
		local offset = math.max( -- 3837
			0, -- 3837
			math.floor(tonumber(request.offset) or 0) -- 3837
		) -- 3837
		local query = __TS__StringTrim(sanitizeUTF8(toStr(request.query))) -- 3838
		local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE root_session_id = ? AND kind = 'sub'\n\t\tORDER BY id ASC", {rootSession.id}) or ({}) -- 3839
		local runningSessions = {} -- 3846
		do -- 3846
			local i = 0 -- 3847
			while i < #rows do -- 3847
				do -- 3847
					local current = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 3848
					if current.currentTaskStatus ~= "RUNNING" then -- 3848
						goto __continue759 -- 3850
					end -- 3850
					local spawnInfo = getSessionSpawnInfo(current) -- 3852
					runningSessions[#runningSessions + 1] = { -- 3853
						sessionId = current.id, -- 3854
						title = current.title, -- 3855
						parentSessionId = current.parentSessionId, -- 3856
						rootSessionId = current.rootSessionId, -- 3857
						status = "RUNNING", -- 3858
						currentTaskId = current.currentTaskId, -- 3859
						currentTaskStatus = current.currentTaskStatus or current.status, -- 3860
						goal = spawnInfo and spawnInfo.goal, -- 3861
						expectedOutput = spawnInfo and spawnInfo.expectedOutput, -- 3862
						filesHint = spawnInfo and spawnInfo.filesHint, -- 3863
						createdAt = current.createdAt, -- 3864
						updatedAt = current.updatedAt -- 3865
					} -- 3865
				end -- 3865
				::__continue759:: -- 3865
				i = i + 1 -- 3847
			end -- 3847
		end -- 3847
		local completedRecords = listSubAgentResultRecords(rootSession.projectRoot, rootSession.id) -- 3868
		local completedSessions = __TS__ArrayMap( -- 3869
			completedRecords, -- 3869
			function(____, record) return { -- 3869
				sessionId = record.sessionId, -- 3870
				title = record.title, -- 3871
				parentSessionId = record.parentSessionId, -- 3872
				rootSessionId = record.rootSessionId, -- 3873
				status = record.status, -- 3874
				goal = record.goal, -- 3875
				expectedOutput = record.expectedOutput, -- 3876
				filesHint = record.filesHint, -- 3877
				summary = readSubAgentResultSummary(rootSession.projectRoot, record.resultFilePath), -- 3878
				success = record.success, -- 3879
				cleared = record.cleared, -- 3880
				resultFilePath = record.resultFilePath, -- 3881
				artifactDir = record.artifactDir, -- 3882
				finishedAt = record.finishedAt, -- 3883
				createdAt = record.createdAtTs, -- 3884
				updatedAt = record.finishedAtTs -- 3885
			} end -- 3885
		) -- 3885
		local merged = {} -- 3887
		if status == "running" then -- 3887
			merged = runningSessions -- 3889
		elseif status == "done" then -- 3889
			merged = __TS__ArrayFilter( -- 3891
				completedSessions, -- 3891
				function(____, item) return item.status == "DONE" end -- 3891
			) -- 3891
		elseif status == "failed" then -- 3891
			merged = __TS__ArrayFilter( -- 3893
				completedSessions, -- 3893
				function(____, item) return item.status == "FAILED" end -- 3893
			) -- 3893
		elseif status == "stopped" then -- 3893
			merged = __TS__ArrayFilter( -- 3895
				completedSessions, -- 3895
				function(____, item) return item.status == "STOPPED" end -- 3895
			) -- 3895
		elseif status == "all" then -- 3895
			merged = __TS__ArrayConcat(runningSessions, completedSessions) -- 3897
		else -- 3897
			local runningKeys = {} -- 3899
			do -- 3899
				local i = 0 -- 3900
				while i < #runningSessions do -- 3900
					runningKeys[getSubAgentDisplayKey(runningSessions[i + 1])] = true -- 3901
					i = i + 1 -- 3900
				end -- 3900
			end -- 3900
			local latestCompletedByKey = {} -- 3903
			do -- 3903
				local i = 0 -- 3904
				while i < #completedSessions do -- 3904
					do -- 3904
						local item = completedSessions[i + 1] -- 3905
						local key = getSubAgentDisplayKey(item) -- 3906
						if runningKeys[key] then -- 3906
							goto __continue774 -- 3908
						end -- 3908
						local current = latestCompletedByKey[key] -- 3910
						if current == nil or item.updatedAt > current.updatedAt then -- 3910
							latestCompletedByKey[key] = item -- 3912
						end -- 3912
					end -- 3912
					::__continue774:: -- 3912
					i = i + 1 -- 3904
				end -- 3904
			end -- 3904
			local latestCompleted = {} -- 3915
			for ____, item in pairs(latestCompletedByKey) do -- 3916
				latestCompleted[#latestCompleted + 1] = item -- 3917
			end -- 3917
			merged = __TS__ArrayConcat(runningSessions, latestCompleted) -- 3919
		end -- 3919
		if query ~= "" then -- 3919
			merged = __TS__ArrayFilter( -- 3922
				merged, -- 3922
				function(____, item) return containsNormalizedText(item.title, query) or containsNormalizedText(item.goal or "", query) or containsNormalizedText(item.summary or "", query) end -- 3922
			) -- 3922
		end -- 3922
		__TS__ArraySort( -- 3928
			merged, -- 3928
			function(____, a, b) -- 3928
				if a.status == "RUNNING" and b.status ~= "RUNNING" then -- 3928
					return -1 -- 3929
				end -- 3929
				if a.status ~= "RUNNING" and b.status == "RUNNING" then -- 3929
					return 1 -- 3930
				end -- 3930
				if a.status == "RUNNING" or b.status == "RUNNING" then -- 3930
					return a.updatedAt > b.updatedAt and -1 or (a.updatedAt < b.updatedAt and 1 or 0) -- 3932
				end -- 3932
				return a.updatedAt > b.updatedAt and -1 or (a.updatedAt < b.updatedAt and 1 or 0) -- 3934
			end -- 3928
		) -- 3928
		local paged = __TS__ArraySlice(merged, offset, offset + limit) -- 3936
		return ____awaiter_resolve(nil, { -- 3936
			success = true, -- 3938
			rootSessionId = rootSession.id, -- 3939
			maxConcurrent = MAX_CONCURRENT_SUB_AGENTS, -- 3940
			status = status, -- 3941
			limit = limit, -- 3942
			offset = offset, -- 3943
			hasMore = offset + limit < #merged, -- 3944
			sessions = paged -- 3945
		}) -- 3945
	end) -- 3945
end -- 3815
QUESTIONNAIRE_DIR = ".agent/questionnaire" -- 284
PENDING_QUESTIONNAIRE_FILE = "pending.json" -- 285
SPAWN_INFO_FILE = "SPAWN.json" -- 286
local PENDING_HANDOFF_DIR = "pending-handoffs" -- 287
MAX_CONCURRENT_SUB_AGENTS = 4 -- 288
SUB_AGENT_MEMORY_ENTRY_MAX_CHARS = 1200 -- 289
SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS = 5 -- 290
activeStopTokens = {} -- 342
followup = { -- 345
	activeRuns = {}, -- 346
	deleting = {}, -- 347
	pendingWakes = 0, -- 348
	configs = {}, -- 349
	recovered = {}, -- 350
	bindings = {}, -- 351
	publish = nil, -- 352
	recover = nil, -- 353
	delivered = nil, -- 354
	dispatch = nil, -- 355
	settle = nil, -- 356
	submit = nil -- 357
} -- 357
followup.publish = function(sessionId) -- 362
	emitAgentSessionPatch( -- 363
		sessionId, -- 363
		{session = getSessionItem(sessionId)} -- 363
	) -- 363
end -- 362
followup.recover = function(session) -- 365
	if followup.recovered[session.id] or followup.activeRuns[session.id] then -- 365
		return -- 366
	end -- 366
	followup.recovered[session.id] = true -- 367
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 368
	local history = storage:readSessionState().messages -- 369
	for ____, input in ipairs(InputInbox.listInputs(session.id)) do -- 370
		local message = __TS__ArrayFind( -- 371
			history, -- 371
			function(____, item) return item.inputId == input.id end -- 371
		) -- 371
		if message then -- 371
			followup.delivered(session.id, message.taskId or session.currentTaskId or 0, input.id, message.afterStep or 0) -- 372
		end -- 372
	end -- 372
	InputInbox.recoverInputs(session.id) -- 374
end -- 365
followup.delivered = function(sessionId, taskId, inputId, step) -- 376
	local input = InputInbox.getInput(sessionId, inputId) -- 377
	if not input or input.status == "delivered" then -- 377
		return -- 378
	end -- 378
	local receipt = queryOne("SELECT message_id FROM agent.AgentSessionInput WHERE id=?", {inputId}) -- 379
	local messageId = type(receipt and receipt[1]) == "number" and receipt[1] > 0 and receipt[1] or nil -- 380
	if not messageId then -- 380
		if not DB:transaction({ -- 380
			{ -- 383
				("INSERT INTO " .. TABLE_MESSAGE) .. "(session_id,task_id,role,content,display_content,created_at,updated_at) VALUES(?,?,'user',?,'',?,?)", -- 383
				{{ -- 383
					sessionId, -- 383
					taskId, -- 383
					input.content, -- 383
					now(), -- 383
					now() -- 383
				}} -- 383
			}, -- 383
			{"UPDATE agent.AgentSessionInput SET message_id=last_insert_rowid(),delivered_step=?,status='delivered' WHERE id=?", {{step, inputId}}} -- 384
		}) then -- 384
			error( -- 385
				__TS__New(Error, "failed to commit input display"), -- 385
				0 -- 385
			) -- 385
		end -- 385
		local saved = queryOne("SELECT message_id FROM agent.AgentSessionInput WHERE id=?", {inputId}) -- 386
		messageId = saved and saved[1] -- 387
	else -- 387
		InputInbox.markDelivered(inputId, messageId, step) -- 388
	end -- 388
	__TS__Delete(followup.configs, inputId) -- 389
	emitAgentSessionPatch( -- 390
		sessionId, -- 390
		{ -- 390
			session = getSessionItem(sessionId), -- 390
			message = getMessageItem(messageId) -- 390
		} -- 390
	) -- 390
end -- 376
followup.dispatch = function(sessionId) -- 392
	local session = getSessionItem(sessionId) -- 393
	if not session or followup.activeRuns[sessionId] ~= nil or session.currentTaskFinalizing or getPendingQuestionnaire(sessionId) or followup.deleting[getSessionRootId(session)] or isProjectTaskAdmissionClosed(session.projectRoot) or session.currentTaskStatus == "RUNNING" then -- 393
		return nil -- 395
	end -- 395
	local input = InputInbox.listInputs(sessionId)[1] -- 396
	if input == nil then -- 396
		__TS__Delete(followup.bindings, sessionId) -- 397
		return nil -- 397
	end -- 397
	if input.held or input.status ~= "pending" then -- 397
		return nil -- 398
	end -- 398
	local binding = followup.bindings[sessionId] -- 399
	if binding == nil then -- 399
		InputInbox.holdInputs(sessionId) -- 400
		followup.publish(sessionId) -- 400
		return nil -- 400
	end -- 400
	local options = input.options -- 401
	local result -- 402
	if type(options.localAgentConfigId) == "number" then -- 402
		result = startLocalPrompt(sessionId, input.content, options.localAgentConfigId, input.id) -- 404
	else -- 404
		local ____startImmediatePrompt_6 = startImmediatePrompt -- 406
		local ____array_5 = __TS__SparseArrayNew(sessionId, input.content, options.disabledAgentTools, options.workMode) -- 406
		local ____options_llmConfigId_4 = options.llmConfigId -- 407
		if ____options_llmConfigId_4 == nil then -- 407
			____options_llmConfigId_4 = binding.llmConfigId -- 407
		end -- 407
		__TS__SparseArrayPush( -- 407
			____array_5, -- 407
			____options_llmConfigId_4, -- 407
			followup.configs[input.id] or binding.llmConfig, -- 407
			options.maxSteps, -- 407
			input.id -- 407
		) -- 407
		result = ____startImmediatePrompt_6(__TS__SparseArraySpread(____array_5)) -- 406
	end -- 406
	if not result.success then -- 406
		InputInbox.holdInputs(sessionId) -- 409
		followup.publish(sessionId) -- 409
	end -- 409
	return result -- 410
end -- 392
followup.settle = function(sessionId, taskId, succeeded) -- 412
	if followup.activeRuns[sessionId] ~= taskId then -- 412
		return -- 413
	end -- 413
	__TS__Delete(followup.activeRuns, sessionId) -- 414
	if not succeeded then -- 414
		InputInbox.holdInputs(sessionId) -- 415
	else -- 415
		DB:exec("UPDATE agent.AgentSessionInput SET delivery='queue' WHERE session_id=? AND status='pending'", {sessionId}) -- 418
	end -- 418
	followup.publish(sessionId) -- 420
	if succeeded then -- 420
		followup.pendingWakes = followup.pendingWakes + 1 -- 422
		Director.systemScheduler:schedule(function() -- 423
			do -- 423
				local ____try, ____error = pcall(function() -- 423
					followup.dispatch(sessionId) -- 423
				end) -- 423
				do -- 423
					followup.pendingWakes = followup.pendingWakes - 1 -- 423
				end -- 423
				if not ____try then -- 423
					error(____error, 0) -- 423
				end -- 423
			end -- 423
			return true -- 423
		end) -- 423
	end -- 423
end -- 412
function ____exports.sendLocalPrompt(sessionId, prompt, localAgentConfigId, submission) -- 431
	local ____opt_7 = getSessionItem(sessionId) -- 431
	if (____opt_7 and ____opt_7.kind) ~= "main" then -- 431
		return {success = false, message = "local Agent only supports main sessions"} -- 432
	end -- 432
	local id = tonumber(localAgentConfigId) -- 433
	if not id then -- 433
		return {success = false, message = "invalid local Agent config"} -- 434
	end -- 434
	return followup.submit( -- 435
		sessionId, -- 435
		prompt, -- 435
		{localAgentConfigId = id}, -- 435
		{localAgentConfigId = id}, -- 435
		submission -- 435
	) -- 435
end -- 431
followup.submit = function(sessionId, prompt, options, binding, submission) -- 437
	if submission ~= nil and type(submission) ~= "table" then -- 437
		return {success = false, message = "invalid input submission"} -- 438
	end -- 438
	local session = getSessionItem(sessionId) -- 439
	if not session then -- 439
		return {success = false, message = "session not found"} -- 440
	end -- 440
	if followup.deleting[getSessionRootId(session)] then -- 440
		return {success = false, message = "session is being deleted"} -- 441
	end -- 441
	if isProjectTaskAdmissionClosed(session.projectRoot) then -- 441
		return {success = false, message = "project task admission is closed"} -- 442
	end -- 442
	if session.kind ~= "main" then -- 442
		return startImmediatePrompt( -- 443
			sessionId, -- 443
			prompt, -- 443
			options.disabledAgentTools, -- 443
			options.workMode, -- 443
			options.llmConfigId, -- 443
			binding.llmConfig, -- 443
			options.maxSteps -- 443
		) -- 443
	end -- 443
	if (submission and submission.delivery) ~= nil and submission.delivery ~= "steer" and submission.delivery ~= "queue" then -- 443
		return {success = false, message = "invalid input delivery"} -- 444
	end -- 444
	if (submission and submission.requestId) ~= nil and (type(submission.requestId) ~= "string" or #submission.requestId > 128 or submission.requestId == "") then -- 444
		return {success = false, message = "invalid input request ID"} -- 445
	end -- 445
	do -- 445
		local function ____catch(____error) -- 445
			return true, { -- 494
				success = false, -- 494
				message = tostring(____error) -- 494
			} -- 494
		end -- 494
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 494
			followup.recover(session) -- 447
			followup.bindings[sessionId] = binding -- 448
			if submission and submission.action then -- 448
				if submission.action == "resume" and binding.llmConfig then -- 448
					for ____, item in ipairs(InputInbox.listInputs(sessionId)) do -- 451
						followup.configs[item.id] = binding.llmConfig -- 451
					end -- 451
				end -- 451
				InputInbox.mutateInput( -- 453
					sessionId, -- 453
					submission, -- 453
					normalizePromptTextSafe(prompt) -- 453
				) -- 453
				if submission.action == "cancel" and submission.inputId ~= nil then -- 453
					__TS__Delete(followup.configs, submission.inputId) -- 454
				end -- 454
				followup.publish(sessionId) -- 455
				local next = followup.dispatch(sessionId) -- 456
				return true, next or ({success = true, sessionId = sessionId, taskId = session.currentTaskId or 0}) -- 457
			end -- 457
			if getPendingQuestionnaire(sessionId) then -- 457
				return true, {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 459
			end -- 459
			if binding.localAgentConfigId ~= nil then -- 459
				local config = LocalAgent.getConfig(binding.localAgentConfigId) -- 461
				if not (config and config.verifiedAt) then -- 461
					return true, {success = false, message = "local Agent config is not verified"} -- 462
				end -- 462
			else -- 462
				local resolved = binding.llmConfig and ({success = true, config = binding.llmConfig}) or getLLMConfig(binding.llmConfigId) -- 464
				if not resolved.success then -- 464
					return true, {success = false, message = resolved.message} -- 465
				end -- 465
				local valid = validateAgentLLMConfig(resolved.config) -- 466
				if not valid.success then -- 466
					return true, valid -- 467
				end -- 467
			end -- 467
			local content = normalizePromptTextSafe(prompt) -- 469
			if content == "" then -- 469
				return true, {success = false, message = "prompt is empty"} -- 470
			end -- 470
			local pending = InputInbox.listInputs(sessionId) -- 471
			if followup.activeRuns[sessionId] == nil and session.currentTaskStatus ~= "RUNNING" and not session.currentTaskFinalizing and #pending == 0 then -- 471
				return true, binding.localAgentConfigId ~= nil and startLocalPrompt(sessionId, content, binding.localAgentConfigId) or startImmediatePrompt( -- 476
					sessionId, -- 478
					content, -- 478
					options.disabledAgentTools, -- 478
					options.workMode, -- 478
					options.llmConfigId, -- 479
					binding.llmConfig, -- 479
					options.maxSteps -- 479
				) -- 479
			end -- 479
			local requestId = submission and submission.requestId or (((("input-" .. tostring(sessionId)) .. "-") .. tostring(os.time())) .. "-") .. tostring(math.random(1, 1000000000)) -- 481
			local ____temp_21 = followup.activeRuns[sessionId] ~= nil -- 482
			if ____temp_21 then -- 482
				local ____opt_19 = activeStopTokens[session.currentTaskId or -1] -- 482
				____temp_21 = not (____opt_19 and ____opt_19.stopped) -- 482
			end -- 482
			local isActive = ____temp_21 -- 482
			local delivery = content ~= "/clear" and content ~= "/compact" and isActive and not binding.localAgentConfigId and (submission and submission.delivery) == "steer" and "steer" or "queue" -- 483
			local wasPaused = __TS__ArraySome( -- 484
				pending, -- 484
				function(____, item) return item.held end -- 484
			) -- 484
			local ____InputInbox_admitInput_27 = InputInbox.admitInput -- 485
			local ____sessionId_25 = sessionId -- 485
			local ____options_26 = options -- 485
			local ____temp_24 -- 485
			if delivery == "steer" then -- 485
				____temp_24 = session.currentTaskId -- 485
			else -- 485
				____temp_24 = nil -- 485
			end -- 485
			local input = ____InputInbox_admitInput_27( -- 485
				____sessionId_25, -- 485
				content, -- 485
				delivery, -- 485
				requestId, -- 485
				____options_26, -- 485
				____temp_24 -- 485
			) -- 485
			if wasPaused and delivery == "queue" then -- 485
				InputInbox.holdInputs(sessionId) -- 486
			end -- 486
			if input.status == "delivered" or input.status == "cancelled" then -- 486
				return true, {success = true, sessionId = sessionId, taskId = input.taskId or session.currentTaskId or 0} -- 487
			end -- 487
			if binding.llmConfig then -- 487
				followup.configs[input.id] = binding.llmConfig -- 488
			end -- 488
			local next = followup.dispatch(sessionId) -- 489
			if not next then -- 489
				followup.publish(sessionId) -- 492
			end -- 492
			return true, next or ({success = true, sessionId = sessionId, taskId = session.currentTaskId or 0}) -- 493
		end) -- 493
		if not ____try then -- 493
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 493
		end -- 493
		if ____hasReturned then -- 493
			return ____returnValue -- 446
		end -- 446
	end -- 446
end -- 437
activeLocalAgentControls = {} -- 496
finalizingSubSessionTaskIds = {} -- 497
activePromptRuns = 0 -- 498
streamUpdates = __TS__New( -- 500
	StreamUpdates, -- 500
	function(sessionId, taskId, step, value) -- 500
		local ____opt_28 = getSessionItem(sessionId) -- 500
		if (____opt_28 and ____opt_28.currentTaskId) ~= taskId then -- 500
			return -- 501
		end -- 501
		upsertStep( -- 502
			sessionId, -- 502
			taskId, -- 502
			step, -- 502
			"message", -- 502
			{status = "RUNNING", reason = value.content, reasoningContent = value.reasoningContent} -- 502
		) -- 502
		emitAgentSessionPatch( -- 505
			sessionId, -- 505
			{step = getStepItem(sessionId, taskId, step)} -- 505
		) -- 505
	end -- 500
) -- 500
streamFlushScheduled = false -- 507
--- Runtime ownership, including asynchronous completion after task status changes.
function ____exports.isRuntimeIdle() -- 520
	return followup.pendingWakes == 0 and activePromptRuns == 0 and #__TS__ObjectKeys(activeStopTokens) == 0 and #__TS__ObjectKeys(activeLocalAgentControls) == 0 and #__TS__ObjectKeys(finalizingSubSessionTaskIds) == 0 -- 521
end -- 520
SESSION_SELECT_COLUMNS = "id, project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_id, current_task_status, created_at, updated_at, metrics_json, work_mode" -- 526
now = function() return os.time() end -- 527
local function getTaskPrompt(taskId) -- 1048
	local row = queryOne(("SELECT prompt FROM " .. TABLE_TASK) .. " WHERE id = ?", {taskId}) -- 1049
	if not row or type(row[1]) ~= "string" then -- 1049
		return nil -- 1050
	end -- 1050
	return toStr(row[1]) -- 1051
end -- 1048
local function rebaseProjectRoot(projectRoot, oldRoot, newRoot) -- 1203
	if projectRoot == oldRoot then -- 1203
		return newRoot -- 1205
	end -- 1205
	for ____, separator in ipairs({"/", "\\"}) do -- 1207
		local prefix = oldRoot .. separator -- 1208
		if __TS__StringStartsWith(projectRoot, prefix) then -- 1208
			return newRoot .. __TS__StringSlice(projectRoot, #oldRoot) -- 1210
		end -- 1210
	end -- 1210
	return nil -- 1213
end -- 1203
handoffs = { -- 1433
	dir = function(self, projectRoot, memoryScope) -- 1434
		return Path(projectRoot, ".agent", memoryScope, PENDING_HANDOFF_DIR) -- 1435
	end, -- 1434
	write = function(self, projectRoot, memoryScope, value) -- 1437
		local dir = handoffs:dir(projectRoot, memoryScope) -- 1438
		if not Content:exist(dir) then -- 1438
			ensureDirRecursive(dir) -- 1440
		end -- 1440
		local path = Path(dir, value.id .. ".json") -- 1442
		if Content:exist(path) then -- 1442
			return true -- 1443
		end -- 1443
		local sequence = 1 -- 1444
		for ____, pending in ipairs(handoffs:list(projectRoot, memoryScope)) do -- 1445
			sequence = math.max(sequence, (pending.sequence or 0) + 1) -- 1446
		end -- 1446
		local text = safeJsonEncode(__TS__ObjectAssign({}, value, {sequence = sequence})) -- 1448
		if not text then -- 1448
			return false -- 1449
		end -- 1449
		local content = text .. "\n" -- 1450
		local tempPath = path .. ".tmp" -- 1451
		if not Content:save(tempPath, content) or not Content:move(tempPath, path) then -- 1451
			Content:remove(tempPath) -- 1453
			return false -- 1454
		end -- 1454
		Tools.sendWebIDEFileUpdate(path, true, content) -- 1456
		return true -- 1457
	end, -- 1437
	list = function(self, projectRoot, memoryScope) -- 1459
		local dir = handoffs:dir(projectRoot, memoryScope) -- 1460
		if not Content:exist(dir) or not Content:isdir(dir) then -- 1460
			return {} -- 1461
		end -- 1461
		local items = {} -- 1462
		for ____, rawPath in ipairs(Content:getFiles(dir)) do -- 1463
			do -- 1463
				local path = Content:isAbsolutePath(rawPath) and rawPath or Path(dir, rawPath) -- 1464
				if not __TS__StringEndsWith(path, ".json") or not Content:exist(path) then -- 1464
					goto __continue306 -- 1465
				end -- 1465
				local text = Content:load(path) -- 1466
				if type(text) ~= "string" or __TS__StringTrim(text) == "" then -- 1466
					goto __continue306 -- 1467
				end -- 1467
				local obj = safeJsonDecode(text) -- 1468
				if not obj or __TS__ArrayIsArray(obj) or type(obj) ~= "table" then -- 1468
					goto __continue306 -- 1469
				end -- 1469
				local value = obj -- 1470
				local sourceTaskId = tonumber(value.sourceTaskId) -- 1471
				local sourceSessionId = tonumber(value.sourceSessionId) -- 1472
				local id = sanitizeUTF8(toStr(value.id)) -- 1473
				local sourceTitle = sanitizeUTF8(toStr(value.sourceTitle)) -- 1474
				local message = sanitizeUTF8(toStr(value.message)) -- 1475
				local prompt = sanitizeUTF8(toStr(value.prompt)) -- 1476
				local goal = sanitizeUTF8(toStr(value.goal)) -- 1477
				local createdAt = sanitizeUTF8(toStr(value.createdAt)) -- 1478
				if not (sourceTaskId and sourceTaskId > 0) or not (sourceSessionId and sourceSessionId > 0) or id == "" or Path:getFilename(path) ~= id .. ".json" or createdAt == "" then -- 1478
					goto __continue306 -- 1481
				end -- 1481
				local ____id_66 = id -- 1484
				local ____sourceSessionId_67 = sourceSessionId -- 1485
				local ____sourceTitle_68 = sourceTitle -- 1486
				local ____sourceTaskId_69 = sourceTaskId -- 1487
				local ____message_70 = message -- 1488
				local ____prompt_71 = prompt -- 1489
				local ____goal_72 = goal -- 1490
				local ____sanitizeUTF8_result_73 = sanitizeUTF8(toStr(value.expectedOutput)) -- 1491
				local ____temp_74 = __TS__ArrayIsArray(value.filesHint) and __TS__ArrayMap( -- 1492
					__TS__ArrayFilter( -- 1493
						value.filesHint, -- 1493
						function(____, item) return type(item) == "string" end -- 1493
					), -- 1493
					function(____, item) return sanitizeUTF8(item) end -- 1493
				) or ({}) -- 1493
				local ____temp_75 = value.success == true -- 1495
				local ____temp_65 -- 1496
				if value.status == "DONE" or value.status == "STOPPED" or value.status == "FAILED" then -- 1496
					____temp_65 = value.status -- 1496
				else -- 1496
					____temp_65 = nil -- 1496
				end -- 1496
				items[#items + 1] = { -- 1483
					id = ____id_66, -- 1484
					sourceSessionId = ____sourceSessionId_67, -- 1485
					sourceTitle = ____sourceTitle_68, -- 1486
					sourceTaskId = ____sourceTaskId_69, -- 1487
					message = ____message_70, -- 1488
					prompt = ____prompt_71, -- 1489
					goal = ____goal_72, -- 1490
					expectedOutput = ____sanitizeUTF8_result_73, -- 1491
					filesHint = ____temp_74, -- 1492
					success = ____temp_75, -- 1495
					status = ____temp_65, -- 1496
					resultFilePath = sanitizeUTF8(toStr(value.resultFilePath)), -- 1497
					artifactDir = sanitizeUTF8(toStr(value.artifactDir)), -- 1498
					finishedAt = sanitizeUTF8(toStr(value.finishedAt)), -- 1499
					changeSet = decodeChangeSetSummary(value.changeSet), -- 1500
					handoffEvidence = decodeHandoffEvidence(value.handoffEvidence), -- 1501
					memoryEntry = decodeSubAgentMemoryEntry(value.memoryEntry), -- 1502
					completion = value.completion and not __TS__ArrayIsArray(value.completion) and type(value.completion) == "table" and normalizeAgentCompletionReport(value.completion) or nil, -- 1503
					createdAt = createdAt, -- 1506
					sequence = type(value.sequence) == "number" and value.sequence or nil -- 1507
				} -- 1507
			end -- 1507
			::__continue306:: -- 1507
		end -- 1507
		__TS__ArraySort( -- 1510
			items, -- 1510
			function(____, a, b) -- 1510
				local bySequence = (a.sequence or 0) - (b.sequence or 0) -- 1511
				if bySequence ~= 0 then -- 1511
					return bySequence -- 1512
				end -- 1512
				local left = (a.createdAt .. ":") .. a.id -- 1513
				local right = (b.createdAt .. ":") .. b.id -- 1514
				return left < right and -1 or (left > right and 1 or 0) -- 1515
			end -- 1510
		) -- 1510
		return items -- 1517
	end, -- 1459
	remove = function(self, projectRoot, memoryScope, id) -- 1519
		local path = Path( -- 1520
			handoffs:dir(projectRoot, memoryScope), -- 1520
			id .. ".json" -- 1520
		) -- 1520
		if Content:exist(path) then -- 1520
			if Content:remove(path) then -- 1520
				Tools.sendWebIDEFileUpdate(path, false, "") -- 1523
			end -- 1523
		end -- 1523
	end, -- 1519
	receipt = function(self, session, id, sink) -- 1527
		return Path( -- 1528
			handoffs:dir(session.projectRoot, session.memoryScope), -- 1528
			(id .. ".") .. sink -- 1528
		) -- 1528
	end, -- 1527
	mark = function(self, session, id, sink) -- 1530
		local receipt = handoffs:receipt(session, id, sink) -- 1531
		if not Content:exist(receipt) and not Content:save(receipt, "delivered") then -- 1531
			return false -- 1532
		end -- 1532
		local model = handoffs:receipt(session, id, "model") -- 1533
		local timeline = handoffs:receipt(session, id, "timeline") -- 1534
		if Content:exist(model) and Content:exist(timeline) then -- 1534
			handoffs:remove(session.projectRoot, session.memoryScope, id) -- 1536
			local path = Path( -- 1537
				handoffs:dir(session.projectRoot, session.memoryScope), -- 1537
				id .. ".json" -- 1537
			) -- 1537
			if not Content:exist(path) then -- 1537
				Content:remove(model) -- 1539
				Content:remove(timeline) -- 1540
			end -- 1540
		end -- 1540
		return true -- 1543
	end, -- 1530
	pending = function(self, session) -- 1545
		return __TS__ArrayMap( -- 1546
			__TS__ArrayFilter( -- 1546
				handoffs:list(session.projectRoot, session.memoryScope), -- 1546
				function(____, item) return not Content:exist(handoffs:receipt(session, item.id, "model")) end -- 1547
			), -- 1547
			function(____, item) -- 1548
				local ____encodeJson_110 = encodeJson -- 1549
				local ____item_sourceSessionId_104 = item.sourceSessionId -- 1550
				local ____item_sourceTaskId_105 = item.sourceTaskId -- 1551
				local ____clipTextToTokenBudget_result_106 = clipTextToTokenBudget(item.sourceTitle, 64) -- 1552
				local ____item_status_79 = item.status -- 1553
				if ____item_status_79 == nil then -- 1553
					local ____temp_78 -- 1553
					if item.success == true then -- 1553
						____temp_78 = "DONE" -- 1553
					else -- 1553
						local ____opt_76 = item.completion -- 1553
						____temp_78 = (____opt_76 and ____opt_76.outcome) == "partial" and "STOPPED" or "FAILED" -- 1553
					end -- 1553
					____item_status_79 = ____temp_78 -- 1553
				end -- 1553
				local ____opt_80 = item.completion -- 1553
				local ____temp_107 = ____opt_80 and ____opt_80.outcome -- 1554
				local ____clipTextToTokenBudget_result_108 = clipTextToTokenBudget(item.message, 450) -- 1555
				local ____opt_82 = item.handoffEvidence -- 1555
				if ____opt_82 ~= nil then -- 1555
					local ____opt_83 = item.handoffEvidence -- 1555
					if ____opt_83 ~= nil then -- 1555
						local ____opt_84 = item.handoffEvidence -- 1555
						____opt_83 = __TS__ArraySlice(____opt_84 and ____opt_84.modifiedFiles, 0, 8) -- 1555
					end -- 1555
					____opt_82 = __TS__ArrayMap( -- 1555
						____opt_83, -- 1555
						function(____, path) return clipTextToTokenBudget(path, 64) end -- 1557
					) -- 1557
				end -- 1557
				local ____opt_90 = item.handoffEvidence -- 1557
				local ____opt_88 = ____opt_90 and ____opt_90.lastBuild -- 1557
				local ____temp_109 = ____opt_88 and ____opt_88.result -- 1558
				local ____opt_92 = item.completion -- 1558
				if ____opt_92 ~= nil then -- 1558
					local ____opt_93 = item.completion -- 1558
					if ____opt_93 ~= nil then -- 1558
						local ____opt_94 = item.completion -- 1558
						____opt_93 = __TS__ArraySlice(____opt_94 and ____opt_94.validation, 0, 5) -- 1558
					end -- 1558
					____opt_92 = __TS__ArrayMap( -- 1558
						____opt_93, -- 1558
						function(____, entry) return { -- 1559
							kind = entry.kind, -- 1560
							result = entry.result, -- 1561
							evidence = __TS__ArrayMap( -- 1562
								__TS__ArraySlice(entry.evidence, 0, 2), -- 1562
								function(____, text) return clipTextToTokenBudget(text, 64) end -- 1562
							) -- 1562
						} end -- 1562
					) -- 1562
				end -- 1562
				local ____opt_98 = item.completion -- 1562
				if ____opt_98 ~= nil then -- 1562
					local ____opt_99 = item.completion -- 1562
					if ____opt_99 ~= nil then -- 1562
						local ____opt_100 = item.completion -- 1562
						____opt_99 = __TS__ArraySlice(____opt_100 and ____opt_100.knownIssues, 0, 4) -- 1562
					end -- 1562
					____opt_98 = __TS__ArrayMap( -- 1562
						____opt_99, -- 1562
						function(____, text) return clipTextToTokenBudget(text, 80) end -- 1564
					) -- 1564
				end -- 1564
				local result = table.concat( -- 1549
					__TS__StringSplit( -- 1549
						____encodeJson_110({ -- 1549
							sourceSessionId = ____item_sourceSessionId_104, -- 1550
							sourceTaskId = ____item_sourceTaskId_105, -- 1551
							title = ____clipTextToTokenBudget_result_106, -- 1552
							status = ____item_status_79, -- 1553
							outcome = ____temp_107, -- 1554
							summary = ____clipTextToTokenBudget_result_108, -- 1555
							changedFiles = ____opt_82, -- 1556
							lastBuild = ____temp_109, -- 1558
							validation = ____opt_92, -- 1559
							openIssues = ____opt_98, -- 1564
							resultFilePath = item.resultFilePath -- 1565
						}), -- 1565
						"<" -- 1566
					), -- 1566
					"\\u003c" -- 1566
				) -- 1566
				return { -- 1567
					id = (("sub_" .. tostring(item.sourceSessionId)) .. "_") .. tostring(item.sourceTaskId), -- 1568
					queueId = item.id, -- 1569
					content = ("<sub-agent-handoff>\n" .. result) .. "\n</sub-agent-handoff>" -- 1570
				} -- 1570
			end -- 1548
		) -- 1548
	end, -- 1545
	timelinePublished = function(self, session, item) -- 1574
		if not Content:exist(handoffs:receipt(session, item.id, "timeline")) and not handoffs:hasTimelineStep(session.id, item.sourceTaskId) then -- 1574
			return false -- 1576
		end -- 1576
		if not handoffs:mark(session, item.id, "timeline") then -- 1576
			Log("Warn", "[AgentSession] failed to acknowledge sub-agent handoff timeline id=" .. item.id) -- 1578
		end -- 1578
		return true -- 1580
	end, -- 1574
	hasTimelineStep = function(self, sessionId, sourceTaskId) -- 1582
		return queryOne(("SELECT id FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND tool = 'sub_agent_handoff'\n\t\t\t\tAND json_extract(result_json, '$.sourceTaskId') = ?\n\t\t\tLIMIT 1", {sessionId, sourceTaskId}) ~= nil -- 1583
	end -- 1582
} -- 1582
local function clearSessionAfterMessage(sessionId, message) -- 1826
	local removedStepRows = queryRows(((("SELECT id FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id IN (\n\t\t\tSELECT DISTINCT task_id FROM ") .. TABLE_MESSAGE) .. "\n\t\t\tWHERE session_id = ? AND id >= ? AND task_id > 0\n\t\t)", {sessionId, sessionId, message.id}) or ({}) -- 1827
	local removedStepIds = {} -- 1835
	do -- 1835
		local i = 0 -- 1836
		while i < #removedStepRows do -- 1836
			local row = removedStepRows[i + 1] -- 1837
			if type(row[1]) == "number" then -- 1837
				removedStepIds[#removedStepIds + 1] = row[1] -- 1839
			end -- 1839
			i = i + 1 -- 1836
		end -- 1836
	end -- 1836
	DB:exec(((("DELETE FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id IN (\n\t\t\tSELECT DISTINCT task_id FROM ") .. TABLE_MESSAGE) .. "\n\t\t\tWHERE session_id = ? AND id >= ? AND task_id > 0\n\t\t)", {sessionId, sessionId, message.id}) -- 1842
	DB:exec(("DELETE FROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND id > ?", {sessionId, message.id}) -- 1850
	return removedStepIds -- 1855
end -- 1826
local function truncatePersistedSessionBeforeLatestUserPrompt(session) -- 1858
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 1859
	local persisted = storage:readSessionState() -- 1860
	local userIndex = -1 -- 1861
	do -- 1861
		local i = #persisted.messages - 1 -- 1862
		while i >= 0 do -- 1862
			if isTaskInstruction(persisted.messages[i + 1]) then -- 1862
				userIndex = i -- 1864
				break -- 1865
			end -- 1865
			i = i - 1 -- 1862
		end -- 1862
	end -- 1862
	if userIndex < 0 then -- 1862
		return -- 1868
	end -- 1868
	local ____array_117 = __TS__SparseArrayNew(table.unpack(__TS__ArraySlice(persisted.messages, 0, userIndex))) -- 1868
	__TS__SparseArrayPush( -- 1868
		____array_117, -- 1868
		table.unpack(__TS__ArrayFilter( -- 1871
			__TS__ArraySlice(persisted.messages, userIndex + 1), -- 1871
			function(____, message) return message.handoffId ~= nil end -- 1871
		)) -- 1871
	) -- 1871
	local messages = {__TS__SparseArraySpread(____array_117)} -- 1869
	local lastConsolidatedIndex = math.min(persisted.lastConsolidatedIndex, userIndex) -- 1873
	local carryMessageIndex = type(persisted.carryMessageIndex) == "number" and persisted.carryMessageIndex >= 0 and persisted.carryMessageIndex < lastConsolidatedIndex and persisted.carryMessageIndex or nil -- 1874
	storage:writeSessionState(messages, lastConsolidatedIndex, carryMessageIndex) -- 1879
end -- 1858
local function listCurrentTaskCheckpoints(sessionId) -- 1891
	local session = getSessionItem(sessionId) -- 1892
	local taskId = session and session.currentTaskId -- 1893
	return taskId ~= nil and Tools.listCheckpoints(taskId) or ({}) -- 1894
end -- 1891
local function getAgentStepCount(sessionId, taskId) -- 2001
	local row = queryOne(("SELECT COUNT(*) FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ?\n\t\t\tAND tool NOT IN (?, ?, ?, ?, ?)", { -- 2002
		sessionId, -- 2007
		taskId, -- 2008
		"compress_memory", -- 2009
		"merge_memory", -- 2010
		"sub_agent_handoff", -- 2011
		"questionnaire_answer", -- 2012
		"message" -- 2013
	}) -- 2013
	return row and type(row[1]) == "number" and math.max(0, row[1]) or 0 -- 2016
end -- 2001
local function appendSystemStep(sessionId, taskId, tool, _systemType, reason, result, params, status) -- 2019
	if status == nil then -- 2019
		status = "DONE" -- 2027
	end -- 2027
	local step = getNextStepNumber(sessionId, taskId) -- 2029
	upsertStep( -- 2030
		sessionId, -- 2030
		taskId, -- 2030
		step, -- 2030
		tool, -- 2030
		{status = status, reason = reason, params = params, result = result} -- 2030
	) -- 2030
	return getStepItem(sessionId, taskId, step) -- 2036
end -- 2019
local function sanitizeStoredSteps(sessionId) -- 2103
	DB:exec( -- 2104
		((((((((("UPDATE " .. TABLE_STEP) .. "\n\t\tSET status = (\n\t\t\tCASE (\n\t\t\t\tSELECT status FROM ") .. TABLE_TASK) .. "\n\t\t\t\tWHERE id = ") .. TABLE_STEP) .. ".task_id\n\t\t\t)\n\t\t\t\tWHEN 'STOPPED' THEN 'STOPPED'\n\t\t\t\tELSE 'FAILED'\n\t\t\tEND\n\t\t),\n\t\tupdated_at = ?\n\t\tWHERE session_id = ?\n\t\t\tAND status IN ('PENDING', 'RUNNING')\n\t\t\tAND COALESCE((\n\t\t\t\tSELECT status FROM ") .. TABLE_TASK) .. "\n\t\t\t\tWHERE id = ") .. TABLE_STEP) .. ".task_id\n\t\t\t), '') <> 'RUNNING'", -- 2104
		{ -- 2122
			now(), -- 2122
			sessionId -- 2122
		} -- 2122
	) -- 2122
end -- 2103
function ____exports.listSessions(projectRoot) -- 2466
	local storage = requireAgentStorage() -- 2467
	if not storage.success then -- 2467
		return storage -- 2468
	end -- 2468
	if not isValidProjectRoot(projectRoot) then -- 2468
		return {success = false, message = "invalid projectRoot"} -- 2469
	end -- 2469
	local sessions = __TS__ArrayMap( -- 2470
		queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main' ORDER BY updated_at DESC, id DESC", {projectRoot}) or ({}), -- 2470
		function(____, row) return restorePendingQuestionnaireState(rowToSession(row)).session end -- 2474
	) -- 2474
	return {success = true, sessions = sessions} -- 2475
end -- 2466
function ____exports.deleteSessionsByProjectRoot(projectRoot) -- 2607
	if projectRoot == "" or not Content:isAbsolutePath(projectRoot) then -- 2607
		return {success = false, message = "invalid projectRoot"} -- 2609
	end -- 2609
	local rows = queryRows(("SELECT id FROM " .. TABLE_SESSION) .. " WHERE project_root = ?", {projectRoot}) or ({}) -- 2611
	for ____, row in ipairs(rows) do -- 2612
		local sessionId = type(row[1]) == "number" and row[1] or 0 -- 2613
		if sessionId > 0 then -- 2613
			deleteSessionRecords(sessionId) -- 2615
		end -- 2615
	end -- 2615
	return {success = true, deleted = #rows} -- 2618
end -- 2607
--- Delete a single main conversation, never its project or independent mains.
function ____exports.deleteSession(sessionId) -- 2622
	local owner = getSessionItem(sessionId) -- 2623
	if not owner or owner.kind ~= "main" then -- 2623
		return {success = false, message = "main session not found"} -- 2624
	end -- 2624
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. " WHERE id = ? OR (root_session_id = ? AND kind = 'sub')", {sessionId, sessionId}) -- 2625
	if not rows then -- 2625
		return {success = false, message = "failed to inspect session tree"} -- 2626
	end -- 2626
	local sessions = __TS__ArrayMap( -- 2627
		rows, -- 2627
		function(____, row) return rowToSession(row) end -- 2627
	) -- 2627
	for ____, session in ipairs(sessions) do -- 2628
		local taskId = session.currentTaskId -- 2629
		if followup.activeRuns[session.id] ~= nil or taskId ~= nil and (activeStopTokens[taskId] ~= nil or activeLocalAgentControls[taskId] ~= nil or finalizingSubSessionTaskIds[taskId] == true) then -- 2629
			return {success = false, message = "session task tree is still running"} -- 2631
		end -- 2631
	end -- 2631
	local completed = listSubAgentResultRecords(owner.projectRoot, owner.id) -- 2634
	for ____, session in ipairs(sessions) do -- 2637
		local scope = session.memoryScope -- 2638
		if scope == "main" or scope == "sessions/" .. tostring(session.id) or scope == "subagents/" .. tostring(session.id) then -- 2638
			local dir = Path(session.projectRoot, ".agent", scope) -- 2640
			if Content:exist(dir) and not Content:remove(dir) then -- 2640
				return {success = false, message = "failed to remove private session data"} -- 2641
			end -- 2641
		end -- 2641
		if scope == "main" then -- 2641
			for ____, relative in ipairs({ -- 2644
				AgentRuntimePolicy.getAgentPlanFile(scope), -- 2644
				AgentRuntimePolicy.getAgentProgressFile(scope) -- 2644
			}) do -- 2644
				local path = Path(session.projectRoot, relative) -- 2645
				if Content:exist(path) and not Content:remove(path) then -- 2645
					return {success = false, message = "failed to remove private session plan"} -- 2646
				end -- 2646
			end -- 2646
		end -- 2646
		if session.kind == "main" and not removePendingQuestionnaire(session) then -- 2646
			return {success = false, message = "failed to remove private session questionnaire"} -- 2649
		end -- 2649
	end -- 2649
	local deletedSessionIds = __TS__ArrayMap( -- 2651
		sessions, -- 2651
		function(____, session) return session.id end -- 2651
	) -- 2651
	for ____, record in ipairs(completed) do -- 2652
		local dir = Path( -- 2653
			owner.projectRoot, -- 2653
			".agent", -- 2653
			"subagents", -- 2653
			tostring(record.sessionId) -- 2653
		) -- 2653
		if Content:exist(dir) and not Content:remove(dir) then -- 2653
			return {success = false, message = "failed to remove completed sub-agent data"} -- 2654
		end -- 2654
		if __TS__ArrayIndexOf(deletedSessionIds, record.sessionId) < 0 then -- 2654
			deletedSessionIds[#deletedSessionIds + 1] = record.sessionId -- 2655
		end -- 2655
	end -- 2655
	for ____, session in ipairs(sessions) do -- 2657
		if session.currentTaskId ~= nil and session.currentTaskStatus == "WAITING_USER" then -- 2657
			Tools.setTaskStatus(session.currentTaskId, "STOPPED") -- 2659
		end -- 2659
		if not LocalAgent.deleteSession(session.id) or not deleteSessionRecords(session.id, false, false) then -- 2659
			return {success = false, message = "failed to delete private session records"} -- 2662
		end -- 2662
	end -- 2662
	for ____, session in ipairs(sessions) do -- 2667
		if session.currentTaskId ~= nil then -- 2667
			cleanupTaskHeavyData(session.currentTaskId, false) -- 2667
		end -- 2667
	end -- 2667
	for ____, record in ipairs(completed) do -- 2668
		if record.sourceTaskId > 0 then -- 2668
			cleanupTaskHeavyData(record.sourceTaskId, false) -- 2668
		end -- 2668
	end -- 2668
	for ____, id in ipairs(deletedSessionIds) do -- 2669
		emitSessionDeletedPatch(id, sessionId, owner.projectRoot) -- 2669
	end -- 2669
	Tools.sendWebIDERefreshTree() -- 2670
	return {success = true, deletedSessionIds = deletedSessionIds} -- 2671
end -- 2622
--- Own only this main's task tree until every runner has actually returned.
function ____exports.beginSessionDeletion(sessionId) -- 2675
	local owner = getSessionItem(sessionId) -- 2676
	if not owner or owner.kind ~= "main" then -- 2676
		return {success = false, message = "main session not found"} -- 2677
	end -- 2677
	if followup.deleting[sessionId] then -- 2677
		return {success = false, message = "session is being deleted"} -- 2678
	end -- 2678
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. " WHERE id = ? OR (root_session_id = ? AND kind = 'sub')", {sessionId, sessionId}) -- 2679
	if not rows then -- 2679
		return {success = false, message = "failed to inspect session tree"} -- 2680
	end -- 2680
	local sessions = __TS__ArrayMap( -- 2681
		rows, -- 2681
		function(____, row) return rowToSession(row) end -- 2681
	) -- 2681
	followup.deleting[sessionId] = true -- 2682
	for ____, session in ipairs(sessions) do -- 2683
		InputInbox.holdInputs(session.id) -- 2683
	end -- 2683
	local closed = false -- 2684
	local function poll() -- 2685
		if closed then -- 2685
			return {success = false, message = "deletion handle closed"} -- 2686
		end -- 2686
		local pending = false -- 2687
		for ____, original in ipairs(sessions) do -- 2688
			do -- 2688
				local current = getSessionItem(original.id) or original -- 2691
				local taskId = followup.activeRuns[original.id] or current.currentTaskId -- 2692
				if taskId == nil then -- 2692
					goto __continue517 -- 2693
				end -- 2693
				if finalizingSubSessionTaskIds[taskId] then -- 2693
					pending = true -- 2694
					goto __continue517 -- 2694
				end -- 2694
				if followup.activeRuns[original.id] ~= nil or activeStopTokens[taskId] ~= nil or activeLocalAgentControls[taskId] ~= nil then -- 2694
					pending = true -- 2696
					if activeStopTokens[taskId] == nil and activeLocalAgentControls[taskId] == nil then -- 2696
						goto __continue517 -- 2697
					end -- 2697
					local stopped = ____exports.stopSessionTask(original.id) -- 2698
					if not stopped.success then -- 2698
						return {success = false, message = stopped.message} -- 2699
					end -- 2699
				end -- 2699
			end -- 2699
			::__continue517:: -- 2699
		end -- 2699
		return {success = true, quiescent = not pending} -- 2702
	end -- 2685
	return { -- 2704
		success = true, -- 2705
		poll = poll, -- 2706
		finish = function() -- 2707
			local state = poll() -- 2708
			if not state.success then -- 2708
				return state -- 2709
			end -- 2709
			if not state.quiescent then -- 2709
				return {success = false, message = "session task tree is still stopping"} -- 2710
			end -- 2710
			return ____exports.deleteSession(sessionId) -- 2711
		end, -- 2707
		close = function() -- 2713
			if not closed then -- 2713
				closed = true -- 2713
				__TS__Delete(followup.deleting, sessionId) -- 2713
			end -- 2713
		end -- 2713
	} -- 2713
end -- 2675
function ____exports.renameSessionsByProjectRoot(oldRoot, newRoot) -- 2717
	if oldRoot == "" or newRoot == "" or not Content:isAbsolutePath(oldRoot) or not Content:isAbsolutePath(newRoot) then -- 2717
		return {success = false, message = "invalid projectRoot"} -- 2719
	end -- 2719
	local rows = queryRows("SELECT id, project_root, root_session_id FROM " .. TABLE_SESSION) or ({}) -- 2721
	local renamed = 0 -- 2722
	for ____, row in ipairs(rows) do -- 2723
		local sessionId = type(row[1]) == "number" and row[1] or 0 -- 2724
		local projectRoot = toStr(row[2]) -- 2725
		local nextProjectRoot = rebaseProjectRoot(projectRoot, oldRoot, newRoot) -- 2726
		if sessionId > 0 and nextProjectRoot then -- 2726
			local rootSessionId = type(row[3]) == "number" and row[3] > 0 and row[3] or sessionId -- 2728
			DB:exec( -- 2729
				("UPDATE " .. TABLE_SESSION) .. " SET project_root = ?, title = ?, updated_at = ? WHERE id = ?", -- 2729
				{ -- 2731
					nextProjectRoot, -- 2731
					Path:getFilename(nextProjectRoot), -- 2731
					now(), -- 2731
					sessionId -- 2731
				} -- 2731
			) -- 2731
			renamed = renamed + 1 -- 2733
		end -- 2733
	end -- 2733
	return {success = true, renamed = renamed} -- 2736
end -- 2717
function ____exports.getSession(sessionId, view) -- 2739
	local session = getSessionItem(sessionId) -- 2740
	if not session then -- 2740
		return {success = false, message = "session not found"} -- 2742
	end -- 2742
	if followup.activeRuns[sessionId] == nil then -- 2742
		followup.recover(session) -- 2744
	end -- 2744
	local restored = restorePendingQuestionnaireState(session) -- 2745
	local normalizedSession = normalizeSessionRuntimeState(restored.session) -- 2746
	local ____opt_145 = getSessionItem(sessionId) -- 2746
	normalizedSession.pendingInputs = ____opt_145 and ____opt_145.pendingInputs -- 2747
	local relatedSessions = listRelatedSessions(sessionId) -- 2748
	sanitizeStoredSteps(sessionId) -- 2749
	local firstMessageId = 0 -- 2750
	local hasEarlierMessages = false -- 2751
	if view then -- 2751
		local limit = math.max( -- 2753
			1, -- 2753
			math.min( -- 2753
				1000, -- 2753
				math.floor(view.recentRounds) -- 2753
			) -- 2753
		) -- 2753
		local requests = queryRows(("SELECT m.id FROM " .. TABLE_MESSAGE) .. " AS m WHERE m.session_id = ? AND m.role = 'user'\n    AND NOT EXISTS (SELECT 1 FROM agent.AgentSessionInput i WHERE i.message_id=m.id AND i.delivery='steer')\n\t\t\tORDER BY m.id DESC LIMIT ?", {sessionId, limit + 1}) or ({}) -- 2754
		if #requests > limit then -- 2754
			firstMessageId = requests[limit][1] -- 2760
			hasEarlierMessages = true -- 2761
		end -- 2761
	end -- 2761
	local messages = queryRows(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n\t\tFROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND id >= ?\n\t\tORDER BY id ASC", {sessionId, firstMessageId}) or ({}) -- 2764
	local steps = queryRows(((("SELECT id, session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at\n\t\tFROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ?\n\t\t\t") .. (view and view.currentTaskStepsOnly and "AND task_id = ?" or "")) .. "\n\t\t\tAND NOT (status IN ('FAILED', 'STOPPED') AND result_json = '')\n\t\tORDER BY task_id DESC, step ASC", view and view.currentTaskStepsOnly and ({sessionId, normalizedSession.currentTaskId or 0}) or ({sessionId})) or ({}) -- 2771
	local ____relatedSessions_152 = relatedSessions -- 2783
	local ____temp_151 -- 2784
	if normalizedSession.kind == "sub" then -- 2784
		____temp_151 = getSessionSpawnInfo(normalizedSession) -- 2784
	else -- 2784
		____temp_151 = nil -- 2784
	end -- 2784
	return { -- 2780
		success = true, -- 2781
		session = normalizedSession, -- 2782
		relatedSessions = ____relatedSessions_152, -- 2783
		spawnInfo = ____temp_151, -- 2784
		messages = __TS__ArrayMap( -- 2785
			messages, -- 2785
			function(____, row) return rowToMessage(row) end -- 2785
		), -- 2785
		hasEarlierMessages = hasEarlierMessages, -- 2786
		steps = __TS__ArrayMap( -- 2787
			steps, -- 2787
			function(____, row) return rowToStep(row) end -- 2787
		), -- 2787
		checkpoints = listCurrentTaskCheckpoints(sessionId), -- 2788
		pendingQuestionnaire = restored.questionnaire, -- 2789
		hasActivePlan = Content:exist(Path( -- 2790
			normalizedSession.projectRoot, -- 2790
			AgentRuntimePolicy.getAgentPlanFile(normalizedSession.memoryScope) -- 2790
		)) and Content:exist(Path( -- 2790
			normalizedSession.projectRoot, -- 2791
			AgentRuntimePolicy.getAgentProgressFile(normalizedSession.memoryScope) -- 2791
		)) -- 2791
	} -- 2791
end -- 2739
function ____exports.setWorkMode(sessionId, workMode) -- 2795
	local session = getSessionItem(sessionId) -- 2796
	if not session then -- 2796
		return {success = false, message = "session not found"} -- 2797
	end -- 2797
	if session.kind ~= "main" then -- 2797
		return {success = false, message = "Plan mode is only available for main sessions"} -- 2798
	end -- 2798
	if workMode ~= "code" and workMode ~= "plan" then -- 2798
		return {success = false, message = "invalid work mode"} -- 2799
	end -- 2799
	local normalizedSession = normalizeSessionRuntimeState(session) -- 2800
	if normalizedSession.currentTaskStatus == "RUNNING" or normalizedSession.currentTaskStatus == "WAITING_USER" then -- 2800
		return {success = false, message = "work mode cannot change while the session is running or waiting for user feedback"} -- 2802
	end -- 2802
	if getPendingQuestionnaire(sessionId) then -- 2802
		return {success = false, message = "complete the pending questionnaire before changing work mode"} -- 2805
	end -- 2805
	if normalizedSession.workMode ~= workMode then -- 2805
		DB:exec( -- 2808
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 2808
			{ -- 2808
				workMode, -- 2808
				now(), -- 2808
				sessionId -- 2808
			} -- 2808
		) -- 2808
	end -- 2808
	local updated = getSessionItem(sessionId) -- 2810
	emitAgentSessionPatch(sessionId, {session = updated}) -- 2811
	return { -- 2812
		success = true, -- 2812
		session = updated or __TS__ObjectAssign({}, normalizedSession, {workMode = workMode}) -- 2812
	} -- 2812
end -- 2795
function ____exports.continuePrompt(sessionId, disabledAgentTools, llmConfigId, llmConfig) -- 3115
	local session = getSessionItem(sessionId) -- 3116
	if session and followup.deleting[getSessionRootId(session)] then -- 3116
		return {success = false, message = "session is being deleted"} -- 3117
	end -- 3117
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3117
		return {success = false, message = "project task admission is closed"} -- 3118
	end -- 3118
	if not session then -- 3118
		return {success = false, message = "session not found"} -- 3120
	end -- 3120
	if getPendingQuestionnaire(sessionId) then -- 3120
		return {success = false, message = "complete the pending questionnaire before continuing"} -- 3122
	end -- 3122
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3122
		return {success = false, message = "session task is finalizing"} -- 3124
	end -- 3124
	if session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] ~= nil then -- 3124
		return {success = false, message = "session task is still stopping"} -- 3127
	end -- 3127
	if session.currentTaskStatus ~= "FAILED" and session.currentTaskStatus ~= "STOPPED" then -- 3127
		return {success = false, message = "session task is not continuable"} -- 3130
	end -- 3130
	if session.currentTaskId == nil then -- 3130
		return {success = false, message = "session task not found"} -- 3133
	end -- 3133
	local resolved = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3135
	if not resolved.success then -- 3135
		return {success = false, message = resolved.message} -- 3136
	end -- 3136
	followup.recover(session) -- 3137
	local previousBinding = followup.bindings[sessionId] -- 3138
	followup.bindings[sessionId] = {llmConfig = resolved.config, llmConfigId = llmConfigId} -- 3139
	local taskId = session.currentTaskId -- 3140
	local result = startPromptTask( -- 3141
		session, -- 3142
		"", -- 3143
		nil, -- 3144
		normalizeDisabledAgentTools(disabledAgentTools), -- 3145
		{ -- 3146
			workMode = session.workMode, -- 3147
			persistUserMessage = false, -- 3148
			resumeConversation = true, -- 3149
			existingTaskId = taskId, -- 3150
			initialStep = math.max( -- 3151
				0, -- 3151
				getNextStepNumber(session.id, taskId) - 1 -- 3151
			), -- 3151
			initialAgentStepCount = 0, -- 3155
			llmConfigId = llmConfigId, -- 3156
			llmConfig = resolved.config -- 3157
		} -- 3157
	) -- 3157
	if result.success then -- 3157
		for ____, input in ipairs(InputInbox.listInputs(sessionId)) do -- 3163
			followup.configs[input.id] = resolved.config -- 3163
		end -- 3163
		InputInbox.mutateInput(sessionId, {action = "resume"}, "") -- 3164
		followup.publish(sessionId) -- 3165
	elseif previousBinding ~= nil then -- 3165
		followup.bindings[sessionId] = previousBinding -- 3166
	else -- 3166
		__TS__Delete(followup.bindings, sessionId) -- 3167
	end -- 3167
	return result -- 3168
end -- 3115
function ____exports.finishSubSessionHandoff(sessionId, llmConfigId) -- 3355
	local session = getSessionItem(sessionId) -- 3356
	if not session then -- 3356
		return {success = false, message = "session not found"} -- 3358
	end -- 3358
	if session.kind ~= "sub" then -- 3358
		return {success = false, message = "only sub-agent sessions can be ended with handoff"} -- 3361
	end -- 3361
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3361
		return {success = false, message = "session task is finalizing"} -- 3364
	end -- 3364
	local normalizedSession = normalizeSessionRuntimeState(session) -- 3366
	if normalizedSession.currentTaskStatus == "RUNNING" or session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] ~= nil then -- 3366
		return {success = false, message = "stop the running sub-agent task before ending it with handoff"} -- 3371
	end -- 3371
	if normalizedSession.currentTaskStatus ~= "STOPPED" and normalizedSession.currentTaskStatus ~= "FAILED" then -- 3371
		return {success = false, message = "only stopped or failed sub-agent sessions can be ended with handoff"} -- 3374
	end -- 3374
	local disabledAgentTools = AgentToolRegistry.getAllowedToolsForRole("sub") -- 3376
	local prompt = getDefaultUseChineseResponse() and "请结束当前子任务并给出最终总结。不要再调用任何工具；用纯文本如实总结已完成内容、文件变更、验证状态和剩余问题。" or "End this sub task now and hand off the work already completed. Do not continue implementation, reading, searching, building, or validation. Use plain text only, without tools, to summarize completed work, file changes, validation status, and remaining issues from evidence already present in this session. Use outcome partial when unfinished, and do not claim unverified work as complete." -- 3377
	return startPromptTask( -- 3380
		session, -- 3380
		prompt, -- 3380
		nil, -- 3380
		disabledAgentTools, -- 3380
		{maxSteps = 1, forceSubAgentHandoff = true, llmConfigId = llmConfigId} -- 3380
	) -- 3380
end -- 3355
function ____exports.resendPrompt(sessionId, messageId, prompt, disabledAgentTools, workMode, llmConfigId) -- 3387
	local session = getSessionItem(sessionId) -- 3388
	if session and followup.deleting[getSessionRootId(session)] then -- 3388
		return {success = false, message = "session is being deleted"} -- 3389
	end -- 3389
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3389
		return {success = false, message = "project task admission is closed"} -- 3390
	end -- 3390
	if not session then -- 3390
		return {success = false, message = "session not found"} -- 3392
	end -- 3392
	if #InputInbox.listInputs(sessionId) > 0 then -- 3392
		return {success = false, message = "finish or remove pending messages before editing task history"} -- 3394
	end -- 3394
	if getPendingQuestionnaire(sessionId) then -- 3394
		return {success = false, message = "complete the pending questionnaire before resending a prompt"} -- 3395
	end -- 3395
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3395
		return {success = false, message = "session task is finalizing"} -- 3397
	end -- 3397
	if session.currentTaskStatus == "RUNNING" and session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] then -- 3397
		return {success = false, message = "session task is still running"} -- 3400
	end -- 3400
	local message = getMessageItem(messageId) -- 3402
	if not message or message.sessionId ~= sessionId or message.role ~= "user" then -- 3402
		return {success = false, message = "message not found"} -- 3404
	end -- 3404
	local latestUserRow = queryOne(("SELECT m.id FROM " .. TABLE_MESSAGE) .. " AS m\n  WHERE m.session_id = ? AND m.role = ? AND NOT EXISTS (\n   SELECT 1 FROM agent.AgentSessionInput i WHERE i.message_id=m.id AND i.delivery='steer')\n  ORDER BY m.id DESC LIMIT 1", {sessionId, "user"}) -- 3406
	local latestUserMessageId = latestUserRow and type(latestUserRow[1]) == "number" and latestUserRow[1] or 0 -- 3413
	if latestUserMessageId ~= messageId then -- 3413
		return {success = false, message = "only the latest user prompt can be edited"} -- 3415
	end -- 3415
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 3417
	if normalizedPrompt == "" then -- 3417
		return {success = false, message = "prompt is empty"} -- 3419
	end -- 3419
	local nextWorkMode = session.kind == "main" and normalizeWorkMode(workMode, session.workMode) or "code" -- 3421
	if session.workMode ~= nextWorkMode then -- 3421
		DB:exec( -- 3423
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 3423
			{ -- 3423
				nextWorkMode, -- 3423
				now(), -- 3423
				session.id -- 3423
			} -- 3423
		) -- 3423
		session.workMode = nextWorkMode -- 3424
	end -- 3424
	local removedStepIds = clearSessionAfterMessage(sessionId, message) -- 3426
	truncatePersistedSessionBeforeLatestUserPrompt(session) -- 3427
	local result = startPromptTask( -- 3428
		session, -- 3428
		normalizedPrompt, -- 3428
		messageId, -- 3428
		normalizeDisabledAgentTools(disabledAgentTools), -- 3428
		{workMode = nextWorkMode, llmConfigId = llmConfigId} -- 3428
	) -- 3428
	if result.success and #removedStepIds > 0 then -- 3428
		emitAgentSessionPatch(sessionId, {removedStepIds = removedStepIds}) -- 3430
	end -- 3430
	return result -- 3432
end -- 3387
local function buildQuestionnaireResumeQuery(questionnaire, answers, status) -- 3437
	if status == "dismissed" then -- 3437
		return ("用户关闭了 Plan 模式调查问卷“" .. questionnaire.schema.title) .. "”，没有作答。请把未作答视为用户反馈并继续当前任务；不要机械地重复同一份问卷。" -- 3443
	end -- 3443
	return (("用户提交了 Plan 模式调查问卷“" .. questionnaire.schema.title) .. "”的回答。\n\n") .. buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3445
end -- 3437
local function buildQuestionnaireAnswerResult(questionnaire, answers, status) -- 3448
	if status == "dismissed" then -- 3448
		return { -- 3454
			success = true, -- 3455
			status = "dismissed", -- 3456
			source = "user", -- 3457
			questionnaireId = questionnaire.id, -- 3458
			title = questionnaire.schema.title, -- 3459
			answers = {}, -- 3460
			responses = {}, -- 3461
			displayText = "用户关闭了调查问卷，未作答。", -- 3462
			guidance = "The user dismissed this questionnaire without answering. Treat that as authoritative feedback and continue with reasonable assumptions where possible. Do not repeat the same questionnaire mechanically; ask again only when a materially different unresolved decision prevents useful progress." -- 3463
		} -- 3463
	end -- 3463
	local responses = {} -- 3466
	do -- 3466
		local i = 0 -- 3467
		while i < #questionnaire.schema.questions do -- 3467
			do -- 3467
				local question = questionnaire.schema.questions[i + 1] -- 3468
				local answer = __TS__ArrayFind( -- 3469
					answers, -- 3469
					function(____, item) return item.questionId == question.id end -- 3469
				) -- 3469
				if not answer or answer.status == "skipped" then -- 3469
					responses[#responses + 1] = {questionId = question.id, prompt = question.prompt, status = "skipped"} -- 3471
					goto __continue669 -- 3476
				end -- 3476
				local selectedOptionLabels = {} -- 3478
				do -- 3478
					local j = 0 -- 3479
					while j < #(answer.selectedOptionIds or ({})) do -- 3479
						local optionId = (answer.selectedOptionIds or ({}))[j + 1] -- 3480
						local option = __TS__ArrayFind( -- 3481
							question.options or ({}), -- 3481
							function(____, item) return item.id == optionId end -- 3481
						) -- 3481
						if option then -- 3481
							selectedOptionLabels[#selectedOptionLabels + 1] = option.label -- 3482
						end -- 3482
						j = j + 1 -- 3479
					end -- 3479
				end -- 3479
				responses[#responses + 1] = { -- 3484
					questionId = question.id, -- 3485
					prompt = question.prompt, -- 3486
					status = "answered", -- 3487
					selectedOptionIds = answer.selectedOptionIds or ({}), -- 3488
					selectedOptionLabels = selectedOptionLabels, -- 3489
					otherText = answer.otherText, -- 3490
					text = answer.text -- 3491
				} -- 3491
			end -- 3491
			::__continue669:: -- 3491
			i = i + 1 -- 3467
		end -- 3467
	end -- 3467
	local ____questionnaire_id_234 = questionnaire.id -- 3498
	local ____questionnaire_schema_title_235 = questionnaire.schema.title -- 3499
	local ____answers_236 = answers -- 3500
	local ____responses_237 = responses -- 3501
	local ____buildQuestionnaireFeedbackDisplay_result_238 = buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3502
	local ____AgentRuntimePolicy_getAgentPlanFile_229 = AgentRuntimePolicy.getAgentPlanFile -- 3503
	local ____opt_227 = getSessionItem(questionnaire.sessionId) -- 3503
	local ____AgentRuntimePolicy_getAgentPlanFile_229_result_233 = ____AgentRuntimePolicy_getAgentPlanFile_229(____opt_227 and ____opt_227.memoryScope) -- 3503
	local ____AgentRuntimePolicy_getAgentProgressFile_232 = AgentRuntimePolicy.getAgentProgressFile -- 3503
	local ____opt_230 = getSessionItem(questionnaire.sessionId) -- 3503
	return { -- 3494
		success = true, -- 3495
		status = "answered", -- 3496
		source = "user", -- 3497
		questionnaireId = ____questionnaire_id_234, -- 3498
		title = ____questionnaire_schema_title_235, -- 3499
		answers = ____answers_236, -- 3500
		responses = ____responses_237, -- 3501
		displayText = ____buildQuestionnaireFeedbackDisplay_result_238, -- 3502
		guidance = ((("These questionnaire answers were submitted by the user and are authoritative. Incorporate them into " .. ____AgentRuntimePolicy_getAgentPlanFile_229_result_233) .. " and ") .. ____AgentRuntimePolicy_getAgentProgressFile_232(____opt_230 and ____opt_230.memoryScope)) .. " before finish; use ask_user again only if a material product decision remains unresolved." -- 3503
	} -- 3503
end -- 3448
local function replaceQuestionnaireToolResult(session, questionnaire, answers, status) -- 3529
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 3535
	local persisted = storage:readSessionState() -- 3536
	local messages = __TS__ArraySlice(persisted.messages) -- 3537
	local toolResultIndex = -1 -- 3538
	local existingResult -- 3539
	do -- 3539
		local i = #messages - 1 -- 3540
		while i >= 0 do -- 3540
			do -- 3540
				local message = messages[i + 1] -- 3541
				if message.role ~= "tool" or message.name ~= "ask_user" or type(message.content) ~= "string" then -- 3541
					goto __continue689 -- 3542
				end -- 3542
				local decoded = safeJsonDecode(message.content) -- 3543
				if not decoded or __TS__ArrayIsArray(decoded) or type(decoded) ~= "table" then -- 3543
					goto __continue689 -- 3544
				end -- 3544
				local row = decoded -- 3545
				if row.questionnaireId ~= questionnaire.id then -- 3545
					goto __continue689 -- 3546
				end -- 3546
				toolResultIndex = i -- 3547
				existingResult = row -- 3548
				break -- 3549
			end -- 3549
			::__continue689:: -- 3549
			i = i - 1 -- 3540
		end -- 3540
	end -- 3540
	local result = buildQuestionnaireAnswerResult(questionnaire, answers, status) -- 3551
	local guidance = {} -- 3552
	if type(existingResult and existingResult.guidance) == "string" and __TS__StringTrim(existingResult.guidance) ~= "" then -- 3552
		guidance[#guidance + 1] = existingResult.guidance -- 3554
	end -- 3554
	if type(result.guidance) == "string" and __TS__ArrayIndexOf(guidance, result.guidance) < 0 then -- 3554
		guidance[#guidance + 1] = result.guidance -- 3557
	end -- 3557
	result.guidance = table.concat(guidance, "\n") -- 3559
	if toolResultIndex < 0 then -- 3559
		messages[#messages + 1] = { -- 3561
			role = "user", -- 3562
			content = "Questionnaire response recovered after its original tool result was compacted:\n" .. encodeJson(result) -- 3563
		} -- 3563
		toolResultIndex = #messages - 1 -- 3565
	else -- 3565
		messages[toolResultIndex + 1] = __TS__ObjectAssign( -- 3567
			{}, -- 3567
			messages[toolResultIndex + 1], -- 3568
			{content = encodeJson(result)} -- 3567
		) -- 3567
	end -- 3567
	local pairStartIndex = toolResultIndex -- 3573
	local toolCallId = messages[toolResultIndex + 1].tool_call_id -- 3574
	if toolCallId and toolCallId ~= "" then -- 3574
		do -- 3574
			local i = toolResultIndex - 1 -- 3576
			while i >= 0 do -- 3576
				do -- 3576
					local message = messages[i + 1] -- 3577
					if message.role ~= "assistant" or not message.tool_calls then -- 3577
						goto __continue699 -- 3578
					end -- 3578
					if __TS__ArraySome( -- 3578
						message.tool_calls, -- 3579
						function(____, call) return call.id == toolCallId end -- 3579
					) then -- 3579
						pairStartIndex = i -- 3580
						break -- 3581
					end -- 3581
				end -- 3581
				::__continue699:: -- 3581
				i = i - 1 -- 3576
			end -- 3576
		end -- 3576
	end -- 3576
	local lastConsolidatedIndex = toolResultIndex < persisted.lastConsolidatedIndex and math.min(persisted.lastConsolidatedIndex, pairStartIndex) or persisted.lastConsolidatedIndex -- 3585
	local carryMessageIndex = type(persisted.carryMessageIndex) == "number" and persisted.carryMessageIndex < lastConsolidatedIndex and persisted.carryMessageIndex or nil -- 3588
	storage:writeSessionState(messages, lastConsolidatedIndex, carryMessageIndex) -- 3592
	upsertStep( -- 3594
		session.id, -- 3594
		questionnaire.taskId, -- 3594
		questionnaire.step, -- 3594
		"ask_user", -- 3594
		{status = "DONE", result = result} -- 3594
	) -- 3594
	local answerStep = getNextStepNumber(session.id, questionnaire.taskId) -- 3598
	upsertStep( -- 3599
		session.id, -- 3599
		questionnaire.taskId, -- 3599
		answerStep, -- 3599
		"questionnaire_answer", -- 3599
		{status = "DONE", result = result} -- 3599
	) -- 3599
	return {success = true, answerStep = answerStep, result = result} -- 3603
end -- 3529
function ____exports.cancelQuestionnaire(sessionId, questionnaireId, llmConfigId, llmConfig) -- 3606
	local session = getSessionItem(sessionId) -- 3607
	if session and followup.deleting[getSessionRootId(session)] then -- 3607
		return {success = false, message = "session is being deleted"} -- 3608
	end -- 3608
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3608
		return {success = false, message = "project task admission is closed"} -- 3609
	end -- 3609
	if not session then -- 3609
		return {success = false, message = "session not found"} -- 3610
	end -- 3610
	if session.kind ~= "main" then -- 3610
		return {success = false, message = "questionnaires are only available for main sessions"} -- 3611
	end -- 3611
	local questionnaire = getPendingQuestionnaire(sessionId) -- 3612
	if not questionnaire or questionnaire.id ~= questionnaireId then -- 3612
		return {success = false, message = "pending questionnaire not found or already handled"} -- 3614
	end -- 3614
	local llmConfigRes = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3616
	if not llmConfigRes.success then -- 3616
		return {success = false, message = llmConfigRes.message} -- 3617
	end -- 3617
	if not removePendingQuestionnaire(session) then -- 3617
		return {success = false, message = "failed to consume questionnaire file"} -- 3618
	end -- 3618
	local replaced = replaceQuestionnaireToolResult(session, questionnaire, {}, "dismissed") -- 3619
	if not replaced.success then -- 3619
		savePendingQuestionnaire(session, questionnaire) -- 3621
		return replaced -- 3622
	end -- 3622
	local t = now() -- 3624
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET work_mode = 'plan', updated_at = ? WHERE id = ?", {t, sessionId}) -- 3625
	session.workMode = "plan" -- 3626
	local result = startPromptTask( -- 3627
		session, -- 3627
		buildQuestionnaireResumeQuery(questionnaire, {}, "dismissed"), -- 3627
		nil, -- 3627
		{}, -- 3627
		{ -- 3627
			workMode = "plan", -- 3628
			persistUserMessage = false, -- 3629
			resumeConversation = true, -- 3630
			existingTaskId = questionnaire.taskId, -- 3631
			initialStep = replaced.answerStep, -- 3632
			initialAgentStepCount = getAgentStepCount(session.id, questionnaire.taskId), -- 3633
			llmConfig = llmConfigRes.config -- 3634
		} -- 3634
	) -- 3634
	if not result.success then -- 3634
		savePendingQuestionnaire(session, questionnaire) -- 3637
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 3638
		setSessionState(session.id, "WAITING_USER", questionnaire.taskId, "WAITING_USER") -- 3639
		emitAgentSessionPatch( -- 3640
			session.id, -- 3640
			{ -- 3640
				session = getSessionItem(session.id), -- 3641
				pendingQuestionnaire = questionnaire -- 3642
			} -- 3642
		) -- 3642
		return result -- 3644
	end -- 3644
	emitAgentSessionPatch( -- 3646
		sessionId, -- 3646
		{ -- 3646
			session = getSessionItem(sessionId), -- 3647
			pendingQuestionnaire = false -- 3648
		} -- 3648
	) -- 3648
	return result -- 3650
end -- 3606
function ____exports.respondQuestionnaire(sessionId, questionnaireId, answers, llmConfigId, llmConfig) -- 3653
	local session = getSessionItem(sessionId) -- 3654
	if session and followup.deleting[getSessionRootId(session)] then -- 3654
		return {success = false, message = "session is being deleted"} -- 3655
	end -- 3655
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3655
		return {success = false, message = "project task admission is closed"} -- 3656
	end -- 3656
	if not session then -- 3656
		return {success = false, message = "session not found"} -- 3657
	end -- 3657
	if session.kind ~= "main" then -- 3657
		return {success = false, message = "questionnaires are only available for main sessions"} -- 3658
	end -- 3658
	local questionnaire = getPendingQuestionnaire(sessionId) -- 3659
	if not questionnaire or questionnaire.id ~= questionnaireId then -- 3659
		return {success = false, message = "pending questionnaire not found"} -- 3660
	end -- 3660
	local validated = validateQuestionnaireAnswers(questionnaire.schema, answers) -- 3661
	if not validated.success then -- 3661
		return validated -- 3662
	end -- 3662
	local llmConfigRes = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3663
	if not llmConfigRes.success then -- 3663
		return {success = false, message = llmConfigRes.message} -- 3664
	end -- 3664
	local t = now() -- 3665
	if not removePendingQuestionnaire(session) then -- 3665
		return {success = false, message = "failed to consume questionnaire file"} -- 3666
	end -- 3666
	local replaced = replaceQuestionnaireToolResult(session, questionnaire, validated.answers, "answered") -- 3667
	if not replaced.success then -- 3667
		savePendingQuestionnaire(session, questionnaire) -- 3669
		return replaced -- 3670
	end -- 3670
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET work_mode = 'plan', updated_at = ? WHERE id = ?", {t, sessionId}) -- 3672
	session.workMode = "plan" -- 3673
	local result = startPromptTask( -- 3674
		session, -- 3674
		buildQuestionnaireResumeQuery(questionnaire, validated.answers, "answered"), -- 3674
		nil, -- 3674
		{}, -- 3674
		{ -- 3674
			workMode = "plan", -- 3675
			persistUserMessage = false, -- 3676
			resumeConversation = true, -- 3677
			existingTaskId = questionnaire.taskId, -- 3678
			initialStep = replaced.answerStep, -- 3679
			initialAgentStepCount = getAgentStepCount(session.id, questionnaire.taskId), -- 3680
			llmConfig = llmConfigRes.config -- 3681
		} -- 3681
	) -- 3681
	if not result.success then -- 3681
		savePendingQuestionnaire(session, questionnaire) -- 3684
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 3685
		setSessionState(session.id, "WAITING_USER", questionnaire.taskId, "WAITING_USER") -- 3686
		emitAgentSessionPatch( -- 3687
			session.id, -- 3687
			{ -- 3687
				session = getSessionItem(session.id), -- 3688
				pendingQuestionnaire = questionnaire -- 3689
			} -- 3689
		) -- 3689
		return result -- 3691
	end -- 3691
	emitAgentSessionPatch( -- 3693
		sessionId, -- 3693
		{ -- 3693
			session = getSessionItem(sessionId), -- 3694
			pendingQuestionnaire = false -- 3695
		} -- 3695
	) -- 3695
	return result -- 3697
end -- 3653
function ____exports.getCurrentTaskId(sessionId) -- 3735
	local ____opt_241 = getSessionItem(sessionId) -- 3735
	return ____opt_241 and ____opt_241.currentTaskId -- 3736
end -- 3735
--- Trusted host lifecycle only. Quiescent does not mean persisted or resumable.
function ____exports.beginProjectTaskQuiescence(sessionId) -- 3740
	local owner = getSessionItem(sessionId) -- 3741
	if not owner then -- 3741
		return {success = false, message = "session not found"} -- 3742
	end -- 3742
	local projectRoot = owner.projectRoot -- 3743
	local release = holdProjectTaskAdmission(projectRoot) -- 3744
	local closed = false -- 3745
	return { -- 3746
		success = true, -- 3747
		projectRoot = projectRoot, -- 3748
		close = function() -- 3749
			if not closed then -- 3749
				closed = true -- 3749
				release() -- 3749
			end -- 3749
		end, -- 3749
		poll = function() -- 3750
			if closed then -- 3750
				return {success = false, message = "quiescence handle closed"} -- 3751
			end -- 3751
			local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. " WHERE project_root = ? ORDER BY id ASC", {projectRoot}) -- 3752
			if not rows then -- 3752
				return {success = false, message = "failed to inspect project tasks"} -- 3753
			end -- 3753
			local pending = {} -- 3754
			for ____, row in ipairs(rows) do -- 3755
				do -- 3755
					local session = rowToSession(row) -- 3756
					local taskId = session.currentTaskId -- 3757
					if taskId == nil then -- 3757
						goto __continue739 -- 3758
					end -- 3758
					local finalizing = finalizingSubSessionTaskIds[taskId] == true -- 3759
					if not finalizing and activeStopTokens[taskId] == nil and session.currentTaskStatus ~= "RUNNING" then -- 3759
						goto __continue739 -- 3760
					end -- 3760
					local result = finalizing and ({success = false, message = "session task is finalizing"}) or ____exports.stopSessionTask(session.id) -- 3762
					local ____session_id_244 = session.id -- 3763
					local ____taskId_245 = taskId -- 3763
					local ____finalizing_246 = finalizing -- 3763
					local ____result_success_247 = result.success -- 3763
					local ____result_success_243 -- 3763
					if result.success then -- 3763
						____result_success_243 = nil -- 3763
					else -- 3763
						____result_success_243 = result.message -- 3763
					end -- 3763
					pending[#pending + 1] = { -- 3763
						sessionId = ____session_id_244, -- 3763
						taskId = ____taskId_245, -- 3763
						finalizing = ____finalizing_246, -- 3763
						stopRequested = ____result_success_247, -- 3763
						message = ____result_success_243 -- 3763
					} -- 3763
				end -- 3763
				::__continue739:: -- 3763
			end -- 3763
			return {success = true, quiescent = #pending == 0, pending = pending} -- 3767
		end -- 3750
	} -- 3750
end -- 3740
function ____exports.validateTaskAccess(sessionId, taskId) -- 3772
	local session = getSessionItem(sessionId) -- 3773
	if not session then -- 3773
		return {success = false, message = "session not found"} -- 3774
	end -- 3774
	if taskId <= 0 or __TS__ArrayIndexOf( -- 3774
		getSessionOperableTaskIds(sessionId), -- 3775
		taskId -- 3775
	) < 0 then -- 3775
		return {success = false, message = "task is not operable for this session"} -- 3776
	end -- 3776
	return {success = true, session = session} -- 3778
end -- 3772
function ____exports.validateCheckpointAccess(sessionId, checkpointId) -- 3781
	if checkpointId <= 0 then -- 3781
		return {success = false, message = "invalid checkpointId"} -- 3783
	end -- 3783
	local checkpoint = Tools.getCheckpoint(checkpointId) -- 3785
	if not checkpoint then -- 3785
		return {success = false, message = "checkpoint not found"} -- 3787
	end -- 3787
	local taskAccess = ____exports.validateTaskAccess(sessionId, checkpoint.taskId) -- 3789
	if not taskAccess.success then -- 3789
		return taskAccess -- 3790
	end -- 3790
	return {success = true, session = taskAccess.session, checkpoint = checkpoint} -- 3791
end -- 3781
function ____exports.listRunningSessions() -- 3794
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE current_task_status = ?\n\t\tORDER BY updated_at DESC, id DESC", {"RUNNING"}) or ({}) -- 3795
	local sessions = {} -- 3802
	do -- 3802
		local i = 0 -- 3803
		while i < #rows do -- 3803
			local session = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 3804
			if session.currentTaskStatus == "RUNNING" then -- 3804
				sessions[#sessions + 1] = session -- 3806
			end -- 3806
			i = i + 1 -- 3803
		end -- 3803
	end -- 3803
	return {success = true, sessions = sessions} -- 3809
end -- 3794
return ____exports -- 3794