import { Controller } from "@hotwired/stimulus";

// Keyboard shortcuts for stepping through results from a record page (Catalog::PageHeaderComponent): Shift + → for
// the next record and Shift + ← for the previous one. Holding Shift reveals keycaps beside the buttons
// (fi-document.css). Nothing fires while typing in a field, while text is selected or with another modifier held.
//
// Shift is usually still held when the next page loads, and that page gets no keydown event for it, so the step is
// noted in sessionStorage for the next page to read.
const HANDOFF = "record-keys:shift";

export default class extends Controller {
  static values = { revealed: Boolean };

  connect() {
    this.revealedValue = !!sessionStorage.getItem(HANDOFF);
  }

  keydown(event) {
    if (event.key === "Shift") {
      this.revealedValue = true;
      return;
    }

    const step = { ArrowRight: "next", ArrowLeft: "prev" }[event.key];
    if (!step || !event.shiftKey || event.ctrlKey || event.metaKey || event.altKey) return;
    if (this.typing(event.target) || this.selecting()) return;

    const link = this.element.querySelector(`a[rel="${step}"][href]`);
    if (!link) return;

    event.preventDefault();
    sessionStorage.setItem(HANDOFF, "1");
    // A real click, so Blacklight's handler records the step in the search session before following the link
    link.click();
  }

  keyup(event) {
    this.sync(event);
  }

  // Any event that reports the modifier state settles whether Shift is held
  sync(event) {
    this.revealedValue = event.shiftKey;
    if (!event.shiftKey) sessionStorage.removeItem(HANDOFF);
  }

  hide() {
    this.revealedValue = false;
    sessionStorage.removeItem(HANDOFF);
  }

  revealedValueChanged(revealed) {
    this.element.toggleAttribute("data-record-keys-revealed", revealed);
  }

  // Focus is somewhere the keyboard types into
  typing(target) {
    if (!(target instanceof Element)) return false;
    if (target.isContentEditable) return true;
    return ["INPUT", "TEXTAREA", "SELECT"].includes(target.tagName);
  }

  // There is a text selection, which Shift + arrow would be extending
  selecting() {
    const selection = window.getSelection();
    return selection && !selection.isCollapsed;
  }
}
