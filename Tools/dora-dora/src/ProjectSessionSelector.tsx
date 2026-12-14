import {createMainSession} from './WorkspaceSessions';
import React, {useEffect, useState} from 'react';
import Stack from '@mui/material/Stack';
import Select from '@mui/material/Select';
import MenuItem from '@mui/material/MenuItem';
import Button from '@mui/material/Button';
import Dialog from '@mui/material/Dialog';
import DialogTitle from '@mui/material/DialogTitle';
import DialogContent from '@mui/material/DialogContent';
import DialogContentText from '@mui/material/DialogContentText';
import DialogActions from '@mui/material/DialogActions';
import CircularProgress from '@mui/material/CircularProgress';
import {useTranslation} from 'react-i18next';
import * as Service from './Service';
import {Color} from './Theme';
import {deleteAgentSessionSnapshot} from './AgentSessionSnapshot';

interface Props {
	projectRoot: string;
	title: string;
	sessionId?: number;
	active?: boolean;
	onChange: (sessionId: number) => void;
	addAlert?: (message: string, type: "error") => void;
}

export default function ProjectSessionSelector({projectRoot, title, sessionId, active = true, onChange, addAlert}: Props) {
	const {t} = useTranslation();
	const [sessions, setSessions] = useState<Service.AgentSession[]>([]);
	const [creating, setCreating] = useState(false);
	const [deleteOpen, setDeleteOpen] = useState(false);
	const [deleting, setDeleting] = useState(false);
	useEffect(() => {
		if (!active) return;
		let cancelled = false;
		let revision = 0;
		const refreshSessions = () => {
			const requestedRevision = ++revision;
			void Service.agentSessionList({projectRoot}).then(result => {
				if (!cancelled && requestedRevision === revision && result.success) {
					setSessions(Array.isArray(result.sessions) ? result.sessions : []);
				}
			}).catch(error => { if (!cancelled) addAlert?.(String(error), "error"); });
		};
		const onPatch = (patch: Service.AgentSessionPatch) => {
			if (patch.session?.kind === "main" && patch.session.projectRoot === projectRoot) {
				// Keep list summaries global; conversation contents remain selected-session only.
				revision++;
				const updated = patch.session;
				setSessions(previous => previous.some(item => item.id === updated.id)
					? previous.map(item => item.id === updated.id ? updated : item)
					: [...previous, updated]);
			} else if (patch.sessionDeleted) {
				revision++;
				setSessions(previous => previous.filter(item => item.id !== patch.sessionId));
			}
		};
		refreshSessions();
		Service.addAgentSessionPatchListener(onPatch);
		// Read authoritative state after missed events, reconnects or changes from another client.
		const timer = window.setInterval(refreshSessions, 3000);
		window.addEventListener("focus", refreshSessions);
		return () => {
			cancelled = true;
			window.clearInterval(timer);
			window.removeEventListener("focus", refreshSessions);
			Service.removeAgentSessionPatchListener(onPatch);
		};
	}, [active, projectRoot, sessionId, addAlert]);

	const create = async () => {
		if (creating) return;
		setCreating(true);
		try {
			const result = await createMainSession(projectRoot, title);
			if (!result.success) { addAlert?.(result.message, "error"); return; }
			setSessions(previous => [...previous, result.session]);
			onChange(result.session.id);
		} catch (error) { addAlert?.(String(error), "error"); }
		finally { setCreating(false); }
	};
	const remove = async () => {
		if (deleting || !sessionId) return;
		setDeleting(true);
		try {
			const result = await Service.agentSessionDelete({sessionId});
			if (!result.success) { addAlert?.(result.message, "error"); return; }
			for (const id of result.deletedSessionIds) {
				deleteAgentSessionSnapshot(id);
				try { window.localStorage.removeItem(`dora.agent.draft:${projectRoot}:${id}`); } catch { /* Storage may be unavailable. */ }
			}
			const remaining = sessions.filter(item => item.id !== sessionId);
			setSessions(remaining);
			setDeleteOpen(false);
			onChange(remaining[0]?.id ?? 0);
		} catch (error) { addAlert?.(String(error), "error"); }
		finally { setDeleting(false); }
	};
	return <><Stack direction="row" spacing={1} sx={{px: 2, py: 1, flexShrink: 0, borderBottom: `1px solid ${Color.Line}`}}>
		<Select size="small" disabled={deleting} value={sessions.some(item => item.id === sessionId) ? sessionId : ""}
			displayEmpty inputProps={{'aria-label': t("agent.selectSession")}}
			onChange={event => onChange(Number(event.target.value))} sx={{flex: 1, minWidth: 0}}>
			{sessions.length === 0 ? <MenuItem value="">{title}</MenuItem> : sessions.map(item =>
				<MenuItem key={item.id} value={item.id}>{item.title} · #{item.id} · {t(`agent.taskStatus.${(item.currentTaskStatus ?? item.status).toLowerCase()}`)}</MenuItem>)}
		</Select>
		<Button size="small" onClick={() => void create()} disabled={creating || deleting}>{t("agent.newMainSession")}</Button>
		{sessionId ? <Button size="small" color="error" onClick={() => setDeleteOpen(true)} disabled={deleting}>{t("agent.deleteMainSession")}</Button> : null}
	</Stack>
	<Dialog open={deleteOpen} onClose={() => {if (!deleting) setDeleteOpen(false);}}>
		<DialogTitle>{t("agent.deleteMainSession")} · #{sessionId}</DialogTitle>
		<DialogContent><DialogContentText>{t("agent.deleteMainSessionConfirm")}</DialogContentText></DialogContent>
		<DialogActions>
			<Button disabled={deleting} onClick={() => setDeleteOpen(false)}>{t("agent.keepMainSession")}</Button>
			<Button color="error" disabled={deleting} onClick={() => void remove()}>{deleting ? <CircularProgress size={18} /> : t("agent.deleteMainSession")}</Button>
		</DialogActions>
	</Dialog></>;
}
