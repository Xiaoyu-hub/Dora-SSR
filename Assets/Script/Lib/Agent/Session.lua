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
function ____exports.sendPrompt(sessionId, prompt, disabledAgentTools, workMode, llmConfigId, llmConfig, maxSteps, submission) -- 425
	return followup.submit( -- 427
		sessionId, -- 427
		prompt, -- 427
		{disabledAgentTools = disabledAgentTools, workMode = workMode, llmConfigId = llmConfigId, maxSteps = maxSteps}, -- 427
		{llmConfig = llmConfig, llmConfigId = llmConfigId}, -- 428
		submission -- 428
	) -- 428
end -- 425
function scheduleStreamFlush() -- 506
	if streamFlushScheduled or not streamUpdates:hasPending() then -- 506
		return -- 507
	end -- 507
	streamFlushScheduled = true -- 508
	Director.systemScheduler:schedule(function() -- 509
		streamUpdates:flushDue(App.runningTime) -- 510
		if streamUpdates:hasPending() then -- 510
			return false -- 511
		end -- 511
		streamFlushScheduled = false -- 512
		return true -- 513
	end) -- 509
end -- 509
function getDefaultUseChineseResponse() -- 527
	local zh = string.match(App.locale, "^zh") -- 528
	return zh ~= nil -- 529
end -- 529
function encodeJson(value) -- 532
	local text = safeJsonEncode(value) -- 533
	return text or "" -- 534
end -- 534
function decodeJsonObject(text) -- 537
	if text == "" then -- 537
		return nil -- 538
	end -- 538
	local value = safeJsonDecode(text) -- 539
	if value and not __TS__ArrayIsArray(value) and type(value) == "table" then -- 539
		return value -- 541
	end -- 541
	return nil -- 543
end -- 543
function decodeJsonFiles(text) -- 546
	if text == "" then -- 546
		return nil -- 547
	end -- 547
	local value = safeJsonDecode(text) -- 548
	if not value or not __TS__ArrayIsArray(value) then -- 548
		return nil -- 549
	end -- 549
	local files = {} -- 550
	do -- 550
		local i = 0 -- 551
		while i < #value do -- 551
			do -- 551
				local item = value[i + 1] -- 552
				if type(item) ~= "table" then -- 552
					goto __continue78 -- 553
				end -- 553
				files[#files + 1] = { -- 554
					path = sanitizeUTF8(toStr(item.path)), -- 555
					op = sanitizeUTF8(toStr(item.op)) -- 556
				} -- 556
			end -- 556
			::__continue78:: -- 556
			i = i + 1 -- 551
		end -- 551
	end -- 551
	return files -- 559
