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
function ____exports.sendPrompt(sessionId, prompt, disabledAgentTools, workMode, llmConfigId, llmConfig, maxSteps, submission) -- 436
	return followup.submit( -- 438
		sessionId, -- 438
		prompt, -- 438
		{disabledAgentTools = disabledAgentTools, workMode = workMode, llmConfigId = llmConfigId, maxSteps = maxSteps}, -- 438
		{llmConfig = llmConfig, llmConfigId = llmConfigId}, -- 439
		submission -- 439
	) -- 439
end -- 436
function scheduleStreamFlush() -- 518
	if streamFlushScheduled or not streamUpdates:hasPending() then -- 518
		return -- 519
	end -- 519
	streamFlushScheduled = true -- 520
	Director.systemScheduler:schedule(function() -- 521
		streamUpdates:flushDue(App.runningTime) -- 522
		if streamUpdates:hasPending() then -- 522
			return false -- 523
		end -- 523
		streamFlushScheduled = false -- 524
		return true -- 525
	end) -- 521
end -- 521
function getDefaultUseChineseResponse() -- 539
	local zh = string.match(App.locale, "^zh") -- 540
	return zh ~= nil -- 541
end -- 541
function encodeJson(value) -- 544
	local text = safeJsonEncode(value) -- 545
	return text or "" -- 546
end -- 546
function decodeJsonObject(text) -- 549
	if text == "" then -- 549
		return nil -- 550
	end -- 550
	local value = safeJsonDecode(text) -- 551
	if value and not __TS__ArrayIsArray(value) and type(value) == "table" then -- 551
		return value -- 553
	end -- 553
	return nil -- 555
end -- 555
function decodeJsonFiles(text) -- 558
	if text == "" then -- 558
		return nil -- 559
	end -- 559
	local value = safeJsonDecode(text) -- 560
	if not value or not __TS__ArrayIsArray(value) then -- 560
		return nil -- 561
	end -- 561
	local files = {} -- 562
	do -- 562
		local i = 0 -- 563
		while i < #value do -- 563
			do -- 563
				local item = value[i + 1] -- 564
				if type(item) ~= "table" then -- 564
					goto __continue79 -- 565
				end -- 565
				files[#files + 1] = { -- 566
					path = sanitizeUTF8(toStr(item.path)), -- 567
					op = sanitizeUTF8(toStr(item.op)) -- 568
				} -- 568
			end -- 568
			::__continue79:: -- 568
			i = i + 1 -- 563
		end -- 563
	end -- 563
	return files -- 571
