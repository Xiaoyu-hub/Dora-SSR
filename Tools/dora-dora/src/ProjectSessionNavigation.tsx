import {createMainSession} from './WorkspaceSessions';
import React from "react";
import {Box, Button, IconButton, List, ListItemButton, Tooltip, Typography} from "@mui/material";
import AddIcon from "@mui/icons-material/Add";
import {useTranslation} from "react-i18next";
import * as Service from "./Service";
import {FileTreeView, type TreeDataType} from "./FileTree";
import Info from "./Info";
import {Color} from "./Theme";

export interface ProjectSessionNavigationProps {
	workingDirectory: string;
	active: boolean;
	asTree?: boolean;
	refreshToken?: unknown;
	selectedSessionId?: number;
	onOpen: (projectRoot: string, sessionId: number) => void;
}

type ProjectSessionGroup = Service.AgentProject & {sessions: Service.AgentSession[]};

interface SessionTreeNode extends TreeDataType {
	project: Service.AgentProject;
	session?: Service.AgentSession;
	children?: SessionTreeNode[];
}

function buildSessionTree(groups: ProjectSessionGroup[]) {
	const {path} = Info;
	const folders = new Map(groups.map(project => {
		const folder: SessionTreeNode = {
			key: `project:${project.projectRoot}`,
			title: project.title,
			dir: true,
			isLeaf: false,
			selectable: false,
			project,
			children: [],
		};
		return [path.normalize(project.projectRoot), folder];
	}));
	const roots: SessionTreeNode[] = [];
	for (const [projectRoot, folder] of folders) {
		let parentPath = path.dirname(projectRoot);
		let parent: SessionTreeNode | undefined;
		while (parentPath !== projectRoot) {
			parent = folders.get(parentPath);
			const nextPath = path.dirname(parentPath);
			if (parent || nextPath === parentPath) break;
			parentPath = nextPath;
		}
		(parent?.children ?? roots).push(folder);
	}
	for (const project of groups) {
		folders.get(path.normalize(project.projectRoot))?.children?.push(...project.sessions.map(session => ({
			key: `session:${session.id}`,
			title: session.title,
			dir: false,
			isLeaf: true,
			project,
			session,
		})));
	}
	return {roots, folders};
}

/** Shared project navigation for both workspace and Agent layouts. */
export default function ProjectSessionNavigation(props: ProjectSessionNavigationProps) {
	const {workingDirectory, active, asTree, refreshToken, selectedSessionId, onOpen} = props;
	const {t} = useTranslation();
	const [groups, setGroups] = React.useState<ProjectSessionGroup[]>([]);
	const [error, setError] = React.useState("");
	const [creating, setCreating] = React.useState<string>();
	const [revision, setRevision] = React.useState(0);
	const [collapsedProjects, setCollapsedProjects] = React.useState<string[]>([]);
	const tree = React.useMemo(() => asTree ? buildSessionTree(groups) : undefined, [asTree, groups]);
	React.useEffect(() => {
		setGroups([]);
		setError("");
		setCollapsedProjects([]);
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
	const statusText = (session: Service.AgentSession) => t(`agent.taskStatus.${(session.currentTaskStatus ?? session.status).toLowerCase()}`);
	if (tree) {
		const expandedKeys = [...tree.folders.values()].map(folder => folder.key).filter(key => !collapsedProjects.includes(key));
		return <Box component="nav" aria-label={t("agent.sessions")} sx={{height: "100%", overflow: "auto"}}>
			{error && <Typography role="alert" color="error" sx={{px: 1}}>{error}</Typography>}
			<FileTreeView
				aria-label={t("agent.sessions")}
				treeData={tree.roots}
				virtual={false}
				motion={false}
				expandedKeys={expandedKeys}
				onExpand={(_keys, {node, expanded}) => setCollapsedProjects(previous => expanded
					? previous.filter(key => key !== node.key)
					: [...previous, node.key])}
				expandAction="click"
				selectedKeys={selectedSessionId === undefined ? [] : [`session:${selectedSessionId}`]}
				onSelect={(_keys, {node}) => {
					if (node.session) onOpen(node.project.projectRoot, node.session.id);
				}}
				titleRender={node => {
					const {project, session, key} = node;
					if (session) {
						return <span data-session-id={session.id} title={session.title}>
							{session.title} <span style={{color: Color.TextSecondary, fontSize: 12}}>· #{session.id} · {statusText(session)}</span>
						</span>;
					}
					const newSessionLabel = t("agent.newMainSession");
					return <span data-project-root={project.projectRoot} style={{display: "inline-flex", alignItems: "center", gap: 4}}>
						<span title={project.projectRoot}>{project.title}</span>
						<Tooltip title={newSessionLabel}>
							<span>
								<IconButton
									size="small"
									color="inherit"
									aria-label={`${newSessionLabel} · ${project.title}`}
									disabled={creating !== undefined}
									sx={{width: 24, height: 24}}
									onClick={event => {
										event.stopPropagation();
										setCollapsedProjects(previous => previous.filter(item => item !== key));
										void create(project);
									}}
								>
									<AddIcon sx={{fontSize: 15}} />
								</IconButton>
							</span>
						</Tooltip>
					</span>;
				}}
			/>
		</Box>;
	}
	return <Box component="nav" aria-label={t("agent.sessions")} sx={{height: "100%", overflow: "auto", p: 1}}>
		{error && <Typography role="alert" color="error">{error}</Typography>}
		{groups.map(project => <Box component="section" key={project.projectRoot} data-project-root={project.projectRoot} sx={{mb: 1.5}}>
			<Typography component="h3" variant="subtitle2" title={project.projectRoot} sx={{overflowWrap: "anywhere"}}>{project.title}</Typography>
			<Button size="small" disabled={creating !== undefined} onClick={() => void create(project)}>{t("agent.newMainSession")}</Button>
			<List dense disablePadding>{project.sessions.map(session => <ListItemButton key={session.id} selected={selectedSessionId === session.id} onClick={() => onOpen(project.projectRoot, session.id)} sx={{overflowWrap: "anywhere"}}>
				<Typography variant="body2">{session.title} · #{session.id} · {statusText(session)}</Typography>
			</ListItemButton>)}</List>
		</Box>)}
	</Box>;
}
