import { Controller } from "@hotwired/stimulus";

// Positions a native popover next to the button that opens it, for browsers without CSS anchor positioning
// (Safari before 26). Where fi-popover.css has already anchored the popover, this does nothing.
//
//   <div data-controller="popover">
//     <button popovertarget="note" data-popover-target="button">…</button>
//     <div id="note" popover data-popover-target="note">…</div>
//   </div>
const GAP = 8; // --pl-space-xs, the gap fi-popover.css leaves
const EDGE = 8;

export default class extends Controller {
  static targets = ["button", "note"];

  connect() {
    this.toggled = this.toggled.bind(this);
    this.noteTarget.addEventListener("toggle", this.toggled);
  }

  disconnect() {
    this.noteTarget.removeEventListener("toggle", this.toggled);
  }

  toggled(event) {
    if (event.newState === "open") {
      requestAnimationFrame(() => this.place());
    } else {
      this.noteTarget.removeAttribute("style");
    }
  }

  // Below the button with their right edges aligned, or above it when there is no room below.
  place() {
    const button = this.buttonTarget.getBoundingClientRect();
    const note = this.noteTarget.getBoundingClientRect();
    if (this.anchored(button, note)) return;

    const below = button.bottom + GAP;
    const top = below + note.height <= window.innerHeight ? below : Math.max(EDGE, button.top - GAP - note.height);
    const left = Math.max(EDGE, button.right - note.width);
    Object.assign(this.noteTarget.style, { inset: "auto", margin: "0", top: `${top}px`, left: `${left}px` });
  }

  anchored(button, note) {
    const aligned = Math.abs(note.right - button.right) <= 1;
    const adjacent = Math.abs(note.top - button.bottom - GAP) <= 1 || Math.abs(button.top - note.bottom - GAP) <= 1;
    return aligned && adjacent;
  }
}
