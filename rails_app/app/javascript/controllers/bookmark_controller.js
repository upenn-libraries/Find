import { Controller } from "@hotwired/stimulus";
import { destroy, put } from "@rails/request.js";
import bootstrap from "bootstrap";

// Toggles a bookmark (Catalog::BookmarkComponent) in place of Blacklight's checkbox_submit script. The button changes
// state when pressed and changes back if the request fails. Without JavaScript the button submits the form.
//
// A record page renders the bookmark twice, so a change is dispatched on the window for the other copy to follow.
export default class extends Controller {
  static targets = ["button"];
  static values = { error: String, present: String, absent: String };

  connect() {
    this.saved = this.pressed;
    this.queue = Promise.resolve();
  }

  toggle(event) {
    event.preventDefault();
    const pressed = !this.pressed;
    this.show(pressed);
    // One request at a time, in order, so quick presses can't land out of order on the server
    this.queue = this.queue.then(() => this.save(pressed));
  }

  async save(pressed) {
    if (pressed === this.saved) return;

    const response = await (pressed ? put : destroy)(this.element.action, { responseKind: "json" }).catch(() => null);
    if (response?.ok) {
      this.saved = pressed;
    } else {
      this.show(this.saved);
      alert(this.errorValue);
    }
  }

  // Another copy of this record's bookmark changed
  sync({ detail: { url, pressed, source } }) {
    if (source === this.element || url !== this.element.action) return;

    this.render(pressed);
    this.saved = pressed;
  }

  show(pressed) {
    this.render(pressed);
    this.dispatch("changed", { target: window, detail: { url: this.element.action, pressed, source: this.element } });
  }

  render(pressed) {
    const title = pressed ? this.presentValue : this.absentValue;
    this.buttonTarget.setAttribute("aria-pressed", pressed);
    this.buttonTarget.setAttribute("data-bs-title", title);
    bootstrap.Tooltip.getInstance(this.buttonTarget)?.setContent({ ".tooltip-inner": title });
  }

  get pressed() {
    return this.buttonTarget.getAttribute("aria-pressed") === "true";
  }
}
