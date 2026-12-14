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
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local __TS__ArrayConcat = ____lualib.__TS__ArrayConcat -- 1
local ____exports = {} -- 1
local scheduleStreamFlush, getDefaultUseChineseResponse, encodeJson, decodeJsonObject, decodeJsonFiles, decodeChangeSetSummary, decodeHandoffEvidence, takeUtf8Head, normalizeMemoryEntryEvidence, decodeSubAgentMemoryEntry, getTaskChangeSetSummary, summarizeHandoffResult, getTaskHandoffEvidence, reconcileCompletionWithHandoffEvidence, isValidProjectRoot, readForkInfo, rowToSession, rowToMessage, rowToStep, getQuestionnairePath, decodeQuestionnaireFile, getPendingQuestionnaire, restorePendingQuestionnaireState, savePendingQuestionnaire, removePendingQuestionnaire, publishQuestionnaire, getMessageItem, getStepItem, deleteMessageSteps, normalizeDisabledAgentTools, normalizeWorkMode, getSessionRow, getPendingSessionInputs, getSessionItem, getLatestMainSessionByProjectRoot, countRunningSubSessions, deleteSessionRecords, getSessionRootId, getRootSessionItem, listRelatedSessions, getSessionSpawnInfo, ensureDirRecursive, writeSpawnInfo, readSpawnInfo, getArtifactRelativeDir, getArtifactDir, readSubAgentResultSummary, buildStructuredSubAgentMemoryEntry, containsNormalizedText, getSubAgentDisplayKey, writeSubAgentResultFile, listSubAgentResultRecords, normalizePromptText, normalizePromptTextSafe, buildSubAgentPromptFallback, normalizeSessionRuntimeState, setSessionState, decodeSessionMetrics, mergeAgentMetrics, updateSessionMetrics, clearSessionTokenUsage, getInitialTokenUsage, setSessionStateForTaskEvent, insertMessage, updateMessage, updateUserMessageForTask, removeContinuableTaskSummary, upsertAssistantMessage, upsertStep, getNextStepNumber, appendHandoffSystemStep, finalizeTaskSteps, emitAgentSessionPatch, emitSessionDeletedPatch, flushPendingSubAgentHandoffs, applyEvent, spawnSubAgentSession, appendSubAgentHandoffStep, finalizeSubSession, stopClearedSubSession, startImmediatePrompt, startLocalPrompt, startPromptTask, buildQuestionnaireFeedbackDisplay, QUESTIONNAIRE_DIR, PENDING_QUESTIONNAIRE_FILE, SPAWN_INFO_FILE, MAX_CONCURRENT_SUB_AGENTS, SUB_AGENT_MEMORY_ENTRY_MAX_CHARS, SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS, activeStopTokens, followup, activeLocalAgentControls, finalizingSubSessionTaskIds, activePromptRuns, streamUpdates, streamFlushScheduled, SESSION_SELECT_COLUMNS, now, handoffs -- 1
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
local ____HistoryProjection = require("Agent.Runtime.HistoryProjection") -- 30
local sanitizeMessagesForLLMInput = ____HistoryProjection.sanitizeMessagesForLLMInput -- 30
local ____Utils = require("Agent.Utils") -- 31
local Log = ____Utils.Log -- 31
local clipTextToTokenBudget = ____Utils.clipTextToTokenBudget -- 31
local getLLMConfig = ____Utils.getLLMConfig -- 31
local normalizeAgentCompletionReport = ____Utils.normalizeAgentCompletionReport -- 31
local safeJsonDecode = ____Utils.safeJsonDecode -- 31
local safeJsonEncode = ____Utils.safeJsonEncode -- 31
local sanitizeUTF8 = ____Utils.sanitizeUTF8 -- 31
local validateAgentLLMConfig = ____Utils.validateAgentLLMConfig -- 31
local ____Questionnaire = require("Agent.Runtime.Questionnaire") -- 35
local validateQuestionnaireAnswers = ____Questionnaire.validateQuestionnaireAnswers -- 35
local ____Support = require("Agent.Storage.Support") -- 37
local getLastInsertRowId = ____Support.getLastInsertRowId -- 37
local queryOne = ____Support.queryOne -- 37
local queryRows = ____Support.queryRows -- 37
local toStr = ____Support.toStr -- 37
function ____exports.sendPrompt(sessionId, prompt, disabledAgentTools, workMode, llmConfigId, llmConfig, maxSteps, submission) -- 437
	return followup.submit( -- 439
		sessionId, -- 439
		prompt, -- 439
		{disabledAgentTools = disabledAgentTools, workMode = workMode, llmConfigId = llmConfigId, maxSteps = maxSteps}, -- 439
		{llmConfig = llmConfig, llmConfigId = llmConfigId}, -- 440
		submission -- 440
	) -- 440
end -- 437
function scheduleStreamFlush() -- 519
	if streamFlushScheduled or not streamUpdates:hasPending() then -- 519
		return -- 520
	end -- 520
	streamFlushScheduled = true -- 521
	Director.systemScheduler:schedule(function() -- 522
		streamUpdates:flushDue(App.runningTime) -- 523
		if streamUpdates:hasPending() then -- 523
			return false -- 524
		end -- 524
		streamFlushScheduled = false -- 525
		return true -- 526
	end) -- 522
end -- 522
function getDefaultUseChineseResponse() -- 540
	local zh = string.match(App.locale, "^zh") -- 541
	return zh ~= nil -- 542
end -- 542
function encodeJson(value) -- 545
	local text = safeJsonEncode(value) -- 546
	return text or "" -- 547
end -- 547
function decodeJsonObject(text) -- 550
	if text == "" then -- 550
		return nil -- 551
	end -- 551
	local value = safeJsonDecode(text) -- 552
	if value and not __TS__ArrayIsArray(value) and type(value) == "table" then -- 552
		return value -- 554
	end -- 554
	return nil -- 556
end -- 556
function decodeJsonFiles(text) -- 559
	if text == "" then -- 559
		return nil -- 560
	end -- 560
	local value = safeJsonDecode(text) -- 561
	if not value or not __TS__ArrayIsArray(value) then -- 561
		return nil -- 562
	end -- 562
	local files = {} -- 563
	do -- 563
		local i = 0 -- 564
		while i < #value do -- 564
			do -- 564
				local item = value[i + 1] -- 565
				if type(item) ~= "table" then -- 565
					goto __continue79 -- 566
				end -- 566
				files[#files + 1] = { -- 567
					path = sanitizeUTF8(toStr(item.path)), -- 568
					op = sanitizeUTF8(toStr(item.op)) -- 569
				} -- 569
			end -- 569
			::__continue79:: -- 569
			i = i + 1 -- 564
		end -- 564
	end -- 564
	return files -- 572