end -- 571
function decodeChangeSetSummary(value) -- 574
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 574
		return nil -- 575
	end -- 575
	local row = value -- 576
	if row.success ~= true then -- 576
		return nil -- 577
	end -- 577
	local taskId = type(row.taskId) == "number" and row.taskId or 0 -- 578
	if taskId <= 0 then -- 578
		return nil -- 579
	end -- 579
	local files = {} -- 580
	if __TS__ArrayIsArray(row.files) then -- 580
		do -- 580
			local i = 0 -- 582
			while i < #row.files do -- 582
				do -- 582
					local file = row.files[i + 1] -- 583
					if not file or __TS__ArrayIsArray(file) or type(file) ~= "table" then -- 583
						goto __continue87 -- 584
					end -- 584
					local fileRow = file -- 585
					local path = sanitizeUTF8(toStr(fileRow.path)) -- 586
					if path == "" then -- 586
						goto __continue87 -- 587
					end -- 587
					local checkpointIds = {} -- 588
					if __TS__ArrayIsArray(fileRow.checkpointIds) then -- 588
						do -- 588
							local j = 0 -- 590
							while j < #fileRow.checkpointIds do -- 590
								local checkpointId = type(fileRow.checkpointIds[j + 1]) == "number" and fileRow.checkpointIds[j + 1] or 0 -- 591
								if checkpointId > 0 then -- 591
									checkpointIds[#checkpointIds + 1] = checkpointId -- 592
								end -- 592
								j = j + 1 -- 590
							end -- 590
						end -- 590
					end -- 590
					local op = toStr(fileRow.op) -- 595
					files[#files + 1] = { -- 596
						path = path, -- 597
						op = (op == "create" or op == "delete" or op == "write") and op or "write", -- 598
						checkpointCount = type(fileRow.checkpointCount) == "number" and fileRow.checkpointCount or #checkpointIds, -- 599
						checkpointIds = checkpointIds -- 600
					} -- 600
				end -- 600
				::__continue87:: -- 600
				i = i + 1 -- 582
			end -- 582
		end -- 582
	end -- 582
	return { -- 604
		success = true, -- 605
		taskId = taskId, -- 606
		checkpointCount = type(row.checkpointCount) == "number" and row.checkpointCount or 0, -- 607
		filesChanged = type(row.filesChanged) == "number" and row.filesChanged or #files, -- 608
		files = files, -- 609
		latestCheckpointId = type(row.latestCheckpointId) == "number" and row.latestCheckpointId or nil, -- 610
		latestCheckpointSeq = type(row.latestCheckpointSeq) == "number" and row.latestCheckpointSeq or nil -- 611
	} -- 611
end -- 611
function decodeHandoffEvidence(value) -- 615
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 615
		return nil -- 616
	end -- 616
	local row = value -- 617
	local modifiedFiles = __TS__ArrayIsArray(row.modifiedFiles) and __TS__ArrayMap( -- 618
		__TS__ArrayFilter( -- 619
			row.modifiedFiles, -- 619
			function(____, item) return type(item) == "string" end -- 619
		), -- 619
		function(____, item) return sanitizeUTF8(item) end -- 619
	) or ({}) -- 619
	local lastBuild = nil -- 621
	if row.lastBuild and not __TS__ArrayIsArray(row.lastBuild) and type(row.lastBuild) == "table" then -- 621
		local build = row.lastBuild -- 623
		lastBuild = { -- 624
			result = build.result == "passed" and "passed" or "failed", -- 625
			path = sanitizeUTF8(toStr(build.path)), -- 626
			evidence = takeUtf8Head( -- 627
				sanitizeUTF8(toStr(build.evidence)), -- 627
				600 -- 627
			) -- 627
		} -- 627
	end -- 627
	local commands = {} -- 630
	if __TS__ArrayIsArray(row.commands) then -- 630
		do -- 630
			local i = 0 -- 632
			while i < #row.commands and #commands < 8 do -- 632
				do -- 632
					local raw = row.commands[i + 1] -- 633
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 633
						goto __continue101 -- 634
					end -- 634
					local item = raw -- 635
					commands[#commands + 1] = { -- 636
						mode = sanitizeUTF8(toStr(item.mode)), -- 637
						command = takeUtf8Head( -- 638
							sanitizeUTF8(toStr(item.command)), -- 638
							600 -- 638
						), -- 638
						result = item.result == "passed" and "passed" or "failed", -- 639
						evidence = takeUtf8Head( -- 640
							sanitizeUTF8(toStr(item.evidence)), -- 640
							600 -- 640
						) -- 640
					} -- 640
				end -- 640
				::__continue101:: -- 640
				i = i + 1 -- 632
			end -- 632
		end -- 632
	end -- 632
	local authoritativeSources = {} -- 644
	if __TS__ArrayIsArray(row.authoritativeSources) then -- 644
		do -- 644
			local i = 0 -- 646
			while i < #row.authoritativeSources and #authoritativeSources < 8 do -- 646
				do -- 646
					local raw = row.authoritativeSources[i + 1] -- 647
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 647
						goto __continue105 -- 648
					end -- 648
					local item = raw -- 649
					authoritativeSources[#authoritativeSources + 1] = { -- 650
						tool = "search_dora_doc", -- 651
						query = takeUtf8Head( -- 652
							sanitizeUTF8(toStr(item.query)), -- 652
							300 -- 652
						), -- 652
						source = sanitizeUTF8(toStr(item.source)), -- 653
						result = item.result == "passed" and "passed" or "failed" -- 654
					} -- 654
				end -- 654
				::__continue105:: -- 654
				i = i + 1 -- 646
			end -- 646
		end -- 646
	end -- 646
	return {modifiedFiles = modifiedFiles, lastBuild = lastBuild, commands = commands, authoritativeSources = authoritativeSources} -- 658
end -- 658
function takeUtf8Head(text, maxChars) -- 661
	if maxChars <= 0 or text == "" then -- 661
		return "" -- 662
	end -- 662
	local nextPos = utf8.offset(text, maxChars + 1) -- 663
	if nextPos == nil then -- 663
		return text -- 664
	end -- 664
	return string.sub(text, 1, nextPos - 1) -- 665
end -- 665
function normalizeMemoryEntryEvidence(value) -- 668
	local evidence = {} -- 669
	if not __TS__ArrayIsArray(value) then -- 669
		return evidence -- 670
	end -- 670
	do -- 670
		local i = 0 -- 671
		while i < #value and #evidence < SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS do -- 671
			do -- 671
				local item = __TS__StringTrim(sanitizeUTF8(toStr(value[i + 1]))) -- 672
				if item == "" then -- 672
					goto __continue113 -- 673
				end -- 673
				if __TS__ArrayIndexOf(evidence, item) < 0 then -- 673
					evidence[#evidence + 1] = item -- 675
				end -- 675
			end -- 675
			::__continue113:: -- 675
			i = i + 1 -- 671
		end -- 671
	end -- 671
	return evidence -- 678
end -- 678
function decodeSubAgentMemoryEntry(value) -- 681
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 681
		return nil -- 682
	end -- 682
	local row = value -- 683
	local sourceSessionId = type(row.sourceSessionId) == "number" and row.sourceSessionId or 0 -- 684
	local sourceTaskId = type(row.sourceTaskId) == "number" and row.sourceTaskId or 0 -- 685
	local content = takeUtf8Head( -- 686
		__TS__StringTrim(sanitizeUTF8(toStr(row.content))), -- 686
		SUB_AGENT_MEMORY_ENTRY_MAX_CHARS -- 686
	) -- 686
	if sourceSessionId <= 0 or sourceTaskId <= 0 or content == "" then -- 686
		return nil -- 687
	end -- 687
	return { -- 688
		sourceSessionId = sourceSessionId, -- 689
		sourceTaskId = sourceTaskId, -- 690
		content = content, -- 691
		evidence = normalizeMemoryEntryEvidence(row.evidence), -- 692
		createdAt = __TS__StringTrim(sanitizeUTF8(toStr(row.createdAt))) -- 693
	} -- 693
end -- 693
function getTaskChangeSetSummary(taskId) -- 697
	local summary = Tools.summarizeTaskChangeSet(taskId) -- 698
	return summary.success and summary or nil -- 699
end -- 699
function summarizeHandoffResult(result) -- 702
	local candidates = {result.output, result.message, result.state, result.phase} -- 703
	do -- 703
		local i = 0 -- 704
		while i < #candidates do -- 704
			local text = __TS__StringTrim(sanitizeUTF8(toStr(candidates[i + 1]))) -- 705
			if text ~= "" then -- 705
				return takeUtf8Head(text, 600) -- 706
			end -- 706
			i = i + 1 -- 704
		end -- 704
	end -- 704
	local messages = result.messages -- 708
	if __TS__ArrayIsArray(messages) and #messages > 0 then -- 708
		local parts = {} -- 710
		do -- 710
			local i = 0 -- 711
			while i < #messages and #parts < 4 do -- 711
				do -- 711
					local row = messages[i + 1] -- 712
					if not row or type(row) ~= "table" then -- 712
						goto __continue126 -- 713
					end -- 713
					local item = row -- 714
					local ____sanitizeUTF8_33 = sanitizeUTF8 -- 715
					local ____toStr_32 = toStr -- 715
					local ____item_message_30 = item.message -- 715
					if ____item_message_30 == nil then -- 715
						____item_message_30 = item.error -- 715
					end -- 715
					local ____item_message_30_31 = ____item_message_30 -- 715
					if ____item_message_30_31 == nil then -- 715
						____item_message_30_31 = item.file -- 715
					end -- 715
					local text = __TS__StringTrim(____sanitizeUTF8_33(____toStr_32(____item_message_30_31))) -- 715
					if text ~= "" then -- 715
						parts[#parts + 1] = text -- 716
					end -- 716
				end -- 716
				::__continue126:: -- 716
				i = i + 1 -- 711
			end -- 711
		end -- 711
		if #parts > 0 then -- 711
			return takeUtf8Head( -- 718
				table.concat(parts, "; "), -- 718
				600 -- 718
			) -- 718
		end -- 718
	end -- 718
	return result.success == true and "tool result success=true" or "tool result success=false" -- 720
end -- 720
function getTaskHandoffEvidence(taskId, changeSet) -- 723
	local ____opt_34 = changeSet -- 723
	local evidence = { -- 724
		modifiedFiles = ____opt_34 and __TS__ArrayMap( -- 725
			changeSet and changeSet.files, -- 725
			function(____, item) return item.path end -- 725
		) or ({}), -- 725
		commands = {}, -- 726
		authoritativeSources = {} -- 727
	} -- 727
	local rows = queryRows(("SELECT tool, status, params_json, result_json FROM " .. TABLE_STEP) .. "\n\t\tWHERE task_id = ? AND tool IN (?, ?, ?) ORDER BY step ASC", {taskId, "build", "execute_command", "search_dora_doc"}) or ({}) -- 729
	do -- 729
		local i = 0 -- 734
		while i < #rows do -- 734
			local tool = toStr(rows[i + 1][1]) -- 735
			local status = toStr(rows[i + 1][2]) -- 736
			local params = decodeJsonObject(toStr(rows[i + 1][3])) or ({}) -- 737
			local result = decodeJsonObject(toStr(rows[i + 1][4])) or ({}) -- 738
			local passed = status == "DONE" and result.success == true -- 739
			if tool == "build" then -- 739
				evidence.lastBuild = { -- 741
					result = passed and "passed" or "failed", -- 742
					path = __TS__StringTrim(sanitizeUTF8(toStr(params.path))), -- 743
					evidence = summarizeHandoffResult(result) -- 744
				} -- 744
			elseif tool == "execute_command" and #evidence.commands < 8 then -- 744
				local mode = __TS__StringTrim(sanitizeUTF8(toStr(params.mode))) -- 747
				local command = mode == "git" and toStr(params.command) or toStr(params.code) -- 748
				local ____evidence_commands_38 = evidence.commands -- 748
				____evidence_commands_38[#____evidence_commands_38 + 1] = { -- 749
					mode = mode, -- 750
					command = takeUtf8Head( -- 751
						__TS__StringTrim(sanitizeUTF8(command)), -- 751
						600 -- 751
					), -- 751
					result = passed and "passed" or "failed", -- 752
					evidence = summarizeHandoffResult(result) -- 753
				} -- 753
			elseif tool == "search_dora_doc" and #evidence.authoritativeSources < 8 then -- 753
				local ____evidence_authoritativeSources_39 = evidence.authoritativeSources -- 753
				____evidence_authoritativeSources_39[#____evidence_authoritativeSources_39 + 1] = { -- 756
					tool = "search_dora_doc", -- 757
					query = takeUtf8Head( -- 758
						__TS__StringTrim(sanitizeUTF8(toStr(params.pattern))), -- 758
						300 -- 758
					), -- 758
					source = __TS__StringTrim(sanitizeUTF8(toStr(params.docType or "dora-api"))), -- 759
					result = passed and "passed" or "failed" -- 760
				} -- 760
			end -- 760
			i = i + 1 -- 734
		end -- 734
	end -- 734
	return evidence -- 764
end -- 764
function reconcileCompletionWithHandoffEvidence(completion, evidence) -- 767
	local lastBuild = evidence.lastBuild -- 771
	if not lastBuild or lastBuild.result ~= "failed" then -- 771
		return completion -- 772
	end -- 772
	local validation = __TS__ArraySlice(completion.validation) -- 773
	local foundBuild = false -- 774
	do -- 774
		local i = 0 -- 775
		while i < #validation do -- 775
			do -- 775
				if validation[i + 1].kind ~= "build" then -- 775
					goto __continue140 -- 776
				end -- 776
				foundBuild = true -- 777
				validation[i + 1] = {kind = "build", result = "failed", evidence = {lastBuild.evidence}} -- 778
			end -- 778
			::__continue140:: -- 778
			i = i + 1 -- 775
		end -- 775
	end -- 775
	if not foundBuild then -- 775
		validation[#validation + 1] = {kind = "build", result = "failed", evidence = {lastBuild.evidence}} -- 785
	end -- 785
	local knownIssues = __TS__ArraySlice(completion.knownIssues) -- 787
	local issue = (("Latest recorded build failed" .. (lastBuild.path ~= "" and " for " .. lastBuild.path or "")) .. ": ") .. lastBuild.evidence -- 788
	if __TS__ArrayIndexOf(knownIssues, issue) < 0 then -- 788
		knownIssues[#knownIssues + 1] = issue -- 789
	end -- 789
	return __TS__ObjectAssign({}, completion, {outcome = completion.outcome == "completed" and "partial" or completion.outcome, validation = validation, knownIssues = knownIssues}) -- 790
end -- 790
function isValidProjectRoot(path) -- 798
	return path ~= "" and Content:isAbsolutePath(path) and Content:exist(path) and Content:isdir(path) -- 799
end -- 799
function readForkInfo(projectRoot, memoryScope) -- 802
	local path = Path(projectRoot, ".agent", memoryScope, "FORK.json") -- 803
	if not Content:exist(path) then -- 803
		return nil -- 804
	end -- 804
	local value = safeJsonDecode(Content:load(path)) -- 805
	if not value or type(value) ~= "table" then -- 805
		return nil -- 806
	end -- 806
	local record = value -- 807
	if type(record.sourceSessionId) ~= "number" or type(record.sourceMessageId) ~= "number" or type(record.sourceTitle) ~= "string" or type(record.sourceMessagePreview) ~= "string" or record.sourceMessageRole ~= "user" and record.sourceMessageRole ~= "assistant" or type(record.createdAt) ~= "number" or record.contextFormat ~= "visible-transcript-v1" then -- 807
		return nil -- 811
	end -- 811
	return record -- 812
end -- 812
function rowToSession(row) -- 815
	return { -- 816
		id = row[1], -- 817
		fork = readForkInfo( -- 818
			toStr(row[2]), -- 818
			toStr(row[7]) ~= "" and toStr(row[7]) or "main" -- 818
		), -- 818
		projectRoot = toStr(row[2]), -- 819
		title = toStr(row[3]), -- 820
		kind = toStr(row[4]) == "sub" and "sub" or "main", -- 821
		rootSessionId = type(row[5]) == "number" and row[5] > 0 and row[5] or row[1], -- 822
		parentSessionId = type(row[6]) == "number" and row[6] > 0 and row[6] or nil, -- 823
		memoryScope = toStr(row[7]) ~= "" and toStr(row[7]) or "main", -- 824
		status = toStr(row[8]), -- 825
		currentTaskId = type(row[9]) == "number" and row[9] > 0 and row[9] or nil, -- 826
		currentTaskStatus = toStr(row[10]), -- 827
		currentTaskFinalizing = type(row[9]) == "number" and row[9] > 0 and finalizingSubSessionTaskIds[row[9]] == true, -- 828
		createdAt = row[11], -- 829
		updatedAt = row[12], -- 830
		metrics = decodeSessionMetrics(toStr(row[13])), -- 831
		workMode = toStr(row[14]) == "plan" and "plan" or "code" -- 832
	} -- 832
end -- 832
function rowToMessage(row) -- 836
	local message = { -- 837
		id = row[1], -- 838
		sessionId = row[2], -- 839
		taskId = type(row[3]) == "number" and row[3] > 0 and row[3] or nil, -- 840
		role = toStr(row[4]), -- 841
		content = toStr(row[5]), -- 842
		createdAt = row[7], -- 843
		updatedAt = row[8] -- 844
	} -- 844
	local displayContent = toStr(row[6]) -- 846
	if displayContent ~= "" then -- 846
		message.displayContent = displayContent -- 847
	end -- 847
	local receipt = queryOne("SELECT delivery,delivered_step FROM agent.AgentSessionInput WHERE message_id=? AND status='delivered'", {message.id}) -- 848
	if (receipt and receipt[1]) == "steer" then -- 848
		message.inputKind = "steer" -- 849
		message.afterStep = type(receipt[2]) == "number" and receipt[2] or 0 -- 849
	end -- 849
	return message -- 850
end -- 850
function rowToStep(row) -- 853
	return { -- 854
		id = row[1], -- 855
		sessionId = row[2], -- 856
		taskId = row[3], -- 857
		step = row[4], -- 858
		tool = toStr(row[5]), -- 859
		status = toStr(row[6]), -- 860
		reason = toStr(row[7]), -- 861
		reasoningContent = toStr(row[8]), -- 862
		params = decodeJsonObject(toStr(row[9])), -- 863
		result = decodeJsonObject(toStr(row[10])), -- 864
		checkpointId = type(row[11]) == "number" and row[11] > 0 and row[11] or nil, -- 865
		checkpointSeq = type(row[12]) == "number" and row[12] > 0 and row[12] or nil, -- 866
		files = decodeJsonFiles(toStr(row[13])), -- 867
		createdAt = row[14], -- 868
		updatedAt = row[15] -- 869
	} -- 869
end -- 869
function getQuestionnairePath(session) -- 873
	local dir = session.memoryScope == "main" and QUESTIONNAIRE_DIR or (".agent/" .. session.memoryScope) .. "/questionnaire" -- 874
	return Path(session.projectRoot, dir, PENDING_QUESTIONNAIRE_FILE) -- 875
end -- 875
function decodeQuestionnaireFile(text) -- 878
	local value = decodeJsonObject(text) -- 879
	if not value then -- 879
		return nil -- 880
	end -- 880
	local schema = value.schema -- 881
	local id = type(value.id) == "number" and value.id or 0 -- 882
	local sessionId = type(value.sessionId) == "number" and value.sessionId or 0 -- 883
	local taskId = type(value.taskId) == "number" and value.taskId or 0 -- 884
	local step = type(value.step) == "number" and value.step or 0 -- 885
	local createdAt = type(value.createdAt) == "number" and value.createdAt or 0 -- 886
	if id <= 0 or sessionId <= 0 or taskId <= 0 or step <= 0 or createdAt <= 0 or not schema or not __TS__ArrayIsArray(schema.questions) then -- 886
		return nil -- 888
	end -- 888
	return { -- 890
		id = id, -- 890
		sessionId = sessionId, -- 890
		taskId = taskId, -- 890
		step = step, -- 890
		status = "PENDING", -- 890
		schema = schema, -- 890
		createdAt = createdAt -- 890
	} -- 890
end -- 890
function getPendingQuestionnaire(sessionId) -- 893
	local session = getSessionItem(sessionId) -- 894
	if not session or session.kind ~= "main" then -- 894
		return nil -- 895
	end -- 895
	local path = getQuestionnairePath(session) -- 896
	if not Content:exist(path) then -- 896
		return nil -- 897
	end -- 897
	local questionnaire = decodeQuestionnaireFile(sanitizeUTF8(Content:load(path))) -- 898
	return (questionnaire and questionnaire.sessionId) == sessionId and questionnaire or nil -- 899
end -- 899
function restorePendingQuestionnaireState(session) -- 902
	local questionnaire = getPendingQuestionnaire(session.id) -- 903
	if not questionnaire then -- 903
		return {session = session} -- 904
	end -- 904
	if session.workMode ~= "plan" or session.status ~= "WAITING_USER" or session.currentTaskId ~= questionnaire.taskId or session.currentTaskStatus ~= "WAITING_USER" then -- 904
		local t = now() -- 911
		DB:exec(("UPDATE " .. TABLE_SESSION) .. "\n\t\t\tSET work_mode = 'plan', status = 'WAITING_USER', current_task_id = ?, current_task_status = 'WAITING_USER', updated_at = ?\n\t\t\tWHERE id = ?", {questionnaire.taskId, t, session.id}) -- 912
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 918
		local restored = getSessionItem(session.id) -- 919
		if restored then -- 919
			session = restored -- 920
		end -- 920
	end -- 920
	return {session = session, questionnaire = questionnaire} -- 922
end -- 922
function savePendingQuestionnaire(session, questionnaire) -- 925
	local dir = Path:getPath(getQuestionnairePath(session)) -- 926
	if not Content:exist(dir) and not Content:mkdir(dir) then -- 926
		return false -- 927
	end -- 927
	local path = getQuestionnairePath(session) -- 928
	local tempPath = path .. ".tmp" -- 929
	local backupPath = path .. ".bak" -- 930
	Content:remove(tempPath) -- 931
	Content:remove(backupPath) -- 932
	if not Content:save( -- 932
		tempPath, -- 933
		encodeJson(questionnaire) -- 933
	) then -- 933
		return false -- 933
	end -- 933
	local hadOriginal = Content:exist(path) -- 934
	if hadOriginal and not Content:move(path, backupPath) then -- 934
		Content:remove(tempPath) -- 936
		return false -- 937
	end -- 937
	if Content:move(tempPath, path) then -- 937
		Content:remove(backupPath) -- 940
		Tools.sendWebIDEFileUpdate( -- 941
			path, -- 941
			true, -- 941
			encodeJson(questionnaire) -- 941
		) -- 941
		return true -- 942
	end -- 942
	Content:remove(tempPath) -- 944
	if hadOriginal and Content:exist(backupPath) then -- 944
		Content:move(backupPath, path) -- 946
	end -- 946
	return false -- 948
end -- 948
function removePendingQuestionnaire(session) -- 951
	local path = getQuestionnairePath(session) -- 952
	if not Content:exist(path) then -- 952
		return true -- 953
	end -- 953
	local questionnaire = decodeQuestionnaireFile(sanitizeUTF8(Content:load(path))) -- 954
	if questionnaire and questionnaire.sessionId ~= session.id then -- 954
		return false -- 955
	end -- 955
	if not Content:remove(path) then -- 955
		return false -- 956
	end -- 956
	Tools.sendWebIDEFileUpdate(path, false, "") -- 957
	return true -- 958
end -- 958
function publishQuestionnaire(request) -- 961
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 961
		local session = getSessionItem(request.sessionId) -- 967
		if not session or session.kind ~= "main" then -- 967
			return ____awaiter_resolve(nil, {success = false, message = "main session not found"}) -- 967
		end -- 967
		local pendingPath = getQuestionnairePath(session) -- 969
		if Content:exist(pendingPath) then -- 969
			return ____awaiter_resolve(nil, {success = false, message = "session already has a pending questionnaire"}) -- 969
		end -- 969
		local questionnaire = { -- 971
			id = request.taskId, -- 972
			sessionId = request.sessionId, -- 973
			taskId = request.taskId, -- 974
			step = request.step, -- 975
			status = "PENDING", -- 976
			schema = request.schema, -- 977
			createdAt = now() -- 978
		} -- 978
		if not savePendingQuestionnaire(session, questionnaire) then -- 978
			return ____awaiter_resolve(nil, {success = false, message = "failed to publish questionnaire file"}) -- 978
		end -- 978
		return ____awaiter_resolve(nil, {success = true, questionnaireId = questionnaire.id}) -- 978
	end) -- 978
end -- 978
function getMessageItem(messageId) -- 986
	local row = queryOne(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n\t\tFROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE id = ?", {messageId}) -- 987
	return row and rowToMessage(row) or nil -- 993
end -- 993
function getStepItem(sessionId, taskId, step) -- 996
	local row = queryOne(("SELECT id, session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at\n\t\tFROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND step = ?", {sessionId, taskId, step}) -- 997
	return row and rowToStep(row) or nil -- 1003
end -- 1003
function deleteMessageSteps(sessionId, taskId) -- 1006
	local rows = queryRows(("SELECT id FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND tool = ?", {sessionId, taskId, "message"}) or ({}) -- 1007
	local ids = {} -- 1012
	do -- 1012
		local i = 0 -- 1013
		while i < #rows do -- 1013
			local row = rows[i + 1] -- 1014
			if type(row[1]) == "number" then -- 1014
				ids[#ids + 1] = row[1] -- 1016
			end -- 1016
			i = i + 1 -- 1013
		end -- 1013
	end -- 1013
	if #ids > 0 then -- 1013
		DB:exec(("DELETE FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND task_id = ? AND tool = ?", {sessionId, taskId, "message"}) -- 1020
	end -- 1020
	return ids -- 1026
end -- 1026
function normalizeDisabledAgentTools(value) -- 1029
	if not __TS__ArrayIsArray(value) then -- 1029
		return {} -- 1030
	end -- 1030
	local tools = {} -- 1031
	do -- 1031
		local i = 0 -- 1032
		while i < #value do -- 1032
			do -- 1032
				local name = value[i + 1] -- 1033
				if name == "edit_file" and __TS__ArrayIndexOf(tools, "write_file") < 0 then -- 1033
					tools[#tools + 1] = "write_file" -- 1034
				end -- 1034
				if name == "delete_file" then -- 1034
					name = "edit_file" -- 1035
				end -- 1035
				if name == "glob_files" then -- 1035
					name = "grep_files" -- 1036
				end -- 1036
				if name == "spawn_sub_agent" or name == "list_sub_agents" then -- 1036
					name = "spawn_agent" -- 1037
				end -- 1037
				if type(name) ~= "string" or not AgentToolRegistry.isKnownToolName(name) then -- 1037
					goto __continue189 -- 1038
				end -- 1038
				if __TS__ArrayIndexOf(tools, name) < 0 then -- 1038
					tools[#tools + 1] = name -- 1039
				end -- 1039
			end -- 1039
			::__continue189:: -- 1039
			i = i + 1 -- 1032
		end -- 1032
	end -- 1032
	return tools -- 1041
end -- 1041
function normalizeWorkMode(value, fallback) -- 1044
	if fallback == nil then -- 1044
		fallback = "code" -- 1044
	end -- 1044
	return value == "plan" and "plan" or (value == "code" and "code" or fallback) -- 1045
end -- 1045
function getSessionRow(sessionId) -- 1048
	return queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE id = ?", {sessionId}) -- 1049
end -- 1049
function getPendingSessionInputs(sessionId) -- 1057
	return __TS__ArrayMap( -- 1060
		__TS__ArrayFilter( -- 1060
			InputInbox.listInputs(sessionId), -- 1060
			function(____, item) return item.status ~= "delivering" end -- 1060
		), -- 1060
		function(____, item) return { -- 1061
			id = item.id, -- 1061
			content = item.content, -- 1061
			delivery = item.delivery, -- 1061
			held = item.held, -- 1061
			status = item.status -- 1061
		} end -- 1061
	) -- 1061
end -- 1061
function getSessionItem(sessionId) -- 1064
	local row = getSessionRow(sessionId) -- 1065
	if not row then -- 1065
		return nil -- 1066
	end -- 1066
	local session = rowToSession(row) -- 1067
	session.pendingInputs = getPendingSessionInputs(session.id) -- 1068
	return session -- 1069
end -- 1069
function getLatestMainSessionByProjectRoot(projectRoot) -- 1078
	if not isValidProjectRoot(projectRoot) then -- 1078
		return nil -- 1079
	end -- 1079
	local row = queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main'\n\t\tORDER BY updated_at DESC, id DESC\n\t\tLIMIT 1", {projectRoot}) -- 1080
	if not row then -- 1080
		return nil -- 1088
	end -- 1088
	local session = rowToSession(row) -- 1089
	session.pendingInputs = getPendingSessionInputs(session.id) -- 1090
	return session -- 1091
end -- 1091
function countRunningSubSessions(rootSessionId) -- 1094
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE root_session_id = ? AND kind = 'sub'\n\t\tORDER BY id ASC", {rootSessionId}) or ({}) -- 1095
	local count = 0 -- 1102
	do -- 1102
		local i = 0 -- 1103
		while i < #rows do -- 1103
			local session = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 1104
			if session.currentTaskStatus == "RUNNING" then -- 1104
				count = count + 1 -- 1106
			end -- 1106
			i = i + 1 -- 1103
		end -- 1103
	end -- 1103
	return count -- 1109
end -- 1109
function deleteSessionRecords(sessionId, preserveArtifacts, recursiveTaskCleanup) -- 1112
	if preserveArtifacts == nil then -- 1112
		preserveArtifacts = false -- 1112
	end -- 1112
	if recursiveTaskCleanup == nil then -- 1112
		recursiveTaskCleanup = true -- 1112
	end -- 1112
	for ____, input in ipairs(InputInbox.listInputs(sessionId, true)) do -- 1113
		__TS__Delete(followup.configs, input.id) -- 1113
	end -- 1113
	__TS__Delete(followup.bindings, sessionId) -- 1114
	__TS__Delete(followup.recovered, sessionId) -- 1115
	streamUpdates:clear(sessionId) -- 1116
	local session = getSessionItem(sessionId) -- 1117
	local taskRows = queryRows(((((("SELECT current_task_id FROM " .. TABLE_SESSION) .. " WHERE id = ? AND current_task_id > 0\n\t\tUNION\n\t\tSELECT task_id FROM ") .. TABLE_STEP) .. " WHERE session_id = ? AND task_id > 0\n\t\tUNION\n\t\tSELECT task_id FROM ") .. TABLE_MESSAGE) .. " WHERE session_id = ? AND task_id > 0", {sessionId, sessionId, sessionId}) or ({}) -- 1118
	local taskIds = {} -- 1126
	do -- 1126
		local i = 0 -- 1127
		while i < #taskRows do -- 1127
			local taskId = type(taskRows[i + 1][1]) == "number" and taskRows[i + 1][1] or 0 -- 1128
			if taskId > 0 and __TS__ArrayIndexOf(taskIds, taskId) < 0 then -- 1128
				taskIds[#taskIds + 1] = taskId -- 1130
				local stopToken = activeStopTokens[taskId] -- 1131
				if stopToken ~= nil then -- 1131
					stopToken.stopped = true -- 1133
					stopToken.reason = "session deleted" -- 1134
				end -- 1134
			end -- 1134
			i = i + 1 -- 1127
		end -- 1127
	end -- 1127
	local children = queryRows( -- 1139
		("SELECT id FROM " .. TABLE_SESSION) .. " WHERE parent_session_id = ? AND kind = 'sub' AND root_session_id = ?", -- 1139
		{ -- 1139
			sessionId, -- 1139
			session and getSessionRootId(session) or sessionId -- 1139
		} -- 1139
	) or ({}) -- 1139
	do -- 1139
		local i = 0 -- 1140
		while i < #children do -- 1140
			local row = children[i + 1] -- 1141
			if type(row[1]) == "number" and row[1] > 0 then -- 1141
				if not deleteSessionRecords(row[1], preserveArtifacts, recursiveTaskCleanup) then -- 1141
					return false -- 1143
				end -- 1143
			end -- 1143
			i = i + 1 -- 1140
		end -- 1140
	end -- 1140
	if not DB:transaction({{"DELETE FROM agent.AgentSessionInput WHERE session_id=?", {{sessionId}}}, {("DELETE FROM " .. TABLE_STEP) .. " WHERE session_id = ?", {{sessionId}}}, {("DELETE FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ?", {{sessionId}}}, {("DELETE FROM " .. TABLE_SESSION) .. " WHERE id = ?", {{sessionId}}}}) then -- 1140
		return false -- 1151
	end -- 1151
	if session and session.kind == "main" then -- 1151
		removePendingQuestionnaire(session) -- 1153
	end -- 1153
	if not preserveArtifacts and session and session.kind == "sub" and session.memoryScope ~= "" then -- 1153
		if Content:remove(Path(session.projectRoot, ".agent", session.memoryScope)) then -- 1153
			Tools.sendWebIDERefreshTree() -- 1157
		end -- 1157
	end -- 1157
	do -- 1157
		local i = 0 -- 1160
		while i < #taskIds do -- 1160
			cleanupTaskHeavyData(taskIds[i + 1], recursiveTaskCleanup) -- 1161
			i = i + 1 -- 1160
		end -- 1160
	end -- 1160
	return true -- 1163
end -- 1163
function getSessionRootId(session) -- 1166
	return session.rootSessionId > 0 and session.rootSessionId or session.id -- 1167
end -- 1167
function getRootSessionItem(sessionId) -- 1170
	local session = getSessionItem(sessionId) -- 1171
	if not session then -- 1171
		return nil -- 1172
	end -- 1172
	return getSessionItem(getSessionRootId(session)) or session -- 1173
end -- 1173
function listRelatedSessions(sessionId) -- 1176
	local root = getRootSessionItem(sessionId) -- 1177
	if not root then -- 1177
		return {} -- 1178
	end -- 1178
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE id = ? OR root_session_id = ?\n\t\tORDER BY\n\t\t\tCASE kind WHEN 'main' THEN 0 ELSE 1 END ASC,\n\t\t\tid ASC", {root.id, root.id}) or ({}) -- 1179
	return __TS__ArrayMap( -- 1188
		rows, -- 1188
		function(____, row) return normalizeSessionRuntimeState(rowToSession(row)) end -- 1188
	) -- 1188
end -- 1188
function getSessionSpawnInfo(session) -- 1191
	local info = readSpawnInfo(session.projectRoot, session.memoryScope) -- 1192
	if not info then -- 1192
		return nil -- 1193
	end -- 1193
	local ____temp_47 = type(info.sessionId) == "number" and info.sessionId or nil -- 1195
	local ____temp_48 = type(info.rootSessionId) == "number" and info.rootSessionId or nil -- 1196
	local ____temp_49 = type(info.parentSessionId) == "number" and info.parentSessionId or nil -- 1197
	local ____temp_50 = type(info.title) == "string" and sanitizeUTF8(info.title) or nil -- 1198
	local ____temp_51 = type(info.prompt) == "string" and sanitizeUTF8(info.prompt) or "" -- 1199
	local ____temp_52 = type(info.goal) == "string" and sanitizeUTF8(info.goal) or "" -- 1200
	local ____temp_53 = type(info.expectedOutput) == "string" and sanitizeUTF8(info.expectedOutput) or nil -- 1201
	local ____temp_54 = __TS__ArrayIsArray(info.filesHint) and __TS__ArrayMap( -- 1202
		__TS__ArrayFilter( -- 1203
			info.filesHint, -- 1203
			function(____, item) return type(item) == "string" end -- 1203
		), -- 1203
		function(____, item) return sanitizeUTF8(item) end -- 1203
	) or nil -- 1203
	local ____temp_55 = sanitizeUTF8(toStr(info.status)) == "FAILED" and "FAILED" or (sanitizeUTF8(toStr(info.status)) == "STOPPED" and "STOPPED" or (sanitizeUTF8(toStr(info.status)) == "DONE" and "DONE" or (sanitizeUTF8(toStr(info.status)) == "RUNNING" and "RUNNING" or nil))) -- 1205
	local ____temp_45 -- 1208
	if info.success == true then -- 1208
		____temp_45 = true -- 1208
	else -- 1208
		local ____temp_44 -- 1208
		if info.success == false then -- 1208
			____temp_44 = false -- 1208
		else -- 1208
			____temp_44 = nil -- 1208
		end -- 1208
		____temp_45 = ____temp_44 -- 1208
	end -- 1208
	local ____temp_46 -- 1209
	if info.cleared == true then -- 1209
		____temp_46 = true -- 1209
	else -- 1209
		____temp_46 = nil -- 1209
	end -- 1209
	return { -- 1194
		sessionId = ____temp_47, -- 1195
		rootSessionId = ____temp_48, -- 1196
		parentSessionId = ____temp_49, -- 1197
		title = ____temp_50, -- 1198
		prompt = ____temp_51, -- 1199
		goal = ____temp_52, -- 1200
		expectedOutput = ____temp_53, -- 1201
		filesHint = ____temp_54, -- 1202
		status = ____temp_55, -- 1205
		success = ____temp_45, -- 1208
		cleared = ____temp_46, -- 1209
		resultFilePath = type(info.resultFilePath) == "string" and sanitizeUTF8(info.resultFilePath) or nil, -- 1210
		artifactDir = type(info.artifactDir) == "string" and sanitizeUTF8(info.artifactDir) or nil, -- 1211
		sourceTaskId = type(info.sourceTaskId) == "number" and info.sourceTaskId or nil, -- 1212
		changeSet = decodeChangeSetSummary(info.changeSet), -- 1213
		handoffEvidence = decodeHandoffEvidence(info.handoffEvidence), -- 1214
		memoryEntry = decodeSubAgentMemoryEntry(info.memoryEntry), -- 1215
		memoryEntryError = type(info.memoryEntryError) == "string" and sanitizeUTF8(info.memoryEntryError) or nil, -- 1216
		completion = info.completion and not __TS__ArrayIsArray(info.completion) and type(info.completion) == "table" and normalizeAgentCompletionReport(info.completion) or nil, -- 1217
		createdAt = type(info.createdAt) == "string" and sanitizeUTF8(info.createdAt) or nil, -- 1220
		finishedAt = type(info.finishedAt) == "string" and sanitizeUTF8(info.finishedAt) or nil, -- 1221
		createdAtTs = type(info.createdAtTs) == "number" and info.createdAtTs or nil, -- 1222
		finishedAtTs = type(info.finishedAtTs) == "number" and info.finishedAtTs or nil -- 1223
	} -- 1223
end -- 1223
function ensureDirRecursive(dir) -- 1240
	if dir == "" then -- 1240
		return false -- 1241
	end -- 1241
	if Content:exist(dir) then -- 1241
		return Content:isdir(dir) -- 1242
	end -- 1242
	local parent = Path:getPath(dir) -- 1243
	if parent ~= "" and parent ~= dir and not Content:exist(parent) then -- 1243
		if not ensureDirRecursive(parent) then -- 1243
			return false -- 1246
		end -- 1246
	end -- 1246
	return Content:mkdir(dir) -- 1249
end -- 1249
function writeSpawnInfo(projectRoot, memoryScope, value) -- 1252
	local dir = Path(projectRoot, ".agent", memoryScope) -- 1253
	if not Content:exist(dir) then -- 1253
		ensureDirRecursive(dir) -- 1255
	end -- 1255
	local path = Path(dir, SPAWN_INFO_FILE) -- 1257
	local text = safeJsonEncode(value) -- 1258
	if not text then -- 1258
		return false -- 1259
	end -- 1259
	local content = text .. "\n" -- 1260
	if not Content:save(path, content) then -- 1260
		return false -- 1262
	end -- 1262
	Tools.sendWebIDEFileUpdate(path, true, content) -- 1264
	return true -- 1265
end -- 1265
function readSpawnInfo(projectRoot, memoryScope) -- 1268
	local path = Path(projectRoot, ".agent", memoryScope, SPAWN_INFO_FILE) -- 1269
	if not Content:exist(path) then -- 1269
		return nil -- 1270
	end -- 1270
	local text = Content:load(path) -- 1271
	if type(text) ~= "string" or __TS__StringTrim(text) == "" then -- 1271
		return nil -- 1272
	end -- 1272
	local value = safeJsonDecode(text) -- 1273
	if value and not __TS__ArrayIsArray(value) and type(value) == "table" then -- 1273
		return value -- 1275
	end -- 1275
	return nil -- 1277
end -- 1277
function getArtifactRelativeDir(memoryScope) -- 1280
	return Path(".agent", memoryScope) -- 1281
end -- 1281
function getArtifactDir(projectRoot, memoryScope) -- 1284
	return Path( -- 1285
		projectRoot, -- 1285
		getArtifactRelativeDir(memoryScope) -- 1285
	) -- 1285
end -- 1285
function readSubAgentResultSummary(projectRoot, resultFilePath) -- 1288
	if resultFilePath == "" then -- 1288
		return "" -- 1289
	end -- 1289
	local path = Path(projectRoot, resultFilePath) -- 1290
	if not Content:exist(path) then -- 1290
		return "" -- 1291
	end -- 1291
	local text = sanitizeUTF8(Content:load(path)) -- 1292
	if __TS__StringTrim(text) == "" then -- 1292
		return "" -- 1293
	end -- 1293
	local marker = "\n## Summary\n" -- 1294
	local start = string.find(text, marker, 1, true) -- 1295
	if start ~= nil then -- 1295
		return __TS__StringTrim(string.sub(text, start + #marker)) -- 1297
	end -- 1297
	return __TS__StringTrim(text) -- 1299
end -- 1299
function buildStructuredSubAgentMemoryEntry(record) -- 1302
	local hasPassedValidation = false -- 1303
	do -- 1303
		local i = 0 -- 1304
		while i < #record.completion.validation do -- 1304
			local result = record.completion.validation[i + 1].result -- 1305
			if result == "failed" then -- 1305
				return nil -- 1310
			end -- 1310
			if result == "passed" then -- 1310
				hasPassedValidation = true -- 1312
			end -- 1312
			i = i + 1 -- 1304
		end -- 1304
	end -- 1304
	if not hasPassedValidation then -- 1304
		return nil -- 1315
	end -- 1315
	local candidates = record.completion.learningCandidates -- 1316
	local claims = {} -- 1317
	local evidence = {} -- 1318
	do -- 1318
		local i = 0 -- 1319
		while i < #candidates do -- 1319
			do -- 1319
				local candidate = candidates[i + 1] -- 1320
				if candidate.confidence ~= "observed" or #candidate.evidence == 0 then -- 1320
					goto __continue271 -- 1321
				end -- 1321
				claims[#claims + 1] = (("[" .. candidate.scope) .. "] ") .. candidate.claim -- 1322
				do -- 1322
					local j = 0 -- 1323
					while j < #candidate.evidence and #evidence < SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS do -- 1323
						local item = candidate.evidence[j + 1] -- 1324
						if __TS__ArrayIndexOf(evidence, item) < 0 then -- 1324
							evidence[#evidence + 1] = item -- 1325
						end -- 1325
						j = j + 1 -- 1323
					end -- 1323
				end -- 1323
			end -- 1323
			::__continue271:: -- 1323
			i = i + 1 -- 1319
		end -- 1319
	end -- 1319
	local content = takeUtf8Head( -- 1328
		table.concat(claims, "\n"), -- 1328
		SUB_AGENT_MEMORY_ENTRY_MAX_CHARS -- 1328
	) -- 1328
	if content == "" then -- 1328
		return nil -- 1329
	end -- 1329
	return { -- 1330
		sourceSessionId = record.sessionId, -- 1331
		sourceTaskId = record.sourceTaskId, -- 1332
		content = content, -- 1333
		evidence = evidence, -- 1334
		createdAt = record.finishedAt -- 1335
	} -- 1335
end -- 1335
function containsNormalizedText(text, query) -- 1339
	local normalizedText = string.lower(sanitizeUTF8(text or "")) -- 1340
	local normalizedQuery = string.lower(sanitizeUTF8(query or "")) -- 1341
	if normalizedQuery == "" then -- 1341
		return true -- 1342
	end -- 1342
	return ({string.find(normalizedText, normalizedQuery, 1, true)}) ~= nil -- 1343
end -- 1343
function getSubAgentDisplayKey(item) -- 1346
	local goal = string.lower(__TS__StringTrim(sanitizeUTF8(item.goal or ""))) -- 1352
	local title = string.lower(__TS__StringTrim(sanitizeUTF8(item.title or ""))) -- 1353
	local label = goal ~= "" and goal or title -- 1354
	return (((tostring(item.rootSessionId) .. ":") .. tostring(item.parentSessionId or 0)) .. ":") .. label -- 1355
end -- 1355
function writeSubAgentResultFile(session, record, resultText) -- 1358
	local dir = getArtifactDir(session.projectRoot, session.memoryScope) -- 1359
	if not Content:exist(dir) then -- 1359
		ensureDirRecursive(dir) -- 1361
	end -- 1361
	local ____array_64 = __TS__SparseArrayNew( -- 1361
		"# " .. (record.title ~= "" and record.title or "Sub Agent " .. tostring(record.sessionId)), -- 1364
		"- Status: " .. record.status, -- 1365
		"- Success: " .. (record.success and "true" or "false"), -- 1366
		"- Outcome: " .. record.completion.outcome, -- 1367
		"- Session ID: " .. tostring(record.sessionId), -- 1368
		"- Source Task ID: " .. tostring(record.sourceTaskId), -- 1369
		"- Goal: " .. record.goal, -- 1370
		table.unpack(record.expectedOutput and record.expectedOutput ~= "" and ({"- Expected Output: " .. record.expectedOutput}) or ({})) -- 1371
	) -- 1371
	__TS__SparseArrayPush( -- 1371
		____array_64, -- 1371
		table.unpack(record.filesHint and #record.filesHint > 0 and ({"- Files Hint: " .. table.concat(record.filesHint, ", ")}) or ({})) -- 1372
	) -- 1372
	__TS__SparseArrayPush( -- 1372
		____array_64, -- 1372
		"- Finished At: " .. record.finishedAt, -- 1373
		"", -- 1374
		"## Validation", -- 1375
		table.unpack(#record.completion.validation > 0 and __TS__ArrayMap( -- 1376
			record.completion.validation, -- 1377
			function(____, item) return ((("- " .. item.kind) .. ": ") .. item.result) .. (#item.evidence > 0 and (" (" .. table.concat(item.evidence, "; ")) .. ")" or "") end -- 1377
		) or ({"- Not reported"})) -- 1377
	) -- 1377
	__TS__SparseArrayPush(____array_64, "", "## Recorded Evidence") -- 1377
	local ____opt_56 = record.handoffEvidence -- 1377
	__TS__SparseArrayPush( -- 1377
		____array_64, -- 1377
		table.unpack(____opt_56 and #____opt_56.modifiedFiles and __TS__ArrayMap( -- 1381
			record.handoffEvidence.modifiedFiles, -- 1382
			function(____, item) return "- modified: " .. item end -- 1382
		) or ({"- modified: none recorded"})) -- 1382
	) -- 1382
	local ____opt_58 = record.handoffEvidence -- 1382
	__TS__SparseArrayPush( -- 1382
		____array_64, -- 1382
		table.unpack(____opt_58 and ____opt_58.lastBuild and ({((((("- last build: " .. record.handoffEvidence.lastBuild.result) .. " path=") .. (record.handoffEvidence.lastBuild.path ~= "" and record.handoffEvidence.lastBuild.path or ".")) .. " (") .. record.handoffEvidence.lastBuild.evidence) .. ")"}) or ({"- last build: not run"})) -- 1384
	) -- 1384
	local ____opt_60 = record.handoffEvidence -- 1384
	__TS__SparseArrayPush( -- 1384
		____array_64, -- 1384
		table.unpack(__TS__ArrayMap( -- 1387
			____opt_60 and ____opt_60.commands or ({}), -- 1387
			function(____, item) return ((((((("- command: " .. item.result) .. " mode=") .. item.mode) .. " ") .. item.command) .. " (") .. item.evidence) .. ")" end -- 1387
		)) -- 1387
	) -- 1387
	local ____opt_62 = record.handoffEvidence -- 1387
	__TS__SparseArrayPush( -- 1387
		____array_64, -- 1387
		table.unpack(__TS__ArrayMap( -- 1388
			____opt_62 and ____opt_62.authoritativeSources or ({}), -- 1388
			function(____, item) return (((("- authoritative source: " .. item.result) .. " ") .. item.source) .. " query=") .. item.query end -- 1388
		)) -- 1388
	) -- 1388
	__TS__SparseArrayPush( -- 1388
		____array_64, -- 1388
		"", -- 1389
		"## Known Issues", -- 1390
		table.unpack(#record.completion.knownIssues > 0 and __TS__ArrayMap( -- 1391
			record.completion.knownIssues, -- 1391
			function(____, item) return "- " .. item end -- 1391
		) or ({"- None reported"})) -- 1391
	) -- 1391
	__TS__SparseArrayPush( -- 1391
		____array_64, -- 1391
		"", -- 1392
		"## Assumptions", -- 1393
		table.unpack(#record.completion.assumptions > 0 and __TS__ArrayMap( -- 1394
			record.completion.assumptions, -- 1394
			function(____, item) return "- " .. item end -- 1394
		) or ({"- None reported"})) -- 1394
	) -- 1394
	__TS__SparseArrayPush(____array_64, "", "## Summary", resultText ~= "" and resultText or "(empty)") -- 1394
	local lines = {__TS__SparseArraySpread(____array_64)} -- 1363
	local path = Path(session.projectRoot, record.resultFilePath) -- 1399
	local content = table.concat(lines, "\n") .. "\n" -- 1400
	if not Content:save(path, content) then -- 1400
		return false -- 1402
	end -- 1402
	Tools.sendWebIDEFileUpdate(path, true, content) -- 1404
	return true -- 1405
end -- 1405
function listSubAgentResultRecords(projectRoot, rootSessionId) -- 1408
	local dir = Path(projectRoot, ".agent", "subagents") -- 1409
	if not Content:exist(dir) or not Content:isdir(dir) then -- 1409
		return {} -- 1410
	end -- 1410
	local items = {} -- 1411
	for ____, rawPath in ipairs(Content:getDirs(dir)) do -- 1412
		do -- 1412
			local path = Content:isAbsolutePath(rawPath) and rawPath or Path(dir, rawPath) -- 1413
			if not Content:exist(path) or not Content:isdir(path) then -- 1413
				goto __continue291 -- 1414
			end -- 1414
			local info = readSpawnInfo( -- 1415
				projectRoot, -- 1415
				Path( -- 1415
					"subagents", -- 1415
					Path:getFilename(path) -- 1415
				) -- 1415
			) -- 1415
			if not info then -- 1415
				goto __continue291 -- 1416
			end -- 1416
			local sessionId = tonumber(info.sessionId) -- 1417
			local infoRootSessionId = tonumber(info.rootSessionId) -- 1418
			local sourceTaskId = tonumber(info.sourceTaskId) -- 1419
			local status = sanitizeUTF8(toStr(info.status)) -- 1420
			if not (sessionId and sessionId > 0) or not (infoRootSessionId and infoRootSessionId > 0) or infoRootSessionId ~= rootSessionId then -- 1420
				goto __continue291 -- 1421
			end -- 1421
			if status ~= "DONE" and status ~= "FAILED" and status ~= "STOPPED" then -- 1421
				goto __continue291 -- 1422
			end -- 1422
			local artifactDir = sanitizeUTF8(toStr(info.artifactDir)) -- 1423
			items[#items + 1] = { -- 1424
				sessionId = sessionId, -- 1425
				rootSessionId = infoRootSessionId, -- 1426
				parentSessionId = tonumber(info.parentSessionId) or nil, -- 1427
				title = sanitizeUTF8(toStr(info.title)), -- 1428
				prompt = sanitizeUTF8(toStr(info.prompt)), -- 1429
				goal = sanitizeUTF8(toStr(info.goal)), -- 1430
				expectedOutput = sanitizeUTF8(toStr(info.expectedOutput)), -- 1431
				filesHint = __TS__ArrayIsArray(info.filesHint) and __TS__ArrayMap( -- 1432
					__TS__ArrayFilter( -- 1433
						info.filesHint, -- 1433
						function(____, item) return type(item) == "string" end -- 1433
					), -- 1433
					function(____, item) return sanitizeUTF8(item) end -- 1433
				) or ({}), -- 1433
				status = status == "FAILED" and "FAILED" or (status == "STOPPED" and "STOPPED" or "DONE"), -- 1435
				success = info.success == true, -- 1436
				cleared = info.cleared == true, -- 1437
				resultFilePath = sanitizeUTF8(toStr(info.resultFilePath)), -- 1438
				artifactDir = artifactDir ~= "" and artifactDir or getArtifactRelativeDir(Path( -- 1439
					"subagents", -- 1439
					Path:getFilename(path) -- 1439
				)), -- 1439
				sourceTaskId = sourceTaskId or 0, -- 1440
				changeSet = decodeChangeSetSummary(info.changeSet), -- 1441
				handoffEvidence = decodeHandoffEvidence(info.handoffEvidence), -- 1442
				memoryEntry = decodeSubAgentMemoryEntry(info.memoryEntry), -- 1443
				memoryEntryError = sanitizeUTF8(toStr(info.memoryEntryError)), -- 1444
				completion = normalizeAgentCompletionReport(info.completion), -- 1445
				createdAt = sanitizeUTF8(toStr(info.createdAt)), -- 1446
				finishedAt = sanitizeUTF8(toStr(info.finishedAt)), -- 1447
				createdAtTs = tonumber(info.createdAtTs) or 0, -- 1448
				finishedAtTs = tonumber(info.finishedAtTs) or 0 -- 1449
			} -- 1449
		end -- 1449
		::__continue291:: -- 1449
	end -- 1449
	__TS__ArraySort( -- 1452
		items, -- 1452
		function(____, a, b) return a.finishedAtTs > b.finishedAtTs and -1 or (a.finishedAtTs < b.finishedAtTs and 1 or 0) end -- 1452
	) -- 1452
	return items -- 1453
end -- 1453
function normalizePromptText(prompt) -- 1617
	return __TS__StringTrim(truncateAgentUserPrompt(prompt or "")) -- 1618
end -- 1618
function normalizePromptTextSafe(prompt) -- 1621
	if type(prompt) == "string" then -- 1621
		local normalized = normalizePromptText(prompt) -- 1623
		if normalized ~= "" then -- 1623
			return normalized -- 1624
		end -- 1624
		local sanitized = __TS__StringTrim(sanitizeUTF8(prompt)) -- 1625
		if sanitized ~= "" then -- 1625
			return truncateAgentUserPrompt(sanitized) -- 1627
		end -- 1627
		return "" -- 1629
	end -- 1629
	local text = __TS__StringTrim(sanitizeUTF8(toStr(prompt))) -- 1631
	if text == "" then -- 1631
		return "" -- 1632
	end -- 1632
	return truncateAgentUserPrompt(text) -- 1633
end -- 1633
function buildSubAgentPromptFallback(title, expectedOutput, filesHint) -- 1636
	local sections = {} -- 1637
	local normalizedTitle = __TS__StringTrim(sanitizeUTF8(title or "")) -- 1638
	local normalizedExpected = __TS__StringTrim(sanitizeUTF8(expectedOutput or "")) -- 1639
	local normalizedFiles = __TS__ArrayFilter( -- 1640
		__TS__ArrayMap( -- 1640
			__TS__ArrayFilter( -- 1640
				filesHint or ({}), -- 1640
				function(____, item) return type(item) == "string" end -- 1641
			), -- 1641
			function(____, item) return __TS__StringTrim(sanitizeUTF8(item)) end -- 1642
		), -- 1642
		function(____, item) return item ~= "" end -- 1643
	) -- 1643
	if normalizedTitle ~= "" then -- 1643
		sections[#sections + 1] = "Task: " .. normalizedTitle -- 1645
	end -- 1645
	if normalizedExpected ~= "" then -- 1645
		sections[#sections + 1] = "Expected output: " .. normalizedExpected -- 1648
	end -- 1648
	if #normalizedFiles > 0 then -- 1648
		sections[#sections + 1] = "Files hint:\n- " .. table.concat(normalizedFiles, "\n- ") -- 1651
	end -- 1651
	return __TS__StringTrim(table.concat(sections, "\n\n")) -- 1653
end -- 1653
function normalizeSessionRuntimeState(session) -- 1656
	if session.currentTaskId == nil or session.currentTaskStatus ~= "RUNNING" then -- 1656
		return session -- 1658
	end -- 1658
	if activeStopTokens[session.currentTaskId] ~= nil then -- 1658
		return session -- 1661
	end -- 1661
	if activeLocalAgentControls[session.currentTaskId] ~= nil then -- 1661
		return session -- 1664
	end -- 1664
	local pendingToolRows = queryRows(("SELECT id, result_json FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND tool IN (?, ?, ?) AND status IN ('PENDING', 'RUNNING')", { -- 1666
		session.id, -- 1669
		session.currentTaskId, -- 1669
		"fetch_url", -- 1669
		"execute_command", -- 1669
		"analyze_image" -- 1669
	}) or ({}) -- 1669
	if #pendingToolRows > 0 then -- 1669
		local t = now() -- 1672
		do -- 1672
			local i = 0 -- 1673
			while i < #pendingToolRows do -- 1673
				local row = pendingToolRows[i + 1] -- 1674
				local result = decodeJsonObject(toStr(row[2])) or ({}) -- 1675
				result.success = false -- 1676
				result.state = "failed" -- 1677
				result.interrupted = true -- 1678
				result.message = "tool call was interrupted because the program exited before it completed." -- 1679
				DB:exec( -- 1680
					("UPDATE " .. TABLE_STEP) .. " SET status = 'FAILED', result_json = ?, updated_at = ? WHERE id = ?", -- 1680
					{ -- 1682
						encodeJson(result), -- 1682
						t, -- 1682
						row[1] -- 1682
					} -- 1682
				) -- 1682
				i = i + 1 -- 1673
			end -- 1673
		end -- 1673
		Tools.setTaskStatus(session.currentTaskId, "FAILED") -- 1685
		setSessionState(session.id, "FAILED", session.currentTaskId, "FAILED") -- 1686
		return __TS__ObjectAssign({}, session, {status = "FAILED", currentTaskStatus = "FAILED", updatedAt = t}) -- 1687
	end -- 1687
	Tools.setTaskStatus(session.currentTaskId, "STOPPED") -- 1694
	setSessionState(session.id, "STOPPED", session.currentTaskId, "STOPPED") -- 1695
	return __TS__ObjectAssign( -- 1696
		{}, -- 1696
		session, -- 1697
		{ -- 1696
			status = "STOPPED", -- 1698
			currentTaskStatus = "STOPPED", -- 1699
			updatedAt = now() -- 1700
		} -- 1700
	) -- 1700
end -- 1700
function setSessionState(sessionId, status, currentTaskId, currentTaskStatus) -- 1704
	DB:exec( -- 1705
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET status = ?, current_task_id = ?, current_task_status = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1705
		{ -- 1709
			status, -- 1710
			currentTaskId or 0, -- 1711
			currentTaskStatus or status, -- 1712
			now(), -- 1713
			sessionId -- 1714
		} -- 1714
	) -- 1714
end -- 1714
function decodeSessionMetrics(text) -- 1719
	local metrics = decodeJsonObject(text) -- 1720
	local context = metrics and metrics.context -- 1721
	if (context and context.source) == "llm_input_estimate" and type(context.maxTokens) == "number" and context.maxTokens > 0 and type(context.messagesTokens) == "number" then -- 1721
		local usedTokens = context.messagesTokens + (context.optionsTokens or 0) + (context.toolDefinitionsTokens or 0) + (context.structuralOverhead or 0) -- 1724
		return __TS__ObjectAssign( -- 1726
			{}, -- 1726
			metrics, -- 1727
			{context = __TS__ObjectAssign( -- 1726
				{}, -- 1728
				context, -- 1729
				{ -- 1728
					usedTokens = usedTokens, -- 1730
					ratio = math.max( -- 1731
						0, -- 1731
						math.min(1, usedTokens / context.maxTokens) -- 1731
					), -- 1731
					source = "llm_input_only_estimate" -- 1732
				} -- 1732
			)} -- 1732
		) -- 1732
	end -- 1732
	return metrics -- 1736
end -- 1736
function mergeAgentMetrics(current, next) -- 1739
	return __TS__ObjectAssign({}, current or ({}), next) -- 1740
end -- 1740
function updateSessionMetrics(sessionId, metrics) -- 1746
	local session = getSessionItem(sessionId) -- 1747
	if not session then -- 1747
		return nil -- 1748
	end -- 1748
	local merged = mergeAgentMetrics(session.metrics, metrics) -- 1749
	DB:exec( -- 1750
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET metrics_json = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1750
		{ -- 1754
			encodeJson(merged), -- 1755
			now(), -- 1756
			sessionId -- 1757
		} -- 1757
	) -- 1757
	return merged -- 1760
end -- 1760
function clearSessionTokenUsage(sessionId) -- 1763
	local session = getSessionItem(sessionId) -- 1764
	if not session then -- 1764
		return nil -- 1765
	end -- 1765
	local metrics = __TS__ObjectAssign({}, session.metrics or ({})) -- 1766
	__TS__Delete(metrics, "usage") -- 1767
	__TS__Delete(metrics, "visionUsage") -- 1768
	DB:exec( -- 1769
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET metrics_json = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1769
		{ -- 1773
			encodeJson(metrics), -- 1774
			now(), -- 1775
			sessionId -- 1776
		} -- 1776
	) -- 1776
	return metrics -- 1779
end -- 1779
function getInitialTokenUsage(session) -- 1782
	local ____opt_115 = session.metrics -- 1782
	local usage = ____opt_115 and ____opt_115.usage -- 1783
	if not usage or (usage.requestCount or 0) <= 0 then -- 1783
		return nil -- 1784
	end -- 1784
	return { -- 1785
		inputTokens = usage.inputTokens or 0, -- 1786
		outputTokens = usage.outputTokens or 0, -- 1787
		totalTokens = usage.totalTokens, -- 1788
		cachedInputTokens = usage.cachedInputTokens, -- 1789
		cacheMissInputTokens = usage.cacheMissInputTokens, -- 1790
		reasoningOutputTokens = usage.reasoningOutputTokens, -- 1791
		requestCount = usage.requestCount or 0, -- 1792
		cacheReportedRequestCount = usage.cacheReportedRequestCount, -- 1793
		model = usage.model or "", -- 1794
		phase = usage.phase or "", -- 1795
		step = usage.step or 0, -- 1796
		updatedAt = usage.updatedAt or now() -- 1797
	} -- 1797
end -- 1797
function setSessionStateForTaskEvent(sessionId, taskId, status, currentTaskStatus) -- 1801
	if taskId == nil or taskId <= 0 then -- 1801
		setSessionState(sessionId, status, taskId, currentTaskStatus) -- 1803
		return -- 1804
	end -- 1804
	local row = getSessionRow(sessionId) -- 1806
	if not row then -- 1806
		return -- 1807
	end -- 1807
	local session = rowToSession(row) -- 1808
	if session.currentTaskId ~= taskId then -- 1808
		Log( -- 1810
			"Info", -- 1810
			(((("[AgentSession] ignore stale task event session=" .. tostring(sessionId)) .. " eventTask=") .. tostring(taskId)) .. " currentTask=") .. tostring(session.currentTaskId) -- 1810
		) -- 1810
		return -- 1811
	end -- 1811
	setSessionState(sessionId, status, taskId, currentTaskStatus) -- 1813
end -- 1813
function insertMessage(sessionId, role, content, taskId, displayContent) -- 1816
	local t = now() -- 1817
	DB:exec( -- 1818
		("INSERT INTO " .. TABLE_MESSAGE) .. "(session_id, task_id, role, content, display_content, created_at, updated_at)\n\t\tVALUES(?, ?, ?, ?, ?, ?, ?)", -- 1818
		{ -- 1821
			sessionId, -- 1822
			taskId or 0, -- 1823
			role, -- 1824
			sanitizeUTF8(content), -- 1825
			displayContent and sanitizeUTF8(displayContent) or "", -- 1826
			t, -- 1827
			t -- 1828
		} -- 1828
	) -- 1828
	return getLastInsertRowId() -- 1831
end -- 1831
function updateMessage(messageId, content) -- 1834
	DB:exec( -- 1835
		("UPDATE " .. TABLE_MESSAGE) .. " SET content = ?, updated_at = ? WHERE id = ?", -- 1835
		{ -- 1837
			sanitizeUTF8(content), -- 1837
			now(), -- 1837
			messageId -- 1837
		} -- 1837
	) -- 1837
end -- 1837
function updateUserMessageForTask(messageId, content, taskId) -- 1841
	DB:exec( -- 1842
		("UPDATE " .. TABLE_MESSAGE) .. "\n\t\tSET content = ?, task_id = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1842
		{ -- 1846
			sanitizeUTF8(content), -- 1846
			taskId, -- 1846
			now(), -- 1846
			messageId -- 1846
		} -- 1846
	) -- 1846
end -- 1846
function removeContinuableTaskSummary(session) -- 1906
	local taskId = session.currentTaskId -- 1907
	if taskId == nil then -- 1907
		return -- 1908
	end -- 1908
	DB:exec(("DELETE FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ? AND task_id = ? AND role = ?", {session.id, taskId, "assistant"}) -- 1909
end -- 1909
function upsertAssistantMessage(sessionId, taskId, content) -- 1921
	local row = queryOne(("SELECT id FROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND role = ?\n\t\tORDER BY id DESC LIMIT 1", {sessionId, taskId, "assistant"}) -- 1922
	if row and type(row[1]) == "number" then -- 1922
		updateMessage(row[1], content) -- 1929
		return row[1] -- 1930
	end -- 1930
	return insertMessage(sessionId, "assistant", content, taskId) -- 1932
end -- 1932
function upsertStep(sessionId, taskId, step, tool, patch) -- 1935
	local row = queryOne(("SELECT id FROM " .. TABLE_STEP) .. " WHERE session_id = ? AND task_id = ? AND step = ?", {sessionId, taskId, step}) -- 1945
	local reason = sanitizeUTF8(patch.reason or "") -- 1949
	local reasoningContent = sanitizeUTF8(patch.reasoningContent or "") -- 1950
	local paramsJson = patch.params and encodeJson(patch.params) or "" -- 1951
	local resultJson = patch.result and encodeJson(patch.result) or "" -- 1952
	local filesJson = patch.files and encodeJson(patch.files) or "" -- 1953
	local statusPatch = patch.status or "" -- 1954
	local status = patch.status or "PENDING" -- 1955
	if not row then -- 1955
		local t = now() -- 1957
		DB:exec(("INSERT INTO " .. TABLE_STEP) .. "(session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at)\n\t\t\tVALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", { -- 1958
			sessionId, -- 1962
			taskId, -- 1963
			step, -- 1964
			tool, -- 1965
			status, -- 1966
			reason, -- 1967
			reasoningContent, -- 1968
			paramsJson, -- 1969
			resultJson, -- 1970
			patch.checkpointId or 0, -- 1971
			patch.checkpointSeq or 0, -- 1972
			filesJson, -- 1973
			t, -- 1974
			t -- 1975
		}) -- 1975
		return -- 1978
	end -- 1978
	DB:exec( -- 1980
		("UPDATE " .. TABLE_STEP) .. "\n\t\tSET tool = ?, status = CASE WHEN ? = '' THEN status ELSE ? END,\n\t\t\treason = CASE WHEN ? = '' THEN reason ELSE ? END,\n\t\t\treasoning_content = CASE WHEN ? = '' THEN reasoning_content ELSE ? END,\n\t\t\tparams_json = CASE WHEN ? = '' THEN params_json ELSE ? END,\n\t\t\tresult_json = CASE WHEN ? = '' THEN result_json ELSE ? END,\n\t\t\tcheckpoint_id = CASE WHEN ? > 0 THEN ? ELSE checkpoint_id END,\n\t\t\tcheckpoint_seq = CASE WHEN ? > 0 THEN ? ELSE checkpoint_seq END,\n\t\t\tfiles_json = CASE WHEN ? = '' THEN files_json ELSE ? END,\n\t\t\tupdated_at = ?\n\t\tWHERE id = ?", -- 1980
		{ -- 1992
			tool, -- 1993
			statusPatch, -- 1994
			status, -- 1995
			reason, -- 1996
			reason, -- 1997
			reasoningContent, -- 1998
			reasoningContent, -- 1999
			paramsJson, -- 2000
			paramsJson, -- 2001
			resultJson, -- 2002
			resultJson, -- 2003
			patch.checkpointId or 0, -- 2004
			patch.checkpointId or 0, -- 2005
			patch.checkpointSeq or 0, -- 2006
			patch.checkpointSeq or 0, -- 2007
			filesJson, -- 2008
			filesJson, -- 2009
			now(), -- 2010
			row[1] -- 2011
		} -- 2011
	) -- 2011
end -- 2011
function getNextStepNumber(sessionId, taskId) -- 2016
	local row = queryOne(("SELECT MAX(step) FROM " .. TABLE_STEP) .. " WHERE session_id = ? AND task_id = ?", {sessionId, taskId}) -- 2017
	local current = row and type(row[1]) == "number" and row[1] or 0 -- 2021
	return math.max(0, current) + 1 -- 2022
end -- 2022
function appendHandoffSystemStep(sessionId, ownerTaskId, targetTaskId, reason, result, params) -- 2063
	local step = getNextStepNumber(sessionId, ownerTaskId) -- 2071
	local t = now() -- 2072
	local sqls = { -- 2073
		{ -- 2074
			("INSERT INTO " .. TABLE_STEP) .. "(session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at)\n\t\t\tVALUES(?, ?, ?, ?, ?, ?, '', ?, ?, 0, 0, '', ?, ?)", -- 2074
			{{ -- 2077
				sessionId, -- 2078
				ownerTaskId, -- 2079
				step, -- 2080
				"sub_agent_handoff", -- 2081
				"DONE", -- 2082
				sanitizeUTF8(reason), -- 2083
				encodeJson(params), -- 2084
				encodeJson(result), -- 2085
				t, -- 2086
				t -- 2087
			}} -- 2087
		}, -- 2087
		{("INSERT OR IGNORE INTO " .. TABLE_TASK_REFERENCE) .. "(owner_task_id, target_task_id, kind, created_at)\n\t\t\tVALUES(?, ?, 'sub_agent_handoff', ?)", {{ownerTaskId, targetTaskId, t}}} -- 2090
	} -- 2090
	if not DB:transaction(sqls) then -- 2090
		return nil -- 2096
	end -- 2096
	return getStepItem(sessionId, ownerTaskId, step) -- 2097
end -- 2097
function finalizeTaskSteps(sessionId, taskId, finalSteps, finalStatus) -- 2100
	if taskId <= 0 then -- 2100
		return -- 2101
	end -- 2101
	if finalSteps ~= nil and finalSteps >= 0 then -- 2101
		DB:exec(("DELETE FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND task_id = ? AND step > ?", {sessionId, taskId, finalSteps}) -- 2103
	end -- 2103
	if not finalStatus then -- 2103
		return -- 2109
	end -- 2109
	if finalSteps ~= nil and finalSteps >= 0 then -- 2109
		DB:exec( -- 2111
			("UPDATE " .. TABLE_STEP) .. "\n\t\t\tSET status = ?, updated_at = ?\n\t\t\tWHERE session_id = ? AND task_id = ? AND step <= ? AND status IN ('PENDING', 'RUNNING')", -- 2111
			{ -- 2115
				finalStatus, -- 2115
				now(), -- 2115
				sessionId, -- 2115
				taskId, -- 2115
				finalSteps -- 2115
			} -- 2115
		) -- 2115
		return -- 2117
	end -- 2117
	DB:exec( -- 2119
		("UPDATE " .. TABLE_STEP) .. "\n\t\tSET status = ?, updated_at = ?\n\t\tWHERE session_id = ? AND task_id = ? AND status IN ('PENDING', 'RUNNING')", -- 2119
		{ -- 2123
			finalStatus, -- 2123
			now(), -- 2123
			sessionId, -- 2123
			taskId -- 2123
		} -- 2123
	) -- 2123
end -- 2123
function emitAgentSessionPatch(sessionId, patch) -- 2150
	local text = safeJsonEncode(__TS__ObjectAssign({name = "AgentSessionPatch", sessionId = sessionId}, patch)) -- 2151
	if not text then -- 2151
		return -- 2156
	end -- 2156
	local failed = publishSessionPatch(sessionId, text) -- 2157
	if failed > 0 then -- 2157
		Log( -- 2158
			"Warn", -- 2158
			("[AgentSession] " .. tostring(failed)) .. " patch subscribers failed" -- 2158
		) -- 2158
	end -- 2158
	if HttpServer ~= nil and HttpServer.wsConnectionCount > 0 then -- 2158
		emit("AppWS", "Send", text) -- 2159
	end -- 2159
end -- 2159
function emitSessionDeletedPatch(sessionId, rootSessionId, projectRoot) -- 2162
	emitAgentSessionPatch( -- 2163
		sessionId, -- 2163
		{ -- 2163
			sessionDeleted = true, -- 2164
			relatedSessions = listRelatedSessions(rootSessionId) -- 2165
		} -- 2165
	) -- 2165
	local rootSession = getSessionItem(rootSessionId) -- 2167
	if rootSession then -- 2167
		emitAgentSessionPatch( -- 2169
			rootSessionId, -- 2169
			{ -- 2169
				session = rootSession, -- 2170
				relatedSessions = listRelatedSessions(rootSessionId) -- 2171
			} -- 2171
		) -- 2171
	end -- 2171
end -- 2171
function flushPendingSubAgentHandoffs(rootSession) -- 2176
	if rootSession.kind ~= "main" then -- 2176
		return -- 2177
	end -- 2177
	if rootSession.currentTaskStatus == "RUNNING" then -- 2177
		return -- 2179
	end -- 2179
	local items = __TS__ArrayFilter( -- 2181
		handoffs:list(rootSession.projectRoot, rootSession.memoryScope), -- 2181
		function(____, item) return not handoffs:timelinePublished(rootSession, item) end -- 2182
	) -- 2182
	if #items == 0 then -- 2182
		return -- 2183
	end -- 2183
	local ____temp_120 -- 2184
	if rootSession.currentTaskStatus == "DONE" then -- 2184
		____temp_120 = rootSession.currentTaskId -- 2184
	else -- 2184
		____temp_120 = nil -- 2184
	end -- 2184
	local handoffTaskId = ____temp_120 -- 2184
	if handoffTaskId == nil then -- 2184
		local taskRes = Tools.createTask( -- 2186
			("[sub_agent_handoff] " .. tostring(#items)) .. " item(s)", -- 2186
			"code" -- 2186
		) -- 2186
		if not taskRes.success then -- 2186
			Log( -- 2188
				"Warn", -- 2188
				(("[AgentSession] failed to create sub-agent handoff task for root=" .. tostring(rootSession.id)) .. ": ") .. taskRes.message -- 2188
			) -- 2188
			return -- 2189
		end -- 2189
		handoffTaskId = taskRes.taskId -- 2191
		Tools.setTaskStatus(handoffTaskId, "DONE") -- 2192
		if rootSession.currentTaskId == nil then -- 2192
			setSessionState(rootSession.id, "DONE", handoffTaskId, "DONE") -- 2194
			emitAgentSessionPatch( -- 2195
				rootSession.id, -- 2195
				{session = getSessionItem(rootSession.id)} -- 2195
			) -- 2195
		end -- 2195
	end -- 2195
	do -- 2195
		local i = 0 -- 2198
		while i < #items do -- 2198
			local item = items[i + 1] -- 2199
			local step = appendHandoffSystemStep( -- 2200
				rootSession.id, -- 2201
				handoffTaskId, -- 2202
				item.sourceTaskId, -- 2203
				item.message, -- 2204
				{ -- 2205
					sourceSessionId = item.sourceSessionId, -- 2206
					sourceTitle = item.sourceTitle, -- 2207
					sourceTaskId = item.sourceTaskId, -- 2208
					success = item.success == true, -- 2209
					status = item.status, -- 2210
					summary = item.message, -- 2211
					resultFilePath = item.resultFilePath or "", -- 2212
					artifactDir = item.artifactDir or "", -- 2213
					finishedAt = item.finishedAt or "", -- 2214
					changeSet = item.changeSet, -- 2215
					handoffEvidence = item.handoffEvidence, -- 2216
					memoryEntry = item.memoryEntry, -- 2217
					completion = item.completion -- 2218
				}, -- 2218
				{ -- 2220
					sourceSessionId = item.sourceSessionId, -- 2221
					sourceTitle = item.sourceTitle, -- 2222
					sourceTaskId = item.sourceTaskId, -- 2223
					prompt = item.prompt, -- 2224
					goal = item.goal ~= "" and item.goal or item.sourceTitle, -- 2225
					expectedOutput = item.expectedOutput or "", -- 2226
					filesHint = item.filesHint or ({}), -- 2227
					resultFilePath = item.resultFilePath or "", -- 2228
					artifactDir = item.artifactDir or "", -- 2229
					changeSet = item.changeSet, -- 2230
					handoffEvidence = item.handoffEvidence, -- 2231
					memoryEntry = item.memoryEntry, -- 2232
					completion = item.completion -- 2233
				} -- 2233
			) -- 2233
			if step then -- 2233
				emitAgentSessionPatch(rootSession.id, {step = step}) -- 2237
				if not handoffs:mark(rootSession, item.id, "timeline") then -- 2237
					Log("Warn", "[AgentSession] failed to acknowledge sub-agent handoff timeline id=" .. item.id) -- 2239
				end -- 2239
			else -- 2239
				Log( -- 2242
					"Warn", -- 2242
					(("[AgentSession] failed to persist sub-agent handoff reference owner=" .. tostring(handoffTaskId)) .. " target=") .. tostring(item.sourceTaskId) -- 2242
				) -- 2242
			end -- 2242
			i = i + 1 -- 2198
		end -- 2198
	end -- 2198
end -- 2198
function applyEvent(sessionId, event) -- 2255
	if not getSessionItem(sessionId) then -- 2255
		streamUpdates:clear(sessionId) -- 2257
		if (event.type == "task_finished" or event.type == "task_waiting_for_user") and event.taskId ~= nil then -- 2257
			__TS__Delete(activeStopTokens, event.taskId) -- 2259
			__TS__Delete(finalizingSubSessionTaskIds, event.taskId) -- 2260
		end -- 2260
		return -- 2262
	end -- 2262
	repeat -- 2262
		local ____switch426 = event.type -- 2262
		local metrics, startedSession -- 2262
		local ____cond426 = ____switch426 == "task_started" -- 2262
		if ____cond426 then -- 2262
			streamUpdates:clear(sessionId) -- 2266
			setSessionStateForTaskEvent(sessionId, event.taskId, "RUNNING", "RUNNING") -- 2267
			local ____event_resumed_123 -- 2268
			if event.resumed then -- 2268
				local ____opt_121 = getSessionItem(sessionId) -- 2268
				____event_resumed_123 = ____opt_121 and ____opt_121.metrics -- 2269
			else -- 2269
				____event_resumed_123 = clearSessionTokenUsage(sessionId) -- 2270
			end -- 2270
			metrics = ____event_resumed_123 -- 2268
			startedSession = getSessionItem(sessionId) -- 2271
			emitAgentSessionPatch( -- 2272
				sessionId, -- 2272
				{ -- 2272
					session = startedSession, -- 2273
					metrics = metrics, -- 2274
					hasActivePlan = startedSession ~= nil and Content:exist(Path( -- 2275
						startedSession.projectRoot, -- 2276
						AgentRuntimePolicy.getAgentPlanFile(startedSession.memoryScope) -- 2276
					)) and Content:exist(Path( -- 2276
						startedSession.projectRoot, -- 2277
						AgentRuntimePolicy.getAgentProgressFile(startedSession.memoryScope) -- 2277
					)) -- 2277
				} -- 2277
			) -- 2277
			break -- 2279
		end -- 2279
		____cond426 = ____cond426 or ____switch426 == "decision_made" -- 2279
		if ____cond426 then -- 2279
			upsertStep( -- 2281
				sessionId, -- 2281
				event.taskId, -- 2281
				event.step, -- 2281
				event.tool, -- 2281
				{status = "PENDING", reason = event.reason, reasoningContent = event.reasoningContent, params = event.tool == "ask_user" and ({storage = PENDING_QUESTIONNAIRE_FILE}) or event.params} -- 2281
			) -- 2281
			emitAgentSessionPatch( -- 2289
				sessionId, -- 2289
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2289
			) -- 2289
			break -- 2292
		end -- 2292
		____cond426 = ____cond426 or ____switch426 == "tool_started" -- 2292
		if ____cond426 then -- 2292
			upsertStep( -- 2294
				sessionId, -- 2294
				event.taskId, -- 2294
				event.step, -- 2294
				event.tool, -- 2294
				{status = "RUNNING"} -- 2294
			) -- 2294
			emitAgentSessionPatch( -- 2297
				sessionId, -- 2297
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2297
			) -- 2297
			break -- 2300
		end -- 2300
		____cond426 = ____cond426 or ____switch426 == "tool_finished" -- 2300
		if ____cond426 then -- 2300
			do -- 2300
				upsertStep( -- 2302
					sessionId, -- 2302
					event.taskId, -- 2302
					event.step, -- 2302
					event.tool, -- 2302
					{status = event.execution.status, reason = event.reason, result = event.result} -- 2302
				) -- 2302
				emitAgentSessionPatch( -- 2310
					sessionId, -- 2310
					{step = getStepItem(sessionId, event.taskId, event.step)} -- 2310
				) -- 2310
				break -- 2313
			end -- 2313
		end -- 2313
		____cond426 = ____cond426 or ____switch426 == "tool_progress" -- 2313
		if ____cond426 then -- 2313
			do -- 2313
				local currentStep = getStepItem(sessionId, event.taskId, event.step) -- 2317
				if currentStep and currentStep.status ~= "PENDING" and currentStep.status ~= "RUNNING" then -- 2317
					break -- 2319
				end -- 2319
			end -- 2319
			upsertStep( -- 2322
				sessionId, -- 2322
				event.taskId, -- 2322
				event.step, -- 2322
				event.tool, -- 2322
				{status = "RUNNING", result = event.result} -- 2322
			) -- 2322
			emitAgentSessionPatch( -- 2326
				sessionId, -- 2326
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2326
			) -- 2326
			break -- 2329
		end -- 2329
		____cond426 = ____cond426 or ____switch426 == "checkpoint_created" -- 2329
		if ____cond426 then -- 2329
			upsertStep( -- 2331
				sessionId, -- 2331
				event.taskId, -- 2331
				event.step, -- 2331
				event.tool, -- 2331
				{checkpointId = event.checkpointId, checkpointSeq = event.checkpointSeq, files = event.files} -- 2331
			) -- 2331
			emitAgentSessionPatch( -- 2336
				sessionId, -- 2336
				{ -- 2336
					step = getStepItem(sessionId, event.taskId, event.step), -- 2337
					checkpoint = Tools.getCheckpoint(event.checkpointId) -- 2338
				} -- 2338
			) -- 2338
			break -- 2340
		end -- 2340
		____cond426 = ____cond426 or ____switch426 == "memory_compression_started" -- 2340
		if ____cond426 then -- 2340
			upsertStep( -- 2342
				sessionId, -- 2342
				event.taskId, -- 2342
				event.step, -- 2342
				event.tool, -- 2342
				{status = "RUNNING", reason = event.reason, params = event.params} -- 2342
			) -- 2342
			emitAgentSessionPatch( -- 2347
				sessionId, -- 2347
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2347
			) -- 2347
			break -- 2350
		end -- 2350
		____cond426 = ____cond426 or ____switch426 == "memory_compression_finished" -- 2350
		if ____cond426 then -- 2350
			upsertStep( -- 2352
				sessionId, -- 2352
				event.taskId, -- 2352
				event.step, -- 2352
				event.tool, -- 2352
				{status = event.result.success == true and "DONE" or "FAILED", reason = event.reason, result = event.result} -- 2352
			) -- 2352
			emitAgentSessionPatch( -- 2357
				sessionId, -- 2357
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2357
			) -- 2357
			break -- 2360
		end -- 2360
		____cond426 = ____cond426 or ____switch426 == "metrics_updated" -- 2360
		if ____cond426 then -- 2360
			do -- 2360
				local metrics = updateSessionMetrics(sessionId, event.metrics) -- 2362
				emitAgentSessionPatch(sessionId, {metrics = metrics}) -- 2363
				break -- 2366
			end -- 2366
		end -- 2366
		____cond426 = ____cond426 or ____switch426 == "assistant_message_updated" -- 2366
		if ____cond426 then -- 2366
			do -- 2366
				local session = getSessionItem(sessionId) -- 2369
				if (session and session.currentTaskId) ~= event.taskId then -- 2369
					streamUpdates:clear(sessionId, event.taskId) -- 2371
					break -- 2371
				end -- 2371
				streamUpdates:update( -- 2373
					sessionId, -- 2373
					event.taskId, -- 2373
					event.step, -- 2373
					event, -- 2373
					App.runningTime -- 2373
				) -- 2373
				scheduleStreamFlush() -- 2374
				break -- 2375
			end -- 2375
		end -- 2375
		____cond426 = ____cond426 or ____switch426 == "assistant_message_finished" -- 2375
		if ____cond426 then -- 2375
			do -- 2375
				local ____opt_126 = getSessionItem(sessionId) -- 2375
				if (____opt_126 and ____opt_126.currentTaskId) ~= event.taskId then -- 2375
					streamUpdates:clear(sessionId, event.taskId) -- 2379
					break -- 2379
				end -- 2379
				streamUpdates:finish(sessionId, event.taskId, event.step) -- 2381
				upsertStep( -- 2382
					sessionId, -- 2382
					event.taskId, -- 2382
					event.step, -- 2382
					"message", -- 2382
					{status = "DONE", reason = event.content, reasoningContent = event.reasoningContent, result = event.result} -- 2382
				) -- 2382
				emitAgentSessionPatch( -- 2388
					sessionId, -- 2388
					{step = getStepItem(sessionId, event.taskId, event.step)} -- 2388
				) -- 2388
				break -- 2391
			end -- 2391
		end -- 2391
		____cond426 = ____cond426 or ____switch426 == "task_waiting_for_user" -- 2391
		if ____cond426 then -- 2391
			do -- 2391
				local ____opt_128 = getSessionItem(sessionId) -- 2391
				if (____opt_128 and ____opt_128.currentTaskId) ~= event.taskId then -- 2391
					streamUpdates:clear(sessionId, event.taskId) -- 2395
					break -- 2395
				end -- 2395
				streamUpdates:clear(sessionId, event.taskId, App.runningTime) -- 2397
				setSessionStateForTaskEvent(sessionId, event.taskId, "WAITING_USER", "WAITING_USER") -- 2398
				__TS__Delete(activeStopTokens, event.taskId) -- 2399
				emitAgentSessionPatch( -- 2400
					sessionId, -- 2400
					{ -- 2400
						session = getSessionItem(sessionId), -- 2401
						pendingQuestionnaire = getPendingQuestionnaire(sessionId) -- 2402
					} -- 2402
				) -- 2402
				break -- 2404
			end -- 2404
		end -- 2404
		____cond426 = ____cond426 or ____switch426 == "task_finished" -- 2404
		if ____cond426 then -- 2404
			do -- 2404
				local session = getSessionItem(sessionId) -- 2407
				if session and event.taskId ~= nil and session.currentTaskId ~= event.taskId then -- 2407
					__TS__Delete(activeStopTokens, event.taskId) -- 2409
					streamUpdates:clear(sessionId, event.taskId) -- 2410
					Log( -- 2411
						"Info", -- 2411
						(((("[AgentSession] ignore stale task finish session=" .. tostring(sessionId)) .. " eventTask=") .. tostring(event.taskId)) .. " currentTask=") .. tostring(session.currentTaskId) -- 2411
					) -- 2411
					break -- 2412
				end -- 2412
				streamUpdates:clear(sessionId, event.taskId, App.runningTime) -- 2414
				local ____opt_130 = activeStopTokens[event.taskId or -1] -- 2414
				local stopped = (____opt_130 and ____opt_130.stopped) == true or session ~= nil and session.currentTaskId == event.taskId and session.currentTaskStatus == "STOPPED" -- 2415
				local finalStatus = event.success and "DONE" or (stopped and "STOPPED" or "FAILED") -- 2417
				local isSubSession = (session and session.kind) == "sub" -- 2420
				local sessionStatus = isSubSession and "RUNNING" or finalStatus -- 2421
				if isSubSession and event.taskId ~= nil then -- 2421
					finalizingSubSessionTaskIds[event.taskId] = true -- 2423
				end -- 2423
				setSessionStateForTaskEvent(sessionId, event.taskId, sessionStatus, sessionStatus) -- 2425
				if event.taskId ~= nil then -- 2425
					local removedStepIds = deleteMessageSteps(sessionId, event.taskId) -- 2427
					local ____finalizeTaskSteps_136 = finalizeTaskSteps -- 2428
					local ____array_135 = __TS__SparseArrayNew( -- 2428
						sessionId, -- 2429
						event.taskId, -- 2430
						type(event.steps) == "number" and math.max( -- 2431
							0, -- 2431
							math.floor(event.steps) -- 2431
						) or nil -- 2431
					) -- 2431
					local ____event_success_134 -- 2432
					if event.success then -- 2432
						____event_success_134 = nil -- 2432
					else -- 2432
						____event_success_134 = stopped and "STOPPED" or "FAILED" -- 2432
					end -- 2432
					__TS__SparseArrayPush(____array_135, ____event_success_134) -- 2432
					____finalizeTaskSteps_136(__TS__SparseArraySpread(____array_135)) -- 2428
					local messageId = upsertAssistantMessage(sessionId, event.taskId, event.message) -- 2434
					if not isSubSession then -- 2434
						__TS__Delete(activeStopTokens, event.taskId) -- 2436
					end -- 2436
					emitAgentSessionPatch( -- 2438
						sessionId, -- 2438
						{ -- 2438
							session = getSessionItem(sessionId), -- 2439
							message = getMessageItem(messageId), -- 2440
							removedStepIds = removedStepIds -- 2441
						} -- 2441
					) -- 2441
				end -- 2441
				local updatedSession = getSessionItem(sessionId) -- 2444
				if (updatedSession and updatedSession.kind) == "main" then -- 2444
					flushPendingSubAgentHandoffs(updatedSession) -- 2446
				end -- 2446
				break -- 2448
			end -- 2448
		end -- 2448
	until true -- 2448
end -- 2448
--- Opening restores the latest session; only an explicit new request creates another main.
function ____exports.createSession(projectRoot, title, newSession) -- 2454
	if title == nil then -- 2454
		title = "" -- 2454
	end -- 2454
	if newSession == nil then -- 2454
		newSession = false -- 2454
	end -- 2454
	local storage = requireAgentStorage() -- 2455
	if not storage.success then -- 2455
		return storage -- 2456
	end -- 2456
	if not isValidProjectRoot(projectRoot) then -- 2456
		return {success = false, message = "invalid projectRoot"} -- 2458
	end -- 2458
	local row = queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main'\n\t\tORDER BY updated_at DESC, id DESC\n\t\tLIMIT 1", {projectRoot}) -- 2460
	if row and not newSession then -- 2460
		return { -- 2469
			success = true, -- 2469
			session = restorePendingQuestionnaireState(rowToSession(row)).session -- 2469
		} -- 2469
	end -- 2469
	local t = now() -- 2471
	DB:exec( -- 2472
		("INSERT INTO " .. TABLE_SESSION) .. "(project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_status, created_at, updated_at, work_mode)\n\t\tVALUES(?, ?, 'main', 0, 0, 'main', 'IDLE', 'IDLE', ?, ?, 'code')", -- 2472
		{ -- 2475
			projectRoot, -- 2475
			title ~= "" and title or Path:getFilename(projectRoot), -- 2475
			t, -- 2475
			t -- 2475
		} -- 2475
	) -- 2475
	local sessionId = getLastInsertRowId() -- 2477
	local memoryScope = newSession and "sessions/" .. tostring(sessionId) or "main" -- 2480
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET root_session_id = ?, memory_scope = ? WHERE id = ?", {sessionId, memoryScope, sessionId}) -- 2481
	__TS__New(DualLayerStorage, projectRoot, memoryScope) -- 2482
	local session = getSessionItem(sessionId) -- 2483
	if not session then -- 2483
		return {success = false, message = "failed to create session"} -- 2485
	end -- 2485
	return {success = true, session = session} -- 2487
end -- 2454
function ____exports.createSubSession(parentSessionId, title) -- 2565
	if title == nil then -- 2565
		title = "" -- 2565
	end -- 2565
	local storage = requireAgentStorage() -- 2566
	if not storage.success then -- 2566
		return storage -- 2567
	end -- 2567
	local parent = getSessionItem(parentSessionId) -- 2568
	if not parent then -- 2568
		return {success = false, message = "parent session not found"} -- 2570
	end -- 2570
	local rootId = getSessionRootId(parent) -- 2572
	if followup.deleting[rootId] then -- 2572
		return {success = false, message = "session is being deleted"} -- 2573
	end -- 2573
	if isProjectTaskAdmissionClosed(parent.projectRoot) then -- 2573
		return {success = false, message = "project task admission is closed"} -- 2574
	end -- 2574
	local t = now() -- 2575
	DB:exec( -- 2576
		("INSERT INTO " .. TABLE_SESSION) .. "(project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_status, created_at, updated_at)\n\t\tVALUES(?, ?, 'sub', ?, ?, '', 'IDLE', 'IDLE', ?, ?)", -- 2576
		{ -- 2579
			parent.projectRoot, -- 2579
			title ~= "" and title or "Sub " .. tostring(rootId), -- 2579
			rootId, -- 2579
			parent.id, -- 2579
			t, -- 2579
			t -- 2579
		} -- 2579
	) -- 2579
	local sessionId = getLastInsertRowId() -- 2581
	local memoryScope = "subagents/" .. tostring(sessionId) -- 2582
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET memory_scope = ? WHERE id = ?", {memoryScope, sessionId}) -- 2583
	local session = getSessionItem(sessionId) -- 2584
	if not session then -- 2584
		return {success = false, message = "failed to create sub session"} -- 2586
	end -- 2586
	local parentStorage = __TS__New(DualLayerStorage, parent.projectRoot, parent.memoryScope) -- 2588
	local subStorage = __TS__New(DualLayerStorage, parent.projectRoot, memoryScope) -- 2589
	subStorage:writeMemory(parentStorage:readMemory()) -- 2590
	return {success = true, session = session} -- 2591
end -- 2565
function spawnSubAgentSession(request) -- 2594
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 2594
		local normalizedTitle = __TS__StringTrim(sanitizeUTF8(request.title or "")) -- 2608
		local rawPrompt = type(request.prompt) == "string" and request.prompt or toStr(request.prompt) -- 2609
		local normalizedPrompt = normalizePromptTextSafe(request.prompt) -- 2610
		if normalizedPrompt == "" then -- 2610
			normalizedPrompt = buildSubAgentPromptFallback(normalizedTitle, request.expectedOutput, request.filesHint) -- 2612
		end -- 2612
		if normalizedPrompt == "" then -- 2612
			local ____Log_144 = Log -- 2619
			local ____temp_141 = #normalizedTitle -- 2619
			local ____temp_142 = #rawPrompt -- 2619
			local ____temp_143 = #toStr(request.expectedOutput) -- 2619
			local ____opt_139 = request.filesHint -- 2619
			____Log_144( -- 2619
				"Warn", -- 2619
				(((((("[AgentSession] sub agent prompt empty title_len=" .. tostring(____temp_141)) .. " raw_prompt_len=") .. tostring(____temp_142)) .. " expected_len=") .. tostring(____temp_143)) .. " files_hint_count=") .. tostring(____opt_139 and #____opt_139 or 0) -- 2619
			) -- 2619
			return ____awaiter_resolve(nil, {success = false, message = "sub agent prompt is empty"}) -- 2619
		end -- 2619
		Log( -- 2622
			"Info", -- 2622
			(((("[AgentSession] sub agent prompt prepared title_len=" .. tostring(#normalizedTitle)) .. " raw_prompt_len=") .. tostring(#rawPrompt)) .. " normalized_prompt_len=") .. tostring(#normalizedPrompt) -- 2622
		) -- 2622
		local parentSessionId = request.parentSessionId -- 2623
		if not getSessionItem(parentSessionId) and request.projectRoot and request.projectRoot ~= "" then -- 2623
			local fallbackParent = getLatestMainSessionByProjectRoot(request.projectRoot) -- 2625
			if not fallbackParent then -- 2625
				local createdMain = ____exports.createSession(request.projectRoot) -- 2627
				if createdMain.success then -- 2627
					fallbackParent = createdMain.session -- 2629
				end -- 2629
			end -- 2629
			if fallbackParent then -- 2629
				Log( -- 2633
					"Warn", -- 2633
					(((("[AgentSession] spawn fallback parent session requested=" .. tostring(request.parentSessionId)) .. " resolved=") .. tostring(fallbackParent.id)) .. " project=") .. request.projectRoot -- 2633
				) -- 2633
				parentSessionId = fallbackParent.id -- 2634
			end -- 2634
		end -- 2634
		local parentSession = getSessionItem(parentSessionId) -- 2637
		if not parentSession then -- 2637
			return ____awaiter_resolve(nil, {success = false, message = "parent session not found"}) -- 2637
		end -- 2637
		local runningSubSessionCount = countRunningSubSessions(getSessionRootId(parentSession)) -- 2641
		if followup.deleting[getSessionRootId(parentSession)] then -- 2641
			return ____awaiter_resolve(nil, {success = false, message = "session is being deleted"}) -- 2641
		end -- 2641
		if isProjectTaskAdmissionClosed(parentSession.projectRoot) then -- 2641
			return ____awaiter_resolve(nil, {success = false, message = "project task admission is closed"}) -- 2641
		end -- 2641
		if runningSubSessionCount >= MAX_CONCURRENT_SUB_AGENTS then -- 2641
			return ____awaiter_resolve(nil, {success = false, message = "已达到子代理并发上限，暂无法派出新的代理。"}) -- 2641
		end -- 2641
		local agentType = type(request.agentType) == "string" and __TS__StringTrim(request.agentType) or "" -- 2647
		local subPrompt = normalizedPrompt -- 2648
		if agentType ~= "" and agentType ~= "general" then -- 2648
			local wakeContext = TeamWake.buildTeamWakeContext(parentSession.projectRoot, agentType) -- 2650
			if wakeContext ~= "" then -- 2650
				subPrompt = (wakeContext .. "\n\n---\n\n# Task\n") .. normalizedPrompt
				Log( -- 2653
					"Info", -- 2653
					(("[AgentSession] team wake context type=" .. agentType) .. " added_len=") .. tostring(#subPrompt - #normalizedPrompt) -- 2653
				) -- 2653
			else -- 2653
				Log("Info", ("[AgentSession] team wake context type=" .. agentType) .. " empty (no team files yet)") -- 2655
			end -- 2655
		end -- 2655
		local created = ____exports.createSubSession(parentSessionId, request.title) -- 2658
		if not created.success then -- 2658
			return ____awaiter_resolve(nil, created) -- 2658
		end -- 2658
		writeSpawnInfo( -- 2662
			created.session.projectRoot, -- 2662
			created.session.memoryScope, -- 2662
			{ -- 2662
				sessionId = created.session.id, -- 2663
				rootSessionId = created.session.rootSessionId, -- 2664
				parentSessionId = created.session.parentSessionId, -- 2665
				title = created.session.title, -- 2666
				prompt = normalizedPrompt, -- 2667
				goal = normalizedTitle ~= "" and normalizedTitle or request.title, -- 2668
				expectedOutput = request.expectedOutput or "", -- 2669
				filesHint = request.filesHint or ({}), -- 2670
				agentType = agentType, -- 2671
				status = "RUNNING", -- 2672
				success = false, -- 2673
				resultFilePath = "", -- 2674
				artifactDir = getArtifactRelativeDir(created.session.memoryScope), -- 2675
				sourceTaskId = 0, -- 2676
				createdAt = os.date("!%Y-%m-%dT%H:%M:%SZ"), -- 2677
				createdAtTs = created.session.createdAt, -- 2678
				finishedAt = "", -- 2679
				finishedAtTs = 0 -- 2680
			} -- 2680
		) -- 2680
		local sent = ____exports.sendPrompt( -- 2682
			created.session.id, -- 2682
			subPrompt, -- 2682
			request.disabledAgentTools, -- 2682
			nil, -- 2682
			nil, -- 2682
			request.llmConfig -- 2682
		) -- 2682
		if not sent.success then -- 2682
			return ____awaiter_resolve(nil, {success = false, message = sent.message}) -- 2682
		end -- 2682
		return ____awaiter_resolve(nil, {success = true, sessionId = created.session.id, taskId = sent.taskId, title = created.session.title}) -- 2682
	end) -- 2682
end -- 2682
--- Delete a single main conversation, never its project or independent mains.
function ____exports.deleteSession(sessionId) -- 2709
	local owner = getSessionItem(sessionId) -- 2710
	if not owner or owner.kind ~= "main" then -- 2710
		return {success = false, message = "main session not found"} -- 2711
	end -- 2711
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. " WHERE id = ? OR (root_session_id = ? AND kind = 'sub')", {sessionId, sessionId}) -- 2712
	if not rows then -- 2712
		return {success = false, message = "failed to inspect session tree"} -- 2713
	end -- 2713
	local sessions = __TS__ArrayMap( -- 2714
		rows, -- 2714
		function(____, row) return rowToSession(row) end -- 2714
	) -- 2714
	for ____, session in ipairs(sessions) do -- 2715
		local taskId = session.currentTaskId -- 2716
		if followup.activeRuns[session.id] ~= nil or taskId ~= nil and (activeStopTokens[taskId] ~= nil or activeLocalAgentControls[taskId] ~= nil or finalizingSubSessionTaskIds[taskId] == true) then -- 2716
			return {success = false, message = "session task tree is still running"} -- 2718
		end -- 2718
	end -- 2718
	local completed = listSubAgentResultRecords(owner.projectRoot, owner.id) -- 2721
	for ____, session in ipairs(sessions) do -- 2724
		local scope = session.memoryScope -- 2725
		if scope == "main" or scope == "sessions/" .. tostring(session.id) or scope == "subagents/" .. tostring(session.id) then -- 2725
			local dir = Path(session.projectRoot, ".agent", scope) -- 2727
			if Content:exist(dir) and not Content:remove(dir) then -- 2727
				return {success = false, message = "failed to remove private session data"} -- 2728
			end -- 2728
		end -- 2728
		if scope == "main" then -- 2728
			for ____, relative in ipairs({ -- 2731
				AgentRuntimePolicy.getAgentPlanFile(scope), -- 2731
				AgentRuntimePolicy.getAgentProgressFile(scope) -- 2731
			}) do -- 2731
				local path = Path(session.projectRoot, relative) -- 2732
				if Content:exist(path) and not Content:remove(path) then -- 2732
					return {success = false, message = "failed to remove private session plan"} -- 2733
				end -- 2733
			end -- 2733
		end -- 2733
		if session.kind == "main" and not removePendingQuestionnaire(session) then -- 2733
			return {success = false, message = "failed to remove private session questionnaire"} -- 2736
		end -- 2736
	end -- 2736
	local deletedSessionIds = __TS__ArrayMap( -- 2738
		sessions, -- 2738
		function(____, session) return session.id end -- 2738
	) -- 2738
	for ____, record in ipairs(completed) do -- 2739
		local dir = Path( -- 2740
			owner.projectRoot, -- 2740
			".agent", -- 2740
			"subagents", -- 2740
			tostring(record.sessionId) -- 2740
		) -- 2740
		if Content:exist(dir) and not Content:remove(dir) then -- 2740
			return {success = false, message = "failed to remove completed sub-agent data"} -- 2741
		end -- 2741
		if __TS__ArrayIndexOf(deletedSessionIds, record.sessionId) < 0 then -- 2741
			deletedSessionIds[#deletedSessionIds + 1] = record.sessionId -- 2742
		end -- 2742
	end -- 2742
	for ____, session in ipairs(sessions) do -- 2744
		if session.currentTaskId ~= nil and session.currentTaskStatus == "WAITING_USER" then -- 2744
			Tools.setTaskStatus(session.currentTaskId, "STOPPED") -- 2746
		end -- 2746
		if not LocalAgent.deleteSession(session.id) or not deleteSessionRecords(session.id, false, false) then -- 2746
			return {success = false, message = "failed to delete private session records"} -- 2749
		end -- 2749
	end -- 2749
	for ____, session in ipairs(sessions) do -- 2754
		if session.currentTaskId ~= nil then -- 2754
			cleanupTaskHeavyData(session.currentTaskId, false) -- 2754
		end -- 2754
	end -- 2754
	for ____, record in ipairs(completed) do -- 2755
		if record.sourceTaskId > 0 then -- 2755
			cleanupTaskHeavyData(record.sourceTaskId, false) -- 2755
		end -- 2755
	end -- 2755
	for ____, id in ipairs(deletedSessionIds) do -- 2756
		emitSessionDeletedPatch(id, sessionId, owner.projectRoot) -- 2756
	end -- 2756
	Tools.sendWebIDERefreshTree() -- 2757
	return {success = true, deletedSessionIds = deletedSessionIds} -- 2758
end -- 2709
function appendSubAgentHandoffStep(session, taskId, result, summary) -- 2902
	local rootSession = getRootSessionItem(session.id) -- 2903
	if not rootSession then -- 2903
		return false -- 2904
	end -- 2904
	local changeSet = result.changeSet or getTaskChangeSetSummary(taskId) -- 2905
	local createdAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 2906
	local queueResult = handoffs:write( -- 2907
		rootSession.projectRoot, -- 2907
		rootSession.memoryScope, -- 2907
		{ -- 2907
			id = (("sub_" .. tostring(session.id)) .. "_") .. tostring(taskId), -- 2908
			sourceSessionId = session.id, -- 2909
			sourceTitle = session.title, -- 2910
			sourceTaskId = taskId, -- 2911
			message = summary, -- 2912
			prompt = result.prompt, -- 2913
			goal = result.goal, -- 2914
			expectedOutput = result.expectedOutput or "", -- 2915
			filesHint = result.filesHint or ({}), -- 2916
			success = result.success, -- 2917
			status = result.status, -- 2918
			resultFilePath = result.resultFilePath, -- 2919
			artifactDir = result.artifactDir, -- 2920
			finishedAt = result.finishedAt, -- 2921
			changeSet = changeSet, -- 2922
			handoffEvidence = result.handoffEvidence, -- 2923
			memoryEntry = result.memoryEntry, -- 2924
			completion = result.completion, -- 2925
			createdAt = createdAt -- 2926
		} -- 2926
	) -- 2926
	if not queueResult then -- 2926
		Log( -- 2929
			"Warn", -- 2929
			(("[AgentSession] failed to queue sub-agent handoff root=" .. tostring(rootSession.id)) .. " source=") .. tostring(session.id) -- 2929
		) -- 2929
		return false -- 2930
	end -- 2930
	if rootSession.currentTaskId and rootSession.currentTaskId > 0 then -- 2930
		addTaskReference(rootSession.currentTaskId, taskId) -- 2933
	end -- 2933
	if not (rootSession.currentTaskStatus == "RUNNING" and rootSession.currentTaskId and activeStopTokens[rootSession.currentTaskId]) then -- 2933
		flushPendingSubAgentHandoffs(rootSession) -- 2936
	end -- 2936
	return true -- 2938
end -- 2938
function finalizeSubSession(session, taskId, success, message, completion, forceHandoff, stopped) -- 2941
	if forceHandoff == nil then -- 2941
		forceHandoff = false -- 2947
	end -- 2947
	if stopped == nil then -- 2947
		stopped = false -- 2948
	end -- 2948
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 2948
		local rootSessionId = getSessionRootId(session) -- 2950
		local rootSession = getRootSessionItem(session.id) -- 2951
		if not rootSession then -- 2951
			return ____awaiter_resolve(nil, {success = false, message = "root session not found"}) -- 2951
		end -- 2951
		local spawnInfo = getSessionSpawnInfo(session) -- 2955
		local finishedAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 2956
		local finishedAtTs = now() -- 2957
		local resultText = sanitizeUTF8(message) -- 2958
		local changeSet = getTaskChangeSetSummary(taskId) -- 2959
		local handoffEvidence = getTaskHandoffEvidence(taskId, changeSet) -- 2960
		local ____completion_156 = completion -- 2962
		if ____completion_156 == nil then -- 2962
			local ____normalizeAgentCompletionReport_155 = normalizeAgentCompletionReport -- 2962
			local ____opt_153 = handoffEvidence.lastBuild -- 2962
			____completion_156 = ____normalizeAgentCompletionReport_155({outcome = (____opt_153 and ____opt_153.result) == "passed" and "completed" or "partial", knownIssues = {}}) -- 2962
		end -- 2962
		local completionReport = ____completion_156 -- 2962
		completionReport = reconcileCompletionWithHandoffEvidence(completionReport, handoffEvidence) -- 2966
		if not success and completionReport.outcome == "completed" and not forceHandoff then -- 2966
			completionReport = normalizeAgentCompletionReport(__TS__ObjectAssign({}, completionReport, {outcome = "blocked", knownIssues = {resultText ~= "" and resultText or "The sub-agent did not complete."}})) -- 2968
		end -- 2968
		if forceHandoff and not success and completionReport.outcome ~= "partial" then -- 2968
			completionReport = normalizeAgentCompletionReport(__TS__ObjectAssign({}, completionReport, {outcome = "partial", knownIssues = #completionReport.knownIssues > 0 and completionReport.knownIssues or ({resultText ~= "" and resultText or "The sub-agent handoff summary could not be completed."})})) -- 2975
		end -- 2975
		local completed = success and completionReport.outcome == "completed" -- 2983
		local recordStatus = completed and "DONE" or ((stopped or completionReport.outcome == "partial") and "STOPPED" or "FAILED") -- 2984
		local record = { -- 2987
			sessionId = session.id, -- 2988
			rootSessionId = rootSessionId, -- 2989
			parentSessionId = session.parentSessionId, -- 2990
			title = session.title, -- 2991
			prompt = spawnInfo and spawnInfo.prompt or "", -- 2992
			goal = spawnInfo and spawnInfo.goal or session.title, -- 2993
			expectedOutput = spawnInfo and spawnInfo.expectedOutput or "", -- 2994
			filesHint = spawnInfo and spawnInfo.filesHint or ({}), -- 2995
			status = recordStatus, -- 2996
			success = completed, -- 2997
			resultFilePath = Path( -- 2998
				getArtifactRelativeDir(session.memoryScope), -- 2998
				("RESULT-" .. tostring(taskId)) .. ".md" -- 2998
			), -- 2998
			artifactDir = getArtifactRelativeDir(session.memoryScope), -- 2999
			sourceTaskId = taskId, -- 3000
			createdAt = spawnInfo and spawnInfo.createdAt or finishedAt, -- 3001
			finishedAt = finishedAt, -- 3002
			createdAtTs = session.createdAt, -- 3003
			finishedAtTs = finishedAtTs, -- 3004
			changeSet = changeSet, -- 3005
			handoffEvidence = handoffEvidence, -- 3006
			completion = completionReport -- 3007
		} -- 3007
		local ____record_success_167 -- 3009
		if record.success then -- 3009
			____record_success_167 = buildStructuredSubAgentMemoryEntry(record) -- 3009
		else -- 3009
			____record_success_167 = nil -- 3009
		end -- 3009
		record.memoryEntry = ____record_success_167 -- 3009
		if not writeSubAgentResultFile(session, record, resultText) then -- 3009
			return ____awaiter_resolve(nil, {success = false, message = "failed to persist sub session result file"}) -- 3009
		end -- 3009
		if not writeSpawnInfo(session.projectRoot, session.memoryScope, { -- 3009
			sessionId = record.sessionId, -- 3014
			rootSessionId = record.rootSessionId, -- 3015
			parentSessionId = record.parentSessionId, -- 3016
			title = record.title, -- 3017
			prompt = record.prompt, -- 3018
			goal = record.goal, -- 3019
			expectedOutput = record.expectedOutput or "", -- 3020
			filesHint = record.filesHint or ({}), -- 3021
			status = record.status, -- 3022
			success = record.success, -- 3023
			resultFilePath = record.resultFilePath, -- 3024
			artifactDir = record.artifactDir, -- 3025
			sourceTaskId = record.sourceTaskId, -- 3026
			createdAt = record.createdAt, -- 3027
			finishedAt = record.finishedAt, -- 3028
			createdAtTs = record.createdAtTs, -- 3029
			finishedAtTs = record.finishedAtTs, -- 3030
			changeSet = record.changeSet, -- 3031
			handoffEvidence = record.handoffEvidence, -- 3032
			memoryEntry = record.memoryEntry, -- 3033
			memoryEntryError = record.memoryEntryError, -- 3034
			completion = record.completion -- 3035
		}) then -- 3035
			return ____awaiter_resolve(nil, {success = false, message = "failed to persist sub session spawn info"}) -- 3035
		end -- 3035
		if not appendSubAgentHandoffStep(session, taskId, record, resultText) then -- 3035
			return ____awaiter_resolve(nil, {success = false, message = "failed to queue sub-agent handoff"}) -- 3035
		end -- 3035
		if success or forceHandoff then -- 3035
			deleteSessionRecords(session.id, true) -- 3043
			emitSessionDeletedPatch(session.id, rootSessionId, rootSession.projectRoot) -- 3044
		end -- 3044
		return ____awaiter_resolve(nil, {success = true}) -- 3044
	end) -- 3044
end -- 3044
function stopClearedSubSession(session, taskId) -- 3049
	local spawnInfo = getSessionSpawnInfo(session) -- 3050
	local finishedAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 3051
	local rootSessionId = getSessionRootId(session) -- 3052
	Tools.setTaskStatus(taskId, "STOPPED") -- 3053
	setSessionState(session.id, "STOPPED", taskId, "STOPPED") -- 3054
	if not writeSpawnInfo( -- 3054
		session.projectRoot, -- 3055
		session.memoryScope, -- 3055
		{ -- 3055
			sessionId = session.id, -- 3056
			rootSessionId = rootSessionId, -- 3057
			parentSessionId = session.parentSessionId, -- 3058
			title = session.title, -- 3059
			prompt = spawnInfo and spawnInfo.prompt or "", -- 3060
			goal = spawnInfo and spawnInfo.goal or session.title, -- 3061
			expectedOutput = spawnInfo and spawnInfo.expectedOutput or "", -- 3062
			filesHint = spawnInfo and spawnInfo.filesHint or ({}), -- 3063
			status = "STOPPED", -- 3064
			success = false, -- 3065
			cleared = true, -- 3066
			resultFilePath = "", -- 3067
			artifactDir = getArtifactRelativeDir(session.memoryScope), -- 3068
			sourceTaskId = taskId, -- 3069
			createdAt = spawnInfo and spawnInfo.createdAt or finishedAt, -- 3070
			finishedAt = finishedAt, -- 3071
			createdAtTs = session.createdAt, -- 3072
			finishedAtTs = now() -- 3073
		} -- 3073
	) then -- 3073
		return {success = false, message = "failed to persist cleared sub session spawn info"} -- 3075
	end -- 3075
	deleteSessionRecords(session.id, true) -- 3077
	emitSessionDeletedPatch(session.id, rootSessionId, session.projectRoot) -- 3078
	return {success = true} -- 3079
end -- 3079
function startImmediatePrompt(sessionId, prompt, disabledAgentTools, workMode, llmConfigId, llmConfig, maxSteps, inputId) -- 3082
	local session = getSessionItem(sessionId) -- 3083
	if session and followup.deleting[getSessionRootId(session)] then -- 3083
		return {success = false, message = "session is being deleted"} -- 3084
	end -- 3084
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3084
		return {success = false, message = "project task admission is closed"} -- 3085
	end -- 3085
	if not session then -- 3085
		return {success = false, message = "session not found"} -- 3087
	end -- 3087
	if getPendingQuestionnaire(sessionId) then -- 3087
		return {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 3089
	end -- 3089
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3089
		return {success = false, message = "session task is finalizing"} -- 3091
	end -- 3091
	if session.currentTaskStatus == "RUNNING" and session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] then -- 3091
		return {success = false, message = "session task is still running"} -- 3094
	end -- 3094
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 3096
	if normalizedPrompt == "" and session.kind == "sub" then -- 3096
		local spawnInfo = getSessionSpawnInfo(session) -- 3098
		if spawnInfo then -- 3098
			normalizedPrompt = normalizePromptTextSafe(spawnInfo.prompt) -- 3100
			if normalizedPrompt == "" then -- 3100
				normalizedPrompt = buildSubAgentPromptFallback(spawnInfo.goal, spawnInfo.expectedOutput, spawnInfo.filesHint) -- 3102
			end -- 3102
		end -- 3102
	end -- 3102
	if normalizedPrompt == "" then -- 3102
		return {success = false, message = "prompt is empty"} -- 3111
	end -- 3111
	local nextWorkMode = session.kind == "main" and normalizeWorkMode(workMode, session.workMode) or "code" -- 3113
	if session.workMode ~= nextWorkMode then -- 3113
		DB:exec( -- 3115
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 3115
			{ -- 3115
				nextWorkMode, -- 3115
				now(), -- 3115
				session.id -- 3115
			} -- 3115
		) -- 3115
		session.workMode = nextWorkMode -- 3116
	end -- 3116
	local boundedMaxSteps = type(maxSteps) == "number" and maxSteps >= 1 and maxSteps <= AgentConfig.AGENT_DEFAULTS.maxSteps and math.floor(maxSteps) or nil -- 3118
	return startPromptTask( -- 3119
		session, -- 3119
		normalizedPrompt, -- 3119
		nil, -- 3119
		normalizeDisabledAgentTools(disabledAgentTools), -- 3119
		{ -- 3119
			workMode = nextWorkMode, -- 3119
			llmConfigId = llmConfigId, -- 3119
			llmConfig = llmConfig, -- 3119
			maxSteps = boundedMaxSteps, -- 3119
			inputId = inputId -- 3119
		} -- 3119
	) -- 3119
end -- 3119
function startLocalPrompt(sessionId, prompt, localAgentConfigId, inputId) -- 3122
	local session = getSessionItem(sessionId) -- 3123
	if not session then -- 3123
		return {success = false, message = "session not found"} -- 3124
	end -- 3124
	if session.kind ~= "main" then -- 3124
		return {success = false, message = "local Agent only supports main sessions"} -- 3125
	end -- 3125
	if getPendingQuestionnaire(sessionId) then -- 3125
		return {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 3126
	end -- 3126
	if session.currentTaskStatus == "RUNNING" then -- 3126
		return {success = false, message = "session task is still running"} -- 3127
	end -- 3127
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 3128
	if normalizedPrompt == "" then -- 3128
		return {success = false, message = "prompt is empty"} -- 3129
	end -- 3129
	local config = LocalAgent.getConfig(localAgentConfigId) -- 3130
	if not config then -- 3130
		return {success = false, message = "local Agent config not found"} -- 3131
	end -- 3131
	if not config.verifiedAt then -- 3131
		return {success = false, message = "local Agent config is not verified"} -- 3132
	end -- 3132
	local taskRes = Tools.createTask(normalizedPrompt, "code") -- 3133
	if not taskRes.success then -- 3133
		return taskRes -- 3134
	end -- 3134
	local taskId = taskRes.taskId -- 3135
	local messageId = insertMessage(session.id, "user", normalizedPrompt, taskId) -- 3136
	if inputId ~= nil then -- 3136
		InputInbox.markDelivering(inputId, taskId) -- 3137
		InputInbox.markDelivered(inputId, messageId) -- 3137
	end -- 3137
	followup.activeRuns[sessionId] = taskId -- 3138
	Tools.setTaskStatus(taskId, "RUNNING") -- 3139
	setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3140
	upsertStep( -- 3141
		session.id, -- 3141
		taskId, -- 3141
		1, -- 3141
		"local_agent_message", -- 3141
		{status = "RUNNING", reason = config.name .. " · full permissions", params = {provider = config.provider, configId = config.id}, result = {events = {}, transcript = ""}} -- 3141
	) -- 3141
	emitAgentSessionPatch( -- 3147
		session.id, -- 3147
		{ -- 3147
			session = getSessionItem(session.id), -- 3148
			message = getMessageItem(messageId), -- 3149
			step = getStepItem(session.id, taskId, 1) -- 3150
		} -- 3150
	) -- 3150
	local events = {} -- 3152
	local transcript = "" -- 3153
	local assistant = "" -- 3154
	local lastFlush = 0 -- 3155
	local function flush(force) -- 3156
		if force == nil then -- 3156
			force = false -- 3156
		end -- 3156
		if not force and App.runningTime - lastFlush < 0.075 then -- 3156
			return -- 3157
		end -- 3157
		lastFlush = App.runningTime -- 3158
		if #events > 400 then -- 3158
			events = __TS__ArraySlice(events, #events - 400) -- 3159
		end -- 3159
		if #transcript > 1024 * 1024 then -- 3159
			transcript = __TS__StringSlice(transcript, #transcript - 1024 * 1024) -- 3160
		end -- 3160
		upsertStep( -- 3161
			session.id, -- 3161
			taskId, -- 3161
			1, -- 3161
			"local_agent_message", -- 3161
			{status = "RUNNING", reason = config.name .. " · full permissions", result = {provider = config.provider, events = events, transcript = transcript}} -- 3161
		) -- 3161
		local message -- 3166
		if assistant ~= "" then -- 3166
			local assistantId = upsertAssistantMessage(session.id, taskId, assistant) -- 3168
			message = getMessageItem(assistantId) -- 3169
		end -- 3169
		emitAgentSessionPatch( -- 3171
			session.id, -- 3171
			__TS__ObjectAssign( -- 3171
				{step = getStepItem(session.id, taskId, 1)}, -- 3171
				message and ({message = message}) or ({}) -- 3171
			) -- 3171
		) -- 3171
	end -- 3156
	local completedSynchronously = false -- 3173
	local control = LocalAgent.run( -- 3174
		session.id, -- 3174
		config, -- 3174
		session.projectRoot, -- 3174
		normalizedPrompt, -- 3174
		function(event) -- 3174
			local text = sanitizeUTF8(event.text) -- 3175
			if text == "" then -- 3175
				return -- 3176
			end -- 3176
			local previous = #events > 0 and events[#events] or nil -- 3177
			if previous and previous.kind == event.kind and previous.text == text then -- 3177
				return -- 3178
			end -- 3178
			events[#events + 1] = {kind = event.kind, text = text} -- 3179
			transcript = transcript .. ((event.kind .. ": ") .. text) .. "\n" -- 3180
			if event.kind == "assistant" then -- 3180
				assistant = text -- 3181
			end -- 3181
			flush(false) -- 3182
		end, -- 3174
		function(result) -- 3183
			completedSynchronously = true -- 3184
			flush(true) -- 3185
			__TS__Delete(activeLocalAgentControls, taskId) -- 3186
			local status = result.stopped and "STOPPED" or (result.success and "DONE" or "FAILED") -- 3187
			Tools.setTaskStatus(taskId, status) -- 3188
			setSessionState(session.id, status, taskId, status) -- 3189
			upsertStep( -- 3190
				session.id, -- 3190
				taskId, -- 3190
				1, -- 3190
				"local_agent_message", -- 3190
				{status = status, reason = config.name .. " · full permissions", result = { -- 3190
					provider = config.provider, -- 3193
					events = events, -- 3193
					transcript = transcript, -- 3193
					exitCode = result.exitCode, -- 3193
					resumeId = result.resumeId, -- 3193
					message = result.message -- 3193
				}} -- 3193
			) -- 3193
			emitAgentSessionPatch( -- 3195
				session.id, -- 3195
				{ -- 3195
					session = getSessionItem(session.id), -- 3195
					step = getStepItem(session.id, taskId, 1) -- 3195
				} -- 3195
			) -- 3195
			followup.settle(sessionId, taskId, result.success and not result.stopped) -- 3196
		end -- 3183
	) -- 3183
	if not completedSynchronously then -- 3183
		activeLocalAgentControls[taskId] = control -- 3198
	end -- 3198
	return {success = true, sessionId = session.id, taskId = taskId} -- 3199
end -- 3199
function startPromptTask(session, normalizedPrompt, existingUserMessageId, disabledAgentTools, options) -- 3273
	if disabledAgentTools == nil then -- 3273
		disabledAgentTools = {} -- 3277
	end -- 3277
	local taskWorkMode = session.kind == "main" and (options and options.workMode or session.workMode) or "code" -- 3280
	if followup.deleting[getSessionRootId(session)] then -- 3280
		return {success = false, message = "session is being deleted"} -- 3281
	end -- 3281
	if isProjectTaskAdmissionClosed(session.projectRoot) then -- 3281
		return {success = false, message = "project task admission is closed"} -- 3282
	end -- 3282
	local llmConfigRes = options and options.llmConfig and ({success = true, config = options.llmConfig}) or getLLMConfig(options and options.llmConfigId) -- 3283
	if not llmConfigRes.success then -- 3283
		return {success = false, message = llmConfigRes.message} -- 3287
	end -- 3287
	local llmConfig = llmConfigRes.config -- 3289
	local llmConfigValidation = validateAgentLLMConfig(llmConfig) -- 3290
	if not llmConfigValidation.success then -- 3290
		return llmConfigValidation -- 3292
	end -- 3292
	local taskRes = (options and options.existingTaskId) ~= nil and ({success = true, taskId = options.existingTaskId}) or Tools.createTask(normalizedPrompt, taskWorkMode) -- 3294
	if not taskRes.success then -- 3294
		return {success = false, message = taskRes.message} -- 3297
	end -- 3297
	if session.currentTaskStatus == "STOPPED" or session.currentTaskStatus == "FAILED" then -- 3297
		removeContinuableTaskSummary(session) -- 3299
	end -- 3299
	local taskId = taskRes.taskId -- 3301
	if (options and options.inputId) ~= nil then -- 3301
		InputInbox.markDelivering(options.inputId, taskId) -- 3302
	end -- 3302
	followup.activeRuns[session.id] = taskId -- 3303
	local ____temp_190 -- 3304
	if (options and options.existingTaskId) == nil then -- 3304
		____temp_190 = session.currentTaskId -- 3304
	else -- 3304
		____temp_190 = nil -- 3304
	end -- 3304
	local previousTaskId = ____temp_190 -- 3304
	local useChineseResponse = getDefaultUseChineseResponse() -- 3305
	local promptMessageId -- 3306
	if existingUserMessageId ~= nil then -- 3306
		updateUserMessageForTask(existingUserMessageId, normalizedPrompt, taskId) -- 3308
		promptMessageId = existingUserMessageId -- 3309
	elseif (options and options.resumeConversation) ~= true and (options and options.persistUserMessage) ~= false then -- 3309
		promptMessageId = insertMessage( -- 3311
			session.id, -- 3311
			"user", -- 3311
			normalizedPrompt, -- 3311
			taskId, -- 3311
			options and options.displayContent -- 3311
		) -- 3311
	end -- 3311
	if (options and options.inputId) ~= nil and promptMessageId ~= nil then -- 3311
		if DB:exec("UPDATE agent.AgentSessionInput SET message_id=? WHERE id=?", {promptMessageId, options.inputId}) < 0 then -- 3311
			error( -- 3314
				__TS__New(Error, "failed to link input display"), -- 3314
				0 -- 3314
			) -- 3314
		end -- 3314
		if normalizedPrompt == "/clear" or normalizedPrompt == "/compact" then -- 3314
			InputInbox.markDelivered(options.inputId, promptMessageId) -- 3315
		end -- 3315
	end -- 3315
	local stopToken = {stopped = false} -- 3317
	activeStopTokens[taskId] = stopToken -- 3318
	setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3319
	emitAgentSessionPatch( -- 3323
		session.id, -- 3323
		__TS__ObjectAssign( -- 3323
			{session = getSessionItem(session.id)}, -- 3323
			promptMessageId ~= nil and ({message = getMessageItem(promptMessageId)}) or ({}) -- 3325
		) -- 3325
	) -- 3325
	if previousTaskId and previousTaskId ~= taskId then -- 3325
		if session.kind == "main" then -- 3325
			for ____, item in ipairs(handoffs:list(session.projectRoot, session.memoryScope)) do -- 3330
				handoffs:timelinePublished(session, item) -- 3331
			end -- 3331
		end -- 3331
		cleanupTaskHeavyData(previousTaskId) -- 3334
	end -- 3334
	activePromptRuns = activePromptRuns + 1 -- 3336
	local ____runCodingAgent_226 = runCodingAgent -- 3337
	local ____normalizedPrompt_216 = normalizedPrompt -- 3338
	local ____temp_217 = options and options.inputId -- 3339
	local ____temp_218 = { -- 3340
		pending = function() return __TS__ArrayMap( -- 3341
			__TS__ArrayFilter( -- 3341
				InputInbox.listInputs(session.id), -- 3341
				function(____, item) return item.delivery == "steer" and not item.held and item.status == "pending" end -- 3341
			), -- 3341
			function(____, item) return {id = item.id, content = item.content} end -- 3341
		) end, -- 3341
		delivered = function(id, step) return followup.delivered(session.id, taskId, id, step) end -- 3342
	} -- 3342
	local ____temp_219 = session.kind == "main" and ({ -- 3344
		pending = function() return handoffs:pending(session) end, -- 3345
		delivered = function(____, id) -- 3346
			if not handoffs:mark(session, id, "model") then -- 3346
				error( -- 3347
					__TS__New(Error, "failed to acknowledge sub-agent handoff"), -- 3347
					0 -- 3347
				) -- 3347
			end -- 3347
		end -- 3346
	}) or nil -- 3346
	local ____temp_220 = options and options.resumeConversation -- 3350
	local ____temp_221 = (options and options.existingTaskId) ~= nil -- 3351
	local ____temp_222 = options and options.initialStep -- 3352
	local ____temp_223 = options and options.initialAgentStepCount -- 3353
	local ____temp_211 -- 3354
	if (options and options.existingTaskId) ~= nil then -- 3354
		____temp_211 = getInitialTokenUsage(session) -- 3354
	else -- 3354
		____temp_211 = nil -- 3354
	end -- 3354
	____runCodingAgent_226( -- 3337
		{ -- 3337
			prompt = ____normalizedPrompt_216, -- 3338
			inputId = ____temp_217, -- 3339
			inputSource = ____temp_218, -- 3340
			handoffSource = ____temp_219, -- 3344
			resumeConversation = ____temp_220, -- 3350
			resumeTask = ____temp_221, -- 3351
			initialStep = ____temp_222, -- 3352
			initialAgentStepCount = ____temp_223, -- 3353
			initialTokenUsage = ____temp_211, -- 3354
			workDir = session.projectRoot, -- 3355
			useChineseResponse = useChineseResponse, -- 3356
			taskId = taskId, -- 3357
			sessionId = session.id, -- 3358
			memoryScope = session.memoryScope, -- 3359
			role = session.kind, -- 3360
			maxSteps = options and options.maxSteps, -- 3361
			disabledAgentTools = disabledAgentTools, -- 3362
			workMode = session.kind == "main" and (options and options.workMode or session.workMode) or "code", -- 3363
			llmConfig = llmConfig, -- 3364
			spawnSubAgent = session.kind == "main" and (function(request) return spawnSubAgentSession(__TS__ObjectAssign({}, request, {llmConfig = llmConfig})) end) or nil, -- 3365
			listSubAgents = session.kind == "main" and ____exports.listRunningSubAgents or nil, -- 3368
			publishQuestionnaire = session.kind == "main" and publishQuestionnaire or nil, -- 3371
			stopToken = stopToken, -- 3372
			onEvent = function(____, event) return applyEvent(session.id, event) end -- 3373
		}, -- 3373
		function(result) -- 3374
			return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 3374
				local ____hasReturned, ____returnValue -- 3374
				local ____try = __TS__AsyncAwaiter(function() -- 3374
					local nextSession = getSessionItem(session.id) -- 3376
					if nextSession and nextSession.kind == "sub" then -- 3376
						if __TS__StringTrim(normalizedPrompt) == "/clear" then -- 3376
							local stopped = stopClearedSubSession(nextSession, taskId) -- 3379
							if not stopped.success then -- 3379
								Log( -- 3381
									"Warn", -- 3381
									(("[AgentSession] sub session clear stop failed session=" .. tostring(nextSession.id)) .. " error=") .. stopped.message -- 3381
								) -- 3381
								emitAgentSessionPatch( -- 3382
									session.id, -- 3382
									{session = getSessionItem(session.id)} -- 3382
								) -- 3382
							end -- 3382
							__TS__Delete(activeStopTokens, taskId) -- 3386
							____hasReturned = true -- 3387
							return -- 3387
						end -- 3387
						setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3389
						emitAgentSessionPatch( -- 3390
							session.id, -- 3390
							{session = getSessionItem(session.id)} -- 3390
						) -- 3390
						local finalized = __TS__Await(finalizeSubSession( -- 3393
							nextSession, -- 3394
							taskId, -- 3395
							result.success, -- 3396
							result.message, -- 3397
							result.completion, -- 3398
							(options and options.forceSubAgentHandoff) == true, -- 3399
							stopToken.stopped == true -- 3400
						)) -- 3400
						if not finalized.success then -- 3400
							Log( -- 3403
								"Warn", -- 3403
								(("[AgentSession] sub session finalize failed session=" .. tostring(nextSession.id)) .. " error=") .. finalized.message -- 3403
							) -- 3403
						end -- 3403
						local finalizedSession = getSessionItem(session.id) -- 3405
						if finalizedSession then -- 3405
							local stopped = stopToken.stopped == true -- 3407
							local finalStatus = result.success and finalized.success and "DONE" or (stopped and "STOPPED" or "FAILED") -- 3408
							setSessionState(session.id, finalStatus, taskId, finalStatus) -- 3411
							emitAgentSessionPatch( -- 3412
								session.id, -- 3412
								{session = getSessionItem(session.id)} -- 3412
							) -- 3412
						end -- 3412
						__TS__Delete(activeStopTokens, taskId) -- 3416
						__TS__Delete(finalizingSubSessionTaskIds, taskId) -- 3417
					end -- 3417
					local fallbackSession = getSessionItem(session.id) -- 3419
					if not result.success and (not nextSession or nextSession.kind ~= "sub") and fallbackSession ~= nil and fallbackSession.currentTaskId == result.taskId and fallbackSession.currentTaskStatus == "RUNNING" then -- 3419
						applyEvent(session.id, { -- 3425
							type = "task_finished", -- 3426
							sessionId = session.id, -- 3427
							taskId = result.taskId, -- 3428
							success = false, -- 3429
							message = result.message, -- 3430
							steps = result.steps -- 3431
						}) -- 3431
					end -- 3431
				end) -- 3431
				____try = ____try.finally( -- 3431
					____try, -- 3431
					function() -- 3431
						return __TS__AsyncAwaiter(function() -- 3431
							activePromptRuns = activePromptRuns - 1 -- 3435
							followup.settle(session.id, taskId, result.success and not result.waitingForUser and not stopToken.stopped) -- 3436
						end) -- 3436
					end -- 3436
				) -- 3436
				__TS__Await(____try) -- 3375
				if ____hasReturned then -- 3375
					return ____awaiter_resolve(nil, ____returnValue) -- 3375
				end -- 3375
			end) -- 3375
		end -- 3374
	) -- 3374
	return {success = true, sessionId = session.id, taskId = taskId} -- 3439
end -- 3439
function buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3594
	local lines = {} -- 3595
	do -- 3595
		local i = 0 -- 3596
		while i < #questionnaire.schema.questions do -- 3596
			local question = questionnaire.schema.questions[i + 1] -- 3597
			local answer = __TS__ArrayFind( -- 3598
				answers, -- 3598
				function(____, item) return item.questionId == question.id end -- 3598
			) -- 3598
			local answerText = "已跳过" -- 3599
			if answer and answer.status == "answered" then -- 3599
				local parts = {} -- 3601
				do -- 3601
					local j = 0 -- 3602
					while j < #(answer.selectedOptionIds or ({})) do -- 3602
						local optionId = (answer.selectedOptionIds or ({}))[j + 1] -- 3603
						local option = __TS__ArrayFind( -- 3604
							question.options or ({}), -- 3604
							function(____, item) return item.id == optionId end -- 3604
						) -- 3604
						if option then -- 3604
							parts[#parts + 1] = option.label -- 3605
						end -- 3605
						j = j + 1 -- 3602
					end -- 3602
				end -- 3602
				if answer.otherText then -- 3602
					parts[#parts + 1] = answer.otherText -- 3607
				end -- 3607
				if answer.text then -- 3607
					parts[#parts + 1] = answer.text -- 3608
				end -- 3608
				answerText = #parts > 0 and table.concat(parts, "、") or "未填写" -- 3609
			end -- 3609
			lines[#lines + 1] = (question.prompt .. "\n") .. answerText -- 3611
			i = i + 1 -- 3596
		end -- 3596
	end -- 3596
	return table.concat(lines, "\n\n") -- 3613
end -- 3613
function ____exports.stopSessionTask(sessionId) -- 3787
	InputInbox.holdInputs(sessionId) -- 3788
	followup.publish(sessionId) -- 3789
	local session = getSessionItem(sessionId) -- 3790
	if not session or session.currentTaskId == nil then -- 3790
		return {success = false, message = "session task not found"} -- 3792
	end -- 3792
	if session.currentTaskFinalizing == true or finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3792
		return {success = false, message = "session task is finalizing"} -- 3795
	end -- 3795
	streamUpdates:clear(sessionId, session.currentTaskId, App.runningTime) -- 3797
	local normalizedSession = normalizeSessionRuntimeState(session) -- 3798
	local localControl = activeLocalAgentControls[session.currentTaskId] -- 3799
	if localControl ~= nil then -- 3799
		localControl:stop() -- 3801
		return {success = true, stopping = true} -- 3802
	end -- 3802
	local stopToken = activeStopTokens[session.currentTaskId] -- 3804
	if stopToken == nil then -- 3804
		if normalizedSession.currentTaskStatus == "STOPPED" then -- 3804
			return {success = true, recovered = true} -- 3807
		end -- 3807
		return {success = false, message = "task is not running"} -- 3809
	end -- 3809
	if stopToken.stopped then -- 3809
		return {success = true, stopping = true} -- 3812
	end -- 3812
	stopToken.stopped = true -- 3814
	stopToken.reason = getDefaultUseChineseResponse() and "用户已中断" or "stopped by user" -- 3815
	return {success = true, stopping = true} -- 3819
end -- 3787
function ____exports.listRunningSubAgents(request) -- 3902
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 3902
		local session = getSessionItem(request.sessionId) -- 3910
		if not session and request.projectRoot and request.projectRoot ~= "" then -- 3910
			session = getLatestMainSessionByProjectRoot(request.projectRoot) -- 3912
		end -- 3912
		if not session then -- 3912
			return ____awaiter_resolve(nil, {success = false, message = "session not found"}) -- 3912
		end -- 3912
		local rootSession = getRootSessionItem(session.id) -- 3917
		if not rootSession then -- 3917
			return ____awaiter_resolve(nil, {success = false, message = "root session not found"}) -- 3917
		end -- 3917
		local requestedStatus = __TS__StringTrim(sanitizeUTF8(toStr(request.status))) -- 3921
		local status = requestedStatus ~= "" and requestedStatus or "active_or_recent" -- 3922
		local limit = math.max( -- 3923
			1, -- 3923
			math.floor(tonumber(request.limit) or 5) -- 3923
		) -- 3923
		local offset = math.max( -- 3924
			0, -- 3924
			math.floor(tonumber(request.offset) or 0) -- 3924
		) -- 3924
		local query = __TS__StringTrim(sanitizeUTF8(toStr(request.query))) -- 3925
		local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE root_session_id = ? AND kind = 'sub'\n\t\tORDER BY id ASC", {rootSession.id}) or ({}) -- 3926
		local runningSessions = {} -- 3933
		do -- 3933
			local i = 0 -- 3934
			while i < #rows do -- 3934
				do -- 3934
					local current = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 3935
					if current.currentTaskStatus ~= "RUNNING" then -- 3935
						goto __continue783 -- 3937
					end -- 3937
					local spawnInfo = getSessionSpawnInfo(current) -- 3939
					runningSessions[#runningSessions + 1] = { -- 3940
						sessionId = current.id, -- 3941
						title = current.title, -- 3942
						parentSessionId = current.parentSessionId, -- 3943
						rootSessionId = current.rootSessionId, -- 3944
						status = "RUNNING", -- 3945
						currentTaskId = current.currentTaskId, -- 3946
						currentTaskStatus = current.currentTaskStatus or current.status, -- 3947
						goal = spawnInfo and spawnInfo.goal, -- 3948
						expectedOutput = spawnInfo and spawnInfo.expectedOutput, -- 3949
						filesHint = spawnInfo and spawnInfo.filesHint, -- 3950
						createdAt = current.createdAt, -- 3951
						updatedAt = current.updatedAt -- 3952
					} -- 3952
				end -- 3952
				::__continue783:: -- 3952
				i = i + 1 -- 3934
			end -- 3934
		end -- 3934
		local completedRecords = listSubAgentResultRecords(rootSession.projectRoot, rootSession.id) -- 3955
		local completedSessions = __TS__ArrayMap( -- 3956
			completedRecords, -- 3956
			function(____, record) return { -- 3956
				sessionId = record.sessionId, -- 3957
				title = record.title, -- 3958
				parentSessionId = record.parentSessionId, -- 3959
				rootSessionId = record.rootSessionId, -- 3960
				status = record.status, -- 3961
				goal = record.goal, -- 3962
				expectedOutput = record.expectedOutput, -- 3963
				filesHint = record.filesHint, -- 3964
				summary = readSubAgentResultSummary(rootSession.projectRoot, record.resultFilePath), -- 3965
				success = record.success, -- 3966
				cleared = record.cleared, -- 3967
				resultFilePath = record.resultFilePath, -- 3968
				artifactDir = record.artifactDir, -- 3969
				finishedAt = record.finishedAt, -- 3970
				createdAt = record.createdAtTs, -- 3971
				updatedAt = record.finishedAtTs -- 3972
			} end -- 3972
		) -- 3972
		local merged = {} -- 3974
		if status == "running" then -- 3974
			merged = runningSessions -- 3976
		elseif status == "done" then -- 3976
			merged = __TS__ArrayFilter( -- 3978
				completedSessions, -- 3978
				function(____, item) return item.status == "DONE" end -- 3978
			) -- 3978
		elseif status == "failed" then -- 3978
			merged = __TS__ArrayFilter( -- 3980
				completedSessions, -- 3980
				function(____, item) return item.status == "FAILED" end -- 3980
			) -- 3980
		elseif status == "stopped" then -- 3980
			merged = __TS__ArrayFilter( -- 3982
				completedSessions, -- 3982
				function(____, item) return item.status == "STOPPED" end -- 3982
			) -- 3982
		elseif status == "all" then -- 3982
			merged = __TS__ArrayConcat(runningSessions, completedSessions) -- 3984
		else -- 3984
			local runningKeys = {} -- 3986
			do -- 3986
				local i = 0 -- 3987
				while i < #runningSessions do -- 3987
					runningKeys[getSubAgentDisplayKey(runningSessions[i + 1])] = true -- 3988
					i = i + 1 -- 3987
				end -- 3987
			end -- 3987
			local latestCompletedByKey = {} -- 3990
			do -- 3990
				local i = 0 -- 3991
				while i < #completedSessions do -- 3991
					do -- 3991
						local item = completedSessions[i + 1] -- 3992
						local key = getSubAgentDisplayKey(item) -- 3993
						if runningKeys[key] then -- 3993
							goto __continue798 -- 3995
						end -- 3995
						local current = latestCompletedByKey[key] -- 3997
						if current == nil or item.updatedAt > current.updatedAt then -- 3997
							latestCompletedByKey[key] = item -- 3999
						end -- 3999
					end -- 3999
					::__continue798:: -- 3999
					i = i + 1 -- 3991
				end -- 3991
			end -- 3991
			local latestCompleted = {} -- 4002
			for ____, item in pairs(latestCompletedByKey) do -- 4003
				latestCompleted[#latestCompleted + 1] = item -- 4004
			end -- 4004
			merged = __TS__ArrayConcat(runningSessions, latestCompleted) -- 4006
		end -- 4006
		if query ~= "" then -- 4006
			merged = __TS__ArrayFilter( -- 4009
				merged, -- 4009
				function(____, item) return containsNormalizedText(item.title, query) or containsNormalizedText(item.goal or "", query) or containsNormalizedText(item.summary or "", query) end -- 4009
			) -- 4009
		end -- 4009
		__TS__ArraySort( -- 4015
			merged, -- 4015
			function(____, a, b) -- 4015
				if a.status == "RUNNING" and b.status ~= "RUNNING" then -- 4015
					return -1 -- 4016
				end -- 4016
				if a.status ~= "RUNNING" and b.status == "RUNNING" then -- 4016
					return 1 -- 4017
				end -- 4017
				if a.status == "RUNNING" or b.status == "RUNNING" then -- 4017
					return a.updatedAt > b.updatedAt and -1 or (a.updatedAt < b.updatedAt and 1 or 0) -- 4019
				end -- 4019
				return a.updatedAt > b.updatedAt and -1 or (a.updatedAt < b.updatedAt and 1 or 0) -- 4021
			end -- 4015
		) -- 4015
		local paged = __TS__ArraySlice(merged, offset, offset + limit) -- 4023
		return ____awaiter_resolve(nil, { -- 4023
			success = true, -- 4025
			rootSessionId = rootSession.id, -- 4026
			maxConcurrent = MAX_CONCURRENT_SUB_AGENTS, -- 4027
			status = status, -- 4028
			limit = limit, -- 4029
			offset = offset, -- 4030
			hasMore = offset + limit < #merged, -- 4031
			sessions = paged -- 4032
		}) -- 4032
	end) -- 4032
end -- 3902
QUESTIONNAIRE_DIR = ".agent/questionnaire" -- 294
PENDING_QUESTIONNAIRE_FILE = "pending.json" -- 295
SPAWN_INFO_FILE = "SPAWN.json" -- 296
local PENDING_HANDOFF_DIR = "pending-handoffs" -- 297
MAX_CONCURRENT_SUB_AGENTS = 4 -- 298
SUB_AGENT_MEMORY_ENTRY_MAX_CHARS = 1200 -- 299
SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS = 5 -- 300
activeStopTokens = {} -- 352
followup = { -- 355
	activeRuns = {}, -- 356
	deleting = {}, -- 357
	pendingWakes = 0, -- 358
	configs = {}, -- 359
	recovered = {}, -- 360
	bindings = {}, -- 361
	publish = nil, -- 362
	recover = nil, -- 363
	delivered = nil, -- 364
	dispatch = nil, -- 365
	settle = nil, -- 366
	submit = nil -- 367
} -- 367
followup.publish = function(sessionId) -- 372
	emitAgentSessionPatch( -- 373
		sessionId, -- 373
		{session = getSessionItem(sessionId)} -- 373
	) -- 373
end -- 372
followup.recover = function(session) -- 375
	if followup.recovered[session.id] or followup.activeRuns[session.id] then -- 375
		return -- 376
	end -- 376
	followup.recovered[session.id] = true -- 377
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 378
	local history = storage:readSessionState().messages -- 379
	for ____, input in ipairs(InputInbox.listInputs(session.id)) do -- 380
		local message = __TS__ArrayFind( -- 381
			history, -- 381
			function(____, item) return item.inputId == input.id end -- 381
		) -- 381
		if message then -- 381
			followup.delivered(session.id, message.taskId or session.currentTaskId or 0, input.id, message.afterStep or 0) -- 382
		end -- 382
	end -- 382
	InputInbox.recoverInputs(session.id) -- 384
end -- 375
followup.delivered = function(sessionId, taskId, inputId, step) -- 386
	local input = InputInbox.getInput(sessionId, inputId) -- 387
	if not input or input.status == "delivered" then -- 387
		return -- 388
	end -- 388
	local receipt = queryOne("SELECT message_id FROM agent.AgentSessionInput WHERE id=?", {inputId}) -- 389
	local messageId = type(receipt and receipt[1]) == "number" and receipt[1] > 0 and receipt[1] or nil -- 390
	if not messageId then -- 390
		if not DB:transaction({ -- 390
			{ -- 393
				("INSERT INTO " .. TABLE_MESSAGE) .. "(session_id,task_id,role,content,display_content,created_at,updated_at) VALUES(?,?,'user',?,'',?,?)", -- 393
				{{ -- 393
					sessionId, -- 393
					taskId, -- 393
					input.content, -- 393
					now(), -- 393
					now() -- 393
				}} -- 393
			}, -- 393
			{"UPDATE agent.AgentSessionInput SET message_id=last_insert_rowid(),delivered_step=?,status='delivered' WHERE id=?", {{step, inputId}}} -- 394
		}) then -- 394
			error( -- 395
				__TS__New(Error, "failed to commit input display"), -- 395
				0 -- 395
			) -- 395
		end -- 395
		local saved = queryOne("SELECT message_id FROM agent.AgentSessionInput WHERE id=?", {inputId}) -- 396
		messageId = saved and saved[1] -- 397
	else -- 397
		InputInbox.markDelivered(inputId, messageId, step) -- 398
	end -- 398
	__TS__Delete(followup.configs, inputId) -- 399
	emitAgentSessionPatch( -- 400
		sessionId, -- 400
		{ -- 400
			session = getSessionItem(sessionId), -- 400
			message = getMessageItem(messageId) -- 400
		} -- 400
	) -- 400
end -- 386
followup.dispatch = function(sessionId) -- 402
	local session = getSessionItem(sessionId) -- 403
	if not session or followup.activeRuns[sessionId] ~= nil or session.currentTaskFinalizing or getPendingQuestionnaire(sessionId) or followup.deleting[getSessionRootId(session)] or isProjectTaskAdmissionClosed(session.projectRoot) or session.currentTaskStatus == "RUNNING" then -- 403
		return nil -- 405
	end -- 405
	local input = InputInbox.listInputs(sessionId)[1] -- 406
	if input == nil then -- 406
		__TS__Delete(followup.bindings, sessionId) -- 407
		return nil -- 407
	end -- 407
	if input.held or input.status ~= "pending" then -- 407
		return nil -- 408
	end -- 408
	local binding = followup.bindings[sessionId] -- 409
	if binding == nil then -- 409
		InputInbox.holdInputs(sessionId) -- 410
		followup.publish(sessionId) -- 410
		return nil -- 410
	end -- 410
	local options = input.options -- 411
	local result -- 412
	if type(options.localAgentConfigId) == "number" then -- 412
		result = startLocalPrompt(sessionId, input.content, options.localAgentConfigId, input.id) -- 414
	else -- 414
		local ____startImmediatePrompt_6 = startImmediatePrompt -- 416
		local ____array_5 = __TS__SparseArrayNew(sessionId, input.content, options.disabledAgentTools, options.workMode) -- 416
		local ____options_llmConfigId_4 = options.llmConfigId -- 417
		if ____options_llmConfigId_4 == nil then -- 417
			____options_llmConfigId_4 = binding.llmConfigId -- 417
		end -- 417
		__TS__SparseArrayPush( -- 417
			____array_5, -- 417
			____options_llmConfigId_4, -- 417
			followup.configs[input.id] or binding.llmConfig, -- 417
			options.maxSteps, -- 417
			input.id -- 417
		) -- 417
		result = ____startImmediatePrompt_6(__TS__SparseArraySpread(____array_5)) -- 416
	end -- 416
	if not result.success then -- 416
		InputInbox.holdInputs(sessionId) -- 419
		followup.publish(sessionId) -- 419
	end -- 419
	return result -- 420
end -- 402
followup.settle = function(sessionId, taskId, succeeded) -- 422
	if followup.activeRuns[sessionId] ~= taskId then -- 422
		return -- 423
	end -- 423
	__TS__Delete(followup.activeRuns, sessionId) -- 424
	if not succeeded then -- 424
		InputInbox.holdInputs(sessionId) -- 425
	else -- 425
		DB:exec("UPDATE agent.AgentSessionInput SET delivery='queue' WHERE session_id=? AND status='pending'", {sessionId}) -- 428
	end -- 428
	followup.publish(sessionId) -- 430
	if succeeded then -- 430
		followup.pendingWakes = followup.pendingWakes + 1 -- 432
		Director.systemScheduler:schedule(function() -- 433
			do -- 433
				local ____try, ____error = pcall(function() -- 433
					followup.dispatch(sessionId) -- 433
				end) -- 433
				do -- 433
					followup.pendingWakes = followup.pendingWakes - 1 -- 433
				end -- 433
				if not ____try then -- 433
					error(____error, 0) -- 433
				end -- 433
			end -- 433
			return true -- 433
		end) -- 433
	end -- 433
end -- 422
function ____exports.sendLocalPrompt(sessionId, prompt, localAgentConfigId, submission) -- 441
	local ____opt_7 = getSessionItem(sessionId) -- 441
	if (____opt_7 and ____opt_7.kind) ~= "main" then -- 441
		return {success = false, message = "local Agent only supports main sessions"} -- 442
	end -- 442
	local id = tonumber(localAgentConfigId) -- 443
	if not id then -- 443
		return {success = false, message = "invalid local Agent config"} -- 444
	end -- 444
	return followup.submit( -- 445
		sessionId, -- 445
		prompt, -- 445
		{localAgentConfigId = id}, -- 445
		{localAgentConfigId = id}, -- 445
		submission -- 445
	) -- 445
end -- 441
followup.submit = function(sessionId, prompt, options, binding, submission) -- 447
	if submission ~= nil and type(submission) ~= "table" then -- 447
		return {success = false, message = "invalid input submission"} -- 448
	end -- 448
	local session = getSessionItem(sessionId) -- 449
	if not session then -- 449
		return {success = false, message = "session not found"} -- 450
	end -- 450
	if followup.deleting[getSessionRootId(session)] then -- 450
		return {success = false, message = "session is being deleted"} -- 451
	end -- 451
	if isProjectTaskAdmissionClosed(session.projectRoot) then -- 451
		return {success = false, message = "project task admission is closed"} -- 452
	end -- 452
	if session.kind ~= "main" then -- 452
		return startImmediatePrompt( -- 453
			sessionId, -- 453
			prompt, -- 453
			options.disabledAgentTools, -- 453
			options.workMode, -- 453
			options.llmConfigId, -- 453
			binding.llmConfig, -- 453
			options.maxSteps -- 453
		) -- 453
	end -- 453
	if (submission and submission.delivery) ~= nil and submission.delivery ~= "steer" and submission.delivery ~= "queue" then -- 453
		return {success = false, message = "invalid input delivery"} -- 454
	end -- 454
	if (submission and submission.requestId) ~= nil and (type(submission.requestId) ~= "string" or #submission.requestId > 128 or submission.requestId == "") then -- 454
		return {success = false, message = "invalid input request ID"} -- 455
	end -- 455
	do -- 455
		local function ____catch(____error) -- 455
			return true, { -- 504
				success = false, -- 504
				message = tostring(____error) -- 504
			} -- 504
		end -- 504
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 504
			followup.recover(session) -- 457
			followup.bindings[sessionId] = binding -- 458
			if submission and submission.action then -- 458
				if submission.action == "resume" and binding.llmConfig then -- 458
					for ____, item in ipairs(InputInbox.listInputs(sessionId)) do -- 461
						followup.configs[item.id] = binding.llmConfig -- 461
					end -- 461
				end -- 461
				InputInbox.mutateInput( -- 463
					sessionId, -- 463
					submission, -- 463
					normalizePromptTextSafe(prompt) -- 463
				) -- 463
				if submission.action == "cancel" and submission.inputId ~= nil then -- 463
					__TS__Delete(followup.configs, submission.inputId) -- 464
				end -- 464
				followup.publish(sessionId) -- 465
				local next = followup.dispatch(sessionId) -- 466
				return true, next or ({success = true, sessionId = sessionId, taskId = session.currentTaskId or 0}) -- 467
			end -- 467
			if getPendingQuestionnaire(sessionId) then -- 467
				return true, {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 469
			end -- 469
			if binding.localAgentConfigId ~= nil then -- 469
				local config = LocalAgent.getConfig(binding.localAgentConfigId) -- 471
				if not (config and config.verifiedAt) then -- 471
					return true, {success = false, message = "local Agent config is not verified"} -- 472
				end -- 472
			else -- 472
				local resolved = binding.llmConfig and ({success = true, config = binding.llmConfig}) or getLLMConfig(binding.llmConfigId) -- 474
				if not resolved.success then -- 474
					return true, {success = false, message = resolved.message} -- 475
				end -- 475
				local valid = validateAgentLLMConfig(resolved.config) -- 476
				if not valid.success then -- 476
					return true, valid -- 477
				end -- 477
			end -- 477
			local content = normalizePromptTextSafe(prompt) -- 479
			if content == "" then -- 479
				return true, {success = false, message = "prompt is empty"} -- 480
			end -- 480
			local pending = InputInbox.listInputs(sessionId) -- 481
			if followup.activeRuns[sessionId] == nil and session.currentTaskStatus ~= "RUNNING" and not session.currentTaskFinalizing and #pending == 0 then -- 481
				return true, binding.localAgentConfigId ~= nil and startLocalPrompt(sessionId, content, binding.localAgentConfigId) or startImmediatePrompt( -- 486
					sessionId, -- 488
					content, -- 488
					options.disabledAgentTools, -- 488
					options.workMode, -- 488
					options.llmConfigId, -- 489
					binding.llmConfig, -- 489
					options.maxSteps -- 489
				) -- 489
			end -- 489
			local requestId = submission and submission.requestId or (((("input-" .. tostring(sessionId)) .. "-") .. tostring(os.time())) .. "-") .. tostring(math.random(1, 1000000000)) -- 491
			local ____temp_21 = followup.activeRuns[sessionId] ~= nil -- 492
			if ____temp_21 then -- 492
				local ____opt_19 = activeStopTokens[session.currentTaskId or -1] -- 492
				____temp_21 = not (____opt_19 and ____opt_19.stopped) -- 492
			end -- 492
			local isActive = ____temp_21 -- 492
			local delivery = content ~= "/clear" and content ~= "/compact" and isActive and not binding.localAgentConfigId and (submission and submission.delivery) == "steer" and "steer" or "queue" -- 493
			local wasPaused = __TS__ArraySome( -- 494
				pending, -- 494
				function(____, item) return item.held end -- 494
			) -- 494
			local ____InputInbox_admitInput_27 = InputInbox.admitInput -- 495
			local ____sessionId_25 = sessionId -- 495
			local ____options_26 = options -- 495
			local ____temp_24 -- 495
			if delivery == "steer" then -- 495
				____temp_24 = session.currentTaskId -- 495
			else -- 495
				____temp_24 = nil -- 495
			end -- 495
			local input = ____InputInbox_admitInput_27( -- 495
				____sessionId_25, -- 495
				content, -- 495
				delivery, -- 495
				requestId, -- 495
				____options_26, -- 495
				____temp_24 -- 495
			) -- 495
			if wasPaused and delivery == "queue" then -- 495
				InputInbox.holdInputs(sessionId) -- 496
			end -- 496
			if input.status == "delivered" or input.status == "cancelled" then -- 496
				return true, {success = true, sessionId = sessionId, taskId = input.taskId or session.currentTaskId or 0} -- 497
			end -- 497
			if binding.llmConfig then -- 497
				followup.configs[input.id] = binding.llmConfig -- 498
			end -- 498
			local next = followup.dispatch(sessionId) -- 499
			if not next then -- 499
				followup.publish(sessionId) -- 502
			end -- 502
			return true, next or ({success = true, sessionId = sessionId, taskId = session.currentTaskId or 0}) -- 503
		end) -- 503
		if not ____try then -- 503
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 503
		end -- 503
		if ____hasReturned then -- 503
			return ____returnValue -- 456
		end -- 456
	end -- 456
end -- 447
activeLocalAgentControls = {} -- 506
finalizingSubSessionTaskIds = {} -- 507
activePromptRuns = 0 -- 508
streamUpdates = __TS__New( -- 510
	StreamUpdates, -- 510
	function(sessionId, taskId, step, value) -- 510
		local ____opt_28 = getSessionItem(sessionId) -- 510
		if (____opt_28 and ____opt_28.currentTaskId) ~= taskId then -- 510
			return -- 511
		end -- 511
		upsertStep( -- 512
			sessionId, -- 512
			taskId, -- 512
			step, -- 512
			"message", -- 512
			{status = "RUNNING", reason = value.content, reasoningContent = value.reasoningContent} -- 512
		) -- 512
		emitAgentSessionPatch( -- 515
			sessionId, -- 515
			{step = getStepItem(sessionId, taskId, step)} -- 515
		) -- 515
	end -- 510
) -- 510
streamFlushScheduled = false -- 517
--- Runtime ownership, including asynchronous completion after task status changes.
function ____exports.isRuntimeIdle() -- 530
	return followup.pendingWakes == 0 and activePromptRuns == 0 and #__TS__ObjectKeys(activeStopTokens) == 0 and #__TS__ObjectKeys(activeLocalAgentControls) == 0 and #__TS__ObjectKeys(finalizingSubSessionTaskIds) == 0 -- 531
end -- 530
SESSION_SELECT_COLUMNS = "id, project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_id, current_task_status, created_at, updated_at, metrics_json, work_mode" -- 536
now = function() return os.time() end -- 537
local function getTaskPrompt(taskId) -- 1072
	local row = queryOne(("SELECT prompt FROM " .. TABLE_TASK) .. " WHERE id = ?", {taskId}) -- 1073
	if not row or type(row[1]) ~= "string" then -- 1073
		return nil -- 1074
	end -- 1074
	return toStr(row[1]) -- 1075
end -- 1072
local function rebaseProjectRoot(projectRoot, oldRoot, newRoot) -- 1227
	if projectRoot == oldRoot then -- 1227
		return newRoot -- 1229
	end -- 1229
	for ____, separator in ipairs({"/", "\\"}) do -- 1231
		local prefix = oldRoot .. separator -- 1232
		if __TS__StringStartsWith(projectRoot, prefix) then -- 1232
			return newRoot .. __TS__StringSlice(projectRoot, #oldRoot) -- 1234
		end -- 1234
	end -- 1234
	return nil -- 1237
end -- 1227
handoffs = { -- 1457
	dir = function(self, projectRoot, memoryScope) -- 1458
		return Path(projectRoot, ".agent", memoryScope, PENDING_HANDOFF_DIR) -- 1459
	end, -- 1458
	write = function(self, projectRoot, memoryScope, value) -- 1461
		local dir = handoffs:dir(projectRoot, memoryScope) -- 1462
		if not Content:exist(dir) then -- 1462
			ensureDirRecursive(dir) -- 1464
		end -- 1464
		local path = Path(dir, value.id .. ".json") -- 1466
		if Content:exist(path) then -- 1466
			return true -- 1467
		end -- 1467
		local sequence = 1 -- 1468
		for ____, pending in ipairs(handoffs:list(projectRoot, memoryScope)) do -- 1469
			sequence = math.max(sequence, (pending.sequence or 0) + 1) -- 1470
		end -- 1470
		local text = safeJsonEncode(__TS__ObjectAssign({}, value, {sequence = sequence})) -- 1472
		if not text then -- 1472
			return false -- 1473
		end -- 1473
		local content = text .. "\n" -- 1474
		local tempPath = path .. ".tmp" -- 1475
		if not Content:save(tempPath, content) or not Content:move(tempPath, path) then -- 1475
			Content:remove(tempPath) -- 1477
			return false -- 1478
		end -- 1478
		Tools.sendWebIDEFileUpdate(path, true, content) -- 1480
		return true -- 1481
	end, -- 1461
	list = function(self, projectRoot, memoryScope) -- 1483
		local dir = handoffs:dir(projectRoot, memoryScope) -- 1484
		if not Content:exist(dir) or not Content:isdir(dir) then -- 1484
			return {} -- 1485
		end -- 1485
		local items = {} -- 1486
		for ____, rawPath in ipairs(Content:getFiles(dir)) do -- 1487
			do -- 1487
				local path = Content:isAbsolutePath(rawPath) and rawPath or Path(dir, rawPath) -- 1488
				if not __TS__StringEndsWith(path, ".json") or not Content:exist(path) then -- 1488
					goto __continue310 -- 1489
				end -- 1489
				local text = Content:load(path) -- 1490
				if type(text) ~= "string" or __TS__StringTrim(text) == "" then -- 1490
					goto __continue310 -- 1491
				end -- 1491
				local obj = safeJsonDecode(text) -- 1492
				if not obj or __TS__ArrayIsArray(obj) or type(obj) ~= "table" then -- 1492
					goto __continue310 -- 1493
				end -- 1493
				local value = obj -- 1494
				local sourceTaskId = tonumber(value.sourceTaskId) -- 1495
				local sourceSessionId = tonumber(value.sourceSessionId) -- 1496
				local id = sanitizeUTF8(toStr(value.id)) -- 1497
				local sourceTitle = sanitizeUTF8(toStr(value.sourceTitle)) -- 1498
				local message = sanitizeUTF8(toStr(value.message)) -- 1499
				local prompt = sanitizeUTF8(toStr(value.prompt)) -- 1500
				local goal = sanitizeUTF8(toStr(value.goal)) -- 1501
				local createdAt = sanitizeUTF8(toStr(value.createdAt)) -- 1502
				if not (sourceTaskId and sourceTaskId > 0) or not (sourceSessionId and sourceSessionId > 0) or id == "" or Path:getFilename(path) ~= id .. ".json" or createdAt == "" then -- 1502
					goto __continue310 -- 1505
				end -- 1505
				local ____id_66 = id -- 1508
				local ____sourceSessionId_67 = sourceSessionId -- 1509
				local ____sourceTitle_68 = sourceTitle -- 1510
				local ____sourceTaskId_69 = sourceTaskId -- 1511
				local ____message_70 = message -- 1512
				local ____prompt_71 = prompt -- 1513
				local ____goal_72 = goal -- 1514
				local ____sanitizeUTF8_result_73 = sanitizeUTF8(toStr(value.expectedOutput)) -- 1515
				local ____temp_74 = __TS__ArrayIsArray(value.filesHint) and __TS__ArrayMap( -- 1516
					__TS__ArrayFilter( -- 1517
						value.filesHint, -- 1517
						function(____, item) return type(item) == "string" end -- 1517
					), -- 1517
					function(____, item) return sanitizeUTF8(item) end -- 1517
				) or ({}) -- 1517
				local ____temp_75 = value.success == true -- 1519
				local ____temp_65 -- 1520
				if value.status == "DONE" or value.status == "STOPPED" or value.status == "FAILED" then -- 1520
					____temp_65 = value.status -- 1520
				else -- 1520
					____temp_65 = nil -- 1520
				end -- 1520
				items[#items + 1] = { -- 1507
					id = ____id_66, -- 1508
					sourceSessionId = ____sourceSessionId_67, -- 1509
					sourceTitle = ____sourceTitle_68, -- 1510
					sourceTaskId = ____sourceTaskId_69, -- 1511
					message = ____message_70, -- 1512
					prompt = ____prompt_71, -- 1513
					goal = ____goal_72, -- 1514
					expectedOutput = ____sanitizeUTF8_result_73, -- 1515
					filesHint = ____temp_74, -- 1516
					success = ____temp_75, -- 1519
					status = ____temp_65, -- 1520
					resultFilePath = sanitizeUTF8(toStr(value.resultFilePath)), -- 1521
					artifactDir = sanitizeUTF8(toStr(value.artifactDir)), -- 1522
					finishedAt = sanitizeUTF8(toStr(value.finishedAt)), -- 1523
					changeSet = decodeChangeSetSummary(value.changeSet), -- 1524
					handoffEvidence = decodeHandoffEvidence(value.handoffEvidence), -- 1525
					memoryEntry = decodeSubAgentMemoryEntry(value.memoryEntry), -- 1526
					completion = value.completion and not __TS__ArrayIsArray(value.completion) and type(value.completion) == "table" and normalizeAgentCompletionReport(value.completion) or nil, -- 1527
					createdAt = createdAt, -- 1530
					sequence = type(value.sequence) == "number" and value.sequence or nil -- 1531
				} -- 1531
			end -- 1531
			::__continue310:: -- 1531
		end -- 1531
		__TS__ArraySort( -- 1534
			items, -- 1534
			function(____, a, b) -- 1534
				local bySequence = (a.sequence or 0) - (b.sequence or 0) -- 1535
				if bySequence ~= 0 then -- 1535
					return bySequence -- 1536
				end -- 1536
				local left = (a.createdAt .. ":") .. a.id -- 1537
				local right = (b.createdAt .. ":") .. b.id -- 1538
				return left < right and -1 or (left > right and 1 or 0) -- 1539
			end -- 1534
		) -- 1534
		return items -- 1541
	end, -- 1483
	remove = function(self, projectRoot, memoryScope, id) -- 1543
		local path = Path( -- 1544
			handoffs:dir(projectRoot, memoryScope), -- 1544
			id .. ".json" -- 1544
		) -- 1544
		if Content:exist(path) then -- 1544
			if Content:remove(path) then -- 1544
				Tools.sendWebIDEFileUpdate(path, false, "") -- 1547
			end -- 1547
		end -- 1547
	end, -- 1543
	receipt = function(self, session, id, sink) -- 1551
		return Path( -- 1552
			handoffs:dir(session.projectRoot, session.memoryScope), -- 1552
			(id .. ".") .. sink -- 1552
		) -- 1552
	end, -- 1551
	mark = function(self, session, id, sink) -- 1554
		local receipt = handoffs:receipt(session, id, sink) -- 1555
		if not Content:exist(receipt) and not Content:save(receipt, "delivered") then -- 1555
			return false -- 1556
		end -- 1556
		local model = handoffs:receipt(session, id, "model") -- 1557
		local timeline = handoffs:receipt(session, id, "timeline") -- 1558
		if Content:exist(model) and Content:exist(timeline) then -- 1558
			handoffs:remove(session.projectRoot, session.memoryScope, id) -- 1560
			local path = Path( -- 1561
				handoffs:dir(session.projectRoot, session.memoryScope), -- 1561
				id .. ".json" -- 1561
			) -- 1561
			if not Content:exist(path) then -- 1561
				Content:remove(model) -- 1563
				Content:remove(timeline) -- 1564
			end -- 1564
		end -- 1564
		return true -- 1567
	end, -- 1554
	pending = function(self, session) -- 1569
		return __TS__ArrayMap( -- 1570
			__TS__ArrayFilter( -- 1570
				handoffs:list(session.projectRoot, session.memoryScope), -- 1570
				function(____, item) return not Content:exist(handoffs:receipt(session, item.id, "model")) end -- 1571
			), -- 1571
			function(____, item) -- 1572
				local ____encodeJson_110 = encodeJson -- 1573
				local ____item_sourceSessionId_104 = item.sourceSessionId -- 1574
				local ____item_sourceTaskId_105 = item.sourceTaskId -- 1575
				local ____clipTextToTokenBudget_result_106 = clipTextToTokenBudget(item.sourceTitle, 64) -- 1576
				local ____item_status_79 = item.status -- 1577
				if ____item_status_79 == nil then -- 1577
					local ____temp_78 -- 1577
					if item.success == true then -- 1577
						____temp_78 = "DONE" -- 1577
					else -- 1577
						local ____opt_76 = item.completion -- 1577
						____temp_78 = (____opt_76 and ____opt_76.outcome) == "partial" and "STOPPED" or "FAILED" -- 1577
					end -- 1577
					____item_status_79 = ____temp_78 -- 1577
				end -- 1577
				local ____opt_80 = item.completion -- 1577
				local ____temp_107 = ____opt_80 and ____opt_80.outcome -- 1578
				local ____clipTextToTokenBudget_result_108 = clipTextToTokenBudget(item.message, 450) -- 1579
				local ____opt_82 = item.handoffEvidence -- 1579
				if ____opt_82 ~= nil then -- 1579
					local ____opt_83 = item.handoffEvidence -- 1579
					if ____opt_83 ~= nil then -- 1579
						local ____opt_84 = item.handoffEvidence -- 1579
						____opt_83 = __TS__ArraySlice(____opt_84 and ____opt_84.modifiedFiles, 0, 8) -- 1579
					end -- 1579
					____opt_82 = __TS__ArrayMap( -- 1579
						____opt_83, -- 1579
						function(____, path) return clipTextToTokenBudget(path, 64) end -- 1581
					) -- 1581
				end -- 1581
				local ____opt_90 = item.handoffEvidence -- 1581
				local ____opt_88 = ____opt_90 and ____opt_90.lastBuild -- 1581
				local ____temp_109 = ____opt_88 and ____opt_88.result -- 1582
				local ____opt_92 = item.completion -- 1582
				if ____opt_92 ~= nil then -- 1582
					local ____opt_93 = item.completion -- 1582
					if ____opt_93 ~= nil then -- 1582
						local ____opt_94 = item.completion -- 1582
						____opt_93 = __TS__ArraySlice(____opt_94 and ____opt_94.validation, 0, 5) -- 1582
					end -- 1582
					____opt_92 = __TS__ArrayMap( -- 1582
						____opt_93, -- 1582
						function(____, entry) return { -- 1583
							kind = entry.kind, -- 1584
							result = entry.result, -- 1585
							evidence = __TS__ArrayMap( -- 1586
								__TS__ArraySlice(entry.evidence, 0, 2), -- 1586
								function(____, text) return clipTextToTokenBudget(text, 64) end -- 1586
							) -- 1586
						} end -- 1586
					) -- 1586
				end -- 1586
				local ____opt_98 = item.completion -- 1586
				if ____opt_98 ~= nil then -- 1586
					local ____opt_99 = item.completion -- 1586
					if ____opt_99 ~= nil then -- 1586
						local ____opt_100 = item.completion -- 1586
						____opt_99 = __TS__ArraySlice(____opt_100 and ____opt_100.knownIssues, 0, 4) -- 1586
					end -- 1586
					____opt_98 = __TS__ArrayMap( -- 1586
						____opt_99, -- 1586
						function(____, text) return clipTextToTokenBudget(text, 80) end -- 1588
					) -- 1588
				end -- 1588
				local result = table.concat( -- 1573
					__TS__StringSplit( -- 1573
						____encodeJson_110({ -- 1573
							sourceSessionId = ____item_sourceSessionId_104, -- 1574
							sourceTaskId = ____item_sourceTaskId_105, -- 1575
							title = ____clipTextToTokenBudget_result_106, -- 1576
							status = ____item_status_79, -- 1577
							outcome = ____temp_107, -- 1578
							summary = ____clipTextToTokenBudget_result_108, -- 1579
							changedFiles = ____opt_82, -- 1580
							lastBuild = ____temp_109, -- 1582
							validation = ____opt_92, -- 1583
							openIssues = ____opt_98, -- 1588
							resultFilePath = item.resultFilePath -- 1589
						}), -- 1589
						"<" -- 1590
					), -- 1590
					"\\u003c" -- 1590
				) -- 1590
				return { -- 1591
					id = (("sub_" .. tostring(item.sourceSessionId)) .. "_") .. tostring(item.sourceTaskId), -- 1592
					queueId = item.id, -- 1593
					content = ("<sub-agent-handoff>\n" .. result) .. "\n</sub-agent-handoff>" -- 1594
				} -- 1594
			end -- 1572
		) -- 1572
	end, -- 1569
	timelinePublished = function(self, session, item) -- 1598
		if not Content:exist(handoffs:receipt(session, item.id, "timeline")) and not handoffs:hasTimelineStep(session.id, item.sourceTaskId) then -- 1598
			return false -- 1600
		end -- 1600
		if not handoffs:mark(session, item.id, "timeline") then -- 1600
			Log("Warn", "[AgentSession] failed to acknowledge sub-agent handoff timeline id=" .. item.id) -- 1602
		end -- 1602
		return true -- 1604
	end, -- 1598
	hasTimelineStep = function(self, sessionId, sourceTaskId) -- 1606
		return queryOne(("SELECT id FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND tool = 'sub_agent_handoff'\n\t\t\t\tAND json_extract(result_json, '$.sourceTaskId') = ?\n\t\t\tLIMIT 1", {sessionId, sourceTaskId}) ~= nil -- 1607
	end -- 1606
} -- 1606
local function clearSessionAfterMessage(sessionId, message) -- 1850
	local removedStepRows = queryRows(((("SELECT id FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id IN (\n\t\t\tSELECT DISTINCT task_id FROM ") .. TABLE_MESSAGE) .. "\n\t\t\tWHERE session_id = ? AND id >= ? AND task_id > 0\n\t\t)", {sessionId, sessionId, message.id}) or ({}) -- 1851
	local removedStepIds = {} -- 1859
	do -- 1859
		local i = 0 -- 1860
		while i < #removedStepRows do -- 1860
			local row = removedStepRows[i + 1] -- 1861
			if type(row[1]) == "number" then -- 1861
				removedStepIds[#removedStepIds + 1] = row[1] -- 1863
			end -- 1863
			i = i + 1 -- 1860
		end -- 1860
	end -- 1860
	DB:exec(((("DELETE FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id IN (\n\t\t\tSELECT DISTINCT task_id FROM ") .. TABLE_MESSAGE) .. "\n\t\t\tWHERE session_id = ? AND id >= ? AND task_id > 0\n\t\t)", {sessionId, sessionId, message.id}) -- 1866
	DB:exec(("DELETE FROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND id > ?", {sessionId, message.id}) -- 1874
	return removedStepIds -- 1879
end -- 1850
local function truncatePersistedSessionBeforeLatestUserPrompt(session) -- 1882
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 1883
	local persisted = storage:readSessionState() -- 1884
	local userIndex = -1 -- 1885
	do -- 1885
		local i = #persisted.messages - 1 -- 1886
		while i >= 0 do -- 1886
			if isTaskInstruction(persisted.messages[i + 1]) then -- 1886
				userIndex = i -- 1888
				break -- 1889
			end -- 1889
			i = i - 1 -- 1886
		end -- 1886
	end -- 1886
	if userIndex < 0 then -- 1886
		return -- 1892
	end -- 1892
	local ____array_117 = __TS__SparseArrayNew(table.unpack(__TS__ArraySlice(persisted.messages, 0, userIndex))) -- 1892
	__TS__SparseArrayPush( -- 1892
		____array_117, -- 1892
		table.unpack(__TS__ArrayFilter( -- 1895
			__TS__ArraySlice(persisted.messages, userIndex + 1), -- 1895
			function(____, message) return message.handoffId ~= nil end -- 1895
		)) -- 1895
	) -- 1895
	local messages = {__TS__SparseArraySpread(____array_117)} -- 1893
	local lastConsolidatedIndex = math.min(persisted.lastConsolidatedIndex, userIndex) -- 1897
	local carryMessageIndex = type(persisted.carryMessageIndex) == "number" and persisted.carryMessageIndex >= 0 and persisted.carryMessageIndex < lastConsolidatedIndex and persisted.carryMessageIndex or nil -- 1898
	storage:writeSessionState(messages, lastConsolidatedIndex, carryMessageIndex) -- 1903
end -- 1882
local function listCurrentTaskCheckpoints(sessionId) -- 1915
	local session = getSessionItem(sessionId) -- 1916
	local taskId = session and session.currentTaskId -- 1917
	return taskId ~= nil and Tools.listCheckpoints(taskId) or ({}) -- 1918
end -- 1915
local function getAgentStepCount(sessionId, taskId) -- 2025
	local row = queryOne(("SELECT COUNT(*) FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ?\n\t\t\tAND tool NOT IN (?, ?, ?, ?, ?)", { -- 2026
		sessionId, -- 2031
		taskId, -- 2032
		"compress_memory", -- 2033
		"merge_memory", -- 2034
		"sub_agent_handoff", -- 2035
		"questionnaire_answer", -- 2036
		"message" -- 2037
	}) -- 2037
	return row and type(row[1]) == "number" and math.max(0, row[1]) or 0 -- 2040
end -- 2025
local function appendSystemStep(sessionId, taskId, tool, _systemType, reason, result, params, status) -- 2043
	if status == nil then -- 2043
		status = "DONE" -- 2051
	end -- 2051
	local step = getNextStepNumber(sessionId, taskId) -- 2053
	upsertStep( -- 2054
		sessionId, -- 2054
		taskId, -- 2054
		step, -- 2054
		tool, -- 2054
		{status = status, reason = reason, params = params, result = result} -- 2054
	) -- 2054
	return getStepItem(sessionId, taskId, step) -- 2060
end -- 2043
local function sanitizeStoredSteps(sessionId) -- 2127
	DB:exec( -- 2128
		((((((((("UPDATE " .. TABLE_STEP) .. "\n\t\tSET status = (\n\t\t\tCASE (\n\t\t\t\tSELECT status FROM ") .. TABLE_TASK) .. "\n\t\t\t\tWHERE id = ") .. TABLE_STEP) .. ".task_id\n\t\t\t)\n\t\t\t\tWHEN 'STOPPED' THEN 'STOPPED'\n\t\t\t\tELSE 'FAILED'\n\t\t\tEND\n\t\t),\n\t\tupdated_at = ?\n\t\tWHERE session_id = ?\n\t\t\tAND status IN ('PENDING', 'RUNNING')\n\t\t\tAND COALESCE((\n\t\t\t\tSELECT status FROM ") .. TABLE_TASK) .. "\n\t\t\t\tWHERE id = ") .. TABLE_STEP) .. ".task_id\n\t\t\t), '') <> 'RUNNING'", -- 2128
		{ -- 2146
			now(), -- 2146
			sessionId -- 2146
		} -- 2146
	) -- 2146
end -- 2127
--- Independent main, eager history copy, and current files. Provenance is never task ancestry.
-- SESSION.jsonl is also the durable inherited context for a future fresh CLI bootstrap.
-- Rebuild from visible history deliberately: raw retained SESSION/current memory can contain
-- later compressed facts, interleaved inputs, or in-place assistant updates.
function ____exports.forkSession(sessionId, messageId) -- 2495
	local ready = requireAgentStorage() -- 2496
	if not ready.success then -- 2496
		return ready -- 2497
	end -- 2497
	local source = getSessionItem(sessionId) -- 2498
	if not source or source.kind ~= "main" then -- 2498
		return {success = false, message = "source main session not found"} -- 2499
	end -- 2499
	if followup.deleting[sessionId] then -- 2499
		return {success = false, message = "session is being deleted"} -- 2500
	end -- 2500
	local rows = queryRows(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n  FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ? AND id <= ? ORDER BY id ASC", {sessionId, messageId}) or ({}) -- 2501
	if #rows == 0 or rows[#rows][1] ~= messageId then -- 2501
		return {success = false, message = "fork message not found in source session"} -- 2503
	end -- 2503
	if #rows > 999 then -- 2503
		return {success = false, message = "fork history exceeds retained context capacity; choose an earlier message"} -- 2505
	end -- 2505
	local messages = __TS__ArrayMap( -- 2506
		rows, -- 2506
		function(____, row) return rowToMessage(row) end -- 2506
	) -- 2506
	local chosen = messages[#messages] -- 2507
	local created = ____exports.createSession(source.projectRoot, source.title .. " (fork)", true) -- 2508
	if not created.success then -- 2508
		return created -- 2509
	end -- 2509
	local destination = created.session -- 2510
	do -- 2510
		local function ____catch(____error) -- 2510
			____exports.deleteSession(destination.id) -- 2548
			return true, { -- 2549
				success = false, -- 2549
				message = "failed to fork conversation: " .. tostring(____error) -- 2549
			} -- 2549
		end -- 2549
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 2549
			local context = __TS__ArrayMap( -- 2512
				messages, -- 2512
				function(____, message) -- 2512
					local content = message.content -- 2513
					if message.role == "assistant" and message.taskId ~= nil then -- 2513
						local task = queryOne(("SELECT status FROM " .. TABLE_TASK) .. " WHERE id = ?", {message.taskId}) -- 2517
						if task and task[1] ~= "RUNNING" and task[1] ~= "WAITING_USER" then -- 2517
							local steps = queryRows(("SELECT tool, status, reason, result_json FROM " .. TABLE_STEP) .. "\n      WHERE session_id = ? AND task_id = ? AND status IN ('DONE', 'FAILED', 'STOPPED') ORDER BY step ASC", {source.id, message.taskId}) or ({}) -- 2519
							local transcript = __TS__ArrayMap( -- 2521
								steps, -- 2521
								function(____, step) -- 2521
									local result = toStr(step[4]) -- 2522
									if step[1] == "local_agent_message" then -- 2522
										local decoded = safeJsonDecode(result) -- 2525
										local record = decoded -- 2526
										result = record and type(record.transcript) == "string" and record.transcript or "" -- 2527
									end -- 2527
									return (((((toStr(step[1]) .. " [") .. toStr(step[2])) .. "]: ") .. toStr(step[3])) .. "\n") .. result -- 2529
								end -- 2521
							) -- 2521
							if #transcript > 0 then -- 2521
								content = content .. "\n\nHistorical completed tool activity (reference text only):\n" .. table.concat(transcript, "\n\n") -- 2531
							end -- 2531
						end -- 2531
					end -- 2531
					return {role = message.role, content = content} -- 2534
				end -- 2512
			) -- 2512
			local targetStorage = __TS__New(DualLayerStorage, destination.projectRoot, destination.memoryScope) -- 2536
			targetStorage:writeSessionState( -- 2537
				{ -- 2537
					{role = "user", content = "Historical fork reference: continue on CURRENT project files. Completed actions below are inert history; unfinished tool calls, pending inputs, and old running tasks were omitted. No previous task is running in this conversation."}, -- 2537
					table.unpack(context) -- 2537
				}, -- 2537
				0 -- 2537
			) -- 2537
			local fork = { -- 2538
				sourceSessionId = source.id, -- 2538
				sourceMessageId = chosen.id, -- 2538
				sourceTitle = source.title, -- 2539
				sourceMessageRole = chosen.role, -- 2539
				sourceMessagePreview = string.sub(chosen.content, 1, 240), -- 2539
				createdAt = now(), -- 2540
				contextFormat = "visible-transcript-v1" -- 2540
			} -- 2540
			local encoded = safeJsonEncode(fork) -- 2541
			if encoded == nil or not Content:save( -- 2541
				Path(destination.projectRoot, ".agent", destination.memoryScope, "FORK.json"), -- 2542
				encoded -- 2542
			) then -- 2542
				error( -- 2542
					__TS__New(Error, "failed to persist fork provenance"), -- 2542
					0 -- 2542
				) -- 2542
			end -- 2542
			for ____, message in ipairs(messages) do -- 2543
				insertMessage( -- 2543
					destination.id, -- 2543
					message.role, -- 2543
					message.content, -- 2543
					nil, -- 2543
					message.displayContent -- 2543
				) -- 2543
			end -- 2543
			local session = getSessionItem(destination.id) -- 2544
			if not session then -- 2544
				error( -- 2545
					__TS__New(Error, "failed to read fork session"), -- 2545
					0 -- 2545
				) -- 2545
			end -- 2545
			return true, {success = true, session = session} -- 2546
		end) -- 2546
		if not ____try then -- 2546
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 2546
		end -- 2546
		if ____hasReturned then -- 2546
			return ____returnValue -- 2511
		end -- 2511
	end -- 2511
end -- 2495
function ____exports.listSessions(projectRoot) -- 2553
	local storage = requireAgentStorage() -- 2554
	if not storage.success then -- 2554
		return storage -- 2555
	end -- 2555
	if not isValidProjectRoot(projectRoot) then -- 2555
		return {success = false, message = "invalid projectRoot"} -- 2556
	end -- 2556
	local sessions = __TS__ArrayMap( -- 2557
		queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main' ORDER BY updated_at DESC, id DESC", {projectRoot}) or ({}), -- 2557
		function(____, row) return restorePendingQuestionnaireState(rowToSession(row)).session end -- 2561
	) -- 2561
	return {success = true, sessions = sessions} -- 2562
end -- 2553
function ____exports.deleteSessionsByProjectRoot(projectRoot) -- 2694
	if projectRoot == "" or not Content:isAbsolutePath(projectRoot) then -- 2694
		return {success = false, message = "invalid projectRoot"} -- 2696
	end -- 2696
	local rows = queryRows(("SELECT id FROM " .. TABLE_SESSION) .. " WHERE project_root = ?", {projectRoot}) or ({}) -- 2698
	for ____, row in ipairs(rows) do -- 2699
		local sessionId = type(row[1]) == "number" and row[1] or 0 -- 2700
		if sessionId > 0 then -- 2700
			deleteSessionRecords(sessionId) -- 2702
		end -- 2702
	end -- 2702
	return {success = true, deleted = #rows} -- 2705
end -- 2694
--- Own only this main's task tree until every runner has actually returned.
function ____exports.beginSessionDeletion(sessionId) -- 2762
	local owner = getSessionItem(sessionId) -- 2763
	if not owner or owner.kind ~= "main" then -- 2763
		return {success = false, message = "main session not found"} -- 2764
	end -- 2764
	if followup.deleting[sessionId] then -- 2764
		return {success = false, message = "session is being deleted"} -- 2765
	end -- 2765
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. " WHERE id = ? OR (root_session_id = ? AND kind = 'sub')", {sessionId, sessionId}) -- 2766
	if not rows then -- 2766
		return {success = false, message = "failed to inspect session tree"} -- 2767
	end -- 2767
	local sessions = __TS__ArrayMap( -- 2768
		rows, -- 2768
		function(____, row) return rowToSession(row) end -- 2768
	) -- 2768
	followup.deleting[sessionId] = true -- 2769
	for ____, session in ipairs(sessions) do -- 2770
		InputInbox.holdInputs(session.id) -- 2770
	end -- 2770
	local closed = false -- 2771
	local function poll() -- 2772
		if closed then -- 2772
			return {success = false, message = "deletion handle closed"} -- 2773
		end -- 2773
		local pending = false -- 2774
		for ____, original in ipairs(sessions) do -- 2775
			do -- 2775
				local current = getSessionItem(original.id) or original -- 2778
				local taskId = followup.activeRuns[original.id] or current.currentTaskId -- 2779
				if taskId == nil then -- 2779
					goto __continue541 -- 2780
				end -- 2780
				if finalizingSubSessionTaskIds[taskId] then -- 2780
					pending = true -- 2781
					goto __continue541 -- 2781
				end -- 2781
				if followup.activeRuns[original.id] ~= nil or activeStopTokens[taskId] ~= nil or activeLocalAgentControls[taskId] ~= nil then -- 2781
					pending = true -- 2783
					if activeStopTokens[taskId] == nil and activeLocalAgentControls[taskId] == nil then -- 2783
						goto __continue541 -- 2784
					end -- 2784
					local stopped = ____exports.stopSessionTask(original.id) -- 2785
					if not stopped.success then -- 2785
						return {success = false, message = stopped.message} -- 2786
					end -- 2786
				end -- 2786
			end -- 2786
			::__continue541:: -- 2786
		end -- 2786
		return {success = true, quiescent = not pending} -- 2789
	end -- 2772
	return { -- 2791
		success = true, -- 2792
		poll = poll, -- 2793
		finish = function() -- 2794
			local state = poll() -- 2795
			if not state.success then -- 2795
				return state -- 2796
			end -- 2796
			if not state.quiescent then -- 2796
				return {success = false, message = "session task tree is still stopping"} -- 2797
			end -- 2797
			return ____exports.deleteSession(sessionId) -- 2798
		end, -- 2794
		close = function() -- 2800
			if not closed then -- 2800
				closed = true -- 2800
				__TS__Delete(followup.deleting, sessionId) -- 2800
			end -- 2800
		end -- 2800
	} -- 2800
end -- 2762
function ____exports.renameSessionsByProjectRoot(oldRoot, newRoot) -- 2804
	if oldRoot == "" or newRoot == "" or not Content:isAbsolutePath(oldRoot) or not Content:isAbsolutePath(newRoot) then -- 2804
		return {success = false, message = "invalid projectRoot"} -- 2806
	end -- 2806
	local rows = queryRows("SELECT id, project_root, root_session_id FROM " .. TABLE_SESSION) or ({}) -- 2808
	local renamed = 0 -- 2809
	for ____, row in ipairs(rows) do -- 2810
		local sessionId = type(row[1]) == "number" and row[1] or 0 -- 2811
		local projectRoot = toStr(row[2]) -- 2812
		local nextProjectRoot = rebaseProjectRoot(projectRoot, oldRoot, newRoot) -- 2813
		if sessionId > 0 and nextProjectRoot then -- 2813
			local rootSessionId = type(row[3]) == "number" and row[3] > 0 and row[3] or sessionId -- 2815
			DB:exec( -- 2816
				("UPDATE " .. TABLE_SESSION) .. " SET project_root = ?, title = ?, updated_at = ? WHERE id = ?", -- 2816
				{ -- 2818
					nextProjectRoot, -- 2818
					Path:getFilename(nextProjectRoot), -- 2818
					now(), -- 2818
					sessionId -- 2818
				} -- 2818
			) -- 2818
			renamed = renamed + 1 -- 2820
		end -- 2820
	end -- 2820
	return {success = true, renamed = renamed} -- 2823
end -- 2804
function ____exports.getSession(sessionId, view) -- 2826
	local session = getSessionItem(sessionId) -- 2827
	if not session then -- 2827
		return {success = false, message = "session not found"} -- 2829
	end -- 2829
	if followup.activeRuns[sessionId] == nil then -- 2829
		followup.recover(session) -- 2831
	end -- 2831
	local restored = restorePendingQuestionnaireState(session) -- 2832
	local normalizedSession = normalizeSessionRuntimeState(restored.session) -- 2833
	local ____opt_145 = getSessionItem(sessionId) -- 2833
	normalizedSession.pendingInputs = ____opt_145 and ____opt_145.pendingInputs -- 2834
	local relatedSessions = listRelatedSessions(sessionId) -- 2835
	sanitizeStoredSteps(sessionId) -- 2836
	local firstMessageId = 0 -- 2837
	local hasEarlierMessages = false -- 2838
	if view then -- 2838
		local limit = math.max( -- 2840
			1, -- 2840
			math.min( -- 2840
				1000, -- 2840
				math.floor(view.recentRounds) -- 2840
			) -- 2840
		) -- 2840
		local requests = queryRows(("SELECT m.id FROM " .. TABLE_MESSAGE) .. " AS m WHERE m.session_id = ? AND m.role = 'user'\n    AND NOT EXISTS (SELECT 1 FROM agent.AgentSessionInput i WHERE i.message_id=m.id AND i.delivery='steer')\n\t\t\tORDER BY m.id DESC LIMIT ?", {sessionId, limit + 1}) or ({}) -- 2841
		if #requests > limit then -- 2841
			firstMessageId = requests[limit][1] -- 2847
			hasEarlierMessages = true -- 2848
		end -- 2848
	end -- 2848
	local messages = queryRows(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n\t\tFROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND id >= ?\n\t\tORDER BY id ASC", {sessionId, firstMessageId}) or ({}) -- 2851
	local steps = queryRows(((("SELECT id, session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at\n\t\tFROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ?\n\t\t\t") .. (view and view.currentTaskStepsOnly and "AND task_id = ?" or "")) .. "\n\t\t\tAND NOT (status IN ('FAILED', 'STOPPED') AND result_json = '')\n\t\tORDER BY task_id DESC, step ASC", view and view.currentTaskStepsOnly and ({sessionId, normalizedSession.currentTaskId or 0}) or ({sessionId})) or ({}) -- 2858
	local ____relatedSessions_152 = relatedSessions -- 2870
	local ____temp_151 -- 2871
	if normalizedSession.kind == "sub" then -- 2871
		____temp_151 = getSessionSpawnInfo(normalizedSession) -- 2871
	else -- 2871
		____temp_151 = nil -- 2871
	end -- 2871
	return { -- 2867
		success = true, -- 2868
		session = normalizedSession, -- 2869
		relatedSessions = ____relatedSessions_152, -- 2870
		spawnInfo = ____temp_151, -- 2871
		messages = __TS__ArrayMap( -- 2872
			messages, -- 2872
			function(____, row) return rowToMessage(row) end -- 2872
		), -- 2872
		hasEarlierMessages = hasEarlierMessages, -- 2873
		steps = __TS__ArrayMap( -- 2874
			steps, -- 2874
			function(____, row) return rowToStep(row) end -- 2874
		), -- 2874
		checkpoints = listCurrentTaskCheckpoints(sessionId), -- 2875
		pendingQuestionnaire = restored.questionnaire, -- 2876
		hasActivePlan = Content:exist(Path( -- 2877
			normalizedSession.projectRoot, -- 2877
			AgentRuntimePolicy.getAgentPlanFile(normalizedSession.memoryScope) -- 2877
		)) and Content:exist(Path( -- 2877
			normalizedSession.projectRoot, -- 2878
			AgentRuntimePolicy.getAgentProgressFile(normalizedSession.memoryScope) -- 2878
		)) -- 2878
	} -- 2878
end -- 2826
function ____exports.setWorkMode(sessionId, workMode) -- 2882
	local session = getSessionItem(sessionId) -- 2883
	if not session then -- 2883
		return {success = false, message = "session not found"} -- 2884
	end -- 2884
	if session.kind ~= "main" then -- 2884
		return {success = false, message = "Plan mode is only available for main sessions"} -- 2885
	end -- 2885
	if workMode ~= "code" and workMode ~= "plan" then -- 2885
		return {success = false, message = "invalid work mode"} -- 2886
	end -- 2886
	local normalizedSession = normalizeSessionRuntimeState(session) -- 2887
	if normalizedSession.currentTaskStatus == "RUNNING" or normalizedSession.currentTaskStatus == "WAITING_USER" then -- 2887
		return {success = false, message = "work mode cannot change while the session is running or waiting for user feedback"} -- 2889
	end -- 2889
	if getPendingQuestionnaire(sessionId) then -- 2889
		return {success = false, message = "complete the pending questionnaire before changing work mode"} -- 2892
	end -- 2892
	if normalizedSession.workMode ~= workMode then -- 2892
		DB:exec( -- 2895
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 2895
			{ -- 2895
				workMode, -- 2895
				now(), -- 2895
				sessionId -- 2895
			} -- 2895
		) -- 2895
	end -- 2895
	local updated = getSessionItem(sessionId) -- 2897
	emitAgentSessionPatch(sessionId, {session = updated}) -- 2898
	return { -- 2899
		success = true, -- 2899
		session = updated or __TS__ObjectAssign({}, normalizedSession, {workMode = workMode}) -- 2899
	} -- 2899
end -- 2882
function ____exports.continuePrompt(sessionId, disabledAgentTools, llmConfigId, llmConfig) -- 3202
	local session = getSessionItem(sessionId) -- 3203
	if session and followup.deleting[getSessionRootId(session)] then -- 3203
		return {success = false, message = "session is being deleted"} -- 3204
	end -- 3204
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3204
		return {success = false, message = "project task admission is closed"} -- 3205
	end -- 3205
	if not session then -- 3205
		return {success = false, message = "session not found"} -- 3207
	end -- 3207
	if getPendingQuestionnaire(sessionId) then -- 3207
		return {success = false, message = "complete the pending questionnaire before continuing"} -- 3209
	end -- 3209
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3209
		return {success = false, message = "session task is finalizing"} -- 3211
	end -- 3211
	if session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] ~= nil then -- 3211
		return {success = false, message = "session task is still stopping"} -- 3214
	end -- 3214
	if session.currentTaskStatus ~= "FAILED" and session.currentTaskStatus ~= "STOPPED" then -- 3214
		return {success = false, message = "session task is not continuable"} -- 3217
	end -- 3217
	if session.currentTaskId == nil then -- 3217
		return {success = false, message = "session task not found"} -- 3220
	end -- 3220
	local resolved = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3222
	if not resolved.success then -- 3222
		return {success = false, message = resolved.message} -- 3223
	end -- 3223
	followup.recover(session) -- 3224
	local previousBinding = followup.bindings[sessionId] -- 3225
	followup.bindings[sessionId] = {llmConfig = resolved.config, llmConfigId = llmConfigId} -- 3226
	local taskId = session.currentTaskId -- 3227
	local result = startPromptTask( -- 3228
		session, -- 3229
		"", -- 3230
		nil, -- 3231
		normalizeDisabledAgentTools(disabledAgentTools), -- 3232
		{ -- 3233
			workMode = session.workMode, -- 3234
			persistUserMessage = false, -- 3235
			resumeConversation = true, -- 3236
			existingTaskId = taskId, -- 3237
			initialStep = math.max( -- 3238
				0, -- 3238
				getNextStepNumber(session.id, taskId) - 1 -- 3238
			), -- 3238
			initialAgentStepCount = 0, -- 3242
			llmConfigId = llmConfigId, -- 3243
			llmConfig = resolved.config -- 3244
		} -- 3244
	) -- 3244
	if result.success then -- 3244
		for ____, input in ipairs(InputInbox.listInputs(sessionId)) do -- 3250
			followup.configs[input.id] = resolved.config -- 3250
		end -- 3250
		InputInbox.mutateInput(sessionId, {action = "resume"}, "") -- 3251
		followup.publish(sessionId) -- 3252
	elseif previousBinding ~= nil then -- 3252
		followup.bindings[sessionId] = previousBinding -- 3253
	else -- 3253
		__TS__Delete(followup.bindings, sessionId) -- 3254
	end -- 3254
	return result -- 3255
end -- 3202
function ____exports.finishSubSessionHandoff(sessionId, llmConfigId) -- 3442
	local session = getSessionItem(sessionId) -- 3443
	if not session then -- 3443
		return {success = false, message = "session not found"} -- 3445
	end -- 3445
	if session.kind ~= "sub" then -- 3445
		return {success = false, message = "only sub-agent sessions can be ended with handoff"} -- 3448
	end -- 3448
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3448
		return {success = false, message = "session task is finalizing"} -- 3451
	end -- 3451
	local normalizedSession = normalizeSessionRuntimeState(session) -- 3453
	if normalizedSession.currentTaskStatus == "RUNNING" or session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] ~= nil then -- 3453
		return {success = false, message = "stop the running sub-agent task before ending it with handoff"} -- 3458
	end -- 3458
	if normalizedSession.currentTaskStatus ~= "STOPPED" and normalizedSession.currentTaskStatus ~= "FAILED" then -- 3458
		return {success = false, message = "only stopped or failed sub-agent sessions can be ended with handoff"} -- 3461
	end -- 3461
	local disabledAgentTools = AgentToolRegistry.getAllowedToolsForRole("sub") -- 3463
	local prompt = getDefaultUseChineseResponse() and "请结束当前子任务并给出最终总结。不要再调用任何工具；用纯文本如实总结已完成内容、文件变更、验证状态和剩余问题。" or "End this sub task now and hand off the work already completed. Do not continue implementation, reading, searching, building, or validation. Use plain text only, without tools, to summarize completed work, file changes, validation status, and remaining issues from evidence already present in this session. Use outcome partial when unfinished, and do not claim unverified work as complete." -- 3464
	return startPromptTask( -- 3467
		session, -- 3467
		prompt, -- 3467
		nil, -- 3467
		disabledAgentTools, -- 3467
		{maxSteps = 1, forceSubAgentHandoff = true, llmConfigId = llmConfigId} -- 3467
	) -- 3467
end -- 3442
function ____exports.resendPrompt(sessionId, messageId, prompt, disabledAgentTools, workMode, llmConfigId) -- 3474
	local session = getSessionItem(sessionId) -- 3475
	if session and followup.deleting[getSessionRootId(session)] then -- 3475
		return {success = false, message = "session is being deleted"} -- 3476
	end -- 3476
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3476
		return {success = false, message = "project task admission is closed"} -- 3477
	end -- 3477
	if not session then -- 3477
		return {success = false, message = "session not found"} -- 3479
	end -- 3479
	if #InputInbox.listInputs(sessionId) > 0 then -- 3479
		return {success = false, message = "finish or remove pending messages before editing task history"} -- 3481
	end -- 3481
	if getPendingQuestionnaire(sessionId) then -- 3481
		return {success = false, message = "complete the pending questionnaire before resending a prompt"} -- 3482
	end -- 3482
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3482
		return {success = false, message = "session task is finalizing"} -- 3484
	end -- 3484
	if session.currentTaskStatus == "RUNNING" and session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] then -- 3484
		return {success = false, message = "session task is still running"} -- 3487
	end -- 3487
	local message = getMessageItem(messageId) -- 3489
	if not message or message.sessionId ~= sessionId or message.role ~= "user" then -- 3489
		return {success = false, message = "message not found"} -- 3491
	end -- 3491
	local latestUserRow = queryOne(("SELECT m.id FROM " .. TABLE_MESSAGE) .. " AS m\n  WHERE m.session_id = ? AND m.role = ? AND NOT EXISTS (\n   SELECT 1 FROM agent.AgentSessionInput i WHERE i.message_id=m.id AND i.delivery='steer')\n  ORDER BY m.id DESC LIMIT 1", {sessionId, "user"}) -- 3493
	local latestUserMessageId = latestUserRow and type(latestUserRow[1]) == "number" and latestUserRow[1] or 0 -- 3500
	if latestUserMessageId ~= messageId then -- 3500
		return {success = false, message = "only the latest user prompt can be edited"} -- 3502
	end -- 3502
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 3504
	if normalizedPrompt == "" then -- 3504
		return {success = false, message = "prompt is empty"} -- 3506
	end -- 3506
	local nextWorkMode = session.kind == "main" and normalizeWorkMode(workMode, session.workMode) or "code" -- 3508
	if session.workMode ~= nextWorkMode then -- 3508
		DB:exec( -- 3510
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 3510
			{ -- 3510
				nextWorkMode, -- 3510
				now(), -- 3510
				session.id -- 3510
			} -- 3510
		) -- 3510
		session.workMode = nextWorkMode -- 3511
	end -- 3511
	local removedStepIds = clearSessionAfterMessage(sessionId, message) -- 3513
	truncatePersistedSessionBeforeLatestUserPrompt(session) -- 3514
	local result = startPromptTask( -- 3515
		session, -- 3515
		normalizedPrompt, -- 3515
		messageId, -- 3515
		normalizeDisabledAgentTools(disabledAgentTools), -- 3515
		{workMode = nextWorkMode, llmConfigId = llmConfigId} -- 3515
	) -- 3515
	if result.success and #removedStepIds > 0 then -- 3515
		emitAgentSessionPatch(sessionId, {removedStepIds = removedStepIds}) -- 3517
	end -- 3517
	return result -- 3519
end -- 3474
local function buildQuestionnaireResumeQuery(questionnaire, answers, status) -- 3524
	if status == "dismissed" then -- 3524
		return ("用户关闭了 Plan 模式调查问卷“" .. questionnaire.schema.title) .. "”，没有作答。请把未作答视为用户反馈并继续当前任务；不要机械地重复同一份问卷。" -- 3530
	end -- 3530
	return (("用户提交了 Plan 模式调查问卷“" .. questionnaire.schema.title) .. "”的回答。\n\n") .. buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3532
end -- 3524
local function buildQuestionnaireAnswerResult(questionnaire, answers, status) -- 3535
	if status == "dismissed" then -- 3535
		return { -- 3541
			success = true, -- 3542
			status = "dismissed", -- 3543
			source = "user", -- 3544
			questionnaireId = questionnaire.id, -- 3545
			title = questionnaire.schema.title, -- 3546
			answers = {}, -- 3547
			responses = {}, -- 3548
			displayText = "用户关闭了调查问卷，未作答。", -- 3549
			guidance = "The user dismissed this questionnaire without answering. Treat that as authoritative feedback and continue with reasonable assumptions where possible. Do not repeat the same questionnaire mechanically; ask again only when a materially different unresolved decision prevents useful progress." -- 3550
		} -- 3550
	end -- 3550
	local responses = {} -- 3553
	do -- 3553
		local i = 0 -- 3554
		while i < #questionnaire.schema.questions do -- 3554
			do -- 3554
				local question = questionnaire.schema.questions[i + 1] -- 3555
				local answer = __TS__ArrayFind( -- 3556
					answers, -- 3556
					function(____, item) return item.questionId == question.id end -- 3556
				) -- 3556
				if not answer or answer.status == "skipped" then -- 3556
					responses[#responses + 1] = {questionId = question.id, prompt = question.prompt, status = "skipped"} -- 3558
					goto __continue693 -- 3563
				end -- 3563
				local selectedOptionLabels = {} -- 3565
				do -- 3565
					local j = 0 -- 3566
					while j < #(answer.selectedOptionIds or ({})) do -- 3566
						local optionId = (answer.selectedOptionIds or ({}))[j + 1] -- 3567
						local option = __TS__ArrayFind( -- 3568
							question.options or ({}), -- 3568
							function(____, item) return item.id == optionId end -- 3568
						) -- 3568
						if option then -- 3568
							selectedOptionLabels[#selectedOptionLabels + 1] = option.label -- 3569
						end -- 3569
						j = j + 1 -- 3566
					end -- 3566
				end -- 3566
				responses[#responses + 1] = { -- 3571
					questionId = question.id, -- 3572
					prompt = question.prompt, -- 3573
					status = "answered", -- 3574
					selectedOptionIds = answer.selectedOptionIds or ({}), -- 3575
					selectedOptionLabels = selectedOptionLabels, -- 3576
					otherText = answer.otherText, -- 3577
					text = answer.text -- 3578
				} -- 3578
			end -- 3578
			::__continue693:: -- 3578
			i = i + 1 -- 3554
		end -- 3554
	end -- 3554
	local ____questionnaire_id_234 = questionnaire.id -- 3585
	local ____questionnaire_schema_title_235 = questionnaire.schema.title -- 3586
	local ____answers_236 = answers -- 3587
	local ____responses_237 = responses -- 3588
	local ____buildQuestionnaireFeedbackDisplay_result_238 = buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3589
	local ____AgentRuntimePolicy_getAgentPlanFile_229 = AgentRuntimePolicy.getAgentPlanFile -- 3590
	local ____opt_227 = getSessionItem(questionnaire.sessionId) -- 3590
	local ____AgentRuntimePolicy_getAgentPlanFile_229_result_233 = ____AgentRuntimePolicy_getAgentPlanFile_229(____opt_227 and ____opt_227.memoryScope) -- 3590
	local ____AgentRuntimePolicy_getAgentProgressFile_232 = AgentRuntimePolicy.getAgentProgressFile -- 3590
	local ____opt_230 = getSessionItem(questionnaire.sessionId) -- 3590
	return { -- 3581
		success = true, -- 3582
		status = "answered", -- 3583
		source = "user", -- 3584
		questionnaireId = ____questionnaire_id_234, -- 3585
		title = ____questionnaire_schema_title_235, -- 3586
		answers = ____answers_236, -- 3587
		responses = ____responses_237, -- 3588
		displayText = ____buildQuestionnaireFeedbackDisplay_result_238, -- 3589
		guidance = ((("These questionnaire answers were submitted by the user and are authoritative. Incorporate them into " .. ____AgentRuntimePolicy_getAgentPlanFile_229_result_233) .. " and ") .. ____AgentRuntimePolicy_getAgentProgressFile_232(____opt_230 and ____opt_230.memoryScope)) .. " before finish; use ask_user again only if a material product decision remains unresolved." -- 3590
	} -- 3590
end -- 3535
local function replaceQuestionnaireToolResult(session, questionnaire, answers, status) -- 3616
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 3622
	local persisted = storage:readSessionState() -- 3623
	local messages = __TS__ArraySlice(persisted.messages) -- 3624
	local toolResultIndex = -1 -- 3625
	local existingResult -- 3626
	do -- 3626
		local i = #messages - 1 -- 3627
		while i >= 0 do -- 3627
			do -- 3627
				local message = messages[i + 1] -- 3628
				if message.role ~= "tool" or message.name ~= "ask_user" or type(message.content) ~= "string" then -- 3628
					goto __continue713 -- 3629
				end -- 3629
				local decoded = safeJsonDecode(message.content) -- 3630
				if not decoded or __TS__ArrayIsArray(decoded) or type(decoded) ~= "table" then -- 3630
					goto __continue713 -- 3631
				end -- 3631
				local row = decoded -- 3632
				if row.questionnaireId ~= questionnaire.id then -- 3632
					goto __continue713 -- 3633
				end -- 3633
				toolResultIndex = i -- 3634
				existingResult = row -- 3635
				break -- 3636
			end -- 3636
			::__continue713:: -- 3636
			i = i - 1 -- 3627
		end -- 3627
	end -- 3627
	local result = buildQuestionnaireAnswerResult(questionnaire, answers, status) -- 3638
	local guidance = {} -- 3639
	if type(existingResult and existingResult.guidance) == "string" and __TS__StringTrim(existingResult.guidance) ~= "" then -- 3639
		guidance[#guidance + 1] = existingResult.guidance -- 3641
	end -- 3641
	if type(result.guidance) == "string" and __TS__ArrayIndexOf(guidance, result.guidance) < 0 then -- 3641
		guidance[#guidance + 1] = result.guidance -- 3644
	end -- 3644
	result.guidance = table.concat(guidance, "\n") -- 3646
	if toolResultIndex < 0 then -- 3646
		messages[#messages + 1] = { -- 3648
			role = "user", -- 3649
			content = "Questionnaire response recovered after its original tool result was compacted:\n" .. encodeJson(result) -- 3650
		} -- 3650
		toolResultIndex = #messages - 1 -- 3652
	else -- 3652
		messages[toolResultIndex + 1] = __TS__ObjectAssign( -- 3654
			{}, -- 3654
			messages[toolResultIndex + 1], -- 3655
			{content = encodeJson(result)} -- 3654
		) -- 3654
	end -- 3654
	local pairStartIndex = toolResultIndex -- 3660
	local toolCallId = messages[toolResultIndex + 1].tool_call_id -- 3661
	if toolCallId and toolCallId ~= "" then -- 3661
		do -- 3661
			local i = toolResultIndex - 1 -- 3663
			while i >= 0 do -- 3663
				do -- 3663
					local message = messages[i + 1] -- 3664
					if message.role ~= "assistant" or not message.tool_calls then -- 3664
						goto __continue723 -- 3665
					end -- 3665
					if __TS__ArraySome( -- 3665
						message.tool_calls, -- 3666
						function(____, call) return call.id == toolCallId end -- 3666
					) then -- 3666
						pairStartIndex = i -- 3667
						break -- 3668
					end -- 3668
				end -- 3668
				::__continue723:: -- 3668
				i = i - 1 -- 3663
			end -- 3663
		end -- 3663
	end -- 3663
	local lastConsolidatedIndex = toolResultIndex < persisted.lastConsolidatedIndex and math.min(persisted.lastConsolidatedIndex, pairStartIndex) or persisted.lastConsolidatedIndex -- 3672
	local carryMessageIndex = type(persisted.carryMessageIndex) == "number" and persisted.carryMessageIndex < lastConsolidatedIndex and persisted.carryMessageIndex or nil -- 3675
	storage:writeSessionState(messages, lastConsolidatedIndex, carryMessageIndex) -- 3679
	upsertStep( -- 3681
		session.id, -- 3681
		questionnaire.taskId, -- 3681
		questionnaire.step, -- 3681
		"ask_user", -- 3681
		{status = "DONE", result = result} -- 3681
	) -- 3681
	local answerStep = getNextStepNumber(session.id, questionnaire.taskId) -- 3685
	upsertStep( -- 3686
		session.id, -- 3686
		questionnaire.taskId, -- 3686
		answerStep, -- 3686
		"questionnaire_answer", -- 3686
		{status = "DONE", result = result} -- 3686
	) -- 3686
	return {success = true, answerStep = answerStep, result = result} -- 3690
end -- 3616
function ____exports.cancelQuestionnaire(sessionId, questionnaireId, llmConfigId, llmConfig) -- 3693
	local session = getSessionItem(sessionId) -- 3694
	if session and followup.deleting[getSessionRootId(session)] then -- 3694
		return {success = false, message = "session is being deleted"} -- 3695
	end -- 3695
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3695
		return {success = false, message = "project task admission is closed"} -- 3696
	end -- 3696
	if not session then -- 3696
		return {success = false, message = "session not found"} -- 3697
	end -- 3697
	if session.kind ~= "main" then -- 3697
		return {success = false, message = "questionnaires are only available for main sessions"} -- 3698
	end -- 3698
	local questionnaire = getPendingQuestionnaire(sessionId) -- 3699
	if not questionnaire or questionnaire.id ~= questionnaireId then -- 3699
		return {success = false, message = "pending questionnaire not found or already handled"} -- 3701
	end -- 3701
	local llmConfigRes = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3703
	if not llmConfigRes.success then -- 3703
		return {success = false, message = llmConfigRes.message} -- 3704
	end -- 3704
	if not removePendingQuestionnaire(session) then -- 3704
		return {success = false, message = "failed to consume questionnaire file"} -- 3705
	end -- 3705
	local replaced = replaceQuestionnaireToolResult(session, questionnaire, {}, "dismissed") -- 3706
	if not replaced.success then -- 3706
		savePendingQuestionnaire(session, questionnaire) -- 3708
		return replaced -- 3709
	end -- 3709
	local t = now() -- 3711
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET work_mode = 'plan', updated_at = ? WHERE id = ?", {t, sessionId}) -- 3712
	session.workMode = "plan" -- 3713
	local result = startPromptTask( -- 3714
		session, -- 3714
		buildQuestionnaireResumeQuery(questionnaire, {}, "dismissed"), -- 3714
		nil, -- 3714
		{}, -- 3714
		{ -- 3714
			workMode = "plan", -- 3715
			persistUserMessage = false, -- 3716
			resumeConversation = true, -- 3717
			existingTaskId = questionnaire.taskId, -- 3718
			initialStep = replaced.answerStep, -- 3719
			initialAgentStepCount = getAgentStepCount(session.id, questionnaire.taskId), -- 3720
			llmConfig = llmConfigRes.config -- 3721
		} -- 3721
	) -- 3721
	if not result.success then -- 3721
		savePendingQuestionnaire(session, questionnaire) -- 3724
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 3725
		setSessionState(session.id, "WAITING_USER", questionnaire.taskId, "WAITING_USER") -- 3726
		emitAgentSessionPatch( -- 3727
			session.id, -- 3727
			{ -- 3727
				session = getSessionItem(session.id), -- 3728
				pendingQuestionnaire = questionnaire -- 3729
			} -- 3729
		) -- 3729
		return result -- 3731
	end -- 3731
	emitAgentSessionPatch( -- 3733
		sessionId, -- 3733
		{ -- 3733
			session = getSessionItem(sessionId), -- 3734
			pendingQuestionnaire = false -- 3735
		} -- 3735
	) -- 3735
	return result -- 3737
end -- 3693
function ____exports.respondQuestionnaire(sessionId, questionnaireId, answers, llmConfigId, llmConfig) -- 3740
	local session = getSessionItem(sessionId) -- 3741
	if session and followup.deleting[getSessionRootId(session)] then -- 3741
		return {success = false, message = "session is being deleted"} -- 3742
	end -- 3742
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3742
		return {success = false, message = "project task admission is closed"} -- 3743
	end -- 3743
	if not session then -- 3743
		return {success = false, message = "session not found"} -- 3744
	end -- 3744
	if session.kind ~= "main" then -- 3744
		return {success = false, message = "questionnaires are only available for main sessions"} -- 3745
	end -- 3745
	local questionnaire = getPendingQuestionnaire(sessionId) -- 3746
	if not questionnaire or questionnaire.id ~= questionnaireId then -- 3746
		return {success = false, message = "pending questionnaire not found"} -- 3747
	end -- 3747
	local validated = validateQuestionnaireAnswers(questionnaire.schema, answers) -- 3748
	if not validated.success then -- 3748
		return validated -- 3749
	end -- 3749
	local llmConfigRes = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3750
	if not llmConfigRes.success then -- 3750
		return {success = false, message = llmConfigRes.message} -- 3751
	end -- 3751
	local t = now() -- 3752
	if not removePendingQuestionnaire(session) then -- 3752
		return {success = false, message = "failed to consume questionnaire file"} -- 3753
	end -- 3753
	local replaced = replaceQuestionnaireToolResult(session, questionnaire, validated.answers, "answered") -- 3754
	if not replaced.success then -- 3754
		savePendingQuestionnaire(session, questionnaire) -- 3756
		return replaced -- 3757
	end -- 3757
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET work_mode = 'plan', updated_at = ? WHERE id = ?", {t, sessionId}) -- 3759
	session.workMode = "plan" -- 3760
	local result = startPromptTask( -- 3761
		session, -- 3761
		buildQuestionnaireResumeQuery(questionnaire, validated.answers, "answered"), -- 3761
		nil, -- 3761
		{}, -- 3761
		{ -- 3761
			workMode = "plan", -- 3762
			persistUserMessage = false, -- 3763
			resumeConversation = true, -- 3764
			existingTaskId = questionnaire.taskId, -- 3765
			initialStep = replaced.answerStep, -- 3766
			initialAgentStepCount = getAgentStepCount(session.id, questionnaire.taskId), -- 3767
			llmConfig = llmConfigRes.config -- 3768
		} -- 3768
	) -- 3768
	if not result.success then -- 3768
		savePendingQuestionnaire(session, questionnaire) -- 3771
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 3772
		setSessionState(session.id, "WAITING_USER", questionnaire.taskId, "WAITING_USER") -- 3773
		emitAgentSessionPatch( -- 3774
			session.id, -- 3774
			{ -- 3774
				session = getSessionItem(session.id), -- 3775
				pendingQuestionnaire = questionnaire -- 3776
			} -- 3776
		) -- 3776
		return result -- 3778
	end -- 3778
	emitAgentSessionPatch( -- 3780
		sessionId, -- 3780
		{ -- 3780
			session = getSessionItem(sessionId), -- 3781
			pendingQuestionnaire = false -- 3782
		} -- 3782
	) -- 3782
	return result -- 3784
end -- 3740
function ____exports.getCurrentTaskId(sessionId) -- 3822
	local ____opt_241 = getSessionItem(sessionId) -- 3822
	return ____opt_241 and ____opt_241.currentTaskId -- 3823
end -- 3822
--- Trusted host lifecycle only. Quiescent does not mean persisted or resumable.
function ____exports.beginProjectTaskQuiescence(sessionId) -- 3827
	local owner = getSessionItem(sessionId) -- 3828
	if not owner then -- 3828
		return {success = false, message = "session not found"} -- 3829
	end -- 3829
	local projectRoot = owner.projectRoot -- 3830
	local release = holdProjectTaskAdmission(projectRoot) -- 3831
	local closed = false -- 3832
	return { -- 3833
		success = true, -- 3834
		projectRoot = projectRoot, -- 3835
		close = function() -- 3836
			if not closed then -- 3836
				closed = true -- 3836
				release() -- 3836
			end -- 3836
		end, -- 3836
		poll = function() -- 3837
			if closed then -- 3837
				return {success = false, message = "quiescence handle closed"} -- 3838
			end -- 3838
			local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. " WHERE project_root = ? ORDER BY id ASC", {projectRoot}) -- 3839
			if not rows then -- 3839
				return {success = false, message = "failed to inspect project tasks"} -- 3840
			end -- 3840
			local pending = {} -- 3841
			for ____, row in ipairs(rows) do -- 3842
				do -- 3842
					local session = rowToSession(row) -- 3843
					local taskId = session.currentTaskId -- 3844
					if taskId == nil then -- 3844
						goto __continue763 -- 3845
					end -- 3845
					local finalizing = finalizingSubSessionTaskIds[taskId] == true -- 3846
					if not finalizing and activeStopTokens[taskId] == nil and session.currentTaskStatus ~= "RUNNING" then -- 3846
						goto __continue763 -- 3847
					end -- 3847
					local result = finalizing and ({success = false, message = "session task is finalizing"}) or ____exports.stopSessionTask(session.id) -- 3849
					local ____session_id_244 = session.id -- 3850
					local ____taskId_245 = taskId -- 3850
					local ____finalizing_246 = finalizing -- 3850
					local ____result_success_247 = result.success -- 3850
					local ____result_success_243 -- 3850
					if result.success then -- 3850
						____result_success_243 = nil -- 3850
					else -- 3850
						____result_success_243 = result.message -- 3850
					end -- 3850
					pending[#pending + 1] = { -- 3850
						sessionId = ____session_id_244, -- 3850
						taskId = ____taskId_245, -- 3850
						finalizing = ____finalizing_246, -- 3850
						stopRequested = ____result_success_247, -- 3850
						message = ____result_success_243 -- 3850
					} -- 3850
				end -- 3850
				::__continue763:: -- 3850
			end -- 3850
			return {success = true, quiescent = #pending == 0, pending = pending} -- 3854
		end -- 3837
	} -- 3837
end -- 3827
function ____exports.validateTaskAccess(sessionId, taskId) -- 3859
	local session = getSessionItem(sessionId) -- 3860
	if not session then -- 3860
		return {success = false, message = "session not found"} -- 3861
	end -- 3861
	if taskId <= 0 or __TS__ArrayIndexOf( -- 3861
		getSessionOperableTaskIds(sessionId), -- 3862
		taskId -- 3862
	) < 0 then -- 3862
		return {success = false, message = "task is not operable for this session"} -- 3863
	end -- 3863
	return {success = true, session = session} -- 3865
end -- 3859
function ____exports.validateCheckpointAccess(sessionId, checkpointId) -- 3868
	if checkpointId <= 0 then -- 3868
		return {success = false, message = "invalid checkpointId"} -- 3870
	end -- 3870
	local checkpoint = Tools.getCheckpoint(checkpointId) -- 3872
	if not checkpoint then -- 3872
		return {success = false, message = "checkpoint not found"} -- 3874
	end -- 3874
	local taskAccess = ____exports.validateTaskAccess(sessionId, checkpoint.taskId) -- 3876
	if not taskAccess.success then -- 3876
		return taskAccess -- 3877
	end -- 3877
	return {success = true, session = taskAccess.session, checkpoint = checkpoint} -- 3878
end -- 3868
function ____exports.listRunningSessions() -- 3881
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE current_task_status = ?\n\t\tORDER BY updated_at DESC, id DESC", {"RUNNING"}) or ({}) -- 3882
	local sessions = {} -- 3889
	do -- 3889
		local i = 0 -- 3890
		while i < #rows do -- 3890
			local session = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 3891
			if session.currentTaskStatus == "RUNNING" then -- 3891
				sessions[#sessions + 1] = session -- 3893
			end -- 3893
			i = i + 1 -- 3890
		end -- 3890
	end -- 3890
	return {success = true, sessions = sessions} -- 3896
end -- 3881
return ____exports -- 3881