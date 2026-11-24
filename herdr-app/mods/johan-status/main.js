import { View, div, svg } from "gpui-kit";
import { h_flex } from "gpui-base";
import { spaces, agents, theme, run, window, keys, nextCommand } from "herdr";

export default class WorkspaceStatus extends View {
  // Remembers the space shown before the current one, so the
  // "johan-status.last_space" key command can jump back to it. Also handles
  // "johan-status.fullscreen": native fullscreen, which Herdr has no command for.
  init(_props, cx) {
    this.current = null;
    this.last = null;
    cx.spawn(async () => {
      for (;;) {
        const c = await nextCommand();
        if (c === "fullscreen") globalThis.window.toggle_fullscreen();
        if (c === "last_space" && this.last && spaces().some(s => s.id === this.last)) run("space.select", { id: this.last });
      }
    });
  }

  track(space) {
    if (!space || space.id === this.current) return;
    this.last = this.current;
    this.current = space.id;
  }

  // The palette key as actually bound, not a hardcoded one; without a
  // binding the hint stays useful ("commands") instead of lying.
  hint(t) {
    const mac = window()?.platform === "macos";
    const mod = { cmd: mac ? "⌘" : "Ctrl+", ctrl: mac ? "⌃" : "Ctrl+", shift: mac ? "⇧" : "Shift+", alt: mac ? "⌥" : "Alt+", option: mac ? "⌥" : "Alt+" };
    const b = keys().find((k) => k.section === "global" && k.action === "app.palette");
    const parts = b && b.keys.endsWith("--") ? [...b.keys.slice(0, -2).split("-"), "-"] : b?.keys.split("-");
    const key = parts && parts.map((p) => mod[p.toLowerCase()] ?? p.toUpperCase()).join("");
    return key ? `${key}  commands` : "commands";
  }

  render() {
    const t = theme();
    const all = spaces();
    const space = all.find(s => s.active);
    this.track(space);
    const list = agents();
    const here = space ? list.filter(a => a.space === space.id) : [];
    const blocked = list.filter(a => a.status === "blocked");
    const needs = blocked.length;
    const label = (icon, text) => h_flex().gap(6).items_center().child(svg(`mods/workspace-chrome/${icon}.svg`).size(13)).child(text);
    const count = `${here.length} ${here.length === 1 ? "agent" : "agents"}` + (list.length !== here.length ? ` (${list.length} total)` : "");
    return h_flex().size_full().px(14).gap(16).items_center().bg(t.chrome).border_t(1).border_color(t.border).text_size(11.8).text_color(t.muted)
      .child(label(space?.machine ? "server" : "monitor", space?.machine ?? "This computer"))
      .when(Boolean(space), el => el.child(label("layers", `${all.indexOf(space) + 1}  ${space.name}`).text_color(t.foreground)))
      .when(Boolean(space?.branch), el => el.child(label("branch", space.branch)))
      .child(h_flex().gap(6).items_center().child(div().size(6).rounded(3).bg(t.dim)).child(count)
        .when(needs > 0, el => el.child(div().id("needs").text_color(t.blocked).on_click(() => run("agent.focus", { terminal: blocked[0].address })).child(`· ${needs} ${needs === 1 ? "needs" : "need"} you`))))
      .child(div().flex_1())
      .child(div().id("palette").text_color(t.dim).on_click(() => run("app.palette")).child(this.hint(t)));
  }
}
