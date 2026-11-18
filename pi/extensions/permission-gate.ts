/**
 * Permission gate
 *
 * Pi runs every tool call without asking. This ports the permission rules from
 * ~/.config/opencode/opencode.jsonc: prompt before anything that reaches
 * outside the machine or is destructive, and never read credentials.
 *
 * Without a UI (print and JSON mode) a prompt cannot be shown, so "ask" blocks.
 */

import { realpathSync } from "node:fs";
import { homedir } from "node:os";
import { basename, dirname, isAbsolute, join, resolve, sep } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const HOME = homedir();
const AGENT_DIR = process.env.PI_CODING_AGENT_DIR ?? join(HOME, ".pi", "agent");

// Shell commands that prompt. Matched anywhere in the command, so compound
// commands (cd repo && git push) are caught too.
const ASK_SHELL: [RegExp, string][] = [
	[/\bgit\s+push\b/, "pushes to a remote"],
	[/\bgit\s+reset\s+--hard\b/, "discards local changes"],
	[/\brm\s+(-\w*[rR]|--recursive)/, "deletes recursively"],
	[/\bsudo\b/, "runs as root"],
	[/\b(curl|wget)\b/, "makes a network request"],
	// Env files: cat .env, cp .env.example .env, ...
	[/(?<!\w)\.env\b/, "names an env file"],
	[/\/\.(ssh|aws)(\/|\b)/, "touches credentials"],
];

// gh prompts unless every invocation is one of these read-only subcommands.
const GH_READ_ONLY = new Set([
	"pr view",
	"pr list",
	"pr diff",
	"pr checks",
	"issue view",
	"issue list",
	"run view",
	"run list",
]);
const GH_CALL = /(?:^|[\s;&|(`])gh\s+(\S+)(?:\s+(\S+))?/g;

// Never read these.
const DENY_DIRS = [join(HOME, ".ssh"), join(HOME, ".aws")];
const DENY_FILES = [
	join(HOME, ".config", "gh", "hosts.yml"),
	join(HOME, ".config", "opencode", "service.json"),
	join(HOME, ".local", "share", "opencode", "auth.json"),
	join(AGENT_DIR, "auth.json"),
];

// Outside the project, these stay readable without a prompt: Pi's own
// resources (skills, docs) and the shared agent config.
const READABLE_OUTSIDE = [AGENT_DIR, join(HOME, ".agents"), join(HOME, ".config", "agents"), join(HOME, ".config", "pi")];

const READ_TOOLS = new Set(["read", "grep", "find", "ls"]);
const WRITE_TOOLS = new Set(["edit", "write"]);

function isInside(path: string, dir: string): boolean {
	return path === dir || path.startsWith(dir + sep);
}

// Absolute path with ~ expanded and symlinks resolved. A file that does not
// exist yet resolves through its parent directory.
function canonical(path: string, cwd: string): string {
	const expanded = path === "~" || path.startsWith("~/") ? join(HOME, path.slice(1)) : path;
	const absolute = isAbsolute(expanded) ? resolve(expanded) : resolve(cwd, expanded);
	try {
		return realpathSync(absolute);
	} catch {
		try {
			return join(realpathSync(dirname(absolute)), basename(absolute));
		} catch {
			return absolute;
		}
	}
}

function isEnvFile(path: string): boolean {
	const name = basename(path);
	return (name.endsWith(".env") || name.includes(".env.")) && !name.endsWith(".env.example");
}

function shellReason(command: string): string | undefined {
	for (const [pattern, reason] of ASK_SHELL) {
		if (pattern.test(command)) return reason;
	}
	for (const [, group, action] of command.matchAll(GH_CALL)) {
		if (!GH_READ_ONLY.has(`${group} ${action}`)) return "runs gh beyond read-only";
	}
	return undefined;
}

export default function (pi: ExtensionAPI) {
	pi.on("tool_call", async (event, ctx) => {
		let prompt: string | undefined;

		if (event.toolName === "bash" || event.toolName === "powershell") {
			const command = String(event.input.command ?? "");
			const reason = shellReason(command);
			if (reason) prompt = `Command ${reason}:\n\n  ${command}`;
		} else if (READ_TOOLS.has(event.toolName) || WRITE_TOOLS.has(event.toolName)) {
			const path = canonical(String(event.input.path ?? "."), ctx.cwd);
			const cwd = canonical(ctx.cwd, ctx.cwd);
			const isRead = READ_TOOLS.has(event.toolName);

			if (isRead) {
				const denied =
					DENY_DIRS.some((dir) => isInside(path, dir)) ||
					DENY_FILES.includes(path) ||
					path.endsWith(".pem") ||
					isEnvFile(path);
				if (denied) {
					if (ctx.hasUI) ctx.ui.notify(`Blocked ${event.toolName} of ${path}`, "warning");
					return { block: true, reason: `Reading "${path}" is not allowed` };
				}
			}

			const outside = !isInside(path, cwd);
			const exempt = isRead && READABLE_OUTSIDE.some((dir) => isInside(path, dir));
			if (outside && !exempt) prompt = `${event.toolName} outside the project:\n\n  ${path}`;
		}

		if (!prompt) return undefined;
		if (!ctx.hasUI) return { block: true, reason: "Needs confirmation, and there is no UI to ask" };

		const choice = await ctx.ui.select(`${prompt}\n\nAllow?`, ["Yes", "No"]);
		if (choice !== "Yes") return { block: true, reason: "Blocked by user" };
		return undefined;
	});
}
