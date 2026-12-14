import {createMainSession} from './WorkspaceSessions';
import React from "react";
import {Box, Button, List, ListItemButton, Typography} from "@mui/material";
import {useTranslation} from "react-i18next";
import * as Service from "./Service";

export interface ProjectSessionNavigationProps {
	workingDirectory: string;
	active: boolean;
	refreshToken?: unknown;
	selectedSessionId?: number;
	onOpen: (projectRoot: string, sessionId: number) => void;
}

/** Shared project navigation for both workspace and Agent layouts. */
export default function ProjectSessionNavigation(props: ProjectSessionNavigationProps) {
	const {workingDirectory, active, refreshToken, selectedSessionId, onOpen} = props;
	const {t} = useTranslation();
	const [groups, setGroups] = React.useState<(Service.AgentProject & {sessions: Service.AgentSession[]})[]>([]);
	const [error, setError] = React.useState("");
	const [creating, setCreating] = React.useState<string>();
	const [revision, setRevision] = React.useState(0);
	React.useEffect(() => {
		setGroups([]);
		setError("");
	}, [workingDirectory]);
	React.useEffect(() => {
		if (!active || !workingDirectory) return;
		let disposed = false;
		let pending = false;
		let projects: Service.AgentProject[] | undefined;
		let patchRevision = 0;
		const refresh = async (discover = false) => {
			if (pending) return;
			pending = true;
			const requestedRevision = patchRevision;
			try {
				if (!projects || discover) {
					const result = await Service.agentProjects();
					if (!result.success) throw new Error(result.message);
					if (result.workingDirectory !== workingDirectory) return;
					projects = result.projects;
				}
				const next = await Promise.all(projects.map(async project => {
					const listed = await Service.agentSessionList({projectRoot: project.projectRoot});
					if (!listed.success) throw new Error(listed.message);
					return {...project, sessions: listed.sessions.filter(session => session.kind === "main")};
				}));
				if (!disposed && requestedRevision === patchRevision) {setGroups(next); setError("");}
			} catch (reason) {
				if (!disposed) setError(String(reason));
			} finally {pending = false;}
		};
		const requestRefresh = () => {void refresh();};
		const discover = () => {void refresh(true);};
		const onPatch = (patch: Service.AgentSessionPatch) => {
			if (patch.sessionDeleted) {
				patchRevision++;
				setGroups(previous => previous.map(group => ({...group, sessions: group.sessions.filter(session => session.id !== patch.sessionId)})));
			} else if (patch.session?.kind === "main") {
				patchRevision++;
				const updated = patch.session;
				setGroups(previous => previous.map(group => group.projectRoot !== updated.projectRoot ? group : {...group,
					sessions: group.sessions.some(session => session.id === updated.id)
						? group.sessions.map(session => session.id === updated.id ? updated : session)
						: [...group.sessions, updated],
				}));
			}
		};
		requestRefresh();
		const timer = window.setInterval(requestRefresh, 3000);
		window.addEventListener("focus", discover);
		Service.addAgentSessionPatchListener(onPatch);
		return () => {
			disposed = true;
			window.clearInterval(timer);
			window.removeEventListener("focus", discover);
			Service.removeAgentSessionPatchListener(onPatch);
		};
	}, [workingDirectory, active, refreshToken, revision]);
	const create = async (project: Service.AgentProject) => {
		if (creating) return;
		setCreating(project.projectRoot);
		try {
			const result = await createMainSession(project.projectRoot, project.title);
			if (!result.success) throw new Error(result.message);
			onOpen(project.projectRoot, result.session.id);
			setRevision(value => value + 1);
		} catch (reason) {setError(String(reason));}
		finally {setCreating(undefined);}
	};
	return <Box component="nav" aria-label={t("agent.sessions")} sx={{height: "100%", overflow: "auto", p: 1}}>
		{error && <Typography role="alert" color="error">{error}</Typography>}
		{groups.map(project => <Box component="section" key={project.projectRoot} data-project-root={project.projectRoot} sx={{mb: 1.5}}>
			<Typography component="h3" variant="subtitle2" title={project.projectRoot} sx={{overflowWrap: "anywhere"}}>{project.title}</Typography>
			<Button size="small" disabled={creating !== undefined} onClick={() => void create(project)}>{t("agent.newMainSession")}</Button>
			<List dense disablePadding>{project.sessions.map(session => <ListItemButton key={session.id} selected={selectedSessionId === session.id} onClick={() => onOpen(project.projectRoot, session.id)} sx={{overflowWrap: "anywhere"}}>
				<Typography variant="body2">{session.title} · #{session.id} · {t(`agent.taskStatus.${(session.currentTaskStatus ?? session.status).toLowerCase()}`)}</Typography>
			</ListItemButton>)}</List>
		</Box>)}
	</Box>;
}
