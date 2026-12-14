import {useCallback, useEffect, useState} from 'react';
import * as Service from './Service';

/** One explicit New path for project navigation, selectors and Local CLI. */
export function createMainSession(projectRoot: string, title: string) {
 return Service.agentSessionCreate({projectRoot, title, newSession: true});
}

export interface WorkspaceProject {
	root: string;
	title: string;
	sessionId?: number;
}

// The work interface owns main-conversation selection, independently of file tabs
// and of AgentPanel's temporary sub-agent navigation.
export function useWorkspaceSessions(filePath?: string, isDir = false, projectRoot?: string) {
	filePath = projectRoot ?? filePath;
	isDir = projectRoot !== undefined || isDir;
	const [projects, setProjects] = useState<Record<string, WorkspaceProject>>({});
	const [resolved, setResolved] = useState<{filePath: string; root: string}>();
	const selectSession = useCallback((root: string, sessionId: number, title: string) => {
		setProjects(previous => ({...previous, [root]: {root, title, sessionId}}));
	}, []);
	useEffect(() => {
		let cancelled = false;
		if (!filePath) { setResolved(undefined); return; }
		void (async () => {
			const result = await Service.agentProjectRoot({path: filePath, isDir});
			if (cancelled) return;
			if (!result.success || !result.found || !result.projectRoot) { setResolved(undefined); return; }
			const root = result.projectRoot;
			const listed = await Service.agentSessionList({projectRoot: root});
			if (cancelled) return;
			if (!listed.success) { setResolved(undefined); return; }
			const sessions = Array.isArray(listed.sessions) ? listed.sessions : [];
			setProjects(previous => {
				const selected = previous[root]?.sessionId;
				const sessionId = sessions.some(session => session.id === selected) ? selected
					: [...sessions].sort((a, b) => b.updatedAt - a.updatedAt || b.id - a.id)[0]?.id;
				return {...previous, [root]: {root, title: result.title ?? root, sessionId}};
			});
			setResolved({filePath, root});
		})().catch(() => { if (!cancelled) setResolved(undefined); });
		return () => { cancelled = true; };
	}, [filePath, isDir]);
	return {projects, project: resolved && resolved.filePath === filePath ? projects[resolved.root] : undefined, selectSession};
}
