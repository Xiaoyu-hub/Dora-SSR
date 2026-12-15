// Only embedded IDE hosts expose these message channels. Ordinary browsers
// continue using the same run request and response without view switching.
type NativeRunWindow = Window & {
	webkit?: { messageHandlers?: { doraIDERun?: { postMessage(message: string): void } } };
	chrome?: { webview?: { postMessage(message: string): void } };
	DoraIDERun?: { postMessage(message: string): void };
};

export function isNativeIDE(): boolean {
	const host = window as NativeRunWindow;
	return host.top === host && !!(host.webkit?.messageHandlers?.doraIDERun || host.DoraIDERun || host.chrome?.webview);
}

function sendNative(message: string): void {
	const host = window as NativeRunWindow;
	try {
		if (host.top !== host) return;
		if (host.webkit?.messageHandlers?.doraIDERun) host.webkit.messageHandlers.doraIDERun.postMessage(message);
		else if (host.DoraIDERun) host.DoraIDERun.postMessage(message);
		else host.chrome?.webview?.postMessage(message);
	} catch { /* A disappearing host must not interrupt frontend work. */ }
}

export type NativeWorkView = "ide" | "agent";

// Native controls request a view; the existing workspace owns and persists it.
export function listenNativeWorkView(apply: (view: NativeWorkView) => void): () => void {
	if (!isNativeIDE()) return () => {};
	const request = (event: Event) => {
		const view = (event as CustomEvent).detail;
		if (view === "ide" || view === "agent") apply(view);
	};
	window.addEventListener("dora-ide-view", request);
	sendNative("dora-ide-view:ready");
	return () => window.removeEventListener("dora-ide-view", request);
}

export function reportNativeWorkView(view: NativeWorkView): void {
	sendNative(`dora-ide-view:${view}`);
}

export async function runWithNativeIDE<T extends { success: boolean; err?: string }>(run: () => Promise<T>): Promise<T> {
	const send = sendNative;
	const id = crypto.randomUUID?.() ?? `${Date.now()}-${Math.random().toString(36).slice(2)}`;
	send(`dora-ide-run:start:${id}`);
	try {
		const result = await run();
		send(`dora-ide-run:${result.success && !result.err ? 'success' : 'cancel'}:${id}`);
		return result;
	} catch (error) {
		send(`dora-ide-run:cancel:${id}`);
		throw error;
	}
}