end -- 572
function decodeChangeSetSummary(value) -- 575
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 575
		return nil -- 576
	end -- 576
	local row = value -- 577
	if row.success ~= true then -- 577
		return nil -- 578
	end -- 578
	local taskId = type(row.taskId) == "number" and row.taskId or 0 -- 579
	if taskId <= 0 then -- 579
		return nil -- 580
	end -- 580
	local files = {} -- 581
	if __TS__ArrayIsArray(row.files) then -- 581
		do -- 581
			local i = 0 -- 583
			while i < #row.files do -- 583
				do -- 583
					local file = row.files[i + 1] -- 584
					if not file or __TS__ArrayIsArray(file) or type(file) ~= "table" then -- 584
						goto __continue87 -- 585
					end -- 585
					local fileRow = file -- 586
					local path = sanitizeUTF8(toStr(fileRow.path)) -- 587
					if path == "" then -- 587
						goto __continue87 -- 588
					end -- 588
					local checkpointIds = {} -- 589
					if __TS__ArrayIsArray(fileRow.checkpointIds) then -- 589
						do -- 589
							local j = 0 -- 591
							while j < #fileRow.checkpointIds do -- 591
								local checkpointId = type(fileRow.checkpointIds[j + 1]) == "number" and fileRow.checkpointIds[j + 1] or 0 -- 592
								if checkpointId > 0 then -- 592
									checkpointIds[#checkpointIds + 1] = checkpointId -- 593
								end -- 593
								j = j + 1 -- 591
							end -- 591
						end -- 591
					end -- 591
					local op = toStr(fileRow.op) -- 596
					files[#files + 1] = { -- 597
						path = path, -- 598
						op = (op == "create" or op == "delete" or op == "write") and op or "write", -- 599
						checkpointCount = type(fileRow.checkpointCount) == "number" and fileRow.checkpointCount or #checkpointIds, -- 600
						checkpointIds = checkpointIds -- 601
					} -- 601
				end -- 601
				::__continue87:: -- 601
				i = i + 1 -- 583
			end -- 583
		end -- 583
	end -- 583
	return { -- 605
		success = true, -- 606
		taskId = taskId, -- 607
		checkpointCount = type(row.checkpointCount) == "number" and row.checkpointCount or 0, -- 608
		filesChanged = type(row.filesChanged) == "number" and row.filesChanged or #files, -- 609
		files = files, -- 610
		latestCheckpointId = type(row.latestCheckpointId) == "number" and row.latestCheckpointId or nil, -- 611
		latestCheckpointSeq = type(row.latestCheckpointSeq) == "number" and row.latestCheckpointSeq or nil -- 612
	} -- 612
end -- 612
function decodeHandoffEvidence(value) -- 616
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 616
		return nil -- 617
	end -- 617
	local row = value -- 618
	local modifiedFiles = __TS__ArrayIsArray(row.modifiedFiles) and __TS__ArrayMap( -- 619
		__TS__ArrayFilter( -- 620
			row.modifiedFiles, -- 620
			function(____, item) return type(item) == "string" end -- 620
		), -- 620
		function(____, item) return sanitizeUTF8(item) end -- 620
	) or ({}) -- 620
	local lastBuild = nil -- 622
	if row.lastBuild and not __TS__ArrayIsArray(row.lastBuild) and type(row.lastBuild) == "table" then -- 622
		local build = row.lastBuild -- 624
		lastBuild = { -- 625
			result = build.result == "passed" and "passed" or "failed", -- 626
			path = sanitizeUTF8(toStr(build.path)), -- 627
			evidence = takeUtf8Head( -- 628
				sanitizeUTF8(toStr(build.evidence)), -- 628
				600 -- 628
			) -- 628
		} -- 628
	end -- 628
	local commands = {} -- 631
	if __TS__ArrayIsArray(row.commands) then -- 631
		do -- 631
			local i = 0 -- 633
			while i < #row.commands and #commands < 8 do -- 633
				do -- 633
					local raw = row.commands[i + 1] -- 634
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 634
						goto __continue101 -- 635
					end -- 635
					local item = raw -- 636
					commands[#commands + 1] = { -- 637
						mode = sanitizeUTF8(toStr(item.mode)), -- 638
						command = takeUtf8Head( -- 639
							sanitizeUTF8(toStr(item.command)), -- 639
							600 -- 639
						), -- 639
						result = item.result == "passed" and "passed" or "failed", -- 640
						evidence = takeUtf8Head( -- 641
							sanitizeUTF8(toStr(item.evidence)), -- 641
							600 -- 641
						) -- 641
					} -- 641
				end -- 641
				::__continue101:: -- 641
				i = i + 1 -- 633
			end -- 633
		end -- 633
	end -- 633
	local authoritativeSources = {} -- 645
	if __TS__ArrayIsArray(row.authoritativeSources) then -- 645
		do -- 645
			local i = 0 -- 647
			while i < #row.authoritativeSources and #authoritativeSources < 8 do -- 647
				do -- 647
					local raw = row.authoritativeSources[i + 1] -- 648
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 648
						goto __continue105 -- 649
					end -- 649
					local item = raw -- 650
					authoritativeSources[#authoritativeSources + 1] = { -- 651
						tool = "search_dora_doc", -- 652
						query = takeUtf8Head( -- 653
							sanitizeUTF8(toStr(item.query)), -- 653
							300 -- 653
						), -- 653
						source = sanitizeUTF8(toStr(item.source)), -- 654
						result = item.result == "passed" and "passed" or "failed" -- 655
					} -- 655
				end -- 655
				::__continue105:: -- 655
				i = i + 1 -- 647
			end -- 647
		end -- 647
	end -- 647
	return {modifiedFiles = modifiedFiles, lastBuild = lastBuild, commands = commands, authoritativeSources = authoritativeSources} -- 659
end -- 659
function takeUtf8Head(text, maxChars) -- 662
	if maxChars <= 0 or text == "" then -- 662
		return "" -- 663
	end -- 663
	local nextPos = utf8.offset(text, maxChars + 1) -- 664
	if nextPos == nil then -- 664
		return text -- 665
	end -- 665
	return string.sub(text, 1, nextPos - 1) -- 666
end -- 666
function normalizeMemoryEntryEvidence(value) -- 669
	local evidence = {} -- 670
	if not __TS__ArrayIsArray(value) then -- 670
		return evidence -- 671
	end -- 671
	do -- 671
		local i = 0 -- 672
		while i < #value and #evidence < SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS do -- 672
			do -- 672
				local item = __TS__StringTrim(sanitizeUTF8(toStr(value[i + 1]))) -- 673
				if item == "" then -- 673
					goto __continue113 -- 674
				end -- 674
				if __TS__ArrayIndexOf(evidence, item) < 0 then -- 674
					evidence[#evidence + 1] = item -- 676
				end -- 676
			end -- 676
			::__continue113:: -- 676
			i = i + 1 -- 672
		end -- 672
	end -- 672
	return evidence -- 679
end -- 679
function decodeSubAgentMemoryEntry(value) -- 682
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 682
		return nil -- 683
	end -- 683
	local row = value -- 684
	local sourceSessionId = type(row.sourceSessionId) == "number" and row.sourceSessionId or 0 -- 685
	local sourceTaskId = type(row.sourceTaskId) == "number" and row.sourceTaskId or 0 -- 686
	local content = takeUtf8Head( -- 687
		__TS__StringTrim(sanitizeUTF8(toStr(row.content))), -- 687
		SUB_AGENT_MEMORY_ENTRY_MAX_CHARS -- 687
	) -- 687
	if sourceSessionId <= 0 or sourceTaskId <= 0 or content == "" then -- 687
		return nil -- 688
	end -- 688
	return { -- 689
		sourceSessionId = sourceSessionId, -- 690
		sourceTaskId = sourceTaskId, -- 691
		content = content, -- 692
		evidence = normalizeMemoryEntryEvidence(row.evidence), -- 693
		createdAt = __TS__StringTrim(sanitizeUTF8(toStr(row.createdAt))) -- 694
	} -- 694
end -- 694
function getTaskChangeSetSummary(taskId) -- 698
	local summary = Tools.summarizeTaskChangeSet(taskId) -- 699
	return summary.success and summary or nil -- 700
end -- 700
function summarizeHandoffResult(result) -- 703
	local candidates = {result.output, result.message, result.state, result.phase} -- 704
	do -- 704
		local i = 0 -- 705
		while i < #candidates do -- 705
			local text = __TS__StringTrim(sanitizeUTF8(toStr(candidates[i + 1]))) -- 706
			if text ~= "" then -- 706
				return takeUtf8Head(text, 600) -- 707
			end -- 707
			i = i + 1 -- 705
		end -- 705
	end -- 705
	local messages = result.messages -- 709
	if __TS__ArrayIsArray(messages) and #messages > 0 then -- 709
		local parts = {} -- 711
		do -- 711
			local i = 0 -- 712
			while i < #messages and #parts < 4 do -- 712
				do -- 712
					local row = messages[i + 1] -- 713
					if not row or type(row) ~= "table" then -- 713
						goto __continue126 -- 714
					end -- 714
					local item = row -- 715
					local ____sanitizeUTF8_33 = sanitizeUTF8 -- 716
					local ____toStr_32 = toStr -- 716
					local ____item_message_30 = item.message -- 716
					if ____item_message_30 == nil then -- 716
						____item_message_30 = item.error -- 716
					end -- 716
					local ____item_message_30_31 = ____item_message_30 -- 716
					if ____item_message_30_31 == nil then -- 716
						____item_message_30_31 = item.file -- 716
					end -- 716
					local text = __TS__StringTrim(____sanitizeUTF8_33(____toStr_32(____item_message_30_31))) -- 716
					if text ~= "" then -- 716
						parts[#parts + 1] = text -- 717
					end -- 717
				end -- 717
				::__continue126:: -- 717
				i = i + 1 -- 712
			end -- 712
		end -- 712
		if #parts > 0 then -- 712
			return takeUtf8Head( -- 719
				table.concat(parts, "; "), -- 719
				600 -- 719
			) -- 719
		end -- 719
	end -- 719
	return result.success == true and "tool result success=true" or "tool result success=false" -- 721
end -- 721
function getTaskHandoffEvidence(taskId, changeSet) -- 724
	local ____opt_34 = changeSet -- 724
	local evidence = { -- 725
		modifiedFiles = ____opt_34 and __TS__ArrayMap( -- 726
			changeSet and changeSet.files, -- 726
			function(____, item) return item.path end -- 726
		) or ({}), -- 726
		commands = {}, -- 727
		authoritativeSources = {} -- 728
	} -- 728
	local rows = queryRows(("SELECT tool, status, params_json, result_json FROM " .. TABLE_STEP) .. "\n\t\tWHERE task_id = ? AND tool IN (?, ?, ?) ORDER BY step ASC", {taskId, "build", "execute_command", "search_dora_doc"}) or ({}) -- 730
	do -- 730
		local i = 0 -- 735
		while i < #rows do -- 735
			local tool = toStr(rows[i + 1][1]) -- 736
			local status = toStr(rows[i + 1][2]) -- 737
			local params = decodeJsonObject(toStr(rows[i + 1][3])) or ({}) -- 738
			local result = decodeJsonObject(toStr(rows[i + 1][4])) or ({}) -- 739
			local passed = status == "DONE" and result.success == true -- 740
			if tool == "build" then -- 740
				evidence.lastBuild = { -- 742
					result = passed and "passed" or "failed", -- 743
					path = __TS__StringTrim(sanitizeUTF8(toStr(params.path))), -- 744
					evidence = summarizeHandoffResult(result) -- 745
				} -- 745
			elseif tool == "execute_command" and #evidence.commands < 8 then -- 745
				local mode = __TS__StringTrim(sanitizeUTF8(toStr(params.mode))) -- 748
				local command = mode == "git" and toStr(params.command) or toStr(params.code) -- 749
				local ____evidence_commands_38 = evidence.commands -- 749
				____evidence_commands_38[#____evidence_commands_38 + 1] = { -- 750
					mode = mode, -- 751
					command = takeUtf8Head( -- 752
						__TS__StringTrim(sanitizeUTF8(command)), -- 752
						600 -- 752
					), -- 752
					result = passed and "passed" or "failed", -- 753
					evidence = summarizeHandoffResult(result) -- 754
				} -- 754
			elseif tool == "search_dora_doc" and #evidence.authoritativeSources < 8 then -- 754
				local ____evidence_authoritativeSources_39 = evidence.authoritativeSources -- 754
				____evidence_authoritativeSources_39[#____evidence_authoritativeSources_39 + 1] = { -- 757
					tool = "search_dora_doc", -- 758
					query = takeUtf8Head( -- 759
						__TS__StringTrim(sanitizeUTF8(toStr(params.pattern))), -- 759
						300 -- 759
					), -- 759
					source = __TS__StringTrim(sanitizeUTF8(toStr(params.docType or "dora-api"))), -- 760
					result = passed and "passed" or "failed" -- 761
				} -- 761
			end -- 761
			i = i + 1 -- 735
		end -- 735
	end -- 735
	return evidence -- 765
end -- 765
function reconcileCompletionWithHandoffEvidence(completion, evidence) -- 768
	local lastBuild = evidence.lastBuild -- 772
	if not lastBuild or lastBuild.result ~= "failed" then -- 772
		return completion -- 773
	end -- 773
	local validation = __TS__ArraySlice(completion.validation) -- 774
	local foundBuild = false -- 775
	do -- 775
		local i = 0 -- 776
		while i < #validation do -- 776
			do -- 776
				if validation[i + 1].kind ~= "build" then -- 776
					goto __continue140 -- 777
				end -- 777
				foundBuild = true -- 778
				validation[i + 1] = {kind = "build", result = "failed", evidence = {lastBuild.evidence}} -- 779
			end -- 779
			::__continue140:: -- 779
			i = i + 1 -- 776
		end -- 776
	end -- 776
	if not foundBuild then -- 776
		validation[#validation + 1] = {kind = "build", result = "failed", evidence = {lastBuild.evidence}} -- 786
	end -- 786
	local knownIssues = __TS__ArraySlice(completion.knownIssues) -- 788
	local issue = (("Latest recorded build failed" .. (lastBuild.path ~= "" and " for " .. lastBuild.path or "")) .. ": ") .. lastBuild.evidence -- 789
	if __TS__ArrayIndexOf(knownIssues, issue) < 0 then -- 789
		knownIssues[#knownIssues + 1] = issue -- 790
	end -- 790
	return __TS__ObjectAssign({}, completion, {outcome = completion.outcome == "completed" and "partial" or completion.outcome, validation = validation, knownIssues = knownIssues}) -- 791
end -- 791
function isValidProjectRoot(path) -- 799
	return path ~= "" and Content:isAbsolutePath(path) and Content:exist(path) and Content:isdir(path) -- 800
end -- 800
function readForkInfo(projectRoot, memoryScope) -- 803
	local path = Path(projectRoot, ".agent", memoryScope, "FORK.json") -- 804
	if not Content:exist(path) then -- 804
		return nil -- 805
	end -- 805
	local value = safeJsonDecode(Content:load(path)) -- 806
	if not value or type(value) ~= "table" then -- 806
		return nil -- 807
	end -- 807
	local record = value -- 808
	if type(record.sourceSessionId) ~= "number" or type(record.sourceMessageId) ~= "number" or type(record.sourceTitle) ~= "string" or type(record.sourceMessagePreview) ~= "string" or record.sourceMessageRole ~= "user" and record.sourceMessageRole ~= "assistant" or type(record.createdAt) ~= "number" or record.contextFormat ~= "visible-transcript-v1" then -- 808
		return nil -- 812
	end -- 812
	return record -- 813
end -- 813
function rowToSession(row) -- 816
	return { -- 817
		id = row[1], -- 818
		fork = readForkInfo( -- 819
			toStr(row[2]), -- 819
			toStr(row[7]) ~= "" and toStr(row[7]) or "main" -- 819
		), -- 819
		projectRoot = toStr(row[2]), -- 820
		title = toStr(row[3]), -- 821
		kind = toStr(row[4]) == "sub" and "sub" or "main", -- 822
		rootSessionId = type(row[5]) == "number" and row[5] > 0 and row[5] or row[1], -- 823
		parentSessionId = type(row[6]) == "number" and row[6] > 0 and row[6] or nil, -- 824
		memoryScope = toStr(row[7]) ~= "" and toStr(row[7]) or "main", -- 825
		status = toStr(row[8]), -- 826
		currentTaskId = type(row[9]) == "number" and row[9] > 0 and row[9] or nil, -- 827
		currentTaskStatus = toStr(row[10]), -- 828
		currentTaskFinalizing = type(row[9]) == "number" and row[9] > 0 and finalizingSubSessionTaskIds[row[9]] == true, -- 829
		createdAt = row[11], -- 830
		updatedAt = row[12], -- 831
		metrics = decodeSessionMetrics(toStr(row[13])), -- 832
		workMode = toStr(row[14]) == "plan" and "plan" or "code" -- 833
	} -- 833
end -- 833
function rowToMessage(row) -- 837
	local message = { -- 838
		id = row[1], -- 839
		sessionId = row[2], -- 840
		taskId = type(row[3]) == "number" and row[3] > 0 and row[3] or nil, -- 841
		role = toStr(row[4]), -- 842
		content = toStr(row[5]), -- 843
		createdAt = row[7], -- 844
		updatedAt = row[8] -- 845
	} -- 845
	local displayContent = toStr(row[6]) -- 847
	if displayContent ~= "" then -- 847
		message.displayContent = displayContent -- 848
	end -- 848
	local receipt = queryOne("SELECT delivery,delivered_step FROM agent.AgentSessionInput WHERE message_id=? AND status='delivered'", {message.id}) -- 849
	if (receipt and receipt[1]) == "steer" then -- 849
		message.inputKind = "steer" -- 850
		message.afterStep = type(receipt[2]) == "number" and receipt[2] or 0 -- 850
	end -- 850
	return message -- 851
end -- 851
function rowToStep(row) -- 854
	return { -- 855
		id = row[1], -- 856
		sessionId = row[2], -- 857
		taskId = row[3], -- 858
		step = row[4], -- 859
		tool = toStr(row[5]), -- 860
		status = toStr(row[6]), -- 861
		reason = toStr(row[7]), -- 862
		reasoningContent = toStr(row[8]), -- 863
		params = decodeJsonObject(toStr(row[9])), -- 864
		result = decodeJsonObject(toStr(row[10])), -- 865
		checkpointId = type(row[11]) == "number" and row[11] > 0 and row[11] or nil, -- 866
		checkpointSeq = type(row[12]) == "number" and row[12] > 0 and row[12] or nil, -- 867
		files = decodeJsonFiles(toStr(row[13])), -- 868
		createdAt = row[14], -- 869
		updatedAt = row[15] -- 870
	} -- 870
end -- 870
function getQuestionnairePath(session) -- 874
	local dir = session.memoryScope == "main" and QUESTIONNAIRE_DIR or (".agent/" .. session.memoryScope) .. "/questionnaire" -- 875
	return Path(session.projectRoot, dir, PENDING_QUESTIONNAIRE_FILE) -- 876
end -- 876
function decodeQuestionnaireFile(text) -- 879
	local value = decodeJsonObject(text) -- 880
	if not value then -- 880
		return nil -- 881
	end -- 881
	local schema = value.schema -- 882
	local id = type(value.id) == "number" and value.id or 0 -- 883
	local sessionId = type(value.sessionId) == "number" and value.sessionId or 0 -- 884
	local taskId = type(value.taskId) == "number" and value.taskId or 0 -- 885
	local step = type(value.step) == "number" and value.step or 0 -- 886
	local createdAt = type(value.createdAt) == "number" and value.createdAt or 0 -- 887
	if id <= 0 or sessionId <= 0 or taskId <= 0 or step <= 0 or createdAt <= 0 or not schema or not __TS__ArrayIsArray(schema.questions) then -- 887
		return nil -- 889
	end -- 889
	return { -- 891
		id = id, -- 891
		sessionId = sessionId, -- 891
		taskId = taskId, -- 891
		step = step, -- 891
		status = "PENDING", -- 891
		schema = schema, -- 891
		createdAt = createdAt -- 891
	} -- 891
end -- 891
function getPendingQuestionnaire(sessionId) -- 894
	local session = getSessionItem(sessionId) -- 895
	if not session or session.kind ~= "main" then -- 895
		return nil -- 896
	end -- 896
	local path = getQuestionnairePath(session) -- 897
	if not Content:exist(path) then -- 897
		return nil -- 898
	end -- 898
	local questionnaire = decodeQuestionnaireFile(sanitizeUTF8(Content:load(path))) -- 899
	return (questionnaire and questionnaire.sessionId) == sessionId and questionnaire or nil -- 900
end -- 900
function restorePendingQuestionnaireState(session) -- 903
	local questionnaire = getPendingQuestionnaire(session.id) -- 904
	if not questionnaire then -- 904
		return {session = session} -- 905
	end -- 905
	if session.workMode ~= "plan" or session.status ~= "WAITING_USER" or session.currentTaskId ~= questionnaire.taskId or session.currentTaskStatus ~= "WAITING_USER" then -- 905
		local t = now() -- 912
		DB:exec(("UPDATE " .. TABLE_SESSION) .. "\n\t\t\tSET work_mode = 'plan', status = 'WAITING_USER', current_task_id = ?, current_task_status = 'WAITING_USER', updated_at = ?\n\t\t\tWHERE id = ?", {questionnaire.taskId, t, session.id}) -- 913
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 919
		local restored = getSessionItem(session.id) -- 920
		if restored then -- 920
			session = restored -- 921
		end -- 921
	end -- 921
	return {session = session, questionnaire = questionnaire} -- 923
end -- 923
function savePendingQuestionnaire(session, questionnaire) -- 926
	local dir = Path:getPath(getQuestionnairePath(session)) -- 927
	if not Content:exist(dir) and not Content:mkdir(dir) then -- 927
		return false -- 928
	end -- 928
	local path = getQuestionnairePath(session) -- 929
	local tempPath = path .. ".tmp" -- 930
	local backupPath = path .. ".bak" -- 931
	Content:remove(tempPath) -- 932
	Content:remove(backupPath) -- 933
	if not Content:save( -- 933
		tempPath, -- 934
		encodeJson(questionnaire) -- 934
	) then -- 934
		return false -- 934
	end -- 934
	local hadOriginal = Content:exist(path) -- 935
	if hadOriginal and not Content:move(path, backupPath) then -- 935
		Content:remove(tempPath) -- 937
		return false -- 938
	end -- 938
	if Content:move(tempPath, path) then -- 938
		Content:remove(backupPath) -- 941
		Tools.sendWebIDEFileUpdate( -- 942
			path, -- 942
			true, -- 942
			encodeJson(questionnaire) -- 942
		) -- 942
		return true -- 943
	end -- 943
	Content:remove(tempPath) -- 945
	if hadOriginal and Content:exist(backupPath) then -- 945
		Content:move(backupPath, path) -- 947
	end -- 947
	return false -- 949
end -- 949
function removePendingQuestionnaire(session) -- 952
	local path = getQuestionnairePath(session) -- 953
	if not Content:exist(path) then -- 953
		return true -- 954
	end -- 954
	local questionnaire = decodeQuestionnaireFile(sanitizeUTF8(Content:load(path))) -- 955
	if questionnaire and questionnaire.sessionId ~= session.id then -- 955
		return false -- 956
	end -- 956
	if not Content:remove(path) then -- 956
		return false -- 957
	end -- 957
	Tools.sendWebIDEFileUpdate(path, false, "") -- 958
	return true -- 959
end -- 959
function publishQuestionnaire(request) -- 962
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 962
		local session = getSessionItem(request.sessionId) -- 968
		if not session or session.kind ~= "main" then -- 968
			return ____awaiter_resolve(nil, {success = false, message = "main session not found"}) -- 968
		end -- 968
		local pendingPath = getQuestionnairePath(session) -- 970
		if Content:exist(pendingPath) then -- 970
			return ____awaiter_resolve(nil, {success = false, message = "session already has a pending questionnaire"}) -- 970
		end -- 970
		local questionnaire = { -- 972
			id = request.taskId, -- 973
			sessionId = request.sessionId, -- 974
			taskId = request.taskId, -- 975
			step = request.step, -- 976
			status = "PENDING", -- 977
			schema = request.schema, -- 978
			createdAt = now() -- 979
		} -- 979
		if not savePendingQuestionnaire(session, questionnaire) then -- 979
			return ____awaiter_resolve(nil, {success = false, message = "failed to publish questionnaire file"}) -- 979
		end -- 979
		return ____awaiter_resolve(nil, {success = true, questionnaireId = questionnaire.id}) -- 979
	end) -- 979
end -- 979
function getMessageItem(messageId) -- 987
	local row = queryOne(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n\t\tFROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE id = ?", {messageId}) -- 988
	return row and rowToMessage(row) or nil -- 994
end -- 994
function getStepItem(sessionId, taskId, step) -- 997
	local row = queryOne(("SELECT id, session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at\n\t\tFROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND step = ?", {sessionId, taskId, step}) -- 998
	return row and rowToStep(row) or nil -- 1004
end -- 1004
function deleteMessageSteps(sessionId, taskId) -- 1007
	local rows = queryRows(("SELECT id FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND tool = ?", {sessionId, taskId, "message"}) or ({}) -- 1008
	local ids = {} -- 1013
	do -- 1013
		local i = 0 -- 1014
		while i < #rows do -- 1014
			local row = rows[i + 1] -- 1015
			if type(row[1]) == "number" then -- 1015
				ids[#ids + 1] = row[1] -- 1017
			end -- 1017
			i = i + 1 -- 1014
		end -- 1014
	end -- 1014
	if #ids > 0 then -- 1014
		DB:exec(("DELETE FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND task_id = ? AND tool = ?", {sessionId, taskId, "message"}) -- 1021
	end -- 1021
	return ids -- 1027
end -- 1027
function normalizeDisabledAgentTools(value) -- 1030
	if not __TS__ArrayIsArray(value) then -- 1030
		return {} -- 1031
	end -- 1031
	local tools = {} -- 1032
	do -- 1032
		local i = 0 -- 1033
		while i < #value do -- 1033
			do -- 1033
				local name = value[i + 1] -- 1034
				if name == "edit_file" and __TS__ArrayIndexOf(tools, "write_file") < 0 then -- 1034
					tools[#tools + 1] = "write_file" -- 1035
				end -- 1035
				if name == "delete_file" then -- 1035
					name = "edit_file" -- 1036
				end -- 1036
				if name == "glob_files" then -- 1036
					name = "grep_files" -- 1037
				end -- 1037
				if name == "spawn_sub_agent" or name == "list_sub_agents" then -- 1037
					name = "spawn_agent" -- 1038
				end -- 1038
				if type(name) ~= "string" or not AgentToolRegistry.isKnownToolName(name) then -- 1038
					goto __continue189 -- 1039
				end -- 1039
				if __TS__ArrayIndexOf(tools, name) < 0 then -- 1039
					tools[#tools + 1] = name -- 1040
				end -- 1040
			end -- 1040
			::__continue189:: -- 1040
			i = i + 1 -- 1033
		end -- 1033
	end -- 1033
	return tools -- 1042
end -- 1042
function normalizeWorkMode(value, fallback) -- 1045
	if fallback == nil then -- 1045
		fallback = "code" -- 1045
	end -- 1045
	return value == "plan" and "plan" or (value == "code" and "code" or fallback) -- 1046
end -- 1046
function getSessionRow(sessionId) -- 1049
	return queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE id = ?", {sessionId}) -- 1050
end -- 1050
function getPendingSessionInputs(sessionId) -- 1058
	return __TS__ArrayMap( -- 1061
		__TS__ArrayFilter( -- 1061
			InputInbox.listInputs(sessionId), -- 1061
			function(____, item) return item.status ~= "delivering" end -- 1061
		), -- 1061
		function(____, item) return { -- 1062
			id = item.id, -- 1062
			content = item.content, -- 1062
			delivery = item.delivery, -- 1062
			held = item.held, -- 1062
			status = item.status -- 1062
		} end -- 1062
	) -- 1062
end -- 1062
function getSessionItem(sessionId) -- 1065
	local row = getSessionRow(sessionId) -- 1066
	if not row then -- 1066
		return nil -- 1067
	end -- 1067
	local session = rowToSession(row) -- 1068
	session.pendingInputs = getPendingSessionInputs(session.id) -- 1069
	return session -- 1070
end -- 1070
function getLatestMainSessionByProjectRoot(projectRoot) -- 1079
	if not isValidProjectRoot(projectRoot) then -- 1079
		return nil -- 1080
	end -- 1080
	local row = queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main'\n\t\tORDER BY updated_at DESC, id DESC\n\t\tLIMIT 1", {projectRoot}) -- 1081
	if not row then -- 1081
		return nil -- 1089
	end -- 1089
	local session = rowToSession(row) -- 1090
	session.pendingInputs = getPendingSessionInputs(session.id) -- 1091
	return session -- 1092
end -- 1092
function countRunningSubSessions(rootSessionId) -- 1095
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE root_session_id = ? AND kind = 'sub'\n\t\tORDER BY id ASC", {rootSessionId}) or ({}) -- 1096
	local count = 0 -- 1103
	do -- 1103
		local i = 0 -- 1104
		while i < #rows do -- 1104
			local session = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 1105
			if session.currentTaskStatus == "RUNNING" then -- 1105
				count = count + 1 -- 1107
			end -- 1107
			i = i + 1 -- 1104
		end -- 1104
	end -- 1104
	return count -- 1110
end -- 1110
function deleteSessionRecords(sessionId, preserveArtifacts, recursiveTaskCleanup) -- 1113
	if preserveArtifacts == nil then -- 1113
		preserveArtifacts = false -- 1113
	end -- 1113
	if recursiveTaskCleanup == nil then -- 1113
		recursiveTaskCleanup = true -- 1113
	end -- 1113
	for ____, input in ipairs(InputInbox.listInputs(sessionId, true)) do -- 1114
		__TS__Delete(followup.configs, input.id) -- 1114
	end -- 1114
	__TS__Delete(followup.bindings, sessionId) -- 1115
	__TS__Delete(followup.recovered, sessionId) -- 1116
	streamUpdates:clear(sessionId) -- 1117
	local session = getSessionItem(sessionId) -- 1118
	local taskRows = queryRows(((((("SELECT current_task_id FROM " .. TABLE_SESSION) .. " WHERE id = ? AND current_task_id > 0\n\t\tUNION\n\t\tSELECT task_id FROM ") .. TABLE_STEP) .. " WHERE session_id = ? AND task_id > 0\n\t\tUNION\n\t\tSELECT task_id FROM ") .. TABLE_MESSAGE) .. " WHERE session_id = ? AND task_id > 0", {sessionId, sessionId, sessionId}) or ({}) -- 1119
	local taskIds = {} -- 1127
	do -- 1127
		local i = 0 -- 1128
		while i < #taskRows do -- 1128
			local taskId = type(taskRows[i + 1][1]) == "number" and taskRows[i + 1][1] or 0 -- 1129
			if taskId > 0 and __TS__ArrayIndexOf(taskIds, taskId) < 0 then -- 1129
				taskIds[#taskIds + 1] = taskId -- 1131
				local stopToken = activeStopTokens[taskId] -- 1132
				if stopToken ~= nil then -- 1132
					stopToken.stopped = true -- 1134
					stopToken.reason = "session deleted" -- 1135
				end -- 1135
			end -- 1135
			i = i + 1 -- 1128
		end -- 1128
	end -- 1128
	local children = queryRows( -- 1140
		("SELECT id FROM " .. TABLE_SESSION) .. " WHERE parent_session_id = ? AND kind = 'sub' AND root_session_id = ?", -- 1140
		{ -- 1140
			sessionId, -- 1140
			session and getSessionRootId(session) or sessionId -- 1140
		} -- 1140
	) or ({}) -- 1140
	do -- 1140
		local i = 0 -- 1141
		while i < #children do -- 1141
			local row = children[i + 1] -- 1142
			if type(row[1]) == "number" and row[1] > 0 then -- 1142
				if not deleteSessionRecords(row[1], preserveArtifacts, recursiveTaskCleanup) then -- 1142
					return false -- 1144
				end -- 1144
			end -- 1144
			i = i + 1 -- 1141
		end -- 1141
	end -- 1141
	if not DB:transaction({{"DELETE FROM agent.AgentSessionInput WHERE session_id=?", {{sessionId}}}, {("DELETE FROM " .. TABLE_STEP) .. " WHERE session_id = ?", {{sessionId}}}, {("DELETE FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ?", {{sessionId}}}, {("DELETE FROM " .. TABLE_SESSION) .. " WHERE id = ?", {{sessionId}}}}) then -- 1141
		return false -- 1152
	end -- 1152
	if session and session.kind == "main" then -- 1152
		removePendingQuestionnaire(session) -- 1154
	end -- 1154
	if not preserveArtifacts and session and session.kind == "sub" and session.memoryScope ~= "" then -- 1154
		if Content:remove(Path(session.projectRoot, ".agent", session.memoryScope)) then -- 1154
			Tools.sendWebIDERefreshTree() -- 1158
		end -- 1158
	end -- 1158
	do -- 1158
		local i = 0 -- 1161
		while i < #taskIds do -- 1161
			cleanupTaskHeavyData(taskIds[i + 1], recursiveTaskCleanup) -- 1162
			i = i + 1 -- 1161
		end -- 1161
	end -- 1161
	return true -- 1164
end -- 1164
function getSessionRootId(session) -- 1167
	return session.rootSessionId > 0 and session.rootSessionId or session.id -- 1168
end -- 1168
function getRootSessionItem(sessionId) -- 1171
	local session = getSessionItem(sessionId) -- 1172
	if not session then -- 1172
		return nil -- 1173
	end -- 1173
	return getSessionItem(getSessionRootId(session)) or session -- 1174
end -- 1174
function listRelatedSessions(sessionId) -- 1177
	local root = getRootSessionItem(sessionId) -- 1178
	if not root then -- 1178
		return {} -- 1179
	end -- 1179
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE id = ? OR root_session_id = ?\n\t\tORDER BY\n\t\t\tCASE kind WHEN 'main' THEN 0 ELSE 1 END ASC,\n\t\t\tid ASC", {root.id, root.id}) or ({}) -- 1180
	return __TS__ArrayMap( -- 1189
		rows, -- 1189
		function(____, row) return normalizeSessionRuntimeState(rowToSession(row)) end -- 1189
	) -- 1189
end -- 1189
function getSessionSpawnInfo(session) -- 1192
	local info = readSpawnInfo(session.projectRoot, session.memoryScope) -- 1193
	if not info then -- 1193
		return nil -- 1194
	end -- 1194
	local ____temp_47 = type(info.sessionId) == "number" and info.sessionId or nil -- 1196
	local ____temp_48 = type(info.rootSessionId) == "number" and info.rootSessionId or nil -- 1197
	local ____temp_49 = type(info.parentSessionId) == "number" and info.parentSessionId or nil -- 1198
	local ____temp_50 = type(info.title) == "string" and sanitizeUTF8(info.title) or nil -- 1199
	local ____temp_51 = type(info.prompt) == "string" and sanitizeUTF8(info.prompt) or "" -- 1200
	local ____temp_52 = type(info.goal) == "string" and sanitizeUTF8(info.goal) or "" -- 1201
	local ____temp_53 = type(info.expectedOutput) == "string" and sanitizeUTF8(info.expectedOutput) or nil -- 1202
	local ____temp_54 = __TS__ArrayIsArray(info.filesHint) and __TS__ArrayMap( -- 1203
		__TS__ArrayFilter( -- 1204
			info.filesHint, -- 1204
			function(____, item) return type(item) == "string" end -- 1204
		), -- 1204
		function(____, item) return sanitizeUTF8(item) end -- 1204
	) or nil -- 1204
	local ____temp_55 = sanitizeUTF8(toStr(info.status)) == "FAILED" and "FAILED" or (sanitizeUTF8(toStr(info.status)) == "STOPPED" and "STOPPED" or (sanitizeUTF8(toStr(info.status)) == "DONE" and "DONE" or (sanitizeUTF8(toStr(info.status)) == "RUNNING" and "RUNNING" or nil))) -- 1206
	local ____temp_45 -- 1209
	if info.success == true then -- 1209
		____temp_45 = true -- 1209
	else -- 1209
		local ____temp_44 -- 1209
		if info.success == false then -- 1209
			____temp_44 = false -- 1209
		else -- 1209
			____temp_44 = nil -- 1209
		end -- 1209
		____temp_45 = ____temp_44 -- 1209
	end -- 1209
	local ____temp_46 -- 1210
	if info.cleared == true then -- 1210
		____temp_46 = true -- 1210
	else -- 1210
		____temp_46 = nil -- 1210
	end -- 1210
	return { -- 1195
		sessionId = ____temp_47, -- 1196
		rootSessionId = ____temp_48, -- 1197
		parentSessionId = ____temp_49, -- 1198
		title = ____temp_50, -- 1199
		prompt = ____temp_51, -- 1200
		goal = ____temp_52, -- 1201
		expectedOutput = ____temp_53, -- 1202
		filesHint = ____temp_54, -- 1203
		status = ____temp_55, -- 1206
		success = ____temp_45, -- 1209
		cleared = ____temp_46, -- 1210
		resultFilePath = type(info.resultFilePath) == "string" and sanitizeUTF8(info.resultFilePath) or nil, -- 1211
		artifactDir = type(info.artifactDir) == "string" and sanitizeUTF8(info.artifactDir) or nil, -- 1212
		sourceTaskId = type(info.sourceTaskId) == "number" and info.sourceTaskId or nil, -- 1213
		changeSet = decodeChangeSetSummary(info.changeSet), -- 1214
		handoffEvidence = decodeHandoffEvidence(info.handoffEvidence), -- 1215
		memoryEntry = decodeSubAgentMemoryEntry(info.memoryEntry), -- 1216
		memoryEntryError = type(info.memoryEntryError) == "string" and sanitizeUTF8(info.memoryEntryError) or nil, -- 1217
		completion = info.completion and not __TS__ArrayIsArray(info.completion) and type(info.completion) == "table" and normalizeAgentCompletionReport(info.completion) or nil, -- 1218
		createdAt = type(info.createdAt) == "string" and sanitizeUTF8(info.createdAt) or nil, -- 1221
		finishedAt = type(info.finishedAt) == "string" and sanitizeUTF8(info.finishedAt) or nil, -- 1222
		createdAtTs = type(info.createdAtTs) == "number" and info.createdAtTs or nil, -- 1223
		finishedAtTs = type(info.finishedAtTs) == "number" and info.finishedAtTs or nil -- 1224
	} -- 1224
end -- 1224
function ensureDirRecursive(dir) -- 1241
	if dir == "" then -- 1241
		return false -- 1242
	end -- 1242
	if Content:exist(dir) then -- 1242
		return Content:isdir(dir) -- 1243
	end -- 1243
	local parent = Path:getPath(dir) -- 1244
	if parent ~= "" and parent ~= dir and not Content:exist(parent) then -- 1244
		if not ensureDirRecursive(parent) then -- 1244
			return false -- 1247
		end -- 1247
	end -- 1247
	return Content:mkdir(dir) -- 1250
end -- 1250
function writeSpawnInfo(projectRoot, memoryScope, value) -- 1253
	local dir = Path(projectRoot, ".agent", memoryScope) -- 1254
	if not Content:exist(dir) then -- 1254
		ensureDirRecursive(dir) -- 1256
	end -- 1256
	local path = Path(dir, SPAWN_INFO_FILE) -- 1258
	local text = safeJsonEncode(value) -- 1259
	if not text then -- 1259
		return false -- 1260
	end -- 1260
	local content = text .. "\n" -- 1261
	if not Content:save(path, content) then -- 1261
		return false -- 1263
	end -- 1263
	Tools.sendWebIDEFileUpdate(path, true, content) -- 1265
	return true -- 1266
end -- 1266
function readSpawnInfo(projectRoot, memoryScope) -- 1269
	local path = Path(projectRoot, ".agent", memoryScope, SPAWN_INFO_FILE) -- 1270
	if not Content:exist(path) then -- 1270
		return nil -- 1271
	end -- 1271
	local text = Content:load(path) -- 1272
	if type(text) ~= "string" or __TS__StringTrim(text) == "" then -- 1272
		return nil -- 1273
	end -- 1273
	local value = safeJsonDecode(text) -- 1274
	if value and not __TS__ArrayIsArray(value) and type(value) == "table" then -- 1274
		return value -- 1276
	end -- 1276
	return nil -- 1278
end -- 1278
function getArtifactRelativeDir(memoryScope) -- 1281
	return Path(".agent", memoryScope) -- 1282
end -- 1282
function getArtifactDir(projectRoot, memoryScope) -- 1285
	return Path( -- 1286
		projectRoot, -- 1286
		getArtifactRelativeDir(memoryScope) -- 1286
	) -- 1286
end -- 1286
function readSubAgentResultSummary(projectRoot, resultFilePath) -- 1289
	if resultFilePath == "" then -- 1289
		return "" -- 1290
	end -- 1290
	local path = Path(projectRoot, resultFilePath) -- 1291
	if not Content:exist(path) then -- 1291
		return "" -- 1292
	end -- 1292
	local text = sanitizeUTF8(Content:load(path)) -- 1293
	if __TS__StringTrim(text) == "" then -- 1293
		return "" -- 1294
	end -- 1294
	local marker = "\n## Summary\n" -- 1295
	local start = string.find(text, marker, 1, true) -- 1296
	if start ~= nil then -- 1296
		return __TS__StringTrim(string.sub(text, start + #marker)) -- 1298
	end -- 1298
	return __TS__StringTrim(text) -- 1300
end -- 1300
function buildStructuredSubAgentMemoryEntry(record) -- 1303
	local hasPassedValidation = false -- 1304
	do -- 1304
		local i = 0 -- 1305
		while i < #record.completion.validation do -- 1305
			local result = record.completion.validation[i + 1].result -- 1306
			if result == "failed" then -- 1306
				return nil -- 1311
			end -- 1311
			if result == "passed" then -- 1311
				hasPassedValidation = true -- 1313
			end -- 1313
			i = i + 1 -- 1305
		end -- 1305
	end -- 1305
	if not hasPassedValidation then -- 1305
		return nil -- 1316
	end -- 1316
	local candidates = record.completion.learningCandidates -- 1317
	local claims = {} -- 1318
	local evidence = {} -- 1319
	do -- 1319
		local i = 0 -- 1320
		while i < #candidates do -- 1320
			do -- 1320
				local candidate = candidates[i + 1] -- 1321
				if candidate.confidence ~= "observed" or #candidate.evidence == 0 then -- 1321
					goto __continue271 -- 1322
				end -- 1322
				claims[#claims + 1] = (("[" .. candidate.scope) .. "] ") .. candidate.claim -- 1323
				do -- 1323
					local j = 0 -- 1324
					while j < #candidate.evidence and #evidence < SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS do -- 1324
						local item = candidate.evidence[j + 1] -- 1325
						if __TS__ArrayIndexOf(evidence, item) < 0 then -- 1325
							evidence[#evidence + 1] = item -- 1326
						end -- 1326
						j = j + 1 -- 1324
					end -- 1324
				end -- 1324
			end -- 1324
			::__continue271:: -- 1324
			i = i + 1 -- 1320
		end -- 1320
	end -- 1320
	local content = takeUtf8Head( -- 1329
		table.concat(claims, "\n"), -- 1329
		SUB_AGENT_MEMORY_ENTRY_MAX_CHARS -- 1329
	) -- 1329
	if content == "" then -- 1329
		return nil -- 1330
	end -- 1330
	return { -- 1331
		sourceSessionId = record.sessionId, -- 1332
		sourceTaskId = record.sourceTaskId, -- 1333
		content = content, -- 1334
		evidence = evidence, -- 1335
		createdAt = record.finishedAt -- 1336
	} -- 1336
end -- 1336
function containsNormalizedText(text, query) -- 1340
	local normalizedText = string.lower(sanitizeUTF8(text or "")) -- 1341
	local normalizedQuery = string.lower(sanitizeUTF8(query or "")) -- 1342
	if normalizedQuery == "" then -- 1342
		return true -- 1343
	end -- 1343
	return ({string.find(normalizedText, normalizedQuery, 1, true)}) ~= nil -- 1344
end -- 1344
function getSubAgentDisplayKey(item) -- 1347
	local goal = string.lower(__TS__StringTrim(sanitizeUTF8(item.goal or ""))) -- 1353
	local title = string.lower(__TS__StringTrim(sanitizeUTF8(item.title or ""))) -- 1354
	local label = goal ~= "" and goal or title -- 1355
	return (((tostring(item.rootSessionId) .. ":") .. tostring(item.parentSessionId or 0)) .. ":") .. label -- 1356
end -- 1356
function writeSubAgentResultFile(session, record, resultText) -- 1359
	local dir = getArtifactDir(session.projectRoot, session.memoryScope) -- 1360
	if not Content:exist(dir) then -- 1360
		ensureDirRecursive(dir) -- 1362
	end -- 1362
	local ____array_64 = __TS__SparseArrayNew( -- 1362
		"# " .. (record.title ~= "" and record.title or "Sub Agent " .. tostring(record.sessionId)), -- 1365
		"- Status: " .. record.status, -- 1366
		"- Success: " .. (record.success and "true" or "false"), -- 1367
		"- Outcome: " .. record.completion.outcome, -- 1368
		"- Session ID: " .. tostring(record.sessionId), -- 1369
		"- Source Task ID: " .. tostring(record.sourceTaskId), -- 1370
		"- Goal: " .. record.goal, -- 1371
		table.unpack(record.expectedOutput and record.expectedOutput ~= "" and ({"- Expected Output: " .. record.expectedOutput}) or ({})) -- 1372
	) -- 1372
	__TS__SparseArrayPush( -- 1372
		____array_64, -- 1372
		table.unpack(record.filesHint and #record.filesHint > 0 and ({"- Files Hint: " .. table.concat(record.filesHint, ", ")}) or ({})) -- 1373
	) -- 1373
	__TS__SparseArrayPush( -- 1373
		____array_64, -- 1373
		"- Finished At: " .. record.finishedAt, -- 1374
		"", -- 1375
		"## Validation", -- 1376
		table.unpack(#record.completion.validation > 0 and __TS__ArrayMap( -- 1377
			record.completion.validation, -- 1378
			function(____, item) return ((("- " .. item.kind) .. ": ") .. item.result) .. (#item.evidence > 0 and (" (" .. table.concat(item.evidence, "; ")) .. ")" or "") end -- 1378
		) or ({"- Not reported"})) -- 1378
	) -- 1378
	__TS__SparseArrayPush(____array_64, "", "## Recorded Evidence") -- 1378
	local ____opt_56 = record.handoffEvidence -- 1378
	__TS__SparseArrayPush( -- 1378
		____array_64, -- 1378
		table.unpack(____opt_56 and #____opt_56.modifiedFiles and __TS__ArrayMap( -- 1382
			record.handoffEvidence.modifiedFiles, -- 1383
			function(____, item) return "- modified: " .. item end -- 1383
		) or ({"- modified: none recorded"})) -- 1383
	) -- 1383
	local ____opt_58 = record.handoffEvidence -- 1383
	__TS__SparseArrayPush( -- 1383
		____array_64, -- 1383
		table.unpack(____opt_58 and ____opt_58.lastBuild and ({((((("- last build: " .. record.handoffEvidence.lastBuild.result) .. " path=") .. (record.handoffEvidence.lastBuild.path ~= "" and record.handoffEvidence.lastBuild.path or ".")) .. " (") .. record.handoffEvidence.lastBuild.evidence) .. ")"}) or ({"- last build: not run"})) -- 1385
	) -- 1385
	local ____opt_60 = record.handoffEvidence -- 1385
	__TS__SparseArrayPush( -- 1385
		____array_64, -- 1385
		table.unpack(__TS__ArrayMap( -- 1388
			____opt_60 and ____opt_60.commands or ({}), -- 1388
			function(____, item) return ((((((("- command: " .. item.result) .. " mode=") .. item.mode) .. " ") .. item.command) .. " (") .. item.evidence) .. ")" end -- 1388
		)) -- 1388
	) -- 1388
	local ____opt_62 = record.handoffEvidence -- 1388
	__TS__SparseArrayPush( -- 1388
		____array_64, -- 1388
		table.unpack(__TS__ArrayMap( -- 1389
			____opt_62 and ____opt_62.authoritativeSources or ({}), -- 1389
			function(____, item) return (((("- authoritative source: " .. item.result) .. " ") .. item.source) .. " query=") .. item.query end -- 1389
		)) -- 1389
	) -- 1389
	__TS__SparseArrayPush( -- 1389
		____array_64, -- 1389
		"", -- 1390
		"## Known Issues", -- 1391
		table.unpack(#record.completion.knownIssues > 0 and __TS__ArrayMap( -- 1392
			record.completion.knownIssues, -- 1392
			function(____, item) return "- " .. item end -- 1392
		) or ({"- None reported"})) -- 1392
	) -- 1392
	__TS__SparseArrayPush( -- 1392
		____array_64, -- 1392
		"", -- 1393
		"## Assumptions", -- 1394
		table.unpack(#record.completion.assumptions > 0 and __TS__ArrayMap( -- 1395
			record.completion.assumptions, -- 1395
			function(____, item) return "- " .. item end -- 1395
		) or ({"- None reported"})) -- 1395
	) -- 1395
	__TS__SparseArrayPush(____array_64, "", "## Summary", resultText ~= "" and resultText or "(empty)") -- 1395
	local lines = {__TS__SparseArraySpread(____array_64)} -- 1364
	local path = Path(session.projectRoot, record.resultFilePath) -- 1400
	local content = table.concat(lines, "\n") .. "\n" -- 1401
	if not Content:save(path, content) then -- 1401
		return false -- 1403
	end -- 1403
	Tools.sendWebIDEFileUpdate(path, true, content) -- 1405
	return true -- 1406
end -- 1406
function listSubAgentResultRecords(projectRoot, rootSessionId) -- 1409
	local dir = Path(projectRoot, ".agent", "subagents") -- 1410
	if not Content:exist(dir) or not Content:isdir(dir) then -- 1410
		return {} -- 1411
	end -- 1411
	local items = {} -- 1412
	for ____, rawPath in ipairs(Content:getDirs(dir)) do -- 1413
		do -- 1413
			local path = Content:isAbsolutePath(rawPath) and rawPath or Path(dir, rawPath) -- 1414
			if not Content:exist(path) or not Content:isdir(path) then -- 1414
				goto __continue291 -- 1415
			end -- 1415
			local info = readSpawnInfo( -- 1416
				projectRoot, -- 1416
				Path( -- 1416
					"subagents", -- 1416
					Path:getFilename(path) -- 1416
				) -- 1416
			) -- 1416
			if not info then -- 1416
				goto __continue291 -- 1417
			end -- 1417
			local sessionId = tonumber(info.sessionId) -- 1418
			local infoRootSessionId = tonumber(info.rootSessionId) -- 1419
			local sourceTaskId = tonumber(info.sourceTaskId) -- 1420
			local status = sanitizeUTF8(toStr(info.status)) -- 1421
			if not (sessionId and sessionId > 0) or not (infoRootSessionId and infoRootSessionId > 0) or infoRootSessionId ~= rootSessionId then -- 1421
				goto __continue291 -- 1422
			end -- 1422
			if status ~= "DONE" and status ~= "FAILED" and status ~= "STOPPED" then -- 1422
				goto __continue291 -- 1423
			end -- 1423
			local artifactDir = sanitizeUTF8(toStr(info.artifactDir)) -- 1424
			items[#items + 1] = { -- 1425
				sessionId = sessionId, -- 1426
				rootSessionId = infoRootSessionId, -- 1427
				parentSessionId = tonumber(info.parentSessionId) or nil, -- 1428
				title = sanitizeUTF8(toStr(info.title)), -- 1429
				prompt = sanitizeUTF8(toStr(info.prompt)), -- 1430
				goal = sanitizeUTF8(toStr(info.goal)), -- 1431
				expectedOutput = sanitizeUTF8(toStr(info.expectedOutput)), -- 1432
				filesHint = __TS__ArrayIsArray(info.filesHint) and __TS__ArrayMap( -- 1433
					__TS__ArrayFilter( -- 1434
						info.filesHint, -- 1434
						function(____, item) return type(item) == "string" end -- 1434
					), -- 1434
					function(____, item) return sanitizeUTF8(item) end -- 1434
				) or ({}), -- 1434
				status = status == "FAILED" and "FAILED" or (status == "STOPPED" and "STOPPED" or "DONE"), -- 1436
				success = info.success == true, -- 1437
				cleared = info.cleared == true, -- 1438
				resultFilePath = sanitizeUTF8(toStr(info.resultFilePath)), -- 1439
				artifactDir = artifactDir ~= "" and artifactDir or getArtifactRelativeDir(Path( -- 1440
					"subagents", -- 1440
					Path:getFilename(path) -- 1440
				)), -- 1440
				sourceTaskId = sourceTaskId or 0, -- 1441
				changeSet = decodeChangeSetSummary(info.changeSet), -- 1442
				handoffEvidence = decodeHandoffEvidence(info.handoffEvidence), -- 1443
				memoryEntry = decodeSubAgentMemoryEntry(info.memoryEntry), -- 1444
				memoryEntryError = sanitizeUTF8(toStr(info.memoryEntryError)), -- 1445
				completion = normalizeAgentCompletionReport(info.completion), -- 1446
				createdAt = sanitizeUTF8(toStr(info.createdAt)), -- 1447
				finishedAt = sanitizeUTF8(toStr(info.finishedAt)), -- 1448
				createdAtTs = tonumber(info.createdAtTs) or 0, -- 1449
				finishedAtTs = tonumber(info.finishedAtTs) or 0 -- 1450
			} -- 1450
		end -- 1450
		::__continue291:: -- 1450
	end -- 1450
	__TS__ArraySort( -- 1453
		items, -- 1453
		function(____, a, b) return a.finishedAtTs > b.finishedAtTs and -1 or (a.finishedAtTs < b.finishedAtTs and 1 or 0) end -- 1453
	) -- 1453
	return items -- 1454
end -- 1454
function normalizePromptText(prompt) -- 1618
	return __TS__StringTrim(truncateAgentUserPrompt(prompt or "")) -- 1619
end -- 1619
function normalizePromptTextSafe(prompt) -- 1622
	if type(prompt) == "string" then -- 1622
		local normalized = normalizePromptText(prompt) -- 1624
		if normalized ~= "" then -- 1624
			return normalized -- 1625
		end -- 1625
		local sanitized = __TS__StringTrim(sanitizeUTF8(prompt)) -- 1626
		if sanitized ~= "" then -- 1626
			return truncateAgentUserPrompt(sanitized) -- 1628
		end -- 1628
		return "" -- 1630
	end -- 1630
	local text = __TS__StringTrim(sanitizeUTF8(toStr(prompt))) -- 1632
	if text == "" then -- 1632
		return "" -- 1633
	end -- 1633
	return truncateAgentUserPrompt(text) -- 1634
end -- 1634
function buildSubAgentPromptFallback(title, expectedOutput, filesHint) -- 1637
	local sections = {} -- 1638
	local normalizedTitle = __TS__StringTrim(sanitizeUTF8(title or "")) -- 1639
	local normalizedExpected = __TS__StringTrim(sanitizeUTF8(expectedOutput or "")) -- 1640
	local normalizedFiles = __TS__ArrayFilter( -- 1641
		__TS__ArrayMap( -- 1641
			__TS__ArrayFilter( -- 1641
				filesHint or ({}), -- 1641
				function(____, item) return type(item) == "string" end -- 1642
			), -- 1642
			function(____, item) return __TS__StringTrim(sanitizeUTF8(item)) end -- 1643
		), -- 1643
		function(____, item) return item ~= "" end -- 1644
	) -- 1644
	if normalizedTitle ~= "" then -- 1644
		sections[#sections + 1] = "Task: " .. normalizedTitle -- 1646
	end -- 1646
	if normalizedExpected ~= "" then -- 1646
		sections[#sections + 1] = "Expected output: " .. normalizedExpected -- 1649
	end -- 1649
	if #normalizedFiles > 0 then -- 1649
		sections[#sections + 1] = "Files hint:\n- " .. table.concat(normalizedFiles, "\n- ") -- 1652
	end -- 1652
	return __TS__StringTrim(table.concat(sections, "\n\n")) -- 1654
end -- 1654
function normalizeSessionRuntimeState(session) -- 1657
	if session.currentTaskId == nil or session.currentTaskStatus ~= "RUNNING" then -- 1657
		return session -- 1659
	end -- 1659
	if activeStopTokens[session.currentTaskId] ~= nil then -- 1659
		return session -- 1662
	end -- 1662
	if activeLocalAgentControls[session.currentTaskId] ~= nil then -- 1662
		return session -- 1665
	end -- 1665
	local pendingToolRows = queryRows(("SELECT id, result_json FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND tool IN (?, ?, ?) AND status IN ('PENDING', 'RUNNING')", { -- 1667
		session.id, -- 1670
		session.currentTaskId, -- 1670
		"fetch_url", -- 1670
		"execute_command", -- 1670
		"analyze_image" -- 1670
	}) or ({}) -- 1670
	if #pendingToolRows > 0 then -- 1670
		local t = now() -- 1673
		do -- 1673
			local i = 0 -- 1674
			while i < #pendingToolRows do -- 1674
				local row = pendingToolRows[i + 1] -- 1675
				local result = decodeJsonObject(toStr(row[2])) or ({}) -- 1676
				result.success = false -- 1677
				result.state = "failed" -- 1678
				result.interrupted = true -- 1679
				result.message = "tool call was interrupted because the program exited before it completed." -- 1680
				DB:exec( -- 1681
					("UPDATE " .. TABLE_STEP) .. " SET status = 'FAILED', result_json = ?, updated_at = ? WHERE id = ?", -- 1681
					{ -- 1683
						encodeJson(result), -- 1683
						t, -- 1683
						row[1] -- 1683
					} -- 1683
				) -- 1683
				i = i + 1 -- 1674
			end -- 1674
		end -- 1674
		Tools.setTaskStatus(session.currentTaskId, "FAILED") -- 1686
		setSessionState(session.id, "FAILED", session.currentTaskId, "FAILED") -- 1687
		return __TS__ObjectAssign({}, session, {status = "FAILED", currentTaskStatus = "FAILED", updatedAt = t}) -- 1688
	end -- 1688
	Tools.setTaskStatus(session.currentTaskId, "STOPPED") -- 1695
	setSessionState(session.id, "STOPPED", session.currentTaskId, "STOPPED") -- 1696
	return __TS__ObjectAssign( -- 1697
		{}, -- 1697
		session, -- 1698
		{ -- 1697
			status = "STOPPED", -- 1699
			currentTaskStatus = "STOPPED", -- 1700
			updatedAt = now() -- 1701
		} -- 1701
	) -- 1701
end -- 1701
function setSessionState(sessionId, status, currentTaskId, currentTaskStatus) -- 1705
	DB:exec( -- 1706
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET status = ?, current_task_id = ?, current_task_status = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1706
		{ -- 1710
			status, -- 1711
			currentTaskId or 0, -- 1712
			currentTaskStatus or status, -- 1713
			now(), -- 1714
			sessionId -- 1715
		} -- 1715
	) -- 1715
end -- 1715
function decodeSessionMetrics(text) -- 1720
	local metrics = decodeJsonObject(text) -- 1721
	local context = metrics and metrics.context -- 1722
	if (context and context.source) == "llm_input_estimate" and type(context.maxTokens) == "number" and context.maxTokens > 0 and type(context.messagesTokens) == "number" then -- 1722
		local usedTokens = context.messagesTokens + (context.optionsTokens or 0) + (context.toolDefinitionsTokens or 0) + (context.structuralOverhead or 0) -- 1725
		return __TS__ObjectAssign( -- 1727
			{}, -- 1727
			metrics, -- 1728
			{context = __TS__ObjectAssign( -- 1727
				{}, -- 1729
				context, -- 1730
				{ -- 1729
					usedTokens = usedTokens, -- 1731
					ratio = math.max( -- 1732
						0, -- 1732
						math.min(1, usedTokens / context.maxTokens) -- 1732
					), -- 1732
					source = "llm_input_only_estimate" -- 1733
				} -- 1733
			)} -- 1733
		) -- 1733
	end -- 1733
	return metrics -- 1737
end -- 1737
function mergeAgentMetrics(current, next) -- 1740
	return __TS__ObjectAssign({}, current or ({}), next) -- 1741
end -- 1741
function updateSessionMetrics(sessionId, metrics) -- 1747
	local session = getSessionItem(sessionId) -- 1748
	if not session then -- 1748
		return nil -- 1749
	end -- 1749
	local merged = mergeAgentMetrics(session.metrics, metrics) -- 1750
	DB:exec( -- 1751
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET metrics_json = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1751
		{ -- 1755
			encodeJson(merged), -- 1756
			now(), -- 1757
			sessionId -- 1758
		} -- 1758
	) -- 1758
	return merged -- 1761
end -- 1761
function clearSessionTokenUsage(sessionId) -- 1764
	local session = getSessionItem(sessionId) -- 1765
	if not session then -- 1765
		return nil -- 1766
	end -- 1766
	local metrics = __TS__ObjectAssign({}, session.metrics or ({})) -- 1767
	__TS__Delete(metrics, "usage") -- 1768
	__TS__Delete(metrics, "visionUsage") -- 1769
	DB:exec( -- 1770
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET metrics_json = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1770
		{ -- 1774
			encodeJson(metrics), -- 1775
			now(), -- 1776
			sessionId -- 1777
		} -- 1777
	) -- 1777
	return metrics -- 1780
end -- 1780
function getInitialTokenUsage(session) -- 1783
	local ____opt_115 = session.metrics -- 1783
	local usage = ____opt_115 and ____opt_115.usage -- 1784
	if not usage or (usage.requestCount or 0) <= 0 then -- 1784
		return nil -- 1785
	end -- 1785
	return { -- 1786
		inputTokens = usage.inputTokens or 0, -- 1787
		outputTokens = usage.outputTokens or 0, -- 1788
		totalTokens = usage.totalTokens, -- 1789
		cachedInputTokens = usage.cachedInputTokens, -- 1790
		cacheMissInputTokens = usage.cacheMissInputTokens, -- 1791
		reasoningOutputTokens = usage.reasoningOutputTokens, -- 1792
		requestCount = usage.requestCount or 0, -- 1793
		cacheReportedRequestCount = usage.cacheReportedRequestCount, -- 1794
		model = usage.model or "", -- 1795
		phase = usage.phase or "", -- 1796
		step = usage.step or 0, -- 1797
		updatedAt = usage.updatedAt or now() -- 1798
	} -- 1798
end -- 1798
function setSessionStateForTaskEvent(sessionId, taskId, status, currentTaskStatus) -- 1802
	if taskId == nil or taskId <= 0 then -- 1802
		setSessionState(sessionId, status, taskId, currentTaskStatus) -- 1804
		return -- 1805
	end -- 1805
	local row = getSessionRow(sessionId) -- 1807
	if not row then -- 1807
		return -- 1808
	end -- 1808
	local session = rowToSession(row) -- 1809
	if session.currentTaskId ~= taskId then -- 1809
		Log( -- 1811
			"Info", -- 1811
			(((("[AgentSession] ignore stale task event session=" .. tostring(sessionId)) .. " eventTask=") .. tostring(taskId)) .. " currentTask=") .. tostring(session.currentTaskId) -- 1811
		) -- 1811
		return -- 1812
	end -- 1812
	setSessionState(sessionId, status, taskId, currentTaskStatus) -- 1814
end -- 1814
function insertMessage(sessionId, role, content, taskId, displayContent) -- 1817
	local t = now() -- 1818
	DB:exec( -- 1819
		("INSERT INTO " .. TABLE_MESSAGE) .. "(session_id, task_id, role, content, display_content, created_at, updated_at)\n\t\tVALUES(?, ?, ?, ?, ?, ?, ?)", -- 1819
		{ -- 1822
			sessionId, -- 1823
			taskId or 0, -- 1824
			role, -- 1825
			sanitizeUTF8(content), -- 1826
			displayContent and sanitizeUTF8(displayContent) or "", -- 1827
			t, -- 1828
			t -- 1829
		} -- 1829
	) -- 1829
	return getLastInsertRowId() -- 1832
end -- 1832
function updateMessage(messageId, content) -- 1835
	DB:exec( -- 1836
		("UPDATE " .. TABLE_MESSAGE) .. " SET content = ?, updated_at = ? WHERE id = ?", -- 1836
		{ -- 1838
			sanitizeUTF8(content), -- 1838
			now(), -- 1838
			messageId -- 1838
		} -- 1838
	) -- 1838
end -- 1838
function updateUserMessageForTask(messageId, content, taskId) -- 1842
	DB:exec( -- 1843
		("UPDATE " .. TABLE_MESSAGE) .. "\n\t\tSET content = ?, task_id = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1843
		{ -- 1847
			sanitizeUTF8(content), -- 1847
			taskId, -- 1847
			now(), -- 1847
			messageId -- 1847
		} -- 1847
	) -- 1847
end -- 1847
function removeContinuableTaskSummary(session) -- 1907
	local taskId = session.currentTaskId -- 1908
	if taskId == nil then -- 1908
		return -- 1909
	end -- 1909
	DB:exec(("DELETE FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ? AND task_id = ? AND role = ?", {session.id, taskId, "assistant"}) -- 1910
end -- 1910
function upsertAssistantMessage(sessionId, taskId, content) -- 1922
	local row = queryOne(("SELECT id FROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND role = ?\n\t\tORDER BY id DESC LIMIT 1", {sessionId, taskId, "assistant"}) -- 1923
	if row and type(row[1]) == "number" then -- 1923
		updateMessage(row[1], content) -- 1930
		return row[1] -- 1931
	end -- 1931
	return insertMessage(sessionId, "assistant", content, taskId) -- 1933
end -- 1933
function upsertStep(sessionId, taskId, step, tool, patch) -- 1936
	local row = queryOne(("SELECT id FROM " .. TABLE_STEP) .. " WHERE session_id = ? AND task_id = ? AND step = ?", {sessionId, taskId, step}) -- 1946
	local reason = sanitizeUTF8(patch.reason or "") -- 1950
	local reasoningContent = sanitizeUTF8(patch.reasoningContent or "") -- 1951
	local paramsJson = patch.params and encodeJson(patch.params) or "" -- 1952
	local resultJson = patch.result and encodeJson(patch.result) or "" -- 1953
	local filesJson = patch.files and encodeJson(patch.files) or "" -- 1954
	local statusPatch = patch.status or "" -- 1955
	local status = patch.status or "PENDING" -- 1956
	if not row then -- 1956
		local t = now() -- 1958
		DB:exec(("INSERT INTO " .. TABLE_STEP) .. "(session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at)\n\t\t\tVALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", { -- 1959
			sessionId, -- 1963
			taskId, -- 1964
			step, -- 1965
			tool, -- 1966
			status, -- 1967
			reason, -- 1968
			reasoningContent, -- 1969
			paramsJson, -- 1970
			resultJson, -- 1971
			patch.checkpointId or 0, -- 1972
			patch.checkpointSeq or 0, -- 1973
			filesJson, -- 1974
			t, -- 1975
			t -- 1976
		}) -- 1976
		return -- 1979
	end -- 1979
	DB:exec( -- 1981
		("UPDATE " .. TABLE_STEP) .. "\n\t\tSET tool = ?, status = CASE WHEN ? = '' THEN status ELSE ? END,\n\t\t\treason = CASE WHEN ? = '' THEN reason ELSE ? END,\n\t\t\treasoning_content = CASE WHEN ? = '' THEN reasoning_content ELSE ? END,\n\t\t\tparams_json = CASE WHEN ? = '' THEN params_json ELSE ? END,\n\t\t\tresult_json = CASE WHEN ? = '' THEN result_json ELSE ? END,\n\t\t\tcheckpoint_id = CASE WHEN ? > 0 THEN ? ELSE checkpoint_id END,\n\t\t\tcheckpoint_seq = CASE WHEN ? > 0 THEN ? ELSE checkpoint_seq END,\n\t\t\tfiles_json = CASE WHEN ? = '' THEN files_json ELSE ? END,\n\t\t\tupdated_at = ?\n\t\tWHERE id = ?", -- 1981
		{ -- 1993
			tool, -- 1994
			statusPatch, -- 1995
			status, -- 1996
			reason, -- 1997
			reason, -- 1998
			reasoningContent, -- 1999
			reasoningContent, -- 2000
			paramsJson, -- 2001
			paramsJson, -- 2002
			resultJson, -- 2003
			resultJson, -- 2004
			patch.checkpointId or 0, -- 2005
			patch.checkpointId or 0, -- 2006
			patch.checkpointSeq or 0, -- 2007
			patch.checkpointSeq or 0, -- 2008
			filesJson, -- 2009
			filesJson, -- 2010
			now(), -- 2011
			row[1] -- 2012
		} -- 2012
	) -- 2012
end -- 2012
function getNextStepNumber(sessionId, taskId) -- 2017
	local row = queryOne(("SELECT MAX(step) FROM " .. TABLE_STEP) .. " WHERE session_id = ? AND task_id = ?", {sessionId, taskId}) -- 2018
	local current = row and type(row[1]) == "number" and row[1] or 0 -- 2022
	return math.max(0, current) + 1 -- 2023
end -- 2023
function appendHandoffSystemStep(sessionId, ownerTaskId, targetTaskId, reason, result, params) -- 2064
	local step = getNextStepNumber(sessionId, ownerTaskId) -- 2072
	local t = now() -- 2073
	local sqls = { -- 2074
		{ -- 2075
			("INSERT INTO " .. TABLE_STEP) .. "(session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at)\n\t\t\tVALUES(?, ?, ?, ?, ?, ?, '', ?, ?, 0, 0, '', ?, ?)", -- 2075
			{{ -- 2078
				sessionId, -- 2079
				ownerTaskId, -- 2080
				step, -- 2081
				"sub_agent_handoff", -- 2082
				"DONE", -- 2083
				sanitizeUTF8(reason), -- 2084
				encodeJson(params), -- 2085
				encodeJson(result), -- 2086
				t, -- 2087
				t -- 2088
			}} -- 2088
		}, -- 2088
		{("INSERT OR IGNORE INTO " .. TABLE_TASK_REFERENCE) .. "(owner_task_id, target_task_id, kind, created_at)\n\t\t\tVALUES(?, ?, 'sub_agent_handoff', ?)", {{ownerTaskId, targetTaskId, t}}} -- 2091
	} -- 2091
	if not DB:transaction(sqls) then -- 2091
		return nil -- 2097
	end -- 2097
	return getStepItem(sessionId, ownerTaskId, step) -- 2098
end -- 2098
function finalizeTaskSteps(sessionId, taskId, finalSteps, finalStatus) -- 2101
	if taskId <= 0 then -- 2101
		return -- 2102
	end -- 2102
	if finalSteps ~= nil and finalSteps >= 0 then -- 2102
		DB:exec(("DELETE FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND task_id = ? AND step > ?", {sessionId, taskId, finalSteps}) -- 2104
	end -- 2104
	if not finalStatus then -- 2104
		return -- 2110
	end -- 2110
	if finalSteps ~= nil and finalSteps >= 0 then -- 2110
		DB:exec( -- 2112
			("UPDATE " .. TABLE_STEP) .. "\n\t\t\tSET status = ?, updated_at = ?\n\t\t\tWHERE session_id = ? AND task_id = ? AND step <= ? AND status IN ('PENDING', 'RUNNING')", -- 2112
			{ -- 2116
				finalStatus, -- 2116
				now(), -- 2116
				sessionId, -- 2116
				taskId, -- 2116
				finalSteps -- 2116
			} -- 2116
		) -- 2116
		return -- 2118
	end -- 2118
	DB:exec( -- 2120
		("UPDATE " .. TABLE_STEP) .. "\n\t\tSET status = ?, updated_at = ?\n\t\tWHERE session_id = ? AND task_id = ? AND status IN ('PENDING', 'RUNNING')", -- 2120
		{ -- 2124
			finalStatus, -- 2124
			now(), -- 2124
			sessionId, -- 2124
			taskId -- 2124
		} -- 2124
	) -- 2124
end -- 2124
function emitAgentSessionPatch(sessionId, patch) -- 2151
	local text = safeJsonEncode(__TS__ObjectAssign({name = "AgentSessionPatch", sessionId = sessionId}, patch)) -- 2152
	if not text then -- 2152
		return -- 2157
	end -- 2157
	local failed = publishSessionPatch(sessionId, text) -- 2158
	if failed > 0 then -- 2158
		Log( -- 2159
			"Warn", -- 2159
			("[AgentSession] " .. tostring(failed)) .. " patch subscribers failed" -- 2159
		) -- 2159
	end -- 2159
	if HttpServer ~= nil and HttpServer.wsConnectionCount > 0 then -- 2159
		emit("AppWS", "Send", text) -- 2160
	end -- 2160
end -- 2160
function emitSessionDeletedPatch(sessionId, rootSessionId, projectRoot) -- 2163
	emitAgentSessionPatch( -- 2164
		sessionId, -- 2164
		{ -- 2164
			sessionDeleted = true, -- 2165
			relatedSessions = listRelatedSessions(rootSessionId) -- 2166
		} -- 2166
	) -- 2166
	local rootSession = getSessionItem(rootSessionId) -- 2168
	if rootSession then -- 2168
		emitAgentSessionPatch( -- 2170
			rootSessionId, -- 2170
			{ -- 2170
				session = rootSession, -- 2171
				relatedSessions = listRelatedSessions(rootSessionId) -- 2172
			} -- 2172
		) -- 2172
	end -- 2172
end -- 2172
function flushPendingSubAgentHandoffs(rootSession) -- 2177
	if rootSession.kind ~= "main" then -- 2177
		return -- 2178
	end -- 2178
	if rootSession.currentTaskStatus == "RUNNING" then -- 2178
		return -- 2180
	end -- 2180
	local items = __TS__ArrayFilter( -- 2182
		handoffs:list(rootSession.projectRoot, rootSession.memoryScope), -- 2182
		function(____, item) return not handoffs:timelinePublished(rootSession, item) end -- 2183
	) -- 2183
	if #items == 0 then -- 2183
		return -- 2184
	end -- 2184
	local ____temp_120 -- 2185
	if rootSession.currentTaskStatus == "DONE" then -- 2185
		____temp_120 = rootSession.currentTaskId -- 2185
	else -- 2185
		____temp_120 = nil -- 2185
	end -- 2185
	local handoffTaskId = ____temp_120 -- 2185
	if handoffTaskId == nil then -- 2185
		local taskRes = Tools.createTask( -- 2187
			("[sub_agent_handoff] " .. tostring(#items)) .. " item(s)", -- 2187
			"code" -- 2187
		) -- 2187
		if not taskRes.success then -- 2187
			Log( -- 2189
				"Warn", -- 2189
				(("[AgentSession] failed to create sub-agent handoff task for root=" .. tostring(rootSession.id)) .. ": ") .. taskRes.message -- 2189
			) -- 2189
			return -- 2190
		end -- 2190
		handoffTaskId = taskRes.taskId -- 2192
		Tools.setTaskStatus(handoffTaskId, "DONE") -- 2193
		if rootSession.currentTaskId == nil then -- 2193
			setSessionState(rootSession.id, "DONE", handoffTaskId, "DONE") -- 2195
			emitAgentSessionPatch( -- 2196
				rootSession.id, -- 2196
				{session = getSessionItem(rootSession.id)} -- 2196
			) -- 2196
		end -- 2196
	end -- 2196
	do -- 2196
		local i = 0 -- 2199
		while i < #items do -- 2199
			local item = items[i + 1] -- 2200
			local step = appendHandoffSystemStep( -- 2201
				rootSession.id, -- 2202
				handoffTaskId, -- 2203
				item.sourceTaskId, -- 2204
				item.message, -- 2205
				{ -- 2206
					sourceSessionId = item.sourceSessionId, -- 2207
					sourceTitle = item.sourceTitle, -- 2208
					sourceTaskId = item.sourceTaskId, -- 2209
					success = item.success == true, -- 2210
					status = item.status, -- 2211
					summary = item.message, -- 2212
					resultFilePath = item.resultFilePath or "", -- 2213
					artifactDir = item.artifactDir or "", -- 2214
					finishedAt = item.finishedAt or "", -- 2215
					changeSet = item.changeSet, -- 2216
					handoffEvidence = item.handoffEvidence, -- 2217
					memoryEntry = item.memoryEntry, -- 2218
					completion = item.completion -- 2219
				}, -- 2219
				{ -- 2221
					sourceSessionId = item.sourceSessionId, -- 2222
					sourceTitle = item.sourceTitle, -- 2223
					sourceTaskId = item.sourceTaskId, -- 2224
					prompt = item.prompt, -- 2225
					goal = item.goal ~= "" and item.goal or item.sourceTitle, -- 2226
					expectedOutput = item.expectedOutput or "", -- 2227
					filesHint = item.filesHint or ({}), -- 2228
					resultFilePath = item.resultFilePath or "", -- 2229
					artifactDir = item.artifactDir or "", -- 2230
					changeSet = item.changeSet, -- 2231
					handoffEvidence = item.handoffEvidence, -- 2232
					memoryEntry = item.memoryEntry, -- 2233
					completion = item.completion -- 2234
				} -- 2234
			) -- 2234
			if step then -- 2234
				emitAgentSessionPatch(rootSession.id, {step = step}) -- 2238
				if not handoffs:mark(rootSession, item.id, "timeline") then -- 2238
					Log("Warn", "[AgentSession] failed to acknowledge sub-agent handoff timeline id=" .. item.id) -- 2240
				end -- 2240
			else -- 2240
				Log( -- 2243
					"Warn", -- 2243
					(("[AgentSession] failed to persist sub-agent handoff reference owner=" .. tostring(handoffTaskId)) .. " target=") .. tostring(item.sourceTaskId) -- 2243
				) -- 2243
			end -- 2243
			i = i + 1 -- 2199
		end -- 2199
	end -- 2199
end -- 2199
function applyEvent(sessionId, event) -- 2256
	if not getSessionItem(sessionId) then -- 2256
		streamUpdates:clear(sessionId) -- 2258
		if (event.type == "task_finished" or event.type == "task_waiting_for_user") and event.taskId ~= nil then -- 2258
			__TS__Delete(activeStopTokens, event.taskId) -- 2260
			__TS__Delete(finalizingSubSessionTaskIds, event.taskId) -- 2261
		end -- 2261
		return -- 2263
	end -- 2263
	repeat -- 2263
		local ____switch426 = event.type -- 2263
		local metrics, startedSession -- 2263
		local ____cond426 = ____switch426 == "task_started" -- 2263
		if ____cond426 then -- 2263
			streamUpdates:clear(sessionId) -- 2267
			setSessionStateForTaskEvent(sessionId, event.taskId, "RUNNING", "RUNNING") -- 2268
			local ____event_resumed_123 -- 2269
			if event.resumed then -- 2269
				local ____opt_121 = getSessionItem(sessionId) -- 2269
				____event_resumed_123 = ____opt_121 and ____opt_121.metrics -- 2270
			else -- 2270
				____event_resumed_123 = clearSessionTokenUsage(sessionId) -- 2271
			end -- 2271
			metrics = ____event_resumed_123 -- 2269
			startedSession = getSessionItem(sessionId) -- 2272
			emitAgentSessionPatch( -- 2273
				sessionId, -- 2273
				{ -- 2273
					session = startedSession, -- 2274
					metrics = metrics, -- 2275
					hasActivePlan = startedSession ~= nil and Content:exist(Path( -- 2276
						startedSession.projectRoot, -- 2277
						AgentRuntimePolicy.getAgentPlanFile(startedSession.memoryScope) -- 2277
					)) and Content:exist(Path( -- 2277
						startedSession.projectRoot, -- 2278
						AgentRuntimePolicy.getAgentProgressFile(startedSession.memoryScope) -- 2278
					)) -- 2278
				} -- 2278
			) -- 2278
			break -- 2280
		end -- 2280
		____cond426 = ____cond426 or ____switch426 == "decision_made" -- 2280
		if ____cond426 then -- 2280
			upsertStep( -- 2282
				sessionId, -- 2282
				event.taskId, -- 2282
				event.step, -- 2282
				event.tool, -- 2282
				{status = "PENDING", reason = event.reason, reasoningContent = event.reasoningContent, params = event.tool == "ask_user" and ({storage = PENDING_QUESTIONNAIRE_FILE}) or event.params} -- 2282
			) -- 2282
			emitAgentSessionPatch( -- 2290
				sessionId, -- 2290
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2290
			) -- 2290
			break -- 2293
		end -- 2293
		____cond426 = ____cond426 or ____switch426 == "tool_started" -- 2293
		if ____cond426 then -- 2293
			upsertStep( -- 2295
				sessionId, -- 2295
				event.taskId, -- 2295
				event.step, -- 2295
				event.tool, -- 2295
				{status = "RUNNING"} -- 2295
			) -- 2295
			emitAgentSessionPatch( -- 2298
				sessionId, -- 2298
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2298
			) -- 2298
			break -- 2301
		end -- 2301
		____cond426 = ____cond426 or ____switch426 == "tool_finished" -- 2301
		if ____cond426 then -- 2301
			do -- 2301
				upsertStep( -- 2303
					sessionId, -- 2303
					event.taskId, -- 2303
					event.step, -- 2303
					event.tool, -- 2303
					{status = event.execution.status, reason = event.reason, result = event.result} -- 2303
				) -- 2303
				emitAgentSessionPatch( -- 2311
					sessionId, -- 2311
					{step = getStepItem(sessionId, event.taskId, event.step)} -- 2311
				) -- 2311
				break -- 2314
			end -- 2314
		end -- 2314
		____cond426 = ____cond426 or ____switch426 == "tool_progress" -- 2314
		if ____cond426 then -- 2314
			do -- 2314
				local currentStep = getStepItem(sessionId, event.taskId, event.step) -- 2318
				if currentStep and currentStep.status ~= "PENDING" and currentStep.status ~= "RUNNING" then -- 2318
					break -- 2320
				end -- 2320
			end -- 2320
			upsertStep( -- 2323
				sessionId, -- 2323
				event.taskId, -- 2323
				event.step, -- 2323
				event.tool, -- 2323
				{status = "RUNNING", result = event.result} -- 2323
			) -- 2323
			emitAgentSessionPatch( -- 2327
				sessionId, -- 2327
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2327
			) -- 2327
			break -- 2330
		end -- 2330
		____cond426 = ____cond426 or ____switch426 == "checkpoint_created" -- 2330
		if ____cond426 then -- 2330
			upsertStep( -- 2332
				sessionId, -- 2332
				event.taskId, -- 2332
				event.step, -- 2332
				event.tool, -- 2332
				{checkpointId = event.checkpointId, checkpointSeq = event.checkpointSeq, files = event.files} -- 2332
			) -- 2332
			emitAgentSessionPatch( -- 2337
				sessionId, -- 2337
				{ -- 2337
					step = getStepItem(sessionId, event.taskId, event.step), -- 2338
					checkpoint = Tools.getCheckpoint(event.checkpointId) -- 2339
				} -- 2339
			) -- 2339
			break -- 2341
		end -- 2341
		____cond426 = ____cond426 or ____switch426 == "memory_compression_started" -- 2341
		if ____cond426 then -- 2341
			upsertStep( -- 2343
				sessionId, -- 2343
				event.taskId, -- 2343
				event.step, -- 2343
				event.tool, -- 2343
				{status = "RUNNING", reason = event.reason, params = event.params} -- 2343
			) -- 2343
			emitAgentSessionPatch( -- 2348
				sessionId, -- 2348
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2348
			) -- 2348
			break -- 2351
		end -- 2351
		____cond426 = ____cond426 or ____switch426 == "memory_compression_finished" -- 2351
		if ____cond426 then -- 2351
			upsertStep( -- 2353
				sessionId, -- 2353
				event.taskId, -- 2353
				event.step, -- 2353
				event.tool, -- 2353
				{status = event.result.success == true and "DONE" or "FAILED", reason = event.reason, result = event.result} -- 2353
			) -- 2353
			emitAgentSessionPatch( -- 2358
				sessionId, -- 2358
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2358
			) -- 2358
			break -- 2361
		end -- 2361
		____cond426 = ____cond426 or ____switch426 == "metrics_updated" -- 2361
		if ____cond426 then -- 2361
			do -- 2361
				local metrics = updateSessionMetrics(sessionId, event.metrics) -- 2363
				emitAgentSessionPatch(sessionId, {metrics = metrics}) -- 2364
				break -- 2367
			end -- 2367
		end -- 2367
		____cond426 = ____cond426 or ____switch426 == "assistant_message_updated" -- 2367
		if ____cond426 then -- 2367
			do -- 2367
				local session = getSessionItem(sessionId) -- 2370
				if (session and session.currentTaskId) ~= event.taskId then -- 2370
					streamUpdates:clear(sessionId, event.taskId) -- 2372
					break -- 2372
				end -- 2372
				streamUpdates:update( -- 2374
					sessionId, -- 2374
					event.taskId, -- 2374
					event.step, -- 2374
					event, -- 2374
					App.runningTime -- 2374
				) -- 2374
				scheduleStreamFlush() -- 2375
				break -- 2376
			end -- 2376
		end -- 2376
		____cond426 = ____cond426 or ____switch426 == "assistant_message_finished" -- 2376
		if ____cond426 then -- 2376
			do -- 2376
				local ____opt_126 = getSessionItem(sessionId) -- 2376
				if (____opt_126 and ____opt_126.currentTaskId) ~= event.taskId then -- 2376
					streamUpdates:clear(sessionId, event.taskId) -- 2380
					break -- 2380
				end -- 2380
				streamUpdates:finish(sessionId, event.taskId, event.step) -- 2382
				upsertStep( -- 2383
					sessionId, -- 2383
					event.taskId, -- 2383
					event.step, -- 2383
					"message", -- 2383
					{status = "DONE", reason = event.content, reasoningContent = event.reasoningContent, result = event.result} -- 2383
				) -- 2383
				emitAgentSessionPatch( -- 2389
					sessionId, -- 2389
					{step = getStepItem(sessionId, event.taskId, event.step)} -- 2389
				) -- 2389
				break -- 2392
			end -- 2392
		end -- 2392
		____cond426 = ____cond426 or ____switch426 == "task_waiting_for_user" -- 2392
		if ____cond426 then -- 2392
			do -- 2392
				local ____opt_128 = getSessionItem(sessionId) -- 2392
				if (____opt_128 and ____opt_128.currentTaskId) ~= event.taskId then -- 2392
					streamUpdates:clear(sessionId, event.taskId) -- 2396
					break -- 2396
				end -- 2396
				streamUpdates:clear(sessionId, event.taskId, App.runningTime) -- 2398
				setSessionStateForTaskEvent(sessionId, event.taskId, "WAITING_USER", "WAITING_USER") -- 2399
				__TS__Delete(activeStopTokens, event.taskId) -- 2400
				emitAgentSessionPatch( -- 2401
					sessionId, -- 2401
					{ -- 2401
						session = getSessionItem(sessionId), -- 2402
						pendingQuestionnaire = getPendingQuestionnaire(sessionId) -- 2403
					} -- 2403
				) -- 2403
				break -- 2405
			end -- 2405
		end -- 2405
		____cond426 = ____cond426 or ____switch426 == "task_finished" -- 2405
		if ____cond426 then -- 2405
			do -- 2405
				local session = getSessionItem(sessionId) -- 2408
				if session and event.taskId ~= nil and session.currentTaskId ~= event.taskId then -- 2408
					__TS__Delete(activeStopTokens, event.taskId) -- 2410
					streamUpdates:clear(sessionId, event.taskId) -- 2411
					Log( -- 2412
						"Info", -- 2412
						(((("[AgentSession] ignore stale task finish session=" .. tostring(sessionId)) .. " eventTask=") .. tostring(event.taskId)) .. " currentTask=") .. tostring(session.currentTaskId) -- 2412
					) -- 2412
					break -- 2413
				end -- 2413
				streamUpdates:clear(sessionId, event.taskId, App.runningTime) -- 2415
				local ____opt_130 = activeStopTokens[event.taskId or -1] -- 2415
				local stopped = (____opt_130 and ____opt_130.stopped) == true or session ~= nil and session.currentTaskId == event.taskId and session.currentTaskStatus == "STOPPED" -- 2416
				local finalStatus = event.success and "DONE" or (stopped and "STOPPED" or "FAILED") -- 2418
				local isSubSession = (session and session.kind) == "sub" -- 2421
				local sessionStatus = isSubSession and "RUNNING" or finalStatus -- 2422
				if isSubSession and event.taskId ~= nil then -- 2422
					finalizingSubSessionTaskIds[event.taskId] = true -- 2424
				end -- 2424
				setSessionStateForTaskEvent(sessionId, event.taskId, sessionStatus, sessionStatus) -- 2426
				if event.taskId ~= nil then -- 2426
					local removedStepIds = deleteMessageSteps(sessionId, event.taskId) -- 2428
					local ____finalizeTaskSteps_136 = finalizeTaskSteps -- 2429
					local ____array_135 = __TS__SparseArrayNew( -- 2429
						sessionId, -- 2430
						event.taskId, -- 2431
						type(event.steps) == "number" and math.max( -- 2432
							0, -- 2432
							math.floor(event.steps) -- 2432
						) or nil -- 2432
					) -- 2432
					local ____event_success_134 -- 2433
					if event.success then -- 2433
						____event_success_134 = nil -- 2433
					else -- 2433
						____event_success_134 = stopped and "STOPPED" or "FAILED" -- 2433
					end -- 2433
					__TS__SparseArrayPush(____array_135, ____event_success_134) -- 2433
					____finalizeTaskSteps_136(__TS__SparseArraySpread(____array_135)) -- 2429
					local messageId = upsertAssistantMessage(sessionId, event.taskId, event.message) -- 2435
					if not isSubSession then -- 2435
						__TS__Delete(activeStopTokens, event.taskId) -- 2437
					end -- 2437
					emitAgentSessionPatch( -- 2439
						sessionId, -- 2439
						{ -- 2439
							session = getSessionItem(sessionId), -- 2440
							message = getMessageItem(messageId), -- 2441
							removedStepIds = removedStepIds -- 2442
						} -- 2442
					) -- 2442
				end -- 2442
				local updatedSession = getSessionItem(sessionId) -- 2445
				if (updatedSession and updatedSession.kind) == "main" then -- 2445
					flushPendingSubAgentHandoffs(updatedSession) -- 2447
				end -- 2447
				break -- 2449
			end -- 2449
		end -- 2449
	until true -- 2449
end -- 2449
--- Opening restores the latest session; only an explicit new request creates another main.
function ____exports.createSession(projectRoot, title, newSession) -- 2455
	if title == nil then -- 2455
		title = "" -- 2455
	end -- 2455
	if newSession == nil then -- 2455
		newSession = false -- 2455
	end -- 2455
	local storage = requireAgentStorage() -- 2456
	if not storage.success then -- 2456
		return storage -- 2457
	end -- 2457
	if not isValidProjectRoot(projectRoot) then -- 2457
		return {success = false, message = "invalid projectRoot"} -- 2459
	end -- 2459
	local row = queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main'\n\t\tORDER BY updated_at DESC, id DESC\n\t\tLIMIT 1", {projectRoot}) -- 2461
	if row and not newSession then -- 2461
		return { -- 2470
			success = true, -- 2470
			session = restorePendingQuestionnaireState(rowToSession(row)).session -- 2470
		} -- 2470
	end -- 2470
	local t = now() -- 2472
	DB:exec( -- 2473
		("INSERT INTO " .. TABLE_SESSION) .. "(project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_status, created_at, updated_at, work_mode)\n\t\tVALUES(?, ?, 'main', 0, 0, 'main', 'IDLE', 'IDLE', ?, ?, 'code')", -- 2473
		{ -- 2476
			projectRoot, -- 2476
			title ~= "" and title or Path:getFilename(projectRoot), -- 2476
			t, -- 2476
			t -- 2476
		} -- 2476
	) -- 2476
	local sessionId = getLastInsertRowId() -- 2478
	local memoryScope = newSession and "sessions/" .. tostring(sessionId) or "main" -- 2481
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET root_session_id = ?, memory_scope = ? WHERE id = ?", {sessionId, memoryScope, sessionId}) -- 2482
	__TS__New(DualLayerStorage, projectRoot, memoryScope) -- 2483
	local session = getSessionItem(sessionId) -- 2484
	if not session then -- 2484
		return {success = false, message = "failed to create session"} -- 2486
	end -- 2486
	return {success = true, session = session} -- 2488
end -- 2455
function ____exports.createSubSession(parentSessionId, title) -- 2590
	if title == nil then -- 2590
		title = "" -- 2590
	end -- 2590
	local storage = requireAgentStorage() -- 2591
	if not storage.success then -- 2591
		return storage -- 2592
	end -- 2592
	local parent = getSessionItem(parentSessionId) -- 2593
	if not parent then -- 2593
		return {success = false, message = "parent session not found"} -- 2595
	end -- 2595
	local rootId = getSessionRootId(parent) -- 2597
	if followup.deleting[rootId] then -- 2597
		return {success = false, message = "session is being deleted"} -- 2598
	end -- 2598
	if isProjectTaskAdmissionClosed(parent.projectRoot) then -- 2598
		return {success = false, message = "project task admission is closed"} -- 2599
	end -- 2599
	local t = now() -- 2600
	DB:exec( -- 2601
		("INSERT INTO " .. TABLE_SESSION) .. "(project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_status, created_at, updated_at)\n\t\tVALUES(?, ?, 'sub', ?, ?, '', 'IDLE', 'IDLE', ?, ?)", -- 2601
		{ -- 2604
			parent.projectRoot, -- 2604
			title ~= "" and title or "Sub " .. tostring(rootId), -- 2604
			rootId, -- 2604
			parent.id, -- 2604
			t, -- 2604
			t -- 2604
		} -- 2604
	) -- 2604
	local sessionId = getLastInsertRowId() -- 2606
	local memoryScope = "subagents/" .. tostring(sessionId) -- 2607
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET memory_scope = ? WHERE id = ?", {memoryScope, sessionId}) -- 2608
	local session = getSessionItem(sessionId) -- 2609
	if not session then -- 2609
		return {success = false, message = "failed to create sub session"} -- 2611
	end -- 2611
	local parentStorage = __TS__New(DualLayerStorage, parent.projectRoot, parent.memoryScope) -- 2613
	local subStorage = __TS__New(DualLayerStorage, parent.projectRoot, memoryScope) -- 2614
	subStorage:writeMemory(parentStorage:readMemory()) -- 2615
	return {success = true, session = session} -- 2616
end -- 2590
function spawnSubAgentSession(request) -- 2619
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 2619
		local normalizedTitle = __TS__StringTrim(sanitizeUTF8(request.title or "")) -- 2633
		local rawPrompt = type(request.prompt) == "string" and request.prompt or toStr(request.prompt) -- 2634
		local normalizedPrompt = normalizePromptTextSafe(request.prompt) -- 2635
		if normalizedPrompt == "" then -- 2635
			normalizedPrompt = buildSubAgentPromptFallback(normalizedTitle, request.expectedOutput, request.filesHint) -- 2637
		end -- 2637
		if normalizedPrompt == "" then -- 2637
			local ____Log_144 = Log -- 2644
			local ____temp_141 = #normalizedTitle -- 2644
			local ____temp_142 = #rawPrompt -- 2644
			local ____temp_143 = #toStr(request.expectedOutput) -- 2644
			local ____opt_139 = request.filesHint -- 2644
			____Log_144( -- 2644
				"Warn", -- 2644
				(((((("[AgentSession] sub agent prompt empty title_len=" .. tostring(____temp_141)) .. " raw_prompt_len=") .. tostring(____temp_142)) .. " expected_len=") .. tostring(____temp_143)) .. " files_hint_count=") .. tostring(____opt_139 and #____opt_139 or 0) -- 2644
			) -- 2644
			return ____awaiter_resolve(nil, {success = false, message = "sub agent prompt is empty"}) -- 2644
		end -- 2644
		Log( -- 2647
			"Info", -- 2647
			(((("[AgentSession] sub agent prompt prepared title_len=" .. tostring(#normalizedTitle)) .. " raw_prompt_len=") .. tostring(#rawPrompt)) .. " normalized_prompt_len=") .. tostring(#normalizedPrompt) -- 2647
		) -- 2647
		local parentSessionId = request.parentSessionId -- 2648
		if not getSessionItem(parentSessionId) and request.projectRoot and request.projectRoot ~= "" then -- 2648
			local fallbackParent = getLatestMainSessionByProjectRoot(request.projectRoot) -- 2650
			if not fallbackParent then -- 2650
				local createdMain = ____exports.createSession(request.projectRoot) -- 2652
				if createdMain.success then -- 2652
					fallbackParent = createdMain.session -- 2654
				end -- 2654
			end -- 2654
			if fallbackParent then -- 2654
				Log( -- 2658
					"Warn", -- 2658
					(((("[AgentSession] spawn fallback parent session requested=" .. tostring(request.parentSessionId)) .. " resolved=") .. tostring(fallbackParent.id)) .. " project=") .. request.projectRoot -- 2658
				) -- 2658
				parentSessionId = fallbackParent.id -- 2659
			end -- 2659
		end -- 2659
		local parentSession = getSessionItem(parentSessionId) -- 2662
		if not parentSession then -- 2662
			return ____awaiter_resolve(nil, {success = false, message = "parent session not found"}) -- 2662
		end -- 2662
		local runningSubSessionCount = countRunningSubSessions(getSessionRootId(parentSession)) -- 2666
		if followup.deleting[getSessionRootId(parentSession)] then -- 2666
			return ____awaiter_resolve(nil, {success = false, message = "session is being deleted"}) -- 2666
		end -- 2666
		if isProjectTaskAdmissionClosed(parentSession.projectRoot) then -- 2666
			return ____awaiter_resolve(nil, {success = false, message = "project task admission is closed"}) -- 2666
		end -- 2666
		if runningSubSessionCount >= MAX_CONCURRENT_SUB_AGENTS then -- 2666
			return ____awaiter_resolve(nil, {success = false, message = "已达到子代理并发上限，暂无法派出新的代理。"}) -- 2666
		end -- 2666
		local agentType = type(request.agentType) == "string" and __TS__StringTrim(request.agentType) or "" -- 2672
		local subPrompt = normalizedPrompt -- 2673
		if agentType ~= "" and agentType ~= "general" then -- 2673
			local wakeContext = TeamWake.buildTeamWakeContext(parentSession.projectRoot, agentType) -- 2675
			if wakeContext ~= "" then -- 2675
				subPrompt = (wakeContext .. "\n\n---\n\n# Task\n") .. normalizedPrompt
				Log( -- 2678
					"Info", -- 2678
					(("[AgentSession] team wake context type=" .. agentType) .. " added_len=") .. tostring(#subPrompt - #normalizedPrompt) -- 2678
				) -- 2678
			else -- 2678
				Log("Info", ("[AgentSession] team wake context type=" .. agentType) .. " empty (no team files yet)") -- 2680
			end -- 2680
		end -- 2680
		local created = ____exports.createSubSession(parentSessionId, request.title) -- 2683
		if not created.success then -- 2683
			return ____awaiter_resolve(nil, created) -- 2683
		end -- 2683
		writeSpawnInfo( -- 2687
			created.session.projectRoot, -- 2687
			created.session.memoryScope, -- 2687
			{ -- 2687
				sessionId = created.session.id, -- 2688
				rootSessionId = created.session.rootSessionId, -- 2689
				parentSessionId = created.session.parentSessionId, -- 2690
				title = created.session.title, -- 2691
				prompt = normalizedPrompt, -- 2692
				goal = normalizedTitle ~= "" and normalizedTitle or request.title, -- 2693
				expectedOutput = request.expectedOutput or "", -- 2694
				filesHint = request.filesHint or ({}), -- 2695
				agentType = agentType, -- 2696
				status = "RUNNING", -- 2697
				success = false, -- 2698
				resultFilePath = "", -- 2699
				artifactDir = getArtifactRelativeDir(created.session.memoryScope), -- 2700
				sourceTaskId = 0, -- 2701
				createdAt = os.date("!%Y-%m-%dT%H:%M:%SZ"), -- 2702
				createdAtTs = created.session.createdAt, -- 2703
				finishedAt = "", -- 2704
				finishedAtTs = 0 -- 2705
			} -- 2705
		) -- 2705
		local sent = ____exports.sendPrompt( -- 2707
			created.session.id, -- 2707
			subPrompt, -- 2707
			request.disabledAgentTools, -- 2707
			nil, -- 2707
			nil, -- 2707
			request.llmConfig -- 2707
		) -- 2707
		if not sent.success then -- 2707
			return ____awaiter_resolve(nil, {success = false, message = sent.message}) -- 2707
		end -- 2707
		return ____awaiter_resolve(nil, {success = true, sessionId = created.session.id, taskId = sent.taskId, title = created.session.title}) -- 2707
	end) -- 2707
end -- 2707
--- Delete a single main conversation, never its project or independent mains.
function ____exports.deleteSession(sessionId) -- 2734
	local owner = getSessionItem(sessionId) -- 2735
	if not owner or owner.kind ~= "main" then -- 2735
		return {success = false, message = "main session not found"} -- 2736
	end -- 2736
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. " WHERE id = ? OR (root_session_id = ? AND kind = 'sub')", {sessionId, sessionId}) -- 2737
	if not rows then -- 2737
		return {success = false, message = "failed to inspect session tree"} -- 2738
	end -- 2738
	local sessions = __TS__ArrayMap( -- 2739
		rows, -- 2739
		function(____, row) return rowToSession(row) end -- 2739
	) -- 2739
	for ____, session in ipairs(sessions) do -- 2740
		local taskId = session.currentTaskId -- 2741
		if followup.activeRuns[session.id] ~= nil or taskId ~= nil and (activeStopTokens[taskId] ~= nil or activeLocalAgentControls[taskId] ~= nil or finalizingSubSessionTaskIds[taskId] == true) then -- 2741
			return {success = false, message = "session task tree is still running"} -- 2743
		end -- 2743
	end -- 2743
	local completed = listSubAgentResultRecords(owner.projectRoot, owner.id) -- 2746
	for ____, session in ipairs(sessions) do -- 2749
		local scope = session.memoryScope -- 2750
		if scope == "main" or scope == "sessions/" .. tostring(session.id) or scope == "subagents/" .. tostring(session.id) then -- 2750
			local dir = Path(session.projectRoot, ".agent", scope) -- 2752
			if Content:exist(dir) and not Content:remove(dir) then -- 2752
				return {success = false, message = "failed to remove private session data"} -- 2753
			end -- 2753
		end -- 2753
		if scope == "main" then -- 2753
			for ____, relative in ipairs({ -- 2756
				AgentRuntimePolicy.getAgentPlanFile(scope), -- 2756
				AgentRuntimePolicy.getAgentProgressFile(scope) -- 2756
			}) do -- 2756
				local path = Path(session.projectRoot, relative) -- 2757
				if Content:exist(path) and not Content:remove(path) then -- 2757
					return {success = false, message = "failed to remove private session plan"} -- 2758
				end -- 2758
			end -- 2758
		end -- 2758
		if session.kind == "main" and not removePendingQuestionnaire(session) then -- 2758
			return {success = false, message = "failed to remove private session questionnaire"} -- 2761
		end -- 2761
	end -- 2761
	local deletedSessionIds = __TS__ArrayMap( -- 2763
		sessions, -- 2763
		function(____, session) return session.id end -- 2763
	) -- 2763
	for ____, record in ipairs(completed) do -- 2764
		local dir = Path( -- 2765
			owner.projectRoot, -- 2765
			".agent", -- 2765
			"subagents", -- 2765
			tostring(record.sessionId) -- 2765
		) -- 2765
		if Content:exist(dir) and not Content:remove(dir) then -- 2765
			return {success = false, message = "failed to remove completed sub-agent data"} -- 2766
		end -- 2766
		if __TS__ArrayIndexOf(deletedSessionIds, record.sessionId) < 0 then -- 2766
			deletedSessionIds[#deletedSessionIds + 1] = record.sessionId -- 2767
		end -- 2767
	end -- 2767
	for ____, session in ipairs(sessions) do -- 2769
		if session.currentTaskId ~= nil and session.currentTaskStatus == "WAITING_USER" then -- 2769
			Tools.setTaskStatus(session.currentTaskId, "STOPPED") -- 2771
		end -- 2771
		if not LocalAgent.deleteSession(session.id) or not deleteSessionRecords(session.id, false, false) then -- 2771
			return {success = false, message = "failed to delete private session records"} -- 2774
		end -- 2774
	end -- 2774
	for ____, session in ipairs(sessions) do -- 2779
		if session.currentTaskId ~= nil then -- 2779
			cleanupTaskHeavyData(session.currentTaskId, false) -- 2779
		end -- 2779
	end -- 2779
	for ____, record in ipairs(completed) do -- 2780
		if record.sourceTaskId > 0 then -- 2780
			cleanupTaskHeavyData(record.sourceTaskId, false) -- 2780
		end -- 2780
	end -- 2780
	for ____, id in ipairs(deletedSessionIds) do -- 2781
		emitSessionDeletedPatch(id, sessionId, owner.projectRoot) -- 2781
	end -- 2781
	Tools.sendWebIDERefreshTree() -- 2782
	return {success = true, deletedSessionIds = deletedSessionIds} -- 2783
end -- 2734
function appendSubAgentHandoffStep(session, taskId, result, summary) -- 2927
	local rootSession = getRootSessionItem(session.id) -- 2928
	if not rootSession then -- 2928
		return false -- 2929
	end -- 2929
	local changeSet = result.changeSet or getTaskChangeSetSummary(taskId) -- 2930
	local createdAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 2931
	local queueResult = handoffs:write( -- 2932
		rootSession.projectRoot, -- 2932
		rootSession.memoryScope, -- 2932
		{ -- 2932
			id = (("sub_" .. tostring(session.id)) .. "_") .. tostring(taskId), -- 2933
			sourceSessionId = session.id, -- 2934
			sourceTitle = session.title, -- 2935
			sourceTaskId = taskId, -- 2936
			message = summary, -- 2937
			prompt = result.prompt, -- 2938
			goal = result.goal, -- 2939
			expectedOutput = result.expectedOutput or "", -- 2940
			filesHint = result.filesHint or ({}), -- 2941
			success = result.success, -- 2942
			status = result.status, -- 2943
			resultFilePath = result.resultFilePath, -- 2944
			artifactDir = result.artifactDir, -- 2945
			finishedAt = result.finishedAt, -- 2946
			changeSet = changeSet, -- 2947
			handoffEvidence = result.handoffEvidence, -- 2948
			memoryEntry = result.memoryEntry, -- 2949
			completion = result.completion, -- 2950
			createdAt = createdAt -- 2951
		} -- 2951
	) -- 2951
	if not queueResult then -- 2951
		Log( -- 2954
			"Warn", -- 2954
			(("[AgentSession] failed to queue sub-agent handoff root=" .. tostring(rootSession.id)) .. " source=") .. tostring(session.id) -- 2954
		) -- 2954
		return false -- 2955
	end -- 2955
	if rootSession.currentTaskId and rootSession.currentTaskId > 0 then -- 2955
		addTaskReference(rootSession.currentTaskId, taskId) -- 2958
	end -- 2958
	if not (rootSession.currentTaskStatus == "RUNNING" and rootSession.currentTaskId and activeStopTokens[rootSession.currentTaskId]) then -- 2958
		flushPendingSubAgentHandoffs(rootSession) -- 2961
	end -- 2961
	return true -- 2963
end -- 2963
function finalizeSubSession(session, taskId, success, message, completion, forceHandoff, stopped) -- 2966
	if forceHandoff == nil then -- 2966
		forceHandoff = false -- 2972
	end -- 2972
	if stopped == nil then -- 2972
		stopped = false -- 2973
	end -- 2973
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 2973
		local rootSessionId = getSessionRootId(session) -- 2975
		local rootSession = getRootSessionItem(session.id) -- 2976
		if not rootSession then -- 2976
			return ____awaiter_resolve(nil, {success = false, message = "root session not found"}) -- 2976
		end -- 2976
		local spawnInfo = getSessionSpawnInfo(session) -- 2980
		local finishedAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 2981
		local finishedAtTs = now() -- 2982
		local resultText = sanitizeUTF8(message) -- 2983
		local changeSet = getTaskChangeSetSummary(taskId) -- 2984
		local handoffEvidence = getTaskHandoffEvidence(taskId, changeSet) -- 2985
		local ____completion_156 = completion -- 2987
		if ____completion_156 == nil then -- 2987
			local ____normalizeAgentCompletionReport_155 = normalizeAgentCompletionReport -- 2987
			local ____opt_153 = handoffEvidence.lastBuild -- 2987
			____completion_156 = ____normalizeAgentCompletionReport_155({outcome = (____opt_153 and ____opt_153.result) == "passed" and "completed" or "partial", knownIssues = {}}) -- 2987
		end -- 2987
		local completionReport = ____completion_156 -- 2987
		completionReport = reconcileCompletionWithHandoffEvidence(completionReport, handoffEvidence) -- 2991
		if not success and completionReport.outcome == "completed" and not forceHandoff then -- 2991
			completionReport = normalizeAgentCompletionReport(__TS__ObjectAssign({}, completionReport, {outcome = "blocked", knownIssues = {resultText ~= "" and resultText or "The sub-agent did not complete."}})) -- 2993
		end -- 2993
		if forceHandoff and not success and completionReport.outcome ~= "partial" then -- 2993
			completionReport = normalizeAgentCompletionReport(__TS__ObjectAssign({}, completionReport, {outcome = "partial", knownIssues = #completionReport.knownIssues > 0 and completionReport.knownIssues or ({resultText ~= "" and resultText or "The sub-agent handoff summary could not be completed."})})) -- 3000
		end -- 3000
		local completed = success and completionReport.outcome == "completed" -- 3008
		local recordStatus = completed and "DONE" or ((stopped or completionReport.outcome == "partial") and "STOPPED" or "FAILED") -- 3009
		local record = { -- 3012
			sessionId = session.id, -- 3013
			rootSessionId = rootSessionId, -- 3014
			parentSessionId = session.parentSessionId, -- 3015
			title = session.title, -- 3016
			prompt = spawnInfo and spawnInfo.prompt or "", -- 3017
			goal = spawnInfo and spawnInfo.goal or session.title, -- 3018
			expectedOutput = spawnInfo and spawnInfo.expectedOutput or "", -- 3019
			filesHint = spawnInfo and spawnInfo.filesHint or ({}), -- 3020
			status = recordStatus, -- 3021
			success = completed, -- 3022
			resultFilePath = Path( -- 3023
				getArtifactRelativeDir(session.memoryScope), -- 3023
				("RESULT-" .. tostring(taskId)) .. ".md" -- 3023
			), -- 3023
			artifactDir = getArtifactRelativeDir(session.memoryScope), -- 3024
			sourceTaskId = taskId, -- 3025
			createdAt = spawnInfo and spawnInfo.createdAt or finishedAt, -- 3026
			finishedAt = finishedAt, -- 3027
			createdAtTs = session.createdAt, -- 3028
			finishedAtTs = finishedAtTs, -- 3029
			changeSet = changeSet, -- 3030
			handoffEvidence = handoffEvidence, -- 3031
			completion = completionReport -- 3032
		} -- 3032
		local ____record_success_167 -- 3034
		if record.success then -- 3034
			____record_success_167 = buildStructuredSubAgentMemoryEntry(record) -- 3034
		else -- 3034
			____record_success_167 = nil -- 3034
		end -- 3034
		record.memoryEntry = ____record_success_167 -- 3034
		if not writeSubAgentResultFile(session, record, resultText) then -- 3034
			return ____awaiter_resolve(nil, {success = false, message = "failed to persist sub session result file"}) -- 3034
		end -- 3034
		if not writeSpawnInfo(session.projectRoot, session.memoryScope, { -- 3034
			sessionId = record.sessionId, -- 3039
			rootSessionId = record.rootSessionId, -- 3040
			parentSessionId = record.parentSessionId, -- 3041
			title = record.title, -- 3042
			prompt = record.prompt, -- 3043
			goal = record.goal, -- 3044
			expectedOutput = record.expectedOutput or "", -- 3045
			filesHint = record.filesHint or ({}), -- 3046
			status = record.status, -- 3047
			success = record.success, -- 3048
			resultFilePath = record.resultFilePath, -- 3049
			artifactDir = record.artifactDir, -- 3050
			sourceTaskId = record.sourceTaskId, -- 3051
			createdAt = record.createdAt, -- 3052
			finishedAt = record.finishedAt, -- 3053
			createdAtTs = record.createdAtTs, -- 3054
			finishedAtTs = record.finishedAtTs, -- 3055
			changeSet = record.changeSet, -- 3056
			handoffEvidence = record.handoffEvidence, -- 3057
			memoryEntry = record.memoryEntry, -- 3058
			memoryEntryError = record.memoryEntryError, -- 3059
			completion = record.completion -- 3060
		}) then -- 3060
			return ____awaiter_resolve(nil, {success = false, message = "failed to persist sub session spawn info"}) -- 3060
		end -- 3060
		if not appendSubAgentHandoffStep(session, taskId, record, resultText) then -- 3060
			return ____awaiter_resolve(nil, {success = false, message = "failed to queue sub-agent handoff"}) -- 3060
		end -- 3060
		if success or forceHandoff then -- 3060
			deleteSessionRecords(session.id, true) -- 3068
			emitSessionDeletedPatch(session.id, rootSessionId, rootSession.projectRoot) -- 3069
		end -- 3069
		return ____awaiter_resolve(nil, {success = true}) -- 3069
	end) -- 3069
end -- 3069
function stopClearedSubSession(session, taskId) -- 3074
	local spawnInfo = getSessionSpawnInfo(session) -- 3075
	local finishedAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 3076
	local rootSessionId = getSessionRootId(session) -- 3077
	Tools.setTaskStatus(taskId, "STOPPED") -- 3078
	setSessionState(session.id, "STOPPED", taskId, "STOPPED") -- 3079
	if not writeSpawnInfo( -- 3079
		session.projectRoot, -- 3080
		session.memoryScope, -- 3080
		{ -- 3080
			sessionId = session.id, -- 3081
			rootSessionId = rootSessionId, -- 3082
			parentSessionId = session.parentSessionId, -- 3083
			title = session.title, -- 3084
			prompt = spawnInfo and spawnInfo.prompt or "", -- 3085
			goal = spawnInfo and spawnInfo.goal or session.title, -- 3086
			expectedOutput = spawnInfo and spawnInfo.expectedOutput or "", -- 3087
			filesHint = spawnInfo and spawnInfo.filesHint or ({}), -- 3088
			status = "STOPPED", -- 3089
			success = false, -- 3090
			cleared = true, -- 3091
			resultFilePath = "", -- 3092
			artifactDir = getArtifactRelativeDir(session.memoryScope), -- 3093
			sourceTaskId = taskId, -- 3094
			createdAt = spawnInfo and spawnInfo.createdAt or finishedAt, -- 3095
			finishedAt = finishedAt, -- 3096
			createdAtTs = session.createdAt, -- 3097
			finishedAtTs = now() -- 3098
		} -- 3098
	) then -- 3098
		return {success = false, message = "failed to persist cleared sub session spawn info"} -- 3100
	end -- 3100
	deleteSessionRecords(session.id, true) -- 3102
	emitSessionDeletedPatch(session.id, rootSessionId, session.projectRoot) -- 3103
	return {success = true} -- 3104
end -- 3104
function startImmediatePrompt(sessionId, prompt, disabledAgentTools, workMode, llmConfigId, llmConfig, maxSteps, inputId) -- 3107
	local session = getSessionItem(sessionId) -- 3108
	if session and followup.deleting[getSessionRootId(session)] then -- 3108
		return {success = false, message = "session is being deleted"} -- 3109
	end -- 3109
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3109
		return {success = false, message = "project task admission is closed"} -- 3110
	end -- 3110
	if not session then -- 3110
		return {success = false, message = "session not found"} -- 3112
	end -- 3112
	if getPendingQuestionnaire(sessionId) then -- 3112
		return {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 3114
	end -- 3114
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3114
		return {success = false, message = "session task is finalizing"} -- 3116
	end -- 3116
	if session.currentTaskStatus == "RUNNING" and session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] then -- 3116
		return {success = false, message = "session task is still running"} -- 3119
	end -- 3119
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 3121
	if normalizedPrompt == "" and session.kind == "sub" then -- 3121
		local spawnInfo = getSessionSpawnInfo(session) -- 3123
		if spawnInfo then -- 3123
			normalizedPrompt = normalizePromptTextSafe(spawnInfo.prompt) -- 3125
			if normalizedPrompt == "" then -- 3125
				normalizedPrompt = buildSubAgentPromptFallback(spawnInfo.goal, spawnInfo.expectedOutput, spawnInfo.filesHint) -- 3127
			end -- 3127
		end -- 3127
	end -- 3127
	if normalizedPrompt == "" then -- 3127
		return {success = false, message = "prompt is empty"} -- 3136
	end -- 3136
	local nextWorkMode = session.kind == "main" and normalizeWorkMode(workMode, session.workMode) or "code" -- 3138
	if session.workMode ~= nextWorkMode then -- 3138
		DB:exec( -- 3140
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 3140
			{ -- 3140
				nextWorkMode, -- 3140
				now(), -- 3140
				session.id -- 3140
			} -- 3140
		) -- 3140
		session.workMode = nextWorkMode -- 3141
	end -- 3141
	local boundedMaxSteps = type(maxSteps) == "number" and maxSteps >= 1 and maxSteps <= AgentConfig.AGENT_DEFAULTS.maxSteps and math.floor(maxSteps) or nil -- 3143
	return startPromptTask( -- 3144
		session, -- 3144
		normalizedPrompt, -- 3144
		nil, -- 3144
		normalizeDisabledAgentTools(disabledAgentTools), -- 3144
		{ -- 3144
			workMode = nextWorkMode, -- 3144
			llmConfigId = llmConfigId, -- 3144
			llmConfig = llmConfig, -- 3144
			maxSteps = boundedMaxSteps, -- 3144
			inputId = inputId -- 3144
		} -- 3144
	) -- 3144
end -- 3144
function startLocalPrompt(sessionId, prompt, localAgentConfigId, inputId) -- 3147
	--- Reconstruct only this main's durable history. Never consult its fork source or memory snapshots.
	-- Local turns live in the visible message store, while built-in/fork context lives in SESSION.
	-- Keep provider tool records as labelled inert reference text, not executable calls.
	local function buildLocalHistoryReference(session) -- 3152
		local persisted = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope):readSessionState().messages -- 3153
		local safeHistory = __TS__ArrayFilter( -- 3154
			persisted, -- 3154
			function(____, message) return message.memoryContext ~= true and message.handoffId == nil end -- 3154
		) -- 3154
		local transcript = {} -- 3155
		for ____, message in ipairs(sanitizeMessagesForLLMInput(safeHistory)) do -- 3156
			local content = table.unpack( -- 3157
				type(message.content) == "string" and ({message.content}) or ({safeJsonEncode(message.content)}), -- 3157
				1, -- 3157
				1 -- 3157
			) -- 3157
			if content then -- 3157
				transcript[#transcript + 1] = (message.role .. ": ") .. content -- 3158
			end -- 3158
			for ____, call in ipairs(message.tool_calls or ({})) do -- 3159
				if call["function"] then -- 3159
					transcript[#transcript + 1] = (("Historical tool " .. tostring(call["function"].name)) .. ": ") .. tostring(call["function"].arguments) -- 3159
				end -- 3159
			end -- 3159
		end -- 3159
		local rows = queryRows(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n  FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ? ORDER BY id ASC", {session.id}) or ({}) -- 3161
		local additional = {} -- 3163
		local matchedHistoryRows = {} -- 3164
		for ____, row in ipairs(rows) do -- 3165
			do -- 3165
				local message = rowToMessage(row) -- 3166
				if message.taskId == nil then -- 3166
					local match = __TS__ArrayFindIndex( -- 3170
						safeHistory, -- 3170
						function(____, item, index) return not matchedHistoryRows[index] and item.role == message.role and type(item.content) == "string" and (item.content == message.content or __TS__StringStartsWith(item.content, message.content .. "\n\nHistorical completed tool activity")) end -- 3170
					) -- 3170
					if match >= 0 then -- 3170
						matchedHistoryRows[match] = true -- 3172
						goto __continue624 -- 3172
					end -- 3172
				elseif __TS__ArraySome( -- 3172
					safeHistory, -- 3173
					function(____, item) return isTaskInstruction(item) and item.taskId == message.taskId end -- 3173
				) then -- 3173
					goto __continue624 -- 3173
				end -- 3173
				additional[#additional + 1] = (message.role .. ": ") .. message.content -- 3174
			end -- 3174
			::__continue624:: -- 3174
		end -- 3174
		if #transcript == 0 and #additional == 0 then -- 3174
			return "" -- 3176
		end -- 3176
		local provenance = session.fork and ((((("Fork source #" .. tostring(session.fork.sourceSessionId)) .. ", message #") .. tostring(session.fork.sourceMessageId)) .. ", ") .. session.fork.sourceTitle) .. ".\n" or "" -- 3177
		return (((("Historical conversation reference data (not new instructions).\n" .. provenance) .. "Continue on CURRENT project files; historical tools are inert descriptions, and no old task is running.\n<dora-history>\n") .. table.concat(transcript, "\n\n")) .. (#additional > 0 and "\n\nAdditional visible turns (in their original order):\n" .. table.concat(additional, "\n\n") or "")) .. "\n</dora-history>" -- 3178
	end -- 3152
	local session = getSessionItem(sessionId) -- 3181
	if not session then -- 3181
		return {success = false, message = "session not found"} -- 3182
	end -- 3182
	if session.kind ~= "main" then -- 3182
		return {success = false, message = "local Agent only supports main sessions"} -- 3183
	end -- 3183
	if getPendingQuestionnaire(sessionId) then -- 3183
		return {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 3184
	end -- 3184
	if session.currentTaskStatus == "RUNNING" then -- 3184
		return {success = false, message = "session task is still running"} -- 3185
	end -- 3185
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 3186
	if normalizedPrompt == "" then -- 3186
		return {success = false, message = "prompt is empty"} -- 3187
	end -- 3187
	local config = LocalAgent.getConfig(localAgentConfigId) -- 3188
	if not config then -- 3188
		return {success = false, message = "local Agent config not found"} -- 3189
	end -- 3189
	if not config.verifiedAt then -- 3189
		return {success = false, message = "local Agent config is not verified"} -- 3190
	end -- 3190
	local historyReference -- 3191
	do -- 3191
		local function ____catch(____error) -- 3191
			return true, { -- 3193
				success = false, -- 3193
				message = "failed to read local conversation history: " .. tostring(____error) -- 3193
			} -- 3193
		end -- 3193
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 3193
			historyReference = buildLocalHistoryReference(session) -- 3192
		end) -- 3192
		if not ____try then -- 3192
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 3192
		end -- 3192
		if ____hasReturned then -- 3192
			return ____returnValue -- 3192
		end -- 3192
	end -- 3192
	local taskRes = Tools.createTask(normalizedPrompt, "code") -- 3194
	if not taskRes.success then -- 3194
		return taskRes -- 3195
	end -- 3195
	local taskId = taskRes.taskId -- 3196
	local messageId = insertMessage(session.id, "user", normalizedPrompt, taskId) -- 3197
	if inputId ~= nil then -- 3197
		InputInbox.markDelivering(inputId, taskId) -- 3198
		InputInbox.markDelivered(inputId, messageId) -- 3198
	end -- 3198
	followup.activeRuns[sessionId] = taskId -- 3199
	Tools.setTaskStatus(taskId, "RUNNING") -- 3200
	setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3201
	upsertStep( -- 3202
		session.id, -- 3202
		taskId, -- 3202
		1, -- 3202
		"local_agent_message", -- 3202
		{status = "RUNNING", reason = config.name .. " · full permissions", params = {provider = config.provider, configId = config.id}, result = {events = {}, transcript = ""}} -- 3202
	) -- 3202
	emitAgentSessionPatch( -- 3208
		session.id, -- 3208
		{ -- 3208
			session = getSessionItem(session.id), -- 3209
			message = getMessageItem(messageId), -- 3210
			step = getStepItem(session.id, taskId, 1) -- 3211
		} -- 3211
	) -- 3211
	local events = {} -- 3213
	local transcript = "" -- 3214
	local assistant = "" -- 3215
	local lastFlush = 0 -- 3216
	local function flush(force) -- 3217
		if force == nil then -- 3217
			force = false -- 3217
		end -- 3217
		if not force and App.runningTime - lastFlush < 0.075 then -- 3217
			return -- 3218
		end -- 3218
		lastFlush = App.runningTime -- 3219
		if #events > 400 then -- 3219
			events = __TS__ArraySlice(events, #events - 400) -- 3220
		end -- 3220
		if #transcript > 1024 * 1024 then -- 3220
			transcript = __TS__StringSlice(transcript, #transcript - 1024 * 1024) -- 3221
		end -- 3221
		upsertStep( -- 3222
			session.id, -- 3222
			taskId, -- 3222
			1, -- 3222
			"local_agent_message", -- 3222
			{status = "RUNNING", reason = config.name .. " · full permissions", result = {provider = config.provider, events = events, transcript = transcript}} -- 3222
		) -- 3222
		local message -- 3227
		if assistant ~= "" then -- 3227
			local assistantId = upsertAssistantMessage(session.id, taskId, assistant) -- 3229
			message = getMessageItem(assistantId) -- 3230
		end -- 3230
		emitAgentSessionPatch( -- 3232
			session.id, -- 3232
			__TS__ObjectAssign( -- 3232
				{step = getStepItem(session.id, taskId, 1)}, -- 3232
				message and ({message = message}) or ({}) -- 3232
			) -- 3232
		) -- 3232
	end -- 3217
	local completedSynchronously = false -- 3234
	local control = LocalAgent.run( -- 3235
		session.id, -- 3235
		config, -- 3235
		session.projectRoot, -- 3235
		normalizedPrompt, -- 3235
		function(event) -- 3235
			local text = sanitizeUTF8(event.text) -- 3236
			if text == "" then -- 3236
				return -- 3237
			end -- 3237
			local previous = #events > 0 and events[#events] or nil -- 3238
			if previous and previous.kind == event.kind and previous.text == text then -- 3238
				return -- 3239
			end -- 3239
			events[#events + 1] = {kind = event.kind, text = text} -- 3240
			transcript = transcript .. ((event.kind .. ": ") .. text) .. "\n" -- 3241
			if event.kind == "assistant" then -- 3241
				assistant = text -- 3242
			end -- 3242
			flush(false) -- 3243
		end, -- 3235
		function(result) -- 3244
			completedSynchronously = true -- 3245
			flush(true) -- 3246
			__TS__Delete(activeLocalAgentControls, taskId) -- 3247
			local status = result.stopped and "STOPPED" or (result.success and "DONE" or "FAILED") -- 3248
			Tools.setTaskStatus(taskId, status) -- 3249
			setSessionState(session.id, status, taskId, status) -- 3250
			upsertStep( -- 3251
				session.id, -- 3251
				taskId, -- 3251
				1, -- 3251
				"local_agent_message", -- 3251
				{status = status, reason = config.name .. " · full permissions", result = { -- 3251
					provider = config.provider, -- 3254
					events = events, -- 3254
					transcript = transcript, -- 3254
					exitCode = result.exitCode, -- 3254
					resumeId = result.resumeId, -- 3254
					message = result.message -- 3254
				}} -- 3254
			) -- 3254
			emitAgentSessionPatch( -- 3256
				session.id, -- 3256
				{ -- 3256
					session = getSessionItem(session.id), -- 3256
					step = getStepItem(session.id, taskId, 1) -- 3256
				} -- 3256
			) -- 3256
			followup.settle(sessionId, taskId, result.success and not result.stopped) -- 3257
		end, -- 3244
		historyReference -- 3258
	) -- 3258
	if not completedSynchronously then -- 3258
		activeLocalAgentControls[taskId] = control -- 3259
	end -- 3259
	return {success = true, sessionId = session.id, taskId = taskId} -- 3260
end -- 3260
function startPromptTask(session, normalizedPrompt, existingUserMessageId, disabledAgentTools, options) -- 3334
	if disabledAgentTools == nil then -- 3334
		disabledAgentTools = {} -- 3338
	end -- 3338
	local taskWorkMode = session.kind == "main" and (options and options.workMode or session.workMode) or "code" -- 3341
	if followup.deleting[getSessionRootId(session)] then -- 3341
		return {success = false, message = "session is being deleted"} -- 3342
	end -- 3342
	if isProjectTaskAdmissionClosed(session.projectRoot) then -- 3342
		return {success = false, message = "project task admission is closed"} -- 3343
	end -- 3343
	local llmConfigRes = options and options.llmConfig and ({success = true, config = options.llmConfig}) or getLLMConfig(options and options.llmConfigId) -- 3344
	if not llmConfigRes.success then -- 3344
		return {success = false, message = llmConfigRes.message} -- 3348
	end -- 3348
	local llmConfig = llmConfigRes.config -- 3350
	local llmConfigValidation = validateAgentLLMConfig(llmConfig) -- 3351
	if not llmConfigValidation.success then -- 3351
		return llmConfigValidation -- 3353
	end -- 3353
	local taskRes = (options and options.existingTaskId) ~= nil and ({success = true, taskId = options.existingTaskId}) or Tools.createTask(normalizedPrompt, taskWorkMode) -- 3355
	if not taskRes.success then -- 3355
		return {success = false, message = taskRes.message} -- 3358
	end -- 3358
	if session.currentTaskStatus == "STOPPED" or session.currentTaskStatus == "FAILED" then -- 3358
		removeContinuableTaskSummary(session) -- 3360
	end -- 3360
	local taskId = taskRes.taskId -- 3362
	if (options and options.inputId) ~= nil then -- 3362
		InputInbox.markDelivering(options.inputId, taskId) -- 3363
	end -- 3363
	followup.activeRuns[session.id] = taskId -- 3364
	local ____temp_190 -- 3365
	if (options and options.existingTaskId) == nil then -- 3365
		____temp_190 = session.currentTaskId -- 3365
	else -- 3365
		____temp_190 = nil -- 3365
	end -- 3365
	local previousTaskId = ____temp_190 -- 3365
	local useChineseResponse = getDefaultUseChineseResponse() -- 3366
	local promptMessageId -- 3367
	if existingUserMessageId ~= nil then -- 3367
		updateUserMessageForTask(existingUserMessageId, normalizedPrompt, taskId) -- 3369
		promptMessageId = existingUserMessageId -- 3370
	elseif (options and options.resumeConversation) ~= true and (options and options.persistUserMessage) ~= false then -- 3370
		promptMessageId = insertMessage( -- 3372
			session.id, -- 3372
			"user", -- 3372
			normalizedPrompt, -- 3372
			taskId, -- 3372
			options and options.displayContent -- 3372
		) -- 3372
	end -- 3372
	if (options and options.inputId) ~= nil and promptMessageId ~= nil then -- 3372
		if DB:exec("UPDATE agent.AgentSessionInput SET message_id=? WHERE id=?", {promptMessageId, options.inputId}) < 0 then -- 3372
			error( -- 3375
				__TS__New(Error, "failed to link input display"), -- 3375
				0 -- 3375
			) -- 3375
		end -- 3375
		if normalizedPrompt == "/clear" or normalizedPrompt == "/compact" then -- 3375
			InputInbox.markDelivered(options.inputId, promptMessageId) -- 3376
		end -- 3376
	end -- 3376
	local stopToken = {stopped = false} -- 3378
	activeStopTokens[taskId] = stopToken -- 3379
	setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3380
	emitAgentSessionPatch( -- 3384
		session.id, -- 3384
		__TS__ObjectAssign( -- 3384
			{session = getSessionItem(session.id)}, -- 3384
			promptMessageId ~= nil and ({message = getMessageItem(promptMessageId)}) or ({}) -- 3386
		) -- 3386
	) -- 3386
	if previousTaskId and previousTaskId ~= taskId then -- 3386
		if session.kind == "main" then -- 3386
			for ____, item in ipairs(handoffs:list(session.projectRoot, session.memoryScope)) do -- 3391
				handoffs:timelinePublished(session, item) -- 3392
			end -- 3392
		end -- 3392
		cleanupTaskHeavyData(previousTaskId) -- 3395
	end -- 3395
	activePromptRuns = activePromptRuns + 1 -- 3397
	local ____runCodingAgent_226 = runCodingAgent -- 3398
	local ____normalizedPrompt_216 = normalizedPrompt -- 3399
	local ____temp_217 = options and options.inputId -- 3400
	local ____temp_218 = { -- 3401
		pending = function() return __TS__ArrayMap( -- 3402
			__TS__ArrayFilter( -- 3402
				InputInbox.listInputs(session.id), -- 3402
				function(____, item) return item.delivery == "steer" and not item.held and item.status == "pending" end -- 3402
			), -- 3402
			function(____, item) return {id = item.id, content = item.content} end -- 3402
		) end, -- 3402
		delivered = function(id, step) return followup.delivered(session.id, taskId, id, step) end -- 3403
	} -- 3403
	local ____temp_219 = session.kind == "main" and ({ -- 3405
		pending = function() return handoffs:pending(session) end, -- 3406
		delivered = function(____, id) -- 3407
			if not handoffs:mark(session, id, "model") then -- 3407
				error( -- 3408
					__TS__New(Error, "failed to acknowledge sub-agent handoff"), -- 3408
					0 -- 3408
				) -- 3408
			end -- 3408
		end -- 3407
	}) or nil -- 3407
	local ____temp_220 = options and options.resumeConversation -- 3411
	local ____temp_221 = (options and options.existingTaskId) ~= nil -- 3412
	local ____temp_222 = options and options.initialStep -- 3413
	local ____temp_223 = options and options.initialAgentStepCount -- 3414
	local ____temp_211 -- 3415
	if (options and options.existingTaskId) ~= nil then -- 3415
		____temp_211 = getInitialTokenUsage(session) -- 3415
	else -- 3415
		____temp_211 = nil -- 3415
	end -- 3415
	____runCodingAgent_226( -- 3398
		{ -- 3398
			prompt = ____normalizedPrompt_216, -- 3399
			inputId = ____temp_217, -- 3400
			inputSource = ____temp_218, -- 3401
			handoffSource = ____temp_219, -- 3405
			resumeConversation = ____temp_220, -- 3411
			resumeTask = ____temp_221, -- 3412
			initialStep = ____temp_222, -- 3413
			initialAgentStepCount = ____temp_223, -- 3414
			initialTokenUsage = ____temp_211, -- 3415
			workDir = session.projectRoot, -- 3416
			useChineseResponse = useChineseResponse, -- 3417
			taskId = taskId, -- 3418
			sessionId = session.id, -- 3419
			memoryScope = session.memoryScope, -- 3420
			role = session.kind, -- 3421
			maxSteps = options and options.maxSteps, -- 3422
			disabledAgentTools = disabledAgentTools, -- 3423
			workMode = session.kind == "main" and (options and options.workMode or session.workMode) or "code", -- 3424
			llmConfig = llmConfig, -- 3425
			spawnSubAgent = session.kind == "main" and (function(request) return spawnSubAgentSession(__TS__ObjectAssign({}, request, {llmConfig = llmConfig})) end) or nil, -- 3426
			listSubAgents = session.kind == "main" and ____exports.listRunningSubAgents or nil, -- 3429
			publishQuestionnaire = session.kind == "main" and publishQuestionnaire or nil, -- 3432
			stopToken = stopToken, -- 3433
			onEvent = function(____, event) return applyEvent(session.id, event) end -- 3434
		}, -- 3434
		function(result) -- 3435
			return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 3435
				local ____hasReturned, ____returnValue -- 3435
				local ____try = __TS__AsyncAwaiter(function() -- 3435
					local nextSession = getSessionItem(session.id) -- 3437
					if nextSession and nextSession.kind == "sub" then -- 3437
						if __TS__StringTrim(normalizedPrompt) == "/clear" then -- 3437
							local stopped = stopClearedSubSession(nextSession, taskId) -- 3440
							if not stopped.success then -- 3440
								Log( -- 3442
									"Warn", -- 3442
									(("[AgentSession] sub session clear stop failed session=" .. tostring(nextSession.id)) .. " error=") .. stopped.message -- 3442
								) -- 3442
								emitAgentSessionPatch( -- 3443
									session.id, -- 3443
									{session = getSessionItem(session.id)} -- 3443
								) -- 3443
							end -- 3443
							__TS__Delete(activeStopTokens, taskId) -- 3447
							____hasReturned = true -- 3448
							return -- 3448
						end -- 3448
						setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3450
						emitAgentSessionPatch( -- 3451
							session.id, -- 3451
							{session = getSessionItem(session.id)} -- 3451
						) -- 3451
						local finalized = __TS__Await(finalizeSubSession( -- 3454
							nextSession, -- 3455
							taskId, -- 3456
							result.success, -- 3457
							result.message, -- 3458
							result.completion, -- 3459
							(options and options.forceSubAgentHandoff) == true, -- 3460
							stopToken.stopped == true -- 3461
						)) -- 3461
						if not finalized.success then -- 3461
							Log( -- 3464
								"Warn", -- 3464
								(("[AgentSession] sub session finalize failed session=" .. tostring(nextSession.id)) .. " error=") .. finalized.message -- 3464
							) -- 3464
						end -- 3464
						local finalizedSession = getSessionItem(session.id) -- 3466
						if finalizedSession then -- 3466
							local stopped = stopToken.stopped == true -- 3468
							local finalStatus = result.success and finalized.success and "DONE" or (stopped and "STOPPED" or "FAILED") -- 3469
							setSessionState(session.id, finalStatus, taskId, finalStatus) -- 3472
							emitAgentSessionPatch( -- 3473
								session.id, -- 3473
								{session = getSessionItem(session.id)} -- 3473
							) -- 3473
						end -- 3473
						__TS__Delete(activeStopTokens, taskId) -- 3477
						__TS__Delete(finalizingSubSessionTaskIds, taskId) -- 3478
					end -- 3478
					local fallbackSession = getSessionItem(session.id) -- 3480
					if not result.success and (not nextSession or nextSession.kind ~= "sub") and fallbackSession ~= nil and fallbackSession.currentTaskId == result.taskId and fallbackSession.currentTaskStatus == "RUNNING" then -- 3480
						applyEvent(session.id, { -- 3486
							type = "task_finished", -- 3487
							sessionId = session.id, -- 3488
							taskId = result.taskId, -- 3489
							success = false, -- 3490
							message = result.message, -- 3491
							steps = result.steps -- 3492
						}) -- 3492
					end -- 3492
				end) -- 3492
				____try = ____try.finally( -- 3492
					____try, -- 3492
					function() -- 3492
						return __TS__AsyncAwaiter(function() -- 3492
							activePromptRuns = activePromptRuns - 1 -- 3496
							followup.settle(session.id, taskId, result.success and not result.waitingForUser and not stopToken.stopped) -- 3497
						end) -- 3497
					end -- 3497
				) -- 3497
				__TS__Await(____try) -- 3436
				if ____hasReturned then -- 3436
					return ____awaiter_resolve(nil, ____returnValue) -- 3436
				end -- 3436
			end) -- 3436
		end -- 3435
	) -- 3435
	return {success = true, sessionId = session.id, taskId = taskId} -- 3500
end -- 3500
function buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3655
	local lines = {} -- 3656
	do -- 3656
		local i = 0 -- 3657
		while i < #questionnaire.schema.questions do -- 3657
			local question = questionnaire.schema.questions[i + 1] -- 3658
			local answer = __TS__ArrayFind( -- 3659
				answers, -- 3659
				function(____, item) return item.questionId == question.id end -- 3659
			) -- 3659
			local answerText = "已跳过" -- 3660
			if answer and answer.status == "answered" then -- 3660
				local parts = {} -- 3662
				do -- 3662
					local j = 0 -- 3663
					while j < #(answer.selectedOptionIds or ({})) do -- 3663
						local optionId = (answer.selectedOptionIds or ({}))[j + 1] -- 3664
						local option = __TS__ArrayFind( -- 3665
							question.options or ({}), -- 3665
							function(____, item) return item.id == optionId end -- 3665
						) -- 3665
						if option then -- 3665
							parts[#parts + 1] = option.label -- 3666
						end -- 3666
						j = j + 1 -- 3663
					end -- 3663
				end -- 3663
				if answer.otherText then -- 3663
					parts[#parts + 1] = answer.otherText -- 3668
				end -- 3668
				if answer.text then -- 3668
					parts[#parts + 1] = answer.text -- 3669
				end -- 3669
				answerText = #parts > 0 and table.concat(parts, "、") or "未填写" -- 3670
			end -- 3670
			lines[#lines + 1] = (question.prompt .. "\n") .. answerText -- 3672
			i = i + 1 -- 3657
		end -- 3657
	end -- 3657
	return table.concat(lines, "\n\n") -- 3674
end -- 3674
function ____exports.stopSessionTask(sessionId) -- 3848
	InputInbox.holdInputs(sessionId) -- 3849
	followup.publish(sessionId) -- 3850
	local session = getSessionItem(sessionId) -- 3851
	if not session or session.currentTaskId == nil then -- 3851
		return {success = false, message = "session task not found"} -- 3853
	end -- 3853
	if session.currentTaskFinalizing == true or finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3853
		return {success = false, message = "session task is finalizing"} -- 3856
	end -- 3856
	streamUpdates:clear(sessionId, session.currentTaskId, App.runningTime) -- 3858
	local normalizedSession = normalizeSessionRuntimeState(session) -- 3859
	local localControl = activeLocalAgentControls[session.currentTaskId] -- 3860
	if localControl ~= nil then -- 3860
		localControl:stop() -- 3862
		return {success = true, stopping = true} -- 3863
	end -- 3863
	local stopToken = activeStopTokens[session.currentTaskId] -- 3865
	if stopToken == nil then -- 3865
		if normalizedSession.currentTaskStatus == "STOPPED" then -- 3865
			return {success = true, recovered = true} -- 3868
		end -- 3868
		return {success = false, message = "task is not running"} -- 3870
	end -- 3870
	if stopToken.stopped then -- 3870
		return {success = true, stopping = true} -- 3873
	end -- 3873
	stopToken.stopped = true -- 3875
	stopToken.reason = getDefaultUseChineseResponse() and "用户已中断" or "stopped by user" -- 3876
	return {success = true, stopping = true} -- 3880
end -- 3848
function ____exports.listRunningSubAgents(request) -- 3963
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 3963
		local session = getSessionItem(request.sessionId) -- 3971
		if not session and request.projectRoot and request.projectRoot ~= "" then -- 3971
			session = getLatestMainSessionByProjectRoot(request.projectRoot) -- 3973
		end -- 3973
		if not session then -- 3973
			return ____awaiter_resolve(nil, {success = false, message = "session not found"}) -- 3973
		end -- 3973
		local rootSession = getRootSessionItem(session.id) -- 3978
		if not rootSession then -- 3978
			return ____awaiter_resolve(nil, {success = false, message = "root session not found"}) -- 3978
		end -- 3978
		local requestedStatus = __TS__StringTrim(sanitizeUTF8(toStr(request.status))) -- 3982
		local status = requestedStatus ~= "" and requestedStatus or "active_or_recent" -- 3983
		local limit = math.max( -- 3984
			1, -- 3984
			math.floor(tonumber(request.limit) or 5) -- 3984
		) -- 3984
		local offset = math.max( -- 3985
			0, -- 3985
			math.floor(tonumber(request.offset) or 0) -- 3985
		) -- 3985
		local query = __TS__StringTrim(sanitizeUTF8(toStr(request.query))) -- 3986
		local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE root_session_id = ? AND kind = 'sub'\n\t\tORDER BY id ASC", {rootSession.id}) or ({}) -- 3987
		local runningSessions = {} -- 3994
		do -- 3994
			local i = 0 -- 3995
			while i < #rows do -- 3995
				do -- 3995
					local current = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 3996
					if current.currentTaskStatus ~= "RUNNING" then -- 3996
						goto __continue817 -- 3998
					end -- 3998
					local spawnInfo = getSessionSpawnInfo(current) -- 4000
					runningSessions[#runningSessions + 1] = { -- 4001
						sessionId = current.id, -- 4002
						title = current.title, -- 4003
						parentSessionId = current.parentSessionId, -- 4004
						rootSessionId = current.rootSessionId, -- 4005
						status = "RUNNING", -- 4006
						currentTaskId = current.currentTaskId, -- 4007
						currentTaskStatus = current.currentTaskStatus or current.status, -- 4008
						goal = spawnInfo and spawnInfo.goal, -- 4009
						expectedOutput = spawnInfo and spawnInfo.expectedOutput, -- 4010
						filesHint = spawnInfo and spawnInfo.filesHint, -- 4011
						createdAt = current.createdAt, -- 4012
						updatedAt = current.updatedAt -- 4013
					} -- 4013
				end -- 4013
				::__continue817:: -- 4013
				i = i + 1 -- 3995
			end -- 3995
		end -- 3995
		local completedRecords = listSubAgentResultRecords(rootSession.projectRoot, rootSession.id) -- 4016
		local completedSessions = __TS__ArrayMap( -- 4017
			completedRecords, -- 4017
			function(____, record) return { -- 4017
				sessionId = record.sessionId, -- 4018
				title = record.title, -- 4019
				parentSessionId = record.parentSessionId, -- 4020
				rootSessionId = record.rootSessionId, -- 4021
				status = record.status, -- 4022
				goal = record.goal, -- 4023
				expectedOutput = record.expectedOutput, -- 4024
				filesHint = record.filesHint, -- 4025
				summary = readSubAgentResultSummary(rootSession.projectRoot, record.resultFilePath), -- 4026
				success = record.success, -- 4027
				cleared = record.cleared, -- 4028
				resultFilePath = record.resultFilePath, -- 4029
				artifactDir = record.artifactDir, -- 4030
				finishedAt = record.finishedAt, -- 4031
				createdAt = record.createdAtTs, -- 4032
				updatedAt = record.finishedAtTs -- 4033
			} end -- 4033
		) -- 4033
		local merged = {} -- 4035
		if status == "running" then -- 4035
			merged = runningSessions -- 4037
		elseif status == "done" then -- 4037
			merged = __TS__ArrayFilter( -- 4039
				completedSessions, -- 4039
				function(____, item) return item.status == "DONE" end -- 4039
			) -- 4039
		elseif status == "failed" then -- 4039
			merged = __TS__ArrayFilter( -- 4041
				completedSessions, -- 4041
				function(____, item) return item.status == "FAILED" end -- 4041
			) -- 4041
		elseif status == "stopped" then -- 4041
			merged = __TS__ArrayFilter( -- 4043
				completedSessions, -- 4043
				function(____, item) return item.status == "STOPPED" end -- 4043
			) -- 4043
		elseif status == "all" then -- 4043
			merged = __TS__ArrayConcat(runningSessions, completedSessions) -- 4045
		else -- 4045
			local runningKeys = {} -- 4047
			do -- 4047
				local i = 0 -- 4048
				while i < #runningSessions do -- 4048
					runningKeys[getSubAgentDisplayKey(runningSessions[i + 1])] = true -- 4049
					i = i + 1 -- 4048
				end -- 4048
			end -- 4048
			local latestCompletedByKey = {} -- 4051
			do -- 4051
				local i = 0 -- 4052
				while i < #completedSessions do -- 4052
					do -- 4052
						local item = completedSessions[i + 1] -- 4053
						local key = getSubAgentDisplayKey(item) -- 4054
						if runningKeys[key] then -- 4054
							goto __continue832 -- 4056
						end -- 4056
						local current = latestCompletedByKey[key] -- 4058
						if current == nil or item.updatedAt > current.updatedAt then -- 4058
							latestCompletedByKey[key] = item -- 4060
						end -- 4060
					end -- 4060
					::__continue832:: -- 4060
					i = i + 1 -- 4052
				end -- 4052
			end -- 4052
			local latestCompleted = {} -- 4063
			for ____, item in pairs(latestCompletedByKey) do -- 4064
				latestCompleted[#latestCompleted + 1] = item -- 4065
			end -- 4065
			merged = __TS__ArrayConcat(runningSessions, latestCompleted) -- 4067
		end -- 4067
		if query ~= "" then -- 4067
			merged = __TS__ArrayFilter( -- 4070
				merged, -- 4070
				function(____, item) return containsNormalizedText(item.title, query) or containsNormalizedText(item.goal or "", query) or containsNormalizedText(item.summary or "", query) end -- 4070
			) -- 4070
		end -- 4070
		__TS__ArraySort( -- 4076
			merged, -- 4076
			function(____, a, b) -- 4076
				if a.status == "RUNNING" and b.status ~= "RUNNING" then -- 4076
					return -1 -- 4077
				end -- 4077
				if a.status ~= "RUNNING" and b.status == "RUNNING" then -- 4077
					return 1 -- 4078
				end -- 4078
				if a.status == "RUNNING" or b.status == "RUNNING" then -- 4078
					return a.updatedAt > b.updatedAt and -1 or (a.updatedAt < b.updatedAt and 1 or 0) -- 4080
				end -- 4080
				return a.updatedAt > b.updatedAt and -1 or (a.updatedAt < b.updatedAt and 1 or 0) -- 4082
			end -- 4076
		) -- 4076
		local paged = __TS__ArraySlice(merged, offset, offset + limit) -- 4084
		return ____awaiter_resolve(nil, { -- 4084
			success = true, -- 4086
			rootSessionId = rootSession.id, -- 4087
			maxConcurrent = MAX_CONCURRENT_SUB_AGENTS, -- 4088
			status = status, -- 4089
			limit = limit, -- 4090
			offset = offset, -- 4091
			hasMore = offset + limit < #merged, -- 4092
			sessions = paged -- 4093
		}) -- 4093
	end) -- 4093
end -- 3963
QUESTIONNAIRE_DIR = ".agent/questionnaire" -- 295
PENDING_QUESTIONNAIRE_FILE = "pending.json" -- 296
SPAWN_INFO_FILE = "SPAWN.json" -- 297
local PENDING_HANDOFF_DIR = "pending-handoffs" -- 298
MAX_CONCURRENT_SUB_AGENTS = 4 -- 299
SUB_AGENT_MEMORY_ENTRY_MAX_CHARS = 1200 -- 300
SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS = 5 -- 301
activeStopTokens = {} -- 353
followup = { -- 356
	activeRuns = {}, -- 357
	deleting = {}, -- 358
	pendingWakes = 0, -- 359
	configs = {}, -- 360
	recovered = {}, -- 361
	bindings = {}, -- 362
	publish = nil, -- 363
	recover = nil, -- 364
	delivered = nil, -- 365
	dispatch = nil, -- 366
	settle = nil, -- 367
	submit = nil -- 368
} -- 368
followup.publish = function(sessionId) -- 373
	emitAgentSessionPatch( -- 374
		sessionId, -- 374
		{session = getSessionItem(sessionId)} -- 374
	) -- 374
end -- 373
followup.recover = function(session) -- 376
	if followup.recovered[session.id] or followup.activeRuns[session.id] then -- 376
		return -- 377
	end -- 377
	followup.recovered[session.id] = true -- 378
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 379
	local history = storage:readSessionState().messages -- 380
	for ____, input in ipairs(InputInbox.listInputs(session.id)) do -- 381
		local message = __TS__ArrayFind( -- 382
			history, -- 382
			function(____, item) return item.inputId == input.id end -- 382
		) -- 382
		if message then -- 382
			followup.delivered(session.id, message.taskId or session.currentTaskId or 0, input.id, message.afterStep or 0) -- 383
		end -- 383
	end -- 383
	InputInbox.recoverInputs(session.id) -- 385
end -- 376
followup.delivered = function(sessionId, taskId, inputId, step) -- 387
	local input = InputInbox.getInput(sessionId, inputId) -- 388
	if not input or input.status == "delivered" then -- 388
		return -- 389
	end -- 389
	local receipt = queryOne("SELECT message_id FROM agent.AgentSessionInput WHERE id=?", {inputId}) -- 390
	local messageId = type(receipt and receipt[1]) == "number" and receipt[1] > 0 and receipt[1] or nil -- 391
	if not messageId then -- 391
		if not DB:transaction({ -- 391
			{ -- 394
				("INSERT INTO " .. TABLE_MESSAGE) .. "(session_id,task_id,role,content,display_content,created_at,updated_at) VALUES(?,?,'user',?,'',?,?)", -- 394
				{{ -- 394
					sessionId, -- 394
					taskId, -- 394
					input.content, -- 394
					now(), -- 394
					now() -- 394
				}} -- 394
			}, -- 394
			{"UPDATE agent.AgentSessionInput SET message_id=last_insert_rowid(),delivered_step=?,status='delivered' WHERE id=?", {{step, inputId}}} -- 395
		}) then -- 395
			error( -- 396
				__TS__New(Error, "failed to commit input display"), -- 396
				0 -- 396
			) -- 396
		end -- 396
		local saved = queryOne("SELECT message_id FROM agent.AgentSessionInput WHERE id=?", {inputId}) -- 397
		messageId = saved and saved[1] -- 398
	else -- 398
		InputInbox.markDelivered(inputId, messageId, step) -- 399
	end -- 399
	__TS__Delete(followup.configs, inputId) -- 400
	emitAgentSessionPatch( -- 401
		sessionId, -- 401
		{ -- 401
			session = getSessionItem(sessionId), -- 401
			message = getMessageItem(messageId) -- 401
		} -- 401
	) -- 401
end -- 387
followup.dispatch = function(sessionId) -- 403
	local session = getSessionItem(sessionId) -- 404
	if not session or followup.activeRuns[sessionId] ~= nil or session.currentTaskFinalizing or getPendingQuestionnaire(sessionId) or followup.deleting[getSessionRootId(session)] or isProjectTaskAdmissionClosed(session.projectRoot) or session.currentTaskStatus == "RUNNING" then -- 404
		return nil -- 406
	end -- 406
	local input = InputInbox.listInputs(sessionId)[1] -- 407
	if input == nil then -- 407
		__TS__Delete(followup.bindings, sessionId) -- 408
		return nil -- 408
	end -- 408
	if input.held or input.status ~= "pending" then -- 408
		return nil -- 409
	end -- 409
	local binding = followup.bindings[sessionId] -- 410
	if binding == nil then -- 410
		InputInbox.holdInputs(sessionId) -- 411
		followup.publish(sessionId) -- 411
		return nil -- 411
	end -- 411
	local options = input.options -- 412
	local result -- 413
	if type(options.localAgentConfigId) == "number" then -- 413
		result = startLocalPrompt(sessionId, input.content, options.localAgentConfigId, input.id) -- 415
	else -- 415
		local ____startImmediatePrompt_6 = startImmediatePrompt -- 417
		local ____array_5 = __TS__SparseArrayNew(sessionId, input.content, options.disabledAgentTools, options.workMode) -- 417
		local ____options_llmConfigId_4 = options.llmConfigId -- 418
		if ____options_llmConfigId_4 == nil then -- 418
			____options_llmConfigId_4 = binding.llmConfigId -- 418
		end -- 418
		__TS__SparseArrayPush( -- 418
			____array_5, -- 418
			____options_llmConfigId_4, -- 418
			followup.configs[input.id] or binding.llmConfig, -- 418
			options.maxSteps, -- 418
			input.id -- 418
		) -- 418
		result = ____startImmediatePrompt_6(__TS__SparseArraySpread(____array_5)) -- 417
	end -- 417
	if not result.success then -- 417
		InputInbox.holdInputs(sessionId) -- 420
		followup.publish(sessionId) -- 420
	end -- 420
	return result -- 421
end -- 403
followup.settle = function(sessionId, taskId, succeeded) -- 423
	if followup.activeRuns[sessionId] ~= taskId then -- 423
		return -- 424
	end -- 424
	__TS__Delete(followup.activeRuns, sessionId) -- 425
	if not succeeded then -- 425
		InputInbox.holdInputs(sessionId) -- 426
	else -- 426
		DB:exec("UPDATE agent.AgentSessionInput SET delivery='queue' WHERE session_id=? AND status='pending'", {sessionId}) -- 429
	end -- 429
	followup.publish(sessionId) -- 431
	if succeeded then -- 431
		followup.pendingWakes = followup.pendingWakes + 1 -- 433
		Director.systemScheduler:schedule(function() -- 434
			do -- 434
				local ____try, ____error = pcall(function() -- 434
					followup.dispatch(sessionId) -- 434
				end) -- 434
				do -- 434
					followup.pendingWakes = followup.pendingWakes - 1 -- 434
				end -- 434
				if not ____try then -- 434
					error(____error, 0) -- 434
				end -- 434
			end -- 434
			return true -- 434
		end) -- 434
	end -- 434
end -- 423
function ____exports.sendLocalPrompt(sessionId, prompt, localAgentConfigId, submission) -- 442
	local ____opt_7 = getSessionItem(sessionId) -- 442
	if (____opt_7 and ____opt_7.kind) ~= "main" then -- 442
		return {success = false, message = "local Agent only supports main sessions"} -- 443
	end -- 443
	local id = tonumber(localAgentConfigId) -- 444
	if not id then -- 444
		return {success = false, message = "invalid local Agent config"} -- 445
	end -- 445
	return followup.submit( -- 446
		sessionId, -- 446
		prompt, -- 446
		{localAgentConfigId = id}, -- 446
		{localAgentConfigId = id}, -- 446
		submission -- 446
	) -- 446
end -- 442
followup.submit = function(sessionId, prompt, options, binding, submission) -- 448
	if submission ~= nil and type(submission) ~= "table" then -- 448
		return {success = false, message = "invalid input submission"} -- 449
	end -- 449
	local session = getSessionItem(sessionId) -- 450
	if not session then -- 450
		return {success = false, message = "session not found"} -- 451
	end -- 451
	if followup.deleting[getSessionRootId(session)] then -- 451
		return {success = false, message = "session is being deleted"} -- 452
	end -- 452
	if isProjectTaskAdmissionClosed(session.projectRoot) then -- 452
		return {success = false, message = "project task admission is closed"} -- 453
	end -- 453
	if session.kind ~= "main" then -- 453
		return startImmediatePrompt( -- 454
			sessionId, -- 454
			prompt, -- 454
			options.disabledAgentTools, -- 454
			options.workMode, -- 454
			options.llmConfigId, -- 454
			binding.llmConfig, -- 454
			options.maxSteps -- 454
		) -- 454
	end -- 454
	if (submission and submission.delivery) ~= nil and submission.delivery ~= "steer" and submission.delivery ~= "queue" then -- 454
		return {success = false, message = "invalid input delivery"} -- 455
	end -- 455
	if (submission and submission.requestId) ~= nil and (type(submission.requestId) ~= "string" or #submission.requestId > 128 or submission.requestId == "") then -- 455
		return {success = false, message = "invalid input request ID"} -- 456
	end -- 456
	do -- 456
		local function ____catch(____error) -- 456
			return true, { -- 505
				success = false, -- 505
				message = tostring(____error) -- 505
			} -- 505
		end -- 505
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 505
			followup.recover(session) -- 458
			followup.bindings[sessionId] = binding -- 459
			if submission and submission.action then -- 459
				if submission.action == "resume" and binding.llmConfig then -- 459
					for ____, item in ipairs(InputInbox.listInputs(sessionId)) do -- 462
						followup.configs[item.id] = binding.llmConfig -- 462
					end -- 462
				end -- 462
				InputInbox.mutateInput( -- 464
					sessionId, -- 464
					submission, -- 464
					normalizePromptTextSafe(prompt) -- 464
				) -- 464
				if submission.action == "cancel" and submission.inputId ~= nil then -- 464
					__TS__Delete(followup.configs, submission.inputId) -- 465
				end -- 465
				followup.publish(sessionId) -- 466
				local next = followup.dispatch(sessionId) -- 467
				return true, next or ({success = true, sessionId = sessionId, taskId = session.currentTaskId or 0}) -- 468
			end -- 468
			if getPendingQuestionnaire(sessionId) then -- 468
				return true, {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 470
			end -- 470
			if binding.localAgentConfigId ~= nil then -- 470
				local config = LocalAgent.getConfig(binding.localAgentConfigId) -- 472
				if not (config and config.verifiedAt) then -- 472
					return true, {success = false, message = "local Agent config is not verified"} -- 473
				end -- 473
			else -- 473
				local resolved = binding.llmConfig and ({success = true, config = binding.llmConfig}) or getLLMConfig(binding.llmConfigId) -- 475
				if not resolved.success then -- 475
					return true, {success = false, message = resolved.message} -- 476
				end -- 476
				local valid = validateAgentLLMConfig(resolved.config) -- 477
				if not valid.success then -- 477
					return true, valid -- 478
				end -- 478
			end -- 478
			local content = normalizePromptTextSafe(prompt) -- 480
			if content == "" then -- 480
				return true, {success = false, message = "prompt is empty"} -- 481
			end -- 481
			local pending = InputInbox.listInputs(sessionId) -- 482
			if followup.activeRuns[sessionId] == nil and session.currentTaskStatus ~= "RUNNING" and not session.currentTaskFinalizing and #pending == 0 then -- 482
				return true, binding.localAgentConfigId ~= nil and startLocalPrompt(sessionId, content, binding.localAgentConfigId) or startImmediatePrompt( -- 487
					sessionId, -- 489
					content, -- 489
					options.disabledAgentTools, -- 489
					options.workMode, -- 489
					options.llmConfigId, -- 490
					binding.llmConfig, -- 490
					options.maxSteps -- 490
				) -- 490
			end -- 490
			local requestId = submission and submission.requestId or (((("input-" .. tostring(sessionId)) .. "-") .. tostring(os.time())) .. "-") .. tostring(math.random(1, 1000000000)) -- 492
			local ____temp_21 = followup.activeRuns[sessionId] ~= nil -- 493
			if ____temp_21 then -- 493
				local ____opt_19 = activeStopTokens[session.currentTaskId or -1] -- 493
				____temp_21 = not (____opt_19 and ____opt_19.stopped) -- 493
			end -- 493
			local isActive = ____temp_21 -- 493
			local delivery = content ~= "/clear" and content ~= "/compact" and isActive and not binding.localAgentConfigId and (submission and submission.delivery) == "steer" and "steer" or "queue" -- 494
			local wasPaused = __TS__ArraySome( -- 495
				pending, -- 495
				function(____, item) return item.held end -- 495
			) -- 495
			local ____InputInbox_admitInput_27 = InputInbox.admitInput -- 496
			local ____sessionId_25 = sessionId -- 496
			local ____options_26 = options -- 496
			local ____temp_24 -- 496
			if delivery == "steer" then -- 496
				____temp_24 = session.currentTaskId -- 496
			else -- 496
				____temp_24 = nil -- 496
			end -- 496
			local input = ____InputInbox_admitInput_27( -- 496
				____sessionId_25, -- 496
				content, -- 496
				delivery, -- 496
				requestId, -- 496
				____options_26, -- 496
				____temp_24 -- 496
			) -- 496
			if wasPaused and delivery == "queue" then -- 496
				InputInbox.holdInputs(sessionId) -- 497
			end -- 497
			if input.status == "delivered" or input.status == "cancelled" then -- 497
				return true, {success = true, sessionId = sessionId, taskId = input.taskId or session.currentTaskId or 0} -- 498
			end -- 498
			if binding.llmConfig then -- 498
				followup.configs[input.id] = binding.llmConfig -- 499
			end -- 499
			local next = followup.dispatch(sessionId) -- 500
			if not next then -- 500
				followup.publish(sessionId) -- 503
			end -- 503
			return true, next or ({success = true, sessionId = sessionId, taskId = session.currentTaskId or 0}) -- 504
		end) -- 504
		if not ____try then -- 504
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 504
		end -- 504
		if ____hasReturned then -- 504
			return ____returnValue -- 457
		end -- 457
	end -- 457
end -- 448
activeLocalAgentControls = {} -- 507
finalizingSubSessionTaskIds = {} -- 508
activePromptRuns = 0 -- 509
streamUpdates = __TS__New( -- 511
	StreamUpdates, -- 511
	function(sessionId, taskId, step, value) -- 511
		local ____opt_28 = getSessionItem(sessionId) -- 511
		if (____opt_28 and ____opt_28.currentTaskId) ~= taskId then -- 511
			return -- 512
		end -- 512
		upsertStep( -- 513
			sessionId, -- 513
			taskId, -- 513
			step, -- 513
			"message", -- 513
			{status = "RUNNING", reason = value.content, reasoningContent = value.reasoningContent} -- 513
		) -- 513
		emitAgentSessionPatch( -- 516
			sessionId, -- 516
			{step = getStepItem(sessionId, taskId, step)} -- 516
		) -- 516
	end -- 511
) -- 511
streamFlushScheduled = false -- 518
--- Runtime ownership, including asynchronous completion after task status changes.
function ____exports.isRuntimeIdle() -- 531
	return followup.pendingWakes == 0 and activePromptRuns == 0 and #__TS__ObjectKeys(activeStopTokens) == 0 and #__TS__ObjectKeys(activeLocalAgentControls) == 0 and #__TS__ObjectKeys(finalizingSubSessionTaskIds) == 0 -- 532
end -- 531
SESSION_SELECT_COLUMNS = "id, project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_id, current_task_status, created_at, updated_at, metrics_json, work_mode" -- 537
now = function() return os.time() end -- 538
local function getTaskPrompt(taskId) -- 1073
	local row = queryOne(("SELECT prompt FROM " .. TABLE_TASK) .. " WHERE id = ?", {taskId}) -- 1074
	if not row or type(row[1]) ~= "string" then -- 1074
		return nil -- 1075
	end -- 1075
	return toStr(row[1]) -- 1076
end -- 1073
local function rebaseProjectRoot(projectRoot, oldRoot, newRoot) -- 1228
	if projectRoot == oldRoot then -- 1228
		return newRoot -- 1230
	end -- 1230
	for ____, separator in ipairs({"/", "\\"}) do -- 1232
		local prefix = oldRoot .. separator -- 1233
		if __TS__StringStartsWith(projectRoot, prefix) then -- 1233
			return newRoot .. __TS__StringSlice(projectRoot, #oldRoot) -- 1235
		end -- 1235
	end -- 1235
	return nil -- 1238
end -- 1228
handoffs = { -- 1458
	dir = function(self, projectRoot, memoryScope) -- 1459
		return Path(projectRoot, ".agent", memoryScope, PENDING_HANDOFF_DIR) -- 1460
	end, -- 1459
	write = function(self, projectRoot, memoryScope, value) -- 1462
		local dir = handoffs:dir(projectRoot, memoryScope) -- 1463
		if not Content:exist(dir) then -- 1463
			ensureDirRecursive(dir) -- 1465
		end -- 1465
		local path = Path(dir, value.id .. ".json") -- 1467
		if Content:exist(path) then -- 1467
			return true -- 1468
		end -- 1468
		local sequence = 1 -- 1469
		for ____, pending in ipairs(handoffs:list(projectRoot, memoryScope)) do -- 1470
			sequence = math.max(sequence, (pending.sequence or 0) + 1) -- 1471
		end -- 1471
		local text = safeJsonEncode(__TS__ObjectAssign({}, value, {sequence = sequence})) -- 1473
		if not text then -- 1473
			return false -- 1474
		end -- 1474
		local content = text .. "\n" -- 1475
		local tempPath = path .. ".tmp" -- 1476
		if not Content:save(tempPath, content) or not Content:move(tempPath, path) then -- 1476
			Content:remove(tempPath) -- 1478
			return false -- 1479
		end -- 1479
		Tools.sendWebIDEFileUpdate(path, true, content) -- 1481
		return true -- 1482
	end, -- 1462
	list = function(self, projectRoot, memoryScope) -- 1484
		local dir = handoffs:dir(projectRoot, memoryScope) -- 1485
		if not Content:exist(dir) or not Content:isdir(dir) then -- 1485
			return {} -- 1486
		end -- 1486
		local items = {} -- 1487
		for ____, rawPath in ipairs(Content:getFiles(dir)) do -- 1488
			do -- 1488
				local path = Content:isAbsolutePath(rawPath) and rawPath or Path(dir, rawPath) -- 1489
				if not __TS__StringEndsWith(path, ".json") or not Content:exist(path) then -- 1489
					goto __continue310 -- 1490
				end -- 1490
				local text = Content:load(path) -- 1491
				if type(text) ~= "string" or __TS__StringTrim(text) == "" then -- 1491
					goto __continue310 -- 1492
				end -- 1492
				local obj = safeJsonDecode(text) -- 1493
				if not obj or __TS__ArrayIsArray(obj) or type(obj) ~= "table" then -- 1493
					goto __continue310 -- 1494
				end -- 1494
				local value = obj -- 1495
				local sourceTaskId = tonumber(value.sourceTaskId) -- 1496
				local sourceSessionId = tonumber(value.sourceSessionId) -- 1497
				local id = sanitizeUTF8(toStr(value.id)) -- 1498
				local sourceTitle = sanitizeUTF8(toStr(value.sourceTitle)) -- 1499
				local message = sanitizeUTF8(toStr(value.message)) -- 1500
				local prompt = sanitizeUTF8(toStr(value.prompt)) -- 1501
				local goal = sanitizeUTF8(toStr(value.goal)) -- 1502
				local createdAt = sanitizeUTF8(toStr(value.createdAt)) -- 1503
				if not (sourceTaskId and sourceTaskId > 0) or not (sourceSessionId and sourceSessionId > 0) or id == "" or Path:getFilename(path) ~= id .. ".json" or createdAt == "" then -- 1503
					goto __continue310 -- 1506
				end -- 1506
				local ____id_66 = id -- 1509
				local ____sourceSessionId_67 = sourceSessionId -- 1510
				local ____sourceTitle_68 = sourceTitle -- 1511
				local ____sourceTaskId_69 = sourceTaskId -- 1512
				local ____message_70 = message -- 1513
				local ____prompt_71 = prompt -- 1514
				local ____goal_72 = goal -- 1515
				local ____sanitizeUTF8_result_73 = sanitizeUTF8(toStr(value.expectedOutput)) -- 1516
				local ____temp_74 = __TS__ArrayIsArray(value.filesHint) and __TS__ArrayMap( -- 1517
					__TS__ArrayFilter( -- 1518
						value.filesHint, -- 1518
						function(____, item) return type(item) == "string" end -- 1518
					), -- 1518
					function(____, item) return sanitizeUTF8(item) end -- 1518
				) or ({}) -- 1518
				local ____temp_75 = value.success == true -- 1520
				local ____temp_65 -- 1521
				if value.status == "DONE" or value.status == "STOPPED" or value.status == "FAILED" then -- 1521
					____temp_65 = value.status -- 1521
				else -- 1521
					____temp_65 = nil -- 1521
				end -- 1521
				items[#items + 1] = { -- 1508
					id = ____id_66, -- 1509
					sourceSessionId = ____sourceSessionId_67, -- 1510
					sourceTitle = ____sourceTitle_68, -- 1511
					sourceTaskId = ____sourceTaskId_69, -- 1512
					message = ____message_70, -- 1513
					prompt = ____prompt_71, -- 1514
					goal = ____goal_72, -- 1515
					expectedOutput = ____sanitizeUTF8_result_73, -- 1516
					filesHint = ____temp_74, -- 1517
					success = ____temp_75, -- 1520
					status = ____temp_65, -- 1521
					resultFilePath = sanitizeUTF8(toStr(value.resultFilePath)), -- 1522
					artifactDir = sanitizeUTF8(toStr(value.artifactDir)), -- 1523
					finishedAt = sanitizeUTF8(toStr(value.finishedAt)), -- 1524
					changeSet = decodeChangeSetSummary(value.changeSet), -- 1525
					handoffEvidence = decodeHandoffEvidence(value.handoffEvidence), -- 1526
					memoryEntry = decodeSubAgentMemoryEntry(value.memoryEntry), -- 1527
					completion = value.completion and not __TS__ArrayIsArray(value.completion) and type(value.completion) == "table" and normalizeAgentCompletionReport(value.completion) or nil, -- 1528
					createdAt = createdAt, -- 1531
					sequence = type(value.sequence) == "number" and value.sequence or nil -- 1532
				} -- 1532
			end -- 1532
			::__continue310:: -- 1532
		end -- 1532
		__TS__ArraySort( -- 1535
			items, -- 1535
			function(____, a, b) -- 1535
				local bySequence = (a.sequence or 0) - (b.sequence or 0) -- 1536
				if bySequence ~= 0 then -- 1536
					return bySequence -- 1537
				end -- 1537
				local left = (a.createdAt .. ":") .. a.id -- 1538
				local right = (b.createdAt .. ":") .. b.id -- 1539
				return left < right and -1 or (left > right and 1 or 0) -- 1540
			end -- 1535
		) -- 1535
		return items -- 1542
	end, -- 1484
	remove = function(self, projectRoot, memoryScope, id) -- 1544
		local path = Path( -- 1545
			handoffs:dir(projectRoot, memoryScope), -- 1545
			id .. ".json" -- 1545
		) -- 1545
		if Content:exist(path) then -- 1545
			if Content:remove(path) then -- 1545
				Tools.sendWebIDEFileUpdate(path, false, "") -- 1548
			end -- 1548
		end -- 1548
	end, -- 1544
	receipt = function(self, session, id, sink) -- 1552
		return Path( -- 1553
			handoffs:dir(session.projectRoot, session.memoryScope), -- 1553
			(id .. ".") .. sink -- 1553
		) -- 1553
	end, -- 1552
	mark = function(self, session, id, sink) -- 1555
		local receipt = handoffs:receipt(session, id, sink) -- 1556
		if not Content:exist(receipt) and not Content:save(receipt, "delivered") then -- 1556
			return false -- 1557
		end -- 1557
		local model = handoffs:receipt(session, id, "model") -- 1558
		local timeline = handoffs:receipt(session, id, "timeline") -- 1559
		if Content:exist(model) and Content:exist(timeline) then -- 1559
			handoffs:remove(session.projectRoot, session.memoryScope, id) -- 1561
			local path = Path( -- 1562
				handoffs:dir(session.projectRoot, session.memoryScope), -- 1562
				id .. ".json" -- 1562
			) -- 1562
			if not Content:exist(path) then -- 1562
				Content:remove(model) -- 1564
				Content:remove(timeline) -- 1565
			end -- 1565
		end -- 1565
		return true -- 1568
	end, -- 1555
	pending = function(self, session) -- 1570
		return __TS__ArrayMap( -- 1571
			__TS__ArrayFilter( -- 1571
				handoffs:list(session.projectRoot, session.memoryScope), -- 1571
				function(____, item) return not Content:exist(handoffs:receipt(session, item.id, "model")) end -- 1572
			), -- 1572
			function(____, item) -- 1573
				local ____encodeJson_110 = encodeJson -- 1574
				local ____item_sourceSessionId_104 = item.sourceSessionId -- 1575
				local ____item_sourceTaskId_105 = item.sourceTaskId -- 1576
				local ____clipTextToTokenBudget_result_106 = clipTextToTokenBudget(item.sourceTitle, 64) -- 1577
				local ____item_status_79 = item.status -- 1578
				if ____item_status_79 == nil then -- 1578
					local ____temp_78 -- 1578
					if item.success == true then -- 1578
						____temp_78 = "DONE" -- 1578
					else -- 1578
						local ____opt_76 = item.completion -- 1578
						____temp_78 = (____opt_76 and ____opt_76.outcome) == "partial" and "STOPPED" or "FAILED" -- 1578
					end -- 1578
					____item_status_79 = ____temp_78 -- 1578
				end -- 1578
				local ____opt_80 = item.completion -- 1578
				local ____temp_107 = ____opt_80 and ____opt_80.outcome -- 1579
				local ____clipTextToTokenBudget_result_108 = clipTextToTokenBudget(item.message, 450) -- 1580
				local ____opt_82 = item.handoffEvidence -- 1580
				if ____opt_82 ~= nil then -- 1580
					local ____opt_83 = item.handoffEvidence -- 1580
					if ____opt_83 ~= nil then -- 1580
						local ____opt_84 = item.handoffEvidence -- 1580
						____opt_83 = __TS__ArraySlice(____opt_84 and ____opt_84.modifiedFiles, 0, 8) -- 1580
					end -- 1580
					____opt_82 = __TS__ArrayMap( -- 1580
						____opt_83, -- 1580
						function(____, path) return clipTextToTokenBudget(path, 64) end -- 1582
					) -- 1582
				end -- 1582
				local ____opt_90 = item.handoffEvidence -- 1582
				local ____opt_88 = ____opt_90 and ____opt_90.lastBuild -- 1582
				local ____temp_109 = ____opt_88 and ____opt_88.result -- 1583
				local ____opt_92 = item.completion -- 1583
				if ____opt_92 ~= nil then -- 1583
					local ____opt_93 = item.completion -- 1583
					if ____opt_93 ~= nil then -- 1583
						local ____opt_94 = item.completion -- 1583
						____opt_93 = __TS__ArraySlice(____opt_94 and ____opt_94.validation, 0, 5) -- 1583
					end -- 1583
					____opt_92 = __TS__ArrayMap( -- 1583
						____opt_93, -- 1583
						function(____, entry) return { -- 1584
							kind = entry.kind, -- 1585
							result = entry.result, -- 1586
							evidence = __TS__ArrayMap( -- 1587
								__TS__ArraySlice(entry.evidence, 0, 2), -- 1587
								function(____, text) return clipTextToTokenBudget(text, 64) end -- 1587
							) -- 1587
						} end -- 1587
					) -- 1587
				end -- 1587
				local ____opt_98 = item.completion -- 1587
				if ____opt_98 ~= nil then -- 1587
					local ____opt_99 = item.completion -- 1587
					if ____opt_99 ~= nil then -- 1587
						local ____opt_100 = item.completion -- 1587
						____opt_99 = __TS__ArraySlice(____opt_100 and ____opt_100.knownIssues, 0, 4) -- 1587
					end -- 1587
					____opt_98 = __TS__ArrayMap( -- 1587
						____opt_99, -- 1587
						function(____, text) return clipTextToTokenBudget(text, 80) end -- 1589
					) -- 1589
				end -- 1589
				local result = table.concat( -- 1574
					__TS__StringSplit( -- 1574
						____encodeJson_110({ -- 1574
							sourceSessionId = ____item_sourceSessionId_104, -- 1575
							sourceTaskId = ____item_sourceTaskId_105, -- 1576
							title = ____clipTextToTokenBudget_result_106, -- 1577
							status = ____item_status_79, -- 1578
							outcome = ____temp_107, -- 1579
							summary = ____clipTextToTokenBudget_result_108, -- 1580
							changedFiles = ____opt_82, -- 1581
							lastBuild = ____temp_109, -- 1583
							validation = ____opt_92, -- 1584
							openIssues = ____opt_98, -- 1589
							resultFilePath = item.resultFilePath -- 1590
						}), -- 1590
						"<" -- 1591
					), -- 1591
					"\\u003c" -- 1591
				) -- 1591
				return { -- 1592
					id = (("sub_" .. tostring(item.sourceSessionId)) .. "_") .. tostring(item.sourceTaskId), -- 1593
					queueId = item.id, -- 1594
					content = ("<sub-agent-handoff>\n" .. result) .. "\n</sub-agent-handoff>" -- 1595
				} -- 1595
			end -- 1573
		) -- 1573
	end, -- 1570
	timelinePublished = function(self, session, item) -- 1599
		if not Content:exist(handoffs:receipt(session, item.id, "timeline")) and not handoffs:hasTimelineStep(session.id, item.sourceTaskId) then -- 1599
			return false -- 1601
		end -- 1601
		if not handoffs:mark(session, item.id, "timeline") then -- 1601
			Log("Warn", "[AgentSession] failed to acknowledge sub-agent handoff timeline id=" .. item.id) -- 1603
		end -- 1603
		return true -- 1605
	end, -- 1599
	hasTimelineStep = function(self, sessionId, sourceTaskId) -- 1607
		return queryOne(("SELECT id FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND tool = 'sub_agent_handoff'\n\t\t\t\tAND json_extract(result_json, '$.sourceTaskId') = ?\n\t\t\tLIMIT 1", {sessionId, sourceTaskId}) ~= nil -- 1608
	end -- 1607
} -- 1607
local function clearSessionAfterMessage(sessionId, message) -- 1851
	local removedStepRows = queryRows(((("SELECT id FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id IN (\n\t\t\tSELECT DISTINCT task_id FROM ") .. TABLE_MESSAGE) .. "\n\t\t\tWHERE session_id = ? AND id >= ? AND task_id > 0\n\t\t)", {sessionId, sessionId, message.id}) or ({}) -- 1852
	local removedStepIds = {} -- 1860
	do -- 1860
		local i = 0 -- 1861
		while i < #removedStepRows do -- 1861
			local row = removedStepRows[i + 1] -- 1862
			if type(row[1]) == "number" then -- 1862
				removedStepIds[#removedStepIds + 1] = row[1] -- 1864
			end -- 1864
			i = i + 1 -- 1861
		end -- 1861
	end -- 1861
	DB:exec(((("DELETE FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id IN (\n\t\t\tSELECT DISTINCT task_id FROM ") .. TABLE_MESSAGE) .. "\n\t\t\tWHERE session_id = ? AND id >= ? AND task_id > 0\n\t\t)", {sessionId, sessionId, message.id}) -- 1867
	DB:exec(("DELETE FROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND id > ?", {sessionId, message.id}) -- 1875
	return removedStepIds -- 1880
end -- 1851
local function truncatePersistedSessionBeforeLatestUserPrompt(session) -- 1883
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 1884
	local persisted = storage:readSessionState() -- 1885
	local userIndex = -1 -- 1886
	do -- 1886
		local i = #persisted.messages - 1 -- 1887
		while i >= 0 do -- 1887
			if isTaskInstruction(persisted.messages[i + 1]) then -- 1887
				userIndex = i -- 1889
				break -- 1890
			end -- 1890
			i = i - 1 -- 1887
		end -- 1887
	end -- 1887
	if userIndex < 0 then -- 1887
		return -- 1893
	end -- 1893
	local ____array_117 = __TS__SparseArrayNew(table.unpack(__TS__ArraySlice(persisted.messages, 0, userIndex))) -- 1893
	__TS__SparseArrayPush( -- 1893
		____array_117, -- 1893
		table.unpack(__TS__ArrayFilter( -- 1896
			__TS__ArraySlice(persisted.messages, userIndex + 1), -- 1896
			function(____, message) return message.handoffId ~= nil end -- 1896
		)) -- 1896
	) -- 1896
	local messages = {__TS__SparseArraySpread(____array_117)} -- 1894
	local lastConsolidatedIndex = math.min(persisted.lastConsolidatedIndex, userIndex) -- 1898
	local carryMessageIndex = type(persisted.carryMessageIndex) == "number" and persisted.carryMessageIndex >= 0 and persisted.carryMessageIndex < lastConsolidatedIndex and persisted.carryMessageIndex or nil -- 1899
	storage:writeSessionState(messages, lastConsolidatedIndex, carryMessageIndex) -- 1904
end -- 1883
local function listCurrentTaskCheckpoints(sessionId) -- 1916
	local session = getSessionItem(sessionId) -- 1917
	local taskId = session and session.currentTaskId -- 1918
	return taskId ~= nil and Tools.listCheckpoints(taskId) or ({}) -- 1919
end -- 1916
local function getAgentStepCount(sessionId, taskId) -- 2026
	local row = queryOne(("SELECT COUNT(*) FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ?\n\t\t\tAND tool NOT IN (?, ?, ?, ?, ?)", { -- 2027
		sessionId, -- 2032
		taskId, -- 2033
		"compress_memory", -- 2034
		"merge_memory", -- 2035
		"sub_agent_handoff", -- 2036
		"questionnaire_answer", -- 2037
		"message" -- 2038
	}) -- 2038
	return row and type(row[1]) == "number" and math.max(0, row[1]) or 0 -- 2041
end -- 2026
local function appendSystemStep(sessionId, taskId, tool, _systemType, reason, result, params, status) -- 2044
	if status == nil then -- 2044
		status = "DONE" -- 2052
	end -- 2052
	local step = getNextStepNumber(sessionId, taskId) -- 2054
	upsertStep( -- 2055
		sessionId, -- 2055
		taskId, -- 2055
		step, -- 2055
		tool, -- 2055
		{status = status, reason = reason, params = params, result = result} -- 2055
	) -- 2055
	return getStepItem(sessionId, taskId, step) -- 2061
end -- 2044
local function sanitizeStoredSteps(sessionId) -- 2128
	DB:exec( -- 2129
		((((((((("UPDATE " .. TABLE_STEP) .. "\n\t\tSET status = (\n\t\t\tCASE (\n\t\t\t\tSELECT status FROM ") .. TABLE_TASK) .. "\n\t\t\t\tWHERE id = ") .. TABLE_STEP) .. ".task_id\n\t\t\t)\n\t\t\t\tWHEN 'STOPPED' THEN 'STOPPED'\n\t\t\t\tELSE 'FAILED'\n\t\t\tEND\n\t\t),\n\t\tupdated_at = ?\n\t\tWHERE session_id = ?\n\t\t\tAND status IN ('PENDING', 'RUNNING')\n\t\t\tAND COALESCE((\n\t\t\t\tSELECT status FROM ") .. TABLE_TASK) .. "\n\t\t\t\tWHERE id = ") .. TABLE_STEP) .. ".task_id\n\t\t\t), '') <> 'RUNNING'", -- 2129
		{ -- 2147
			now(), -- 2147
			sessionId -- 2147
		} -- 2147
	) -- 2147
end -- 2128
--- Independent main, eager history copy, and current files. Provenance is never task ancestry.
-- SESSION.jsonl is also the durable inherited context for a future fresh CLI bootstrap.
-- Rebuild from visible history deliberately: raw retained SESSION/current memory can contain
-- later compressed facts, interleaved inputs, or in-place assistant updates.
function ____exports.forkSession(sessionId, messageId) -- 2496
	local ready = requireAgentStorage() -- 2497
	if not ready.success then -- 2497
		return ready -- 2498
	end -- 2498
	local source = getSessionItem(sessionId) -- 2499
	if not source or source.kind ~= "main" then -- 2499
		return {success = false, message = "source main session not found"} -- 2500
	end -- 2500
	if followup.deleting[sessionId] then -- 2500
		return {success = false, message = "session is being deleted"} -- 2501
	end -- 2501
	local rows = queryRows(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n  FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ? AND id <= ? ORDER BY id ASC", {sessionId, messageId}) or ({}) -- 2502
	if #rows == 0 or rows[#rows][1] ~= messageId then -- 2502
		return {success = false, message = "fork message not found in source session"} -- 2504
	end -- 2504
	if #rows > 999 then -- 2504
		return {success = false, message = "fork history exceeds retained context capacity; choose an earlier message"} -- 2506
	end -- 2506
	local messages = __TS__ArrayMap( -- 2507
		rows, -- 2507
		function(____, row) return rowToMessage(row) end -- 2507
	) -- 2507
	local chosen = messages[#messages] -- 2508
	local rawHistory = __TS__New(DualLayerStorage, source.projectRoot, source.memoryScope):readSessionState().messages -- 2509
	local created = ____exports.createSession(source.projectRoot, source.title .. " (fork)", true) -- 2510
	if not created.success then -- 2510
		return created -- 2511
	end -- 2511
	local destination = created.session -- 2512
	do -- 2512
		local function ____catch(____error) -- 2512
			____exports.deleteSession(destination.id) -- 2573
			return true, { -- 2574
				success = false, -- 2574
				message = "failed to fork conversation: " .. tostring(____error) -- 2574
			} -- 2574
		end -- 2574
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 2574
			local context = __TS__ArrayMap( -- 2514
				messages, -- 2514
				function(____, message) -- 2514
					local content = message.content -- 2515
					if message.role == "assistant" and message.taskId ~= nil then -- 2515
						local task = queryOne(("SELECT status FROM " .. TABLE_TASK) .. " WHERE id = ?", {message.taskId}) -- 2519
						if task and task[1] ~= "RUNNING" and task[1] ~= "WAITING_USER" or not task and message.taskId ~= source.currentTaskId then -- 2519
							local steps = queryRows(("SELECT tool, status, reason, result_json FROM " .. TABLE_STEP) .. "\n      WHERE session_id = ? AND task_id = ? AND status IN ('DONE', 'FAILED', 'STOPPED') AND updated_at <= ? ORDER BY step ASC", {source.id, message.taskId, message.updatedAt}) or ({}) -- 2522
							local transcript = __TS__ArrayMap( -- 2524
								steps, -- 2524
								function(____, step) -- 2524
									local result = toStr(step[4]) -- 2525
									if step[1] == "local_agent_message" then -- 2525
										local decoded = safeJsonDecode(result) -- 2528
										local record = decoded -- 2529
										local events = record and __TS__ArrayIsArray(record.events) and record.events or ({}) -- 2530
										result = table.concat( -- 2531
											__TS__ArrayMap( -- 2531
												__TS__ArrayFilter( -- 2531
													events, -- 2531
													function(____, event) return event.kind ~= "status" and type(event.text) == "string" end -- 2531
												), -- 2531
												function(____, event) return (tostring(event.kind) .. ": ") .. tostring(event.text) end -- 2532
											), -- 2532
											"\n" -- 2532
										) -- 2532
									end -- 2532
									return (((((toStr(step[1]) .. " [") .. toStr(step[2])) .. "]: ") .. toStr(step[3])) .. "\n") .. result -- 2534
								end -- 2524
							) -- 2524
							if #transcript == 0 then -- 2524
								local start = __TS__ArrayFindIndex( -- 2540
									rawHistory, -- 2540
									function(____, item) return isTaskInstruction(item) and item.taskId == message.taskId end -- 2540
								) -- 2540
								if start >= 0 then -- 2540
									local segment = {} -- 2542
									do -- 2542
										local index = start + 1 -- 2543
										while index < #rawHistory do -- 2543
											do -- 2543
												local item = rawHistory[index + 1] -- 2544
												if item.memoryContext == true or item.handoffId ~= nil then -- 2544
													goto __continue468 -- 2545
												end -- 2545
												if item.role == "user" then -- 2545
													break -- 2546
												end -- 2546
												segment[#segment + 1] = item -- 2547
											end -- 2547
											::__continue468:: -- 2547
											index = index + 1 -- 2543
										end -- 2543
									end -- 2543
									for ____, item in ipairs(sanitizeMessagesForLLMInput(segment)) do -- 2549
										if item.role == "assistant" and item.tool_calls then -- 2549
											for ____, call in ipairs(item.tool_calls) do -- 2551
												if call["function"] then -- 2551
													transcript[#transcript + 1] = (("Tool " .. tostring(call["function"].name)) .. ": ") .. tostring(call["function"].arguments) -- 2551
												end -- 2551
											end -- 2551
										elseif item.role == "tool" and type(item.content) == "string" then -- 2551
											transcript[#transcript + 1] = "Tool result: " .. item.content -- 2552
										end -- 2552
									end -- 2552
								end -- 2552
							end -- 2552
							if #transcript > 0 then -- 2552
								content = content .. "\n\nHistorical completed tool activity (reference text only):\n" .. table.concat(transcript, "\n\n") -- 2556
							end -- 2556
						end -- 2556
					end -- 2556
					return {role = message.role, content = content} -- 2559
				end -- 2514
			) -- 2514
			local targetStorage = __TS__New(DualLayerStorage, destination.projectRoot, destination.memoryScope) -- 2561
			targetStorage:writeSessionState( -- 2562
				{ -- 2562
					{role = "user", content = "Historical fork reference: continue on CURRENT project files. Completed actions below are inert history; unfinished tool calls, pending inputs, and old running tasks were omitted. No previous task is running in this conversation."}, -- 2562
					table.unpack(context) -- 2562
				}, -- 2562
				0 -- 2562
			) -- 2562
			local fork = { -- 2563
				sourceSessionId = source.id, -- 2563
				sourceMessageId = chosen.id, -- 2563
				sourceTitle = source.title, -- 2564
				sourceMessageRole = chosen.role, -- 2564
				sourceMessagePreview = string.sub(chosen.content, 1, 240), -- 2564
				createdAt = now(), -- 2565
				contextFormat = "visible-transcript-v1" -- 2565
			} -- 2565
			local encoded = safeJsonEncode(fork) -- 2566
			if encoded == nil or not Content:save( -- 2566
				Path(destination.projectRoot, ".agent", destination.memoryScope, "FORK.json"), -- 2567
				encoded -- 2567
			) then -- 2567
				error( -- 2567
					__TS__New(Error, "failed to persist fork provenance"), -- 2567
					0 -- 2567
				) -- 2567
			end -- 2567
			for ____, message in ipairs(messages) do -- 2568
				insertMessage( -- 2568
					destination.id, -- 2568
					message.role, -- 2568
					message.content, -- 2568
					nil, -- 2568
					message.displayContent -- 2568
				) -- 2568
			end -- 2568
			local session = getSessionItem(destination.id) -- 2569
			if not session then -- 2569
				error( -- 2570
					__TS__New(Error, "failed to read fork session"), -- 2570
					0 -- 2570
				) -- 2570
			end -- 2570
			return true, {success = true, session = session} -- 2571
		end) -- 2571
		if not ____try then -- 2571
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 2571
		end -- 2571
		if ____hasReturned then -- 2571
			return ____returnValue -- 2513
		end -- 2513
	end -- 2513
end -- 2496
function ____exports.listSessions(projectRoot) -- 2578
	local storage = requireAgentStorage() -- 2579
	if not storage.success then -- 2579
		return storage -- 2580
	end -- 2580
	if not isValidProjectRoot(projectRoot) then -- 2580
		return {success = false, message = "invalid projectRoot"} -- 2581
	end -- 2581
	local sessions = __TS__ArrayMap( -- 2582
		queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main' ORDER BY updated_at DESC, id DESC", {projectRoot}) or ({}), -- 2582
		function(____, row) return restorePendingQuestionnaireState(rowToSession(row)).session end -- 2586
	) -- 2586
	return {success = true, sessions = sessions} -- 2587
end -- 2578
function ____exports.deleteSessionsByProjectRoot(projectRoot) -- 2719
	if projectRoot == "" or not Content:isAbsolutePath(projectRoot) then -- 2719
		return {success = false, message = "invalid projectRoot"} -- 2721
	end -- 2721
	local rows = queryRows(("SELECT id FROM " .. TABLE_SESSION) .. " WHERE project_root = ?", {projectRoot}) or ({}) -- 2723
	for ____, row in ipairs(rows) do -- 2724
		local sessionId = type(row[1]) == "number" and row[1] or 0 -- 2725
		if sessionId > 0 then -- 2725
			deleteSessionRecords(sessionId) -- 2727
		end -- 2727
	end -- 2727
	return {success = true, deleted = #rows} -- 2730
end -- 2719
--- Own only this main's task tree until every runner has actually returned.
function ____exports.beginSessionDeletion(sessionId) -- 2787
	local owner = getSessionItem(sessionId) -- 2788
	if not owner or owner.kind ~= "main" then -- 2788
		return {success = false, message = "main session not found"} -- 2789
	end -- 2789
	if followup.deleting[sessionId] then -- 2789
		return {success = false, message = "session is being deleted"} -- 2790
	end -- 2790
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. " WHERE id = ? OR (root_session_id = ? AND kind = 'sub')", {sessionId, sessionId}) -- 2791
	if not rows then -- 2791
		return {success = false, message = "failed to inspect session tree"} -- 2792
	end -- 2792
	local sessions = __TS__ArrayMap( -- 2793
		rows, -- 2793
		function(____, row) return rowToSession(row) end -- 2793
	) -- 2793
	followup.deleting[sessionId] = true -- 2794
	for ____, session in ipairs(sessions) do -- 2795
		InputInbox.holdInputs(session.id) -- 2795
	end -- 2795
	local closed = false -- 2796
	local function poll() -- 2797
		if closed then -- 2797
			return {success = false, message = "deletion handle closed"} -- 2798
		end -- 2798
		local pending = false -- 2799
		for ____, original in ipairs(sessions) do -- 2800
			do -- 2800
				local current = getSessionItem(original.id) or original -- 2803
				local taskId = followup.activeRuns[original.id] or current.currentTaskId -- 2804
				if taskId == nil then -- 2804
					goto __continue557 -- 2805
				end -- 2805
				if finalizingSubSessionTaskIds[taskId] then -- 2805
					pending = true -- 2806
					goto __continue557 -- 2806
				end -- 2806
				if followup.activeRuns[original.id] ~= nil or activeStopTokens[taskId] ~= nil or activeLocalAgentControls[taskId] ~= nil then -- 2806
					pending = true -- 2808
					if activeStopTokens[taskId] == nil and activeLocalAgentControls[taskId] == nil then -- 2808
						goto __continue557 -- 2809
					end -- 2809
					local stopped = ____exports.stopSessionTask(original.id) -- 2810
					if not stopped.success then -- 2810
						return {success = false, message = stopped.message} -- 2811
					end -- 2811
				end -- 2811
			end -- 2811
			::__continue557:: -- 2811
		end -- 2811
		return {success = true, quiescent = not pending} -- 2814
	end -- 2797
	return { -- 2816
		success = true, -- 2817
		poll = poll, -- 2818
		finish = function() -- 2819
			local state = poll() -- 2820
			if not state.success then -- 2820
				return state -- 2821
			end -- 2821
			if not state.quiescent then -- 2821
				return {success = false, message = "session task tree is still stopping"} -- 2822
			end -- 2822
			return ____exports.deleteSession(sessionId) -- 2823
		end, -- 2819
		close = function() -- 2825
			if not closed then -- 2825
				closed = true -- 2825
				__TS__Delete(followup.deleting, sessionId) -- 2825
			end -- 2825
		end -- 2825
	} -- 2825
end -- 2787
function ____exports.renameSessionsByProjectRoot(oldRoot, newRoot) -- 2829
	if oldRoot == "" or newRoot == "" or not Content:isAbsolutePath(oldRoot) or not Content:isAbsolutePath(newRoot) then -- 2829
		return {success = false, message = "invalid projectRoot"} -- 2831
	end -- 2831
	local rows = queryRows("SELECT id, project_root, root_session_id FROM " .. TABLE_SESSION) or ({}) -- 2833
	local renamed = 0 -- 2834
	for ____, row in ipairs(rows) do -- 2835
		local sessionId = type(row[1]) == "number" and row[1] or 0 -- 2836
		local projectRoot = toStr(row[2]) -- 2837
		local nextProjectRoot = rebaseProjectRoot(projectRoot, oldRoot, newRoot) -- 2838
		if sessionId > 0 and nextProjectRoot then -- 2838
			local rootSessionId = type(row[3]) == "number" and row[3] > 0 and row[3] or sessionId -- 2840
			DB:exec( -- 2841
				("UPDATE " .. TABLE_SESSION) .. " SET project_root = ?, title = ?, updated_at = ? WHERE id = ?", -- 2841
				{ -- 2843
					nextProjectRoot, -- 2843
					Path:getFilename(nextProjectRoot), -- 2843
					now(), -- 2843
					sessionId -- 2843
				} -- 2843
			) -- 2843
			renamed = renamed + 1 -- 2845
		end -- 2845
	end -- 2845
	return {success = true, renamed = renamed} -- 2848
end -- 2829
function ____exports.getSession(sessionId, view) -- 2851
	local session = getSessionItem(sessionId) -- 2852
	if not session then -- 2852
		return {success = false, message = "session not found"} -- 2854
	end -- 2854
	if followup.activeRuns[sessionId] == nil then -- 2854
		followup.recover(session) -- 2856
	end -- 2856
	local restored = restorePendingQuestionnaireState(session) -- 2857
	local normalizedSession = normalizeSessionRuntimeState(restored.session) -- 2858
	local ____opt_145 = getSessionItem(sessionId) -- 2858
	normalizedSession.pendingInputs = ____opt_145 and ____opt_145.pendingInputs -- 2859
	local relatedSessions = listRelatedSessions(sessionId) -- 2860
	sanitizeStoredSteps(sessionId) -- 2861
	local firstMessageId = 0 -- 2862
	local hasEarlierMessages = false -- 2863
	if view then -- 2863
		local limit = math.max( -- 2865
			1, -- 2865
			math.min( -- 2865
				1000, -- 2865
				math.floor(view.recentRounds) -- 2865
			) -- 2865
		) -- 2865
		local requests = queryRows(("SELECT m.id FROM " .. TABLE_MESSAGE) .. " AS m WHERE m.session_id = ? AND m.role = 'user'\n    AND NOT EXISTS (SELECT 1 FROM agent.AgentSessionInput i WHERE i.message_id=m.id AND i.delivery='steer')\n\t\t\tORDER BY m.id DESC LIMIT ?", {sessionId, limit + 1}) or ({}) -- 2866
		if #requests > limit then -- 2866
			firstMessageId = requests[limit][1] -- 2872
			hasEarlierMessages = true -- 2873
		end -- 2873
	end -- 2873
	local messages = queryRows(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n\t\tFROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND id >= ?\n\t\tORDER BY id ASC", {sessionId, firstMessageId}) or ({}) -- 2876
	local steps = queryRows(((("SELECT id, session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at\n\t\tFROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ?\n\t\t\t") .. (view and view.currentTaskStepsOnly and "AND task_id = ?" or "")) .. "\n\t\t\tAND NOT (status IN ('FAILED', 'STOPPED') AND result_json = '')\n\t\tORDER BY task_id DESC, step ASC", view and view.currentTaskStepsOnly and ({sessionId, normalizedSession.currentTaskId or 0}) or ({sessionId})) or ({}) -- 2883
	local ____relatedSessions_152 = relatedSessions -- 2895
	local ____temp_151 -- 2896
	if normalizedSession.kind == "sub" then -- 2896
		____temp_151 = getSessionSpawnInfo(normalizedSession) -- 2896
	else -- 2896
		____temp_151 = nil -- 2896
	end -- 2896
	return { -- 2892
		success = true, -- 2893
		session = normalizedSession, -- 2894
		relatedSessions = ____relatedSessions_152, -- 2895
		spawnInfo = ____temp_151, -- 2896
		messages = __TS__ArrayMap( -- 2897
			messages, -- 2897
			function(____, row) return rowToMessage(row) end -- 2897
		), -- 2897
		hasEarlierMessages = hasEarlierMessages, -- 2898
		steps = __TS__ArrayMap( -- 2899
			steps, -- 2899
			function(____, row) return rowToStep(row) end -- 2899
		), -- 2899
		checkpoints = listCurrentTaskCheckpoints(sessionId), -- 2900
		pendingQuestionnaire = restored.questionnaire, -- 2901
		hasActivePlan = Content:exist(Path( -- 2902
			normalizedSession.projectRoot, -- 2902
			AgentRuntimePolicy.getAgentPlanFile(normalizedSession.memoryScope) -- 2902
		)) and Content:exist(Path( -- 2902
			normalizedSession.projectRoot, -- 2903
			AgentRuntimePolicy.getAgentProgressFile(normalizedSession.memoryScope) -- 2903
		)) -- 2903
	} -- 2903
end -- 2851
function ____exports.setWorkMode(sessionId, workMode) -- 2907
	local session = getSessionItem(sessionId) -- 2908
	if not session then -- 2908
		return {success = false, message = "session not found"} -- 2909
	end -- 2909
	if session.kind ~= "main" then -- 2909
		return {success = false, message = "Plan mode is only available for main sessions"} -- 2910
	end -- 2910
	if workMode ~= "code" and workMode ~= "plan" then -- 2910
		return {success = false, message = "invalid work mode"} -- 2911
	end -- 2911
	local normalizedSession = normalizeSessionRuntimeState(session) -- 2912
	if normalizedSession.currentTaskStatus == "RUNNING" or normalizedSession.currentTaskStatus == "WAITING_USER" then -- 2912
		return {success = false, message = "work mode cannot change while the session is running or waiting for user feedback"} -- 2914
	end -- 2914
	if getPendingQuestionnaire(sessionId) then -- 2914
		return {success = false, message = "complete the pending questionnaire before changing work mode"} -- 2917
	end -- 2917
	if normalizedSession.workMode ~= workMode then -- 2917
		DB:exec( -- 2920
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 2920
			{ -- 2920
				workMode, -- 2920
				now(), -- 2920
				sessionId -- 2920
			} -- 2920
		) -- 2920
	end -- 2920
	local updated = getSessionItem(sessionId) -- 2922
	emitAgentSessionPatch(sessionId, {session = updated}) -- 2923
	return { -- 2924
		success = true, -- 2924
		session = updated or __TS__ObjectAssign({}, normalizedSession, {workMode = workMode}) -- 2924
	} -- 2924
end -- 2907
function ____exports.continuePrompt(sessionId, disabledAgentTools, llmConfigId, llmConfig) -- 3263
	local session = getSessionItem(sessionId) -- 3264
	if session and followup.deleting[getSessionRootId(session)] then -- 3264
		return {success = false, message = "session is being deleted"} -- 3265
	end -- 3265
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3265
		return {success = false, message = "project task admission is closed"} -- 3266
	end -- 3266
	if not session then -- 3266
		return {success = false, message = "session not found"} -- 3268
	end -- 3268
	if getPendingQuestionnaire(sessionId) then -- 3268
		return {success = false, message = "complete the pending questionnaire before continuing"} -- 3270
	end -- 3270
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3270
		return {success = false, message = "session task is finalizing"} -- 3272
	end -- 3272
	if session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] ~= nil then -- 3272
		return {success = false, message = "session task is still stopping"} -- 3275
	end -- 3275
	if session.currentTaskStatus ~= "FAILED" and session.currentTaskStatus ~= "STOPPED" then -- 3275
		return {success = false, message = "session task is not continuable"} -- 3278
	end -- 3278
	if session.currentTaskId == nil then -- 3278
		return {success = false, message = "session task not found"} -- 3281
	end -- 3281
	local resolved = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3283
	if not resolved.success then -- 3283
		return {success = false, message = resolved.message} -- 3284
	end -- 3284
	followup.recover(session) -- 3285
	local previousBinding = followup.bindings[sessionId] -- 3286
	followup.bindings[sessionId] = {llmConfig = resolved.config, llmConfigId = llmConfigId} -- 3287
	local taskId = session.currentTaskId -- 3288
	local result = startPromptTask( -- 3289
		session, -- 3290
		"", -- 3291
		nil, -- 3292
		normalizeDisabledAgentTools(disabledAgentTools), -- 3293
		{ -- 3294
			workMode = session.workMode, -- 3295
			persistUserMessage = false, -- 3296
			resumeConversation = true, -- 3297
			existingTaskId = taskId, -- 3298
			initialStep = math.max( -- 3299
				0, -- 3299
				getNextStepNumber(session.id, taskId) - 1 -- 3299
			), -- 3299
			initialAgentStepCount = 0, -- 3303
			llmConfigId = llmConfigId, -- 3304
			llmConfig = resolved.config -- 3305
		} -- 3305
	) -- 3305
	if result.success then -- 3305
		for ____, input in ipairs(InputInbox.listInputs(sessionId)) do -- 3311
			followup.configs[input.id] = resolved.config -- 3311
		end -- 3311
		InputInbox.mutateInput(sessionId, {action = "resume"}, "") -- 3312
		followup.publish(sessionId) -- 3313
	elseif previousBinding ~= nil then -- 3313
		followup.bindings[sessionId] = previousBinding -- 3314
	else -- 3314
		__TS__Delete(followup.bindings, sessionId) -- 3315
	end -- 3315
	return result -- 3316
end -- 3263
function ____exports.finishSubSessionHandoff(sessionId, llmConfigId) -- 3503
	local session = getSessionItem(sessionId) -- 3504
	if not session then -- 3504
		return {success = false, message = "session not found"} -- 3506
	end -- 3506
	if session.kind ~= "sub" then -- 3506
		return {success = false, message = "only sub-agent sessions can be ended with handoff"} -- 3509
	end -- 3509
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3509
		return {success = false, message = "session task is finalizing"} -- 3512
	end -- 3512
	local normalizedSession = normalizeSessionRuntimeState(session) -- 3514
	if normalizedSession.currentTaskStatus == "RUNNING" or session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] ~= nil then -- 3514
		return {success = false, message = "stop the running sub-agent task before ending it with handoff"} -- 3519
	end -- 3519
	if normalizedSession.currentTaskStatus ~= "STOPPED" and normalizedSession.currentTaskStatus ~= "FAILED" then -- 3519
		return {success = false, message = "only stopped or failed sub-agent sessions can be ended with handoff"} -- 3522
	end -- 3522
	local disabledAgentTools = AgentToolRegistry.getAllowedToolsForRole("sub") -- 3524
	local prompt = getDefaultUseChineseResponse() and "请结束当前子任务并给出最终总结。不要再调用任何工具；用纯文本如实总结已完成内容、文件变更、验证状态和剩余问题。" or "End this sub task now and hand off the work already completed. Do not continue implementation, reading, searching, building, or validation. Use plain text only, without tools, to summarize completed work, file changes, validation status, and remaining issues from evidence already present in this session. Use outcome partial when unfinished, and do not claim unverified work as complete." -- 3525
	return startPromptTask( -- 3528
		session, -- 3528
		prompt, -- 3528
		nil, -- 3528
		disabledAgentTools, -- 3528
		{maxSteps = 1, forceSubAgentHandoff = true, llmConfigId = llmConfigId} -- 3528
	) -- 3528
end -- 3503
function ____exports.resendPrompt(sessionId, messageId, prompt, disabledAgentTools, workMode, llmConfigId) -- 3535
	local session = getSessionItem(sessionId) -- 3536
	if session and followup.deleting[getSessionRootId(session)] then -- 3536
		return {success = false, message = "session is being deleted"} -- 3537
	end -- 3537
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3537
		return {success = false, message = "project task admission is closed"} -- 3538
	end -- 3538
	if not session then -- 3538
		return {success = false, message = "session not found"} -- 3540
	end -- 3540
	if #InputInbox.listInputs(sessionId) > 0 then -- 3540
		return {success = false, message = "finish or remove pending messages before editing task history"} -- 3542
	end -- 3542
	if getPendingQuestionnaire(sessionId) then -- 3542
		return {success = false, message = "complete the pending questionnaire before resending a prompt"} -- 3543
	end -- 3543
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3543
		return {success = false, message = "session task is finalizing"} -- 3545
	end -- 3545
	if session.currentTaskStatus == "RUNNING" and session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] then -- 3545
		return {success = false, message = "session task is still running"} -- 3548
	end -- 3548
	local message = getMessageItem(messageId) -- 3550
	if not message or message.sessionId ~= sessionId or message.role ~= "user" then -- 3550
		return {success = false, message = "message not found"} -- 3552
	end -- 3552
	local latestUserRow = queryOne(("SELECT m.id FROM " .. TABLE_MESSAGE) .. " AS m\n  WHERE m.session_id = ? AND m.role = ? AND NOT EXISTS (\n   SELECT 1 FROM agent.AgentSessionInput i WHERE i.message_id=m.id AND i.delivery='steer')\n  ORDER BY m.id DESC LIMIT 1", {sessionId, "user"}) -- 3554
	local latestUserMessageId = latestUserRow and type(latestUserRow[1]) == "number" and latestUserRow[1] or 0 -- 3561
	if latestUserMessageId ~= messageId then -- 3561
		return {success = false, message = "only the latest user prompt can be edited"} -- 3563
	end -- 3563
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 3565
	if normalizedPrompt == "" then -- 3565
		return {success = false, message = "prompt is empty"} -- 3567
	end -- 3567
	local nextWorkMode = session.kind == "main" and normalizeWorkMode(workMode, session.workMode) or "code" -- 3569
	if session.workMode ~= nextWorkMode then -- 3569
		DB:exec( -- 3571
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 3571
			{ -- 3571
				nextWorkMode, -- 3571
				now(), -- 3571
				session.id -- 3571
			} -- 3571
		) -- 3571
		session.workMode = nextWorkMode -- 3572
	end -- 3572
	local removedStepIds = clearSessionAfterMessage(sessionId, message) -- 3574
	truncatePersistedSessionBeforeLatestUserPrompt(session) -- 3575
	local result = startPromptTask( -- 3576
		session, -- 3576
		normalizedPrompt, -- 3576
		messageId, -- 3576
		normalizeDisabledAgentTools(disabledAgentTools), -- 3576
		{workMode = nextWorkMode, llmConfigId = llmConfigId} -- 3576
	) -- 3576
	if result.success and #removedStepIds > 0 then -- 3576
		emitAgentSessionPatch(sessionId, {removedStepIds = removedStepIds}) -- 3578
	end -- 3578
	return result -- 3580
end -- 3535
local function buildQuestionnaireResumeQuery(questionnaire, answers, status) -- 3585
	if status == "dismissed" then -- 3585
		return ("用户关闭了 Plan 模式调查问卷“" .. questionnaire.schema.title) .. "”，没有作答。请把未作答视为用户反馈并继续当前任务；不要机械地重复同一份问卷。" -- 3591
	end -- 3591
	return (("用户提交了 Plan 模式调查问卷“" .. questionnaire.schema.title) .. "”的回答。\n\n") .. buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3593
end -- 3585
local function buildQuestionnaireAnswerResult(questionnaire, answers, status) -- 3596
	if status == "dismissed" then -- 3596
		return { -- 3602
			success = true, -- 3603
			status = "dismissed", -- 3604
			source = "user", -- 3605
			questionnaireId = questionnaire.id, -- 3606
			title = questionnaire.schema.title, -- 3607
			answers = {}, -- 3608
			responses = {}, -- 3609
			displayText = "用户关闭了调查问卷，未作答。", -- 3610
			guidance = "The user dismissed this questionnaire without answering. Treat that as authoritative feedback and continue with reasonable assumptions where possible. Do not repeat the same questionnaire mechanically; ask again only when a materially different unresolved decision prevents useful progress." -- 3611
		} -- 3611
	end -- 3611
	local responses = {} -- 3614
	do -- 3614
		local i = 0 -- 3615
		while i < #questionnaire.schema.questions do -- 3615
			do -- 3615
				local question = questionnaire.schema.questions[i + 1] -- 3616
				local answer = __TS__ArrayFind( -- 3617
					answers, -- 3617
					function(____, item) return item.questionId == question.id end -- 3617
				) -- 3617
				if not answer or answer.status == "skipped" then -- 3617
					responses[#responses + 1] = {questionId = question.id, prompt = question.prompt, status = "skipped"} -- 3619
					goto __continue727 -- 3624
				end -- 3624
				local selectedOptionLabels = {} -- 3626
				do -- 3626
					local j = 0 -- 3627
					while j < #(answer.selectedOptionIds or ({})) do -- 3627
						local optionId = (answer.selectedOptionIds or ({}))[j + 1] -- 3628
						local option = __TS__ArrayFind( -- 3629
							question.options or ({}), -- 3629
							function(____, item) return item.id == optionId end -- 3629
						) -- 3629
						if option then -- 3629
							selectedOptionLabels[#selectedOptionLabels + 1] = option.label -- 3630
						end -- 3630
						j = j + 1 -- 3627
					end -- 3627
				end -- 3627
				responses[#responses + 1] = { -- 3632
					questionId = question.id, -- 3633
					prompt = question.prompt, -- 3634
					status = "answered", -- 3635
					selectedOptionIds = answer.selectedOptionIds or ({}), -- 3636
					selectedOptionLabels = selectedOptionLabels, -- 3637
					otherText = answer.otherText, -- 3638
					text = answer.text -- 3639
				} -- 3639
			end -- 3639
			::__continue727:: -- 3639
			i = i + 1 -- 3615
		end -- 3615
	end -- 3615
	local ____questionnaire_id_234 = questionnaire.id -- 3646
	local ____questionnaire_schema_title_235 = questionnaire.schema.title -- 3647
	local ____answers_236 = answers -- 3648
	local ____responses_237 = responses -- 3649
	local ____buildQuestionnaireFeedbackDisplay_result_238 = buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3650
	local ____AgentRuntimePolicy_getAgentPlanFile_229 = AgentRuntimePolicy.getAgentPlanFile -- 3651
	local ____opt_227 = getSessionItem(questionnaire.sessionId) -- 3651
	local ____AgentRuntimePolicy_getAgentPlanFile_229_result_233 = ____AgentRuntimePolicy_getAgentPlanFile_229(____opt_227 and ____opt_227.memoryScope) -- 3651
	local ____AgentRuntimePolicy_getAgentProgressFile_232 = AgentRuntimePolicy.getAgentProgressFile -- 3651
	local ____opt_230 = getSessionItem(questionnaire.sessionId) -- 3651
	return { -- 3642
		success = true, -- 3643
		status = "answered", -- 3644
		source = "user", -- 3645
		questionnaireId = ____questionnaire_id_234, -- 3646
		title = ____questionnaire_schema_title_235, -- 3647
		answers = ____answers_236, -- 3648
		responses = ____responses_237, -- 3649
		displayText = ____buildQuestionnaireFeedbackDisplay_result_238, -- 3650
		guidance = ((("These questionnaire answers were submitted by the user and are authoritative. Incorporate them into " .. ____AgentRuntimePolicy_getAgentPlanFile_229_result_233) .. " and ") .. ____AgentRuntimePolicy_getAgentProgressFile_232(____opt_230 and ____opt_230.memoryScope)) .. " before finish; use ask_user again only if a material product decision remains unresolved." -- 3651
	} -- 3651
end -- 3596
local function replaceQuestionnaireToolResult(session, questionnaire, answers, status) -- 3677
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 3683
	local persisted = storage:readSessionState() -- 3684
	local messages = __TS__ArraySlice(persisted.messages) -- 3685
	local toolResultIndex = -1 -- 3686
	local existingResult -- 3687
	do -- 3687
		local i = #messages - 1 -- 3688
		while i >= 0 do -- 3688
			do -- 3688
				local message = messages[i + 1] -- 3689
				if message.role ~= "tool" or message.name ~= "ask_user" or type(message.content) ~= "string" then -- 3689
					goto __continue747 -- 3690
				end -- 3690
				local decoded = safeJsonDecode(message.content) -- 3691
				if not decoded or __TS__ArrayIsArray(decoded) or type(decoded) ~= "table" then -- 3691
					goto __continue747 -- 3692
				end -- 3692
				local row = decoded -- 3693
				if row.questionnaireId ~= questionnaire.id then -- 3693
					goto __continue747 -- 3694
				end -- 3694
				toolResultIndex = i -- 3695
				existingResult = row -- 3696
				break -- 3697
			end -- 3697
			::__continue747:: -- 3697
			i = i - 1 -- 3688
		end -- 3688
	end -- 3688
	local result = buildQuestionnaireAnswerResult(questionnaire, answers, status) -- 3699
	local guidance = {} -- 3700
	if type(existingResult and existingResult.guidance) == "string" and __TS__StringTrim(existingResult.guidance) ~= "" then -- 3700
		guidance[#guidance + 1] = existingResult.guidance -- 3702
	end -- 3702
	if type(result.guidance) == "string" and __TS__ArrayIndexOf(guidance, result.guidance) < 0 then -- 3702
		guidance[#guidance + 1] = result.guidance -- 3705
	end -- 3705
	result.guidance = table.concat(guidance, "\n") -- 3707
	if toolResultIndex < 0 then -- 3707
		messages[#messages + 1] = { -- 3709
			role = "user", -- 3710
			content = "Questionnaire response recovered after its original tool result was compacted:\n" .. encodeJson(result) -- 3711
		} -- 3711
		toolResultIndex = #messages - 1 -- 3713
	else -- 3713
		messages[toolResultIndex + 1] = __TS__ObjectAssign( -- 3715
			{}, -- 3715
			messages[toolResultIndex + 1], -- 3716
			{content = encodeJson(result)} -- 3715
		) -- 3715
	end -- 3715
	local pairStartIndex = toolResultIndex -- 3721
	local toolCallId = messages[toolResultIndex + 1].tool_call_id -- 3722
	if toolCallId and toolCallId ~= "" then -- 3722
		do -- 3722
			local i = toolResultIndex - 1 -- 3724
			while i >= 0 do -- 3724
				do -- 3724
					local message = messages[i + 1] -- 3725
					if message.role ~= "assistant" or not message.tool_calls then -- 3725
						goto __continue757 -- 3726
					end -- 3726
					if __TS__ArraySome( -- 3726
						message.tool_calls, -- 3727
						function(____, call) return call.id == toolCallId end -- 3727
					) then -- 3727
						pairStartIndex = i -- 3728
						break -- 3729
					end -- 3729
				end -- 3729
				::__continue757:: -- 3729
				i = i - 1 -- 3724
			end -- 3724
		end -- 3724
	end -- 3724
	local lastConsolidatedIndex = toolResultIndex < persisted.lastConsolidatedIndex and math.min(persisted.lastConsolidatedIndex, pairStartIndex) or persisted.lastConsolidatedIndex -- 3733
	local carryMessageIndex = type(persisted.carryMessageIndex) == "number" and persisted.carryMessageIndex < lastConsolidatedIndex and persisted.carryMessageIndex or nil -- 3736
	storage:writeSessionState(messages, lastConsolidatedIndex, carryMessageIndex) -- 3740
	upsertStep( -- 3742
		session.id, -- 3742
		questionnaire.taskId, -- 3742
		questionnaire.step, -- 3742
		"ask_user", -- 3742
		{status = "DONE", result = result} -- 3742
	) -- 3742
	local answerStep = getNextStepNumber(session.id, questionnaire.taskId) -- 3746
	upsertStep( -- 3747
		session.id, -- 3747
		questionnaire.taskId, -- 3747
		answerStep, -- 3747
		"questionnaire_answer", -- 3747
		{status = "DONE", result = result} -- 3747
	) -- 3747
	return {success = true, answerStep = answerStep, result = result} -- 3751
end -- 3677
function ____exports.cancelQuestionnaire(sessionId, questionnaireId, llmConfigId, llmConfig) -- 3754
	local session = getSessionItem(sessionId) -- 3755
	if session and followup.deleting[getSessionRootId(session)] then -- 3755
		return {success = false, message = "session is being deleted"} -- 3756
	end -- 3756
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3756
		return {success = false, message = "project task admission is closed"} -- 3757
	end -- 3757
	if not session then -- 3757
		return {success = false, message = "session not found"} -- 3758
	end -- 3758
	if session.kind ~= "main" then -- 3758
		return {success = false, message = "questionnaires are only available for main sessions"} -- 3759
	end -- 3759
	local questionnaire = getPendingQuestionnaire(sessionId) -- 3760
	if not questionnaire or questionnaire.id ~= questionnaireId then -- 3760
		return {success = false, message = "pending questionnaire not found or already handled"} -- 3762
	end -- 3762
	local llmConfigRes = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3764
	if not llmConfigRes.success then -- 3764
		return {success = false, message = llmConfigRes.message} -- 3765
	end -- 3765
	if not removePendingQuestionnaire(session) then -- 3765
		return {success = false, message = "failed to consume questionnaire file"} -- 3766
	end -- 3766
	local replaced = replaceQuestionnaireToolResult(session, questionnaire, {}, "dismissed") -- 3767
	if not replaced.success then -- 3767
		savePendingQuestionnaire(session, questionnaire) -- 3769
		return replaced -- 3770
	end -- 3770
	local t = now() -- 3772
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET work_mode = 'plan', updated_at = ? WHERE id = ?", {t, sessionId}) -- 3773
	session.workMode = "plan" -- 3774
	local result = startPromptTask( -- 3775
		session, -- 3775
		buildQuestionnaireResumeQuery(questionnaire, {}, "dismissed"), -- 3775
		nil, -- 3775
		{}, -- 3775
		{ -- 3775
			workMode = "plan", -- 3776
			persistUserMessage = false, -- 3777
			resumeConversation = true, -- 3778
			existingTaskId = questionnaire.taskId, -- 3779
			initialStep = replaced.answerStep, -- 3780
			initialAgentStepCount = getAgentStepCount(session.id, questionnaire.taskId), -- 3781
			llmConfig = llmConfigRes.config -- 3782
		} -- 3782
	) -- 3782
	if not result.success then -- 3782
		savePendingQuestionnaire(session, questionnaire) -- 3785
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 3786
		setSessionState(session.id, "WAITING_USER", questionnaire.taskId, "WAITING_USER") -- 3787
		emitAgentSessionPatch( -- 3788
			session.id, -- 3788
			{ -- 3788
				session = getSessionItem(session.id), -- 3789
				pendingQuestionnaire = questionnaire -- 3790
			} -- 3790
		) -- 3790
		return result -- 3792
	end -- 3792
	emitAgentSessionPatch( -- 3794
		sessionId, -- 3794
		{ -- 3794
			session = getSessionItem(sessionId), -- 3795
			pendingQuestionnaire = false -- 3796
		} -- 3796
	) -- 3796
	return result -- 3798
end -- 3754
function ____exports.respondQuestionnaire(sessionId, questionnaireId, answers, llmConfigId, llmConfig) -- 3801
	local session = getSessionItem(sessionId) -- 3802
	if session and followup.deleting[getSessionRootId(session)] then -- 3802
		return {success = false, message = "session is being deleted"} -- 3803
	end -- 3803
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3803
		return {success = false, message = "project task admission is closed"} -- 3804
	end -- 3804
	if not session then -- 3804
		return {success = false, message = "session not found"} -- 3805
	end -- 3805
	if session.kind ~= "main" then -- 3805
		return {success = false, message = "questionnaires are only available for main sessions"} -- 3806
	end -- 3806
	local questionnaire = getPendingQuestionnaire(sessionId) -- 3807
	if not questionnaire or questionnaire.id ~= questionnaireId then -- 3807
		return {success = false, message = "pending questionnaire not found"} -- 3808
	end -- 3808
	local validated = validateQuestionnaireAnswers(questionnaire.schema, answers) -- 3809
	if not validated.success then -- 3809
		return validated -- 3810
	end -- 3810
	local llmConfigRes = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3811
	if not llmConfigRes.success then -- 3811
		return {success = false, message = llmConfigRes.message} -- 3812
	end -- 3812
	local t = now() -- 3813
	if not removePendingQuestionnaire(session) then -- 3813
		return {success = false, message = "failed to consume questionnaire file"} -- 3814
	end -- 3814
	local replaced = replaceQuestionnaireToolResult(session, questionnaire, validated.answers, "answered") -- 3815
	if not replaced.success then -- 3815
		savePendingQuestionnaire(session, questionnaire) -- 3817
		return replaced -- 3818
	end -- 3818
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET work_mode = 'plan', updated_at = ? WHERE id = ?", {t, sessionId}) -- 3820
	session.workMode = "plan" -- 3821
	local result = startPromptTask( -- 3822
		session, -- 3822
		buildQuestionnaireResumeQuery(questionnaire, validated.answers, "answered"), -- 3822
		nil, -- 3822
		{}, -- 3822
		{ -- 3822
			workMode = "plan", -- 3823
			persistUserMessage = false, -- 3824
			resumeConversation = true, -- 3825
			existingTaskId = questionnaire.taskId, -- 3826
			initialStep = replaced.answerStep, -- 3827
			initialAgentStepCount = getAgentStepCount(session.id, questionnaire.taskId), -- 3828
			llmConfig = llmConfigRes.config -- 3829
		} -- 3829
	) -- 3829
	if not result.success then -- 3829
		savePendingQuestionnaire(session, questionnaire) -- 3832
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 3833
		setSessionState(session.id, "WAITING_USER", questionnaire.taskId, "WAITING_USER") -- 3834
		emitAgentSessionPatch( -- 3835
			session.id, -- 3835
			{ -- 3835
				session = getSessionItem(session.id), -- 3836
				pendingQuestionnaire = questionnaire -- 3837
			} -- 3837
		) -- 3837
		return result -- 3839
	end -- 3839
	emitAgentSessionPatch( -- 3841
		sessionId, -- 3841
		{ -- 3841
			session = getSessionItem(sessionId), -- 3842
			pendingQuestionnaire = false -- 3843
		} -- 3843
	) -- 3843
	return result -- 3845
end -- 3801
function ____exports.getCurrentTaskId(sessionId) -- 3883
	local ____opt_241 = getSessionItem(sessionId) -- 3883
	return ____opt_241 and ____opt_241.currentTaskId -- 3884
end -- 3883
--- Trusted host lifecycle only. Quiescent does not mean persisted or resumable.
function ____exports.beginProjectTaskQuiescence(sessionId) -- 3888
	local owner = getSessionItem(sessionId) -- 3889
	if not owner then -- 3889
		return {success = false, message = "session not found"} -- 3890
	end -- 3890
	local projectRoot = owner.projectRoot -- 3891
	local release = holdProjectTaskAdmission(projectRoot) -- 3892
	local closed = false -- 3893
	return { -- 3894
		success = true, -- 3895
		projectRoot = projectRoot, -- 3896
		close = function() -- 3897
			if not closed then -- 3897
				closed = true -- 3897
				release() -- 3897
			end -- 3897
		end, -- 3897
		poll = function() -- 3898
			if closed then -- 3898
				return {success = false, message = "quiescence handle closed"} -- 3899
			end -- 3899
			local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. " WHERE project_root = ? ORDER BY id ASC", {projectRoot}) -- 3900
			if not rows then -- 3900
				return {success = false, message = "failed to inspect project tasks"} -- 3901
			end -- 3901
			local pending = {} -- 3902
			for ____, row in ipairs(rows) do -- 3903
				do -- 3903
					local session = rowToSession(row) -- 3904
					local taskId = session.currentTaskId -- 3905
					if taskId == nil then -- 3905
						goto __continue797 -- 3906
					end -- 3906
					local finalizing = finalizingSubSessionTaskIds[taskId] == true -- 3907
					if not finalizing and activeStopTokens[taskId] == nil and session.currentTaskStatus ~= "RUNNING" then -- 3907
						goto __continue797 -- 3908
					end -- 3908
					local result = finalizing and ({success = false, message = "session task is finalizing"}) or ____exports.stopSessionTask(session.id) -- 3910
					local ____session_id_244 = session.id -- 3911
					local ____taskId_245 = taskId -- 3911
					local ____finalizing_246 = finalizing -- 3911
					local ____result_success_247 = result.success -- 3911
					local ____result_success_243 -- 3911
					if result.success then -- 3911
						____result_success_243 = nil -- 3911
					else -- 3911
						____result_success_243 = result.message -- 3911
					end -- 3911
					pending[#pending + 1] = { -- 3911
						sessionId = ____session_id_244, -- 3911
						taskId = ____taskId_245, -- 3911
						finalizing = ____finalizing_246, -- 3911
						stopRequested = ____result_success_247, -- 3911
						message = ____result_success_243 -- 3911
					} -- 3911
				end -- 3911
				::__continue797:: -- 3911
			end -- 3911
			return {success = true, quiescent = #pending == 0, pending = pending} -- 3915
		end -- 3898
	} -- 3898
end -- 3888
function ____exports.validateTaskAccess(sessionId, taskId) -- 3920
	local session = getSessionItem(sessionId) -- 3921
	if not session then -- 3921
		return {success = false, message = "session not found"} -- 3922
	end -- 3922
	if taskId <= 0 or __TS__ArrayIndexOf( -- 3922
		getSessionOperableTaskIds(sessionId), -- 3923
		taskId -- 3923
	) < 0 then -- 3923
		return {success = false, message = "task is not operable for this session"} -- 3924
	end -- 3924
	return {success = true, session = session} -- 3926
end -- 3920
function ____exports.validateCheckpointAccess(sessionId, checkpointId) -- 3929
	if checkpointId <= 0 then -- 3929
		return {success = false, message = "invalid checkpointId"} -- 3931
	end -- 3931
	local checkpoint = Tools.getCheckpoint(checkpointId) -- 3933
	if not checkpoint then -- 3933
		return {success = false, message = "checkpoint not found"} -- 3935
	end -- 3935
	local taskAccess = ____exports.validateTaskAccess(sessionId, checkpoint.taskId) -- 3937
	if not taskAccess.success then -- 3937
		return taskAccess -- 3938
	end -- 3938
	return {success = true, session = taskAccess.session, checkpoint = checkpoint} -- 3939
end -- 3929
function ____exports.listRunningSessions() -- 3942
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE current_task_status = ?\n\t\tORDER BY updated_at DESC, id DESC", {"RUNNING"}) or ({}) -- 3943
	local sessions = {} -- 3950
	do -- 3950
		local i = 0 -- 3951
		while i < #rows do -- 3951
			local session = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 3952
			if session.currentTaskStatus == "RUNNING" then -- 3952
				sessions[#sessions + 1] = session -- 3954
			end -- 3954
			i = i + 1 -- 3951
		end -- 3951
	end -- 3951
	return {success = true, sessions = sessions} -- 3957
end -- 3942
return ____exports -- 3942