end -- 559
function decodeChangeSetSummary(value) -- 562
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 562
		return nil -- 563
	end -- 563
	local row = value -- 564
	if row.success ~= true then -- 564
		return nil -- 565
	end -- 565
	local taskId = type(row.taskId) == "number" and row.taskId or 0 -- 566
	if taskId <= 0 then -- 566
		return nil -- 567
	end -- 567
	local files = {} -- 568
	if __TS__ArrayIsArray(row.files) then -- 568
		do -- 568
			local i = 0 -- 570
			while i < #row.files do -- 570
				do -- 570
					local file = row.files[i + 1] -- 571
					if not file or __TS__ArrayIsArray(file) or type(file) ~= "table" then -- 571
						goto __continue86 -- 572
					end -- 572
					local fileRow = file -- 573
					local path = sanitizeUTF8(toStr(fileRow.path)) -- 574
					if path == "" then -- 574
						goto __continue86 -- 575
					end -- 575
					local checkpointIds = {} -- 576
					if __TS__ArrayIsArray(fileRow.checkpointIds) then -- 576
						do -- 576
							local j = 0 -- 578
							while j < #fileRow.checkpointIds do -- 578
								local checkpointId = type(fileRow.checkpointIds[j + 1]) == "number" and fileRow.checkpointIds[j + 1] or 0 -- 579
								if checkpointId > 0 then -- 579
									checkpointIds[#checkpointIds + 1] = checkpointId -- 580
								end -- 580
								j = j + 1 -- 578
							end -- 578
						end -- 578
					end -- 578
					local op = toStr(fileRow.op) -- 583
					files[#files + 1] = { -- 584
						path = path, -- 585
						op = (op == "create" or op == "delete" or op == "write") and op or "write", -- 586
						checkpointCount = type(fileRow.checkpointCount) == "number" and fileRow.checkpointCount or #checkpointIds, -- 587
						checkpointIds = checkpointIds -- 588
					} -- 588
				end -- 588
				::__continue86:: -- 588
				i = i + 1 -- 570
			end -- 570
		end -- 570
	end -- 570
	return { -- 592
		success = true, -- 593
		taskId = taskId, -- 594
		checkpointCount = type(row.checkpointCount) == "number" and row.checkpointCount or 0, -- 595
		filesChanged = type(row.filesChanged) == "number" and row.filesChanged or #files, -- 596
		files = files, -- 597
		latestCheckpointId = type(row.latestCheckpointId) == "number" and row.latestCheckpointId or nil, -- 598
		latestCheckpointSeq = type(row.latestCheckpointSeq) == "number" and row.latestCheckpointSeq or nil -- 599
	} -- 599
end -- 599
function decodeHandoffEvidence(value) -- 603
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 603
		return nil -- 604
	end -- 604
	local row = value -- 605
	local modifiedFiles = __TS__ArrayIsArray(row.modifiedFiles) and __TS__ArrayMap( -- 606
		__TS__ArrayFilter( -- 607
			row.modifiedFiles, -- 607
			function(____, item) return type(item) == "string" end -- 607
		), -- 607
		function(____, item) return sanitizeUTF8(item) end -- 607
	) or ({}) -- 607
	local lastBuild = nil -- 609
	if row.lastBuild and not __TS__ArrayIsArray(row.lastBuild) and type(row.lastBuild) == "table" then -- 609
		local build = row.lastBuild -- 611
		lastBuild = { -- 612
			result = build.result == "passed" and "passed" or "failed", -- 613
			path = sanitizeUTF8(toStr(build.path)), -- 614
			evidence = takeUtf8Head( -- 615
				sanitizeUTF8(toStr(build.evidence)), -- 615
				600 -- 615
			) -- 615
		} -- 615
	end -- 615
	local commands = {} -- 618
	if __TS__ArrayIsArray(row.commands) then -- 618
		do -- 618
			local i = 0 -- 620
			while i < #row.commands and #commands < 8 do -- 620
				do -- 620
					local raw = row.commands[i + 1] -- 621
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 621
						goto __continue100 -- 622
					end -- 622
					local item = raw -- 623
					commands[#commands + 1] = { -- 624
						mode = sanitizeUTF8(toStr(item.mode)), -- 625
						command = takeUtf8Head( -- 626
							sanitizeUTF8(toStr(item.command)), -- 626
							600 -- 626
						), -- 626
						result = item.result == "passed" and "passed" or "failed", -- 627
						evidence = takeUtf8Head( -- 628
							sanitizeUTF8(toStr(item.evidence)), -- 628
							600 -- 628
						) -- 628
					} -- 628
				end -- 628
				::__continue100:: -- 628
				i = i + 1 -- 620
			end -- 620
		end -- 620
	end -- 620
	local authoritativeSources = {} -- 632
	if __TS__ArrayIsArray(row.authoritativeSources) then -- 632
		do -- 632
			local i = 0 -- 634
			while i < #row.authoritativeSources and #authoritativeSources < 8 do -- 634
				do -- 634
					local raw = row.authoritativeSources[i + 1] -- 635
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 635
						goto __continue104 -- 636
					end -- 636
					local item = raw -- 637
					authoritativeSources[#authoritativeSources + 1] = { -- 638
						tool = "search_dora_doc", -- 639
						query = takeUtf8Head( -- 640
							sanitizeUTF8(toStr(item.query)), -- 640
							300 -- 640
						), -- 640
						source = sanitizeUTF8(toStr(item.source)), -- 641
						result = item.result == "passed" and "passed" or "failed" -- 642
					} -- 642
				end -- 642
				::__continue104:: -- 642
				i = i + 1 -- 634
			end -- 634
		end -- 634
	end -- 634
	return {modifiedFiles = modifiedFiles, lastBuild = lastBuild, commands = commands, authoritativeSources = authoritativeSources} -- 646
end -- 646
function takeUtf8Head(text, maxChars) -- 649
	if maxChars <= 0 or text == "" then -- 649
		return "" -- 650
	end -- 650
	local nextPos = utf8.offset(text, maxChars + 1) -- 651
	if nextPos == nil then -- 651
		return text -- 652
	end -- 652
	return string.sub(text, 1, nextPos - 1) -- 653
end -- 653
function normalizeMemoryEntryEvidence(value) -- 656
	local evidence = {} -- 657
	if not __TS__ArrayIsArray(value) then -- 657
		return evidence -- 658
	end -- 658
	do -- 658
		local i = 0 -- 659
		while i < #value and #evidence < SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS do -- 659
			do -- 659
				local item = __TS__StringTrim(sanitizeUTF8(toStr(value[i + 1]))) -- 660
				if item == "" then -- 660
					goto __continue112 -- 661
				end -- 661
				if __TS__ArrayIndexOf(evidence, item) < 0 then -- 661
					evidence[#evidence + 1] = item -- 663
				end -- 663
			end -- 663
			::__continue112:: -- 663
			i = i + 1 -- 659
		end -- 659
	end -- 659
	return evidence -- 666
end -- 666
function decodeSubAgentMemoryEntry(value) -- 669
	if not value or __TS__ArrayIsArray(value) or type(value) ~= "table" then -- 669
		return nil -- 670
	end -- 670
	local row = value -- 671
	local sourceSessionId = type(row.sourceSessionId) == "number" and row.sourceSessionId or 0 -- 672
	local sourceTaskId = type(row.sourceTaskId) == "number" and row.sourceTaskId or 0 -- 673
	local content = takeUtf8Head( -- 674
		__TS__StringTrim(sanitizeUTF8(toStr(row.content))), -- 674
		SUB_AGENT_MEMORY_ENTRY_MAX_CHARS -- 674
	) -- 674
	if sourceSessionId <= 0 or sourceTaskId <= 0 or content == "" then -- 674
		return nil -- 675
	end -- 675
	return { -- 676
		sourceSessionId = sourceSessionId, -- 677
		sourceTaskId = sourceTaskId, -- 678
		content = content, -- 679
		evidence = normalizeMemoryEntryEvidence(row.evidence), -- 680
		createdAt = __TS__StringTrim(sanitizeUTF8(toStr(row.createdAt))) -- 681
	} -- 681
end -- 681
function getTaskChangeSetSummary(taskId) -- 685
	local summary = Tools.summarizeTaskChangeSet(taskId) -- 686
	return summary.success and summary or nil -- 687
end -- 687
function summarizeHandoffResult(result) -- 690
	local candidates = {result.output, result.message, result.state, result.phase} -- 691
	do -- 691
		local i = 0 -- 692
		while i < #candidates do -- 692
			local text = __TS__StringTrim(sanitizeUTF8(toStr(candidates[i + 1]))) -- 693
			if text ~= "" then -- 693
				return takeUtf8Head(text, 600) -- 694
			end -- 694
			i = i + 1 -- 692
		end -- 692
	end -- 692
	local messages = result.messages -- 696
	if __TS__ArrayIsArray(messages) and #messages > 0 then -- 696
		local parts = {} -- 698
		do -- 698
			local i = 0 -- 699
			while i < #messages and #parts < 4 do -- 699
				do -- 699
					local row = messages[i + 1] -- 700
					if not row or type(row) ~= "table" then -- 700
						goto __continue125 -- 701
					end -- 701
					local item = row -- 702
					local ____sanitizeUTF8_33 = sanitizeUTF8 -- 703
					local ____toStr_32 = toStr -- 703
					local ____item_message_30 = item.message -- 703
					if ____item_message_30 == nil then -- 703
						____item_message_30 = item.error -- 703
					end -- 703
					local ____item_message_30_31 = ____item_message_30 -- 703
					if ____item_message_30_31 == nil then -- 703
						____item_message_30_31 = item.file -- 703
					end -- 703
					local text = __TS__StringTrim(____sanitizeUTF8_33(____toStr_32(____item_message_30_31))) -- 703
					if text ~= "" then -- 703
						parts[#parts + 1] = text -- 704
					end -- 704
				end -- 704
				::__continue125:: -- 704
				i = i + 1 -- 699
			end -- 699
		end -- 699
		if #parts > 0 then -- 699
			return takeUtf8Head( -- 706
				table.concat(parts, "; "), -- 706
				600 -- 706
			) -- 706
		end -- 706
	end -- 706
	return result.success == true and "tool result success=true" or "tool result success=false" -- 708
end -- 708
function getTaskHandoffEvidence(taskId, changeSet) -- 711
	local ____opt_34 = changeSet -- 711
	local evidence = { -- 712
		modifiedFiles = ____opt_34 and __TS__ArrayMap( -- 713
			changeSet and changeSet.files, -- 713
			function(____, item) return item.path end -- 713
		) or ({}), -- 713
		commands = {}, -- 714
		authoritativeSources = {} -- 715
	} -- 715
	local rows = queryRows(("SELECT tool, status, params_json, result_json FROM " .. TABLE_STEP) .. "\n\t\tWHERE task_id = ? AND tool IN (?, ?, ?) ORDER BY step ASC", {taskId, "build", "execute_command", "search_dora_doc"}) or ({}) -- 717
	do -- 717
		local i = 0 -- 722
		while i < #rows do -- 722
			local tool = toStr(rows[i + 1][1]) -- 723
			local status = toStr(rows[i + 1][2]) -- 724
			local params = decodeJsonObject(toStr(rows[i + 1][3])) or ({}) -- 725
			local result = decodeJsonObject(toStr(rows[i + 1][4])) or ({}) -- 726
			local passed = status == "DONE" and result.success == true -- 727
			if tool == "build" then -- 727
				evidence.lastBuild = { -- 729
					result = passed and "passed" or "failed", -- 730
					path = __TS__StringTrim(sanitizeUTF8(toStr(params.path))), -- 731
					evidence = summarizeHandoffResult(result) -- 732
				} -- 732
			elseif tool == "execute_command" and #evidence.commands < 8 then -- 732
				local mode = __TS__StringTrim(sanitizeUTF8(toStr(params.mode))) -- 735
				local command = mode == "git" and toStr(params.command) or toStr(params.code) -- 736
				local ____evidence_commands_38 = evidence.commands -- 736
				____evidence_commands_38[#____evidence_commands_38 + 1] = { -- 737
					mode = mode, -- 738
					command = takeUtf8Head( -- 739
						__TS__StringTrim(sanitizeUTF8(command)), -- 739
						600 -- 739
					), -- 739
					result = passed and "passed" or "failed", -- 740
					evidence = summarizeHandoffResult(result) -- 741
				} -- 741
			elseif tool == "search_dora_doc" and #evidence.authoritativeSources < 8 then -- 741
				local ____evidence_authoritativeSources_39 = evidence.authoritativeSources -- 741
				____evidence_authoritativeSources_39[#____evidence_authoritativeSources_39 + 1] = { -- 744
					tool = "search_dora_doc", -- 745
					query = takeUtf8Head( -- 746
						__TS__StringTrim(sanitizeUTF8(toStr(params.pattern))), -- 746
						300 -- 746
					), -- 746
					source = __TS__StringTrim(sanitizeUTF8(toStr(params.docType or "dora-api"))), -- 747
					result = passed and "passed" or "failed" -- 748
				} -- 748
			end -- 748
			i = i + 1 -- 722
		end -- 722
	end -- 722
	return evidence -- 752
end -- 752
function reconcileCompletionWithHandoffEvidence(completion, evidence) -- 755
	local lastBuild = evidence.lastBuild -- 759
	if not lastBuild or lastBuild.result ~= "failed" then -- 759
		return completion -- 760
	end -- 760
	local validation = __TS__ArraySlice(completion.validation) -- 761
	local foundBuild = false -- 762
	do -- 762
		local i = 0 -- 763
		while i < #validation do -- 763
			do -- 763
				if validation[i + 1].kind ~= "build" then -- 763
					goto __continue139 -- 764
				end -- 764
				foundBuild = true -- 765
				validation[i + 1] = {kind = "build", result = "failed", evidence = {lastBuild.evidence}} -- 766
			end -- 766
			::__continue139:: -- 766
			i = i + 1 -- 763
		end -- 763
	end -- 763
	if not foundBuild then -- 763
		validation[#validation + 1] = {kind = "build", result = "failed", evidence = {lastBuild.evidence}} -- 773
	end -- 773
	local knownIssues = __TS__ArraySlice(completion.knownIssues) -- 775
	local issue = (("Latest recorded build failed" .. (lastBuild.path ~= "" and " for " .. lastBuild.path or "")) .. ": ") .. lastBuild.evidence -- 776
	if __TS__ArrayIndexOf(knownIssues, issue) < 0 then -- 776
		knownIssues[#knownIssues + 1] = issue -- 777
	end -- 777
	return __TS__ObjectAssign({}, completion, {outcome = completion.outcome == "completed" and "partial" or completion.outcome, validation = validation, knownIssues = knownIssues}) -- 778
end -- 778
function isValidProjectRoot(path) -- 786
	return path ~= "" and Content:isAbsolutePath(path) and Content:exist(path) and Content:isdir(path) -- 787
end -- 787
function rowToSession(row) -- 790
	return { -- 791
		id = row[1], -- 792
		projectRoot = toStr(row[2]), -- 793
		title = toStr(row[3]), -- 794
		kind = toStr(row[4]) == "sub" and "sub" or "main", -- 795
		rootSessionId = type(row[5]) == "number" and row[5] > 0 and row[5] or row[1], -- 796
		parentSessionId = type(row[6]) == "number" and row[6] > 0 and row[6] or nil, -- 797
		memoryScope = toStr(row[7]) ~= "" and toStr(row[7]) or "main", -- 798
		status = toStr(row[8]), -- 799
		currentTaskId = type(row[9]) == "number" and row[9] > 0 and row[9] or nil, -- 800
		currentTaskStatus = toStr(row[10]), -- 801
		currentTaskFinalizing = type(row[9]) == "number" and row[9] > 0 and finalizingSubSessionTaskIds[row[9]] == true, -- 802
		createdAt = row[11], -- 803
		updatedAt = row[12], -- 804
		metrics = decodeSessionMetrics(toStr(row[13])), -- 805
		workMode = toStr(row[14]) == "plan" and "plan" or "code" -- 806
	} -- 806
end -- 806
function rowToMessage(row) -- 810
	local message = { -- 811
		id = row[1], -- 812
		sessionId = row[2], -- 813
		taskId = type(row[3]) == "number" and row[3] > 0 and row[3] or nil, -- 814
		role = toStr(row[4]), -- 815
		content = toStr(row[5]), -- 816
		createdAt = row[7], -- 817
		updatedAt = row[8] -- 818
	} -- 818
	local displayContent = toStr(row[6]) -- 820
	if displayContent ~= "" then -- 820
		message.displayContent = displayContent -- 821
	end -- 821
	local receipt = queryOne("SELECT delivery,delivered_step FROM agent.AgentSessionInput WHERE message_id=? AND status='delivered'", {message.id}) -- 822
	if (receipt and receipt[1]) == "steer" then -- 822
		message.inputKind = "steer" -- 823
		message.afterStep = type(receipt[2]) == "number" and receipt[2] or 0 -- 823
	end -- 823
	return message -- 824
end -- 824
function rowToStep(row) -- 827
	return { -- 828
		id = row[1], -- 829
		sessionId = row[2], -- 830
		taskId = row[3], -- 831
		step = row[4], -- 832
		tool = toStr(row[5]), -- 833
		status = toStr(row[6]), -- 834
		reason = toStr(row[7]), -- 835
		reasoningContent = toStr(row[8]), -- 836
		params = decodeJsonObject(toStr(row[9])), -- 837
		result = decodeJsonObject(toStr(row[10])), -- 838
		checkpointId = type(row[11]) == "number" and row[11] > 0 and row[11] or nil, -- 839
		checkpointSeq = type(row[12]) == "number" and row[12] > 0 and row[12] or nil, -- 840
		files = decodeJsonFiles(toStr(row[13])), -- 841
		createdAt = row[14], -- 842
		updatedAt = row[15] -- 843
	} -- 843
end -- 843
function getQuestionnairePath(session) -- 847
	local dir = session.memoryScope == "main" and QUESTIONNAIRE_DIR or (".agent/" .. session.memoryScope) .. "/questionnaire" -- 848
	return Path(session.projectRoot, dir, PENDING_QUESTIONNAIRE_FILE) -- 849
end -- 849
function decodeQuestionnaireFile(text) -- 852
	local value = decodeJsonObject(text) -- 853
	if not value then -- 853
		return nil -- 854
	end -- 854
	local schema = value.schema -- 855
	local id = type(value.id) == "number" and value.id or 0 -- 856
	local sessionId = type(value.sessionId) == "number" and value.sessionId or 0 -- 857
	local taskId = type(value.taskId) == "number" and value.taskId or 0 -- 858
	local step = type(value.step) == "number" and value.step or 0 -- 859
	local createdAt = type(value.createdAt) == "number" and value.createdAt or 0 -- 860
	if id <= 0 or sessionId <= 0 or taskId <= 0 or step <= 0 or createdAt <= 0 or not schema or not __TS__ArrayIsArray(schema.questions) then -- 860
		return nil -- 862
	end -- 862
	return { -- 864
		id = id, -- 864
		sessionId = sessionId, -- 864
		taskId = taskId, -- 864
		step = step, -- 864
		status = "PENDING", -- 864
		schema = schema, -- 864
		createdAt = createdAt -- 864
	} -- 864
end -- 864
function getPendingQuestionnaire(sessionId) -- 867
	local session = getSessionItem(sessionId) -- 868
	if not session or session.kind ~= "main" then -- 868
		return nil -- 869
	end -- 869
	local path = getQuestionnairePath(session) -- 870
	if not Content:exist(path) then -- 870
		return nil -- 871
	end -- 871
	local questionnaire = decodeQuestionnaireFile(sanitizeUTF8(Content:load(path))) -- 872
	return (questionnaire and questionnaire.sessionId) == sessionId and questionnaire or nil -- 873
end -- 873
function restorePendingQuestionnaireState(session) -- 876
	local questionnaire = getPendingQuestionnaire(session.id) -- 877
	if not questionnaire then -- 877
		return {session = session} -- 878
	end -- 878
	if session.workMode ~= "plan" or session.status ~= "WAITING_USER" or session.currentTaskId ~= questionnaire.taskId or session.currentTaskStatus ~= "WAITING_USER" then -- 878
		local t = now() -- 885
		DB:exec(("UPDATE " .. TABLE_SESSION) .. "\n\t\t\tSET work_mode = 'plan', status = 'WAITING_USER', current_task_id = ?, current_task_status = 'WAITING_USER', updated_at = ?\n\t\t\tWHERE id = ?", {questionnaire.taskId, t, session.id}) -- 886
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 892
		local restored = getSessionItem(session.id) -- 893
		if restored then -- 893
			session = restored -- 894
		end -- 894
	end -- 894
	return {session = session, questionnaire = questionnaire} -- 896
end -- 896
function savePendingQuestionnaire(session, questionnaire) -- 899
	local dir = Path:getPath(getQuestionnairePath(session)) -- 900
	if not Content:exist(dir) and not Content:mkdir(dir) then -- 900
		return false -- 901
	end -- 901
	local path = getQuestionnairePath(session) -- 902
	local tempPath = path .. ".tmp" -- 903
	local backupPath = path .. ".bak" -- 904
	Content:remove(tempPath) -- 905
	Content:remove(backupPath) -- 906
	if not Content:save( -- 906
		tempPath, -- 907
		encodeJson(questionnaire) -- 907
	) then -- 907
		return false -- 907
	end -- 907
	local hadOriginal = Content:exist(path) -- 908
	if hadOriginal and not Content:move(path, backupPath) then -- 908
		Content:remove(tempPath) -- 910
		return false -- 911
	end -- 911
	if Content:move(tempPath, path) then -- 911
		Content:remove(backupPath) -- 914
		Tools.sendWebIDEFileUpdate( -- 915
			path, -- 915
			true, -- 915
			encodeJson(questionnaire) -- 915
		) -- 915
		return true -- 916
	end -- 916
	Content:remove(tempPath) -- 918
	if hadOriginal and Content:exist(backupPath) then -- 918
		Content:move(backupPath, path) -- 920
	end -- 920
	return false -- 922
end -- 922
function removePendingQuestionnaire(session) -- 925
	local path = getQuestionnairePath(session) -- 926
	if not Content:exist(path) then -- 926
		return true -- 927
	end -- 927
	local questionnaire = decodeQuestionnaireFile(sanitizeUTF8(Content:load(path))) -- 928
	if questionnaire and questionnaire.sessionId ~= session.id then -- 928
		return false -- 929
	end -- 929
	if not Content:remove(path) then -- 929
		return false -- 930
	end -- 930
	Tools.sendWebIDEFileUpdate(path, false, "") -- 931
	return true -- 932
end -- 932
function publishQuestionnaire(request) -- 935
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 935
		local session = getSessionItem(request.sessionId) -- 941
		if not session or session.kind ~= "main" then -- 941
			return ____awaiter_resolve(nil, {success = false, message = "main session not found"}) -- 941
		end -- 941
		local pendingPath = getQuestionnairePath(session) -- 943
		if Content:exist(pendingPath) then -- 943
			return ____awaiter_resolve(nil, {success = false, message = "session already has a pending questionnaire"}) -- 943
		end -- 943
		local questionnaire = { -- 945
			id = request.taskId, -- 946
			sessionId = request.sessionId, -- 947
			taskId = request.taskId, -- 948
			step = request.step, -- 949
			status = "PENDING", -- 950
			schema = request.schema, -- 951
			createdAt = now() -- 952
		} -- 952
		if not savePendingQuestionnaire(session, questionnaire) then -- 952
			return ____awaiter_resolve(nil, {success = false, message = "failed to publish questionnaire file"}) -- 952
		end -- 952
		return ____awaiter_resolve(nil, {success = true, questionnaireId = questionnaire.id}) -- 952
	end) -- 952
end -- 952
function getMessageItem(messageId) -- 960
	local row = queryOne(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n\t\tFROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE id = ?", {messageId}) -- 961
	return row and rowToMessage(row) or nil -- 967
end -- 967
function getStepItem(sessionId, taskId, step) -- 970
	local row = queryOne(("SELECT id, session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at\n\t\tFROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND step = ?", {sessionId, taskId, step}) -- 971
	return row and rowToStep(row) or nil -- 977
end -- 977
function deleteMessageSteps(sessionId, taskId) -- 980
	local rows = queryRows(("SELECT id FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND tool = ?", {sessionId, taskId, "message"}) or ({}) -- 981
	local ids = {} -- 986
	do -- 986
		local i = 0 -- 987
		while i < #rows do -- 987
			local row = rows[i + 1] -- 988
			if type(row[1]) == "number" then -- 988
				ids[#ids + 1] = row[1] -- 990
			end -- 990
			i = i + 1 -- 987
		end -- 987
	end -- 987
	if #ids > 0 then -- 987
		DB:exec(("DELETE FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND task_id = ? AND tool = ?", {sessionId, taskId, "message"}) -- 994
	end -- 994
	return ids -- 1000
end -- 1000
function normalizeDisabledAgentTools(value) -- 1003
	if not __TS__ArrayIsArray(value) then -- 1003
		return {} -- 1004
	end -- 1004
	local tools = {} -- 1005
	do -- 1005
		local i = 0 -- 1006
		while i < #value do -- 1006
			do -- 1006
				local name = value[i + 1] -- 1007
				if name == "edit_file" and __TS__ArrayIndexOf(tools, "write_file") < 0 then -- 1007
					tools[#tools + 1] = "write_file" -- 1008
				end -- 1008
				if name == "delete_file" then -- 1008
					name = "edit_file" -- 1009
				end -- 1009
				if name == "glob_files" then -- 1009
					name = "grep_files" -- 1010
				end -- 1010
				if name == "spawn_sub_agent" or name == "list_sub_agents" then -- 1010
					name = "spawn_agent" -- 1011
				end -- 1011
				if type(name) ~= "string" or not AgentToolRegistry.isKnownToolName(name) then -- 1011
					goto __continue184 -- 1012
				end -- 1012
				if __TS__ArrayIndexOf(tools, name) < 0 then -- 1012
					tools[#tools + 1] = name -- 1013
				end -- 1013
			end -- 1013
			::__continue184:: -- 1013
			i = i + 1 -- 1006
		end -- 1006
	end -- 1006
	return tools -- 1015
end -- 1015
function normalizeWorkMode(value, fallback) -- 1018
	if fallback == nil then -- 1018
		fallback = "code" -- 1018
	end -- 1018
	return value == "plan" and "plan" or (value == "code" and "code" or fallback) -- 1019
end -- 1019
function getSessionRow(sessionId) -- 1022
	return queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE id = ?", {sessionId}) -- 1023
end -- 1023
function getPendingSessionInputs(sessionId) -- 1031
	return __TS__ArrayMap( -- 1034
		__TS__ArrayFilter( -- 1034
			InputInbox.listInputs(sessionId), -- 1034
			function(____, item) return item.status ~= "delivering" end -- 1034
		), -- 1034
		function(____, item) return { -- 1035
			id = item.id, -- 1035
			content = item.content, -- 1035
			delivery = item.delivery, -- 1035
			held = item.held, -- 1035
			status = item.status -- 1035
		} end -- 1035
	) -- 1035
end -- 1035
function getSessionItem(sessionId) -- 1038
	local row = getSessionRow(sessionId) -- 1039
	if not row then -- 1039
		return nil -- 1040
	end -- 1040
	local session = rowToSession(row) -- 1041
	session.pendingInputs = getPendingSessionInputs(session.id) -- 1042
	return session -- 1043
end -- 1043
function getLatestMainSessionByProjectRoot(projectRoot) -- 1052
	if not isValidProjectRoot(projectRoot) then -- 1052
		return nil -- 1053
	end -- 1053
	local row = queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main'\n\t\tORDER BY updated_at DESC, id DESC\n\t\tLIMIT 1", {projectRoot}) -- 1054
	if not row then -- 1054
		return nil -- 1062
	end -- 1062
	local session = rowToSession(row) -- 1063
	session.pendingInputs = getPendingSessionInputs(session.id) -- 1064
	return session -- 1065
end -- 1065
function countRunningSubSessions(rootSessionId) -- 1068
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE root_session_id = ? AND kind = 'sub'\n\t\tORDER BY id ASC", {rootSessionId}) or ({}) -- 1069
	local count = 0 -- 1076
	do -- 1076
		local i = 0 -- 1077
		while i < #rows do -- 1077
			local session = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 1078
			if session.currentTaskStatus == "RUNNING" then -- 1078
				count = count + 1 -- 1080
			end -- 1080
			i = i + 1 -- 1077
		end -- 1077
	end -- 1077
	return count -- 1083
end -- 1083
function deleteSessionRecords(sessionId, preserveArtifacts) -- 1086
	if preserveArtifacts == nil then -- 1086
		preserveArtifacts = false -- 1086
	end -- 1086
	for ____, input in ipairs(InputInbox.listInputs(sessionId, true)) do -- 1087
		__TS__Delete(followup.configs, input.id) -- 1087
	end -- 1087
	DB:exec("DELETE FROM agent.AgentSessionInput WHERE session_id=?", {sessionId}) -- 1088
	__TS__Delete(followup.bindings, sessionId) -- 1089
	__TS__Delete(followup.recovered, sessionId) -- 1090
	streamUpdates:clear(sessionId) -- 1091
	local session = getSessionItem(sessionId) -- 1092
	local taskRows = queryRows(((((("SELECT current_task_id FROM " .. TABLE_SESSION) .. " WHERE id = ? AND current_task_id > 0\n\t\tUNION\n\t\tSELECT task_id FROM ") .. TABLE_STEP) .. " WHERE session_id = ? AND task_id > 0\n\t\tUNION\n\t\tSELECT task_id FROM ") .. TABLE_MESSAGE) .. " WHERE session_id = ? AND task_id > 0", {sessionId, sessionId, sessionId}) or ({}) -- 1093
	local taskIds = {} -- 1101
	do -- 1101
		local i = 0 -- 1102
		while i < #taskRows do -- 1102
			local taskId = type(taskRows[i + 1][1]) == "number" and taskRows[i + 1][1] or 0 -- 1103
			if taskId > 0 and __TS__ArrayIndexOf(taskIds, taskId) < 0 then -- 1103
				taskIds[#taskIds + 1] = taskId -- 1105
				local stopToken = activeStopTokens[taskId] -- 1106
				if stopToken ~= nil then -- 1106
					stopToken.stopped = true -- 1108
					stopToken.reason = "session deleted" -- 1109
				end -- 1109
			end -- 1109
			i = i + 1 -- 1102
		end -- 1102
	end -- 1102
	local children = queryRows(("SELECT id FROM " .. TABLE_SESSION) .. " WHERE parent_session_id = ?", {sessionId}) or ({}) -- 1113
	do -- 1113
		local i = 0 -- 1114
		while i < #children do -- 1114
			local row = children[i + 1] -- 1115
			if type(row[1]) == "number" and row[1] > 0 then -- 1115
				deleteSessionRecords(row[1], preserveArtifacts) -- 1117
			end -- 1117
			i = i + 1 -- 1114
		end -- 1114
	end -- 1114
	DB:exec(("DELETE FROM " .. TABLE_SESSION) .. " WHERE parent_session_id = ?", {sessionId}) -- 1120
	DB:exec(("DELETE FROM " .. TABLE_STEP) .. " WHERE session_id = ?", {sessionId}) -- 1121
	DB:exec(("DELETE FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ?", {sessionId}) -- 1122
	DB:exec(("DELETE FROM " .. TABLE_SESSION) .. " WHERE id = ?", {sessionId}) -- 1123
	if session and session.kind == "main" then -- 1123
		removePendingQuestionnaire(session) -- 1125
	end -- 1125
	if not preserveArtifacts and session and session.kind == "sub" and session.memoryScope ~= "" then -- 1125
		if Content:remove(Path(session.projectRoot, ".agent", session.memoryScope)) then -- 1125
			Tools.sendWebIDERefreshTree() -- 1129
		end -- 1129
	end -- 1129
	do -- 1129
		local i = 0 -- 1132
		while i < #taskIds do -- 1132
			cleanupTaskHeavyData(taskIds[i + 1]) -- 1133
			i = i + 1 -- 1132
		end -- 1132
	end -- 1132
end -- 1132
function getSessionRootId(session) -- 1137
	return session.rootSessionId > 0 and session.rootSessionId or session.id -- 1138
end -- 1138
function getRootSessionItem(sessionId) -- 1141
	local session = getSessionItem(sessionId) -- 1142
	if not session then -- 1142
		return nil -- 1143
	end -- 1143
	return getSessionItem(getSessionRootId(session)) or session -- 1144
end -- 1144
function listRelatedSessions(sessionId) -- 1147
	local root = getRootSessionItem(sessionId) -- 1148
	if not root then -- 1148
		return {} -- 1149
	end -- 1149
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE id = ? OR root_session_id = ?\n\t\tORDER BY\n\t\t\tCASE kind WHEN 'main' THEN 0 ELSE 1 END ASC,\n\t\t\tid ASC", {root.id, root.id}) or ({}) -- 1150
	return __TS__ArrayMap( -- 1159
		rows, -- 1159
		function(____, row) return normalizeSessionRuntimeState(rowToSession(row)) end -- 1159
	) -- 1159
end -- 1159
function getSessionSpawnInfo(session) -- 1162
	local info = readSpawnInfo(session.projectRoot, session.memoryScope) -- 1163
	if not info then -- 1163
		return nil -- 1164
	end -- 1164
	local ____temp_47 = type(info.sessionId) == "number" and info.sessionId or nil -- 1166
	local ____temp_48 = type(info.rootSessionId) == "number" and info.rootSessionId or nil -- 1167
	local ____temp_49 = type(info.parentSessionId) == "number" and info.parentSessionId or nil -- 1168
	local ____temp_50 = type(info.title) == "string" and sanitizeUTF8(info.title) or nil -- 1169
	local ____temp_51 = type(info.prompt) == "string" and sanitizeUTF8(info.prompt) or "" -- 1170
	local ____temp_52 = type(info.goal) == "string" and sanitizeUTF8(info.goal) or "" -- 1171
	local ____temp_53 = type(info.expectedOutput) == "string" and sanitizeUTF8(info.expectedOutput) or nil -- 1172
	local ____temp_54 = __TS__ArrayIsArray(info.filesHint) and __TS__ArrayMap( -- 1173
		__TS__ArrayFilter( -- 1174
			info.filesHint, -- 1174
			function(____, item) return type(item) == "string" end -- 1174
		), -- 1174
		function(____, item) return sanitizeUTF8(item) end -- 1174
	) or nil -- 1174
	local ____temp_55 = sanitizeUTF8(toStr(info.status)) == "FAILED" and "FAILED" or (sanitizeUTF8(toStr(info.status)) == "STOPPED" and "STOPPED" or (sanitizeUTF8(toStr(info.status)) == "DONE" and "DONE" or (sanitizeUTF8(toStr(info.status)) == "RUNNING" and "RUNNING" or nil))) -- 1176
	local ____temp_45 -- 1179
	if info.success == true then -- 1179
		____temp_45 = true -- 1179
	else -- 1179
		local ____temp_44 -- 1179
		if info.success == false then -- 1179
			____temp_44 = false -- 1179
		else -- 1179
			____temp_44 = nil -- 1179
		end -- 1179
		____temp_45 = ____temp_44 -- 1179
	end -- 1179
	local ____temp_46 -- 1180
	if info.cleared == true then -- 1180
		____temp_46 = true -- 1180
	else -- 1180
		____temp_46 = nil -- 1180
	end -- 1180
	return { -- 1165
		sessionId = ____temp_47, -- 1166
		rootSessionId = ____temp_48, -- 1167
		parentSessionId = ____temp_49, -- 1168
		title = ____temp_50, -- 1169
		prompt = ____temp_51, -- 1170
		goal = ____temp_52, -- 1171
		expectedOutput = ____temp_53, -- 1172
		filesHint = ____temp_54, -- 1173
		status = ____temp_55, -- 1176
		success = ____temp_45, -- 1179
		cleared = ____temp_46, -- 1180
		resultFilePath = type(info.resultFilePath) == "string" and sanitizeUTF8(info.resultFilePath) or nil, -- 1181
		artifactDir = type(info.artifactDir) == "string" and sanitizeUTF8(info.artifactDir) or nil, -- 1182
		sourceTaskId = type(info.sourceTaskId) == "number" and info.sourceTaskId or nil, -- 1183
		changeSet = decodeChangeSetSummary(info.changeSet), -- 1184
		handoffEvidence = decodeHandoffEvidence(info.handoffEvidence), -- 1185
		memoryEntry = decodeSubAgentMemoryEntry(info.memoryEntry), -- 1186
		memoryEntryError = type(info.memoryEntryError) == "string" and sanitizeUTF8(info.memoryEntryError) or nil, -- 1187
		completion = info.completion and not __TS__ArrayIsArray(info.completion) and type(info.completion) == "table" and normalizeAgentCompletionReport(info.completion) or nil, -- 1188
		createdAt = type(info.createdAt) == "string" and sanitizeUTF8(info.createdAt) or nil, -- 1191
		finishedAt = type(info.finishedAt) == "string" and sanitizeUTF8(info.finishedAt) or nil, -- 1192
		createdAtTs = type(info.createdAtTs) == "number" and info.createdAtTs or nil, -- 1193
		finishedAtTs = type(info.finishedAtTs) == "number" and info.finishedAtTs or nil -- 1194
	} -- 1194
end -- 1194
function ensureDirRecursive(dir) -- 1211
	if dir == "" then -- 1211
		return false -- 1212
	end -- 1212
	if Content:exist(dir) then -- 1212
		return Content:isdir(dir) -- 1213
	end -- 1213
	local parent = Path:getPath(dir) -- 1214
	if parent ~= "" and parent ~= dir and not Content:exist(parent) then -- 1214
		if not ensureDirRecursive(parent) then -- 1214
			return false -- 1217
		end -- 1217
	end -- 1217
	return Content:mkdir(dir) -- 1220
end -- 1220
function writeSpawnInfo(projectRoot, memoryScope, value) -- 1223
	local dir = Path(projectRoot, ".agent", memoryScope) -- 1224
	if not Content:exist(dir) then -- 1224
		ensureDirRecursive(dir) -- 1226
	end -- 1226
	local path = Path(dir, SPAWN_INFO_FILE) -- 1228
	local text = safeJsonEncode(value) -- 1229
	if not text then -- 1229
		return false -- 1230
	end -- 1230
	local content = text .. "\n" -- 1231
	if not Content:save(path, content) then -- 1231
		return false -- 1233
	end -- 1233
	Tools.sendWebIDEFileUpdate(path, true, content) -- 1235
	return true -- 1236
end -- 1236
function readSpawnInfo(projectRoot, memoryScope) -- 1239
	local path = Path(projectRoot, ".agent", memoryScope, SPAWN_INFO_FILE) -- 1240
	if not Content:exist(path) then -- 1240
		return nil -- 1241
	end -- 1241
	local text = Content:load(path) -- 1242
	if type(text) ~= "string" or __TS__StringTrim(text) == "" then -- 1242
		return nil -- 1243
	end -- 1243
	local value = safeJsonDecode(text) -- 1244
	if value and not __TS__ArrayIsArray(value) and type(value) == "table" then -- 1244
		return value -- 1246
	end -- 1246
	return nil -- 1248
end -- 1248
function getArtifactRelativeDir(memoryScope) -- 1251
	return Path(".agent", memoryScope) -- 1252
end -- 1252
function getArtifactDir(projectRoot, memoryScope) -- 1255
	return Path( -- 1256
		projectRoot, -- 1256
		getArtifactRelativeDir(memoryScope) -- 1256
	) -- 1256
end -- 1256
function readSubAgentResultSummary(projectRoot, resultFilePath) -- 1259
	if resultFilePath == "" then -- 1259
		return "" -- 1260
	end -- 1260
	local path = Path(projectRoot, resultFilePath) -- 1261
	if not Content:exist(path) then -- 1261
		return "" -- 1262
	end -- 1262
	local text = sanitizeUTF8(Content:load(path)) -- 1263
	if __TS__StringTrim(text) == "" then -- 1263
		return "" -- 1264
	end -- 1264
	local marker = "\n## Summary\n" -- 1265
	local start = string.find(text, marker, 1, true) -- 1266
	if start ~= nil then -- 1266
		return __TS__StringTrim(string.sub(text, start + #marker)) -- 1268
	end -- 1268
	return __TS__StringTrim(text) -- 1270
end -- 1270
function buildStructuredSubAgentMemoryEntry(record) -- 1273
	local hasPassedValidation = false -- 1274
	do -- 1274
		local i = 0 -- 1275
		while i < #record.completion.validation do -- 1275
			local result = record.completion.validation[i + 1].result -- 1276
			if result == "failed" then -- 1276
				return nil -- 1281
			end -- 1281
			if result == "passed" then -- 1281
				hasPassedValidation = true -- 1283
			end -- 1283
			i = i + 1 -- 1275
		end -- 1275
	end -- 1275
	if not hasPassedValidation then -- 1275
		return nil -- 1286
	end -- 1286
	local candidates = record.completion.learningCandidates -- 1287
	local claims = {} -- 1288
	local evidence = {} -- 1289
	do -- 1289
		local i = 0 -- 1290
		while i < #candidates do -- 1290
			do -- 1290
				local candidate = candidates[i + 1] -- 1291
				if candidate.confidence ~= "observed" or #candidate.evidence == 0 then -- 1291
					goto __continue264 -- 1292
				end -- 1292
				claims[#claims + 1] = (("[" .. candidate.scope) .. "] ") .. candidate.claim -- 1293
				do -- 1293
					local j = 0 -- 1294
					while j < #candidate.evidence and #evidence < SUB_AGENT_MEMORY_EVIDENCE_MAX_ITEMS do -- 1294
						local item = candidate.evidence[j + 1] -- 1295
						if __TS__ArrayIndexOf(evidence, item) < 0 then -- 1295
							evidence[#evidence + 1] = item -- 1296
						end -- 1296
						j = j + 1 -- 1294
					end -- 1294
				end -- 1294
			end -- 1294
			::__continue264:: -- 1294
			i = i + 1 -- 1290
		end -- 1290
	end -- 1290
	local content = takeUtf8Head( -- 1299
		table.concat(claims, "\n"), -- 1299
		SUB_AGENT_MEMORY_ENTRY_MAX_CHARS -- 1299
	) -- 1299
	if content == "" then -- 1299
		return nil -- 1300
	end -- 1300
	return { -- 1301
		sourceSessionId = record.sessionId, -- 1302
		sourceTaskId = record.sourceTaskId, -- 1303
		content = content, -- 1304
		evidence = evidence, -- 1305
		createdAt = record.finishedAt -- 1306
	} -- 1306
end -- 1306
function containsNormalizedText(text, query) -- 1310
	local normalizedText = string.lower(sanitizeUTF8(text or "")) -- 1311
	local normalizedQuery = string.lower(sanitizeUTF8(query or "")) -- 1312
	if normalizedQuery == "" then -- 1312
		return true -- 1313
	end -- 1313
	return ({string.find(normalizedText, normalizedQuery, 1, true)}) ~= nil -- 1314
end -- 1314
function getSubAgentDisplayKey(item) -- 1317
	local goal = string.lower(__TS__StringTrim(sanitizeUTF8(item.goal or ""))) -- 1323
	local title = string.lower(__TS__StringTrim(sanitizeUTF8(item.title or ""))) -- 1324
	local label = goal ~= "" and goal or title -- 1325
	return (((tostring(item.rootSessionId) .. ":") .. tostring(item.parentSessionId or 0)) .. ":") .. label -- 1326
end -- 1326
function writeSubAgentResultFile(session, record, resultText) -- 1329
	local dir = getArtifactDir(session.projectRoot, session.memoryScope) -- 1330
	if not Content:exist(dir) then -- 1330
		ensureDirRecursive(dir) -- 1332
	end -- 1332
	local ____array_64 = __TS__SparseArrayNew( -- 1332
		"# " .. (record.title ~= "" and record.title or "Sub Agent " .. tostring(record.sessionId)), -- 1335
		"- Status: " .. record.status, -- 1336
		"- Success: " .. (record.success and "true" or "false"), -- 1337
		"- Outcome: " .. record.completion.outcome, -- 1338
		"- Session ID: " .. tostring(record.sessionId), -- 1339
		"- Source Task ID: " .. tostring(record.sourceTaskId), -- 1340
		"- Goal: " .. record.goal, -- 1341
		table.unpack(record.expectedOutput and record.expectedOutput ~= "" and ({"- Expected Output: " .. record.expectedOutput}) or ({})) -- 1342
	) -- 1342
	__TS__SparseArrayPush( -- 1342
		____array_64, -- 1342
		table.unpack(record.filesHint and #record.filesHint > 0 and ({"- Files Hint: " .. table.concat(record.filesHint, ", ")}) or ({})) -- 1343
	) -- 1343
	__TS__SparseArrayPush( -- 1343
		____array_64, -- 1343
		"- Finished At: " .. record.finishedAt, -- 1344
		"", -- 1345
		"## Validation", -- 1346
		table.unpack(#record.completion.validation > 0 and __TS__ArrayMap( -- 1347
			record.completion.validation, -- 1348
			function(____, item) return ((("- " .. item.kind) .. ": ") .. item.result) .. (#item.evidence > 0 and (" (" .. table.concat(item.evidence, "; ")) .. ")" or "") end -- 1348
		) or ({"- Not reported"})) -- 1348
	) -- 1348
	__TS__SparseArrayPush(____array_64, "", "## Recorded Evidence") -- 1348
	local ____opt_56 = record.handoffEvidence -- 1348
	__TS__SparseArrayPush( -- 1348
		____array_64, -- 1348
		table.unpack(____opt_56 and #____opt_56.modifiedFiles and __TS__ArrayMap( -- 1352
			record.handoffEvidence.modifiedFiles, -- 1353
			function(____, item) return "- modified: " .. item end -- 1353
		) or ({"- modified: none recorded"})) -- 1353
	) -- 1353
	local ____opt_58 = record.handoffEvidence -- 1353
	__TS__SparseArrayPush( -- 1353
		____array_64, -- 1353
		table.unpack(____opt_58 and ____opt_58.lastBuild and ({((((("- last build: " .. record.handoffEvidence.lastBuild.result) .. " path=") .. (record.handoffEvidence.lastBuild.path ~= "" and record.handoffEvidence.lastBuild.path or ".")) .. " (") .. record.handoffEvidence.lastBuild.evidence) .. ")"}) or ({"- last build: not run"})) -- 1355
	) -- 1355
	local ____opt_60 = record.handoffEvidence -- 1355
	__TS__SparseArrayPush( -- 1355
		____array_64, -- 1355
		table.unpack(__TS__ArrayMap( -- 1358
			____opt_60 and ____opt_60.commands or ({}), -- 1358
			function(____, item) return ((((((("- command: " .. item.result) .. " mode=") .. item.mode) .. " ") .. item.command) .. " (") .. item.evidence) .. ")" end -- 1358
		)) -- 1358
	) -- 1358
	local ____opt_62 = record.handoffEvidence -- 1358
	__TS__SparseArrayPush( -- 1358
		____array_64, -- 1358
		table.unpack(__TS__ArrayMap( -- 1359
			____opt_62 and ____opt_62.authoritativeSources or ({}), -- 1359
			function(____, item) return (((("- authoritative source: " .. item.result) .. " ") .. item.source) .. " query=") .. item.query end -- 1359
		)) -- 1359
	) -- 1359
	__TS__SparseArrayPush( -- 1359
		____array_64, -- 1359
		"", -- 1360
		"## Known Issues", -- 1361
		table.unpack(#record.completion.knownIssues > 0 and __TS__ArrayMap( -- 1362
			record.completion.knownIssues, -- 1362
			function(____, item) return "- " .. item end -- 1362
		) or ({"- None reported"})) -- 1362
	) -- 1362
	__TS__SparseArrayPush( -- 1362
		____array_64, -- 1362
		"", -- 1363
		"## Assumptions", -- 1364
		table.unpack(#record.completion.assumptions > 0 and __TS__ArrayMap( -- 1365
			record.completion.assumptions, -- 1365
			function(____, item) return "- " .. item end -- 1365
		) or ({"- None reported"})) -- 1365
	) -- 1365
	__TS__SparseArrayPush(____array_64, "", "## Summary", resultText ~= "" and resultText or "(empty)") -- 1365
	local lines = {__TS__SparseArraySpread(____array_64)} -- 1334
	local path = Path(session.projectRoot, record.resultFilePath) -- 1370
	local content = table.concat(lines, "\n") .. "\n" -- 1371
	if not Content:save(path, content) then -- 1371
		return false -- 1373
	end -- 1373
	Tools.sendWebIDEFileUpdate(path, true, content) -- 1375
	return true -- 1376
end -- 1376
function listSubAgentResultRecords(projectRoot, rootSessionId) -- 1379
	local dir = Path(projectRoot, ".agent", "subagents") -- 1380
	if not Content:exist(dir) or not Content:isdir(dir) then -- 1380
		return {} -- 1381
	end -- 1381
	local items = {} -- 1382
	for ____, rawPath in ipairs(Content:getDirs(dir)) do -- 1383
		do -- 1383
			local path = Content:isAbsolutePath(rawPath) and rawPath or Path(dir, rawPath) -- 1384
			if not Content:exist(path) or not Content:isdir(path) then -- 1384
				goto __continue284 -- 1385
			end -- 1385
			local info = readSpawnInfo( -- 1386
				projectRoot, -- 1386
				Path( -- 1386
					"subagents", -- 1386
					Path:getFilename(path) -- 1386
				) -- 1386
			) -- 1386
			if not info then -- 1386
				goto __continue284 -- 1387
			end -- 1387
			local sessionId = tonumber(info.sessionId) -- 1388
			local infoRootSessionId = tonumber(info.rootSessionId) -- 1389
			local sourceTaskId = tonumber(info.sourceTaskId) -- 1390
			local status = sanitizeUTF8(toStr(info.status)) -- 1391
			if not (sessionId and sessionId > 0) or not (infoRootSessionId and infoRootSessionId > 0) or infoRootSessionId ~= rootSessionId then -- 1391
				goto __continue284 -- 1392
			end -- 1392
			if status ~= "DONE" and status ~= "FAILED" and status ~= "STOPPED" then -- 1392
				goto __continue284 -- 1393
			end -- 1393
			local artifactDir = sanitizeUTF8(toStr(info.artifactDir)) -- 1394
			items[#items + 1] = { -- 1395
				sessionId = sessionId, -- 1396
				rootSessionId = infoRootSessionId, -- 1397
				parentSessionId = tonumber(info.parentSessionId) or nil, -- 1398
				title = sanitizeUTF8(toStr(info.title)), -- 1399
				prompt = sanitizeUTF8(toStr(info.prompt)), -- 1400
				goal = sanitizeUTF8(toStr(info.goal)), -- 1401
				expectedOutput = sanitizeUTF8(toStr(info.expectedOutput)), -- 1402
				filesHint = __TS__ArrayIsArray(info.filesHint) and __TS__ArrayMap( -- 1403
					__TS__ArrayFilter( -- 1404
						info.filesHint, -- 1404
						function(____, item) return type(item) == "string" end -- 1404
					), -- 1404
					function(____, item) return sanitizeUTF8(item) end -- 1404
				) or ({}), -- 1404
				status = status == "FAILED" and "FAILED" or (status == "STOPPED" and "STOPPED" or "DONE"), -- 1406
				success = info.success == true, -- 1407
				cleared = info.cleared == true, -- 1408
				resultFilePath = sanitizeUTF8(toStr(info.resultFilePath)), -- 1409
				artifactDir = artifactDir ~= "" and artifactDir or getArtifactRelativeDir(Path( -- 1410
					"subagents", -- 1410
					Path:getFilename(path) -- 1410
				)), -- 1410
				sourceTaskId = sourceTaskId or 0, -- 1411
				changeSet = decodeChangeSetSummary(info.changeSet), -- 1412
				handoffEvidence = decodeHandoffEvidence(info.handoffEvidence), -- 1413
				memoryEntry = decodeSubAgentMemoryEntry(info.memoryEntry), -- 1414
				memoryEntryError = sanitizeUTF8(toStr(info.memoryEntryError)), -- 1415
				completion = normalizeAgentCompletionReport(info.completion), -- 1416
				createdAt = sanitizeUTF8(toStr(info.createdAt)), -- 1417
				finishedAt = sanitizeUTF8(toStr(info.finishedAt)), -- 1418
				createdAtTs = tonumber(info.createdAtTs) or 0, -- 1419
				finishedAtTs = tonumber(info.finishedAtTs) or 0 -- 1420
			} -- 1420
		end -- 1420
		::__continue284:: -- 1420
	end -- 1420
	__TS__ArraySort( -- 1423
		items, -- 1423
		function(____, a, b) return a.finishedAtTs > b.finishedAtTs and -1 or (a.finishedAtTs < b.finishedAtTs and 1 or 0) end -- 1423
	) -- 1423
	return items -- 1424
end -- 1424
function normalizePromptText(prompt) -- 1588
	return __TS__StringTrim(truncateAgentUserPrompt(prompt or "")) -- 1589
end -- 1589
function normalizePromptTextSafe(prompt) -- 1592
	if type(prompt) == "string" then -- 1592
		local normalized = normalizePromptText(prompt) -- 1594
		if normalized ~= "" then -- 1594
			return normalized -- 1595
		end -- 1595
		local sanitized = __TS__StringTrim(sanitizeUTF8(prompt)) -- 1596
		if sanitized ~= "" then -- 1596
			return truncateAgentUserPrompt(sanitized) -- 1598
		end -- 1598
		return "" -- 1600
	end -- 1600
	local text = __TS__StringTrim(sanitizeUTF8(toStr(prompt))) -- 1602
	if text == "" then -- 1602
		return "" -- 1603
	end -- 1603
	return truncateAgentUserPrompt(text) -- 1604
end -- 1604
function buildSubAgentPromptFallback(title, expectedOutput, filesHint) -- 1607
	local sections = {} -- 1608
	local normalizedTitle = __TS__StringTrim(sanitizeUTF8(title or "")) -- 1609
	local normalizedExpected = __TS__StringTrim(sanitizeUTF8(expectedOutput or "")) -- 1610
	local normalizedFiles = __TS__ArrayFilter( -- 1611
		__TS__ArrayMap( -- 1611
			__TS__ArrayFilter( -- 1611
				filesHint or ({}), -- 1611
				function(____, item) return type(item) == "string" end -- 1612
			), -- 1612
			function(____, item) return __TS__StringTrim(sanitizeUTF8(item)) end -- 1613
		), -- 1613
		function(____, item) return item ~= "" end -- 1614
	) -- 1614
	if normalizedTitle ~= "" then -- 1614
		sections[#sections + 1] = "Task: " .. normalizedTitle -- 1616
	end -- 1616
	if normalizedExpected ~= "" then -- 1616
		sections[#sections + 1] = "Expected output: " .. normalizedExpected -- 1619
	end -- 1619
	if #normalizedFiles > 0 then -- 1619
		sections[#sections + 1] = "Files hint:\n- " .. table.concat(normalizedFiles, "\n- ") -- 1622
	end -- 1622
	return __TS__StringTrim(table.concat(sections, "\n\n")) -- 1624
end -- 1624
function normalizeSessionRuntimeState(session) -- 1627
	if session.currentTaskId == nil or session.currentTaskStatus ~= "RUNNING" then -- 1627
		return session -- 1629
	end -- 1629
	if activeStopTokens[session.currentTaskId] ~= nil then -- 1629
		return session -- 1632
	end -- 1632
	if activeLocalAgentControls[session.currentTaskId] ~= nil then -- 1632
		return session -- 1635
	end -- 1635
	local pendingToolRows = queryRows(("SELECT id, result_json FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND tool IN (?, ?, ?) AND status IN ('PENDING', 'RUNNING')", { -- 1637
		session.id, -- 1640
		session.currentTaskId, -- 1640
		"fetch_url", -- 1640
		"execute_command", -- 1640
		"analyze_image" -- 1640
	}) or ({}) -- 1640
	if #pendingToolRows > 0 then -- 1640
		local t = now() -- 1643
		do -- 1643
			local i = 0 -- 1644
			while i < #pendingToolRows do -- 1644
				local row = pendingToolRows[i + 1] -- 1645
				local result = decodeJsonObject(toStr(row[2])) or ({}) -- 1646
				result.success = false -- 1647
				result.state = "failed" -- 1648
				result.interrupted = true -- 1649
				result.message = "tool call was interrupted because the program exited before it completed." -- 1650
				DB:exec( -- 1651
					("UPDATE " .. TABLE_STEP) .. " SET status = 'FAILED', result_json = ?, updated_at = ? WHERE id = ?", -- 1651
					{ -- 1653
						encodeJson(result), -- 1653
						t, -- 1653
						row[1] -- 1653
					} -- 1653
				) -- 1653
				i = i + 1 -- 1644
			end -- 1644
		end -- 1644
		Tools.setTaskStatus(session.currentTaskId, "FAILED") -- 1656
		setSessionState(session.id, "FAILED", session.currentTaskId, "FAILED") -- 1657
		return __TS__ObjectAssign({}, session, {status = "FAILED", currentTaskStatus = "FAILED", updatedAt = t}) -- 1658
	end -- 1658
	Tools.setTaskStatus(session.currentTaskId, "STOPPED") -- 1665
	setSessionState(session.id, "STOPPED", session.currentTaskId, "STOPPED") -- 1666
	return __TS__ObjectAssign( -- 1667
		{}, -- 1667
		session, -- 1668
		{ -- 1667
			status = "STOPPED", -- 1669
			currentTaskStatus = "STOPPED", -- 1670
			updatedAt = now() -- 1671
		} -- 1671
	) -- 1671
end -- 1671
function setSessionState(sessionId, status, currentTaskId, currentTaskStatus) -- 1675
	DB:exec( -- 1676
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET status = ?, current_task_id = ?, current_task_status = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1676
		{ -- 1680
			status, -- 1681
			currentTaskId or 0, -- 1682
			currentTaskStatus or status, -- 1683
			now(), -- 1684
			sessionId -- 1685
		} -- 1685
	) -- 1685
end -- 1685
function decodeSessionMetrics(text) -- 1690
	local metrics = decodeJsonObject(text) -- 1691
	local context = metrics and metrics.context -- 1692
	if (context and context.source) == "llm_input_estimate" and type(context.maxTokens) == "number" and context.maxTokens > 0 and type(context.messagesTokens) == "number" then -- 1692
		local usedTokens = context.messagesTokens + (context.optionsTokens or 0) + (context.toolDefinitionsTokens or 0) + (context.structuralOverhead or 0) -- 1695
		return __TS__ObjectAssign( -- 1697
			{}, -- 1697
			metrics, -- 1698
			{context = __TS__ObjectAssign( -- 1697
				{}, -- 1699
				context, -- 1700
				{ -- 1699
					usedTokens = usedTokens, -- 1701
					ratio = math.max( -- 1702
						0, -- 1702
						math.min(1, usedTokens / context.maxTokens) -- 1702
					), -- 1702
					source = "llm_input_only_estimate" -- 1703
				} -- 1703
			)} -- 1703
		) -- 1703
	end -- 1703
	return metrics -- 1707
end -- 1707
function mergeAgentMetrics(current, next) -- 1710
	return __TS__ObjectAssign({}, current or ({}), next) -- 1711
end -- 1711
function updateSessionMetrics(sessionId, metrics) -- 1717
	local session = getSessionItem(sessionId) -- 1718
	if not session then -- 1718
		return nil -- 1719
	end -- 1719
	local merged = mergeAgentMetrics(session.metrics, metrics) -- 1720
	DB:exec( -- 1721
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET metrics_json = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1721
		{ -- 1725
			encodeJson(merged), -- 1726
			now(), -- 1727
			sessionId -- 1728
		} -- 1728
	) -- 1728
	return merged -- 1731
end -- 1731
function clearSessionTokenUsage(sessionId) -- 1734
	local session = getSessionItem(sessionId) -- 1735
	if not session then -- 1735
		return nil -- 1736
	end -- 1736
	local metrics = __TS__ObjectAssign({}, session.metrics or ({})) -- 1737
	__TS__Delete(metrics, "usage") -- 1738
	__TS__Delete(metrics, "visionUsage") -- 1739
	DB:exec( -- 1740
		("UPDATE " .. TABLE_SESSION) .. "\n\t\tSET metrics_json = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1740
		{ -- 1744
			encodeJson(metrics), -- 1745
			now(), -- 1746
			sessionId -- 1747
		} -- 1747
	) -- 1747
	return metrics -- 1750
end -- 1750
function getInitialTokenUsage(session) -- 1753
	local ____opt_115 = session.metrics -- 1753
	local usage = ____opt_115 and ____opt_115.usage -- 1754
	if not usage or (usage.requestCount or 0) <= 0 then -- 1754
		return nil -- 1755
	end -- 1755
	return { -- 1756
		inputTokens = usage.inputTokens or 0, -- 1757
		outputTokens = usage.outputTokens or 0, -- 1758
		totalTokens = usage.totalTokens, -- 1759
		cachedInputTokens = usage.cachedInputTokens, -- 1760
		cacheMissInputTokens = usage.cacheMissInputTokens, -- 1761
		reasoningOutputTokens = usage.reasoningOutputTokens, -- 1762
		requestCount = usage.requestCount or 0, -- 1763
		cacheReportedRequestCount = usage.cacheReportedRequestCount, -- 1764
		model = usage.model or "", -- 1765
		phase = usage.phase or "", -- 1766
		step = usage.step or 0, -- 1767
		updatedAt = usage.updatedAt or now() -- 1768
	} -- 1768
end -- 1768
function setSessionStateForTaskEvent(sessionId, taskId, status, currentTaskStatus) -- 1772
	if taskId == nil or taskId <= 0 then -- 1772
		setSessionState(sessionId, status, taskId, currentTaskStatus) -- 1774
		return -- 1775
	end -- 1775
	local row = getSessionRow(sessionId) -- 1777
	if not row then -- 1777
		return -- 1778
	end -- 1778
	local session = rowToSession(row) -- 1779
	if session.currentTaskId ~= taskId then -- 1779
		Log( -- 1781
			"Info", -- 1781
			(((("[AgentSession] ignore stale task event session=" .. tostring(sessionId)) .. " eventTask=") .. tostring(taskId)) .. " currentTask=") .. tostring(session.currentTaskId) -- 1781
		) -- 1781
		return -- 1782
	end -- 1782
	setSessionState(sessionId, status, taskId, currentTaskStatus) -- 1784
end -- 1784
function insertMessage(sessionId, role, content, taskId, displayContent) -- 1787
	local t = now() -- 1788
	DB:exec( -- 1789
		("INSERT INTO " .. TABLE_MESSAGE) .. "(session_id, task_id, role, content, display_content, created_at, updated_at)\n\t\tVALUES(?, ?, ?, ?, ?, ?, ?)", -- 1789
		{ -- 1792
			sessionId, -- 1793
			taskId or 0, -- 1794
			role, -- 1795
			sanitizeUTF8(content), -- 1796
			displayContent and sanitizeUTF8(displayContent) or "", -- 1797
			t, -- 1798
			t -- 1799
		} -- 1799
	) -- 1799
	return getLastInsertRowId() -- 1802
end -- 1802
function updateMessage(messageId, content) -- 1805
	DB:exec( -- 1806
		("UPDATE " .. TABLE_MESSAGE) .. " SET content = ?, updated_at = ? WHERE id = ?", -- 1806
		{ -- 1808
			sanitizeUTF8(content), -- 1808
			now(), -- 1808
			messageId -- 1808
		} -- 1808
	) -- 1808
end -- 1808
function updateUserMessageForTask(messageId, content, taskId) -- 1812
	DB:exec( -- 1813
		("UPDATE " .. TABLE_MESSAGE) .. "\n\t\tSET content = ?, task_id = ?, updated_at = ?\n\t\tWHERE id = ?", -- 1813
		{ -- 1817
			sanitizeUTF8(content), -- 1817
			taskId, -- 1817
			now(), -- 1817
			messageId -- 1817
		} -- 1817
	) -- 1817
end -- 1817
function removeContinuableTaskSummary(session) -- 1877
	local taskId = session.currentTaskId -- 1878
	if taskId == nil then -- 1878
		return -- 1879
	end -- 1879
	DB:exec(("DELETE FROM " .. TABLE_MESSAGE) .. " WHERE session_id = ? AND task_id = ? AND role = ?", {session.id, taskId, "assistant"}) -- 1880
end -- 1880
function upsertAssistantMessage(sessionId, taskId, content) -- 1892
	local row = queryOne(("SELECT id FROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND task_id = ? AND role = ?\n\t\tORDER BY id DESC LIMIT 1", {sessionId, taskId, "assistant"}) -- 1893
	if row and type(row[1]) == "number" then -- 1893
		updateMessage(row[1], content) -- 1900
		return row[1] -- 1901
	end -- 1901
	return insertMessage(sessionId, "assistant", content, taskId) -- 1903
end -- 1903
function upsertStep(sessionId, taskId, step, tool, patch) -- 1906
	local row = queryOne(("SELECT id FROM " .. TABLE_STEP) .. " WHERE session_id = ? AND task_id = ? AND step = ?", {sessionId, taskId, step}) -- 1916
	local reason = sanitizeUTF8(patch.reason or "") -- 1920
	local reasoningContent = sanitizeUTF8(patch.reasoningContent or "") -- 1921
	local paramsJson = patch.params and encodeJson(patch.params) or "" -- 1922
	local resultJson = patch.result and encodeJson(patch.result) or "" -- 1923
	local filesJson = patch.files and encodeJson(patch.files) or "" -- 1924
	local statusPatch = patch.status or "" -- 1925
	local status = patch.status or "PENDING" -- 1926
	if not row then -- 1926
		local t = now() -- 1928
		DB:exec(("INSERT INTO " .. TABLE_STEP) .. "(session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at)\n\t\t\tVALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", { -- 1929
			sessionId, -- 1933
			taskId, -- 1934
			step, -- 1935
			tool, -- 1936
			status, -- 1937
			reason, -- 1938
			reasoningContent, -- 1939
			paramsJson, -- 1940
			resultJson, -- 1941
			patch.checkpointId or 0, -- 1942
			patch.checkpointSeq or 0, -- 1943
			filesJson, -- 1944
			t, -- 1945
			t -- 1946
		}) -- 1946
		return -- 1949
	end -- 1949
	DB:exec( -- 1951
		("UPDATE " .. TABLE_STEP) .. "\n\t\tSET tool = ?, status = CASE WHEN ? = '' THEN status ELSE ? END,\n\t\t\treason = CASE WHEN ? = '' THEN reason ELSE ? END,\n\t\t\treasoning_content = CASE WHEN ? = '' THEN reasoning_content ELSE ? END,\n\t\t\tparams_json = CASE WHEN ? = '' THEN params_json ELSE ? END,\n\t\t\tresult_json = CASE WHEN ? = '' THEN result_json ELSE ? END,\n\t\t\tcheckpoint_id = CASE WHEN ? > 0 THEN ? ELSE checkpoint_id END,\n\t\t\tcheckpoint_seq = CASE WHEN ? > 0 THEN ? ELSE checkpoint_seq END,\n\t\t\tfiles_json = CASE WHEN ? = '' THEN files_json ELSE ? END,\n\t\t\tupdated_at = ?\n\t\tWHERE id = ?", -- 1951
		{ -- 1963
			tool, -- 1964
			statusPatch, -- 1965
			status, -- 1966
			reason, -- 1967
			reason, -- 1968
			reasoningContent, -- 1969
			reasoningContent, -- 1970
			paramsJson, -- 1971
			paramsJson, -- 1972
			resultJson, -- 1973
			resultJson, -- 1974
			patch.checkpointId or 0, -- 1975
			patch.checkpointId or 0, -- 1976
			patch.checkpointSeq or 0, -- 1977
			patch.checkpointSeq or 0, -- 1978
			filesJson, -- 1979
			filesJson, -- 1980
			now(), -- 1981
			row[1] -- 1982
		} -- 1982
	) -- 1982
end -- 1982
function getNextStepNumber(sessionId, taskId) -- 1987
	local row = queryOne(("SELECT MAX(step) FROM " .. TABLE_STEP) .. " WHERE session_id = ? AND task_id = ?", {sessionId, taskId}) -- 1988
	local current = row and type(row[1]) == "number" and row[1] or 0 -- 1992
	return math.max(0, current) + 1 -- 1993
end -- 1993
function appendHandoffSystemStep(sessionId, ownerTaskId, targetTaskId, reason, result, params) -- 2034
	local step = getNextStepNumber(sessionId, ownerTaskId) -- 2042
	local t = now() -- 2043
	local sqls = { -- 2044
		{ -- 2045
			("INSERT INTO " .. TABLE_STEP) .. "(session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at)\n\t\t\tVALUES(?, ?, ?, ?, ?, ?, '', ?, ?, 0, 0, '', ?, ?)", -- 2045
			{{ -- 2048
				sessionId, -- 2049
				ownerTaskId, -- 2050
				step, -- 2051
				"sub_agent_handoff", -- 2052
				"DONE", -- 2053
				sanitizeUTF8(reason), -- 2054
				encodeJson(params), -- 2055
				encodeJson(result), -- 2056
				t, -- 2057
				t -- 2058
			}} -- 2058
		}, -- 2058
		{("INSERT OR IGNORE INTO " .. TABLE_TASK_REFERENCE) .. "(owner_task_id, target_task_id, kind, created_at)\n\t\t\tVALUES(?, ?, 'sub_agent_handoff', ?)", {{ownerTaskId, targetTaskId, t}}} -- 2061
	} -- 2061
	if not DB:transaction(sqls) then -- 2061
		return nil -- 2067
	end -- 2067
	return getStepItem(sessionId, ownerTaskId, step) -- 2068
end -- 2068
function finalizeTaskSteps(sessionId, taskId, finalSteps, finalStatus) -- 2071
	if taskId <= 0 then -- 2071
		return -- 2072
	end -- 2072
	if finalSteps ~= nil and finalSteps >= 0 then -- 2072
		DB:exec(("DELETE FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND task_id = ? AND step > ?", {sessionId, taskId, finalSteps}) -- 2074
	end -- 2074
	if not finalStatus then -- 2074
		return -- 2080
	end -- 2080
	if finalSteps ~= nil and finalSteps >= 0 then -- 2080
		DB:exec( -- 2082
			("UPDATE " .. TABLE_STEP) .. "\n\t\t\tSET status = ?, updated_at = ?\n\t\t\tWHERE session_id = ? AND task_id = ? AND step <= ? AND status IN ('PENDING', 'RUNNING')", -- 2082
			{ -- 2086
				finalStatus, -- 2086
				now(), -- 2086
				sessionId, -- 2086
				taskId, -- 2086
				finalSteps -- 2086
			} -- 2086
		) -- 2086
		return -- 2088
	end -- 2088
	DB:exec( -- 2090
		("UPDATE " .. TABLE_STEP) .. "\n\t\tSET status = ?, updated_at = ?\n\t\tWHERE session_id = ? AND task_id = ? AND status IN ('PENDING', 'RUNNING')", -- 2090
		{ -- 2094
			finalStatus, -- 2094
			now(), -- 2094
			sessionId, -- 2094
			taskId -- 2094
		} -- 2094
	) -- 2094
end -- 2094
function emitAgentSessionPatch(sessionId, patch) -- 2121
	local text = safeJsonEncode(__TS__ObjectAssign({name = "AgentSessionPatch", sessionId = sessionId}, patch)) -- 2122
	if not text then -- 2122
		return -- 2127
	end -- 2127
	local failed = publishSessionPatch(sessionId, text) -- 2128
	if failed > 0 then -- 2128
		Log( -- 2129
			"Warn", -- 2129
			("[AgentSession] " .. tostring(failed)) .. " patch subscribers failed" -- 2129
		) -- 2129
	end -- 2129
	if HttpServer ~= nil and HttpServer.wsConnectionCount > 0 then -- 2129
		emit("AppWS", "Send", text) -- 2130
	end -- 2130
end -- 2130
function emitSessionDeletedPatch(sessionId, rootSessionId, projectRoot) -- 2133
	emitAgentSessionPatch( -- 2134
		sessionId, -- 2134
		{ -- 2134
			sessionDeleted = true, -- 2135
			relatedSessions = listRelatedSessions(rootSessionId) -- 2136
		} -- 2136
	) -- 2136
	local rootSession = getSessionItem(rootSessionId) -- 2138
	if rootSession then -- 2138
		emitAgentSessionPatch( -- 2140
			rootSessionId, -- 2140
			{ -- 2140
				session = rootSession, -- 2141
				relatedSessions = listRelatedSessions(rootSessionId) -- 2142
			} -- 2142
		) -- 2142
	end -- 2142
end -- 2142
function flushPendingSubAgentHandoffs(rootSession) -- 2147
	if rootSession.kind ~= "main" then -- 2147
		return -- 2148
	end -- 2148
	if rootSession.currentTaskStatus == "RUNNING" then -- 2148
		return -- 2150
	end -- 2150
	local items = __TS__ArrayFilter( -- 2152
		handoffs:list(rootSession.projectRoot, rootSession.memoryScope), -- 2152
		function(____, item) return not handoffs:timelinePublished(rootSession, item) end -- 2153
	) -- 2153
	if #items == 0 then -- 2153
		return -- 2154
	end -- 2154
	local ____temp_120 -- 2155
	if rootSession.currentTaskStatus == "DONE" then -- 2155
		____temp_120 = rootSession.currentTaskId -- 2155
	else -- 2155
		____temp_120 = nil -- 2155
	end -- 2155
	local handoffTaskId = ____temp_120 -- 2155
	if handoffTaskId == nil then -- 2155
		local taskRes = Tools.createTask( -- 2157
			("[sub_agent_handoff] " .. tostring(#items)) .. " item(s)", -- 2157
			"code" -- 2157
		) -- 2157
		if not taskRes.success then -- 2157
			Log( -- 2159
				"Warn", -- 2159
				(("[AgentSession] failed to create sub-agent handoff task for root=" .. tostring(rootSession.id)) .. ": ") .. taskRes.message -- 2159
			) -- 2159
			return -- 2160
		end -- 2160
		handoffTaskId = taskRes.taskId -- 2162
		Tools.setTaskStatus(handoffTaskId, "DONE") -- 2163
		if rootSession.currentTaskId == nil then -- 2163
			setSessionState(rootSession.id, "DONE", handoffTaskId, "DONE") -- 2165
			emitAgentSessionPatch( -- 2166
				rootSession.id, -- 2166
				{session = getSessionItem(rootSession.id)} -- 2166
			) -- 2166
		end -- 2166
	end -- 2166
	do -- 2166
		local i = 0 -- 2169
		while i < #items do -- 2169
			local item = items[i + 1] -- 2170
			local step = appendHandoffSystemStep( -- 2171
				rootSession.id, -- 2172
				handoffTaskId, -- 2173
				item.sourceTaskId, -- 2174
				item.message, -- 2175
				{ -- 2176
					sourceSessionId = item.sourceSessionId, -- 2177
					sourceTitle = item.sourceTitle, -- 2178
					sourceTaskId = item.sourceTaskId, -- 2179
					success = item.success == true, -- 2180
					status = item.status, -- 2181
					summary = item.message, -- 2182
					resultFilePath = item.resultFilePath or "", -- 2183
					artifactDir = item.artifactDir or "", -- 2184
					finishedAt = item.finishedAt or "", -- 2185
					changeSet = item.changeSet, -- 2186
					handoffEvidence = item.handoffEvidence, -- 2187
					memoryEntry = item.memoryEntry, -- 2188
					completion = item.completion -- 2189
				}, -- 2189
				{ -- 2191
					sourceSessionId = item.sourceSessionId, -- 2192
					sourceTitle = item.sourceTitle, -- 2193
					sourceTaskId = item.sourceTaskId, -- 2194
					prompt = item.prompt, -- 2195
					goal = item.goal ~= "" and item.goal or item.sourceTitle, -- 2196
					expectedOutput = item.expectedOutput or "", -- 2197
					filesHint = item.filesHint or ({}), -- 2198
					resultFilePath = item.resultFilePath or "", -- 2199
					artifactDir = item.artifactDir or "", -- 2200
					changeSet = item.changeSet, -- 2201
					handoffEvidence = item.handoffEvidence, -- 2202
					memoryEntry = item.memoryEntry, -- 2203
					completion = item.completion -- 2204
				} -- 2204
			) -- 2204
			if step then -- 2204
				emitAgentSessionPatch(rootSession.id, {step = step}) -- 2208
				if not handoffs:mark(rootSession, item.id, "timeline") then -- 2208
					Log("Warn", "[AgentSession] failed to acknowledge sub-agent handoff timeline id=" .. item.id) -- 2210
				end -- 2210
			else -- 2210
				Log( -- 2213
					"Warn", -- 2213
					(("[AgentSession] failed to persist sub-agent handoff reference owner=" .. tostring(handoffTaskId)) .. " target=") .. tostring(item.sourceTaskId) -- 2213
				) -- 2213
			end -- 2213
			i = i + 1 -- 2169
		end -- 2169
	end -- 2169
end -- 2169
function applyEvent(sessionId, event) -- 2226
	if not getSessionItem(sessionId) then -- 2226
		streamUpdates:clear(sessionId) -- 2228
		if (event.type == "task_finished" or event.type == "task_waiting_for_user") and event.taskId ~= nil then -- 2228
			__TS__Delete(activeStopTokens, event.taskId) -- 2230
			__TS__Delete(finalizingSubSessionTaskIds, event.taskId) -- 2231
		end -- 2231
		return -- 2233
	end -- 2233
	repeat -- 2233
		local ____switch419 = event.type -- 2233
		local metrics, startedSession -- 2233
		local ____cond419 = ____switch419 == "task_started" -- 2233
		if ____cond419 then -- 2233
			streamUpdates:clear(sessionId) -- 2237
			setSessionStateForTaskEvent(sessionId, event.taskId, "RUNNING", "RUNNING") -- 2238
			local ____event_resumed_123 -- 2239
			if event.resumed then -- 2239
				local ____opt_121 = getSessionItem(sessionId) -- 2239
				____event_resumed_123 = ____opt_121 and ____opt_121.metrics -- 2240
			else -- 2240
				____event_resumed_123 = clearSessionTokenUsage(sessionId) -- 2241
			end -- 2241
			metrics = ____event_resumed_123 -- 2239
			startedSession = getSessionItem(sessionId) -- 2242
			emitAgentSessionPatch( -- 2243
				sessionId, -- 2243
				{ -- 2243
					session = startedSession, -- 2244
					metrics = metrics, -- 2245
					hasActivePlan = startedSession ~= nil and Content:exist(Path( -- 2246
						startedSession.projectRoot, -- 2247
						AgentRuntimePolicy.getAgentPlanFile(startedSession.memoryScope) -- 2247
					)) and Content:exist(Path( -- 2247
						startedSession.projectRoot, -- 2248
						AgentRuntimePolicy.getAgentProgressFile(startedSession.memoryScope) -- 2248
					)) -- 2248
				} -- 2248
			) -- 2248
			break -- 2250
		end -- 2250
		____cond419 = ____cond419 or ____switch419 == "decision_made" -- 2250
		if ____cond419 then -- 2250
			upsertStep( -- 2252
				sessionId, -- 2252
				event.taskId, -- 2252
				event.step, -- 2252
				event.tool, -- 2252
				{status = "PENDING", reason = event.reason, reasoningContent = event.reasoningContent, params = event.tool == "ask_user" and ({storage = PENDING_QUESTIONNAIRE_FILE}) or event.params} -- 2252
			) -- 2252
			emitAgentSessionPatch( -- 2260
				sessionId, -- 2260
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2260
			) -- 2260
			break -- 2263
		end -- 2263
		____cond419 = ____cond419 or ____switch419 == "tool_started" -- 2263
		if ____cond419 then -- 2263
			upsertStep( -- 2265
				sessionId, -- 2265
				event.taskId, -- 2265
				event.step, -- 2265
				event.tool, -- 2265
				{status = "RUNNING"} -- 2265
			) -- 2265
			emitAgentSessionPatch( -- 2268
				sessionId, -- 2268
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2268
			) -- 2268
			break -- 2271
		end -- 2271
		____cond419 = ____cond419 or ____switch419 == "tool_finished" -- 2271
		if ____cond419 then -- 2271
			do -- 2271
				upsertStep( -- 2273
					sessionId, -- 2273
					event.taskId, -- 2273
					event.step, -- 2273
					event.tool, -- 2273
					{status = event.execution.status, reason = event.reason, result = event.result} -- 2273
				) -- 2273
				emitAgentSessionPatch( -- 2281
					sessionId, -- 2281
					{step = getStepItem(sessionId, event.taskId, event.step)} -- 2281
				) -- 2281
				break -- 2284
			end -- 2284
		end -- 2284
		____cond419 = ____cond419 or ____switch419 == "tool_progress" -- 2284
		if ____cond419 then -- 2284
			do -- 2284
				local currentStep = getStepItem(sessionId, event.taskId, event.step) -- 2288
				if currentStep and currentStep.status ~= "PENDING" and currentStep.status ~= "RUNNING" then -- 2288
					break -- 2290
				end -- 2290
			end -- 2290
			upsertStep( -- 2293
				sessionId, -- 2293
				event.taskId, -- 2293
				event.step, -- 2293
				event.tool, -- 2293
				{status = "RUNNING", result = event.result} -- 2293
			) -- 2293
			emitAgentSessionPatch( -- 2297
				sessionId, -- 2297
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2297
			) -- 2297
			break -- 2300
		end -- 2300
		____cond419 = ____cond419 or ____switch419 == "checkpoint_created" -- 2300
		if ____cond419 then -- 2300
			upsertStep( -- 2302
				sessionId, -- 2302
				event.taskId, -- 2302
				event.step, -- 2302
				event.tool, -- 2302
				{checkpointId = event.checkpointId, checkpointSeq = event.checkpointSeq, files = event.files} -- 2302
			) -- 2302
			emitAgentSessionPatch( -- 2307
				sessionId, -- 2307
				{ -- 2307
					step = getStepItem(sessionId, event.taskId, event.step), -- 2308
					checkpoint = Tools.getCheckpoint(event.checkpointId) -- 2309
				} -- 2309
			) -- 2309
			break -- 2311
		end -- 2311
		____cond419 = ____cond419 or ____switch419 == "memory_compression_started" -- 2311
		if ____cond419 then -- 2311
			upsertStep( -- 2313
				sessionId, -- 2313
				event.taskId, -- 2313
				event.step, -- 2313
				event.tool, -- 2313
				{status = "RUNNING", reason = event.reason, params = event.params} -- 2313
			) -- 2313
			emitAgentSessionPatch( -- 2318
				sessionId, -- 2318
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2318
			) -- 2318
			break -- 2321
		end -- 2321
		____cond419 = ____cond419 or ____switch419 == "memory_compression_finished" -- 2321
		if ____cond419 then -- 2321
			upsertStep( -- 2323
				sessionId, -- 2323
				event.taskId, -- 2323
				event.step, -- 2323
				event.tool, -- 2323
				{status = event.result.success == true and "DONE" or "FAILED", reason = event.reason, result = event.result} -- 2323
			) -- 2323
			emitAgentSessionPatch( -- 2328
				sessionId, -- 2328
				{step = getStepItem(sessionId, event.taskId, event.step)} -- 2328
			) -- 2328
			break -- 2331
		end -- 2331
		____cond419 = ____cond419 or ____switch419 == "metrics_updated" -- 2331
		if ____cond419 then -- 2331
			do -- 2331
				local metrics = updateSessionMetrics(sessionId, event.metrics) -- 2333
				emitAgentSessionPatch(sessionId, {metrics = metrics}) -- 2334
				break -- 2337
			end -- 2337
		end -- 2337
		____cond419 = ____cond419 or ____switch419 == "assistant_message_updated" -- 2337
		if ____cond419 then -- 2337
			do -- 2337
				local session = getSessionItem(sessionId) -- 2340
				if (session and session.currentTaskId) ~= event.taskId then -- 2340
					streamUpdates:clear(sessionId, event.taskId) -- 2342
					break -- 2342
				end -- 2342
				streamUpdates:update( -- 2344
					sessionId, -- 2344
					event.taskId, -- 2344
					event.step, -- 2344
					event, -- 2344
					App.runningTime -- 2344
				) -- 2344
				scheduleStreamFlush() -- 2345
				break -- 2346
			end -- 2346
		end -- 2346
		____cond419 = ____cond419 or ____switch419 == "assistant_message_finished" -- 2346
		if ____cond419 then -- 2346
			do -- 2346
				local ____opt_126 = getSessionItem(sessionId) -- 2346
				if (____opt_126 and ____opt_126.currentTaskId) ~= event.taskId then -- 2346
					streamUpdates:clear(sessionId, event.taskId) -- 2350
					break -- 2350
				end -- 2350
				streamUpdates:finish(sessionId, event.taskId, event.step) -- 2352
				upsertStep( -- 2353
					sessionId, -- 2353
					event.taskId, -- 2353
					event.step, -- 2353
					"message", -- 2353
					{status = "DONE", reason = event.content, reasoningContent = event.reasoningContent, result = event.result} -- 2353
				) -- 2353
				emitAgentSessionPatch( -- 2359
					sessionId, -- 2359
					{step = getStepItem(sessionId, event.taskId, event.step)} -- 2359
				) -- 2359
				break -- 2362
			end -- 2362
		end -- 2362
		____cond419 = ____cond419 or ____switch419 == "task_waiting_for_user" -- 2362
		if ____cond419 then -- 2362
			do -- 2362
				local ____opt_128 = getSessionItem(sessionId) -- 2362
				if (____opt_128 and ____opt_128.currentTaskId) ~= event.taskId then -- 2362
					streamUpdates:clear(sessionId, event.taskId) -- 2366
					break -- 2366
				end -- 2366
				streamUpdates:clear(sessionId, event.taskId, App.runningTime) -- 2368
				setSessionStateForTaskEvent(sessionId, event.taskId, "WAITING_USER", "WAITING_USER") -- 2369
				__TS__Delete(activeStopTokens, event.taskId) -- 2370
				emitAgentSessionPatch( -- 2371
					sessionId, -- 2371
					{ -- 2371
						session = getSessionItem(sessionId), -- 2372
						pendingQuestionnaire = getPendingQuestionnaire(sessionId) -- 2373
					} -- 2373
				) -- 2373
				break -- 2375
			end -- 2375
		end -- 2375
		____cond419 = ____cond419 or ____switch419 == "task_finished" -- 2375
		if ____cond419 then -- 2375
			do -- 2375
				local session = getSessionItem(sessionId) -- 2378
				if session and event.taskId ~= nil and session.currentTaskId ~= event.taskId then -- 2378
					__TS__Delete(activeStopTokens, event.taskId) -- 2380
					streamUpdates:clear(sessionId, event.taskId) -- 2381
					Log( -- 2382
						"Info", -- 2382
						(((("[AgentSession] ignore stale task finish session=" .. tostring(sessionId)) .. " eventTask=") .. tostring(event.taskId)) .. " currentTask=") .. tostring(session.currentTaskId) -- 2382
					) -- 2382
					break -- 2383
				end -- 2383
				streamUpdates:clear(sessionId, event.taskId, App.runningTime) -- 2385
				local ____opt_130 = activeStopTokens[event.taskId or -1] -- 2385
				local stopped = (____opt_130 and ____opt_130.stopped) == true or session ~= nil and session.currentTaskId == event.taskId and session.currentTaskStatus == "STOPPED" -- 2386
				local finalStatus = event.success and "DONE" or (stopped and "STOPPED" or "FAILED") -- 2388
				local isSubSession = (session and session.kind) == "sub" -- 2391
				local sessionStatus = isSubSession and "RUNNING" or finalStatus -- 2392
				if isSubSession and event.taskId ~= nil then -- 2392
					finalizingSubSessionTaskIds[event.taskId] = true -- 2394
				end -- 2394
				setSessionStateForTaskEvent(sessionId, event.taskId, sessionStatus, sessionStatus) -- 2396
				if event.taskId ~= nil then -- 2396
					local removedStepIds = deleteMessageSteps(sessionId, event.taskId) -- 2398
					local ____finalizeTaskSteps_136 = finalizeTaskSteps -- 2399
					local ____array_135 = __TS__SparseArrayNew( -- 2399
						sessionId, -- 2400
						event.taskId, -- 2401
						type(event.steps) == "number" and math.max( -- 2402
							0, -- 2402
							math.floor(event.steps) -- 2402
						) or nil -- 2402
					) -- 2402
					local ____event_success_134 -- 2403
					if event.success then -- 2403
						____event_success_134 = nil -- 2403
					else -- 2403
						____event_success_134 = stopped and "STOPPED" or "FAILED" -- 2403
					end -- 2403
					__TS__SparseArrayPush(____array_135, ____event_success_134) -- 2403
					____finalizeTaskSteps_136(__TS__SparseArraySpread(____array_135)) -- 2399
					local messageId = upsertAssistantMessage(sessionId, event.taskId, event.message) -- 2405
					if not isSubSession then -- 2405
						__TS__Delete(activeStopTokens, event.taskId) -- 2407
					end -- 2407
					emitAgentSessionPatch( -- 2409
						sessionId, -- 2409
						{ -- 2409
							session = getSessionItem(sessionId), -- 2410
							message = getMessageItem(messageId), -- 2411
							removedStepIds = removedStepIds -- 2412
						} -- 2412
					) -- 2412
				end -- 2412
				local updatedSession = getSessionItem(sessionId) -- 2415
				if (updatedSession and updatedSession.kind) == "main" then -- 2415
					flushPendingSubAgentHandoffs(updatedSession) -- 2417
				end -- 2417
				break -- 2419
			end -- 2419
		end -- 2419
	until true -- 2419
end -- 2419
--- Opening restores the latest session; only an explicit new request creates another main.
function ____exports.createSession(projectRoot, title, newSession) -- 2425
	if title == nil then -- 2425
		title = "" -- 2425
	end -- 2425
	if newSession == nil then -- 2425
		newSession = false -- 2425
	end -- 2425
	local storage = requireAgentStorage() -- 2426
	if not storage.success then -- 2426
		return storage -- 2427
	end -- 2427
	if not isValidProjectRoot(projectRoot) then -- 2427
		return {success = false, message = "invalid projectRoot"} -- 2429
	end -- 2429
	local row = queryOne(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main'\n\t\tORDER BY updated_at DESC, id DESC\n\t\tLIMIT 1", {projectRoot}) -- 2431
	if row and not newSession then -- 2431
		return { -- 2440
			success = true, -- 2440
			session = restorePendingQuestionnaireState(rowToSession(row)).session -- 2440
		} -- 2440
	end -- 2440
	local t = now() -- 2442
	DB:exec( -- 2443
		("INSERT INTO " .. TABLE_SESSION) .. "(project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_status, created_at, updated_at, work_mode)\n\t\tVALUES(?, ?, 'main', 0, 0, 'main', 'IDLE', 'IDLE', ?, ?, 'code')", -- 2443
		{ -- 2446
			projectRoot, -- 2446
			title ~= "" and title or Path:getFilename(projectRoot), -- 2446
			t, -- 2446
			t -- 2446
		} -- 2446
	) -- 2446
	local sessionId = getLastInsertRowId() -- 2448
	local memoryScope = newSession and "sessions/" .. tostring(sessionId) or "main" -- 2451
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET root_session_id = ?, memory_scope = ? WHERE id = ?", {sessionId, memoryScope, sessionId}) -- 2452
	__TS__New(DualLayerStorage, projectRoot, memoryScope) -- 2453
	local session = getSessionItem(sessionId) -- 2454
	if not session then -- 2454
		return {success = false, message = "failed to create session"} -- 2456
	end -- 2456
	return {success = true, session = session} -- 2458
end -- 2425
function ____exports.createSubSession(parentSessionId, title) -- 2473
	if title == nil then -- 2473
		title = "" -- 2473
	end -- 2473
	local storage = requireAgentStorage() -- 2474
	if not storage.success then -- 2474
		return storage -- 2475
	end -- 2475
	local parent = getSessionItem(parentSessionId) -- 2476
	if not parent then -- 2476
		return {success = false, message = "parent session not found"} -- 2478
	end -- 2478
	local rootId = getSessionRootId(parent) -- 2480
	if isProjectTaskAdmissionClosed(parent.projectRoot) then -- 2480
		return {success = false, message = "project task admission is closed"} -- 2481
	end -- 2481
	local t = now() -- 2482
	DB:exec( -- 2483
		("INSERT INTO " .. TABLE_SESSION) .. "(project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_status, created_at, updated_at)\n\t\tVALUES(?, ?, 'sub', ?, ?, '', 'IDLE', 'IDLE', ?, ?)", -- 2483
		{ -- 2486
			parent.projectRoot, -- 2486
			title ~= "" and title or "Sub " .. tostring(rootId), -- 2486
			rootId, -- 2486
			parent.id, -- 2486
			t, -- 2486
			t -- 2486
		} -- 2486
	) -- 2486
	local sessionId = getLastInsertRowId() -- 2488
	local memoryScope = "subagents/" .. tostring(sessionId) -- 2489
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET memory_scope = ? WHERE id = ?", {memoryScope, sessionId}) -- 2490
	local session = getSessionItem(sessionId) -- 2491
	if not session then -- 2491
		return {success = false, message = "failed to create sub session"} -- 2493
	end -- 2493
	local parentStorage = __TS__New(DualLayerStorage, parent.projectRoot, parent.memoryScope) -- 2495
	local subStorage = __TS__New(DualLayerStorage, parent.projectRoot, memoryScope) -- 2496
	subStorage:writeMemory(parentStorage:readMemory()) -- 2497
	return {success = true, session = session} -- 2498
end -- 2473
function spawnSubAgentSession(request) -- 2501
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 2501
		local normalizedTitle = __TS__StringTrim(sanitizeUTF8(request.title or "")) -- 2515
		local rawPrompt = type(request.prompt) == "string" and request.prompt or toStr(request.prompt) -- 2516
		local normalizedPrompt = normalizePromptTextSafe(request.prompt) -- 2517
		if normalizedPrompt == "" then -- 2517
			normalizedPrompt = buildSubAgentPromptFallback(normalizedTitle, request.expectedOutput, request.filesHint) -- 2519
		end -- 2519
		if normalizedPrompt == "" then -- 2519
			local ____Log_144 = Log -- 2526
			local ____temp_141 = #normalizedTitle -- 2526
			local ____temp_142 = #rawPrompt -- 2526
			local ____temp_143 = #toStr(request.expectedOutput) -- 2526
			local ____opt_139 = request.filesHint -- 2526
			____Log_144( -- 2526
				"Warn", -- 2526
				(((((("[AgentSession] sub agent prompt empty title_len=" .. tostring(____temp_141)) .. " raw_prompt_len=") .. tostring(____temp_142)) .. " expected_len=") .. tostring(____temp_143)) .. " files_hint_count=") .. tostring(____opt_139 and #____opt_139 or 0) -- 2526
			) -- 2526
			return ____awaiter_resolve(nil, {success = false, message = "sub agent prompt is empty"}) -- 2526
		end -- 2526
		Log( -- 2529
			"Info", -- 2529
			(((("[AgentSession] sub agent prompt prepared title_len=" .. tostring(#normalizedTitle)) .. " raw_prompt_len=") .. tostring(#rawPrompt)) .. " normalized_prompt_len=") .. tostring(#normalizedPrompt) -- 2529
		) -- 2529
		local parentSessionId = request.parentSessionId -- 2530
		if not getSessionItem(parentSessionId) and request.projectRoot and request.projectRoot ~= "" then -- 2530
			local fallbackParent = getLatestMainSessionByProjectRoot(request.projectRoot) -- 2532
			if not fallbackParent then -- 2532
				local createdMain = ____exports.createSession(request.projectRoot) -- 2534
				if createdMain.success then -- 2534
					fallbackParent = createdMain.session -- 2536
				end -- 2536
			end -- 2536
			if fallbackParent then -- 2536
				Log( -- 2540
					"Warn", -- 2540
					(((("[AgentSession] spawn fallback parent session requested=" .. tostring(request.parentSessionId)) .. " resolved=") .. tostring(fallbackParent.id)) .. " project=") .. request.projectRoot -- 2540
				) -- 2540
				parentSessionId = fallbackParent.id -- 2541
			end -- 2541
		end -- 2541
		local parentSession = getSessionItem(parentSessionId) -- 2544
		if not parentSession then -- 2544
			return ____awaiter_resolve(nil, {success = false, message = "parent session not found"}) -- 2544
		end -- 2544
		local runningSubSessionCount = countRunningSubSessions(getSessionRootId(parentSession)) -- 2548
		if isProjectTaskAdmissionClosed(parentSession.projectRoot) then -- 2548
			return ____awaiter_resolve(nil, {success = false, message = "project task admission is closed"}) -- 2548
		end -- 2548
		if runningSubSessionCount >= MAX_CONCURRENT_SUB_AGENTS then -- 2548
			return ____awaiter_resolve(nil, {success = false, message = "已达到子代理并发上限，暂无法派出新的代理。"}) -- 2548
		end -- 2548
		local agentType = type(request.agentType) == "string" and __TS__StringTrim(request.agentType) or "" -- 2553
		local subPrompt = normalizedPrompt -- 2554
		if agentType ~= "" and agentType ~= "general" then -- 2554
			local wakeContext = TeamWake.buildTeamWakeContext(parentSession.projectRoot, agentType) -- 2556
			if wakeContext ~= "" then -- 2556
				subPrompt = (wakeContext .. "\n\n---\n\n# Task\n") .. normalizedPrompt
				Log( -- 2559
					"Info", -- 2559
					(("[AgentSession] team wake context type=" .. agentType) .. " added_len=") .. tostring(#subPrompt - #normalizedPrompt) -- 2559
				) -- 2559
			else -- 2559
				Log("Info", ("[AgentSession] team wake context type=" .. agentType) .. " empty (no team files yet)") -- 2561
			end -- 2561
		end -- 2561
		local created = ____exports.createSubSession(parentSessionId, request.title) -- 2564
		if not created.success then -- 2564
			return ____awaiter_resolve(nil, created) -- 2564
		end -- 2564
		writeSpawnInfo( -- 2568
			created.session.projectRoot, -- 2568
			created.session.memoryScope, -- 2568
			{ -- 2568
				sessionId = created.session.id, -- 2569
				rootSessionId = created.session.rootSessionId, -- 2570
				parentSessionId = created.session.parentSessionId, -- 2571
				title = created.session.title, -- 2572
				prompt = normalizedPrompt, -- 2573
				goal = normalizedTitle ~= "" and normalizedTitle or request.title, -- 2574
				expectedOutput = request.expectedOutput or "", -- 2575
				filesHint = request.filesHint or ({}), -- 2576
				agentType = agentType, -- 2577
				status = "RUNNING", -- 2578
				success = false, -- 2579
				resultFilePath = "", -- 2580
				artifactDir = getArtifactRelativeDir(created.session.memoryScope), -- 2581
				sourceTaskId = 0, -- 2582
				createdAt = os.date("!%Y-%m-%dT%H:%M:%SZ"), -- 2583
				createdAtTs = created.session.createdAt, -- 2584
				finishedAt = "", -- 2585
				finishedAtTs = 0 -- 2586
			} -- 2586
		) -- 2586
		local sent = ____exports.sendPrompt( -- 2588
			created.session.id, -- 2588
			subPrompt, -- 2588
			request.disabledAgentTools, -- 2588
			nil, -- 2588
			nil, -- 2588
			request.llmConfig -- 2588
		) -- 2588
		if not sent.success then -- 2588
			return ____awaiter_resolve(nil, {success = false, message = sent.message}) -- 2588
		end -- 2588
		return ____awaiter_resolve(nil, {success = true, sessionId = created.session.id, taskId = sent.taskId, title = created.session.title}) -- 2588
	end) -- 2588
end -- 2588
function appendSubAgentHandoffStep(session, taskId, result, summary) -- 2712
	local rootSession = getRootSessionItem(session.id) -- 2713
	if not rootSession then -- 2713
		return false -- 2714
	end -- 2714
	local changeSet = result.changeSet or getTaskChangeSetSummary(taskId) -- 2715
	local createdAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 2716
	local queueResult = handoffs:write( -- 2717
		rootSession.projectRoot, -- 2717
		rootSession.memoryScope, -- 2717
		{ -- 2717
			id = (("sub_" .. tostring(session.id)) .. "_") .. tostring(taskId), -- 2718
			sourceSessionId = session.id, -- 2719
			sourceTitle = session.title, -- 2720
			sourceTaskId = taskId, -- 2721
			message = summary, -- 2722
			prompt = result.prompt, -- 2723
			goal = result.goal, -- 2724
			expectedOutput = result.expectedOutput or "", -- 2725
			filesHint = result.filesHint or ({}), -- 2726
			success = result.success, -- 2727
			status = result.status, -- 2728
			resultFilePath = result.resultFilePath, -- 2729
			artifactDir = result.artifactDir, -- 2730
			finishedAt = result.finishedAt, -- 2731
			changeSet = changeSet, -- 2732
			handoffEvidence = result.handoffEvidence, -- 2733
			memoryEntry = result.memoryEntry, -- 2734
			completion = result.completion, -- 2735
			createdAt = createdAt -- 2736
		} -- 2736
	) -- 2736
	if not queueResult then -- 2736
		Log( -- 2739
			"Warn", -- 2739
			(("[AgentSession] failed to queue sub-agent handoff root=" .. tostring(rootSession.id)) .. " source=") .. tostring(session.id) -- 2739
		) -- 2739
		return false -- 2740
	end -- 2740
	if rootSession.currentTaskId and rootSession.currentTaskId > 0 then -- 2740
		addTaskReference(rootSession.currentTaskId, taskId) -- 2743
	end -- 2743
	if not (rootSession.currentTaskStatus == "RUNNING" and rootSession.currentTaskId and activeStopTokens[rootSession.currentTaskId]) then -- 2743
		flushPendingSubAgentHandoffs(rootSession) -- 2746
	end -- 2746
	return true -- 2748
end -- 2748
function finalizeSubSession(session, taskId, success, message, completion, forceHandoff, stopped) -- 2751
	if forceHandoff == nil then -- 2751
		forceHandoff = false -- 2757
	end -- 2757
	if stopped == nil then -- 2757
		stopped = false -- 2758
	end -- 2758
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 2758
		local rootSessionId = getSessionRootId(session) -- 2760
		local rootSession = getRootSessionItem(session.id) -- 2761
		if not rootSession then -- 2761
			return ____awaiter_resolve(nil, {success = false, message = "root session not found"}) -- 2761
		end -- 2761
		local spawnInfo = getSessionSpawnInfo(session) -- 2765
		local finishedAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 2766
		local finishedAtTs = now() -- 2767
		local resultText = sanitizeUTF8(message) -- 2768
		local changeSet = getTaskChangeSetSummary(taskId) -- 2769
		local handoffEvidence = getTaskHandoffEvidence(taskId, changeSet) -- 2770
		local ____completion_156 = completion -- 2772
		if ____completion_156 == nil then -- 2772
			local ____normalizeAgentCompletionReport_155 = normalizeAgentCompletionReport -- 2772
			local ____opt_153 = handoffEvidence.lastBuild -- 2772
			____completion_156 = ____normalizeAgentCompletionReport_155({outcome = (____opt_153 and ____opt_153.result) == "passed" and "completed" or "partial", knownIssues = {}}) -- 2772
		end -- 2772
		local completionReport = ____completion_156 -- 2772
		completionReport = reconcileCompletionWithHandoffEvidence(completionReport, handoffEvidence) -- 2776
		if not success and completionReport.outcome == "completed" and not forceHandoff then -- 2776
			completionReport = normalizeAgentCompletionReport(__TS__ObjectAssign({}, completionReport, {outcome = "blocked", knownIssues = {resultText ~= "" and resultText or "The sub-agent did not complete."}})) -- 2778
		end -- 2778
		if forceHandoff and not success and completionReport.outcome ~= "partial" then -- 2778
			completionReport = normalizeAgentCompletionReport(__TS__ObjectAssign({}, completionReport, {outcome = "partial", knownIssues = #completionReport.knownIssues > 0 and completionReport.knownIssues or ({resultText ~= "" and resultText or "The sub-agent handoff summary could not be completed."})})) -- 2785
		end -- 2785
		local completed = success and completionReport.outcome == "completed" -- 2793
		local recordStatus = completed and "DONE" or ((stopped or completionReport.outcome == "partial") and "STOPPED" or "FAILED") -- 2794
		local record = { -- 2797
			sessionId = session.id, -- 2798
			rootSessionId = rootSessionId, -- 2799
			parentSessionId = session.parentSessionId, -- 2800
			title = session.title, -- 2801
			prompt = spawnInfo and spawnInfo.prompt or "", -- 2802
			goal = spawnInfo and spawnInfo.goal or session.title, -- 2803
			expectedOutput = spawnInfo and spawnInfo.expectedOutput or "", -- 2804
			filesHint = spawnInfo and spawnInfo.filesHint or ({}), -- 2805
			status = recordStatus, -- 2806
			success = completed, -- 2807
			resultFilePath = Path( -- 2808
				getArtifactRelativeDir(session.memoryScope), -- 2808
				("RESULT-" .. tostring(taskId)) .. ".md" -- 2808
			), -- 2808
			artifactDir = getArtifactRelativeDir(session.memoryScope), -- 2809
			sourceTaskId = taskId, -- 2810
			createdAt = spawnInfo and spawnInfo.createdAt or finishedAt, -- 2811
			finishedAt = finishedAt, -- 2812
			createdAtTs = session.createdAt, -- 2813
			finishedAtTs = finishedAtTs, -- 2814
			changeSet = changeSet, -- 2815
			handoffEvidence = handoffEvidence, -- 2816
			completion = completionReport -- 2817
		} -- 2817
		local ____record_success_167 -- 2819
		if record.success then -- 2819
			____record_success_167 = buildStructuredSubAgentMemoryEntry(record) -- 2819
		else -- 2819
			____record_success_167 = nil -- 2819
		end -- 2819
		record.memoryEntry = ____record_success_167 -- 2819
		if not writeSubAgentResultFile(session, record, resultText) then -- 2819
			return ____awaiter_resolve(nil, {success = false, message = "failed to persist sub session result file"}) -- 2819
		end -- 2819
		if not writeSpawnInfo(session.projectRoot, session.memoryScope, { -- 2819
			sessionId = record.sessionId, -- 2824
			rootSessionId = record.rootSessionId, -- 2825
			parentSessionId = record.parentSessionId, -- 2826
			title = record.title, -- 2827
			prompt = record.prompt, -- 2828
			goal = record.goal, -- 2829
			expectedOutput = record.expectedOutput or "", -- 2830
			filesHint = record.filesHint or ({}), -- 2831
			status = record.status, -- 2832
			success = record.success, -- 2833
			resultFilePath = record.resultFilePath, -- 2834
			artifactDir = record.artifactDir, -- 2835
			sourceTaskId = record.sourceTaskId, -- 2836
			createdAt = record.createdAt, -- 2837
			finishedAt = record.finishedAt, -- 2838
			createdAtTs = record.createdAtTs, -- 2839
			finishedAtTs = record.finishedAtTs, -- 2840
			changeSet = record.changeSet, -- 2841
			handoffEvidence = record.handoffEvidence, -- 2842
			memoryEntry = record.memoryEntry, -- 2843
			memoryEntryError = record.memoryEntryError, -- 2844
			completion = record.completion -- 2845
		}) then -- 2845
			return ____awaiter_resolve(nil, {success = false, message = "failed to persist sub session spawn info"}) -- 2845
		end -- 2845
		if not appendSubAgentHandoffStep(session, taskId, record, resultText) then -- 2845
			return ____awaiter_resolve(nil, {success = false, message = "failed to queue sub-agent handoff"}) -- 2845
		end -- 2845
		if success or forceHandoff then -- 2845
			deleteSessionRecords(session.id, true) -- 2853
			emitSessionDeletedPatch(session.id, rootSessionId, rootSession.projectRoot) -- 2854
		end -- 2854
		return ____awaiter_resolve(nil, {success = true}) -- 2854
	end) -- 2854
end -- 2854
function stopClearedSubSession(session, taskId) -- 2859
	local spawnInfo = getSessionSpawnInfo(session) -- 2860
	local finishedAt = os.date("!%Y-%m-%dT%H:%M:%SZ") -- 2861
	local rootSessionId = getSessionRootId(session) -- 2862
	Tools.setTaskStatus(taskId, "STOPPED") -- 2863
	setSessionState(session.id, "STOPPED", taskId, "STOPPED") -- 2864
	if not writeSpawnInfo( -- 2864
		session.projectRoot, -- 2865
		session.memoryScope, -- 2865
		{ -- 2865
			sessionId = session.id, -- 2866
			rootSessionId = rootSessionId, -- 2867
			parentSessionId = session.parentSessionId, -- 2868
			title = session.title, -- 2869
			prompt = spawnInfo and spawnInfo.prompt or "", -- 2870
			goal = spawnInfo and spawnInfo.goal or session.title, -- 2871
			expectedOutput = spawnInfo and spawnInfo.expectedOutput or "", -- 2872
			filesHint = spawnInfo and spawnInfo.filesHint or ({}), -- 2873
			status = "STOPPED", -- 2874
			success = false, -- 2875
			cleared = true, -- 2876
			resultFilePath = "", -- 2877
			artifactDir = getArtifactRelativeDir(session.memoryScope), -- 2878
			sourceTaskId = taskId, -- 2879
			createdAt = spawnInfo and spawnInfo.createdAt or finishedAt, -- 2880
			finishedAt = finishedAt, -- 2881
			createdAtTs = session.createdAt, -- 2882
			finishedAtTs = now() -- 2883
		} -- 2883
	) then -- 2883
		return {success = false, message = "failed to persist cleared sub session spawn info"} -- 2885
	end -- 2885
	deleteSessionRecords(session.id, true) -- 2887
	emitSessionDeletedPatch(session.id, rootSessionId, session.projectRoot) -- 2888
	return {success = true} -- 2889
end -- 2889
function startImmediatePrompt(sessionId, prompt, disabledAgentTools, workMode, llmConfigId, llmConfig, maxSteps, inputId) -- 2892
	local session = getSessionItem(sessionId) -- 2893
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 2893
		return {success = false, message = "project task admission is closed"} -- 2894
	end -- 2894
	if not session then -- 2894
		return {success = false, message = "session not found"} -- 2896
	end -- 2896
	if getPendingQuestionnaire(sessionId) then -- 2896
		return {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 2898
	end -- 2898
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 2898
		return {success = false, message = "session task is finalizing"} -- 2900
	end -- 2900
	if session.currentTaskStatus == "RUNNING" and session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] then -- 2900
		return {success = false, message = "session task is still running"} -- 2903
	end -- 2903
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 2905
	if normalizedPrompt == "" and session.kind == "sub" then -- 2905
		local spawnInfo = getSessionSpawnInfo(session) -- 2907
		if spawnInfo then -- 2907
			normalizedPrompt = normalizePromptTextSafe(spawnInfo.prompt) -- 2909
			if normalizedPrompt == "" then -- 2909
				normalizedPrompt = buildSubAgentPromptFallback(spawnInfo.goal, spawnInfo.expectedOutput, spawnInfo.filesHint) -- 2911
			end -- 2911
		end -- 2911
	end -- 2911
	if normalizedPrompt == "" then -- 2911
		return {success = false, message = "prompt is empty"} -- 2920
	end -- 2920
	local nextWorkMode = session.kind == "main" and normalizeWorkMode(workMode, session.workMode) or "code" -- 2922
	if session.workMode ~= nextWorkMode then -- 2922
		DB:exec( -- 2924
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 2924
			{ -- 2924
				nextWorkMode, -- 2924
				now(), -- 2924
				session.id -- 2924
			} -- 2924
		) -- 2924
		session.workMode = nextWorkMode -- 2925
	end -- 2925
	local boundedMaxSteps = type(maxSteps) == "number" and maxSteps >= 1 and maxSteps <= AgentConfig.AGENT_DEFAULTS.maxSteps and math.floor(maxSteps) or nil -- 2927
	return startPromptTask( -- 2928
		session, -- 2928
		normalizedPrompt, -- 2928
		nil, -- 2928
		normalizeDisabledAgentTools(disabledAgentTools), -- 2928
		{ -- 2928
			workMode = nextWorkMode, -- 2928
			llmConfigId = llmConfigId, -- 2928
			llmConfig = llmConfig, -- 2928
			maxSteps = boundedMaxSteps, -- 2928
			inputId = inputId -- 2928
		} -- 2928
	) -- 2928
end -- 2928
function startLocalPrompt(sessionId, prompt, localAgentConfigId, inputId) -- 2931
	local session = getSessionItem(sessionId) -- 2932
	if not session then -- 2932
		return {success = false, message = "session not found"} -- 2933
	end -- 2933
	if session.kind ~= "main" then -- 2933
		return {success = false, message = "local Agent only supports main sessions"} -- 2934
	end -- 2934
	if getPendingQuestionnaire(sessionId) then -- 2934
		return {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 2935
	end -- 2935
	if session.currentTaskStatus == "RUNNING" then -- 2935
		return {success = false, message = "session task is still running"} -- 2936
	end -- 2936
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 2937
	if normalizedPrompt == "" then -- 2937
		return {success = false, message = "prompt is empty"} -- 2938
	end -- 2938
	local config = LocalAgent.getConfig(localAgentConfigId) -- 2939
	if not config then -- 2939
		return {success = false, message = "local Agent config not found"} -- 2940
	end -- 2940
	if not config.verifiedAt then -- 2940
		return {success = false, message = "local Agent config is not verified"} -- 2941
	end -- 2941
	local taskRes = Tools.createTask(normalizedPrompt, "code") -- 2942
	if not taskRes.success then -- 2942
		return taskRes -- 2943
	end -- 2943
	local taskId = taskRes.taskId -- 2944
	local messageId = insertMessage(session.id, "user", normalizedPrompt, taskId) -- 2945
	if inputId ~= nil then -- 2945
		InputInbox.markDelivering(inputId, taskId) -- 2946
		InputInbox.markDelivered(inputId, messageId) -- 2946
	end -- 2946
	followup.activeRuns[sessionId] = taskId -- 2947
	Tools.setTaskStatus(taskId, "RUNNING") -- 2948
	setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 2949
	upsertStep( -- 2950
		session.id, -- 2950
		taskId, -- 2950
		1, -- 2950
		"local_agent_message", -- 2950
		{status = "RUNNING", reason = config.name .. " · full permissions", params = {provider = config.provider, configId = config.id}, result = {events = {}, transcript = ""}} -- 2950
	) -- 2950
	emitAgentSessionPatch( -- 2956
		session.id, -- 2956
		{ -- 2956
			session = getSessionItem(session.id), -- 2957
			message = getMessageItem(messageId), -- 2958
			step = getStepItem(session.id, taskId, 1) -- 2959
		} -- 2959
	) -- 2959
	local events = {} -- 2961
	local transcript = "" -- 2962
	local assistant = "" -- 2963
	local lastFlush = 0 -- 2964
	local function flush(force) -- 2965
		if force == nil then -- 2965
			force = false -- 2965
		end -- 2965
		if not force and App.runningTime - lastFlush < 0.075 then -- 2965
			return -- 2966
		end -- 2966
		lastFlush = App.runningTime -- 2967
		if #events > 400 then -- 2967
			events = __TS__ArraySlice(events, #events - 400) -- 2968
		end -- 2968
		if #transcript > 1024 * 1024 then -- 2968
			transcript = __TS__StringSlice(transcript, #transcript - 1024 * 1024) -- 2969
		end -- 2969
		upsertStep( -- 2970
			session.id, -- 2970
			taskId, -- 2970
			1, -- 2970
			"local_agent_message", -- 2970
			{status = "RUNNING", reason = config.name .. " · full permissions", result = {provider = config.provider, events = events, transcript = transcript}} -- 2970
		) -- 2970
		local message -- 2975
		if assistant ~= "" then -- 2975
			local assistantId = upsertAssistantMessage(session.id, taskId, assistant) -- 2977
			message = getMessageItem(assistantId) -- 2978
		end -- 2978
		emitAgentSessionPatch( -- 2980
			session.id, -- 2980
			__TS__ObjectAssign( -- 2980
				{step = getStepItem(session.id, taskId, 1)}, -- 2980
				message and ({message = message}) or ({}) -- 2980
			) -- 2980
		) -- 2980
	end -- 2965
	local completedSynchronously = false -- 2982
	local control = LocalAgent.run( -- 2983
		session.id, -- 2983
		config, -- 2983
		session.projectRoot, -- 2983
		normalizedPrompt, -- 2983
		function(event) -- 2983
			local text = sanitizeUTF8(event.text) -- 2984
			if text == "" then -- 2984
				return -- 2985
			end -- 2985
			local previous = #events > 0 and events[#events] or nil -- 2986
			if previous and previous.kind == event.kind and previous.text == text then -- 2986
				return -- 2987
			end -- 2987
			events[#events + 1] = {kind = event.kind, text = text} -- 2988
			transcript = transcript .. ((event.kind .. ": ") .. text) .. "\n" -- 2989
			if event.kind == "assistant" then -- 2989
				assistant = text -- 2990
			end -- 2990
			flush(false) -- 2991
		end, -- 2983
		function(result) -- 2992
			completedSynchronously = true -- 2993
			flush(true) -- 2994
			__TS__Delete(activeLocalAgentControls, taskId) -- 2995
			local status = result.stopped and "STOPPED" or (result.success and "DONE" or "FAILED") -- 2996
			Tools.setTaskStatus(taskId, status) -- 2997
			setSessionState(session.id, status, taskId, status) -- 2998
			upsertStep( -- 2999
				session.id, -- 2999
				taskId, -- 2999
				1, -- 2999
				"local_agent_message", -- 2999
				{status = status, reason = config.name .. " · full permissions", result = { -- 2999
					provider = config.provider, -- 3002
					events = events, -- 3002
					transcript = transcript, -- 3002
					exitCode = result.exitCode, -- 3002
					resumeId = result.resumeId, -- 3002
					message = result.message -- 3002
				}} -- 3002
			) -- 3002
			emitAgentSessionPatch( -- 3004
				session.id, -- 3004
				{ -- 3004
					session = getSessionItem(session.id), -- 3004
					step = getStepItem(session.id, taskId, 1) -- 3004
				} -- 3004
			) -- 3004
			followup.settle(sessionId, taskId, result.success and not result.stopped) -- 3005
		end -- 2992
	) -- 2992
	if not completedSynchronously then -- 2992
		activeLocalAgentControls[taskId] = control -- 3007
	end -- 3007
	return {success = true, sessionId = session.id, taskId = taskId} -- 3008
end -- 3008
function startPromptTask(session, normalizedPrompt, existingUserMessageId, disabledAgentTools, options) -- 3081
	if disabledAgentTools == nil then -- 3081
		disabledAgentTools = {} -- 3085
	end -- 3085
	local taskWorkMode = session.kind == "main" and (options and options.workMode or session.workMode) or "code" -- 3088
	if isProjectTaskAdmissionClosed(session.projectRoot) then -- 3088
		return {success = false, message = "project task admission is closed"} -- 3089
	end -- 3089
	local llmConfigRes = options and options.llmConfig and ({success = true, config = options.llmConfig}) or getLLMConfig(options and options.llmConfigId) -- 3090
	if not llmConfigRes.success then -- 3090
		return {success = false, message = llmConfigRes.message} -- 3094
	end -- 3094
	local llmConfig = llmConfigRes.config -- 3096
	local llmConfigValidation = validateAgentLLMConfig(llmConfig) -- 3097
	if not llmConfigValidation.success then -- 3097
		return llmConfigValidation -- 3099
	end -- 3099
	local taskRes = (options and options.existingTaskId) ~= nil and ({success = true, taskId = options.existingTaskId}) or Tools.createTask(normalizedPrompt, taskWorkMode) -- 3101
	if not taskRes.success then -- 3101
		return {success = false, message = taskRes.message} -- 3104
	end -- 3104
	if session.currentTaskStatus == "STOPPED" or session.currentTaskStatus == "FAILED" then -- 3104
		removeContinuableTaskSummary(session) -- 3106
	end -- 3106
	local taskId = taskRes.taskId -- 3108
	if (options and options.inputId) ~= nil then -- 3108
		InputInbox.markDelivering(options.inputId, taskId) -- 3109
	end -- 3109
	followup.activeRuns[session.id] = taskId -- 3110
	local ____temp_190 -- 3111
	if (options and options.existingTaskId) == nil then -- 3111
		____temp_190 = session.currentTaskId -- 3111
	else -- 3111
		____temp_190 = nil -- 3111
	end -- 3111
	local previousTaskId = ____temp_190 -- 3111
	local useChineseResponse = getDefaultUseChineseResponse() -- 3112
	local promptMessageId -- 3113
	if existingUserMessageId ~= nil then -- 3113
		updateUserMessageForTask(existingUserMessageId, normalizedPrompt, taskId) -- 3115
		promptMessageId = existingUserMessageId -- 3116
	elseif (options and options.resumeConversation) ~= true and (options and options.persistUserMessage) ~= false then -- 3116
		promptMessageId = insertMessage( -- 3118
			session.id, -- 3118
			"user", -- 3118
			normalizedPrompt, -- 3118
			taskId, -- 3118
			options and options.displayContent -- 3118
		) -- 3118
	end -- 3118
	if (options and options.inputId) ~= nil and promptMessageId ~= nil then -- 3118
		if DB:exec("UPDATE agent.AgentSessionInput SET message_id=? WHERE id=?", {promptMessageId, options.inputId}) < 0 then -- 3118
			error( -- 3121
				__TS__New(Error, "failed to link input display"), -- 3121
				0 -- 3121
			) -- 3121
		end -- 3121
		if normalizedPrompt == "/clear" or normalizedPrompt == "/compact" then -- 3121
			InputInbox.markDelivered(options.inputId, promptMessageId) -- 3122
		end -- 3122
	end -- 3122
	local stopToken = {stopped = false} -- 3124
	activeStopTokens[taskId] = stopToken -- 3125
	setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3126
	emitAgentSessionPatch( -- 3130
		session.id, -- 3130
		__TS__ObjectAssign( -- 3130
			{session = getSessionItem(session.id)}, -- 3130
			promptMessageId ~= nil and ({message = getMessageItem(promptMessageId)}) or ({}) -- 3132
		) -- 3132
	) -- 3132
	if previousTaskId and previousTaskId ~= taskId then -- 3132
		if session.kind == "main" then -- 3132
			for ____, item in ipairs(handoffs:list(session.projectRoot, session.memoryScope)) do -- 3137
				handoffs:timelinePublished(session, item) -- 3138
			end -- 3138
		end -- 3138
		cleanupTaskHeavyData(previousTaskId) -- 3141
	end -- 3141
	activePromptRuns = activePromptRuns + 1 -- 3143
	local ____runCodingAgent_226 = runCodingAgent -- 3144
	local ____normalizedPrompt_216 = normalizedPrompt -- 3145
	local ____temp_217 = options and options.inputId -- 3146
	local ____temp_218 = { -- 3147
		pending = function() return __TS__ArrayMap( -- 3148
			__TS__ArrayFilter( -- 3148
				InputInbox.listInputs(session.id), -- 3148
				function(____, item) return item.delivery == "steer" and not item.held and item.status == "pending" end -- 3148
			), -- 3148
			function(____, item) return {id = item.id, content = item.content} end -- 3148
		) end, -- 3148
		delivered = function(id, step) return followup.delivered(session.id, taskId, id, step) end -- 3149
	} -- 3149
	local ____temp_219 = session.kind == "main" and ({ -- 3151
		pending = function() return handoffs:pending(session) end, -- 3152
		delivered = function(____, id) -- 3153
			if not handoffs:mark(session, id, "model") then -- 3153
				error( -- 3154
					__TS__New(Error, "failed to acknowledge sub-agent handoff"), -- 3154
					0 -- 3154
				) -- 3154
			end -- 3154
		end -- 3153
	}) or nil -- 3153
	local ____temp_220 = options and options.resumeConversation -- 3157
	local ____temp_221 = (options and options.existingTaskId) ~= nil -- 3158
	local ____temp_222 = options and options.initialStep -- 3159
	local ____temp_223 = options and options.initialAgentStepCount -- 3160
	local ____temp_211 -- 3161
	if (options and options.existingTaskId) ~= nil then -- 3161
		____temp_211 = getInitialTokenUsage(session) -- 3161
	else -- 3161
		____temp_211 = nil -- 3161
	end -- 3161
	____runCodingAgent_226( -- 3144
		{ -- 3144
			prompt = ____normalizedPrompt_216, -- 3145
			inputId = ____temp_217, -- 3146
			inputSource = ____temp_218, -- 3147
			handoffSource = ____temp_219, -- 3151
			resumeConversation = ____temp_220, -- 3157
			resumeTask = ____temp_221, -- 3158
			initialStep = ____temp_222, -- 3159
			initialAgentStepCount = ____temp_223, -- 3160
			initialTokenUsage = ____temp_211, -- 3161
			workDir = session.projectRoot, -- 3162
			useChineseResponse = useChineseResponse, -- 3163
			taskId = taskId, -- 3164
			sessionId = session.id, -- 3165
			memoryScope = session.memoryScope, -- 3166
			role = session.kind, -- 3167
			maxSteps = options and options.maxSteps, -- 3168
			disabledAgentTools = disabledAgentTools, -- 3169
			workMode = session.kind == "main" and (options and options.workMode or session.workMode) or "code", -- 3170
			llmConfig = llmConfig, -- 3171
			spawnSubAgent = session.kind == "main" and (function(request) return spawnSubAgentSession(__TS__ObjectAssign({}, request, {llmConfig = llmConfig})) end) or nil, -- 3172
			listSubAgents = session.kind == "main" and ____exports.listRunningSubAgents or nil, -- 3175
			publishQuestionnaire = session.kind == "main" and publishQuestionnaire or nil, -- 3178
			stopToken = stopToken, -- 3179
			onEvent = function(____, event) return applyEvent(session.id, event) end -- 3180
		}, -- 3180
		function(result) -- 3181
			return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 3181
				local ____hasReturned, ____returnValue -- 3181
				local ____try = __TS__AsyncAwaiter(function() -- 3181
					local nextSession = getSessionItem(session.id) -- 3183
					if nextSession and nextSession.kind == "sub" then -- 3183
						if __TS__StringTrim(normalizedPrompt) == "/clear" then -- 3183
							local stopped = stopClearedSubSession(nextSession, taskId) -- 3186
							if not stopped.success then -- 3186
								Log( -- 3188
									"Warn", -- 3188
									(("[AgentSession] sub session clear stop failed session=" .. tostring(nextSession.id)) .. " error=") .. stopped.message -- 3188
								) -- 3188
								emitAgentSessionPatch( -- 3189
									session.id, -- 3189
									{session = getSessionItem(session.id)} -- 3189
								) -- 3189
							end -- 3189
							__TS__Delete(activeStopTokens, taskId) -- 3193
							____hasReturned = true -- 3194
							return -- 3194
						end -- 3194
						setSessionState(session.id, "RUNNING", taskId, "RUNNING") -- 3196
						emitAgentSessionPatch( -- 3197
							session.id, -- 3197
							{session = getSessionItem(session.id)} -- 3197
						) -- 3197
						local finalized = __TS__Await(finalizeSubSession( -- 3200
							nextSession, -- 3201
							taskId, -- 3202
							result.success, -- 3203
							result.message, -- 3204
							result.completion, -- 3205
							(options and options.forceSubAgentHandoff) == true, -- 3206
							stopToken.stopped == true -- 3207
						)) -- 3207
						if not finalized.success then -- 3207
							Log( -- 3210
								"Warn", -- 3210
								(("[AgentSession] sub session finalize failed session=" .. tostring(nextSession.id)) .. " error=") .. finalized.message -- 3210
							) -- 3210
						end -- 3210
						local finalizedSession = getSessionItem(session.id) -- 3212
						if finalizedSession then -- 3212
							local stopped = stopToken.stopped == true -- 3214
							local finalStatus = result.success and finalized.success and "DONE" or (stopped and "STOPPED" or "FAILED") -- 3215
							setSessionState(session.id, finalStatus, taskId, finalStatus) -- 3218
							emitAgentSessionPatch( -- 3219
								session.id, -- 3219
								{session = getSessionItem(session.id)} -- 3219
							) -- 3219
						end -- 3219
						__TS__Delete(activeStopTokens, taskId) -- 3223
						__TS__Delete(finalizingSubSessionTaskIds, taskId) -- 3224
					end -- 3224
					local fallbackSession = getSessionItem(session.id) -- 3226
					if not result.success and (not nextSession or nextSession.kind ~= "sub") and fallbackSession ~= nil and fallbackSession.currentTaskId == result.taskId and fallbackSession.currentTaskStatus == "RUNNING" then -- 3226
						applyEvent(session.id, { -- 3232
							type = "task_finished", -- 3233
							sessionId = session.id, -- 3234
							taskId = result.taskId, -- 3235
							success = false, -- 3236
							message = result.message, -- 3237
							steps = result.steps -- 3238
						}) -- 3238
					end -- 3238
				end) -- 3238
				____try = ____try.finally( -- 3238
					____try, -- 3238
					function() -- 3238
						return __TS__AsyncAwaiter(function() -- 3238
							activePromptRuns = activePromptRuns - 1 -- 3242
							followup.settle(session.id, taskId, result.success and not result.waitingForUser and not stopToken.stopped) -- 3243
						end) -- 3243
					end -- 3243
				) -- 3243
				__TS__Await(____try) -- 3182
				if ____hasReturned then -- 3182
					return ____awaiter_resolve(nil, ____returnValue) -- 3182
				end -- 3182
			end) -- 3182
		end -- 3181
	) -- 3181
	return {success = true, sessionId = session.id, taskId = taskId} -- 3246
end -- 3246
function buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3400
	local lines = {} -- 3401
	do -- 3401
		local i = 0 -- 3402
		while i < #questionnaire.schema.questions do -- 3402
			local question = questionnaire.schema.questions[i + 1] -- 3403
			local answer = __TS__ArrayFind( -- 3404
				answers, -- 3404
				function(____, item) return item.questionId == question.id end -- 3404
			) -- 3404
			local answerText = "已跳过" -- 3405
			if answer and answer.status == "answered" then -- 3405
				local parts = {} -- 3407
				do -- 3407
					local j = 0 -- 3408
					while j < #(answer.selectedOptionIds or ({})) do -- 3408
						local optionId = (answer.selectedOptionIds or ({}))[j + 1] -- 3409
						local option = __TS__ArrayFind( -- 3410
							question.options or ({}), -- 3410
							function(____, item) return item.id == optionId end -- 3410
						) -- 3410
						if option then -- 3410
							parts[#parts + 1] = option.label -- 3411
						end -- 3411
						j = j + 1 -- 3408
					end -- 3408
				end -- 3408
				if answer.otherText then -- 3408
					parts[#parts + 1] = answer.otherText -- 3413
				end -- 3413
				if answer.text then -- 3413
					parts[#parts + 1] = answer.text -- 3414
				end -- 3414
				answerText = #parts > 0 and table.concat(parts, "、") or "未填写" -- 3415
			end -- 3415
			lines[#lines + 1] = (question.prompt .. "\n") .. answerText -- 3417
			i = i + 1 -- 3402
		end -- 3402
	end -- 3402
	return table.concat(lines, "\n\n") -- 3419
end -- 3419
function ____exports.listRunningSubAgents(request) -- 3706
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 3706
		local session = getSessionItem(request.sessionId) -- 3714
		if not session and request.projectRoot and request.projectRoot ~= "" then -- 3714
			session = getLatestMainSessionByProjectRoot(request.projectRoot) -- 3716
		end -- 3716
		if not session then -- 3716
			return ____awaiter_resolve(nil, {success = false, message = "session not found"}) -- 3716
		end -- 3716
		local rootSession = getRootSessionItem(session.id) -- 3721
		if not rootSession then -- 3721
			return ____awaiter_resolve(nil, {success = false, message = "root session not found"}) -- 3721
		end -- 3721
		local requestedStatus = __TS__StringTrim(sanitizeUTF8(toStr(request.status))) -- 3725
		local status = requestedStatus ~= "" and requestedStatus or "active_or_recent" -- 3726
		local limit = math.max( -- 3727
			1, -- 3727
			math.floor(tonumber(request.limit) or 5) -- 3727
		) -- 3727
		local offset = math.max( -- 3728
			0, -- 3728
			math.floor(tonumber(request.offset) or 0) -- 3728
		) -- 3728
		local query = __TS__StringTrim(sanitizeUTF8(toStr(request.query))) -- 3729
		local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE root_session_id = ? AND kind = 'sub'\n\t\tORDER BY id ASC", {rootSession.id}) or ({}) -- 3730
		local runningSessions = {} -- 3737
		do -- 3737
			local i = 0 -- 3738
			while i < #rows do -- 3738
				do -- 3738
					local current = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 3739
					if current.currentTaskStatus ~= "RUNNING" then -- 3739
						goto __continue694 -- 3741
					end -- 3741
					local spawnInfo = getSessionSpawnInfo(current) -- 3743
					runningSessions[#runningSessions + 1] = { -- 3744
						sessionId = current.id, -- 3745
						title = current.title, -- 3746
						parentSessionId = current.parentSessionId, -- 3747
						rootSessionId = current.rootSessionId, -- 3748
						status = "RUNNING", -- 3749
						currentTaskId = current.currentTaskId, -- 3750
						currentTaskStatus = current.currentTaskStatus or current.status, -- 3751
						goal = spawnInfo and spawnInfo.goal, -- 3752
						expectedOutput = spawnInfo and spawnInfo.expectedOutput, -- 3753
						filesHint = spawnInfo and spawnInfo.filesHint, -- 3754
						createdAt = current.createdAt, -- 3755
						updatedAt = current.updatedAt -- 3756
					} -- 3756
				end -- 3756
				::__continue694:: -- 3756
				i = i + 1 -- 3738
			end -- 3738
		end -- 3738
		local completedRecords = listSubAgentResultRecords(rootSession.projectRoot, rootSession.id) -- 3759
		local completedSessions = __TS__ArrayMap( -- 3760
			completedRecords, -- 3760
			function(____, record) return { -- 3760
				sessionId = record.sessionId, -- 3761
				title = record.title, -- 3762
				parentSessionId = record.parentSessionId, -- 3763
				rootSessionId = record.rootSessionId, -- 3764
				status = record.status, -- 3765
				goal = record.goal, -- 3766
				expectedOutput = record.expectedOutput, -- 3767
				filesHint = record.filesHint, -- 3768
				summary = readSubAgentResultSummary(rootSession.projectRoot, record.resultFilePath), -- 3769
				success = record.success, -- 3770
				cleared = record.cleared, -- 3771
				resultFilePath = record.resultFilePath, -- 3772
				artifactDir = record.artifactDir, -- 3773
				finishedAt = record.finishedAt, -- 3774
				createdAt = record.createdAtTs, -- 3775
				updatedAt = record.finishedAtTs -- 3776
			} end -- 3776
		) -- 3776
		local merged = {} -- 3778
		if status == "running" then -- 3778
			merged = runningSessions -- 3780
		elseif status == "done" then -- 3780
			merged = __TS__ArrayFilter( -- 3782
				completedSessions, -- 3782
				function(____, item) return item.status == "DONE" end -- 3782
			) -- 3782
		elseif status == "failed" then -- 3782
			merged = __TS__ArrayFilter( -- 3784
				completedSessions, -- 3784
				function(____, item) return item.status == "FAILED" end -- 3784
			) -- 3784
		elseif status == "stopped" then -- 3784
			merged = __TS__ArrayFilter( -- 3786
				completedSessions, -- 3786
				function(____, item) return item.status == "STOPPED" end -- 3786
			) -- 3786
		elseif status == "all" then -- 3786
			merged = __TS__ArrayConcat(runningSessions, completedSessions) -- 3788
		else -- 3788
			local runningKeys = {} -- 3790
			do -- 3790
				local i = 0 -- 3791
				while i < #runningSessions do -- 3791
					runningKeys[getSubAgentDisplayKey(runningSessions[i + 1])] = true -- 3792
					i = i + 1 -- 3791
				end -- 3791
			end -- 3791
			local latestCompletedByKey = {} -- 3794
			do -- 3794
				local i = 0 -- 3795
				while i < #completedSessions do -- 3795
					do -- 3795
						local item = completedSessions[i + 1] -- 3796
						local key = getSubAgentDisplayKey(item) -- 3797
						if runningKeys[key] then -- 3797
							goto __continue709 -- 3799
						end -- 3799
						local current = latestCompletedByKey[key] -- 3801
						if current == nil or item.updatedAt > current.updatedAt then -- 3801
							latestCompletedByKey[key] = item -- 3803
						end -- 3803
					end -- 3803
					::__continue709:: -- 3803
					i = i + 1 -- 3795
				end -- 3795
			end -- 3795
			local latestCompleted = {} -- 3806
			for ____, item in pairs(latestCompletedByKey) do -- 3807
				latestCompleted[#latestCompleted + 1] = item -- 3808
			end -- 3808
			merged = __TS__ArrayConcat(runningSessions, latestCompleted) -- 3810
		end -- 3810
		if query ~= "" then -- 3810
			merged = __TS__ArrayFilter( -- 3813
				merged, -- 3813
				function(____, item) return containsNormalizedText(item.title, query) or containsNormalizedText(item.goal or "", query) or containsNormalizedText(item.summary or "", query) end -- 3813
			) -- 3813
		end -- 3813
		__TS__ArraySort( -- 3819
			merged, -- 3819
			function(____, a, b) -- 3819
				if a.status == "RUNNING" and b.status ~= "RUNNING" then -- 3819
					return -1 -- 3820
				end -- 3820
				if a.status ~= "RUNNING" and b.status == "RUNNING" then -- 3820
					return 1 -- 3821
				end -- 3821
				if a.status == "RUNNING" or b.status == "RUNNING" then -- 3821
					return a.updatedAt > b.updatedAt and -1 or (a.updatedAt < b.updatedAt and 1 or 0) -- 3823
				end -- 3823
				return a.updatedAt > b.updatedAt and -1 or (a.updatedAt < b.updatedAt and 1 or 0) -- 3825
			end -- 3819
		) -- 3819
		local paged = __TS__ArraySlice(merged, offset, offset + limit) -- 3827
		return ____awaiter_resolve(nil, { -- 3827
			success = true, -- 3829
			rootSessionId = rootSession.id, -- 3830
			maxConcurrent = MAX_CONCURRENT_SUB_AGENTS, -- 3831
			status = status, -- 3832
			limit = limit, -- 3833
			offset = offset, -- 3834
			hasMore = offset + limit < #merged, -- 3835
			sessions = paged -- 3836
		}) -- 3836
	end) -- 3836
end -- 3706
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
	pendingWakes = 0, -- 347
	configs = {}, -- 348
	recovered = {}, -- 349
	bindings = {}, -- 350
	publish = nil, -- 351
	recover = nil, -- 352
	delivered = nil, -- 353
	dispatch = nil, -- 354
	settle = nil, -- 355
	submit = nil -- 356
} -- 356
followup.publish = function(sessionId) -- 361
	emitAgentSessionPatch( -- 362
		sessionId, -- 362
		{session = getSessionItem(sessionId)} -- 362
	) -- 362
end -- 361
followup.recover = function(session) -- 364
	if followup.recovered[session.id] or followup.activeRuns[session.id] then -- 364
		return -- 365
	end -- 365
	followup.recovered[session.id] = true -- 366
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 367
	local history = storage:readSessionState().messages -- 368
	for ____, input in ipairs(InputInbox.listInputs(session.id)) do -- 369
		local message = __TS__ArrayFind( -- 370
			history, -- 370
			function(____, item) return item.inputId == input.id end -- 370
		) -- 370
		if message then -- 370
			followup.delivered(session.id, message.taskId or session.currentTaskId or 0, input.id, message.afterStep or 0) -- 371
		end -- 371
	end -- 371
	InputInbox.recoverInputs(session.id) -- 373
end -- 364
followup.delivered = function(sessionId, taskId, inputId, step) -- 375
	local input = InputInbox.getInput(sessionId, inputId) -- 376
	if not input or input.status == "delivered" then -- 376
		return -- 377
	end -- 377
	local receipt = queryOne("SELECT message_id FROM agent.AgentSessionInput WHERE id=?", {inputId}) -- 378
	local messageId = type(receipt and receipt[1]) == "number" and receipt[1] > 0 and receipt[1] or nil -- 379
	if not messageId then -- 379
		if not DB:transaction({ -- 379
			{ -- 382
				("INSERT INTO " .. TABLE_MESSAGE) .. "(session_id,task_id,role,content,display_content,created_at,updated_at) VALUES(?,?,'user',?,'',?,?)", -- 382
				{{ -- 382
					sessionId, -- 382
					taskId, -- 382
					input.content, -- 382
					now(), -- 382
					now() -- 382
				}} -- 382
			}, -- 382
			{"UPDATE agent.AgentSessionInput SET message_id=last_insert_rowid(),delivered_step=?,status='delivered' WHERE id=?", {{step, inputId}}} -- 383
		}) then -- 383
			error( -- 384
				__TS__New(Error, "failed to commit input display"), -- 384
				0 -- 384
			) -- 384
		end -- 384
		local saved = queryOne("SELECT message_id FROM agent.AgentSessionInput WHERE id=?", {inputId}) -- 385
		messageId = saved and saved[1] -- 386
	else -- 386
		InputInbox.markDelivered(inputId, messageId, step) -- 387
	end -- 387
	__TS__Delete(followup.configs, inputId) -- 388
	emitAgentSessionPatch( -- 389
		sessionId, -- 389
		{ -- 389
			session = getSessionItem(sessionId), -- 389
			message = getMessageItem(messageId) -- 389
		} -- 389
	) -- 389
end -- 375
followup.dispatch = function(sessionId) -- 391
	local session = getSessionItem(sessionId) -- 392
	if not session or followup.activeRuns[sessionId] ~= nil or session.currentTaskFinalizing or getPendingQuestionnaire(sessionId) or isProjectTaskAdmissionClosed(session.projectRoot) or session.currentTaskStatus == "RUNNING" then -- 392
		return nil -- 394
	end -- 394
	local input = InputInbox.listInputs(sessionId)[1] -- 395
	if input == nil then -- 395
		__TS__Delete(followup.bindings, sessionId) -- 396
		return nil -- 396
	end -- 396
	if input.held or input.status ~= "pending" then -- 396
		return nil -- 397
	end -- 397
	local binding = followup.bindings[sessionId] -- 398
	if binding == nil then -- 398
		InputInbox.holdInputs(sessionId) -- 399
		followup.publish(sessionId) -- 399
		return nil -- 399
	end -- 399
	local options = input.options -- 400
	local result -- 401
	if type(options.localAgentConfigId) == "number" then -- 401
		result = startLocalPrompt(sessionId, input.content, options.localAgentConfigId, input.id) -- 403
	else -- 403
		local ____startImmediatePrompt_6 = startImmediatePrompt -- 405
		local ____array_5 = __TS__SparseArrayNew(sessionId, input.content, options.disabledAgentTools, options.workMode) -- 405
		local ____options_llmConfigId_4 = options.llmConfigId -- 406
		if ____options_llmConfigId_4 == nil then -- 406
			____options_llmConfigId_4 = binding.llmConfigId -- 406
		end -- 406
		__TS__SparseArrayPush( -- 406
			____array_5, -- 406
			____options_llmConfigId_4, -- 406
			followup.configs[input.id] or binding.llmConfig, -- 406
			options.maxSteps, -- 406
			input.id -- 406
		) -- 406
		result = ____startImmediatePrompt_6(__TS__SparseArraySpread(____array_5)) -- 405
	end -- 405
	if not result.success then -- 405
		InputInbox.holdInputs(sessionId) -- 408
		followup.publish(sessionId) -- 408
	end -- 408
	return result -- 409
end -- 391
followup.settle = function(sessionId, taskId, succeeded) -- 411
	if followup.activeRuns[sessionId] ~= taskId then -- 411
		return -- 412
	end -- 412
	__TS__Delete(followup.activeRuns, sessionId) -- 413
	if not succeeded then -- 413
		InputInbox.holdInputs(sessionId) -- 414
	else -- 414
		DB:exec("UPDATE agent.AgentSessionInput SET delivery='queue' WHERE session_id=? AND status='pending'", {sessionId}) -- 417
	end -- 417
	followup.publish(sessionId) -- 419
	if succeeded then -- 419
		followup.pendingWakes = followup.pendingWakes + 1 -- 421
		Director.systemScheduler:schedule(function() -- 422
			do -- 422
				local ____try, ____error = pcall(function() -- 422
					followup.dispatch(sessionId) -- 422
				end) -- 422
				do -- 422
					followup.pendingWakes = followup.pendingWakes - 1 -- 422
				end -- 422
				if not ____try then -- 422
					error(____error, 0) -- 422
				end -- 422
			end -- 422
			return true -- 422
		end) -- 422
	end -- 422
end -- 411
function ____exports.sendLocalPrompt(sessionId, prompt, localAgentConfigId, submission) -- 430
	local ____opt_7 = getSessionItem(sessionId) -- 430
	if (____opt_7 and ____opt_7.kind) ~= "main" then -- 430
		return {success = false, message = "local Agent only supports main sessions"} -- 431
	end -- 431
	local id = tonumber(localAgentConfigId) -- 432
	if not id then -- 432
		return {success = false, message = "invalid local Agent config"} -- 433
	end -- 433
	return followup.submit( -- 434
		sessionId, -- 434
		prompt, -- 434
		{localAgentConfigId = id}, -- 434
		{localAgentConfigId = id}, -- 434
		submission -- 434
	) -- 434
end -- 430
followup.submit = function(sessionId, prompt, options, binding, submission) -- 436
	if submission ~= nil and type(submission) ~= "table" then -- 436
		return {success = false, message = "invalid input submission"} -- 437
	end -- 437
	local session = getSessionItem(sessionId) -- 438
	if not session then -- 438
		return {success = false, message = "session not found"} -- 439
	end -- 439
	if isProjectTaskAdmissionClosed(session.projectRoot) then -- 439
		return {success = false, message = "project task admission is closed"} -- 440
	end -- 440
	if session.kind ~= "main" then -- 440
		return startImmediatePrompt( -- 441
			sessionId, -- 441
			prompt, -- 441
			options.disabledAgentTools, -- 441
			options.workMode, -- 441
			options.llmConfigId, -- 441
			binding.llmConfig, -- 441
			options.maxSteps -- 441
		) -- 441
	end -- 441
	if (submission and submission.delivery) ~= nil and submission.delivery ~= "steer" and submission.delivery ~= "queue" then -- 441
		return {success = false, message = "invalid input delivery"} -- 442
	end -- 442
	if (submission and submission.requestId) ~= nil and (type(submission.requestId) ~= "string" or #submission.requestId > 128 or submission.requestId == "") then -- 442
		return {success = false, message = "invalid input request ID"} -- 443
	end -- 443
	do -- 443
		local function ____catch(____error) -- 443
			return true, { -- 492
				success = false, -- 492
				message = tostring(____error) -- 492
			} -- 492
		end -- 492
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 492
			followup.recover(session) -- 445
			followup.bindings[sessionId] = binding -- 446
			if submission and submission.action then -- 446
				if submission.action == "resume" and binding.llmConfig then -- 446
					for ____, item in ipairs(InputInbox.listInputs(sessionId)) do -- 449
						followup.configs[item.id] = binding.llmConfig -- 449
					end -- 449
				end -- 449
				InputInbox.mutateInput( -- 451
					sessionId, -- 451
					submission, -- 451
					normalizePromptTextSafe(prompt) -- 451
				) -- 451
				if submission.action == "cancel" and submission.inputId ~= nil then -- 451
					__TS__Delete(followup.configs, submission.inputId) -- 452
				end -- 452
				followup.publish(sessionId) -- 453
				local next = followup.dispatch(sessionId) -- 454
				return true, next or ({success = true, sessionId = sessionId, taskId = session.currentTaskId or 0}) -- 455
			end -- 455
			if getPendingQuestionnaire(sessionId) then -- 455
				return true, {success = false, message = "complete the pending questionnaire before sending another prompt"} -- 457
			end -- 457
			if binding.localAgentConfigId ~= nil then -- 457
				local config = LocalAgent.getConfig(binding.localAgentConfigId) -- 459
				if not (config and config.verifiedAt) then -- 459
					return true, {success = false, message = "local Agent config is not verified"} -- 460
				end -- 460
			else -- 460
				local resolved = binding.llmConfig and ({success = true, config = binding.llmConfig}) or getLLMConfig(binding.llmConfigId) -- 462
				if not resolved.success then -- 462
					return true, {success = false, message = resolved.message} -- 463
				end -- 463
				local valid = validateAgentLLMConfig(resolved.config) -- 464
				if not valid.success then -- 464
					return true, valid -- 465
				end -- 465
			end -- 465
			local content = normalizePromptTextSafe(prompt) -- 467
			if content == "" then -- 467
				return true, {success = false, message = "prompt is empty"} -- 468
			end -- 468
			local pending = InputInbox.listInputs(sessionId) -- 469
			if followup.activeRuns[sessionId] == nil and session.currentTaskStatus ~= "RUNNING" and not session.currentTaskFinalizing and #pending == 0 then -- 469
				return true, binding.localAgentConfigId ~= nil and startLocalPrompt(sessionId, content, binding.localAgentConfigId) or startImmediatePrompt( -- 474
					sessionId, -- 476
					content, -- 476
					options.disabledAgentTools, -- 476
					options.workMode, -- 476
					options.llmConfigId, -- 477
					binding.llmConfig, -- 477
					options.maxSteps -- 477
				) -- 477
			end -- 477
			local requestId = submission and submission.requestId or (((("input-" .. tostring(sessionId)) .. "-") .. tostring(os.time())) .. "-") .. tostring(math.random(1, 1000000000)) -- 479
			local ____temp_21 = followup.activeRuns[sessionId] ~= nil -- 480
			if ____temp_21 then -- 480
				local ____opt_19 = activeStopTokens[session.currentTaskId or -1] -- 480
				____temp_21 = not (____opt_19 and ____opt_19.stopped) -- 480
			end -- 480
			local isActive = ____temp_21 -- 480
			local delivery = content ~= "/clear" and content ~= "/compact" and isActive and not binding.localAgentConfigId and (submission and submission.delivery) == "steer" and "steer" or "queue" -- 481
			local wasPaused = __TS__ArraySome( -- 482
				pending, -- 482
				function(____, item) return item.held end -- 482
			) -- 482
			local ____InputInbox_admitInput_27 = InputInbox.admitInput -- 483
			local ____sessionId_25 = sessionId -- 483
			local ____options_26 = options -- 483
			local ____temp_24 -- 483
			if delivery == "steer" then -- 483
				____temp_24 = session.currentTaskId -- 483
			else -- 483
				____temp_24 = nil -- 483
			end -- 483
			local input = ____InputInbox_admitInput_27( -- 483
				____sessionId_25, -- 483
				content, -- 483
				delivery, -- 483
				requestId, -- 483
				____options_26, -- 483
				____temp_24 -- 483
			) -- 483
			if wasPaused and delivery == "queue" then -- 483
				InputInbox.holdInputs(sessionId) -- 484
			end -- 484
			if input.status == "delivered" or input.status == "cancelled" then -- 484
				return true, {success = true, sessionId = sessionId, taskId = input.taskId or session.currentTaskId or 0} -- 485
			end -- 485
			if binding.llmConfig then -- 485
				followup.configs[input.id] = binding.llmConfig -- 486
			end -- 486
			local next = followup.dispatch(sessionId) -- 487
			if not next then -- 487
				followup.publish(sessionId) -- 490
			end -- 490
			return true, next or ({success = true, sessionId = sessionId, taskId = session.currentTaskId or 0}) -- 491
		end) -- 491
		if not ____try then -- 491
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 491
		end -- 491
		if ____hasReturned then -- 491
			return ____returnValue -- 444
		end -- 444
	end -- 444
end -- 436
activeLocalAgentControls = {} -- 494
finalizingSubSessionTaskIds = {} -- 495
activePromptRuns = 0 -- 496
streamUpdates = __TS__New( -- 498
	StreamUpdates, -- 498
	function(sessionId, taskId, step, value) -- 498
		local ____opt_28 = getSessionItem(sessionId) -- 498
		if (____opt_28 and ____opt_28.currentTaskId) ~= taskId then -- 498
			return -- 499
		end -- 499
		upsertStep( -- 500
			sessionId, -- 500
			taskId, -- 500
			step, -- 500
			"message", -- 500
			{status = "RUNNING", reason = value.content, reasoningContent = value.reasoningContent} -- 500
		) -- 500
		emitAgentSessionPatch( -- 503
			sessionId, -- 503
			{step = getStepItem(sessionId, taskId, step)} -- 503
		) -- 503
	end -- 498
) -- 498
streamFlushScheduled = false -- 505
--- Runtime ownership, including asynchronous completion after task status changes.
function ____exports.isRuntimeIdle() -- 518
	return followup.pendingWakes == 0 and activePromptRuns == 0 and #__TS__ObjectKeys(activeStopTokens) == 0 and #__TS__ObjectKeys(activeLocalAgentControls) == 0 and #__TS__ObjectKeys(finalizingSubSessionTaskIds) == 0 -- 519
end -- 518
SESSION_SELECT_COLUMNS = "id, project_root, title, kind, root_session_id, parent_session_id, memory_scope, status, current_task_id, current_task_status, created_at, updated_at, metrics_json, work_mode" -- 524
now = function() return os.time() end -- 525
local function getTaskPrompt(taskId) -- 1046
	local row = queryOne(("SELECT prompt FROM " .. TABLE_TASK) .. " WHERE id = ?", {taskId}) -- 1047
	if not row or type(row[1]) ~= "string" then -- 1047
		return nil -- 1048
	end -- 1048
	return toStr(row[1]) -- 1049
end -- 1046
local function rebaseProjectRoot(projectRoot, oldRoot, newRoot) -- 1198
	if projectRoot == oldRoot then -- 1198
		return newRoot -- 1200
	end -- 1200
	for ____, separator in ipairs({"/", "\\"}) do -- 1202
		local prefix = oldRoot .. separator -- 1203
		if __TS__StringStartsWith(projectRoot, prefix) then -- 1203
			return newRoot .. __TS__StringSlice(projectRoot, #oldRoot) -- 1205
		end -- 1205
	end -- 1205
	return nil -- 1208
end -- 1198
handoffs = { -- 1428
	dir = function(self, projectRoot, memoryScope) -- 1429
		return Path(projectRoot, ".agent", memoryScope, PENDING_HANDOFF_DIR) -- 1430
	end, -- 1429
	write = function(self, projectRoot, memoryScope, value) -- 1432
		local dir = handoffs:dir(projectRoot, memoryScope) -- 1433
		if not Content:exist(dir) then -- 1433
			ensureDirRecursive(dir) -- 1435
		end -- 1435
		local path = Path(dir, value.id .. ".json") -- 1437
		if Content:exist(path) then -- 1437
			return true -- 1438
		end -- 1438
		local sequence = 1 -- 1439
		for ____, pending in ipairs(handoffs:list(projectRoot, memoryScope)) do -- 1440
			sequence = math.max(sequence, (pending.sequence or 0) + 1) -- 1441
		end -- 1441
		local text = safeJsonEncode(__TS__ObjectAssign({}, value, {sequence = sequence})) -- 1443
		if not text then -- 1443
			return false -- 1444
		end -- 1444
		local content = text .. "\n" -- 1445
		local tempPath = path .. ".tmp" -- 1446
		if not Content:save(tempPath, content) or not Content:move(tempPath, path) then -- 1446
			Content:remove(tempPath) -- 1448
			return false -- 1449
		end -- 1449
		Tools.sendWebIDEFileUpdate(path, true, content) -- 1451
		return true -- 1452
	end, -- 1432
	list = function(self, projectRoot, memoryScope) -- 1454
		local dir = handoffs:dir(projectRoot, memoryScope) -- 1455
		if not Content:exist(dir) or not Content:isdir(dir) then -- 1455
			return {} -- 1456
		end -- 1456
		local items = {} -- 1457
		for ____, rawPath in ipairs(Content:getFiles(dir)) do -- 1458
			do -- 1458
				local path = Content:isAbsolutePath(rawPath) and rawPath or Path(dir, rawPath) -- 1459
				if not __TS__StringEndsWith(path, ".json") or not Content:exist(path) then -- 1459
					goto __continue303 -- 1460
				end -- 1460
				local text = Content:load(path) -- 1461
				if type(text) ~= "string" or __TS__StringTrim(text) == "" then -- 1461
					goto __continue303 -- 1462
				end -- 1462
				local obj = safeJsonDecode(text) -- 1463
				if not obj or __TS__ArrayIsArray(obj) or type(obj) ~= "table" then -- 1463
					goto __continue303 -- 1464
				end -- 1464
				local value = obj -- 1465
				local sourceTaskId = tonumber(value.sourceTaskId) -- 1466
				local sourceSessionId = tonumber(value.sourceSessionId) -- 1467
				local id = sanitizeUTF8(toStr(value.id)) -- 1468
				local sourceTitle = sanitizeUTF8(toStr(value.sourceTitle)) -- 1469
				local message = sanitizeUTF8(toStr(value.message)) -- 1470
				local prompt = sanitizeUTF8(toStr(value.prompt)) -- 1471
				local goal = sanitizeUTF8(toStr(value.goal)) -- 1472
				local createdAt = sanitizeUTF8(toStr(value.createdAt)) -- 1473
				if not (sourceTaskId and sourceTaskId > 0) or not (sourceSessionId and sourceSessionId > 0) or id == "" or Path:getFilename(path) ~= id .. ".json" or createdAt == "" then -- 1473
					goto __continue303 -- 1476
				end -- 1476
				local ____id_66 = id -- 1479
				local ____sourceSessionId_67 = sourceSessionId -- 1480
				local ____sourceTitle_68 = sourceTitle -- 1481
				local ____sourceTaskId_69 = sourceTaskId -- 1482
				local ____message_70 = message -- 1483
				local ____prompt_71 = prompt -- 1484
				local ____goal_72 = goal -- 1485
				local ____sanitizeUTF8_result_73 = sanitizeUTF8(toStr(value.expectedOutput)) -- 1486
				local ____temp_74 = __TS__ArrayIsArray(value.filesHint) and __TS__ArrayMap( -- 1487
					__TS__ArrayFilter( -- 1488
						value.filesHint, -- 1488
						function(____, item) return type(item) == "string" end -- 1488
					), -- 1488
					function(____, item) return sanitizeUTF8(item) end -- 1488
				) or ({}) -- 1488
				local ____temp_75 = value.success == true -- 1490
				local ____temp_65 -- 1491
				if value.status == "DONE" or value.status == "STOPPED" or value.status == "FAILED" then -- 1491
					____temp_65 = value.status -- 1491
				else -- 1491
					____temp_65 = nil -- 1491
				end -- 1491
				items[#items + 1] = { -- 1478
					id = ____id_66, -- 1479
					sourceSessionId = ____sourceSessionId_67, -- 1480
					sourceTitle = ____sourceTitle_68, -- 1481
					sourceTaskId = ____sourceTaskId_69, -- 1482
					message = ____message_70, -- 1483
					prompt = ____prompt_71, -- 1484
					goal = ____goal_72, -- 1485
					expectedOutput = ____sanitizeUTF8_result_73, -- 1486
					filesHint = ____temp_74, -- 1487
					success = ____temp_75, -- 1490
					status = ____temp_65, -- 1491
					resultFilePath = sanitizeUTF8(toStr(value.resultFilePath)), -- 1492
					artifactDir = sanitizeUTF8(toStr(value.artifactDir)), -- 1493
					finishedAt = sanitizeUTF8(toStr(value.finishedAt)), -- 1494
					changeSet = decodeChangeSetSummary(value.changeSet), -- 1495
					handoffEvidence = decodeHandoffEvidence(value.handoffEvidence), -- 1496
					memoryEntry = decodeSubAgentMemoryEntry(value.memoryEntry), -- 1497
					completion = value.completion and not __TS__ArrayIsArray(value.completion) and type(value.completion) == "table" and normalizeAgentCompletionReport(value.completion) or nil, -- 1498
					createdAt = createdAt, -- 1501
					sequence = type(value.sequence) == "number" and value.sequence or nil -- 1502
				} -- 1502
			end -- 1502
			::__continue303:: -- 1502
		end -- 1502
		__TS__ArraySort( -- 1505
			items, -- 1505
			function(____, a, b) -- 1505
				local bySequence = (a.sequence or 0) - (b.sequence or 0) -- 1506
				if bySequence ~= 0 then -- 1506
					return bySequence -- 1507
				end -- 1507
				local left = (a.createdAt .. ":") .. a.id -- 1508
				local right = (b.createdAt .. ":") .. b.id -- 1509
				return left < right and -1 or (left > right and 1 or 0) -- 1510
			end -- 1505
		) -- 1505
		return items -- 1512
	end, -- 1454
	remove = function(self, projectRoot, memoryScope, id) -- 1514
		local path = Path( -- 1515
			handoffs:dir(projectRoot, memoryScope), -- 1515
			id .. ".json" -- 1515
		) -- 1515
		if Content:exist(path) then -- 1515
			if Content:remove(path) then -- 1515
				Tools.sendWebIDEFileUpdate(path, false, "") -- 1518
			end -- 1518
		end -- 1518
	end, -- 1514
	receipt = function(self, session, id, sink) -- 1522
		return Path( -- 1523
			handoffs:dir(session.projectRoot, session.memoryScope), -- 1523
			(id .. ".") .. sink -- 1523
		) -- 1523
	end, -- 1522
	mark = function(self, session, id, sink) -- 1525
		local receipt = handoffs:receipt(session, id, sink) -- 1526
		if not Content:exist(receipt) and not Content:save(receipt, "delivered") then -- 1526
			return false -- 1527
		end -- 1527
		local model = handoffs:receipt(session, id, "model") -- 1528
		local timeline = handoffs:receipt(session, id, "timeline") -- 1529
		if Content:exist(model) and Content:exist(timeline) then -- 1529
			handoffs:remove(session.projectRoot, session.memoryScope, id) -- 1531
			local path = Path( -- 1532
				handoffs:dir(session.projectRoot, session.memoryScope), -- 1532
				id .. ".json" -- 1532
			) -- 1532
			if not Content:exist(path) then -- 1532
				Content:remove(model) -- 1534
				Content:remove(timeline) -- 1535
			end -- 1535
		end -- 1535
		return true -- 1538
	end, -- 1525
	pending = function(self, session) -- 1540
		return __TS__ArrayMap( -- 1541
			__TS__ArrayFilter( -- 1541
				handoffs:list(session.projectRoot, session.memoryScope), -- 1541
				function(____, item) return not Content:exist(handoffs:receipt(session, item.id, "model")) end -- 1542
			), -- 1542
			function(____, item) -- 1543
				local ____encodeJson_110 = encodeJson -- 1544
				local ____item_sourceSessionId_104 = item.sourceSessionId -- 1545
				local ____item_sourceTaskId_105 = item.sourceTaskId -- 1546
				local ____clipTextToTokenBudget_result_106 = clipTextToTokenBudget(item.sourceTitle, 64) -- 1547
				local ____item_status_79 = item.status -- 1548
				if ____item_status_79 == nil then -- 1548
					local ____temp_78 -- 1548
					if item.success == true then -- 1548
						____temp_78 = "DONE" -- 1548
					else -- 1548
						local ____opt_76 = item.completion -- 1548
						____temp_78 = (____opt_76 and ____opt_76.outcome) == "partial" and "STOPPED" or "FAILED" -- 1548
					end -- 1548
					____item_status_79 = ____temp_78 -- 1548
				end -- 1548
				local ____opt_80 = item.completion -- 1548
				local ____temp_107 = ____opt_80 and ____opt_80.outcome -- 1549
				local ____clipTextToTokenBudget_result_108 = clipTextToTokenBudget(item.message, 450) -- 1550
				local ____opt_82 = item.handoffEvidence -- 1550
				if ____opt_82 ~= nil then -- 1550
					local ____opt_83 = item.handoffEvidence -- 1550
					if ____opt_83 ~= nil then -- 1550
						local ____opt_84 = item.handoffEvidence -- 1550
						____opt_83 = __TS__ArraySlice(____opt_84 and ____opt_84.modifiedFiles, 0, 8) -- 1550
					end -- 1550
					____opt_82 = __TS__ArrayMap( -- 1550
						____opt_83, -- 1550
						function(____, path) return clipTextToTokenBudget(path, 64) end -- 1552
					) -- 1552
				end -- 1552
				local ____opt_90 = item.handoffEvidence -- 1552
				local ____opt_88 = ____opt_90 and ____opt_90.lastBuild -- 1552
				local ____temp_109 = ____opt_88 and ____opt_88.result -- 1553
				local ____opt_92 = item.completion -- 1553
				if ____opt_92 ~= nil then -- 1553
					local ____opt_93 = item.completion -- 1553
					if ____opt_93 ~= nil then -- 1553
						local ____opt_94 = item.completion -- 1553
						____opt_93 = __TS__ArraySlice(____opt_94 and ____opt_94.validation, 0, 5) -- 1553
					end -- 1553
					____opt_92 = __TS__ArrayMap( -- 1553
						____opt_93, -- 1553
						function(____, entry) return { -- 1554
							kind = entry.kind, -- 1555
							result = entry.result, -- 1556
							evidence = __TS__ArrayMap( -- 1557
								__TS__ArraySlice(entry.evidence, 0, 2), -- 1557
								function(____, text) return clipTextToTokenBudget(text, 64) end -- 1557
							) -- 1557
						} end -- 1557
					) -- 1557
				end -- 1557
				local ____opt_98 = item.completion -- 1557
				if ____opt_98 ~= nil then -- 1557
					local ____opt_99 = item.completion -- 1557
					if ____opt_99 ~= nil then -- 1557
						local ____opt_100 = item.completion -- 1557
						____opt_99 = __TS__ArraySlice(____opt_100 and ____opt_100.knownIssues, 0, 4) -- 1557
					end -- 1557
					____opt_98 = __TS__ArrayMap( -- 1557
						____opt_99, -- 1557
						function(____, text) return clipTextToTokenBudget(text, 80) end -- 1559
					) -- 1559
				end -- 1559
				local result = table.concat( -- 1544
					__TS__StringSplit( -- 1544
						____encodeJson_110({ -- 1544
							sourceSessionId = ____item_sourceSessionId_104, -- 1545
							sourceTaskId = ____item_sourceTaskId_105, -- 1546
							title = ____clipTextToTokenBudget_result_106, -- 1547
							status = ____item_status_79, -- 1548
							outcome = ____temp_107, -- 1549
							summary = ____clipTextToTokenBudget_result_108, -- 1550
							changedFiles = ____opt_82, -- 1551
							lastBuild = ____temp_109, -- 1553
							validation = ____opt_92, -- 1554
							openIssues = ____opt_98, -- 1559
							resultFilePath = item.resultFilePath -- 1560
						}), -- 1560
						"<" -- 1561
					), -- 1561
					"\\u003c" -- 1561
				) -- 1561
				return { -- 1562
					id = (("sub_" .. tostring(item.sourceSessionId)) .. "_") .. tostring(item.sourceTaskId), -- 1563
					queueId = item.id, -- 1564
					content = ("<sub-agent-handoff>\n" .. result) .. "\n</sub-agent-handoff>" -- 1565
				} -- 1565
			end -- 1543
		) -- 1543
	end, -- 1540
	timelinePublished = function(self, session, item) -- 1569
		if not Content:exist(handoffs:receipt(session, item.id, "timeline")) and not handoffs:hasTimelineStep(session.id, item.sourceTaskId) then -- 1569
			return false -- 1571
		end -- 1571
		if not handoffs:mark(session, item.id, "timeline") then -- 1571
			Log("Warn", "[AgentSession] failed to acknowledge sub-agent handoff timeline id=" .. item.id) -- 1573
		end -- 1573
		return true -- 1575
	end, -- 1569
	hasTimelineStep = function(self, sessionId, sourceTaskId) -- 1577
		return queryOne(("SELECT id FROM " .. TABLE_STEP) .. "\n\t\t\tWHERE session_id = ? AND tool = 'sub_agent_handoff'\n\t\t\t\tAND json_extract(result_json, '$.sourceTaskId') = ?\n\t\t\tLIMIT 1", {sessionId, sourceTaskId}) ~= nil -- 1578
	end -- 1577
} -- 1577
local function clearSessionAfterMessage(sessionId, message) -- 1821
	local removedStepRows = queryRows(((("SELECT id FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id IN (\n\t\t\tSELECT DISTINCT task_id FROM ") .. TABLE_MESSAGE) .. "\n\t\t\tWHERE session_id = ? AND id >= ? AND task_id > 0\n\t\t)", {sessionId, sessionId, message.id}) or ({}) -- 1822
	local removedStepIds = {} -- 1830
	do -- 1830
		local i = 0 -- 1831
		while i < #removedStepRows do -- 1831
			local row = removedStepRows[i + 1] -- 1832
			if type(row[1]) == "number" then -- 1832
				removedStepIds[#removedStepIds + 1] = row[1] -- 1834
			end -- 1834
			i = i + 1 -- 1831
		end -- 1831
	end -- 1831
	DB:exec(((("DELETE FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id IN (\n\t\t\tSELECT DISTINCT task_id FROM ") .. TABLE_MESSAGE) .. "\n\t\t\tWHERE session_id = ? AND id >= ? AND task_id > 0\n\t\t)", {sessionId, sessionId, message.id}) -- 1837
	DB:exec(("DELETE FROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND id > ?", {sessionId, message.id}) -- 1845
	return removedStepIds -- 1850
end -- 1821
local function truncatePersistedSessionBeforeLatestUserPrompt(session) -- 1853
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 1854
	local persisted = storage:readSessionState() -- 1855
	local userIndex = -1 -- 1856
	do -- 1856
		local i = #persisted.messages - 1 -- 1857
		while i >= 0 do -- 1857
			if isTaskInstruction(persisted.messages[i + 1]) then -- 1857
				userIndex = i -- 1859
				break -- 1860
			end -- 1860
			i = i - 1 -- 1857
		end -- 1857
	end -- 1857
	if userIndex < 0 then -- 1857
		return -- 1863
	end -- 1863
	local ____array_117 = __TS__SparseArrayNew(table.unpack(__TS__ArraySlice(persisted.messages, 0, userIndex))) -- 1863
	__TS__SparseArrayPush( -- 1863
		____array_117, -- 1863
		table.unpack(__TS__ArrayFilter( -- 1866
			__TS__ArraySlice(persisted.messages, userIndex + 1), -- 1866
			function(____, message) return message.handoffId ~= nil end -- 1866
		)) -- 1866
	) -- 1866
	local messages = {__TS__SparseArraySpread(____array_117)} -- 1864
	local lastConsolidatedIndex = math.min(persisted.lastConsolidatedIndex, userIndex) -- 1868
	local carryMessageIndex = type(persisted.carryMessageIndex) == "number" and persisted.carryMessageIndex >= 0 and persisted.carryMessageIndex < lastConsolidatedIndex and persisted.carryMessageIndex or nil -- 1869
	storage:writeSessionState(messages, lastConsolidatedIndex, carryMessageIndex) -- 1874
end -- 1853
local function listCurrentTaskCheckpoints(sessionId) -- 1886
	local session = getSessionItem(sessionId) -- 1887
	local taskId = session and session.currentTaskId -- 1888
	return taskId ~= nil and Tools.listCheckpoints(taskId) or ({}) -- 1889
end -- 1886
local function getAgentStepCount(sessionId, taskId) -- 1996
	local row = queryOne(("SELECT COUNT(*) FROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ? AND task_id = ?\n\t\t\tAND tool NOT IN (?, ?, ?, ?, ?)", { -- 1997
		sessionId, -- 2002
		taskId, -- 2003
		"compress_memory", -- 2004
		"merge_memory", -- 2005
		"sub_agent_handoff", -- 2006
		"questionnaire_answer", -- 2007
		"message" -- 2008
	}) -- 2008
	return row and type(row[1]) == "number" and math.max(0, row[1]) or 0 -- 2011
end -- 1996
local function appendSystemStep(sessionId, taskId, tool, _systemType, reason, result, params, status) -- 2014
	if status == nil then -- 2014
		status = "DONE" -- 2022
	end -- 2022
	local step = getNextStepNumber(sessionId, taskId) -- 2024
	upsertStep( -- 2025
		sessionId, -- 2025
		taskId, -- 2025
		step, -- 2025
		tool, -- 2025
		{status = status, reason = reason, params = params, result = result} -- 2025
	) -- 2025
	return getStepItem(sessionId, taskId, step) -- 2031
end -- 2014
local function sanitizeStoredSteps(sessionId) -- 2098
	DB:exec( -- 2099
		((((((((("UPDATE " .. TABLE_STEP) .. "\n\t\tSET status = (\n\t\t\tCASE (\n\t\t\t\tSELECT status FROM ") .. TABLE_TASK) .. "\n\t\t\t\tWHERE id = ") .. TABLE_STEP) .. ".task_id\n\t\t\t)\n\t\t\t\tWHEN 'STOPPED' THEN 'STOPPED'\n\t\t\t\tELSE 'FAILED'\n\t\t\tEND\n\t\t),\n\t\tupdated_at = ?\n\t\tWHERE session_id = ?\n\t\t\tAND status IN ('PENDING', 'RUNNING')\n\t\t\tAND COALESCE((\n\t\t\t\tSELECT status FROM ") .. TABLE_TASK) .. "\n\t\t\t\tWHERE id = ") .. TABLE_STEP) .. ".task_id\n\t\t\t), '') <> 'RUNNING'", -- 2099
		{ -- 2117
			now(), -- 2117
			sessionId -- 2117
		} -- 2117
	) -- 2117
end -- 2098
function ____exports.listSessions(projectRoot) -- 2461
	local storage = requireAgentStorage() -- 2462
	if not storage.success then -- 2462
		return storage -- 2463
	end -- 2463
	if not isValidProjectRoot(projectRoot) then -- 2463
		return {success = false, message = "invalid projectRoot"} -- 2464
	end -- 2464
	local sessions = __TS__ArrayMap( -- 2465
		queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. "\n\t\tWHERE project_root = ? AND kind = 'main' ORDER BY updated_at DESC, id DESC", {projectRoot}) or ({}), -- 2465
		function(____, row) return restorePendingQuestionnaireState(rowToSession(row)).session end -- 2469
	) -- 2469
	return {success = true, sessions = sessions} -- 2470
end -- 2461
function ____exports.deleteSessionsByProjectRoot(projectRoot) -- 2600
	if projectRoot == "" or not Content:isAbsolutePath(projectRoot) then -- 2600
		return {success = false, message = "invalid projectRoot"} -- 2602
	end -- 2602
	local rows = queryRows(("SELECT id FROM " .. TABLE_SESSION) .. " WHERE project_root = ?", {projectRoot}) or ({}) -- 2604
	for ____, row in ipairs(rows) do -- 2605
		local sessionId = type(row[1]) == "number" and row[1] or 0 -- 2606
		if sessionId > 0 then -- 2606
			deleteSessionRecords(sessionId) -- 2608
		end -- 2608
	end -- 2608
	return {success = true, deleted = #rows} -- 2611
end -- 2600
function ____exports.renameSessionsByProjectRoot(oldRoot, newRoot) -- 2614
	if oldRoot == "" or newRoot == "" or not Content:isAbsolutePath(oldRoot) or not Content:isAbsolutePath(newRoot) then -- 2614
		return {success = false, message = "invalid projectRoot"} -- 2616
	end -- 2616
	local rows = queryRows("SELECT id, project_root, root_session_id FROM " .. TABLE_SESSION) or ({}) -- 2618
	local renamed = 0 -- 2619
	for ____, row in ipairs(rows) do -- 2620
		local sessionId = type(row[1]) == "number" and row[1] or 0 -- 2621
		local projectRoot = toStr(row[2]) -- 2622
		local nextProjectRoot = rebaseProjectRoot(projectRoot, oldRoot, newRoot) -- 2623
		if sessionId > 0 and nextProjectRoot then -- 2623
			local rootSessionId = type(row[3]) == "number" and row[3] > 0 and row[3] or sessionId -- 2625
			DB:exec( -- 2626
				("UPDATE " .. TABLE_SESSION) .. " SET project_root = ?, title = ?, updated_at = ? WHERE id = ?", -- 2626
				{ -- 2628
					nextProjectRoot, -- 2628
					Path:getFilename(nextProjectRoot), -- 2628
					now(), -- 2628
					sessionId -- 2628
				} -- 2628
			) -- 2628
			renamed = renamed + 1 -- 2630
		end -- 2630
	end -- 2630
	return {success = true, renamed = renamed} -- 2633
end -- 2614
function ____exports.getSession(sessionId, view) -- 2636
	local session = getSessionItem(sessionId) -- 2637
	if not session then -- 2637
		return {success = false, message = "session not found"} -- 2639
	end -- 2639
	if followup.activeRuns[sessionId] == nil then -- 2639
		followup.recover(session) -- 2641
	end -- 2641
	local restored = restorePendingQuestionnaireState(session) -- 2642
	local normalizedSession = normalizeSessionRuntimeState(restored.session) -- 2643
	local ____opt_145 = getSessionItem(sessionId) -- 2643
	normalizedSession.pendingInputs = ____opt_145 and ____opt_145.pendingInputs -- 2644
	local relatedSessions = listRelatedSessions(sessionId) -- 2645
	sanitizeStoredSteps(sessionId) -- 2646
	local firstMessageId = 0 -- 2647
	local hasEarlierMessages = false -- 2648
	if view then -- 2648
		local limit = math.max( -- 2650
			1, -- 2650
			math.min( -- 2650
				1000, -- 2650
				math.floor(view.recentRounds) -- 2650
			) -- 2650
		) -- 2650
		local requests = queryRows(("SELECT m.id FROM " .. TABLE_MESSAGE) .. " AS m WHERE m.session_id = ? AND m.role = 'user'\n    AND NOT EXISTS (SELECT 1 FROM agent.AgentSessionInput i WHERE i.message_id=m.id AND i.delivery='steer')\n\t\t\tORDER BY m.id DESC LIMIT ?", {sessionId, limit + 1}) or ({}) -- 2651
		if #requests > limit then -- 2651
			firstMessageId = requests[limit][1] -- 2657
			hasEarlierMessages = true -- 2658
		end -- 2658
	end -- 2658
	local messages = queryRows(("SELECT id, session_id, task_id, role, content, display_content, created_at, updated_at\n\t\tFROM " .. TABLE_MESSAGE) .. "\n\t\tWHERE session_id = ? AND id >= ?\n\t\tORDER BY id ASC", {sessionId, firstMessageId}) or ({}) -- 2661
	local steps = queryRows(((("SELECT id, session_id, task_id, step, tool, status, reason, reasoning_content, params_json, result_json, checkpoint_id, checkpoint_seq, files_json, created_at, updated_at\n\t\tFROM " .. TABLE_STEP) .. "\n\t\tWHERE session_id = ?\n\t\t\t") .. (view and view.currentTaskStepsOnly and "AND task_id = ?" or "")) .. "\n\t\t\tAND NOT (status IN ('FAILED', 'STOPPED') AND result_json = '')\n\t\tORDER BY task_id DESC, step ASC", view and view.currentTaskStepsOnly and ({sessionId, normalizedSession.currentTaskId or 0}) or ({sessionId})) or ({}) -- 2668
	local ____relatedSessions_152 = relatedSessions -- 2680
	local ____temp_151 -- 2681
	if normalizedSession.kind == "sub" then -- 2681
		____temp_151 = getSessionSpawnInfo(normalizedSession) -- 2681
	else -- 2681
		____temp_151 = nil -- 2681
	end -- 2681
	return { -- 2677
		success = true, -- 2678
		session = normalizedSession, -- 2679
		relatedSessions = ____relatedSessions_152, -- 2680
		spawnInfo = ____temp_151, -- 2681
		messages = __TS__ArrayMap( -- 2682
			messages, -- 2682
			function(____, row) return rowToMessage(row) end -- 2682
		), -- 2682
		hasEarlierMessages = hasEarlierMessages, -- 2683
		steps = __TS__ArrayMap( -- 2684
			steps, -- 2684
			function(____, row) return rowToStep(row) end -- 2684
		), -- 2684
		checkpoints = listCurrentTaskCheckpoints(sessionId), -- 2685
		pendingQuestionnaire = restored.questionnaire, -- 2686
		hasActivePlan = Content:exist(Path( -- 2687
			normalizedSession.projectRoot, -- 2687
			AgentRuntimePolicy.getAgentPlanFile(normalizedSession.memoryScope) -- 2687
		)) and Content:exist(Path( -- 2687
			normalizedSession.projectRoot, -- 2688
			AgentRuntimePolicy.getAgentProgressFile(normalizedSession.memoryScope) -- 2688
		)) -- 2688
	} -- 2688
end -- 2636
function ____exports.setWorkMode(sessionId, workMode) -- 2692
	local session = getSessionItem(sessionId) -- 2693
	if not session then -- 2693
		return {success = false, message = "session not found"} -- 2694
	end -- 2694
	if session.kind ~= "main" then -- 2694
		return {success = false, message = "Plan mode is only available for main sessions"} -- 2695
	end -- 2695
	if workMode ~= "code" and workMode ~= "plan" then -- 2695
		return {success = false, message = "invalid work mode"} -- 2696
	end -- 2696
	local normalizedSession = normalizeSessionRuntimeState(session) -- 2697
	if normalizedSession.currentTaskStatus == "RUNNING" or normalizedSession.currentTaskStatus == "WAITING_USER" then -- 2697
		return {success = false, message = "work mode cannot change while the session is running or waiting for user feedback"} -- 2699
	end -- 2699
	if getPendingQuestionnaire(sessionId) then -- 2699
		return {success = false, message = "complete the pending questionnaire before changing work mode"} -- 2702
	end -- 2702
	if normalizedSession.workMode ~= workMode then -- 2702
		DB:exec( -- 2705
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 2705
			{ -- 2705
				workMode, -- 2705
				now(), -- 2705
				sessionId -- 2705
			} -- 2705
		) -- 2705
	end -- 2705
	local updated = getSessionItem(sessionId) -- 2707
	emitAgentSessionPatch(sessionId, {session = updated}) -- 2708
	return { -- 2709
		success = true, -- 2709
		session = updated or __TS__ObjectAssign({}, normalizedSession, {workMode = workMode}) -- 2709
	} -- 2709
end -- 2692
function ____exports.continuePrompt(sessionId, disabledAgentTools, llmConfigId, llmConfig) -- 3011
	local session = getSessionItem(sessionId) -- 3012
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3012
		return {success = false, message = "project task admission is closed"} -- 3013
	end -- 3013
	if not session then -- 3013
		return {success = false, message = "session not found"} -- 3015
	end -- 3015
	if getPendingQuestionnaire(sessionId) then -- 3015
		return {success = false, message = "complete the pending questionnaire before continuing"} -- 3017
	end -- 3017
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3017
		return {success = false, message = "session task is finalizing"} -- 3019
	end -- 3019
	if session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] ~= nil then -- 3019
		return {success = false, message = "session task is still stopping"} -- 3022
	end -- 3022
	if session.currentTaskStatus ~= "FAILED" and session.currentTaskStatus ~= "STOPPED" then -- 3022
		return {success = false, message = "session task is not continuable"} -- 3025
	end -- 3025
	if session.currentTaskId == nil then -- 3025
		return {success = false, message = "session task not found"} -- 3028
	end -- 3028
	local resolved = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3030
	if not resolved.success then -- 3030
		return {success = false, message = resolved.message} -- 3031
	end -- 3031
	followup.recover(session) -- 3032
	local previousBinding = followup.bindings[sessionId] -- 3033
	followup.bindings[sessionId] = {llmConfig = resolved.config, llmConfigId = llmConfigId} -- 3034
	local taskId = session.currentTaskId -- 3035
	local result = startPromptTask( -- 3036
		session, -- 3037
		"", -- 3038
		nil, -- 3039
		normalizeDisabledAgentTools(disabledAgentTools), -- 3040
		{ -- 3041
			workMode = session.workMode, -- 3042
			persistUserMessage = false, -- 3043
			resumeConversation = true, -- 3044
			existingTaskId = taskId, -- 3045
			initialStep = math.max( -- 3046
				0, -- 3046
				getNextStepNumber(session.id, taskId) - 1 -- 3046
			), -- 3046
			initialAgentStepCount = 0, -- 3050
			llmConfigId = llmConfigId, -- 3051
			llmConfig = resolved.config -- 3052
		} -- 3052
	) -- 3052
	if result.success then -- 3052
		for ____, input in ipairs(InputInbox.listInputs(sessionId)) do -- 3058
			followup.configs[input.id] = resolved.config -- 3058
		end -- 3058
		InputInbox.mutateInput(sessionId, {action = "resume"}, "") -- 3059
		followup.publish(sessionId) -- 3060
	elseif previousBinding ~= nil then -- 3060
		followup.bindings[sessionId] = previousBinding -- 3061
	else -- 3061
		__TS__Delete(followup.bindings, sessionId) -- 3062
	end -- 3062
	return result -- 3063
end -- 3011
function ____exports.finishSubSessionHandoff(sessionId, llmConfigId) -- 3249
	local session = getSessionItem(sessionId) -- 3250
	if not session then -- 3250
		return {success = false, message = "session not found"} -- 3252
	end -- 3252
	if session.kind ~= "sub" then -- 3252
		return {success = false, message = "only sub-agent sessions can be ended with handoff"} -- 3255
	end -- 3255
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3255
		return {success = false, message = "session task is finalizing"} -- 3258
	end -- 3258
	local normalizedSession = normalizeSessionRuntimeState(session) -- 3260
	if normalizedSession.currentTaskStatus == "RUNNING" or session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] ~= nil then -- 3260
		return {success = false, message = "stop the running sub-agent task before ending it with handoff"} -- 3265
	end -- 3265
	if normalizedSession.currentTaskStatus ~= "STOPPED" and normalizedSession.currentTaskStatus ~= "FAILED" then -- 3265
		return {success = false, message = "only stopped or failed sub-agent sessions can be ended with handoff"} -- 3268
	end -- 3268
	local disabledAgentTools = AgentToolRegistry.getAllowedToolsForRole("sub") -- 3270
	local prompt = getDefaultUseChineseResponse() and "请结束当前子任务并给出最终总结。不要再调用任何工具；用纯文本如实总结已完成内容、文件变更、验证状态和剩余问题。" or "End this sub task now and hand off the work already completed. Do not continue implementation, reading, searching, building, or validation. Use plain text only, without tools, to summarize completed work, file changes, validation status, and remaining issues from evidence already present in this session. Use outcome partial when unfinished, and do not claim unverified work as complete." -- 3271
	return startPromptTask( -- 3274
		session, -- 3274
		prompt, -- 3274
		nil, -- 3274
		disabledAgentTools, -- 3274
		{maxSteps = 1, forceSubAgentHandoff = true, llmConfigId = llmConfigId} -- 3274
	) -- 3274
end -- 3249
function ____exports.resendPrompt(sessionId, messageId, prompt, disabledAgentTools, workMode, llmConfigId) -- 3281
	local session = getSessionItem(sessionId) -- 3282
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3282
		return {success = false, message = "project task admission is closed"} -- 3283
	end -- 3283
	if not session then -- 3283
		return {success = false, message = "session not found"} -- 3285
	end -- 3285
	if #InputInbox.listInputs(sessionId) > 0 then -- 3285
		return {success = false, message = "finish or remove pending messages before editing task history"} -- 3287
	end -- 3287
	if getPendingQuestionnaire(sessionId) then -- 3287
		return {success = false, message = "complete the pending questionnaire before resending a prompt"} -- 3288
	end -- 3288
	if session.currentTaskFinalizing == true or session.currentTaskId ~= nil and finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3288
		return {success = false, message = "session task is finalizing"} -- 3290
	end -- 3290
	if session.currentTaskStatus == "RUNNING" and session.currentTaskId ~= nil and activeStopTokens[session.currentTaskId] then -- 3290
		return {success = false, message = "session task is still running"} -- 3293
	end -- 3293
	local message = getMessageItem(messageId) -- 3295
	if not message or message.sessionId ~= sessionId or message.role ~= "user" then -- 3295
		return {success = false, message = "message not found"} -- 3297
	end -- 3297
	local latestUserRow = queryOne(("SELECT m.id FROM " .. TABLE_MESSAGE) .. " AS m\n  WHERE m.session_id = ? AND m.role = ? AND NOT EXISTS (\n   SELECT 1 FROM agent.AgentSessionInput i WHERE i.message_id=m.id AND i.delivery='steer')\n  ORDER BY m.id DESC LIMIT 1", {sessionId, "user"}) -- 3299
	local latestUserMessageId = latestUserRow and type(latestUserRow[1]) == "number" and latestUserRow[1] or 0 -- 3306
	if latestUserMessageId ~= messageId then -- 3306
		return {success = false, message = "only the latest user prompt can be edited"} -- 3308
	end -- 3308
	local normalizedPrompt = normalizePromptTextSafe(prompt) -- 3310
	if normalizedPrompt == "" then -- 3310
		return {success = false, message = "prompt is empty"} -- 3312
	end -- 3312
	local nextWorkMode = session.kind == "main" and normalizeWorkMode(workMode, session.workMode) or "code" -- 3314
	if session.workMode ~= nextWorkMode then -- 3314
		DB:exec( -- 3316
			("UPDATE " .. TABLE_SESSION) .. " SET work_mode = ?, updated_at = ? WHERE id = ?", -- 3316
			{ -- 3316
				nextWorkMode, -- 3316
				now(), -- 3316
				session.id -- 3316
			} -- 3316
		) -- 3316
		session.workMode = nextWorkMode -- 3317
	end -- 3317
	local removedStepIds = clearSessionAfterMessage(sessionId, message) -- 3319
	truncatePersistedSessionBeforeLatestUserPrompt(session) -- 3320
	local result = startPromptTask( -- 3321
		session, -- 3321
		normalizedPrompt, -- 3321
		messageId, -- 3321
		normalizeDisabledAgentTools(disabledAgentTools), -- 3321
		{workMode = nextWorkMode, llmConfigId = llmConfigId} -- 3321
	) -- 3321
	if result.success and #removedStepIds > 0 then -- 3321
		emitAgentSessionPatch(sessionId, {removedStepIds = removedStepIds}) -- 3323
	end -- 3323
	return result -- 3325
end -- 3281
local function buildQuestionnaireResumeQuery(questionnaire, answers, status) -- 3330
	if status == "dismissed" then -- 3330
		return ("用户关闭了 Plan 模式调查问卷“" .. questionnaire.schema.title) .. "”，没有作答。请把未作答视为用户反馈并继续当前任务；不要机械地重复同一份问卷。" -- 3336
	end -- 3336
	return (("用户提交了 Plan 模式调查问卷“" .. questionnaire.schema.title) .. "”的回答。\n\n") .. buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3338
end -- 3330
local function buildQuestionnaireAnswerResult(questionnaire, answers, status) -- 3341
	if status == "dismissed" then -- 3341
		return { -- 3347
			success = true, -- 3348
			status = "dismissed", -- 3349
			source = "user", -- 3350
			questionnaireId = questionnaire.id, -- 3351
			title = questionnaire.schema.title, -- 3352
			answers = {}, -- 3353
			responses = {}, -- 3354
			displayText = "用户关闭了调查问卷，未作答。", -- 3355
			guidance = "The user dismissed this questionnaire without answering. Treat that as authoritative feedback and continue with reasonable assumptions where possible. Do not repeat the same questionnaire mechanically; ask again only when a materially different unresolved decision prevents useful progress." -- 3356
		} -- 3356
	end -- 3356
	local responses = {} -- 3359
	do -- 3359
		local i = 0 -- 3360
		while i < #questionnaire.schema.questions do -- 3360
			do -- 3360
				local question = questionnaire.schema.questions[i + 1] -- 3361
				local answer = __TS__ArrayFind( -- 3362
					answers, -- 3362
					function(____, item) return item.questionId == question.id end -- 3362
				) -- 3362
				if not answer or answer.status == "skipped" then -- 3362
					responses[#responses + 1] = {questionId = question.id, prompt = question.prompt, status = "skipped"} -- 3364
					goto __continue606 -- 3369
				end -- 3369
				local selectedOptionLabels = {} -- 3371
				do -- 3371
					local j = 0 -- 3372
					while j < #(answer.selectedOptionIds or ({})) do -- 3372
						local optionId = (answer.selectedOptionIds or ({}))[j + 1] -- 3373
						local option = __TS__ArrayFind( -- 3374
							question.options or ({}), -- 3374
							function(____, item) return item.id == optionId end -- 3374
						) -- 3374
						if option then -- 3374
							selectedOptionLabels[#selectedOptionLabels + 1] = option.label -- 3375
						end -- 3375
						j = j + 1 -- 3372
					end -- 3372
				end -- 3372
				responses[#responses + 1] = { -- 3377
					questionId = question.id, -- 3378
					prompt = question.prompt, -- 3379
					status = "answered", -- 3380
					selectedOptionIds = answer.selectedOptionIds or ({}), -- 3381
					selectedOptionLabels = selectedOptionLabels, -- 3382
					otherText = answer.otherText, -- 3383
					text = answer.text -- 3384
				} -- 3384
			end -- 3384
			::__continue606:: -- 3384
			i = i + 1 -- 3360
		end -- 3360
	end -- 3360
	local ____questionnaire_id_234 = questionnaire.id -- 3391
	local ____questionnaire_schema_title_235 = questionnaire.schema.title -- 3392
	local ____answers_236 = answers -- 3393
	local ____responses_237 = responses -- 3394
	local ____buildQuestionnaireFeedbackDisplay_result_238 = buildQuestionnaireFeedbackDisplay(questionnaire, answers) -- 3395
	local ____AgentRuntimePolicy_getAgentPlanFile_229 = AgentRuntimePolicy.getAgentPlanFile -- 3396
	local ____opt_227 = getSessionItem(questionnaire.sessionId) -- 3396
	local ____AgentRuntimePolicy_getAgentPlanFile_229_result_233 = ____AgentRuntimePolicy_getAgentPlanFile_229(____opt_227 and ____opt_227.memoryScope) -- 3396
	local ____AgentRuntimePolicy_getAgentProgressFile_232 = AgentRuntimePolicy.getAgentProgressFile -- 3396
	local ____opt_230 = getSessionItem(questionnaire.sessionId) -- 3396
	return { -- 3387
		success = true, -- 3388
		status = "answered", -- 3389
		source = "user", -- 3390
		questionnaireId = ____questionnaire_id_234, -- 3391
		title = ____questionnaire_schema_title_235, -- 3392
		answers = ____answers_236, -- 3393
		responses = ____responses_237, -- 3394
		displayText = ____buildQuestionnaireFeedbackDisplay_result_238, -- 3395
		guidance = ((("These questionnaire answers were submitted by the user and are authoritative. Incorporate them into " .. ____AgentRuntimePolicy_getAgentPlanFile_229_result_233) .. " and ") .. ____AgentRuntimePolicy_getAgentProgressFile_232(____opt_230 and ____opt_230.memoryScope)) .. " before finish; use ask_user again only if a material product decision remains unresolved." -- 3396
	} -- 3396
end -- 3341
local function replaceQuestionnaireToolResult(session, questionnaire, answers, status) -- 3422
	local storage = __TS__New(DualLayerStorage, session.projectRoot, session.memoryScope) -- 3428
	local persisted = storage:readSessionState() -- 3429
	local messages = __TS__ArraySlice(persisted.messages) -- 3430
	local toolResultIndex = -1 -- 3431
	local existingResult -- 3432
	do -- 3432
		local i = #messages - 1 -- 3433
		while i >= 0 do -- 3433
			do -- 3433
				local message = messages[i + 1] -- 3434
				if message.role ~= "tool" or message.name ~= "ask_user" or type(message.content) ~= "string" then -- 3434
					goto __continue626 -- 3435
				end -- 3435
				local decoded = safeJsonDecode(message.content) -- 3436
				if not decoded or __TS__ArrayIsArray(decoded) or type(decoded) ~= "table" then -- 3436
					goto __continue626 -- 3437
				end -- 3437
				local row = decoded -- 3438
				if row.questionnaireId ~= questionnaire.id then -- 3438
					goto __continue626 -- 3439
				end -- 3439
				toolResultIndex = i -- 3440
				existingResult = row -- 3441
				break -- 3442
			end -- 3442
			::__continue626:: -- 3442
			i = i - 1 -- 3433
		end -- 3433
	end -- 3433
	local result = buildQuestionnaireAnswerResult(questionnaire, answers, status) -- 3444
	local guidance = {} -- 3445
	if type(existingResult and existingResult.guidance) == "string" and __TS__StringTrim(existingResult.guidance) ~= "" then -- 3445
		guidance[#guidance + 1] = existingResult.guidance -- 3447
	end -- 3447
	if type(result.guidance) == "string" and __TS__ArrayIndexOf(guidance, result.guidance) < 0 then -- 3447
		guidance[#guidance + 1] = result.guidance -- 3450
	end -- 3450
	result.guidance = table.concat(guidance, "\n") -- 3452
	if toolResultIndex < 0 then -- 3452
		messages[#messages + 1] = { -- 3454
			role = "user", -- 3455
			content = "Questionnaire response recovered after its original tool result was compacted:\n" .. encodeJson(result) -- 3456
		} -- 3456
		toolResultIndex = #messages - 1 -- 3458
	else -- 3458
		messages[toolResultIndex + 1] = __TS__ObjectAssign( -- 3460
			{}, -- 3460
			messages[toolResultIndex + 1], -- 3461
			{content = encodeJson(result)} -- 3460
		) -- 3460
	end -- 3460
	local pairStartIndex = toolResultIndex -- 3466
	local toolCallId = messages[toolResultIndex + 1].tool_call_id -- 3467
	if toolCallId and toolCallId ~= "" then -- 3467
		do -- 3467
			local i = toolResultIndex - 1 -- 3469
			while i >= 0 do -- 3469
				do -- 3469
					local message = messages[i + 1] -- 3470
					if message.role ~= "assistant" or not message.tool_calls then -- 3470
						goto __continue636 -- 3471
					end -- 3471
					if __TS__ArraySome( -- 3471
						message.tool_calls, -- 3472
						function(____, call) return call.id == toolCallId end -- 3472
					) then -- 3472
						pairStartIndex = i -- 3473
						break -- 3474
					end -- 3474
				end -- 3474
				::__continue636:: -- 3474
				i = i - 1 -- 3469
			end -- 3469
		end -- 3469
	end -- 3469
	local lastConsolidatedIndex = toolResultIndex < persisted.lastConsolidatedIndex and math.min(persisted.lastConsolidatedIndex, pairStartIndex) or persisted.lastConsolidatedIndex -- 3478
	local carryMessageIndex = type(persisted.carryMessageIndex) == "number" and persisted.carryMessageIndex < lastConsolidatedIndex and persisted.carryMessageIndex or nil -- 3481
	storage:writeSessionState(messages, lastConsolidatedIndex, carryMessageIndex) -- 3485
	upsertStep( -- 3487
		session.id, -- 3487
		questionnaire.taskId, -- 3487
		questionnaire.step, -- 3487
		"ask_user", -- 3487
		{status = "DONE", result = result} -- 3487
	) -- 3487
	local answerStep = getNextStepNumber(session.id, questionnaire.taskId) -- 3491
	upsertStep( -- 3492
		session.id, -- 3492
		questionnaire.taskId, -- 3492
		answerStep, -- 3492
		"questionnaire_answer", -- 3492
		{status = "DONE", result = result} -- 3492
	) -- 3492
	return {success = true, answerStep = answerStep, result = result} -- 3496
end -- 3422
function ____exports.cancelQuestionnaire(sessionId, questionnaireId, llmConfigId, llmConfig) -- 3499
	local session = getSessionItem(sessionId) -- 3500
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3500
		return {success = false, message = "project task admission is closed"} -- 3501
	end -- 3501
	if not session then -- 3501
		return {success = false, message = "session not found"} -- 3502
	end -- 3502
	if session.kind ~= "main" then -- 3502
		return {success = false, message = "questionnaires are only available for main sessions"} -- 3503
	end -- 3503
	local questionnaire = getPendingQuestionnaire(sessionId) -- 3504
	if not questionnaire or questionnaire.id ~= questionnaireId then -- 3504
		return {success = false, message = "pending questionnaire not found or already handled"} -- 3506
	end -- 3506
	local llmConfigRes = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3508
	if not llmConfigRes.success then -- 3508
		return {success = false, message = llmConfigRes.message} -- 3509
	end -- 3509
	if not removePendingQuestionnaire(session) then -- 3509
		return {success = false, message = "failed to consume questionnaire file"} -- 3510
	end -- 3510
	local replaced = replaceQuestionnaireToolResult(session, questionnaire, {}, "dismissed") -- 3511
	if not replaced.success then -- 3511
		savePendingQuestionnaire(session, questionnaire) -- 3513
		return replaced -- 3514
	end -- 3514
	local t = now() -- 3516
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET work_mode = 'plan', updated_at = ? WHERE id = ?", {t, sessionId}) -- 3517
	session.workMode = "plan" -- 3518
	local result = startPromptTask( -- 3519
		session, -- 3519
		buildQuestionnaireResumeQuery(questionnaire, {}, "dismissed"), -- 3519
		nil, -- 3519
		{}, -- 3519
		{ -- 3519
			workMode = "plan", -- 3520
			persistUserMessage = false, -- 3521
			resumeConversation = true, -- 3522
			existingTaskId = questionnaire.taskId, -- 3523
			initialStep = replaced.answerStep, -- 3524
			initialAgentStepCount = getAgentStepCount(session.id, questionnaire.taskId), -- 3525
			llmConfig = llmConfigRes.config -- 3526
		} -- 3526
	) -- 3526
	if not result.success then -- 3526
		savePendingQuestionnaire(session, questionnaire) -- 3529
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 3530
		setSessionState(session.id, "WAITING_USER", questionnaire.taskId, "WAITING_USER") -- 3531
		emitAgentSessionPatch( -- 3532
			session.id, -- 3532
			{ -- 3532
				session = getSessionItem(session.id), -- 3533
				pendingQuestionnaire = questionnaire -- 3534
			} -- 3534
		) -- 3534
		return result -- 3536
	end -- 3536
	emitAgentSessionPatch( -- 3538
		sessionId, -- 3538
		{ -- 3538
			session = getSessionItem(sessionId), -- 3539
			pendingQuestionnaire = false -- 3540
		} -- 3540
	) -- 3540
	return result -- 3542
end -- 3499
function ____exports.respondQuestionnaire(sessionId, questionnaireId, answers, llmConfigId, llmConfig) -- 3545
	local session = getSessionItem(sessionId) -- 3546
	if session and isProjectTaskAdmissionClosed(session.projectRoot) then -- 3546
		return {success = false, message = "project task admission is closed"} -- 3547
	end -- 3547
	if not session then -- 3547
		return {success = false, message = "session not found"} -- 3548
	end -- 3548
	if session.kind ~= "main" then -- 3548
		return {success = false, message = "questionnaires are only available for main sessions"} -- 3549
	end -- 3549
	local questionnaire = getPendingQuestionnaire(sessionId) -- 3550
	if not questionnaire or questionnaire.id ~= questionnaireId then -- 3550
		return {success = false, message = "pending questionnaire not found"} -- 3551
	end -- 3551
	local validated = validateQuestionnaireAnswers(questionnaire.schema, answers) -- 3552
	if not validated.success then -- 3552
		return validated -- 3553
	end -- 3553
	local llmConfigRes = llmConfig and ({success = true, config = llmConfig}) or getLLMConfig(llmConfigId) -- 3554
	if not llmConfigRes.success then -- 3554
		return {success = false, message = llmConfigRes.message} -- 3555
	end -- 3555
	local t = now() -- 3556
	if not removePendingQuestionnaire(session) then -- 3556
		return {success = false, message = "failed to consume questionnaire file"} -- 3557
	end -- 3557
	local replaced = replaceQuestionnaireToolResult(session, questionnaire, validated.answers, "answered") -- 3558
	if not replaced.success then -- 3558
		savePendingQuestionnaire(session, questionnaire) -- 3560
		return replaced -- 3561
	end -- 3561
	DB:exec(("UPDATE " .. TABLE_SESSION) .. " SET work_mode = 'plan', updated_at = ? WHERE id = ?", {t, sessionId}) -- 3563
	session.workMode = "plan" -- 3564
	local result = startPromptTask( -- 3565
		session, -- 3565
		buildQuestionnaireResumeQuery(questionnaire, validated.answers, "answered"), -- 3565
		nil, -- 3565
		{}, -- 3565
		{ -- 3565
			workMode = "plan", -- 3566
			persistUserMessage = false, -- 3567
			resumeConversation = true, -- 3568
			existingTaskId = questionnaire.taskId, -- 3569
			initialStep = replaced.answerStep, -- 3570
			initialAgentStepCount = getAgentStepCount(session.id, questionnaire.taskId), -- 3571
			llmConfig = llmConfigRes.config -- 3572
		} -- 3572
	) -- 3572
	if not result.success then -- 3572
		savePendingQuestionnaire(session, questionnaire) -- 3575
		Tools.setTaskStatus(questionnaire.taskId, "WAITING_USER") -- 3576
		setSessionState(session.id, "WAITING_USER", questionnaire.taskId, "WAITING_USER") -- 3577
		emitAgentSessionPatch( -- 3578
			session.id, -- 3578
			{ -- 3578
				session = getSessionItem(session.id), -- 3579
				pendingQuestionnaire = questionnaire -- 3580
			} -- 3580
		) -- 3580
		return result -- 3582
	end -- 3582
	emitAgentSessionPatch( -- 3584
		sessionId, -- 3584
		{ -- 3584
			session = getSessionItem(sessionId), -- 3585
			pendingQuestionnaire = false -- 3586
		} -- 3586
	) -- 3586
	return result -- 3588
end -- 3545
function ____exports.stopSessionTask(sessionId) -- 3591
	InputInbox.holdInputs(sessionId) -- 3592
	followup.publish(sessionId) -- 3593
	local session = getSessionItem(sessionId) -- 3594
	if not session or session.currentTaskId == nil then -- 3594
		return {success = false, message = "session task not found"} -- 3596
	end -- 3596
	if session.currentTaskFinalizing == true or finalizingSubSessionTaskIds[session.currentTaskId] == true then -- 3596
		return {success = false, message = "session task is finalizing"} -- 3599
	end -- 3599
	streamUpdates:clear(sessionId, session.currentTaskId, App.runningTime) -- 3601
	local normalizedSession = normalizeSessionRuntimeState(session) -- 3602
	local localControl = activeLocalAgentControls[session.currentTaskId] -- 3603
	if localControl ~= nil then -- 3603
		localControl:stop() -- 3605
		return {success = true, stopping = true} -- 3606
	end -- 3606
	local stopToken = activeStopTokens[session.currentTaskId] -- 3608
	if stopToken == nil then -- 3608
		if normalizedSession.currentTaskStatus == "STOPPED" then -- 3608
			return {success = true, recovered = true} -- 3611
		end -- 3611
		return {success = false, message = "task is not running"} -- 3613
	end -- 3613
	if stopToken.stopped then -- 3613
		return {success = true, stopping = true} -- 3616
	end -- 3616
	stopToken.stopped = true -- 3618
	stopToken.reason = getDefaultUseChineseResponse() and "用户已中断" or "stopped by user" -- 3619
	return {success = true, stopping = true} -- 3623
end -- 3591
function ____exports.getCurrentTaskId(sessionId) -- 3626
	local ____opt_241 = getSessionItem(sessionId) -- 3626
	return ____opt_241 and ____opt_241.currentTaskId -- 3627
end -- 3626
--- Trusted host lifecycle only. Quiescent does not mean persisted or resumable.
function ____exports.beginProjectTaskQuiescence(sessionId) -- 3631
	local owner = getSessionItem(sessionId) -- 3632
	if not owner then -- 3632
		return {success = false, message = "session not found"} -- 3633
	end -- 3633
	local projectRoot = owner.projectRoot -- 3634
	local release = holdProjectTaskAdmission(projectRoot) -- 3635
	local closed = false -- 3636
	return { -- 3637
		success = true, -- 3638
		projectRoot = projectRoot, -- 3639
		close = function() -- 3640
			if not closed then -- 3640
				closed = true -- 3640
				release() -- 3640
			end -- 3640
		end, -- 3640
		poll = function() -- 3641
			if closed then -- 3641
				return {success = false, message = "quiescence handle closed"} -- 3642
			end -- 3642
			local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. " FROM ") .. TABLE_SESSION) .. " WHERE project_root = ? ORDER BY id ASC", {projectRoot}) -- 3643
			if not rows then -- 3643
				return {success = false, message = "failed to inspect project tasks"} -- 3644
			end -- 3644
			local pending = {} -- 3645
			for ____, row in ipairs(rows) do -- 3646
				do -- 3646
					local session = rowToSession(row) -- 3647
					local taskId = session.currentTaskId -- 3648
					if taskId == nil then -- 3648
						goto __continue674 -- 3649
					end -- 3649
					local finalizing = finalizingSubSessionTaskIds[taskId] == true -- 3650
					if not finalizing and activeStopTokens[taskId] == nil and session.currentTaskStatus ~= "RUNNING" then -- 3650
						goto __continue674 -- 3651
					end -- 3651
					local result = finalizing and ({success = false, message = "session task is finalizing"}) or ____exports.stopSessionTask(session.id) -- 3653
					local ____session_id_244 = session.id -- 3654
					local ____taskId_245 = taskId -- 3654
					local ____finalizing_246 = finalizing -- 3654
					local ____result_success_247 = result.success -- 3654
					local ____result_success_243 -- 3654
					if result.success then -- 3654
						____result_success_243 = nil -- 3654
					else -- 3654
						____result_success_243 = result.message -- 3654
					end -- 3654
					pending[#pending + 1] = { -- 3654
						sessionId = ____session_id_244, -- 3654
						taskId = ____taskId_245, -- 3654
						finalizing = ____finalizing_246, -- 3654
						stopRequested = ____result_success_247, -- 3654
						message = ____result_success_243 -- 3654
					} -- 3654
				end -- 3654
				::__continue674:: -- 3654
			end -- 3654
			return {success = true, quiescent = #pending == 0, pending = pending} -- 3658
		end -- 3641
	} -- 3641
end -- 3631
function ____exports.validateTaskAccess(sessionId, taskId) -- 3663
	local session = getSessionItem(sessionId) -- 3664
	if not session then -- 3664
		return {success = false, message = "session not found"} -- 3665
	end -- 3665
	if taskId <= 0 or __TS__ArrayIndexOf( -- 3665
		getSessionOperableTaskIds(sessionId), -- 3666
		taskId -- 3666
	) < 0 then -- 3666
		return {success = false, message = "task is not operable for this session"} -- 3667
	end -- 3667
	return {success = true, session = session} -- 3669
end -- 3663
function ____exports.validateCheckpointAccess(sessionId, checkpointId) -- 3672
	if checkpointId <= 0 then -- 3672
		return {success = false, message = "invalid checkpointId"} -- 3674
	end -- 3674
	local checkpoint = Tools.getCheckpoint(checkpointId) -- 3676
	if not checkpoint then -- 3676
		return {success = false, message = "checkpoint not found"} -- 3678
	end -- 3678
	local taskAccess = ____exports.validateTaskAccess(sessionId, checkpoint.taskId) -- 3680
	if not taskAccess.success then -- 3680
		return taskAccess -- 3681
	end -- 3681
	return {success = true, session = taskAccess.session, checkpoint = checkpoint} -- 3682
end -- 3672
function ____exports.listRunningSessions() -- 3685
	local rows = queryRows(((("SELECT " .. SESSION_SELECT_COLUMNS) .. "\n\t\tFROM ") .. TABLE_SESSION) .. "\n\t\tWHERE current_task_status = ?\n\t\tORDER BY updated_at DESC, id DESC", {"RUNNING"}) or ({}) -- 3686
	local sessions = {} -- 3693
	do -- 3693
		local i = 0 -- 3694
		while i < #rows do -- 3694
			local session = normalizeSessionRuntimeState(rowToSession(rows[i + 1])) -- 3695
			if session.currentTaskStatus == "RUNNING" then -- 3695
				sessions[#sessions + 1] = session -- 3697
			end -- 3697
			i = i + 1 -- 3694
		end -- 3694
	end -- 3694
	return {success = true, sessions = sessions} -- 3700
end -- 3685
return ____exports -- 3685