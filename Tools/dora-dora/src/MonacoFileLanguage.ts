import {getGodotFileLanguage} from './GodotFiles';

export const getLanguageForFile = (file: string) => {
	const dotIndex = file.lastIndexOf(".");
	const ext = dotIndex >= 0 ? file.slice(dotIndex).toLowerCase() : "";
	switch (ext) {
		case ".lua": return "lua";
		case ".tl": return "tl";
		case ".yue": return "yue";
		case ".ts":
		case ".tsx":
			return "typescript";
		case ".xml": return "xml";
		case ".clip": return "xml";
		case ".md": return "markdown";
		case ".wa": return "wa";
		case ".mod": return "ini";
		case ".yarn": return "yarn";
		default: return getGodotFileLanguage(file);
	}
};

